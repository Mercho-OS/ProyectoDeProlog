# PD5 · ¿Este resumen sirve para responder esta pregunta?

Proyecto final de ** Programación Declarativa (ICC505)**, Universidad del Azuay, 2026.
Integrantes: Hernan Andres Merchan Rodriguez, Alan Daniel Maldonado Correa y Marco Rafael Rojas Vintimilla.

Dado un catálogo de **resúmenes ya preparados** (tablas agregadas de ventas) y una
**pregunta de negocio en español**, el sistema decide en **SWI-Prolog** si cada
resumen sirve para responderla y **explica por qué sí o por qué no**. Por ejemplo,
un resumen por *mes y cantón* sirve para preguntar por *año y provincia*, porque
los meses se juntan en años y los cantones en provincias. En cambio, no sirve
para preguntar por *producto*, porque esa dimensión no está en el resumen.

## Arquitectura

```
┌──────────────────────┐  HTTP/JSON  ┌────────────────────────┐   consulta   ┌─────────────────────────────┐
│ Interfaz (Streamlit) │ ──────────▶ │ Servidor SWI-Prolog    │ ───────────▶ │ Base de conocimiento (.pl)  │
│ interfaz/app.py      │ ◀────────── │ prolog/servidor.pl     │ ◀─────────── │ jerarquías, catálogo, datos │
│ solo captura/muestra │             │ reglas, DCG, meta-int. │              │ + aprendido.db (persistente)│
└──────────────────────┘             └────────────────────────┘              └─────────────────────────────┘
```

Toda la lógica (decisión, explicación, interpretación del texto y aprendizaje)
está en los archivos `.pl`. La interfaz solo envía la pregunta y muestra lo que
responde Prolog.

## Requisitos (versiones usadas)

| Software | Versión |
|---|---|
| SWI-Prolog | 10.0.2 (x64, Windows) |
| Python | 3.11.9 |
| streamlit / requests / openpyxl | 1.67.0 / 2.34.2 / 3.1.5 (`requirements.txt`) |

## Instalación

1. **Descargar el proyecto**
   ```
   git clone https://github.com/Mercho-OS/ProyectoDeProlog.git
   cd ProyectoDeProlog
   ```
2. **Instalar SWI-Prolog** (versión 9 o superior) desde
   https://www.swi-prolog.org/download/stable. En Windows conviene marcar la
   opción del instalador que agrega `swipl` al PATH. Si no se agrega,
   `iniciar.bat` lo busca en `C:\Program Files\swiplin`. Para comprobar la
   instalación: `swipl --version`.
3. **Instalar Python** 3.10 o superior y las librerías:
   ```
   python -m pip install -r requirements.txt
   ```
   Si pip falla con `CERTIFICATE_VERIFY_FAILED` (redes con inspección SSL),
   agregar `--use-feature=truststore`.

No hace falta preparar los datos: el repositorio ya incluye los hechos
generados (`prolog/datos_dpa.pl`) y los resúmenes en `datos/procesados/`.

## Ejecución

