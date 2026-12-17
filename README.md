# PD5 · ¿Este resumen sirve para responder esta pregunta?

Proyecto final de **Programación Declarativa (ICC505)**, Universidad del Azuay, 2026.
Integrantes: Hernan Andres Merchan Rodriguez, Alan Daniel Maldonado Correa y Marco Rafael Rojas Vintimilla.
Versión 2 (mejoras del examen supletorio): Hernan Andres Merchan Rodriguez.

**Video de funcionamiento (versión 2):** https://youtu.be/wKaSKCNua-U

Dado un catálogo de **resúmenes ya preparados** (tablas agregadas de ventas) y una
**pregunta de negocio en español**, el sistema decide en **SWI-Prolog** si cada
resumen sirve para responderla y **explica por qué sí o por qué no**. Por ejemplo,
un resumen por *mes y cantón* sirve para preguntar por *año y provincia*, porque
los meses se juntan en años y los cantones en provincias. En cambio, no sirve
para preguntar por *producto*, porque esa dimensión no está en el resumen.

## Versión 2 (mejoras del examen supletorio)

Sobre la versión entregada en el examen final se resolvieron cuatro de las
limitaciones que declaraba el artículo:

| Mejora | Antes | Ahora |
|---|---|---|
| **Catálogo nacional** | Azuay, Cañar y Loja: 38 cantones y 7 959 filas del SRI; el nivel *país* era solo esas tres provincias | Las 24 provincias y 222 cantones de la DPA 2026, con 47 967 filas del SRI; el nivel *país* es el Ecuador completo |
| **Medidas derivadas** | Un promedio nunca se podía volver a agregar | Si el resumen guarda suma y conteo, Prolog deduce que el promedio se calcula exacto como suma / conteo (resumen nuevo r6) |
| **Filtros** | No había filtros («solo Azuay») | «Ventas por mes en Azuay», «en el cantón Cuenca», «en enero», «en 2023»; el sistema decide si el resumen distingue ese valor y aprende nombres nuevos («Sto. Domingo») |
| **Prueba ciega** | Solo casos escritos por el equipo junto con el sistema | 60 preguntas nuevas, escritas por un modelo de lenguaje sin acceso al código, etiquetadas y guardadas en git antes de ejecutar (ver abajo); la gramática se rehízo para leer la pregunta por piezas y ya no ignora las palabras que no conoce |

Los casos de prueba pasaron de 65 a 120 (más 60 preguntas ciegas) y las pruebas unitarias de 21 a 38.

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
   `iniciar.bat` lo busca en `C:\Program Files\swipl\bin`. Para comprobar la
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
| **Consulta** | Escribir una pregunta en español (por ejemplo «¿Cuánto se vendió por mes y provincia?» o «Venta promedio por cantón en la provincia de Loja») o elegir un ejemplo y pulsar **Consultar**. Prolog interpreta la pregunta (dimensiones, medida y filtros) y muestra cada resumen del catálogo como **Sirve** o **No sirve**, con los motivos, el veredicto de la línea base y el árbol de prueba. |
| **Catálogo** | Muestra los resúmenes disponibles, las jerarquías (día → mes → año, cantón → provincia → país), qué funciones de agregación se pueden reagregar o calcular (promedio = suma / conteo) y cuántos miembros reales hay en cada nivel. |
| **Aprendizaje** | Enseñar al sistema un nivel nuevo (por ejemplo `trimestre` en *tiempo*), una relación de jerarquía (`mes` se agrega en `trimestre`), un resumen nuevo (con una o varias funciones) u otro nombre para un valor de los filtros («Sto. Domingo» = «Santo Domingo de los Tsáchilas»). Lo aprendido se guarda en `prolog/aprendido.db` y se conserva al reiniciar el servidor. **Olvidar todo lo aprendido** deja el sistema como al inicio. |
| **Evaluación** | Ejecuta los 120 casos de prueba y las dos pruebas ciegas en Prolog, y muestra las métricas frente a la línea base y la comprobación numérica con los datos del SRI. |

Ejemplo del ciclo de aprendizaje:
1. En **Consulta**, preguntar «Ventas por trimestre y provincia». El sistema responde que no conoce el nivel *trimestre*.
2. En **Aprendizaje**, guardar el nivel `trimestre` en la dimensión *tiempo* y las relaciones `mes → trimestre` y `trimestre → año`.
3. Reiniciar el servidor Prolog.
4. Repetir la pregunta: ahora el resumen r1 (mes y cantón) sirve, porque cada mes se agrega en su trimestre.

