:- encoding(utf8).
% preguntas_ciegas_b.pl
% PRUEBA CIEGA, CONJUNTO B (validacion): 30 preguntas nuevas.
%
% - Las escribio un segundo subagente (rol: periodista de datos) sin
%   acceso al codigo, DESPUES de congelar el codigo corregido con la
%   etiqueta git prueba-ciega-b.
% - Las etiquetas se escribieron a mano, razonando sobre el significado,
%   y se guardaron en git ANTES de ejecutar. Se evalua una sola vez.
%
% Mismo formato y convenciones que preguntas_ciegas_a.pl:
% ciegas(Id, Texto, Interpretaciones, Sirven)
%  - Un filtro de tiempo exige que el resumen tenga la dimension tiempo.
%  - "por dia" pide el nivel dia, que ningun resumen tiene.
%  - Si la persona escribe mal una palabra ("promedo"), la etiqueta es lo
%    que quiso decir.
%
% Resumenes:  r1 mes-canton-suma      r2 anio-provincia-suma
%            r3 mes-pais-suma        r4 mes-canton-promedio
%            r5 canton-suma          r6 mes-canton-suma+conteo

ciega(b01, '¿Cuánto vendió en total la provincia de Manabí durante 2023?',
      [i([], [ventas-suma], [filtro(geografia, provincia, manabi), filtro(tiempo, anio, '2023')])],
      [r1, r2, r6]).
ciega(b02, 'ventas promedio por mes en Loja',
      [i([tiempo-mes], [ventas-promedio], [filtro(geografia, provincia, loja)]),
       i([tiempo-mes], [ventas-promedio], [filtro(geografia, canton, loja_canton)])],
      [r6]).
ciega(b03, 'Dame el total de ingresos por ventas de cada provincia',
      [i([geografia-provincia], [ventas-suma], [])],
      [r1, r2, r5, r6]).
ciega(b04, 'cuanto se vendio en Galápagos mes a mes',
      [i([tiempo-mes], [ventas-suma], [filtro(geografia, provincia, galapagos)])],
      [r1, r6]).
ciega(b05, '¿Cuál fue el monto promedio de ventas por cantón en la provincia de Pichincha?',
      [i([geografia-canton], [ventas-promedio], [filtro(geografia, provincia, pichincha)])],
      [r6]).
ciega(b06, 'Quiero saber lo recaudado por ventas a nivel nacional en marzo de 2023',
      [i([], [ventas-suma], [filtro(tiempo, mes, '2023-03')]),
       i([], [ventas-suma], [filtro(tiempo, mes, '2023-03'), filtro(tiempo, anio, '2023')]),
       i([geografia-pais], [ventas-suma], [filtro(tiempo, mes, '2023-03')]),
       i([geografia-pais], [ventas-suma], [filtro(tiempo, mes, '2023-03'), filtro(tiempo, anio, '2023')])],
      [r1, r3, r6]).
ciega(b07, 'suma de ventas por canton en morona santiago',
      [i([geografia-canton], [ventas-suma], [filtro(geografia, provincia, morona_santiago)])],
      [r1, r5, r6]).
ciega(b08, '¿Cuánto se vendió en Samborondón en diciembre?',
      [i([], [ventas-suma], [filtro(geografia, canton, samborondon), filtro(tiempo, mes, '2023-12')])],
      [r1, r6]).
ciega(b09, 'ventas diarias de Cuenca',
      [i([tiempo-dia], [ventas-suma], [filtro(geografia, canton, cuenca)])],
      []).
ciega(b10, 'Muéstrame la media de ventas mensual de todo el país',
      [i([tiempo-mes], [ventas-promedio], []),
       i([tiempo-mes, geografia-pais], [ventas-promedio], []),
       i([tiempo-mes], [ventas-promedio], [filtro(geografia, pais, ecuador)])],
      [r6]).
ciega(b11, 'total ventas Guayaquil 2023',
      [i([], [ventas-suma], [filtro(geografia, canton, guayaquil), filtro(tiempo, anio, '2023')])],
      [r1, r6]).
