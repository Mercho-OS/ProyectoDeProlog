:- encoding(utf8).
% evaluar.pl
% EXPERIMENTO: ejecuta los casos de prueba con respuesta conocida y
% compara la solucion en Prolog con la linea base.
%
% Ejecutar:   swipl pruebas/evaluar.pl
%
% Flujo:
%  1. Usa una memoria de aprendizaje TEMPORAL (no toca prolog/aprendido.db)
%     y la vacia, para que el resultado sea siempre el mismo.
%  2. Etapa "antes": evalua los casos solo con el conocimiento base.
%  3. Ensena el nivel trimestre y el nombre "sto domingo" (como lo haria
%     el usuario desde la interfaz).
%  4. Etapa "despues": evalua los casos que dependen de lo aprendido.
%
% Cada pregunta se procesa desde su TEXTO con la gramatica DCG, igual que
% en la interfaz.
%
% Salidas (carpeta resultados/):
%  casos_resultados.csv   un renglon por caso
%  metricas.csv           exactitud, precision, sensibilidad, F1 y
%                         calidad de las explicaciones por metodo
%  interpretacion.csv     aciertos de la gramatica DCG por etapa

:- use_module(library(csv)).

:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/../prolog/cargar', Cargar),
   ensure_loaded(Cargar).
:- ensure_loaded(casos).

ruta(Nombre, Ruta) :-
    source_file(ruta(_, _), Este),
    file_directory_name(Este, DirPruebas),
    atomic_list_concat([DirPruebas, '/../resultados/', Nombre], Ruta).

main :-
    set_stream(user_output, encoding(utf8)),
    set_prolog_flag(encoding, utf8),
    ruta('', DirResultados), make_directory_path(DirResultados),
    memoria_temporal,
    evaluar_etapa(antes, FilasAntes),
    ensenar,
    evaluar_etapa(despues, FilasDespues),
    append(FilasAntes, FilasDespues, Filas),
    escribir_casos(Filas),
    metricas(Filas),
    interpretacion,
    db_sync(close).

%  Memoria de aprendizaje temporal y vacia.
memoria_temporal :-
    db_detach,
    ruta('memoria_evaluacion.db', Temp),
    ( exists_file(Temp) -> delete_file(Temp) ; true ),
    db_attach(Temp, []),
    olvidar_todo.

ensenar :-
    ensenanza(Lista),
    forall(member(E, Lista), ensenar(E)).
ensenar(nivel(D, N))       :- aprender_nivel(D, N, R), format("Aprendido nivel ~w: ~w~n", [N, R]).
ensenar(jerarquia(F, G))   :- aprender_jerarquia(F, G, R), format("Aprendido ~w -> ~w: ~w~n", [F, G, R]).
ensenar(alias(A, D))       :- aprender_alias(A, D, R), format("Aprendido alias '~w' = '~w': ~w~n", [A, D, R]).

% Evaluacion de cada caso

evaluar_etapa(Etapa, Filas) :-
    findall(Fila, evaluar_caso(Etapa, Fila), Filas).

evaluar_caso(Etapa, fila(Etapa, P, Texto, R, Esperado, V, VB, MotivoEsperado,
                         ExplicacionCorrecta, Explicacion)) :-
    caso(Etapa, P, R, Esperado, Patron),
    pregunta(P, Texto, _, _, _),
    interpretar(Texto, Dims, Meds, Filtros),
    resumen(R, _, DimsR, MedsR),
    evaluar(DimsR, MedsR, Dims, Meds, Filtros, V, Motivos),
    linea_base(DimsR, MedsR, Dims, Meds, Filtros, VB),
    (   V == Esperado, member(Patron, Motivos)     % UNIFICACION con el patron
    ->  ExplicacionCorrecta = si
    ;   ExplicacionCorrecta = no
    ),
    format(atom(MotivoEsperado), '~q', [Patron]),
    explicar(Motivos, Textos),
    atomic_list_concat(Textos, ' | ', Explicacion).

escribir_casos(Filas) :-
    ruta('casos_resultados.csv', Archivo),
    Cabecera = fila(etapa, pregunta, texto, resumen, esperado, prolog, linea_base,
                    motivo_esperado, explicacion_correcta, explicacion),
    csv_write_file(Archivo, [Cabecera|Filas], [encoding(utf8)]),
    length(Filas, N),
    format("~w casos escritos en ~w~n", [N, Archivo]).

% Metricas

metricas(Filas) :-
    metrica(prolog, Filas, MP),
    metrica(linea_base, Filas, MB),
    ruta('metricas.csv', Archivo),
    csv_write_file(Archivo,
        [ fila(metodo, casos, aciertos, exactitud, precision, sensibilidad, f1,
               explicaciones_correctas, calidad_explicacion), MP, MB ], [encoding(utf8)]),
    format("~nMetricas (~w):~n", [Archivo]),
    forall(member(M, [MP, MB]), (print(M), nl)).

%  metrica(+Metodo, +Filas, -Fila)
metrica(Metodo, Filas, fila(Metodo, N, Aciertos, Exactitud, Precision, Sensib, F1,
                            ExpCorr, Calidad)) :-
    length(Filas, N),
    contar(Metodo, Filas, si, si, VP),
    contar(Metodo, Filas, no, si, FP),
    contar(Metodo, Filas, si, no, FN),
    contar(Metodo, Filas, no, no, VN),
    Aciertos is VP + VN,
    Exactitud is round(1000 * Aciertos / N) / 1000,
    dividir(VP, VP + FP, Precision),
    dividir(VP, VP + FN, Sensib),
    dividir(2 * Precision * Sensib, Precision + Sensib, F1),
    (   Metodo == prolog
    ->  aggregate_all(count, member(fila(_,_,_,_,_,_,_,_,si,_), Filas), ExpCorr)
    ;   ExpCorr = 0                              % la linea base no explica
    ),
    Calidad is round(1000 * ExpCorr / N) / 1000.

%  contar(+Metodo, +Filas, +Esperado, +Predicho, -Cantidad)
contar(Metodo, Filas, Esperado, Predicho, Cantidad) :-
    aggregate_all(count,
                  ( member(F, Filas), F = fila(_, _, _, _, Esperado, VP, VB, _, _, _),
                    ( Metodo == prolog -> VP == Predicho ; VB == Predicho ) ),
                  Cantidad).

dividir(A, B, R) :-
    Den is B,
    ( Den =:= 0 -> R = 0 ; R is round(1000 * A / Den) / 1000 ).

% Aciertos de la gramatica DCG (texto -> significado)

interpretacion :-
    findall(fila(P, Texto, Obtenido, Esperado, Ok),
            ( pregunta(P, Texto, DE, ME, FE),
              ( interpretar(Texto, D, M, F) -> true ; D = fallo, M = fallo, F = fallo ),
              format(atom(Obtenido), '~w ~w ~q', [D, M, F]),
              format(atom(Esperado), '~w ~w ~q', [DE, ME, FE]),
              ( D-M-F =@= DE-ME-FE -> Ok = si ; Ok = no ) ),
            Filas),
    aggregate_all(count, member(fila(_, _, _, _, si), Filas), Bien),
    length(Filas, Total),
    ruta('interpretacion.csv', Archivo),
    csv_write_file(Archivo, [fila(pregunta, texto, obtenido, esperado, correcta)|Filas], [encoding(utf8)]),
    format("Gramatica DCG (con lo aprendido): ~w de ~w preguntas interpretadas correctamente~n",
           [Bien, Total]).

:- initialization(main, main).
