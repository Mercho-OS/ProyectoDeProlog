:- encoding(utf8).
/*  parser.pl
    ----------------------------------------------------------------------
    GRAMÁTICA DCG: convierte una pregunta en español en la representación
    que usan las reglas.

      "¿Cuánto se vendió por mes y provincia?"
          ->  Dimensiones = [tiempo-mes, geografia-provincia]
              Medidas     = [ventas-suma]

    Si la pregunta usa un nivel que el sistema no conoce, se marca como
    desconocida-Nivel para que el usuario pueda enseñarlo.
*/

%!  interpretar(+Texto, -Dimensiones, -Medidas)
interpretar(Texto, Dims, Meds) :-
    tokens(Texto, Tokens),
    phrase(consulta(Dims, Meds), Tokens), !.

%!  tokens(+Texto, -Tokens)
%   Minúsculas, sin tildes ni signos de puntuación.
tokens(Texto, Tokens) :-
    string_lower(Texto, Min),
    string_chars(Min, Cs0),
    maplist(sin_tilde, Cs0, Cs),
    string_chars(Limpio, Cs),
    split_string(Limpio, " ,;:.¿?¡!\t\n", " ", Partes),
    exclude(==(""), Partes, NoVacias),
    maplist(atom_string, Tokens, NoVacias).

sin_tilde('á', a) :- !.
sin_tilde('é', e) :- !.
sin_tilde('í', i) :- !.
sin_tilde('ó', o) :- !.
sin_tilde('ú', u) :- !.
sin_tilde('ü', u) :- !.
sin_tilde('ñ', n) :- !.
sin_tilde(C, C).


/* ---------------------------------------------------------------------
   Gramática
   ------------------------------------------------------------------ */

consulta(Dims, [Med]) -->
    relleno, medida(Med), relleno, [por], dimensiones(Dims).
consulta([], [Med]) -->
    relleno, medida(Med), relleno.

%  relleno: palabras que no aportan ("cuáles son las", "dame el").
%  Se prueba primero con cero palabras y, por BACKTRACKING, con más.
relleno --> [].
relleno --> [Palabra], { \+ palabra_clave(Palabra) }, relleno.

palabra_clave(por).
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

%  dimensiones(-Lista): RECURSIVIDAD en la gramática.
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
    { \+ palabra_nivel(Palabra, _), \+ separador_palabra(Palabra) }.

articulo --> [].
articulo --> [cada].
articulo --> [el].
articulo --> [la].

separador_palabra(y).
separador_palabra(e).

%!  palabra_nivel(+Palabra, -Nivel)
%   Acepta el nivel en singular, en plural y algunos sinónimos.
palabra_nivel(P, N) :- sinonimo(P, N).
palabra_nivel(P, N) :- nivel(_, N), forma_de(N, P).

forma_de(N, N).
forma_de(N, P) :- atom_concat(N, s, P).
forma_de(N, P) :- atom_concat(N, es, P).

sinonimo(ano, anio).          % "año" sin tilde ni eñe
sinonimo(anos, anio).
sinonimo(anual, anio).
sinonimo(mensual, mes).
sinonimo(diario, dia).
sinonimo(diaria, dia).
sinonimo(diarias, dia).
sinonimo(provincial, provincia).
sinonimo(cantonal, canton).
