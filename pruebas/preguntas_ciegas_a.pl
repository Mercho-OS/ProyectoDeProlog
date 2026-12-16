:- encoding(utf8).
% preguntas_ciegas_a.pl
% PRUEBA CIEGA, CONJUNTO A (version 2): 30 preguntas que NO se usaron para construir
% el sistema.
%
% - Las escribio un modelo de lenguaje (subagente) que no tuvo acceso al
%   codigo ni a los ejemplos: solo recibio una descripcion de negocio de
%   los datos (ventas SRI 2023 por tiempo y lugar). El prompt y la
%   respuesta completos estan en el anexo de IA.
% - El codigo se congelo antes de generarlas (etiqueta git prueba-ciega).
% - Las etiquetas se escribieron a mano, razonando sobre el significado
%   de cada pregunta y de cada resumen, y se guardaron en git ANTES de
%   ejecutar el sistema. No se cambian despues de ver los resultados.
%
% ciega(Id, Texto, Interpretaciones, Sirven)
%  - Interpretaciones: lista de lecturas aceptables i(Dims, Meds, Filtros),
%    o fuera si la pregunta no se puede responder con estos datos.
%    Hay varias lecturas cuando el nombre es ambiguo (Loja es provincia y
%    canton) o cuando dos formas dicen lo mismo ("total del pais").
%  - Sirven: resumenes que deberian servir (con la primera lectura).
%
% Convenciones (las mismas de pruebas/casos.pl):
%  - Un filtro de tiempo (mes o anio) exige que el resumen tenga la
%    dimension tiempo (como p15 y p18): r5 no sirve.
%  - "por dia" pide el nivel dia, que ningun resumen tiene.
%
% Resumenes:  r1 mes-canton-suma      r2 anio-provincia-suma
%            r3 mes-pais-suma        r4 mes-canton-promedio
%            r5 canton-suma          r6 mes-canton-suma+conteo

ciega(c01, '¿Cuánto se vendió en total en Pichincha en 2023?',
      [i([], [ventas-suma], [filtro(geografia, provincia, pichincha), filtro(tiempo, anio, '2023')])],
      [r1, r2, r6]).
ciega(c02, 'dame las ventas por mes de guayaquil',
      [i([tiempo-mes], [ventas-suma], [filtro(geografia, canton, guayaquil)])],
      [r1, r6]).
ciega(c03, 'Muéstrame el promedio de ventas por provincia',
      [i([geografia-provincia], [ventas-promedio], [])],
      [r6]).
ciega(c04, 'facturacion total del pais',
      [i([], [ventas-suma], []),
       i([geografia-pais], [ventas-suma], []),
       i([], [ventas-suma], [filtro(geografia, pais, ecuador)])],
      [r1, r2, r3, r5, r6]).
ciega(c05, '¿Cuál fue la venta promedio diaria en Cuenca?',
      [i([tiempo-dia], [ventas-promedio], [filtro(geografia, canton, cuenca)])],
      []).
ciega(c06, 'ventas anuales por canton en manabi',
      [i([tiempo-anio, geografia-canton], [ventas-suma], [filtro(geografia, provincia, manabi)])],
      [r1, r6]).
ciega(c07, '¿Cuánto facturó Santo Domingo en marzo?',
      [i([], [ventas-suma], [filtro(geografia, provincia, santo_domingo_de_los_tsachilas), filtro(tiempo, mes, '2023-03')]),
       i([], [ventas-suma], [filtro(geografia, canton, santo_domingo), filtro(tiempo, mes, '2023-03')])],
      [r1, r6]).
ciega(c08, 'Total vendido por provincia en diciembre',
      [i([geografia-provincia], [ventas-suma], [filtro(tiempo, mes, '2023-12')])],
      [r1, r6]).
ciega(c09, 'muestrame la media de ventas mensual en Loja',
      [i([tiempo-mes], [ventas-promedio], [filtro(geografia, provincia, loja)]),
       i([tiempo-mes], [ventas-promedio], [filtro(geografia, canton, loja_canton)])],
      [r6]).
ciega(c10, '¿Cuál es el monto vendido por día en Quito durante julio?',
      [i([tiempo-dia], [ventas-suma], [filtro(geografia, canton, distrito_metropolitano_de_quito), filtro(tiempo, mes, '2023-07')])],
      []).
