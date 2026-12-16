:- encoding(utf8).
% casos.pl
% CASOS DE PRUEBA CON RESPUESTA CONOCIDA.
%
% caso(Etapa, Pregunta, Resumen, VeredictoEsperado, MotivoEsperado)
%
% - Etapa: antes   -> solo con el conocimiento base
%         despues -> despues de ensenar el nivel "trimestre"
%           (tiempo: mes -> trimestre -> anio) y el nombre 'sto domingo'
% - MotivoEsperado es un PATRON: la explicacion es correcta si alguno
%  de los motivos de Prolog UNIFICA con el. Por ejemplo
%  no(nivel_mas_fino(tiempo, _, _)) acepta cualquier par de niveles.
%
% Las respuestas esperadas se etiquetaron a mano, razonando sobre el
% significado de cada resumen, antes de ejecutar el sistema.
%
% Resumenes:  r1 mes-canton-suma      r2 anio-provincia-suma
%            r3 mes-pais-suma        r4 mes-canton-promedio
%            r5 canton-suma          r6 mes-canton-suma+conteo (version 2)

% p1: ventas por mes y provincia
caso(antes, p1, r1, si, si(sube(geografia, _, _, _))).
caso(antes, p1, r2, no, no(nivel_mas_fino(tiempo, _, _))).
caso(antes, p1, r3, no, no(nivel_mas_fino(geografia, _, _))).
caso(antes, p1, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p1, r5, no, no(falta_dimension(tiempo))).
% p2: ventas por anio y provincia
caso(antes, p2, r1, si, si(sube(tiempo, _, _, _))).
caso(antes, p2, r2, si, si(mismo_nivel(tiempo, _))).
caso(antes, p2, r3, no, no(nivel_mas_fino(geografia, _, _))).
caso(antes, p2, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p2, r5, no, no(falta_dimension(tiempo))).
% p3: ventas totales por anio
caso(antes, p3, r1, si, si(sube(tiempo, _, _, _))).
caso(antes, p3, r2, si, si(se_suma_todo(geografia, _))).
caso(antes, p3, r3, si, si(sube(tiempo, _, _, _))).
caso(antes, p3, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p3, r5, no, no(falta_dimension(tiempo))).
% p4: ventas por dia y canton
caso(antes, p4, r1, no, no(nivel_mas_fino(tiempo, _, _))).
caso(antes, p4, r2, no, no(nivel_mas_fino(tiempo, _, _))).
caso(antes, p4, r3, no, no(nivel_mas_fino(tiempo, _, _))).
caso(antes, p4, r4, no, no(nivel_mas_fino(tiempo, _, _))).
caso(antes, p4, r5, no, no(falta_dimension(tiempo))).
% p5: ventas por producto
caso(antes, p5, r1, no, no(falta_dimension(producto))).
caso(antes, p5, r2, no, no(falta_dimension(producto))).
caso(antes, p5, r3, no, no(falta_dimension(producto))).
caso(antes, p5, r4, no, no(falta_dimension(producto))).
caso(antes, p5, r5, no, no(falta_dimension(producto))).
% p6: ventas por mes y canton
caso(antes, p6, r1, si, si(mismo_nivel(geografia, _))).
caso(antes, p6, r2, no, no(nivel_mas_fino(tiempo, _, _))).
caso(antes, p6, r3, no, no(nivel_mas_fino(geografia, _, _))).
caso(antes, p6, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p6, r5, no, no(falta_dimension(tiempo))).
% p7: venta promedio por mes y canton
caso(antes, p7, r1, no, no(falta_medida(ventas, promedio))).
caso(antes, p7, r2, no, no(falta_medida(ventas, promedio))).
caso(antes, p7, r3, no, no(falta_medida(ventas, promedio))).
caso(antes, p7, r4, si, si(mismo_nivel(tiempo, _))).
caso(antes, p7, r5, no, no(falta_medida(ventas, promedio))).
% p8: promedio de ventas por provincia
caso(antes, p8, r1, no, no(falta_medida(ventas, promedio))).
caso(antes, p8, r2, no, no(falta_medida(ventas, promedio))).
caso(antes, p8, r3, no, no(falta_medida(ventas, promedio))).
caso(antes, p8, r4, no, no(no_reagregable(ventas, promedio))).
caso(antes, p8, r5, no, no(falta_medida(ventas, promedio))).
% p9: ventas por pais
caso(antes, p9, r1, si, si(sube(geografia, _, _, _))).
caso(antes, p9, r2, si, si(sube(geografia, _, _, _))).
caso(antes, p9, r3, si, si(se_suma_todo(tiempo, _))).
caso(antes, p9, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p9, r5, si, si(sube(geografia, _, _, _))).
% p10: ventas por trimestre y provincia (nivel aun desconocido)
caso(antes, p10, r1, no, no(nivel_desconocido(trimestre))).
caso(antes, p10, r2, no, no(nivel_desconocido(trimestre))).
caso(antes, p10, r3, no, no(nivel_desconocido(trimestre))).
caso(antes, p10, r4, no, no(nivel_desconocido(trimestre))).
caso(antes, p10, r5, no, no(nivel_desconocido(trimestre))).
% p11: ventas totales
caso(antes, p11, r1, si, si(se_suma_todo(tiempo, _))).
caso(antes, p11, r2, si, si(se_suma_todo(tiempo, _))).
caso(antes, p11, r3, si, si(se_suma_todo(tiempo, _))).
caso(antes, p11, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p11, r5, si, si(se_suma_todo(geografia, _))).
% p12: maximo de ventas por mes
caso(antes, p12, r1, no, no(falta_medida(ventas, maximo))).
caso(antes, p12, r2, no, no(falta_medida(ventas, maximo))).
caso(antes, p12, r3, no, no(falta_medida(ventas, maximo))).
caso(antes, p12, r4, no, no(falta_medida(ventas, maximo))).
caso(antes, p12, r5, no, no(falta_medida(ventas, maximo))).

