:- encoding(utf8).
% aprendizaje.pl
% APRENDIZAJE: el sistema incorpora conocimiento nuevo mientras se ejecuta
% y lo guarda en disco para usarlo despues de reiniciar.
%
% Se usa library(persistency): cada predicado "persistent" es dinamico
% (assert/retract) y cada cambio se escribe en el archivo aprendido.db.
% Al volver a cargar el programa, el archivo se relee y el conocimiento
% aprendido vuelve a estar disponible.
%
% Lo que el usuario puede ensenar:
%  - un nivel nuevo de una dimension          (nivel_aprendido/2)
%  - una relacion nueva de la jerarquia        (sube_aprendido/2)
%  - un resumen nuevo del catalogo             (resumen_aprendido/4)
%  - (version 2) otro nombre para un valor de los filtros, por ejemplo
%    que "sto domingo" es Santo Domingo de los Tsachilas (alias_aprendido/2)

:- use_module(library(persistency)).

:- persistent
    nivel_aprendido(dimension:atom, nivel:atom),
    sube_aprendido(fino:atom, grueso:atom),
    resumen_aprendido(id:atom, descripcion:any, dimensiones:list, medidas:list),
    alias_aprendido(alias:atom, miembro:atom).

% Ruta del archivo de memoria: prolog/aprendido.db (junto a este archivo).
:- dynamic archivo_memoria/1.
:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/aprendido.db', Archivo),
   retractall(archivo_memoria(_)),
   assertz(archivo_memoria(Archivo)).

%  abrir_memoria
%   Conecta los predicados persistentes con el archivo aprendido.db.
%   Si el archivo ya existe, se carga lo aprendido en ejecuciones previas.
abrir_memoria :-
    archivo_memoria(Archivo),
    db_attach(Archivo, []).

:- initialization(abrir_memoria).

% Aprender un nivel nuevo

%  aprender_nivel(+Dimension, +Nivel, -Resultado)
%   Registra que Nivel es un nivel de Dimension.
aprender_nivel(Dimension, _, error('La dimension no existe')) :-
    \+ dimension(Dimension), !.
aprender_nivel(_, Nivel, error('Ese nivel ya existe')) :-
    nivel(_, Nivel), !.
aprender_nivel(Dimension, Nivel, ok) :-
    assert_nivel_aprendido(Dimension, Nivel).

% Aprender una relacion de la jerarquia:  Fino se agrega en Grueso

%  aprender_jerarquia(+Fino, +Grueso, -Resultado)
%   Valida la relacion antes de guardarla:
%     - los dos niveles existen y son de la misma dimension,
%     - la relacion no existe todavia,
%     - no crea un ciclo (Grueso no puede agregarse ya en Fino).
aprender_jerarquia(Fino, Grueso, error('Los dos niveles deben existir y ser de la misma dimension')) :-
    \+ ( nivel(D, Fino), nivel(D, Grueso) ), !.
aprender_jerarquia(Fino, Fino, error('Un nivel no puede agregarse en si mismo')) :- !.
aprender_jerarquia(Fino, Grueso, error('Esa relacion ya existe')) :-
    sube_a(Fino, Grueso), !.
aprender_jerarquia(Fino, Grueso, error('La relacion crearia un ciclo en la jerarquia')) :-
    se_agrega_en(Grueso, Fino), !.
aprender_jerarquia(Fino, Grueso, ok) :-
    assert_sube_aprendido(Fino, Grueso).

% Aprender un resumen nuevo

%  aprender_resumen(+Id, +Descripcion, +Dimensiones, +Medidas, -Resultado)
%   Dimensiones: lista Dimension-Nivel.   Medidas: lista Medida-Funcion.
aprender_resumen(Id, _, _, _, error('Ya existe un resumen con ese identificador')) :-
    resumen(Id, _, _, _), !.
aprender_resumen(_, _, Dims, _, error('Algun nivel no existe o no pertenece a su dimension')) :-
    member(D-N, Dims), \+ nivel(D, N), !.
aprender_resumen(_, _, Dims, _, error('Una dimension aparece dos veces')) :-
    msort(Dims, Ordenadas), pairs_keys(Ordenadas, Claves),
    \+ sort(Claves, Claves), !.
aprender_resumen(_, _, _, [], error('El resumen necesita al menos una medida')) :- !.
aprender_resumen(_, _, _, Meds, error('Alguna medida o funcion no existe')) :-
    member(M-F, Meds), \+ ( medida(M), funcion(F) ), !.
aprender_resumen(Id, Desc, Dims, Meds, ok) :-
    assert_resumen_aprendido(Id, Desc, Dims, Meds).

% Aprender otro nombre para un valor (version 2)

%  aprender_alias(+Alias, +Destino, -Resultado)
%   Alias y Destino son textos ya normalizados (minusculas, sin tildes,
%   palabras separadas por un espacio). Destino debe ser un nombre que el
%   sistema ya reconoce: "santo domingo", "quito", "cuenca"...
aprender_alias(Alias, _, error('Ese nombre ya se reconoce')) :-
    alias(Alias, _), !.
aprender_alias(_, Destino, error('No conozco el valor al que apunta el nombre')) :-
    \+ alias(Destino, _), !.
aprender_alias(_, Destino, error('El destino es ambiguo: indique el nivel (por ejemplo, "canton loja")')) :-
    aggregate_all(count, alias(Destino, _), N), N > 1, !.
aprender_alias(Alias, Destino, ok) :-
    alias(Destino, Miembro),
    assert_alias_aprendido(Alias, Miembro).

% Olvidar (retract): util para repetir la demostracion desde cero

olvidar_resumen(Id) :-
    retractall_resumen_aprendido(Id, _, _, _).

olvidar_todo :-
    retractall_nivel_aprendido(_, _),
    retractall_sube_aprendido(_, _),
    retractall_resumen_aprendido(_, _, _, _),
    retractall_alias_aprendido(_, _).