**Windows:** doble clic en `iniciar.bat`. Abre el servidor Prolog en una
ventana aparte y la interfaz en el navegador (http://localhost:8501).

**Cualquier sistema:** en dos terminales, desde la carpeta del proyecto:
```
swipl prolog/servidor.pl                 # 1. servidor Prolog en http://localhost:8085
python -m streamlit run interfaz/app.py  # 2. interfaz en http://localhost:8501
```
El servidor debe quedar abierto mientras se usa la interfaz. Para detenerlo,
cerrar su ventana o pulsar `Ctrl+C` y luego `halt.` en la terminal.

## Uso de la interfaz

| Pestaña | Para qué sirve |
|---|---|
| **Consulta** | Escribir una pregunta en español (por ejemplo «¿Cuánto se vendió por mes y provincia?») o elegir un ejemplo y pulsar **Consultar**. Prolog interpreta la pregunta y muestra cada resumen del catálogo como **Sirve** o **No sirve**, con los motivos, el veredicto de la línea base y el árbol de prueba. |
| **Catálogo** | Muestra los resúmenes disponibles, las jerarquías (día → mes → año, cantón → provincia → país) y qué funciones de agregación se pueden reagregar. |
| **Aprendizaje** | Enseñar al sistema un nivel nuevo (por ejemplo `trimestre` en *tiempo*), una relación de jerarquía (`mes` se agrega en `trimestre`) o un resumen nuevo. Lo aprendido se guarda en `prolog/aprendido.db` y se conserva al reiniciar el servidor. **Olvidar todo lo aprendido** deja el sistema como al inicio. |
| **Evaluación** | Ejecuta los 65 casos de prueba en Prolog y muestra las métricas frente a la línea base y la comprobación numérica con los datos del SRI. |

Ejemplo del ciclo de aprendizaje:
1. En **Consulta**, preguntar «Ventas por trimestre y provincia». El sistema responde que no conoce el nivel *trimestre*.
2. En **Aprendizaje**, guardar el nivel `trimestre` en la dimensión *tiempo* y las relaciones `mes → trimestre` y `trimestre → año`.
3. Reiniciar el servidor Prolog.
4. Repetir la pregunta: ahora el resumen r1 (mes y cantón) sirve, porque cada mes se agrega en su trimestre.

**Consola de Prolog** (sin interfaz): `swipl prolog/cargar.pl`. Las consultas de
ejemplo están en `documentacion/EVIDENCIA.md`, por ejemplo `?- se_agrega_en(dia, X).`

## Reproducir los resultados del artículo

Ejecutar desde la carpeta del proyecto, en este orden:

```
python scripts/preparar_datos.py        # 1. datos originales -> prolog/datos_dpa.pl y datos/procesados/*.csv
python scripts/verificar_exactitud.py   # 2. comprobación numérica -> resultados/exactitud.csv
swipl pruebas/evaluar.pl                 # 3. casos de prueba vs línea base -> resultados/*.csv
swipl -g run_tests -t halt pruebas/test_reglas.pl   # 4. 21 pruebas unitarias (plunit)
```

Resultados obtenidos (65 casos: 60 con el conocimiento base y 5 después de
aprender *trimestre*):

| Método | Exactitud | Precisión | Sensibilidad | F1 | Explicación correcta |
|---|---|---|---|---|---|
| Reglas en Prolog | 1.000 (65/65) | 1.000 | 1.000 | 1.000 | 1.000 (65/65) |
| Línea base (coincidencia exacta) | 0.785 (51/65) | 1.000 | 0.176 | 0.299 | 0 (no explica) |

Comprobación numérica con los datos del SRI (`resultados/exactitud.csv`):
- Reagregar la **suma** del resumen por mes y cantón da exactamente el total por
  provincia, en las tres provincias.
- Promediar los **promedios** se equivoca entre −10,5 % y −27 %. Eso respalda la
  regla de que un promedio no se puede reagregar.

**Limitación:** los casos de prueba los diseñó y etiquetó el propio equipo, a
mano y antes de ejecutar el sistema. El 100 % mide que las reglas cumplen la
especificación; no mide su desempeño frente a preguntas o catálogos desconocidos.

## Estructura

```
prolog/
  cargar.pl         carga todo el sistema
  jerarquias.pl     dimensiones, niveles y jerarquías (hechos)
  datos_dpa.pl      38 cantones, 3 provincias y 12 meses reales (GENERADO)
  medidas.pl        medidas y funciones reagregables (hechos)
  catalogo.pl       5 resúmenes (hechos)
  preguntas.pl      12 preguntas de ejemplo (hechos)
  reglas.pl         decisión, recursividad, consultas
  linea_base.pl     regla simple para comparar
  explicacion.pl    motivos -> texto en español
  parser.pl         gramática DCG (texto -> dimensiones y medidas)
  meta.pl           meta-intérprete (árbol de prueba)
  aprendizaje.pl    aprendizaje persistente (library(persistency))
  servidor.pl       servidor HTTP/JSON
interfaz/app.py     interfaz Streamlit
pruebas/            casos.pl (65 casos), evaluar.pl, test_reglas.pl (plunit)
scripts/            preparar_datos.py, verificar_exactitud.py
datos/              originales/ (INEC, SRI) y procesados/ (resúmenes calculados)
resultados/         casos_resultados.csv, metricas.csv, interpretacion.csv,
                    exactitud.csv, memoria_evaluacion.db (lo aprendido en la evaluación)
articulo/           artículo LNCS (.docx) y figuras/ (imágenes de las Fig. 1 y 3)
documentacion/      FUENTES.md (datos y enlaces), EVIDENCIA.md (características
                    declarativas con archivo:línea), ARTICULO.md (pendientes del
                    artículo), diccionario de datos del SRI
```

## Datos

Se usan la División Político-Administrativa 2026 del INEC y las ventas 2023
del SRI. Las fuentes, enlaces, fechas y licencias están en
`documentacion/FUENTES.md`. Para mantener la base de conocimiento pequeña se usan solo Azuay, Cañar y Loja
(7 959 filas del SRI y 38 cantones). Por eso el nivel *país* del resumen r3
representa el total de esas tres provincias.

## Aprendizaje

Lo que se enseña en la pestaña **Aprendizaje** se guarda en `prolog/aprendido.db`.
Ese archivo no viene en el repositorio: el programa lo crea la primera vez que
aprende algo y lo vuelve a leer al reiniciar. El conocimiento aprendido que se
usó en los resultados está en `resultados/memoria_evaluacion.db`; la
evaluación usa esa memoria propia, así que no toca la de la demo.