% p10 despues de aprender  mes -> trimestre -> anio
caso(despues, p10, r1, si, si(sube(tiempo, mes, trimestre, _))).
caso(despues, p10, r2, no, no(nivel_mas_fino(tiempo, anio, trimestre))).
caso(despues, p10, r3, no, no(nivel_mas_fino(geografia, _, _))).
caso(despues, p10, r4, no, no(falta_medida(ventas, suma))).
caso(despues, p10, r5, no, no(falta_dimension(tiempo))).

% Version 2. MEDIDAS DERIVADAS: el resumen r6 guarda suma y conteo, asi
% que el promedio se calcula como suma / conteo en cualquier nivel.
caso(antes, p1,  r6, si, si(sube(geografia, canton, provincia, _))).
caso(antes, p2,  r6, si, si(sube(tiempo, mes, anio, _))).
caso(antes, p3,  r6, si, si(sube(tiempo, mes, anio, _))).
caso(antes, p4,  r6, no, no(nivel_mas_fino(tiempo, mes, dia))).
caso(antes, p5,  r6, no, no(falta_dimension(producto))).
caso(antes, p6,  r6, si, si(mismo_nivel(geografia, canton))).
caso(antes, p7,  r6, si, si(medida_derivada(ventas, promedio, _, false))).
caso(antes, p8,  r6, si, si(medida_derivada(ventas, promedio, _, true))).
caso(antes, p9,  r6, si, si(sube(geografia, canton, pais, _))).
caso(antes, p10, r6, no, no(nivel_desconocido(trimestre))).
caso(antes, p11, r6, si, si(se_suma_todo(tiempo, mes))).
caso(antes, p12, r6, no, no(falta_medida(ventas, maximo))).
caso(despues, p10, r6, si, si(sube(tiempo, mes, trimestre, _))).

