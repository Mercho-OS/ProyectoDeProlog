:- encoding(utf8).
/*  explicacion.pl
    ----------------------------------------------------------------------
    EXPLICACIÓN: convierte los motivos de la decisión en frases en español.
    La interfaz solo muestra estas frases; no decide nada.
*/

%  nombre(Nivel, Singular, Plural): cómo se escribe cada nivel.
nombre(dia,       'día',       'días').
nombre(mes,       'mes',       'meses').
nombre(anio,      'año',       'años').
nombre(canton,    'cantón',    'cantones').
nombre(provincia, 'provincia', 'provincias').
nombre(pais,      'país',      'países').
nombre(producto,  'producto',  'productos').
nombre(categoria, 'categoría', 'categorías').
nombre(tiempo,    'tiempo',    'tiempo').
nombre(geografia, 'geografía', 'geografía').
nombre(suma,      'suma',      'sumas').
nombre(promedio,  'promedio',  'promedios').
nombre(conteo,    'conteo',    'conteos').
nombre(conteo_distinto, 'conteo distinto', 'conteos distintos').
nombre(maximo,    'máximo',    'máximos').
nombre(minimo,    'mínimo',    'mínimos').

singular(X, S) :- nombre(X, S, _), !.
singular(X, X).                       % niveles aprendidos: se usa el átomo
plural(X, P)   :- nombre(X, _, P), !.
plural(X, P)   :- atom_concat(X, s, P).

%!  veredicto_texto(+Veredicto, -Texto)
veredicto_texto(si, 'Sí: este resumen sirve para responder la pregunta.').
veredicto_texto(no, 'No: este resumen no sirve para responder la pregunta.').

%!  texto_motivo(+Motivo, -Texto)
texto_motivo(si(mismo_nivel(D, N)), T) :-
    singular(D, Ds), singular(N, Ns),
    format(atom(T), 'En ~w, la pregunta pide «~w» y el resumen ya está por ~w: se usa tal cual.', [Ds, Ns, Ns]).
texto_motivo(si(sube(_, NR, NP, Camino)), T) :-
    singular(NR, SR), singular(NP, SP),
    texto_camino(Camino, TC),
    ejemplo(NR, NP, TE),
    format(atom(T), 'Cada ~w se agrega en su ~w (~w)~w.', [SR, SP, TC, TE]).
texto_motivo(si(se_suma_todo(D, N)), T) :-
    singular(D, Ds), singular(N, Ns),
    format(atom(T), 'La pregunta no pide ~w: se juntan los valores de cada ~w del resumen.', [Ds, Ns]).
texto_motivo(si(medida_ok(M, F, false)), T) :-
    singular(F, Fs),
    format(atom(T), 'La medida «~w» (~w) está en el resumen.', [M, Fs]).
texto_motivo(si(medida_ok(M, F, true)), T) :-
    singular(F, Fs),
    format(atom(T), 'La medida «~w» usa la función ~w, que se puede volver a agregar sin perder exactitud.', [M, Fs]).
texto_motivo(no(falta_dimension(D)), T) :-
    singular(D, Ds),
    format(atom(T), 'La pregunta pide ~w, pero esa dimensión no está en el resumen.', [Ds]).
texto_motivo(no(nivel_mas_fino(_, NR, NP)), T) :-
    singular(NR, Rs), singular(NP, Ps),
    format(atom(T), 'La pregunta pide «~w», pero el resumen está por ~w: no se puede bajar de ~w a ~w porque el resumen ya no distingue cada ~w.', [Ps, Rs, Rs, Ps, Ps]).
texto_motivo(no(sin_relacion(_, NR, NP)), T) :-
    singular(NR, Rs), singular(NP, Ps),
    format(atom(T), 'No hay una jerarquía que lleve de ~w a ~w.', [Rs, Ps]).
texto_motivo(no(nivel_desconocido(N)), T) :-
    format(atom(T), 'No conozco el nivel «~w». Se puede enseñar en la pestaña «Aprendizaje».', [N]).
texto_motivo(no(falta_medida(M, F)), T) :-
    singular(F, Fs),
    format(atom(T), 'El resumen no tiene la medida «~w» con la función ~w.', [M, Fs]).
texto_motivo(no(no_reagregable(M, F)), T) :-
    singular(F, Fs), plural(F, Fp),
    format(atom(T), 'El resumen guarda «~w» con la función ~w, pero hay que volver a agregar y calcular ~w de ~w no da el valor exacto.', [M, Fs, Fs, Fp]).

%!  texto_camino(+Camino, -Texto)    [dia, mes, anio] -> 'día → mes → año'
texto_camino(Camino, Texto) :-
    maplist(singular, Camino, Nombres),          % ORDEN SUPERIOR
    atomic_list_concat(Nombres, ' → ', Texto).

%!  ejemplo(+NivelFino, +NivelGrueso, -Texto)
%   Busca en los DATOS un miembro real que ilustre la agregación.
ejemplo(NR, NP, Texto) :-
    miembro(NR, X), pertenece_a(X, Y), miembro(NP, Y), !,
    nombre_miembro(X, NX), nombre_miembro(Y, NY),
    format(atom(Texto), '; por ejemplo, ~w → ~w', [NX, NY]).
ejemplo(_, _, '').

nombre_miembro(X, N) :- etiqueta(X, N), !.
nombre_miembro(X, X).

%!  explicar(+Motivos, -Textos)
explicar(Motivos, Textos) :-
    maplist(texto_motivo, Motivos, Textos).
