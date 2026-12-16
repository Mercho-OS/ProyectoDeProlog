:- encoding(utf8).
% medidas.pl
% BASE DE CONOCIMIENTO: medidas y funciones de agregacion.
%
% Un resumen guarda medidas ya agregadas (por ejemplo, la SUMA de las
% ventas por mes y canton). Si la pregunta pide un nivel mas grueso
% (provincia en vez de canton), hay que volver a agregar esos valores.
% Eso solo da el resultado exacto con algunas funciones:
%
%  suma de sumas        = suma total        -> exacto
%  suma de conteos      = conteo total      -> exacto
%  maximo de maximos    = maximo total      -> exacto
%  minimo de minimos    = minimo total      -> exacto
%  promedio de promedios != promedio total  -> NO exacto
%  conteo distinto      -> NO se puede sumar (habria repetidos)

%  medida(Nombre): medidas numericas que existen en los datos.
medida(ventas).            % monto de ventas en dolares (SRI)

%  funcion(Nombre): funciones de agregacion conocidas.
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

%  derivada(Funcion, Componentes, Formula)
%   MEDIDAS DERIVADAS (version 2): una funcion que no se puede volver a
%   agregar puede calcularse de forma EXACTA a partir de otras que si se
%   pueden. El promedio de promedios se equivoca, pero
%     promedio total = suma total / conteo total
%   y la suma y el conteo si se reagregan sin perder exactitud.
derivada(promedio, [suma, conteo], 'suma / conteo').
