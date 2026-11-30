:- encoding(utf8).
/*  evaluar.pl
    ----------------------------------------------------------------------
    EXPERIMENTO: ejecuta los casos de prueba con respuesta conocida y
    compara la solución en Prolog con la línea base.

    Ejecutar:   swipl pruebas/evaluar.pl

    Flujo:
      1. Usa una memoria de aprendizaje TEMPORAL (no toca prolog/aprendido.db)
         y la vacía, para que el resultado sea siempre el mismo.
      2. Etapa "antes": evalúa los casos solo con el conocimiento base.
      3. Enseña el nivel trimestre (como lo haría el usuario).
      4. Etapa "despues": evalúa los casos que dependen de lo aprendido.

    Cada pregunta se procesa desde su TEXTO con la gramática DCG, igual que
    en la interfaz.

    Salidas (carpeta resultados/):
      casos_resultados.csv   un renglón por caso
      metricas.csv           exactitud, precisión, sensibilidad, F1 y
                             calidad de las explicaciones por método
      interpretacion.csv     aciertos de la gramática DCG por etapa
*/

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

%  Memoria de aprendizaje temporal y vacía.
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


/* ---------------------------------------------------------------------
   Evaluación de cada caso
   ------------------------------------------------------------------ */

evaluar_etapa(Etapa, Filas) :-
    findall(Fila, evaluar_caso(Etapa, Fila), Filas).

evaluar_caso(Etapa, fila(Etapa, P, Texto, R, Esperado, V, VB, MotivoEsperado,
                         ExplicacionCorrecta, Explicacion)) :-
    caso(Etapa, P, R, Esperado, Patron),
    pregunta(P, Texto, _, _),
    interpretar(Texto, Dims, Meds),
    resumen(R, _, DimsR, MedsR),
    evaluar(DimsR, MedsR, Dims, Meds, V, Motivos),
    linea_base(DimsR, MedsR, Dims, Meds, VB),
    (   V == Esperado, member(Patron, Motivos)     % UNIFICACIÓN con el patrón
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


/* ---------------------------------------------------------------------
   Métricas
   ------------------------------------------------------------------ */

metricas(Filas) :-
    metrica(prolog, Filas, MP),
    metrica(linea_base, Filas, MB),
    ruta('metricas.csv', Archivo),
    csv_write_file(Archivo,
        [ fila(metodo, casos, aciertos, exactitud, precision, sensibilidad, f1,
               explicaciones_correctas, calidad_explicacion), MP, MB ], [encoding(utf8)]),
    format("~nMétricas (~w):~n", [Archivo]),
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
    ;   ExpCorr = 0                              % la línea base no explica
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


/* ---------------------------------------------------------------------
   Aciertos de la gramática DCG (texto -> significado)
   ------------------------------------------------------------------ */

interpretacion :-
    findall(fila(P, Texto, Obtenido, Esperado, Ok),
            ( pregunta(P, Texto, DE, ME),
              ( interpretar(Texto, D, M) -> true ; D = fallo, M = fallo ),
              format(atom(Obtenido), '~w ~w', [D, M]),
              format(atom(Esperado), '~w ~w', [DE, ME]),
              ( D-M =@= DE-ME -> Ok = si ; Ok = no ) ),
            Filas),
    aggregate_all(count, member(fila(_, _, _, _, si), Filas), Bien),
    length(Filas, Total),
    ruta('interpretacion.csv', Archivo),
    csv_write_file(Archivo, [fila(pregunta, texto, obtenido, esperado, correcta)|Filas], [encoding(utf8)]),
    format("Gramática DCG (con lo aprendido): ~w de ~w preguntas interpretadas correctamente~n",
           [Bien, Total]).

:- initialization(main, main).
