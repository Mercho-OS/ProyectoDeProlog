:- encoding(utf8).
% catalogo.pl
% BASE DE CONOCIMIENTO: catalogo de resumenes ya preparados.
%
% resumen_base(Id, Descripcion, Dimensiones, Medidas)
%  Dimensiones: lista Dimension-Nivel
%  Medidas:     lista Medida-Funcion
%
% Los resumenes describen tablas reales calculadas a partir de las
% ventas declaradas al SRI en 2023 en las 24 provincias del Ecuador
% (version 2: catalogo nacional). Ver documentacion/FUENTES.md y
% scripts/preparar_datos.py, que genera los CSV en datos/procesados/.

resumen_base(r1, 'Ventas por mes y cantón',
             [tiempo-mes, geografia-canton],  [ventas-suma]).
resumen_base(r2, 'Ventas por año y provincia',
             [tiempo-anio, geografia-provincia], [ventas-suma]).
resumen_base(r3, 'Ventas totales por mes (Ecuador)',
             [tiempo-mes, geografia-pais],    [ventas-suma]).
resumen_base(r4, 'Venta promedio por mes y cantón',
             [tiempo-mes, geografia-canton],  [ventas-promedio]).
resumen_base(r5, 'Ventas acumuladas por cantón',
             [geografia-canton],              [ventas-suma]).
% Version 2: guarda la suma Y el numero de registros (conteo). Con los dos
% se calcula el promedio exacto en cualquier nivel (medidas.pl, derivada/3).
resumen_base(r6, 'Ventas y número de registros por mes y cantón',
             [tiempo-mes, geografia-canton],  [ventas-suma, ventas-conteo]).
