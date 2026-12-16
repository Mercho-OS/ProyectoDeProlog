:- encoding(utf8).
% reglas.pl
% REGLAS DE DECISION: este resumen sirve para responder esta pregunta?
%
% Representacion:
%  - Las dimensiones de un resumen o de una pregunta son una lista de
%    pares Dimension-Nivel, por ejemplo [tiempo-mes, geografia-canton].
%  - Las medidas son una lista de pares Medida-Funcion, por ejemplo
%    [ventas-suma].
%
% Un resumen R sirve para una pregunta P cuando:
%  1. cada dimension que pide P esta en R, a un nivel igual o mas fino
%     que el que pide P (los niveles finos se juntan en los gruesos);
%  2. cada medida que pide P esta en R con la misma funcion, y
%  3. si hay que volver a agregar (subir de nivel o quitar una
%     dimension), la funcion es reagregable.
%
% La decision devuelve tambien los Motivos: una lista de terminos
% si(...) o no(...) que explicacion.pl convierte en texto.

% Jerarquias: conocimiento base + conocimiento aprendido

%  nivel(?Dimension, ?Nivel)
nivel(D, N) :- nivel_base(D, N).
nivel(D, N) :- nivel_aprendido(D, N).

%  sube_a(?Fino, ?Grueso)   relacion directa de la jerarquia
sube_a(F, G) :- sube_base(F, G).
sube_a(F, G) :- sube_aprendido(F, G).

%  resumen(?Id, ?Descripcion, ?Dimensiones, ?Medidas)
resumen(Id, Desc, Dims, Meds) :- resumen_base(Id, Desc, Dims, Meds).
resumen(Id, Desc, Dims, Meds) :- resumen_aprendido(Id, Desc, Dims, Meds).

% RECURSIVIDAD sobre relaciones del dominio

%  se_agrega_en(?Fino, ?Grueso)
%   Lectura declarativa: Fino se agrega en Grueso si sube directamente a
%   el, o si sube a un nivel intermedio que a su vez se agrega en Grueso.
%   Es multidireccional:  se_agrega_en(dia, X)   ->  X = mes ; X = anio
%                         se_agrega_en(X, anio)  ->  X = mes ; X = dia
se_agrega_en(Fino, Grueso) :-                    % caso base
    sube_a(Fino, Grueso).
se_agrega_en(Fino, Grueso) :-                    % caso recursivo
    sube_a(Fino, Intermedio),
    se_agrega_en(Intermedio, Grueso).

%  camino(+Desde, ?Hasta, -Camino)
%   Igual que se_agrega_en/2 pero devuelve los niveles recorridos, que se
%   usan en la explicacion:  camino(dia, anio, [dia, mes, anio]).
camino(Nivel, Nivel, [Nivel]).                   % caso base
camino(Desde, Hasta, [Desde|Resto]) :-           % caso recursivo
    sube_a(Desde, Siguiente),
    camino(Siguiente, Hasta, Resto).

%  pertenece_a(?Miembro, ?Grupo)
%   Recursividad sobre los DATOS reales: Gualaceo pertenece a Azuay y,
%   por transitividad, a Ecuador.  Tambien multidireccional.
pertenece_a(Miembro, Grupo) :-                   % caso base
    ubicado_en(Miembro, Grupo).
pertenece_a(Miembro, Grupo) :-                   % caso recursivo
    ubicado_en(Miembro, Intermedio),
    pertenece_a(Intermedio, Grupo).

% Decision principal

%  evaluar(+DimsR, +MedsR, +DimsP, +MedsP, -Veredicto, -Motivos)
%   DimsR/MedsR describen el resumen; DimsP/MedsP, la pregunta.
evaluar(DimsR, MedsR, DimsP, MedsP, Veredicto, Motivos) :-
    revisar_dimensiones(DimsP, DimsR, MotivosDim),
    dimensiones_sobrantes(DimsR, DimsP, Sobrantes),
    findall(si(se_suma_todo(D, N)), member(D-N, Sobrantes), MotivosSobrantes),
    (   ( memberchk(si(sube(_, _, _, _)), MotivosDim) ; Sobrantes \== [] )
    ->  Reagrega = true
    ;   Reagrega = false
    ),
    revisar_medidas(MedsP, MedsR, Reagrega, MotivosMed),
    append([MotivosDim, MotivosSobrantes, MotivosMed], Motivos),
    (   memberchk(no(_), Motivos)
    ->  Veredicto = no
    ;   Veredicto = si
    ).

%  revisar_dimensiones(+DimsPregunta, +DimsResumen, -Motivos)
%   RECURSIVIDAD sobre listas: revisa una por una las dimensiones de la
%   pregunta y produce un motivo por cada una.
revisar_dimensiones([], _, []).                              % caso base
revisar_dimensiones([D-N|Resto], DimsR, [Motivo|Motivos]) :- % caso recursivo
    revisar_dimension(D, N, DimsR, Motivo),
    revisar_dimensiones(Resto, DimsR, Motivos).

%  revisar_dimension(+Dimension, +NivelPregunta, +DimsResumen, -Motivo)
revisar_dimension(desconocida, Nivel, _, no(nivel_desconocido(Nivel))) :- !.
revisar_dimension(D, _, DimsR, no(falta_dimension(D))) :-
    \+ member(D-_, DimsR), !.                    % NEGACION POR FALLO
revisar_dimension(D, NivelP, DimsR, Motivo) :-
    member(D-NivelR, DimsR),                     % UNIFICACION con el par
    motivo_nivel(D, NivelR, NivelP, Motivo).

