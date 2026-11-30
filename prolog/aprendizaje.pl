:- encoding(utf8).
/*  aprendizaje.pl
    ----------------------------------------------------------------------
    APRENDIZAJE: el sistema incorpora conocimiento nuevo mientras se ejecuta
    y lo guarda en disco para usarlo después de reiniciar.

    Se usa library(persistency): cada predicado "persistent" es dinámico
    (assert/retract) y cada cambio se escribe en el archivo aprendido.db.
    Al volver a cargar el programa, el archivo se relee y el conocimiento
    aprendido vuelve a estar disponible.

    Lo que el usuario puede enseñar:
      - un nivel nuevo de una dimensión          (nivel_aprendido/2)
      - una relación nueva de la jerarquía        (sube_aprendido/2)
      - un resumen nuevo del catálogo             (resumen_aprendido/4)
*/

:- use_module(library(persistency)).

:- persistent
    nivel_aprendido(dimension:atom, nivel:atom),
    sube_aprendido(fino:atom, grueso:atom),
    resumen_aprendido(id:atom, descripcion:any, dimensiones:list, medidas:list).

% Ruta del archivo de memoria: prolog/aprendido.db (junto a este archivo).
:- dynamic archivo_memoria/1.
:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/aprendido.db', Archivo),
   retractall(archivo_memoria(_)),
   assertz(archivo_memoria(Archivo)).

%!  abrir_memoria
%   Conecta los predicados persistentes con el archivo aprendido.db.
%   Si el archivo ya existe, se carga lo aprendido en ejecuciones previas.
abrir_memoria :-
    archivo_memoria(Archivo),
    db_attach(Archivo, []).

:- initialization(abrir_memoria).


/* ---------------------------------------------------------------------
   Aprender un nivel nuevo
   ------------------------------------------------------------------ */

%!  aprender_nivel(+Dimension, +Nivel, -Resultado)
%   Registra que Nivel es un nivel de Dimension.
aprender_nivel(Dimension, _, error('La dimensión no existe')) :-
    \+ dimension(Dimension), !.
aprender_nivel(_, Nivel, error('Ese nivel ya existe')) :-
    nivel(_, Nivel), !.
aprender_nivel(Dimension, Nivel, ok) :-
    assert_nivel_aprendido(Dimension, Nivel).


/* ---------------------------------------------------------------------
   Aprender una relación de la jerarquía:  Fino se agrega en Grueso
   ------------------------------------------------------------------ */

%!  aprender_jerarquia(+Fino, +Grueso, -Resultado)
%   Valida la relación antes de guardarla:
%     - los dos niveles existen y son de la misma dimensión,
%     - la relación no existe todavía,
%     - no crea un ciclo (Grueso no puede agregarse ya en Fino).
aprender_jerarquia(Fino, Grueso, error('Los dos niveles deben existir y ser de la misma dimensión')) :-
    \+ ( nivel(D, Fino), nivel(D, Grueso) ), !.
aprender_jerarquia(Fino, Fino, error('Un nivel no puede agregarse en sí mismo')) :- !.
aprender_jerarquia(Fino, Grueso, error('Esa relación ya existe')) :-
    sube_a(Fino, Grueso), !.
aprender_jerarquia(Fino, Grueso, error('La relación crearía un ciclo en la jerarquía')) :-
    se_agrega_en(Grueso, Fino), !.
aprender_jerarquia(Fino, Grueso, ok) :-
    assert_sube_aprendido(Fino, Grueso).


/* ---------------------------------------------------------------------
   Aprender un resumen nuevo
   ------------------------------------------------------------------ */

%!  aprender_resumen(+Id, +Descripcion, +Dimensiones, +Medidas, -Resultado)
%   Dimensiones: lista Dimension-Nivel.   Medidas: lista Medida-Funcion.
aprender_resumen(Id, _, _, _, error('Ya existe un resumen con ese identificador')) :-
    resumen(Id, _, _, _), !.
aprender_resumen(_, _, Dims, _, error('Algún nivel no existe o no pertenece a su dimensión')) :-
    member(D-N, Dims), \+ nivel(D, N), !.
aprender_resumen(_, _, Dims, _, error('Una dimensión aparece dos veces')) :-
    msort(Dims, Ordenadas), pairs_keys(Ordenadas, Claves),
    \+ sort(Claves, Claves), !.
aprender_resumen(_, _, _, [], error('El resumen necesita al menos una medida')) :- !.
aprender_resumen(_, _, _, Meds, error('Alguna medida o función no existe')) :-
    member(M-F, Meds), \+ ( medida(M), funcion(F) ), !.
aprender_resumen(Id, Desc, Dims, Meds, ok) :-
    assert_resumen_aprendido(Id, Desc, Dims, Meds).


/* ---------------------------------------------------------------------
   Olvidar (retract): útil para repetir la demostración desde cero
   ------------------------------------------------------------------ */

olvidar_resumen(Id) :-
    retractall_resumen_aprendido(Id, _, _, _).

olvidar_todo :-
    retractall_nivel_aprendido(_, _),
    retractall_sube_aprendido(_, _),
    retractall_resumen_aprendido(_, _, _, _).
