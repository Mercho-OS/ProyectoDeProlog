# Artículo (Entregable 1)

El artículo está completo, en dos formatos:

| Archivo | Qué es |
|---|---|
| `articulo/PF_PD5_Merchan_Maldonado_Rojas.pdf` | Versión de entrega (sección 7 del enunciado). |
| `articulo/PF_PD5_Merchan_Maldonado_Rojas_anexo_IA.docx` | Fuente editable en Word, con el anexo de IA. |

Es un short paper en la plantilla **oficial de Word de Springer LNCS**
(`splnproc2510`), escrito según las secciones 5.1 a 5.4 del enunciado. Ocupa 8
páginas con las referencias, más el anexo de IA, que no cuenta en la extensión.

- **Versión 2 (examen supletorio):** el artículo describe las cuatro mejoras
  (catálogo nacional, filtros, medidas derivadas y prueba ciega) y los
  resultados nuevos: 120 casos, Tabla 1 con r6, Tabla 2 con los predicados
  nuevos, Tabla 3 con la línea base de 86/120, el párrafo de la prueba ciega
  (sección 5) y Tabla 4 con el error del promedio derivado.
- **Video de funcionamiento:** la nota al pie 1 todavía enlaza el video de la
  versión 1 (https://youtu.be/mJUq6I2kNJQ). Al grabar el video de la versión 2
  hay que cambiar el enlace y llenar la columna «Minuto» de la Tabla 2, que
  ahora tiene «—».
- **Prompts y respuestas del anexo de IA:** `documentacion/ANEXO_IA.md`.
- **Figuras:** también están como imágenes sueltas en `articulo/figuras/`:
  `arquitectura.png` (Figura 1) e `interfaz.png` (Figura 3, captura de la
  pestaña Consulta para «Venta promedio por cantón en la provincia de Loja»).
  Se puede repetir abriendo
  `http://localhost:8501/?pregunta=Venta promedio por cantón en la provincia de Loja`.

## Si hay que volver a editarlo

- Editar el `.docx` en Word, sin modificar márgenes, fuentes ni estilos
  (sección 5.1), y volver a exportar el PDF con *Archivo → Exportar → PDF* y el
  nombre `PF_PD5_Merchan_Maldonado_Rojas.pdf`.
- **Extensión:** son exactamente 8 páginas con las referencias. Si se agrega
  texto, hay que compensarlo recortando otro.
- **Números de línea de la Tabla 2:** corresponden al código actual del
  repositorio. Si se edita un `.pl`, hay que actualizarlos (ver
  `documentacion/EVIDENCIA.md`).
- **Referencias:** son 18 y todas están verificadas. Los 13 DOI se comprobaron
  en doi.org, los 3 ISBN en Open Library y las 2 fuentes de datos (INEC y SRI,
  referencias 17 y 18) con su enlace. En la versión 2 se quitó la de Datalog
  (Ceri et al.) para ganar espacio. Las 2 de datos no cuentan entre las 10
  certificadas que exige el enunciado.