% Version 2. FILTROS. Un filtro se puede aplicar si el resumen tiene esa
% dimension al nivel del filtro o a uno mas fino.
% p13: ventas por mes en Azuay
caso(antes, p13, r1, si, si(filtro_aplica(geografia, canton, provincia, azuay, _))).
caso(antes, p13, r2, no, no(nivel_mas_fino(tiempo, anio, mes))).
caso(antes, p13, r3, no, no(filtro_nivel_grueso(geografia, pais, provincia, azuay))).
caso(antes, p13, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p13, r5, no, no(falta_dimension(tiempo))).
caso(antes, p13, r6, si, si(filtro_aplica(geografia, canton, provincia, azuay, _))).
% p14: ventas por anio en el canton Cuenca
caso(antes, p14, r1, si, si(filtro_mismo_nivel(geografia, canton, cuenca))).
caso(antes, p14, r2, no, no(filtro_nivel_grueso(geografia, provincia, canton, cuenca))).
caso(antes, p14, r3, no, no(filtro_nivel_grueso(geografia, pais, canton, cuenca))).
caso(antes, p14, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p14, r5, no, no(falta_dimension(tiempo))).
caso(antes, p14, r6, si, si(filtro_mismo_nivel(geografia, canton, cuenca))).
% p15: ventas totales en enero
caso(antes, p15, r1, si, si(filtro_mismo_nivel(tiempo, mes, '2023-01'))).
caso(antes, p15, r2, no, no(filtro_nivel_grueso(tiempo, anio, mes, '2023-01'))).
caso(antes, p15, r3, si, si(filtro_mismo_nivel(tiempo, mes, '2023-01'))).
caso(antes, p15, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p15, r5, no, no(filtro_sin_dimension(tiempo, '2023-01'))).
caso(antes, p15, r6, si, si(filtro_mismo_nivel(tiempo, mes, '2023-01'))).
% p16: venta promedio por canton en la provincia de Loja (filtro + derivada)
caso(antes, p16, r1, no, no(falta_medida(ventas, promedio))).
caso(antes, p16, r2, no, no(nivel_mas_fino(geografia, provincia, canton))).
caso(antes, p16, r3, no, no(nivel_mas_fino(geografia, pais, canton))).
caso(antes, p16, r4, no, no(no_reagregable(ventas, promedio))).
caso(antes, p16, r5, no, no(falta_medida(ventas, promedio))).
caso(antes, p16, r6, si, si(medida_derivada(ventas, promedio, _, true))).
% p17: ventas por mes en Sto. Domingo (nombre aun desconocido)
caso(antes, p17, r1, no, no(valor_desconocido(_))).
caso(antes, p17, r2, no, no(valor_desconocido(_))).
caso(antes, p17, r3, no, no(valor_desconocido(_))).
caso(antes, p17, r4, no, no(valor_desconocido(_))).
caso(antes, p17, r5, no, no(valor_desconocido(_))).
caso(antes, p17, r6, no, no(valor_desconocido(_))).
% p18: ventas por provincia en 2023
caso(antes, p18, r1, si, si(filtro_aplica(tiempo, mes, anio, '2023', _))).
caso(antes, p18, r2, si, si(filtro_mismo_nivel(tiempo, anio, '2023'))).
caso(antes, p18, r3, no, no(nivel_mas_fino(geografia, pais, provincia))).
caso(antes, p18, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p18, r5, no, no(filtro_sin_dimension(tiempo, '2023'))).
caso(antes, p18, r6, si, si(filtro_aplica(tiempo, mes, anio, '2023', _))).

% p17 despues de aprender que "sto domingo" es Santo Domingo de los Tsachilas
caso(despues, p17, r1, si, si(filtro_aplica(geografia, canton, provincia, santo_domingo_de_los_tsachilas, _))).
caso(despues, p17, r2, no, no(nivel_mas_fino(tiempo, anio, mes))).
caso(despues, p17, r3, no, no(filtro_nivel_grueso(geografia, pais, provincia, _))).
caso(despues, p17, r4, no, no(falta_medida(ventas, suma))).
caso(despues, p17, r5, no, no(falta_dimension(tiempo))).
caso(despues, p17, r6, si, si(filtro_aplica(geografia, canton, provincia, santo_domingo_de_los_tsachilas, _))).

%  Conocimiento que se ensena entre las dos etapas.
ensenanza([ nivel(tiempo, trimestre),
            jerarquia(mes, trimestre),
            jerarquia(trimestre, anio),
            alias('sto domingo', 'santo domingo de los tsachilas') ]).
