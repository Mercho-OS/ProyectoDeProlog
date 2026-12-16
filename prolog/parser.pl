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

% Gramatica

consulta(Dims, [Med], Filtros) -->
    relleno, medida(Med), filtros(F1), relleno, [por], dimensiones(Dims),
    filtros(F2), { append(F1, F2, Filtros) }.
consulta([], [Med], Filtros) -->
    relleno, medida(Med), filtros(Filtros), relleno.

%  relleno: palabras que no aportan ("cuales son las", "dame el").
%  Se prueba primero con cero palabras y, por BACKTRACKING, con mas.
relleno --> [].
relleno --> [Palabra], { \+ palabra_clave(Palabra) }, relleno.

palabra_clave(por).
palabra_clave(en).
palabra_clave(P) :- palabra_medida(P).

%  medida(-Medida-Funcion)
medida(ventas-promedio) --> [promedio], opcional([de]), opcional([las]), ventas.
medida(ventas-promedio) --> ventas, [promedio].
medida(ventas-promedio) --> ventas, [promedios].
medida(ventas-maximo)   --> [maximo], opcional([de]), opcional([las]), ventas.
medida(ventas-minimo)   --> [minimo], opcional([de]), opcional([las]), ventas.
medida(ventas-suma)     --> opcional([total]), opcional([de]), opcional([las]), ventas, opcional([totales]).

ventas --> [P], { palabra_venta(P) }.

palabra_venta(ventas).
palabra_venta(venta).
palabra_venta(vendio).
palabra_venta(vendieron).
palabra_venta(vendido).

palabra_medida(P) :- palabra_venta(P).
palabra_medida(promedio).
palabra_medida(maximo).
palabra_medida(minimo).
palabra_medida(total).

opcional(Lista) --> Lista.
opcional(_)     --> [].

%  dimensiones(-Lista): RECURSIVIDAD en la gramatica.
dimensiones([D|Ds]) --> dimension(D), separador, dimensiones(Ds).
dimensiones([D])    --> dimension(D).

separador --> [y].
separador --> [e].
separador --> [].

dimension(Dim-Nivel) -->
    articulo, [Palabra],
    { palabra_nivel(Palabra, Nivel), nivel(Dim, Nivel) }, !.
dimension(desconocida-Palabra) -->
    articulo, [Palabra],
    { \+ palabra_nivel(Palabra, _), \+ separador_palabra(Palabra),
      \+ palabra_clave(Palabra) }.

articulo --> [].
articulo --> [cada].
articulo --> [el].
articulo --> [la].

separador_palabra(y).
separador_palabra(e).

% FILTROS (version 2)

%  filtros(-Lista): RECURSIVIDAD en la gramatica, igual que dimensiones//1.
%  Primero se intenta leer un filtro y, por BACKTRACKING, ninguno.
filtros([F|Fs]) --> filtro(F), opcional_separador, filtros(Fs).
filtros([])     --> [].

opcional_separador --> [y].
opcional_separador --> [].

%  filtro(-Filtro)
%   "en Azuay", "en la provincia de Loja", "en el canton Loja", "en enero",
%   "en 2023". La pista de nivel ("canton") distingue los homonimos.
filtro(filtro(Dim, Nivel, Miembro)) -->
    [en], articulo, pista_nivel(Nivel), palabras(Ps),
    { Ps \== [], atomic_list_concat(Ps, ' ', Texto),
      alias(Texto, Miembro), miembro(Nivel, Miembro), nivel(Dim, Nivel) }, !.
filtro(desconocido(Texto)) -->
    [en], articulo, pista_nivel(_), palabras(Ps),
    { Ps \== [], atomic_list_concat(Ps, ' ', Texto) }.

%  pista_nivel(?Nivel): "provincia de", "canton", "el mes de"... o nada.
pista_nivel(Nivel) --> [P], { palabra_nivel(P, Nivel) }, opcional([de]).
pista_nivel(_)     --> [].

%  palabras(-Lista): las palabras del valor, hasta "por", "y" o el final.
%   Se prueba primero la lista mas larga ("santa isabel") y, por
%   BACKTRACKING, las mas cortas.
palabras([P|Ps]) -->
    [P], { \+ palabra_clave(P), \+ separador_palabra(P) }, palabras(Ps).
palabras([]) --> [].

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
sinonimo(provincial, provincia).
sinonimo(cantonal, canton).
