:- encoding(utf8).
/*  casos.pl
    ----------------------------------------------------------------------
    CASOS DE PRUEBA CON RESPUESTA CONOCIDA.

    caso(Etapa, Pregunta, Resumen, VeredictoEsperado, MotivoEsperado)

    - Etapa: antes   -> solo con el conocimiento base
             despues -> después de enseñar el nivel "trimestre"
               (tiempo: mes -> trimestre -> año)
    - MotivoEsperado es un PATRÓN: la explicación es correcta si alguno
      de los motivos de Prolog UNIFICA con él. Por ejemplo
      no(nivel_mas_fino(tiempo, _, _)) acepta cualquier par de niveles.

    Las respuestas esperadas se etiquetaron a mano, razonando sobre el
    significado de cada resumen, antes de ejecutar el sistema.

    Resúmenes:  r1 mes·cantón·suma      r2 año·provincia·suma
                r3 mes·país·suma        r4 mes·cantón·promedio
                r5 cantón·suma
*/

% p1: ventas por mes y provincia
caso(antes, p1, r1, si, si(sube(geografia, _, _, _))).
caso(antes, p1, r2, no, no(nivel_mas_fino(tiempo, _, _))).
caso(antes, p1, r3, no, no(nivel_mas_fino(geografia, _, _))).
caso(antes, p1, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p1, r5, no, no(falta_dimension(tiempo))).
% p2: ventas por año y provincia
caso(antes, p2, r1, si, si(sube(tiempo, _, _, _))).
caso(antes, p2, r2, si, si(mismo_nivel(tiempo, _))).
caso(antes, p2, r3, no, no(nivel_mas_fino(geografia, _, _))).
caso(antes, p2, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p2, r5, no, no(falta_dimension(tiempo))).
% p3: ventas totales por año
caso(antes, p3, r1, si, si(sube(tiempo, _, _, _))).
caso(antes, p3, r2, si, si(se_suma_todo(geografia, _))).
caso(antes, p3, r3, si, si(sube(tiempo, _, _, _))).
caso(antes, p3, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p3, r5, no, no(falta_dimension(tiempo))).
% p4: ventas por día y cantón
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
% p6: ventas por mes y cantón
caso(antes, p6, r1, si, si(mismo_nivel(geografia, _))).
caso(antes, p6, r2, no, no(nivel_mas_fino(tiempo, _, _))).
caso(antes, p6, r3, no, no(nivel_mas_fino(geografia, _, _))).
caso(antes, p6, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p6, r5, no, no(falta_dimension(tiempo))).
% p7: venta promedio por mes y cantón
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
% p9: ventas por país
caso(antes, p9, r1, si, si(sube(geografia, _, _, _))).
caso(antes, p9, r2, si, si(sube(geografia, _, _, _))).
caso(antes, p9, r3, si, si(se_suma_todo(tiempo, _))).
caso(antes, p9, r4, no, no(falta_medida(ventas, suma))).
caso(antes, p9, r5, si, si(sube(geografia, _, _, _))).
% p10: ventas por trimestre y provincia (nivel aún desconocido)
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
% p12: máximo de ventas por mes
caso(antes, p12, r1, no, no(falta_medida(ventas, maximo))).
caso(antes, p12, r2, no, no(falta_medida(ventas, maximo))).
caso(antes, p12, r3, no, no(falta_medida(ventas, maximo))).
caso(antes, p12, r4, no, no(falta_medida(ventas, maximo))).
caso(antes, p12, r5, no, no(falta_medida(ventas, maximo))).

% p10 después de aprender  mes -> trimestre -> año
caso(despues, p10, r1, si, si(sube(tiempo, mes, trimestre, _))).
caso(despues, p10, r2, no, no(nivel_mas_fino(tiempo, anio, trimestre))).
caso(despues, p10, r3, no, no(nivel_mas_fino(geografia, _, _))).
caso(despues, p10, r4, no, no(falta_medida(ventas, suma))).
caso(despues, p10, r5, no, no(falta_dimension(tiempo))).

%  Conocimiento que se enseña entre las dos etapas.
ensenanza([ nivel(tiempo, trimestre),
            jerarquia(mes, trimestre),
            jerarquia(trimestre, anio) ]).