ciega(c11, 'ventas totales Morona Santiago',
      [i([], [ventas-suma], [filtro(geografia, provincia, morona_santiago)])],
      [r1, r2, r5, r6]).
ciega(c12, 'Dame el total de ventas de Galápagos por mes',
      [i([tiempo-mes], [ventas-suma], [filtro(geografia, provincia, galapagos)])],
      [r1, r6]).
ciega(c13, '¿Qué cantón vendió más en El Oro?',
      [i([geografia-canton], [ventas-suma], [filtro(geografia, provincia, el_oro)])],
      [r1, r5, r6]).
ciega(c14, 'promedio de facturacion por canton',
      [i([geografia-canton], [ventas-promedio], [])],
      [r6]).
ciega(c15, 'Ventas diarias del Ecuador en enero',
      [i([tiempo-dia], [ventas-suma], [filtro(tiempo, mes, '2023-01')]),
       i([tiempo-dia], [ventas-suma], [filtro(geografia, pais, ecuador), filtro(tiempo, mes, '2023-01')])],
      []).
ciega(c16, '¿cuánto se vendió en Esmeraldas cada mes?',
      [i([tiempo-mes], [ventas-suma], [filtro(geografia, provincia, esmeraldas)]),
       i([tiempo-mes], [ventas-suma], [filtro(geografia, canton, esmeraldas_canton)])],
      [r1, r6]).
ciega(c17, 'lo vendido en ambato por dia',
      [i([tiempo-dia], [ventas-suma], [filtro(geografia, canton, ambato)])],
      []).
ciega(c18, 'Monto total de ventas por cantón en Tungurahua en agosto',
      [i([geografia-canton], [ventas-suma], [filtro(geografia, provincia, tungurahua), filtro(tiempo, mes, '2023-08')])],
      [r1, r6]).
ciega(c19, 'dame la media anual de ventas en Sto. Domingo de los Tsáchilas',
      [i([tiempo-anio], [ventas-promedio], [filtro(geografia, provincia, santo_domingo_de_los_tsachilas)])],
      [r6]).
% c20: el filtro deja un solo canton y un solo mes, asi que el promedio de
% r4 ya es el valor pedido (no hay que volver a agregar): r4 sirve.
ciega(c20, '¿Cuál fue el promedio de ventas en Machala en el mes de mayo?',
      [i([], [ventas-promedio], [filtro(geografia, canton, machala), filtro(tiempo, mes, '2023-05')])],
      [r4, r6]).
ciega(c21, 'VENTAS POR PROVINCIA',
      [i([geografia-provincia], [ventas-suma], [])],
      [r1, r2, r5, r6]).
ciega(c22, 'Facturación mensual de Santa Elena',
      [i([tiempo-mes], [ventas-suma], [filtro(geografia, provincia, santa_elena)]),
       i([tiempo-mes], [ventas-suma], [filtro(geografia, canton, santa_elena_canton)])],
      [r1, r6]).
ciega(c23, '¿Cuánto vendió Manta en total?',
      [i([], [ventas-suma], [filtro(geografia, canton, manta)])],
      [r1, r5, r6]).
ciega(c24, 'ventas promedio por mes en zamora chinchipe',
      [i([tiempo-mes], [ventas-promedio], [filtro(geografia, provincia, zamora_chinchipe)])],
      [r6]).
ciega(c25, 'Muéstrame el total vendido en Ibarra en febrero',
      [i([], [ventas-suma], [filtro(geografia, canton, ibarra), filtro(tiempo, mes, '2023-02')])],
      [r1, r6]).
% Fuera del alcance de los datos: ningun resumen debe servir.
ciega(c26, '¿Cuánto se vendió en Pichincha en 2022?', fuera, []).
ciega(c27, 'ventas por semana en Guayas', fuera, []).
ciega(c28, '¿Cuáles fueron los productos más vendidos en Cuenca?', fuera, []).
ciega(c29, 'Dame las ventas del sector comercio por provincia', fuera, []).
ciega(c30, '¿Quiénes son los clientes que más compraron en Quito?', fuera, []).
