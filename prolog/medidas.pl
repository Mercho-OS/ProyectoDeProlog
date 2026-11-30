:- encoding(utf8).
/*  medidas.pl
    ----------------------------------------------------------------------
    BASE DE CONOCIMIENTO: medidas y funciones de agregación.

    Un resumen guarda medidas ya agregadas (por ejemplo, la SUMA de las
    ventas por mes y cantón). Si la pregunta pide un nivel más grueso
    (provincia en vez de cantón), hay que volver a agregar esos valores.
    Eso solo da el resultado exacto con algunas funciones:

      suma de sumas        = suma total        -> exacto
      suma de conteos      = conteo total      -> exacto
      máximo de máximos    = máximo total      -> exacto
      mínimo de mínimos    = mínimo total      -> exacto
      promedio de promedios != promedio total  -> NO exacto
      conteo distinto      -> NO se puede sumar (habría repetidos)
*/

%  medida(Nombre): medidas numéricas que existen en los datos.
medida(ventas).            % monto de ventas en dólares (SRI)

%  funcion(Nombre): funciones de agregación conocidas.
funcion(suma).
funcion(conteo).
funcion(maximo).
funcion(minimo).
funcion(promedio).
funcion(conteo_distinto).

%  reagregable(Funcion): el resultado se puede volver a agregar sin
%  perder exactitud.
reagregable(suma).
reagregable(conteo).
reagregable(maximo).
reagregable(minimo).
