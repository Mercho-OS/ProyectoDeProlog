:- encoding(utf8).
% servidor.pl
% SERVIDOR HTTP: expone el sistema Prolog como un servicio que responde
% en JSON. La interfaz (Streamlit) solo envia la pregunta o los datos a
% aprender y muestra lo que este servidor devuelve. Toda la logica esta
% en los archivos .pl.
%
% Ejecutar:   swipl prolog/servidor.pl          (puerto 8085)
%
% Rutas:
%  GET  /api/catalogo            resumenes, dimensiones y jerarquias
%  POST /api/consultar           {"texto": "ventas por mes y provincia"}
%  POST /api/aprender/nivel      {"dimension": "tiempo", "nivel": "trimestre"}
%  POST /api/aprender/jerarquia  {"fino": "mes", "grueso": "trimestre"}
%  POST /api/aprender/resumen    {"id": "r6", "descripcion": "...",
%                                 "dimensiones": [{"dimension": "tiempo", "nivel": "anio"}],
%                                 "medidas": [{"medida": "ventas", "funcion": "suma"}]}
%  POST /api/aprender/alias      {"alias": "sto domingo", "destino": "santo domingo de los tsachilas"}
%  POST /api/olvidar             borra todo lo aprendido

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).

:- ensure_loaded(cargar).

puerto(8085).

:- http_handler(root(api/catalogo),           api_catalogo,    [method(get)]).
:- http_handler(root(api/consultar),          api_consultar,   [method(post)]).
:- http_handler(root(api/aprender/nivel),     api_nivel,       [method(post)]).
:- http_handler(root(api/aprender/jerarquia), api_jerarquia,   [method(post)]).
:- http_handler(root(api/aprender/resumen),   api_resumen,     [method(post)]).
:- http_handler(root(api/aprender/alias),     api_alias,       [method(post)]).
:- http_handler(root(api/olvidar),            api_olvidar,     [method(post)]).

% Consultar: que resumenes sirven para esta pregunta?

api_consultar(Request) :-
    http_read_json_dict(Request, Entrada),
    atom_string(Texto, Entrada.texto),
    (   interpretar(Texto, Dims, Meds, Filtros)
    ->  findall(R, resultado_resumen(Dims, Meds, Filtros, R), Resultados),
        resumenes_que_sirven(Dims, Meds, Filtros, Sirven),
        (   Sirven = [Mejor|_] -> true ; Mejor = null ),
        pares_json(Dims, dimension, nivel, DimsJ),
        pares_json(Meds, medida, funcion, MedsJ),
        maplist(filtro_json, Filtros, FiltrosJ),
        reply_json_dict(_{ entendida: true,
                           dimensiones: DimsJ,
                           medidas: MedsJ,
                           filtros: FiltrosJ,
                           mejor: Mejor,
                           sirven: Sirven,
                           resultados: Resultados })
    ;   reply_json_dict(_{ entendida: false,
                           mensaje: "No entendi la pregunta. Escribela asi: 'ventas por mes y provincia'." })
    ).

%  filtro_json(+Filtro, -Dict): como se muestra un filtro en la interfaz
filtro_json(filtro(D, N, V), _{ dimension: D, nivel: N, valor: Nombre, conocido: true }) :-
    nombre_miembro(V, Nombre).
filtro_json(desconocido(T), _{ dimension: null, nivel: null, valor: T, conocido: false }).

%  resultado_resumen(+Dims, +Meds, +Filtros, -Dict): veredicto y explicacion de un resumen
resultado_resumen(Dims, Meds, Filtros, _{ id: Id,
                                 descripcion: Desc,
                                 dimensiones: DimsJ,
                                 medidas: MedsJ,
                                 veredicto: V,
                                 conclusion: Conclusion,
                                 explicacion: Explicacion,
                                 arboles: Arboles,
                                 linea_base: VB }) :-
    resumen(Id, Desc, DimsR, MedsR),
    evaluar(DimsR, MedsR, Dims, Meds, Filtros, V, Motivos),
    linea_base(DimsR, MedsR, Dims, Meds, Filtros, VB),
    veredicto_texto(V, Conclusion),
    maplist(motivo_json, Motivos, Explicacion),
    findall(A, arbol_de_motivos(Motivos, MedsR, A), Arboles),
    pares_json(DimsR, dimension, nivel, DimsJ),
    pares_json(MedsR, medida, funcion, MedsJ).

motivo_json(Motivo, _{ cumple: Cumple, texto: Texto }) :-
    ( Motivo = si(_) -> Cumple = true ; Cumple = false ),
    texto_motivo(Motivo, Texto).

%  arbol_de_motivos(+Motivos, +MedsR, -Dict)
%   El arbol de prueba del meta-interprete para cada subida de nivel,
%   cada filtro sobre un nivel mas fino (version 2) y cada medida
%   derivada (version 2).
arbol_de_motivos(Motivos, _, _{ meta: Meta, lineas: Lineas }) :-
    (   member(si(sube(_, Fino, Grueso, _)), Motivos)
    ;   member(si(filtro_aplica(_, Fino, Grueso, _, _)), Motivos)
    ),
    Fino \== Grueso,
    format(atom(Meta), 'se_agrega_en(~w, ~w)', [Fino, Grueso]),
    por_que(se_agrega_en(Fino, Grueso), Lineas).
