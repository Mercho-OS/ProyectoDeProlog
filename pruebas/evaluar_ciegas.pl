:- encoding(utf8).
% evaluar_ciegas.pl
% PRUEBA CIEGA: evalua preguntas que no se usaron para construir el
% sistema (30 por conjunto).
%
% Ejecutar:   swipl pruebas/evaluar_ciegas.pl a     (conjunto A)
%             swipl pruebas/evaluar_ciegas.pl b     (conjunto B)
%
%  - Conjunto A (preguntas_ciegas_a.pl): se evaluo primero con el codigo
%    congelado (etiqueta git prueba-ciega -> ciegas_a_antes_*.csv). Sus
%    fallos guiaron las correcciones de la gramatica, asi que su
%    resultado actual es optimista.
%  - Conjunto B (preguntas_ciegas_b.pl): se genero despues de congelar el
%    codigo corregido (etiqueta prueba-ciega-b) y se evalua una sola vez:
%    es la validacion.
%
% Usa una memoria de aprendizaje temporal y vacia: el sistema responde
% solo con el conocimiento base, sin que nadie le ensene nada.
%
% Mide dos cosas por separado:
%  1. Extremo a extremo: texto -> DCG -> reglas, como en la interfaz.
%     Si la DCG no entiende la pregunta, ningun resumen "sirve".
%  2. Solo las reglas: con la interpretacion correcta (la etiqueta), para
%     separar los errores de la gramatica de los errores de las reglas.
% En ambos casos compara Prolog con la linea base en los pares
% (pregunta, resumen): 30 x 6 = 180 decisiones (150 en el caso 2, sin
% las preguntas fuera de alcance).
%
% Salidas (carpeta resultados/), X = a o b:
%  ciegas_X_resultados.csv  un renglon por pregunta
%  ciegas_X_metricas.csv    exactitud, precision, sensibilidad y F1

:- use_module(library(csv)).
:- dynamic ciega/4.

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/../prolog/cargar', Cargar),
   ensure_loaded(Cargar).

:- initialization(main, main).

ruta(Nombre, Ruta) :-
    source_file(ruta(_, _), Este),
    file_directory_name(Este, DirPruebas),
    atomic_list_concat([DirPruebas, '/../resultados/', Nombre], Ruta).

main :-
    set_stream(user_output, encoding(utf8)),
    current_prolog_flag(argv, Argv),
    ( Argv = [C|_], memberchk(C, [a, b]) -> true ; C = a ),
    nb_setval(conjunto, C),
    source_file(ruta(_, _), Este), file_directory_name(Este, DirPruebas),
    atomic_list_concat([DirPruebas, '/preguntas_ciegas_', C], Archivo),
    ensure_loaded(Archivo),
    format("Conjunto ~w~n", [C]),
    memoria_temporal,
    findall(F, fila_pregunta(F), Filas),
    escribir_filas(Filas),
    metricas(Filas),
    db_sync(close).

memoria_temporal :-
    db_detach,
    ruta('memoria_ciegas.db', Temp),
    ( exists_file(Temp) -> delete_file(Temp) ; true ),
    db_attach(Temp, []),
    olvidar_todo.

archivo_salida(Tipo, Archivo) :-
    nb_getval(conjunto, C),
    atomic_list_concat([ciegas_, C, '_', Tipo, '.csv'], Nombre),
    ruta(Nombre, Archivo).

resumenes(Rs) :- findall(R, resumen(R, _, _, _), Rs0), sort(Rs0, Rs).

%  Interpretacion de la DCG: i(D, M, F) o fallo.
interpretacion(Texto, I) :-
    ( interpretar(Texto, D, M, F) -> I = i(D, M, F) ; I = fallo ).

%  Lecturas iguales sin importar el orden de las listas.
misma_lectura(i(D1, M1, F1), i(D2, M2, F2)) :-
    msort(D1, S), msort(D2, S),
    msort(M1, T), msort(M2, T),
    msort(F1, U), msort(F2, U).

%  sirven(+Metodo, +Interpretacion, -Resumenes)
sirven(_, fallo, []) :- !.
sirven(Metodo, i(D, M, F), Sirven) :-
    resumenes(Rs),
    include(sirve(Metodo, D, M, F), Rs, Sirven).

sirve(prolog, D, M, F, R) :-
    resumen(R, _, DimsR, MedsR),
    evaluar(DimsR, MedsR, D, M, F, si, _).
sirve(linea_base, D, M, F, R) :-
    resumen(R, _, DimsR, MedsR),
    linea_base(DimsR, MedsR, D, M, F, si).

%  Un renglon por pregunta
fila_pregunta(fila(Id, Texto, Alcance, Obtenida, Lectura, Esperado,
                   SP, SB, SPO, SBO, OkP, OkB)) :-
    ciega(Id, Texto, Lecturas, Esperado0),
    msort(Esperado0, Esperado),
    interpretacion(Texto, I),
    format(atom(Obtenida), '~q', [I]),
    (   Lecturas == fuera
    ->  Alcance = fuera,
        ( I == fallo -> Lectura = no_entendida ; Lectura = entendida ),
        SPO = '-', SBO = '-'
    ;   Alcance = dentro,
        ( I \== fallo, member(L, Lecturas), misma_lectura(I, L) -> Lectura = correcta
        ; I == fallo -> Lectura = no_entendida
        ; Lectura = incorrecta ),
        Lecturas = [Oro|_],
        sirven(prolog, Oro, SPO),
        sirven(linea_base, Oro, SBO)
    ),
    sirven(prolog, I, SP),
    sirven(linea_base, I, SB),
    ( SP == Esperado -> OkP = si ; OkP = no ),
    ( SB == Esperado -> OkB = si ; OkB = no ).

