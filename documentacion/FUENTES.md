# Fuentes de datos

Los datos se descargaron el 2026-11-30. El 2026-12-03 se comprobó que cada
enlace sigue funcionando y que el archivo que entrega es idéntico (mismo
SHA-256) al guardado en el repositorio.

## 1. División Político-Administrativa 2026 (INEC)

- **Archivo:** `datos/originales/cdpa2026.xlsx` (129 401 bytes)
- **Descarga:** https://aplicaciones2.ecuadorencifras.gob.ec/SIN/descargas/cdpa2026.xlsx
- **Página:** https://aplicaciones2.ecuadorencifras.gob.ec/SIN/ (Sistema Integrado de Consultas de Clasificaciones y Nomenclaturas, enlace «CÓDIGOS DPA 2026 EXCEL»)
- **Institución:** Instituto Nacional de Estadística y Censos (INEC), Ecuador
- **Licencia:** no aparece ni en la página ni en el archivo.
- **Contenido:** códigos y nombres de provincias, cantones y parroquias. Hojas: `PROVINCIAS`, `CANTONES`, `PARROQUIAS` y `CODIGOS`.
- **Uso en el proyecto:** jerarquía cantón → provincia → país de las 24 provincias (222 cantones; se excluye la «Zona en estudio»), en `prolog/datos_dpa.pl`. Versión 1: solo Azuay, Cañar y Loja (38 cantones).

## 2. Ventas y compras 2023 (SRI)

- **Archivo:** `datos/originales/sri_ventas_2023.csv` (5 491 404 bytes)
- **Descarga:** https://www.sri.gob.ec/o/sri-portlet-biblioteca-alfresco-internet/descargar/ade6a4e3-42ab-4a42-a2c9-0280d9fba87b/sri_ventas_2023.csv
- **Página:** https://www.datosabiertos.gob.ec/dataset/ventas_compras-2023 (Portal de Datos Abiertos del Ecuador, conjunto «Ventas_Compras 2023»)
- **Institución:** Servicio de Rentas Internas (SRI)
- **Licencia:** Creative Commons Attribution (CC-BY), http://www.opendefinition.org/licenses/cc-by
- **Contenido:** valores declarados en el formulario 104 (IVA) por año, mes, provincia, cantón y sector económico (CIIU nivel 1); 47 996 filas.
- **Formato:** separador `|`, decimales con coma, codificación ISO-8859-1.
- **Uso en el proyecto:** `scripts/preparar_datos.py` toma 47 967 filas de las 24 provincias (columna `TOTAL_VENTAS`; se descartan 14 sin provincia y 15 sin sector) y calcula los resúmenes de `datos/procesados/`. Versión 1: 7 959 filas de Azuay, Cañar y Loja.

## 3. Diccionario de datos del SRI

- **Archivo:** `documentacion/SRI_Diccionario_Ventas.xlsx` (31 873 bytes)
- **Descarga:** https://www.sri.gob.ec/o/sri-portlet-biblioteca-alfresco-internet/descargar/1e06937a-4286-4835-bc5c-69c266713530/SRI_Diccionario_Ventas.xlsx
- **Página:** https://www.datosabiertos.gob.ec/dataset/ventas_compras-2023
- **Institución:** SRI. **Licencia:** CC-BY, la del conjunto.
- **Contenido:** significado de cada columna del dataset 2 (hojas «Hasta 2024» y «Desde 2025»). El programa no lo usa; sirve como documentación.

**Nota:** el servidor del SRI no responde a peticiones sin cabecera
`User-Agent`. Para descargar con curl hay que usar `curl -A "Mozilla/5.0" <URL>`.
