:- encoding(utf8).
% parser.pl
% GRAMATICA DCG: convierte una pregunta en espanol en la representacion
% que usan las reglas.
%
%  "Cuanto se vendio por mes y provincia?"
%      ->  Dimensiones = [tiempo-mes, geografia-provincia]
%          Medidas     = [ventas-suma]
%
% Si la pregunta usa un nivel que el sistema no conoce, se marca como
% desconocida-Nivel para que el usuario pueda ensenarlo.
%
% Version 2: FILTROS. "Ventas por mes en Azuay" -> ademas de las
% dimensiones y medidas, Filtros = [filtro(geografia, provincia, azuay)].
% Un filtro es  filtro(Dimension, Nivel, Miembro). Si el valor no se
% reconoce se devuelve desconocido(Texto) para que el usuario lo ensene.

%  interpretar(+Texto, -Dimensiones, -Medidas, -Filtros)
interpretar(Texto, Dims, Meds, Filtros) :-
    tokens(Texto, Tokens),
    phrase(consulta(Dims, Meds, Filtros), Tokens), !.

%  interpretar(+Texto, -Dimensiones, -Medidas): preguntas sin filtros.
interpretar(Texto, Dims, Meds) :-
    interpretar(Texto, Dims, Meds, []).

%  tokens(+Texto, -Tokens)
%   Minusculas, sin tildes ni signos de puntuacion.
tokens(Texto, Tokens) :-
    string_lower(Texto, Min),
    string_chars(Min, Cs0),
    maplist(sin_tilde, Cs0, Cs),
    string_chars(Limpio, Cs),
    split_string(Limpio, " ,;:.\u00bf?\u00a1!\t\n", " ", Partes),
    exclude(==(""), Partes, NoVacias),
    maplist(atom_string, Tokens, NoVacias).

sin_tilde('\u00e1', a) :- !.
sin_tilde('\u00e9', e) :- !.
sin_tilde('\u00ed', i) :- !.
sin_tilde('\u00f3', o) :- !.
sin_tilde('\u00fa', u) :- !.
sin_tilde('\u00fc', u) :- !.
sin_tilde('\u00f1', n) :- !.
sin_tilde(C, C).

% Gramatica (version 2: lectura por piezas)
%
% La pregunta se lee como una secuencia de PIEZAS, en cualquier orden:
%   la medida      "ventas", "facturacion", "lo vendido", "promedio", "media"
%   dimensiones    "por mes", "mensual", "anuales", "que canton", "cada mes"
%   filtros        "en Azuay", "de Guayaquil", "Morona Santiago", "en el mes
%                  de mayo", "durante julio", "en 2023"
%   relleno        palabras conocidas que no aportan ("dame", "cuanto", "se")
% Una palabra que no es nada de lo anterior NO se ignora: se devuelve como
% desconocida (dimension desconocida si va despues de "por"; si no, valor
% desconocido), para que el sistema diga que no la entiende en lugar de
% responder otra pregunta. Debe haber al menos una palabra de ventas.

consulta(Dims, [ventas-Funcion], Filtros) -->
    piezas(Piezas),
    { memberchk(venta, Piezas),
      funcion_pedida(Piezas, Funcion),
      findall(D, member(dim(D), Piezas), Dims0), sin_repetir(Dims0, Dims),
      findall(F, member(filtro(F), Piezas), Filtros) }.

%  piezas(-Lista): RECURSIVIDAD en la gramatica, una pieza a la vez.
piezas([P|Ps]) --> pieza(P), !, piezas(Ps).
piezas([])     --> [].

%  pieza(-Pieza): se prueban en orden; el primer tipo que encaja se queda.
pieza(filtro(filtro(Dim, Nivel, Miembro))) -->        % "en el canton Loja"
    preposicion, articulo, [P], { palabra_nivel(P, Nivel), nivel(Dim, Nivel) },
    opcional([de]), nombre(Nivel, Miembro).
pieza(filtro(filtro(Dim, Nivel, Miembro))) -->        % "Azuay", "el oro"
    nombre(Nivel, Miembro), { nivel(Dim, Nivel) }.
pieza(dim(Dim-Nivel)) -->                             % "mes", "anuales"
    [P], { palabra_nivel(P, Nivel), nivel(Dim, Nivel) }.
pieza(dim(desconocida-P)) -->                         % "por trimestre"
    [por], articulo, [P], { desconocida(P) }.
pieza(venta) --> [P], { palabra_venta(P) }.
pieza(funcion(F)) --> [P], { palabra_funcion(P, F) }.
pieza(nada) --> [P], { relleno(P) }.
pieza(filtro(desconocido(Texto))) -->                 % "sto domingo"
    desconocidas(Ps), { atomic_list_concat(Ps, ' ', Texto) }.

