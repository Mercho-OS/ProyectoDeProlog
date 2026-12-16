:- encoding(utf8).
% explicacion.pl
% EXPLICACION: convierte los motivos de la decision en frases en espanol.
% La interfaz solo muestra estas frases; no decide nada.

%  nombre(Nivel, Singular, Plural): como se escribe cada nivel.
nombre(dia,       'dia',       'dias').
nombre(mes,       'mes',       'meses').
nombre(anio,      'anio',      'anios').
nombre(canton,    'canton',    'cantones').
nombre(provincia, 'provincia', 'provincias').
nombre(pais,      'pais',      'paises').
nombre(producto,  'producto',  'productos').
nombre(categoria, 'categoria', 'categorias').
nombre(tiempo,    'tiempo',    'tiempo').
nombre(geografia, 'geografia', 'geografia').
nombre(suma,      'suma',      'sumas').
nombre(promedio,  'promedio',  'promedios').
nombre(conteo,    'conteo',    'conteos').
nombre(conteo_distinto, 'conteo distinto', 'conteos distintos').
nombre(maximo,    'maximo',    'maximos').
nombre(minimo,    'minimo',    'minimos').

singular(X, S) :- nombre(X, S, _), !.
singular(X, X).                       % niveles aprendidos: se usa el atomo
plural(X, P)   :- nombre(X, _, P), !.
plural(X, P)   :- atom_concat(X, s, P).

%  veredicto_texto(+Veredicto, -Texto)
veredicto_texto(si, 'Si: este resumen sirve para responder la pregunta.').
veredicto_texto(no, 'No: este resumen no sirve para responder la pregunta.').

%  texto_motivo(+Motivo, -Texto)
texto_motivo(si(mismo_nivel(D, N)), T) :-
    singular(D, Ds), singular(N, Ns),
    format(atom(T), 'En ~w, la pregunta pide "~w" y el resumen ya esta por ~w: se usa tal cual.', [Ds, Ns, Ns]).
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
    format(atom(T), 'La medida "~w" (~w) esta en el resumen.', [M, Fs]).
texto_motivo(si(medida_ok(M, F, true)), T) :-
    singular(F, Fs),
    format(atom(T), 'La medida "~w" usa la funcion ~w, que se puede volver a agregar sin perder exactitud.', [M, Fs]).
texto_motivo(si(medida_derivada(M, F, Formula, false)), T) :-
    singular(F, Fs),
    format(atom(T), 'El resumen no guarda "~w" con la funcion ~w, pero se calcula exactamente como ~w.', [M, Fs, Formula]).
texto_motivo(si(medida_derivada(M, F, Formula, true)), T) :-
    singular(F, Fs),
    format(atom(T), 'El resumen no guarda "~w" con la funcion ~w, pero se calcula exactamente como ~w: primero se vuelven a agregar sus componentes, que si son reagregables, y luego se divide.', [M, Fs, Formula]).
texto_motivo(si(filtro_mismo_nivel(_, N, V)), T) :-
    nombre_miembro(V, NV), singular(N, Ns),
    format(atom(T), 'Filtro "~w": el resumen ya esta por ~w, asi que se usan solo los datos de ~w.', [NV, Ns, NV]).
texto_motivo(si(filtro_aplica(_, NR, NF, V, Cuantos)), T) :-
    nombre_miembro(V, NV), singular(NR, Rs), singular(NF, Fs), plural(NR, Rp),
    (   Cuantos > 0
    ->  format(atom(Cuantas), '~w ~w', [Cuantos, Rp])
    ;   Cuantas = Rp
    ),
    format(atom(T), 'Filtro "~w" (~w): el resumen esta por ~w, un nivel mas fino; se usan solo los ~w que pertenecen a ~w.', [NV, Fs, Rs, Cuantas, NV]).
texto_motivo(no(filtro_sin_dimension(D, V)), T) :-
    nombre_miembro(V, NV), singular(D, Ds),
    format(atom(T), 'La pregunta filtra por "~w", pero el resumen no tiene la dimension ~w: no se pueden separar esos datos.', [NV, Ds]).
texto_motivo(no(filtro_nivel_grueso(_, NR, NF, V)), T) :-
    nombre_miembro(V, NV), singular(NR, Rs), singular(NF, Fs),
    format(atom(T), 'La pregunta filtra por "~w" (~w), pero el resumen esta por ~w, un nivel mas grueso: ya no distingue cada ~w.', [NV, Fs, Rs, Fs]).
texto_motivo(no(valor_desconocido(Texto)), T) :-
    format(atom(T), 'No reconozco "~w" como valor para filtrar. Se puede ensenar en la pestana "Aprendizaje".', [Texto]).
texto_motivo(no(falta_dimension(D)), T) :-
    singular(D, Ds),
    format(atom(T), 'La pregunta pide ~w, pero esa dimension no esta en el resumen.', [Ds]).
texto_motivo(no(nivel_mas_fino(_, NR, NP)), T) :-
    singular(NR, Rs), singular(NP, Ps),
    format(atom(T), 'La pregunta pide "~w", pero el resumen esta por ~w: no se puede bajar de ~w a ~w porque el resumen ya no distingue cada ~w.', [Ps, Rs, Rs, Ps, Ps]).
texto_motivo(no(sin_relacion(_, NR, NP)), T) :-
    singular(NR, Rs), singular(NP, Ps),
    format(atom(T), 'No hay una jerarquia que lleve de ~w a ~w.', [Rs, Ps]).
texto_motivo(no(nivel_desconocido(N)), T) :-
    format(atom(T), 'No conozco el nivel "~w". Se puede ensenar en la pestana "Aprendizaje".', [N]).
texto_motivo(no(falta_medida(M, F)), T) :-
    singular(F, Fs),
    format(atom(T), 'El resumen no tiene la medida "~w" con la funcion ~w.', [M, Fs]).
texto_motivo(no(no_reagregable(M, F)), T) :-
    singular(F, Fs), plural(F, Fp),
    format(atom(T), 'El resumen guarda "~w" con la funcion ~w, pero hay que volver a agregar y calcular ~w de ~w no da el valor exacto.', [M, Fs, Fs, Fp]).

%  texto_camino(+Camino, -Texto)    [dia, mes, anio] -> 'dia -> mes -> anio'
texto_camino(Camino, Texto) :-
    maplist(singular, Camino, Nombres),          % ORDEN SUPERIOR
    atomic_list_concat(Nombres, ' -> ', Texto).

%  ejemplo(+NivelFino, +NivelGrueso, -Texto)
%   Busca en los DATOS un miembro real que ilustre la agregacion.
ejemplo(NR, NP, Texto) :-
    miembro(NR, X), pertenece_a(X, Y), miembro(NP, Y), !,
    nombre_miembro(X, NX), nombre_miembro(Y, NY),
    format(atom(Texto), '; por ejemplo, ~w -> ~w', [NX, NY]).
ejemplo(_, _, '').

nombre_miembro(X, N) :- etiqueta(X, N), !.
nombre_miembro(X, X).

%  explicar(+Motivos, -Textos)
explicar(Motivos, Textos) :-
    maplist(texto_motivo, Motivos, Textos).
