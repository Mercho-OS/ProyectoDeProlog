:- encoding(utf8).
% preguntas.pl
% BASE DE CONOCIMIENTO: preguntas de negocio de ejemplo.
%
% pregunta(Id, Texto, Dimensiones, Medidas, Filtros)
% El texto es el que escribiria un usuario; las dimensiones, medidas y
% filtros (version 2) son su significado. pruebas/evaluar.pl comprueba ademas que la
% gramatica DCG (parser.pl) obtiene ese mismo significado del texto.

pregunta(p1,  'Cuanto se vendio por mes y provincia?',
         [tiempo-mes, geografia-provincia], [ventas-suma], []).
pregunta(p2,  'Ventas por anio y provincia',
         [tiempo-anio, geografia-provincia], [ventas-suma], []).
pregunta(p3,  'Ventas totales por anio',
         [tiempo-anio], [ventas-suma], []).
pregunta(p4,  'Ventas por dia y canton',
         [tiempo-dia, geografia-canton], [ventas-suma], []).
pregunta(p5,  'Ventas por producto',
         [producto-producto], [ventas-suma], []).
pregunta(p6,  'Ventas por mes y canton',
         [tiempo-mes, geografia-canton], [ventas-suma], []).
pregunta(p7,  'Venta promedio por mes y canton',
         [tiempo-mes, geografia-canton], [ventas-promedio], []).
pregunta(p8,  'Promedio de ventas por provincia',
         [geografia-provincia], [ventas-promedio], []).
pregunta(p9,  'Ventas por pais',
         [geografia-pais], [ventas-suma], []).
pregunta(p10, 'Ventas por trimestre y provincia',
         [tiempo-trimestre, geografia-provincia], [ventas-suma], []).
pregunta(p11, 'Ventas totales',
         [], [ventas-suma], []).
pregunta(p12, 'Maximo de ventas por mes',
         [tiempo-mes], [ventas-maximo], []).

% Version 2: preguntas con FILTROS (y una con medida derivada).
pregunta(p13, 'Ventas por mes en Azuay',
         [tiempo-mes], [ventas-suma], [filtro(geografia, provincia, azuay)]).
pregunta(p14, 'Ventas por anio en el canton Cuenca',
         [tiempo-anio], [ventas-suma], [filtro(geografia, canton, cuenca)]).
pregunta(p15, 'Ventas totales en enero',
         [], [ventas-suma], [filtro(tiempo, mes, '2023-01')]).
pregunta(p16, 'Venta promedio por canton en la provincia de Loja',
         [geografia-canton], [ventas-promedio], [filtro(geografia, provincia, loja)]).
pregunta(p17, 'Ventas por mes en Sto. Domingo',
         [tiempo-mes], [ventas-suma], [filtro(geografia, provincia, santo_domingo_de_los_tsachilas)]).
pregunta(p18, 'Ventas por provincia en 2023',
         [geografia-provincia], [ventas-suma], [filtro(tiempo, anio, '2023')]).