preposicion --> [P], { member(P, [en, de, del, durante, para]) }.
preposicion --> [].

articulo --> [].
articulo --> [P], { member(P, [el, la, los, las, cada]) }.

opcional(Lista) --> Lista.
opcional(_)     --> [].

%  nombre(?Nivel, -Miembro): el nombre de un lugar, mes o anio conocido.
%   palabras//1 prueba primero la secuencia MAS LARGA ("zamora chinchipe"
%   antes que "zamora") y, por BACKTRACKING, las mas cortas.
nombre(Nivel, Miembro) -->
    palabras(Ps),
    { Ps \== [], atomic_list_concat(Ps, ' ', Texto),
      alias(Texto, Miembro), miembro(Nivel, Miembro) }, !.

palabras([P|Ps]) --> [P], palabras(Ps).
palabras([])     --> [].

%  desconocidas(-Lista): palabras seguidas que el sistema no conoce. Puede
%  incluir "de", "los"... en medio ("sto domingo de los tsachilas").
desconocidas([P|Ps]) --> [P], { desconocida(P) }, resto_desconocido(Ps).
resto_desconocido(Ps) -->
    rellenos(Rs), { Rs \== [] }, desconocidas(Ps0), !, { append(Rs, Ps0, Ps) }.
resto_desconocido([P|Ps]) --> [P], { desconocida(P) }, !, resto_desconocido(Ps).
resto_desconocido([]) --> [].

rellenos([R|Rs]) --> [R], { relleno(R) }, rellenos(Rs).
rellenos([])     --> [].

%  desconocida(+Palabra): NEGACION POR FALLO, no es nada que se conozca.
desconocida(P) :-
    \+ palabra_nivel(P, _), \+ palabra_venta(P), \+ palabra_funcion(P, _),
    \+ relleno(P), \+ alias(P, _).

funcion_pedida(Piezas, F) :- member(funcion(F), Piezas), F \== suma, !.
funcion_pedida(_, suma).

sin_repetir([], []).
sin_repetir([X|Xs], [X|Ys]) :- exclude(==(X), Xs, Zs), sin_repetir(Zs, Ys).

%  Vocabulario
palabra_venta(P) :- member(P, [ventas, venta, vendio, vendieron, vendido, vendidos,
                               vendida, vendidas, vender, facturacion, facturaciones,
                               facturo, facturaron, facturado, facturada]).

palabra_funcion(P, promedio) :- member(P, [promedio, promedios, media, medias]).
palabra_funcion(P, maximo)   :- member(P, [maximo, maxima]).
palabra_funcion(P, minimo)   :- member(P, [minimo, minima]).
palabra_funcion(P, suma)     :- member(P, [total, totales, suma, sumado]).

%  relleno(+Palabra): palabras conocidas que no cambian la pregunta.
relleno(P) :- member(P, [
    a, al, como, con, cual, cuales, cuanto, cuanta, cuantos, cuantas, da, dame,
    de, del, di, dime, durante, e, el, en, es, esta, este, fue, fueron, hay, hubo,
    indica, indicame, la, las, le, lo, los, me, mostrar, mostrame, muestra,
    muestrame, monto, montos, necesito, o, para, por, que, quiero, quisiera,
    se, son, su, sus, tuvo, un, una, valor, ver, y, mas, menos, todo, todos,
    toda, todas, quien, quienes, saber, consultar, cada, importe]).

%  alias(?Texto, ?Miembro): nombres que reconoce la gramatica (datos de la
%  DPA y del tiempo, mas los alias que ensena el usuario).
alias(Texto, Miembro) :- alias_base(Texto, Miembro).
alias(Texto, Miembro) :- alias_aprendido(Texto, Miembro).

%  palabra_nivel(+Palabra, -Nivel)
%   Acepta el nivel en singular, en plural y algunos sinonimos.
palabra_nivel(P, N) :- sinonimo(P, N).
palabra_nivel(P, N) :- nivel(_, N), forma_de(N, P).

forma_de(N, N).
forma_de(N, P) :- atom_concat(N, s, P).
forma_de(N, P) :- atom_concat(N, es, P).

sinonimo(ano, anio).          % anio escrito sin la letra ene
sinonimo(anos, anio).
sinonimo(anual, anio).
sinonimo(mensual, mes).
sinonimo(diario, dia).
sinonimo(diaria, dia).
sinonimo(diarias, dia).
sinonimo(diarios, dia).
sinonimo(anuales, anio).
sinonimo(mensuales, mes).
sinonimo(provincial, provincia).
sinonimo(cantonal, canton).