ciega(b12, '¿Cuál es el promedio de ventas en cada cantón de Orellana?',
      [i([geografia-canton], [ventas-promedio], [filtro(geografia, provincia, orellana)])],
      [r6]).
ciega(b13, 'ventas de Ecuador en 2022 comparadas con 2023', fuera, []).
ciega(b14, '¿Cuánto vendió el cantón Pedro Moncayo, en Pichincha, mes por mes?',
      [i([tiempo-mes], [ventas-suma], [filtro(geografia, canton, pedro_moncayo)]),
       i([tiempo-mes], [ventas-suma], [filtro(geografia, canton, pedro_moncayo), filtro(geografia, provincia, pichincha)])],
      [r1, r6]).
ciega(b15, 'monto total de ventas por año en Sucumbíos',
      [i([tiempo-anio], [ventas-suma], [filtro(geografia, provincia, sucumbios)])],
      [r1, r2, r6]).
ciega(b16, 'lo que se vendio en Esmeraldas en julio',
      [i([], [ventas-suma], [filtro(geografia, provincia, esmeraldas), filtro(tiempo, mes, '2023-07')]),
       i([], [ventas-suma], [filtro(geografia, canton, esmeraldas_canton), filtro(tiempo, mes, '2023-07')])],
      [r1, r6]).
ciega(b17, 'Necesito las ventas por hora del día en Quito', fuera, []).
ciega(b18, '¿En promedio cuánto se vendió cada día en Santa Elena?',
      [i([tiempo-dia], [ventas-promedio], [filtro(geografia, provincia, santa_elena)]),
       i([tiempo-dia], [ventas-promedio], [filtro(geografia, canton, santa_elena_canton)])],
      []).
ciega(b19, 'ventas totales por provincias en el mes de agosto',
      [i([geografia-provincia], [ventas-suma], [filtro(tiempo, mes, '2023-08')])],
      [r1, r6]).
ciega(b20, '¿Cuánto vendieron las personas naturales frente a las sociedades en Tungurahua?', fuera, []).
ciega(b21, 'promedo de ventas en Zamora Chinchipe por mes',
      [i([tiempo-mes], [ventas-promedio], [filtro(geografia, provincia, zamora_chinchipe)])],
      [r6]).
ciega(b22, 'ingresos por ventas mensualmente en el cantón Chordeleg',
      [i([tiempo-mes], [ventas-suma], [filtro(geografia, canton, chordeleg)])],
      [r1, r6]).
ciega(b23, '¿Cuál fue la suma de ventas de todo el Ecuador en 2023?',
      [i([], [ventas-suma], [filtro(tiempo, anio, '2023')]),
       i([], [ventas-suma], [filtro(geografia, pais, ecuador), filtro(tiempo, anio, '2023')])],
      [r1, r2, r3, r6]).
ciega(b24, 'ventas semanales en Ambato', fuera, []).
ciega(b25, 'Dame el total vendido en Isabela, Galápagos, en enero',
      [i([], [ventas-suma], [filtro(geografia, canton, isabela), filtro(tiempo, mes, '2023-01')]),
       i([], [ventas-suma], [filtro(geografia, canton, isabela), filtro(geografia, provincia, galapagos), filtro(tiempo, mes, '2023-01')])],
      [r1, r6]).
ciega(b26, '¿Cuánto se vendió de combustibles en El Oro?', fuera, []).
ciega(b27, 'monto de ventas por cantones de Bolívar día a día',
      [i([geografia-canton, tiempo-dia], [ventas-suma], [filtro(geografia, provincia, bolivar)])],
      []).
ciega(b28, 'ventas en Pastaza en febrero por canton',
      [i([geografia-canton], [ventas-suma], [filtro(geografia, provincia, pastaza), filtro(tiempo, mes, '2023-02')])],
      [r1, r6]).
ciega(b29, '¿Cuál es el promedio anual de ventas de la provincia de Carchi?',
      [i([tiempo-anio], [ventas-promedio], [filtro(geografia, provincia, carchi)])],
      [r6]).
ciega(b30, 'cuanto crecieron las ventas de Imbabura respecto al 2021', fuera, []).
