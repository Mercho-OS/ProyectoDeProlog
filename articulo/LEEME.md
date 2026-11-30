# Artículo (Entregable 1)

Short paper en la plantilla **oficial de Word de Springer LNCS**
(`splnproc2510`), escrito según las secciones 5.1 a 5.4 del enunciado.

| Archivo | Qué es |
|---|---|
| `PF_PD5_Merchan_Maldonado_Rojas.docx` | El artículo. **Este es el archivo que hay que completar y entregar en PDF.** |
| `BORRADOR_PF_PD5_Merchan_Maldonado_Rojas.pdf` | Vista previa: 8 páginas con referencias, más el anexo. |
| `figuras/arquitectura.png` y `figuras/arquitectura.py` | Figura 1 y el script que la genera (el paquete de reproducción pide ambos). |
| `generar_articulo.py` | Script que armó el `.docx` a partir de la plantilla oficial. |

## Qué falta completar (marcado como [PENDIENTE] en el .docx)

| Dónde | Qué |
|---|---|
| Nota al pie 1 (sección 4) | El enlace al video. |
| Tabla 2 (evidencia), columna «Minuto» | El minuto del video en que se demuestra cada característica. |
| Figura 3 | Reemplazar el recuadro punteado por la captura de la pestaña **Consulta** con la pregunta «¿Cuánto se vendió por mes y provincia?». Usar *Insertar → Imágenes* y luego borrar el recuadro. |
| Anexo final | La declaración de uso de IA, cuando el docente publique la sección 8. |

## Reglas para editar

- **Editar directamente el `.docx` en Word.** No vuelvan a ejecutar
  `generar_articulo.py`, porque sobrescribe el archivo y se pierden los cambios.
- No modifiquen márgenes, fuentes ni estilos; el enunciado lo prohíbe (5.1).
  Para texto nuevo usen los estilos de la plantilla: `Normal`, `p1a` para el
  primer párrafo después de un título, `heading1` y `heading2`.
- **Extensión:** hoy son exactamente 8 páginas con las referencias. Cualquier
  texto que agreguen debe compensarse recortando otro, o el artículo pasará
  de 8 páginas.
- Si Word subraya todo en rojo es porque la plantilla viene en inglés. Se
  arregla con *Revisar → Idioma → Español* sobre todo el texto.
- **Números de línea de la Tabla 2:** corresponden al código actual del
  repositorio. Si alguien edita un `.pl`, hay que actualizarlos (ver
  `docs/EVIDENCIA.md`).
- **Referencias:** las 17 se verificaron contra su DOI (Crossref) o su ISBN
  (Open Library o la editorial). Si agregan otra, verifíquenla también: la
  sección 5.3 considera falta de integridad una referencia con datos falsos.
- **Para entregar:** *Archivo → Exportar → PDF* con el nombre
  `PF_PD5_Merchan_Maldonado_Rojas.pdf`.
