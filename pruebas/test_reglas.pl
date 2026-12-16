:- encoding(utf8).
% test_reglas.pl
% Pruebas unitarias (plunit) de los predicados principales.
%
% Ejecutar:   swipl -g run_tests -t halt pruebas/test_reglas.pl

:- use_module(library(plunit)).
:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/../prolog/cargar', Cargar),
   ensure_loaded(Cargar).

%  Las pruebas usan una memoria temporal para no tocar aprendido.db.
memoria_de_prueba :-
    db_detach,
    tmp_file(pd5_test, Archivo),
    db_attach(Archivo, []),
    olvidar_todo.

:- begin_tests(jerarquias, [setup(memoria_de_prueba)]).

test(se_agrega_en_transitivo) :-
    se_agrega_en(dia, anio).
test(no_baja_de_nivel, [fail]) :-
    se_agrega_en(anio, dia).
test(multidireccional_hacia_arriba, all(X == [mes, anio])) :-
    se_agrega_en(dia, X).
test(multidireccional_hacia_abajo, set(X == [canton, provincia])) :-
    se_agrega_en(X, pais).
test(camino, [true(C == [canton, provincia, pais])]) :-
    camino(canton, pais, C).
test(pertenece_a_datos_reales) :-
    pertenece_a(cuenca, ecuador).
test(cantones_de_canar, [true(N == 7)]) :-
    aggregate_all(count, (miembro(canton, C), pertenece_a(C, canar)), N).
test(catalogo_nacional, [true(P-C == 24-222)]) :-
    aggregate_all(count, miembro(provincia, _), P),
    aggregate_all(count, miembro(canton, _), C).

:- end_tests(jerarquias).

:- begin_tests(decision, [setup(memoria_de_prueba)]).

test(ejemplo_del_enunciado_si, [true(V == si)]) :-
    evaluar([tiempo-dia, geografia-canton], [ventas-suma],
            [tiempo-mes, geografia-provincia], [ventas-suma], V, _).
test(ejemplo_del_enunciado_no, [true(V-M == no-no(falta_dimension(producto)))]) :-
    evaluar([tiempo-dia, geografia-canton], [ventas-suma],
            [producto-producto], [ventas-suma], V, [M|_]).
test(promedio_no_se_reagrega, [true(V == no)]) :-
    evaluar([tiempo-mes, geografia-canton], [ventas-promedio],
            [geografia-provincia], [ventas-promedio], V, Motivos),
    memberchk(no(no_reagregable(ventas, promedio)), Motivos).
test(promedio_mismo_nivel_si, [true(V == si)]) :-
    evaluar([tiempo-mes, geografia-canton], [ventas-promedio],
            [geografia-canton, tiempo-mes], [ventas-promedio], V, _).
test(promedio_derivado_exacto, [true(V == si)]) :-
    evaluar([tiempo-mes, geografia-canton], [ventas-suma, ventas-conteo],
            [geografia-provincia], [ventas-promedio], V, Motivos),
    memberchk(si(medida_derivada(ventas, promedio, _, true)), Motivos).
test(promedio_sin_conteo_no, [true(V == no)]) :-
    evaluar([tiempo-mes, geografia-canton], [ventas-suma],
            [geografia-provincia], [ventas-promedio], V, _).
test(mejor_resumen, [true(R == r3)]) :-
    mejor_resumen([geografia-pais], [ventas-suma], R).
test(linea_base_solo_exacto, [true(V == no)]) :-
    linea_base([tiempo-mes, geografia-canton], [ventas-suma],
               [tiempo-mes, geografia-provincia], [ventas-suma], V).

:- end_tests(decision).

:- begin_tests(parser).

test(pregunta_con_tildes, [true(D-M == [tiempo-mes, geografia-provincia]-[ventas-suma])]) :-
    interpretar('\u00bfCu\u00e1nto se vendi\u00f3 por mes y provincia?', D, M).
test(promedio, [true(M == [ventas-promedio])]) :-
    interpretar('Promedio de ventas por provincia', _, M).
test(nivel_desconocido, [true(D == [desconocida-semana])]) :-
    interpretar('ventas por semana', D, _).
test(no_entiende, [fail]) :-
    interpretar('hola mundo', _, _).

test(filtro_provincia, [true(F == [filtro(geografia, provincia, azuay)])]) :-
    interpretar('Ventas por mes en Azuay', [tiempo-mes], _, F).