%  motivo_nivel(+Dim, +NivelResumen, +NivelPregunta, -Motivo)
motivo_nivel(D, Nivel, Nivel, si(mismo_nivel(D, Nivel))) :- !.
motivo_nivel(D, NivelR, NivelP, si(sube(D, NivelR, NivelP, Camino))) :-
    camino(NivelR, NivelP, Camino), !.           % BACKTRACKING por la jerarquia
motivo_nivel(D, NivelR, NivelP, no(nivel_mas_fino(D, NivelR, NivelP))) :-
    se_agrega_en(NivelP, NivelR), !.
motivo_nivel(D, NivelR, NivelP, no(sin_relacion(D, NivelR, NivelP))).

%  dimensiones_sobrantes(+DimsR, +DimsP, -Sobrantes)
%   Dimensiones que tiene el resumen pero que la pregunta no pide: para
%   responder hay que sumar todos sus valores (se "colapsan").
dimensiones_sobrantes(DimsR, DimsP, Sobrantes) :-
    exclude(pedida_en(DimsP), DimsR, Sobrantes).  % ORDEN SUPERIOR

pedida_en(DimsP, D-_) :-
    memberchk(D-_, DimsP).

%  revisar_medidas(+MedsP, +MedsR, +Reagrega, -Motivos)
%   Segunda recursion sobre listas: una medida a la vez.
revisar_medidas([], _, _, []).
revisar_medidas([M-F|Resto], MedsR, Reagrega, [Motivo|Motivos]) :-
    revisar_medida(M, F, MedsR, Reagrega, Motivo),
    revisar_medidas(Resto, MedsR, Reagrega, Motivos).

revisar_medida(M, F, MedsR, Reagrega, si(medida_ok(M, F, Reagrega))) :-
    disponible(M, F, MedsR, Reagrega), !.
revisar_medida(M, F, MedsR, Reagrega, si(medida_derivada(M, F, Formula, Reagrega))) :-
    derivable(M, F, MedsR, Reagrega, Formula), !.
revisar_medida(M, F, MedsR, _, no(falta_medida(M, F))) :-
    \+ memberchk(M-F, MedsR), !.
revisar_medida(M, F, _, true, no(no_reagregable(M, F))).

%  disponible(+M, +F, +MedsR, +Reagrega)
%   El resumen guarda M con la funcion F y se puede usar: o no hay que
%   volver a agregar, o la funcion es reagregable.
disponible(M, F, MedsR, Reagrega) :-
    memberchk(M-F, MedsR),
    ( Reagrega == false -> true ; reagregable(F) ).

% MEDIDAS DERIVADAS (version 2)

%  derivable(+M, +F, +MedsR, +Reagrega, -Formula)
%   M con la funcion F se puede CALCULAR con lo que guarda el resumen:
%   existe una formula (derivada/3) cuyos componentes se pueden obtener.
derivable(M, F, MedsR, Reagrega, Formula) :-
    derivada(F, Componentes, Formula),
    componentes_disponibles(Componentes, M, MedsR, Reagrega).

%  componentes_disponibles(+Componentes, +M, +MedsR, +Reagrega)
%   RECURSIVIDAD sobre listas (y sobre la definicion): cada componente
%   esta guardado en el resumen o, a su vez, se puede derivar.
componentes_disponibles([], _, _, _).                     % caso base
componentes_disponibles([F|Fs], M, MedsR, Reagrega) :-     % caso recursivo
    (   disponible(M, F, MedsR, Reagrega)
    ->  true
    ;   derivable(M, F, MedsR, Reagrega, _)
    ),
    componentes_disponibles(Fs, M, MedsR, Reagrega).

% Consultas sobre el catalogo

%  evaluar_resumen(?Id, +DimsP, +MedsP, -Veredicto, -Motivos)
evaluar_resumen(Id, DimsP, MedsP, Veredicto, Motivos) :-
    resumen(Id, _, DimsR, MedsR),
    evaluar(DimsR, MedsR, DimsP, MedsP, Veredicto, Motivos).

%  puede_responder(?Resumen, ?Pregunta)
%   Para preguntas guardadas como hechos (preguntas.pl).
puede_responder(Resumen, Pregunta) :-
    pregunta(Pregunta, _, DimsP, MedsP),
    evaluar_resumen(Resumen, DimsP, MedsP, si, _).

%  resumenes_que_sirven(+DimsP, +MedsP, -Lista)
%   SEGUNDO ORDEN: todos los resumenes que sirven, ordenados por costo
%   (menos pasos de agregacion = resumen mas cercano a la pregunta).
resumenes_que_sirven(DimsP, MedsP, Lista) :-
    findall(Costo-Id,
            ( evaluar_resumen(Id, DimsP, MedsP, si, Motivos),
              costo(Motivos, Costo) ),
            Pares),
    keysort(Pares, Ordenados),
    pairs_values(Ordenados, Lista).

%  costo(+Motivos, -Costo)
%   Cuantos niveles hay que subir y cuantas dimensiones hay que sumar.
costo(Motivos, Costo) :-
    foldl(costo_motivo, Motivos, 0, Costo).      % ORDEN SUPERIOR

costo_motivo(si(sube(_, _, _, Camino)), C0, C) :- !,
    length(Camino, L), C is C0 + L - 1.
costo_motivo(si(se_suma_todo(_, _)), C0, C) :- !, C is C0 + 1.
costo_motivo(si(medida_derivada(_, _, _, _)), C0, C) :- !, C is C0 + 1.
costo_motivo(_, C, C).

%  mejor_resumen(+DimsP, +MedsP, -Id)
mejor_resumen(DimsP, MedsP, Id) :-
    resumenes_que_sirven(DimsP, MedsP, [Id|_]).