escribir_filas(Filas) :-
    maplist(fila_csv, Filas, Csv),
    archivo_salida(resultados, Archivo),
    Cab = fila(id, texto, alcance, interpretacion_dcg, lectura, sirven_esperado,
               sirven_prolog, sirven_linea_base, sirven_prolog_lectura_correcta,
               sirven_base_lectura_correcta, acierta_prolog, acierta_linea_base),
    csv_write_file(Archivo, [Cab|Csv], [encoding(utf8)]),
    format("~nPregunta  lectura        esperado            prolog              base~n"),
    forall(member(fila(Id, _, _, _, L, E, SP, SB, _, _, _, _), Filas),
           format("~w       ~w~t~28|~w~t~48|~w~t~68|~w~n", [Id, L, E, SP, SB])).

fila_csv(fila(Id, T, A, O, L, E, SP, SB, SPO, SBO, OkP, OkB),
         fila(Id, T, A, O, L, EA, SPA, SBA, SPOA, SBOA, OkP, OkB)) :-
    maplist(lista_atomo, [E, SP, SB, SPO, SBO], [EA, SPA, SBA, SPOA, SBOA]).

lista_atomo(L, A) :- is_list(L), !, atomic_list_concat(L, ' ', A).
lista_atomo(X, X).

% Metricas

metricas(Filas) :-
    resumenes(Rs),
    % lectura de la DCG
    aggregate_all(count, member(fila(_, _, dentro, _, _, _, _, _, _, _, _, _), Filas), NDentro),
    aggregate_all(count, member(fila(_, _, dentro, _, correcta, _, _, _, _, _, _, _), Filas), Correctas),
    aggregate_all(count, member(fila(_, _, dentro, _, no_entendida, _, _, _, _, _, _, _), Filas), NoEnt),
    aggregate_all(count, member(fila(_, _, fuera, _, _, _, _, _, _, _, _, _), Filas), NFuera),
    aggregate_all(count, member(fila(_, _, fuera, _, _, _, [], _, _, _, _, _), Filas), FueraBien),
    format("~nDCG: ~w de ~w preguntas dentro del alcance leidas bien (~w no entendidas)~n",
           [Correctas, NDentro, NoEnt]),
    format("Fuera de alcance: ~w de ~w sin ningun resumen que sirva~n", [FueraBien, NFuera]),
    aggregate_all(count, member(fila(_, _, _, _, _, _, _, _, _, _, si, _), Filas), PregP),
    aggregate_all(count, member(fila(_, _, _, _, _, _, _, _, _, _, _, si), Filas), PregB),
    length(Filas, NP),
    format("Preguntas con todos los resumenes bien: Prolog ~w/~w, linea base ~w/~w~n",
           [PregP, NP, PregB, NP]),
    % pares (pregunta, resumen)
    findall(par(E, P, B), ( member(fila(_, _, _, _, _, Es, SP, SB, _, _, _, _), Filas),
                            member(R, Rs), par(R, Es, SP, SB, E, P, B) ), Pares),
    findall(par(E, P, B), ( member(fila(_, _, dentro, _, _, Es, _, _, SP, SB, _, _), Filas),
                            member(R, Rs), par(R, Es, SP, SB, E, P, B) ), ParesOro),
    medir(extremo_a_extremo, prolog, Pares, M1),
    medir(extremo_a_extremo, linea_base, Pares, M2),
    medir(lectura_correcta, prolog, ParesOro, M3),
    medir(lectura_correcta, linea_base, ParesOro, M4),
    Extra = [ fila(dcg_lecturas_correctas, '-', NDentro, Correctas, '-', '-', '-', '-'),
              fila(fuera_de_alcance_rechazadas, '-', NFuera, FueraBien, '-', '-', '-', '-'),
              fila(preguntas_todo_bien, prolog, NP, PregP, '-', '-', '-', '-'),
              fila(preguntas_todo_bien, linea_base, NP, PregB, '-', '-', '-', '-') ],
    archivo_salida(metricas, Archivo),
    csv_write_file(Archivo,
        [fila(prueba, metodo, casos, aciertos, exactitud, precision, sensibilidad, f1),
         M1, M2, M3, M4 | Extra], [encoding(utf8)]),
    format("~nMetricas por pares (pregunta, resumen):~n"),
    forall(member(M, [M1, M2, M3, M4]), (print(M), nl)).

par(R, Es, SP, SB, E, P, B) :-
    ( memberchk(R, Es) -> E = si ; E = no ),
    ( memberchk(R, SP) -> P = si ; P = no ),
    ( memberchk(R, SB) -> B = si ; B = no ).

medir(Prueba, Metodo, Pares, fila(Prueba, Metodo, N, Ac, Ex, Pr, Se, F1)) :-
    length(Pares, N),
    contar(Metodo, Pares, si, si, VP),
    contar(Metodo, Pares, no, si, FP),
    contar(Metodo, Pares, si, no, FN),
    contar(Metodo, Pares, no, no, VN),
    Ac is VP + VN,
    dividir(Ac, N, Ex),
    dividir(VP, VP + FP, Pr),
    dividir(VP, VP + FN, Se),
    dividir(2 * Pr * Se, Pr + Se, F1).

contar(Metodo, Pares, Esperado, Predicho, N) :-
    aggregate_all(count,
                  ( member(par(Esperado, P, B), Pares),
                    ( Metodo == prolog -> P == Predicho ; B == Predicho ) ), N).

dividir(A, B, R) :-
    Den is B,
    ( Den =:= 0 -> R = 0 ; R is round(1000 * A / Den) / 1000 ).