test(filtro_homonimo_con_pista, [true(F == [filtro(geografia, canton, loja_canton)])]) :-
    interpretar('ventas por mes en el canton Loja', _, _, F).
test(filtro_desconocido, [true(F == [desconocido('sto domingo')])]) :-
    interpretar('Ventas por mes en Sto. Domingo', _, _, F).

% Prueba ciega: formas de preguntar que la gramatica original no leia.
test(filtro_sin_en, [true(F == [filtro(geografia, canton, guayaquil)])]) :-
    interpretar('dame las ventas por mes de guayaquil', [tiempo-mes], _, F).
test(sinonimos_y_adjetivos, [true(D-M == [tiempo-mes]-[ventas-promedio])]) :-
    interpretar('muestrame la media de facturacion mensual', D, M, []).
test(nombre_mas_largo, [true(F == [filtro(geografia, provincia, zamora_chinchipe)])]) :-
    interpretar('ventas promedio por mes en zamora chinchipe', _, _, F).
test(palabra_desconocida_no_se_ignora, [true(F == [desconocido('sector comercio')])]) :-
    interpretar('Dame las ventas del sector comercio por provincia', _, _, F).

:- end_tests(parser).

:- begin_tests(filtros, [setup(memoria_de_prueba)]).

test(filtro_mas_fino_si, [true(V == si)]) :-
    evaluar([tiempo-mes, geografia-canton], [ventas-suma],
            [tiempo-mes], [ventas-suma], [filtro(geografia, provincia, azuay)], V, M),
    memberchk(si(filtro_aplica(geografia, canton, provincia, azuay, 15)), M).
test(filtro_mas_grueso_no, [true(V == no)]) :-
    evaluar([tiempo-anio, geografia-provincia], [ventas-suma],
            [tiempo-anio], [ventas-suma], [filtro(geografia, canton, cuenca)], V, M),
    memberchk(no(filtro_nivel_grueso(geografia, provincia, canton, cuenca)), M).
test(filtro_sin_dimension_no, [true(V == no)]) :-
    evaluar([geografia-canton], [ventas-suma],
            [], [ventas-suma], [filtro(tiempo, mes, '2023-01')], V, _).
test(linea_base_filtro_exacto, [true(V == si)]) :-
    linea_base([tiempo-anio, geografia-provincia], [ventas-suma],
               [geografia-provincia], [ventas-suma], [filtro(tiempo, anio, '2023')], V).
test(filtro_un_solo_valor_no_reagrega, [true(V == si)]) :-
    % "promedio en Machala en mayo": queda una sola celda de r4, no hay
    % nada que volver a agregar y el promedio guardado sirve.
    evaluar([tiempo-mes, geografia-canton], [ventas-promedio],
            [], [ventas-promedio],
            [filtro(geografia, canton, machala), filtro(tiempo, mes, '2023-05')], V, _).

:- end_tests(filtros).

:- begin_tests(aprendizaje, [setup(memoria_de_prueba)]).

test(aprende_y_usa, [nondet]) :-
    aprender_nivel(tiempo, trimestre, ok),
    aprender_jerarquia(mes, trimestre, ok),
    aprender_jerarquia(trimestre, anio, ok),
    se_agrega_en(dia, trimestre),
    interpretar('ventas por trimestre', [tiempo-trimestre], _).
test(rechaza_ciclo, [true(R = error(_))]) :-
    aprender_jerarquia(anio, dia, R).
test(rechaza_nivel_repetido, [true(R = error(_))]) :-
    aprender_nivel(tiempo, mes, R).
test(aprende_alias, [nondet]) :-
    aprender_alias('sto domingo', 'santo domingo de los tsachilas', ok),
    interpretar('ventas en sto domingo', [], _,
                [filtro(geografia, provincia, santo_domingo_de_los_tsachilas)]).
test(rechaza_alias_ambiguo, [true(R = error(_))]) :-
    aprender_alias('sd', 'santo domingo', R).
test(aprende_resumen) :-
    aprender_resumen(r9, 'Prueba', [tiempo-anio], [ventas-suma], ok),
    resumenes_que_sirven([tiempo-anio], [ventas-suma], L),
    memberchk(r9, L),
    olvidar_resumen(r9),
    \+ resumen(r9, _, _, _).

:- end_tests(aprendizaje).