Lo mismo con un filtro: «Ventas por mes en Sto. Domingo» no se entiende hasta
enseñar, en **Aprendizaje → Otro nombre para un valor**, que «Sto. Domingo» es
«Santo Domingo de los Tsáchilas». Después de reiniciar, r1 y r6 sirven.

**Consola de Prolog** (sin interfaz): `swipl prolog/cargar.pl`. Las consultas de
ejemplo están en `documentacion/EVIDENCIA.md`, por ejemplo `?- se_agrega_en(dia, X).`

## Reproducir los resultados del artículo

Ejecutar desde la carpeta del proyecto, en este orden:

```
python scripts/preparar_datos.py        # 1. datos originales -> prolog/datos_dpa.pl y datos/procesados/*.csv
python scripts/verificar_exactitud.py   # 2. comprobación numérica -> resultados/exactitud.csv
swipl pruebas/evaluar.pl                 # 3. casos de prueba vs línea base -> resultados/*.csv
swipl pruebas/evaluar_ciegas.pl a        # 4. prueba ciega, conjunto A -> resultados/ciegas_a_*.csv
swipl pruebas/evaluar_ciegas.pl b        # 5. prueba ciega, conjunto B (validación) -> resultados/ciegas_b_*.csv
swipl -g run_tests -t halt pruebas/test_reglas.pl   # 6. 38 pruebas unitarias (plunit)
```

Resultados obtenidos (120 casos: 18 preguntas × 6 resúmenes con el conocimiento
base, y 12 después de aprender *trimestre* y el nombre «sto domingo»):

| Método | Exactitud | Precisión | Sensibilidad | F1 | Explicación correcta |
|---|---|---|---|---|---|
| Reglas en Prolog | 1.000 (120/120) | 1.000 | 1.000 | 1.000 | 1.000 (120/120) |
| Línea base (coincidencia exacta) | 0.717 (86/120) | 1.000 | 0.128 | 0.227 | 0 (no explica) |

La gramática DCG interpreta correctamente las 18 preguntas (`resultados/interpretacion.csv`).

Comprobación numérica con los datos del SRI (`resultados/exactitud.csv`), en
las 24 provincias:
- Reagregar la **suma** del resumen por mes y cantón da exactamente el total por
  provincia.
- Promediar los **promedios** (r4) se equivoca entre −0,66 % y −27 %. Eso respalda la
  regla de que un promedio no se puede reagregar.
- Calcular el promedio como **suma / conteo** desde r6 da 0 % de error: es la
  medida derivada que Prolog acepta.

### Prueba ciega (versión 2)

Los 120 casos se diseñaron junto con el sistema: el 100 % mide que las reglas
cumplen la especificación. Para medir el desempeño con preguntas que el sistema
no había visto, sin usuarios externos disponibles (con aprobación del docente):

1. Se congeló el código (etiqueta git `prueba-ciega`).
2. Un modelo de lenguaje **sin acceso al código** (solo una descripción de negocio
   de los datos) escribió 30 preguntas: **conjunto A**
   (`pruebas/preguntas_ciegas_a.pl`).
3. Las lecturas y los resúmenes que deberían servir se etiquetaron a mano y se
   guardaron en git **antes** de ejecutar.
4. Se ejecutó una vez (`resultados/ciegas_a_antes_*.csv`). Los fallos de la
   gramática guiaron una corrección; se volvió a congelar (`prueba-ciega-b`).
5. Otro modelo, con otro rol, escribió 30 preguntas nuevas: **conjunto B**
   (`pruebas/preguntas_ciegas_b.pl`), etiquetado y guardado antes de ejecutar,
   y evaluado **una sola vez**. Es la validación.

| Conjunto | Lectura DCG | Fuera de alcance rechazadas | Preguntas bien: Prolog / base | Exactitud Prolog / base | Precisión Prolog | Sensibilidad Prolog / base |
|---|---|---|---|---|---|---|
| A, código congelado | 8/25 | 4/5 | 14/30 / 11/30 | 0.817 / 0.761 | 0.719 | 0.489 / 0.106 |
| A, después de corregir (optimista) | 24/25 | 5/5 | 29/30 / 12/30 | 0.994 / 0.794 | 1.000 | 0.979 / 0.213 |
| **B, validación** | **19/24** | **6/6** | **26/30 / 11/30** | **0.944 / 0.794** | **1.000** | **0.773 / 0.159** |