arbol_de_motivos(Motivos, MedsR, _{ meta: Meta, lineas: Lineas }) :-
    member(si(medida_derivada(M, F, _, Reagrega)), Motivos),
    format(atom(Meta), 'derivable(~w, ~w, ~w, ~w, Formula)', [M, F, MedsR, Reagrega]),
    por_que(derivable(M, F, MedsR, Reagrega, _), Lineas).

% Catalogo

api_catalogo(_Request) :-
    findall(_{ id: Id, descripcion: D, dimensiones: DJ, medidas: MJ, origen: O },
            ( resumen(Id, D, Dims, Meds),
              ( resumen_base(Id, _, _, _) -> O = base ; O = aprendido ),
              pares_json(Dims, dimension, nivel, DJ),
              pares_json(Meds, medida, funcion, MJ) ),
            Resumenes),
    findall(_{ dimension: Dim, niveles: Ns },
            ( dimension(Dim), findall(N, nivel(Dim, N), Ns) ),
            Dimensiones),
    findall(_{ fino: F, grueso: G, origen: O },
            ( sube_a(F, G), ( sube_base(F, G) -> O = base ; O = aprendido ) ),
            Jerarquia),
    findall(_{ medida: M, funcion: F, reagregable: R },
            ( medida(M), funcion(F), ( reagregable(F) -> R = true ; R = false ) ),
            Medidas),
    findall(_{ funcion: F, formula: Formula }, derivada(F, _, Formula), Derivadas),
    findall(_{ nivel: N, cantidad: C },
            ( member(N, [pais, provincia, canton, anio, mes]),
              aggregate_all(count, miembro(N, _), C) ),
            Miembros),
    findall(_{ alias: A, valor: Nombre },
            ( alias_aprendido(A, M), nombre_miembro(M, Nombre) ),
            Alias),
    reply_json_dict(_{ resumenes: Resumenes, dimensiones: Dimensiones,
                       jerarquia: Jerarquia, medidas: Medidas,
                       derivadas: Derivadas, miembros: Miembros,
                       alias: Alias }).

% Aprendizaje

api_nivel(Request) :-
    http_read_json_dict(Request, E),
    atom_string(D, E.dimension), normalizar(E.nivel, N),
    aprender_nivel(D, N, R),
    responder_resultado(R).

api_jerarquia(Request) :-
    http_read_json_dict(Request, E),
    normalizar(E.fino, F), normalizar(E.grueso, G),
    aprender_jerarquia(F, G, R),
    responder_resultado(R).

api_resumen(Request) :-
    http_read_json_dict(Request, E),
    normalizar(E.id, Id),
    atom_string(Desc, E.descripcion),
    maplist(par_dim, E.dimensiones, Dims),
    maplist(par_med, E.medidas, Meds),
    aprender_resumen(Id, Desc, Dims, Meds, R),
    responder_resultado(R).

api_alias(Request) :-
    http_read_json_dict(Request, E),
    texto_normal(E.alias, A), texto_normal(E.destino, D),
    aprender_alias(A, D, R),
    responder_resultado(R).

api_olvidar(_Request) :-
    olvidar_todo,
    db_sync(gc(always)),
    reply_json_dict(_{ ok: true, mensaje: "Se olvido todo lo aprendido" }).

par_dim(J, D-N) :- atom_string(D, J.dimension), atom_string(N, J.nivel).
par_med(J, M-F) :- atom_string(M, J.medida), atom_string(F, J.funcion).

responder_resultado(ok) :-
    db_sync(gc(always)),
    reply_json_dict(_{ ok: true, mensaje: "Aprendido y guardado en aprendido.db" }).
responder_resultado(error(Mensaje)) :-
    reply_json_dict(_{ ok: false, mensaje: Mensaje }).

%  normalizar(+Texto, -Atomo): minusculas y sin tildes ("Trimestre" -> trimestre)
normalizar(Texto, Atomo) :-
    tokens(Texto, Tokens),
    atomic_list_concat(Tokens, '_', Atomo).

%  texto_normal(+Texto, -Atomo): como lo lee la gramatica ("Sto. Domingo" -> 'sto domingo')
texto_normal(Texto, Atomo) :-
    tokens(Texto, Tokens),
    atomic_list_concat(Tokens, ' ', Atomo).

% Utilidades

%  pares_json(+Pares, +ClaveA, +ClaveB, -Dicts)  [a-b] -> [{ClaveA: a, ClaveB: b}]
pares_json(Pares, KA, KB, Dicts) :-
    maplist(par_json(KA, KB), Pares, Dicts).
par_json(KA, KB, A-B, Dict) :-
    dict_pairs(Dict, _, [KA-A, KB-B]).

% Arranque

iniciar :-
    puerto(P),
    http_server(http_dispatch, [port(localhost:P)]),
    format("Servidor Prolog PD5 escuchando en http://localhost:~w~n", [P]).

main :-
    iniciar,
    thread_get_message(_).          % mantiene el servidor activo

:- initialization(main, main).
