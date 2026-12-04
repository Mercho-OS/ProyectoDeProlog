:- encoding(utf8).
% preguntas.pl
% BASE DE CONOCIMIENTO: preguntas de negocio de ejemplo.
%
% pregunta(Id, Texto, Dimensiones, Medidas)
% El texto es el que escribiria un usuario; las dimensiones y medidas
% son su significado. pruebas/evaluar.pl comprueba ademas que la
% gramatica DCG (parser.pl) obtiene ese mismo significado del texto.

pregunta(p1,  'Cuanto se vendio por mes y provincia?',
         [tiempo-mes, geografia-provincia], [ventas-suma]).
pregunta(p2,  'Ventas por anio y provincia',
         [tiempo-anio, geografia-provincia], [ventas-suma]).
pregunta(p3,  'Ventas totales por anio',
         [tiempo-anio], [ventas-suma]).
pregunta(p4,  'Ventas por dia y canton',
         [tiempo-dia, geografia-canton], [ventas-suma]).
pregunta(p5,  'Ventas por producto',
         [producto-producto], [ventas-suma]).
pregunta(p6,  'Ventas por mes y canton',
         [tiempo-mes, geografia-canton], [ventas-suma]).
pregunta(p7,  'Venta promedio por mes y canton',
         [tiempo-mes, geografia-canton], [ventas-promedio]).
pregunta(p8,  'Promedio de ventas por provincia',
         [geografia-provincia], [ventas-promedio]).
pregunta(p9,  'Ventas por pais',
         [geografia-pais], [ventas-suma]).
pregunta(p10, 'Ventas por trimestre y provincia',
         [tiempo-trimestre, geografia-provincia], [ventas-suma]).
pregunta(p11, 'Ventas totales',
         [], [ventas-suma]).
pregunta(p12, 'Maximo de ventas por mes',
         [tiempo-mes], [ventas-maximo]).