Las filas «A, después de corregir» y «B» salen de los comandos
`swipl pruebas/evaluar_ciegas.pl a` y `b` de arriba. La fila «A, código congelado» se repite con el código de la
etiqueta `prueba-ciega` (los archivos de la prueba son posteriores, así que se
copian encima):

```
git worktree add ../congelado prueba-ciega
copy pruebas\evaluar_ciegas.pl ..\congelado\pruebas\
copy pruebas\preguntas_ciegas_a.pl ..\congelado\pruebas\
cd ..\congelado
swipl pruebas/evaluar_ciegas.pl a        # da lo mismo que resultados/ciegas_a_antes_*.csv
```

Exactitud, precisión y sensibilidad se calculan sobre los pares (pregunta,
resumen): 180 decisiones por conjunto. Con la lectura correcta (la etiqueta),
las reglas aciertan 144/144 decisiones en B: los errores que quedan son de
vocabulario de la gramática («ingresos», «recaudado», «a nivel nacional»,
«mensualmente», la errata «promedo»). En esos casos el sistema responde que no
entiende la palabra; no da un «sí» equivocado.

**Limitación:** las preguntas ciegas las escribió un modelo de lenguaje, no
usuarios reales, y el vocabulario de la gramática sigue siendo reducido.

## Estructura

```
prolog/
  cargar.pl         carga todo el sistema
  jerarquias.pl     dimensiones, niveles y jerarquías (hechos)
  datos_dpa.pl      24 provincias, 222 cantones, 12 meses y sus nombres (GENERADO)
  medidas.pl        medidas, funciones reagregables y derivadas (hechos)
  catalogo.pl       6 resúmenes (hechos)
  preguntas.pl      18 preguntas de ejemplo, 6 con filtros (hechos)
  reglas.pl         decisión, recursividad, consultas
  linea_base.pl     regla simple para comparar
  explicacion.pl    motivos -> texto en español
  parser.pl         gramática DCG (texto -> dimensiones, medida y filtros)
  meta.pl           meta-intérprete (árbol de prueba)
  aprendizaje.pl    aprendizaje persistente (library(persistency))
  servidor.pl       servidor HTTP/JSON
interfaz/app.py     interfaz Streamlit
pruebas/            casos.pl (120 casos), evaluar.pl, test_reglas.pl (plunit),
                    preguntas_ciegas_a.pl y _b.pl, evaluar_ciegas.pl (prueba ciega)
scripts/            preparar_datos.py, verificar_exactitud.py
datos/              originales/ (INEC, SRI) y procesados/ (resúmenes calculados)
resultados/         casos_resultados.csv, metricas.csv, interpretacion.csv,
                    exactitud.csv, ciegas_*.csv (prueba ciega),
                    memoria_evaluacion.db (lo aprendido en la evaluación)
articulo/           artículo LNCS (.docx) y figuras/ (imágenes de las Fig. 1 y 3)
documentacion/      FUENTES.md (datos y enlaces), ANEXO_IA.md (uso de IA), EVIDENCIA.md (características
                    declarativas con archivo:línea), ARTICULO.md (notas sobre el
                    artículo), diccionario de datos del SRI
```

## Datos

Se usan la División Político-Administrativa 2026 del INEC y las ventas 2023
del SRI. Las fuentes, enlaces, fechas y licencias están en
`documentacion/FUENTES.md`. Desde la versión 2 se usan las 24 provincias y los
222 cantones de la DPA, con 47 967 filas del SRI. Se descartan la «Zona en
estudio» de la DPA, 14 filas del SRI sin provincia y 15 sin sector. Seis
cantones que el SRI escribe distinto que la DPA (por ejemplo «Quito» y
«Distrito Metropolitano de Quito», o La Concordia, que el SRI registra en
Esmeraldas) se cruzan con la tabla `EQUIVALENCIAS` de
`scripts/preparar_datos.py`.

## Aprendizaje

Lo que se enseña en la pestaña **Aprendizaje** se guarda en `prolog/aprendido.db`.
Ese archivo no viene en el repositorio: el programa lo crea la primera vez que
aprende algo y lo vuelve a leer al reiniciar. El conocimiento aprendido que se
usó en los resultados está en `resultados/memoria_evaluacion.db`; la
evaluación usa esa memoria propia, así que no toca la de la demo.
