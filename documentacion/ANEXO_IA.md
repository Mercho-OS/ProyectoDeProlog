# Anexo: uso de IA — Prompts y respuestas (PD5)

La primera parte corresponde a la versión 1 (examen final, trabajo del grupo). La segunda, a la versión 2 (mejoras del examen supletorio, trabajo individual).

Proyecto final de Programación Declarativa (ICC505), Universidad del Azuay, 2026.
Material complementario del anexo «Declaración de uso de inteligencia artificial» del artículo `PF_PD5_Merchan_Maldonado_Rojas.pdf`.

## Declaración de uso de IA

El grupo usó un asistente de IA para documentar la conexión entre la interfaz y Prolog y para redactar el README; ninguna regla de decisión, explicación o aprendizaje fue escrita por la IA en este paso.

| Campo | Detalle |
| --- | --- |
| Herramienta | Claude (Anthropic), modelo Claude Opus 5.5 |
| Fecha de uso | 4 de diciembre de 2026 |
| Propósito | Elegir y explicar la conexión Streamlit–Python–SWI-Prolog, describir el flujo de una consulta y redactar el README del paquete de reproducción |
| Contexto entregado | Enunciado del proyecto final (ICC505) y archivos del repositorio: `interfaz/app.py`, `prolog/servidor.pl`, `prolog/cargar.pl`, `prolog/aprendizaje.pl`, `requirements.txt`, `iniciar.bat` |
| Verificación | Cada afirmación técnica se contrastó con el código del repositorio y con la ejecución del sistema (SWI-Prolog 10.0.2, Python 3.11.9, Streamlit 1.67.0) |

Los seis prompts siguen el orden en que se usaron: primero la elección de la conexión, luego cada lado de ella, el flujo completo, el arranque y por último el README. Las respuestas se transcriben tal como las entregó la herramienta; los fragmentos de código citados corresponden a los archivos del repositorio.

## Prompt 1. Elegir cómo conectar Streamlit con SWI-Prolog

**Prompt**

> Estoy haciendo el proyecto final de Programación Declarativa (tema PD5: decidir en Prolog si un resumen de ventas ya preparado sirve para responder una pregunta y explicar por qué). El enunciado exige que toda la lógica (hechos, reglas, recursividad y aprendizaje persistente) esté en SWI-Prolog y que la interfaz solo capture datos y muestre resultados, conectada a Prolog "mediante una librería o un servicio (por ejemplo, janus-swi o pyswip en Python, o un servidor HTTP de SWI-Prolog que responda en JSON)". Queremos hacer la interfaz en Python con Streamlit, en Windows, con SWI-Prolog 10. Compara janus-swi, pyswip y un servidor HTTP/JSON de SWI-Prolog para este caso: cómo funciona cada uno, qué librerías de Python y de Prolog necesita, ventajas y riesgos con Streamlit. Recomienda una opción y justifícala frente al requisito de que la interfaz no reimplemente la lógica.

**Respuesta**

Recomiendo el servidor HTTP/JSON de SWI-Prolog, consumido desde Streamlit con `requests`. Es la opción que mejor separa las capas que pide el enunciado y la que menos problemas da con el modelo de ejecución de Streamlit.

| Opción | Cómo funciona | Librerías | Riesgos con Streamlit |
| --- | --- | --- | --- |
| janus-swi | Prolog se ejecuta dentro del mismo proceso de Python; las consultas se hacen con `janus.query_once()` o `janus.query()` | Python: `janus-swi` (pip). Prolog: `library(janus)`, incluida desde la 9.1 | Streamlit atiende cada sesión en un hilo propio y vuelve a ejecutar el script en cada interacción; hay que controlar en qué hilo se carga Prolog y no recargar los `.pl` en cada rerun. En Windows la versión de `janus-swi` debe coincidir con la instalación de SWI-Prolog |
| pyswip | Envoltorio de terceros que carga la librería nativa de SWI-Prolog con `ctypes` | Python: `pyswip` (pip) | Se rompe con frecuencia al cambiar de versión de SWI-Prolog y no está pensado para uso desde varios hilos, que es justo lo que hace Streamlit |
| Servidor HTTP/JSON | Prolog corre en su propio proceso y expone rutas como `/api/consultar`; la interfaz envía JSON y recibe JSON | Prolog: `library(http/thread_httpd)`, `library(http/http_dispatch)`, `library(http/http_json)`. Python: `requests` | Hay que iniciar dos procesos y elegir un puerto libre; cada llamada serializa a JSON |

Por qué el servidor HTTP encaja mejor en PD5:

1. **La frontera es visible.** Todo lo que la interfaz sabe hacer es enviar un JSON y pintar el JSON que vuelve. Ningún predicado de decisión puede "filtrarse" al código Python, lo que protege el requisito cuyo incumplimiento vale 0/7.
2. **El estado vive en Prolog.** El aprendizaje persistente (`library(persistency)` y `aprendido.db`) pertenece a un único proceso Prolog de larga duración, no a cada rerun de Streamlit. Reiniciar ese proceso es exactamente la prueba del ciclo de aprendizaje que pide el video.
3. **Se puede probar sin interfaz.** Las rutas responden a `curl` o al navegador, y la misma base de conocimiento se carga en la consola con `swipl prolog/cargar.pl` para mostrar `trace/0`.
4. **No depende de enlaces nativos.** Solo hace falta `swipl` en el PATH y `pip install requests streamlit`.

Costo que conviene declarar en el artículo: dos procesos y un puerto fijo (por ejemplo 8085 para Prolog y 8501 para Streamlit), y la necesidad de que el servidor esté iniciado antes de abrir la interfaz.

## Prompt 2. Exponer la base de conocimiento como servicio HTTP/JSON en SWI-Prolog

**Prompt**

> Decidimos conectar Streamlit con SWI-Prolog 10 mediante un servidor HTTP que responda en JSON. Nuestro sistema se carga con `prolog/cargar.pl` (jerarquías, catálogo de resúmenes, reglas, parser DCG, meta-intérprete y aprendizaje con `library(persistency)`). Explica qué librerías de SWI-Prolog se usan para el servidor y qué hace cada una; cómo se declara una ruta GET y una POST; cómo se lee el JSON que llega y cómo se responde con un dict; cómo convertir átomos y pares `Dimension-Nivel` a JSON; y cómo arrancar el servidor desde la línea de comandos para que quede escuchando. Usa como ejemplo una ruta `POST /api/consultar` que recibe `{"texto": "ventas por mes y provincia"}` y una ruta `POST /api/aprender/nivel`. Limítate a lo que necesita este proyecto.

**Respuesta**

El servidor se arma con tres librerías de la distribución estándar y un archivo propio, `servidor.pl`, que carga el sistema y traduce entre JSON y predicados. La lógica no cambia: el servidor solo llama a los predicados que ya existen.

| Librería | Para qué sirve |
| --- | --- |
| `library(http/thread_httpd)` | Servidor HTTP multihilo; `http_server/2` lo inicia en un puerto |
| `library(http/http_dispatch)` | Asocia cada ruta a un predicado manejador con `http_handler/3` |
| `library(http/http_json)` | Lee el cuerpo JSON (`http_read_json_dict/2`) y responde en JSON (`reply_json_dict/1`) |

**1. Cargar el sistema y declarar las rutas.** Cada ruta indica su método; una petición con otro método recibe un error 405 sin llegar al manejador.

```prolog
:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- ensure_loaded(cargar).

:- http_handler(root(api/catalogo),       api_catalogo, [method(get)]).
:- http_handler(root(api/consultar),      api_consultar, [method(post)]).
:- http_handler(root(api/aprender/nivel), api_nivel,     [method(post)]).
```

**2. Leer el JSON y responder con un dict.** `http_read_json_dict/2` convierte el cuerpo en un dict de SWI-Prolog, cuyos valores de texto llegan como *strings*; por eso se pasan a átomo antes de unificarlos con los hechos. `reply_json_dict/1` hace lo inverso: un dict con átomos, números, listas y otros dicts sale como JSON.

```prolog
api_consultar(Request) :-
    http_read_json_dict(Request, Entrada),
    atom_string(Texto, Entrada.texto),
    (   interpretar(Texto, Dims, Meds)          % gramática DCG
    ->  findall(R, resultado_resumen(Dims, Meds, R), Resultados),
        reply_json_dict(_{entendida: true, resultados: Resultados})
    ;   reply_json_dict(_{entendida: false,
                          mensaje: "No entendi la pregunta."})
    ).
```

El `if-then-else` hace que, si la DCG no reconoce la pregunta, la interfaz reciba un mensaje y no un error del servidor.

**3. Convertir pares a JSON.** Los pares `tiempo-mes` no tienen equivalente en JSON; se convierten a objetos con `maplist/3` y `dict_pairs/3`:

```prolog
pares_json(Pares, KA, KB, Dicts) :- maplist(par_json(KA, KB), Pares, Dicts).
par_json(KA, KB, A-B, Dict) :- dict_pairs(Dict, _, [KA-A, KB-B]).
% pares_json([tiempo-mes], dimension, nivel, D)
% D = [_{dimension: tiempo, nivel: mes}]
```

**4. Aprendizaje por HTTP.** La ruta solo recibe los datos y delega en `aprendizaje.pl`; después de un cambio, `db_sync(gc(always))` reescribe `aprendido.db` de forma compacta.

```prolog
api_nivel(Request) :-
    http_read_json_dict(Request, E),
    atom_string(D, E.dimension), normalizar(E.nivel, N),
    aprender_nivel(D, N, R),           % assert persistente
    responder_resultado(R).
```

**5. Arrancar y mantenerlo vivo.** `initialization(main, main)` ejecuta `main` al lanzar `swipl prolog/servidor.pl`. Como `http_server/2` corre en hilos aparte, el hilo principal se bloquea con `thread_get_message/1` para que el proceso no termine.

```prolog
iniciar :-
    http_server(http_dispatch, [port(localhost:8085)]).
main :- iniciar, thread_get_message(_).
:- initialization(main, main).
```

Con `port(localhost:8085)` el servidor solo acepta conexiones del propio equipo, suficiente para la demo. Para probarlo sin interfaz: `curl http://localhost:8085/api/catalogo`.

## Prompt 3. Consumir el servicio Prolog desde Streamlit

**Prompt**

> Ya tenemos un servidor SWI-Prolog en `http://127.0.0.1:8085` con las rutas `GET /api/catalogo`, `POST /api/consultar`, `POST /api/aprender/nivel`, `/api/aprender/jerarquia`, `/api/aprender/resumen` y `/api/olvidar`, todas en JSON. La interfaz es `interfaz/app.py` con Streamlit 1.67 y requests 2.34. Explica cómo debe hacer la interfaz las llamadas GET y POST con `requests`; cómo detectar que el servidor no está iniciado y detener la página con un mensaje claro; y qué componentes de Streamlit conviene usar para la pregunta, las pestañas, los formularios de aprendizaje y las tablas. Explica también el modelo de ejecución de Streamlit (rerun) y cómo conservar la última respuesta entre interacciones. Recuerda que la interfaz no puede decidir nada: solo envía y muestra.

**Respuesta**

La interfaz necesita dos funciones de comunicación y nada más del lado lógico; todo lo demás es presentación con componentes de Streamlit.

**1. Llamadas con requests.** El parámetro `json=` serializa el dict y envía la cabecera `Content-Type: application/json`, que es la que espera `http_read_json_dict/2` en Prolog. Los `timeout` evitan que la página quede colgada si Prolog no responde.

```python
SERVIDOR = os.environ.get("PD5_SERVIDOR", "http://127.0.0.1:8085")

def get(ruta):
    return requests.get(SERVIDOR + ruta, timeout=10).json()

def post(ruta, datos):
    return requests.post(SERVIDOR + ruta, json=datos, timeout=30).json()
```

**2. Servidor no iniciado.** Un GET de prueba detecta el problema; `st.stop()` corta la ejecución del script para que no se dibuje una interfaz que fallaría en cada botón.

```python
def servidor_activo():
    try:
        get("/api/catalogo")
        return True
    except requests.RequestException:
        return False

if not servidor_activo():
    st.error("No hay conexión con el servidor Prolog. "
             "Inícielo con: swipl prolog/servidor.pl")
    st.stop()
```

**3. Modelo de ejecución.** Streamlit vuelve a ejecutar `app.py` de arriba abajo cada vez que el usuario interactúa con un componente. Las variables locales se pierden en cada rerun; lo que debe sobrevivir se guarda en `st.session_state`. Por eso la respuesta de Prolog se guarda ahí y se vuelve a pintar en cada rerun sin repetir la consulta:

```python
if enviar and texto.strip():
    st.session_state["respuesta"] = post("/api/consultar", {"texto": texto})
resp = st.session_state.get("respuesta")
```

**4. Componentes recomendados.**

| Necesidad | Componente | Motivo |
| --- | --- | --- |
| Separar Consulta, Catálogo, Aprendizaje y Evaluación | `st.tabs` | Cuatro vistas en una sola página |
| Pregunta y formularios de aprendizaje | `st.form` + `st.form_submit_button` | Los campos no provocan rerun hasta pulsar el botón, así se envía una sola petición |
| Elegir dimensión, nivel o ejemplo | `st.selectbox` | Las opciones vienen de `/api/catalogo`, no se escriben en Python |
| Catálogo y métricas | `st.dataframe`, `st.metric` | Muestran tablas y números tal como llegan |
| Resultado del aprendizaje | `st.success` / `st.error` según el campo `ok` | El mensaje lo redacta Prolog |
| Árbol de prueba | `st.expander` + `st.code` | Las líneas del meta-intérprete se muestran sin procesarlas |

**5. Qué no debe hacer la interfaz.** No debe comparar niveles, recorrer jerarquías ni decidir si un resumen sirve. Ordenar las tarjetas o traducir `anio` a "año" para mostrarlo es presentación; calcular un veredicto sería reimplementar la lógica. Incluso las opciones de los menús salen del catálogo de Prolog, de modo que un nivel aprendido (por ejemplo `trimestre`) aparece en la interfaz sin tocar Python.

## Prompt 4. Entender el flujo completo de la conexión

**Prompt**

> Con base en nuestros archivos `interfaz/app.py` (Streamlit + requests) y `prolog/servidor.pl` (servidor HTTP de SWI-Prolog que carga `cargar.pl`), explica paso a paso qué ocurre en tres casos: (1) el usuario escribe «¿Cuánto se vendió por mes y provincia?» y pulsa Consultar; (2) el usuario enseña el nivel `trimestre` en la pestaña Aprendizaje y luego reinicia el servidor; (3) el usuario pulsa «Ejecutar evaluación». Indica en cada paso en qué proceso estamos (Streamlit o Prolog), qué predicado o función interviene y qué datos viajan. Agrega un diagrama de secuencia en texto que podamos adaptar para la figura de arquitectura del artículo (interfaz → Prolog → base de conocimiento).

**Respuesta**

En los tres casos la decisión la toma Prolog; Streamlit solo convierte un clic en una petición y una respuesta en pantalla.

```text
Usuario      Streamlit (app.py)        SWI-Prolog (servidor.pl)       Base de conocimiento
   |  pregunta   |                              |                               |
   |------------>| POST /api/consultar           |                               |
   |             | {"texto": "..."}  ----------->|                               |
   |             |                               | interpretar/3 (DCG)           |
   |             |                               | evaluar/6, se_agrega_en/2 --->| jerarquias.pl, datos_dpa.pl
   |             |                               | linea_base/5, por_que/2  <----| catalogo.pl, aprendido.db
   |             |<-------- JSON con resultados  |                               |
   |  tarjetas   |                               |                               |
   |<------------|                               |                               |
```

**Caso 1. Una consulta**

1. *Streamlit.* El formulario `consulta` envía el texto con `post("/api/consultar", {"texto": texto})`.
2. *Prolog.* `http_dispatch` dirige la petición a `api_consultar/1`, que lee el JSON con `http_read_json_dict/2`.
3. *Prolog.* `interpretar/3` analiza el texto con la gramática DCG de `parser.pl` y obtiene las dimensiones `[tiempo-mes, geografia-provincia]` y la medida `[ventas-suma]`.
4. *Prolog.* `findall/3` recorre cada `resumen/4` del catálogo (base y aprendidos). Para cada uno, `evaluar/6` revisa recursivamente cada dimensión de la pregunta; `se_agrega_en/2` sube por la jerarquía (por ejemplo cantón → provincia) y el backtracking prueba los caminos posibles. Se calcula también el veredicto de `linea_base/5` y el árbol de prueba con el meta-intérprete (`por_que/2`).
5. *Prolog.* `reply_json_dict/1` devuelve `entendida`, `dimensiones`, `medidas`, `mejor`, `sirven` y `resultados` (veredicto, explicación y árboles de cada resumen).
6. *Streamlit.* La respuesta se guarda en `st.session_state["respuesta"]` y cada resultado se pinta como tarjeta «Sirve» o «No sirve» con los motivos que redactó Prolog.

**Caso 2. Aprender y reiniciar**

1. *Streamlit.* El formulario `nivel` envía `{"dimension": "tiempo", "nivel": "trimestre"}` a `/api/aprender/nivel`; los formularios de jerarquía envían `mes → trimestre` y `trimestre → anio`.
2. *Prolog.* `aprender_nivel/3` y `aprender_jerarquia/3` validan el dato (por ejemplo, rechazan una relación que crearía un ciclo) y lo agregan con los predicados `persistent` de `library(persistency)`, que escriben cada cambio en `prolog/aprendido.db`.
3. *Prolog → Streamlit.* La respuesta `{"ok": true, "mensaje": ...}` se muestra con `st.success`.
4. *Reinicio.* Al cerrar y volver a ejecutar `swipl prolog/servidor.pl`, `aprendizaje.pl` llama a `db_attach/2` en su inicialización y vuelve a cargar `aprendido.db`. La misma consulta por trimestre ahora encuentra el camino `mes → trimestre` y el resumen r1 sirve.

**Caso 3. Evaluación**

Este caso no pasa por el servidor HTTP. Streamlit lanza un proceso aparte con `subprocess.run([swipl, "pruebas/evaluar.pl"])`; Prolog ejecuta los casos con respuesta conocida, compara contra la línea base y escribe `resultados/metricas.csv` y `casos_resultados.csv`. Luego Streamlit solo lee esos CSV y los muestra con `st.metric` y `st.dataframe`. La evaluación usa su propia memoria (`resultados/memoria_evaluacion.db`), así que no altera lo aprendido en la demo.

Para la figura del artículo basta con tres cajas y dos flechas dobles: *Interfaz Streamlit* ↔ (HTTP/JSON) ↔ *Servidor SWI-Prolog: reglas, DCG, meta-intérprete* ↔ (consulta) ↔ *Base de conocimiento: hechos .pl + aprendido.db*.

## Prompt 5. Arrancar los dos procesos y resolver errores comunes

**Prompt**

> Nuestro sistema necesita dos procesos: el servidor SWI-Prolog (`swipl prolog/servidor.pl`, puerto 8085) y la interfaz Streamlit (`python -m streamlit run interfaz/app.py`, puerto 8501). Queremos un `iniciar.bat` para Windows que los abra en orden con doble clic, aunque `swipl` no esté en el PATH. Explica qué debe hacer el script línea por línea, para qué sirve `.streamlit/config.toml`, y cuáles son los errores más probables al ejecutar el proyecto en otro computador y cómo se resuelven. Es para que una persona ajena al grupo pueda reproducir el experimento.

**Respuesta**

El orden importa: Prolog debe estar escuchando antes de que Streamlit haga su primer `GET /api/catalogo`. El script siguiente lo garantiza.

```bat
@echo off
cd /d "%~dp0"
set "SWIPL=swipl"
where swipl >nul 2>nul || set "SWIPL=C:\Program Files\swipl\bin\swipl.exe"
start "Servidor Prolog PD5" "%SWIPL%" prolog\servidor.pl
timeout /t 3 /nobreak >nul
python -m streamlit run interfaz\app.py
```

| Línea | Qué hace |
| --- | --- |
| `cd /d "%~dp0"` | Se sitúa en la carpeta del `.bat`, para que las rutas relativas funcionen aunque se abra desde otro lugar |
| `where swipl ... \|\| set ...` | Si `swipl` no está en el PATH, usa la ruta de instalación por defecto de Windows |
| `start "..." "%SWIPL%" prolog\servidor.pl` | Abre el servidor en una ventana aparte, que queda abierta mientras se usa la interfaz |
| `timeout /t 3` | Espera tres segundos a que el servidor cargue la base de conocimiento |
| `python -m streamlit run ...` | Inicia la interfaz; usar `python -m` evita depender de que `streamlit.exe` esté en el PATH |

`.streamlit/config.toml` configura la interfaz sin tocar el código: el tema de colores (`[theme]`), la barra de herramientas mínima (`[client] toolbarMode`) y la desactivación del envío de estadísticas de uso (`[browser] gatherUsageStats = false`). Streamlit lo lee si se ejecuta desde la raíz del proyecto.

**Errores probables y solución**

| Síntoma | Causa | Solución |
| --- | --- | --- |
| «No hay conexión con el servidor Prolog» | El servidor no se inició o se cerró su ventana | Ejecutar `swipl prolog/servidor.pl` y recargar la página |
| `'swipl' no se reconoce como un comando` | SWI-Prolog no está en el PATH | Reinstalar marcando la opción de agregarlo al PATH, o usar `iniciar.bat` |
| El servidor no arranca: puerto en uso | Quedó abierta otra instancia del servidor | Cerrar la otra ventana de Prolog; en Windows, `netstat -ano \| findstr 8085` muestra el proceso |
| `ModuleNotFoundError: streamlit` o `requests` | Faltan las librerías de Python | `python -m pip install -r requirements.txt` |
| `CERTIFICATE_VERIFY_FAILED` al instalar | Red con inspección SSL (por ejemplo, la de la universidad) | Agregar `--use-feature=truststore` a pip |
| Lo aprendido no aparece tras reiniciar | Se ejecutó «Olvidar todo» o se borró `prolog/aprendido.db` | Volver a enseñar el conocimiento; el archivo se crea al primer aprendizaje |
| La pestaña Evaluación no produce resultados | Streamlit no encuentra `swipl` para lanzar `pruebas/evaluar.pl` | Definir la variable de entorno `SWIPL` con la ruta completa de `swipl.exe` |

En Linux o macOS no se usa el `.bat`: se abren dos terminales y se ejecutan los dos comandos en el mismo orden.

## Prompt 6. Redactar el README del repositorio y del paquete de reproducción

**Prompt**

> Redacta el README.md de nuestro repositorio del proyecto PD5. Debe cumplir la sección 7 del enunciado: versiones del software (SWI-Prolog 10.0.2, Python 3.11.9, streamlit 1.67.0, requests 2.34.2, openpyxl 3.1.5) y los pasos, en orden, para instalar, ejecutar y obtener los mismos resultados del artículo, de modo que una persona ajena al grupo pueda reproducirlo. Incluye: qué resuelve el sistema con un ejemplo, la arquitectura Streamlit → HTTP/JSON → SWI-Prolog → base de conocimiento, instalación en Windows, ejecución con `iniciar.bat` y en dos terminales, uso de cada pestaña, el ciclo de aprendizaje, los comandos para reproducir resultados (`scripts/preparar_datos.py`, `scripts/verificar_exactitud.py`, `pruebas/evaluar.pl`, `pruebas/test_reglas.pl`), la estructura de carpetas y las fuentes de datos (INEC DPA 2026 y ventas 2023 del SRI). Escribe en español, con frases cortas y sin relleno.

**Respuesta**

Propuesta de README. Las cifras de resultados se dejan como marcadores para copiarlas de `resultados/metricas.csv` después de ejecutar la evaluación, así el README no afirma nada que no salga del experimento.

````markdown
# PD5 · ¿Este resumen sirve para responder esta pregunta?

Proyecto final de Programación Declarativa (ICC505), Universidad del Azuay, 2026.

Dado un catálogo de resúmenes ya preparados (tablas agregadas de ventas) y una
pregunta de negocio en español, el sistema decide en SWI-Prolog si cada resumen
sirve para responderla y explica por qué. Ejemplo: un resumen por mes y cantón
sirve para preguntar por año y provincia, porque los meses se juntan en años y
los cantones en provincias; no sirve para preguntar por producto, porque esa
dimensión no está en el resumen.

## Arquitectura

Interfaz (Streamlit, interfaz/app.py) --HTTP/JSON--> Servidor SWI-Prolog
(prolog/servidor.pl) --consulta--> Base de conocimiento (.pl + aprendido.db)

Toda la lógica está en los archivos .pl. La interfaz solo envía la pregunta y
muestra lo que responde Prolog.

## Requisitos

| Software | Versión |
|---|---|
| SWI-Prolog | 10.0.2 (x64, Windows) |
| Python | 3.11.9 |
| streamlit / requests / openpyxl | 1.67.0 / 2.34.2 / 3.1.5 |

## Instalación

1. Clonar el repositorio y entrar en la carpeta.
2. Instalar SWI-Prolog 9 o superior. En Windows, marcar la opción que agrega
   swipl al PATH. Comprobar con `swipl --version`.
3. Instalar Python 3.10 o superior y las librerías:
   `python -m pip install -r requirements.txt`

## Ejecución

Windows: doble clic en iniciar.bat (abre Prolog en una ventana y la interfaz en
http://localhost:8501). Si swipl no está en el PATH, el script usa
C:\Program Files\swipl\bin\swipl.exe.

Cualquier sistema, en dos terminales y en este orden:

    swipl prolog/servidor.pl                  # servidor en http://localhost:8085
    python -m streamlit run interfaz/app.py   # interfaz en http://localhost:8501

## Uso

| Pestaña | Para qué sirve |
|---|---|
| Consulta | Escribir una pregunta y ver qué resúmenes sirven, con motivos, línea base y árbol de prueba |
| Catálogo | Ver resúmenes, jerarquías y funciones reagregables |
| Aprendizaje | Enseñar un nivel, una relación de jerarquía o un resumen nuevo (se guarda en prolog/aprendido.db) |
| Evaluación | Ejecutar los casos de prueba en Prolog y compararlos con la línea base |

Ciclo de aprendizaje: preguntar «Ventas por trimestre y provincia» (no conoce
trimestre) → enseñar el nivel trimestre y las relaciones mes → trimestre y
trimestre → anio → reiniciar el servidor → repetir la pregunta (r1 ahora sirve).

## Reproducir los resultados del artículo

    python scripts/preparar_datos.py                    # datos -> prolog/datos_dpa.pl y datos/procesados/
    python scripts/verificar_exactitud.py               # -> resultados/exactitud.csv
    swipl pruebas/evaluar.pl                             # -> resultados/metricas.csv y casos_resultados.csv
    swipl -g run_tests -t halt pruebas/test_reglas.pl   # pruebas unitarias (plunit)

Resultados: [copiar la tabla de resultados/metricas.csv].

## Estructura

prolog/ (base de conocimiento, reglas y servidor), interfaz/app.py, pruebas/,
scripts/, datos/originales y datos/procesados, resultados/, articulo/,
documentacion/.

## Datos

División Político-Administrativa 2026 (INEC) y ventas 2023 del SRI (Portal de
Datos Abiertos del Ecuador, CC-BY). Enlaces, fechas de descarga y licencias en
documentacion/FUENTES.md.
````

Dos recomendaciones al revisarlo: verifiquen que cada comando funcione en un clon limpio del repositorio, y que el número de casos y pruebas que mencione el README coincida con el del artículo.

---

# Versión 2 (mejoras del examen supletorio)

Autor de la versión 2: Hernan Andres Merchan Rodriguez. Esta sección complementa la sección A.2 del anexo del artículo.

## Declaración de uso de IA (versión 2)

| Campo | Detalle |
| --- | --- |
| Herramienta | Claude (Anthropic) |
| Fecha de uso | 16 de diciembre de 2026 |
| Alcance | Mayor que en la versión 1: además de la documentación, la herramienta escribió las 60 preguntas de la prueba ciega, apoyó el código que rodea a la base de conocimiento y editó el video de funcionamiento |
| Límite | Igual que en la versión 1: la herramienta no generó hechos, reglas ni predicados de la base de conocimiento (archivos de `prolog/`) |
| Verificación | 38 pruebas unitarias, 120 casos con respuesta conocida, ejecución del sistema y comprobación de cada línea de la Tabla 2 contra el código |

| N.º | Uso | Qué hizo la herramienta | Resultado y control |
| --- | --- | --- | --- |
| 1 | Prueba ciega, conjunto A | Un subagente sin acceso al código, con solo una descripción de negocio de los datos, escribió 30 preguntas nuevas | `pruebas/preguntas_ciegas_a.pl`. Las respuestas esperadas se etiquetaron a mano y se guardaron en git antes de ejecutar (etiqueta `prueba-ciega`) |
| 2 | Prueba ciega, conjunto B (validación) | Un segundo subagente, con el rol de periodista de datos, escribió otras 30 preguntas después de congelar el código corregido | `pruebas/preguntas_ciegas_b.pl`. Etiquetado a mano antes de ejecutar (etiqueta `prueba-ciega-b`) y evaluado una sola vez |
| 3 | Código de apoyo fuera de la base de conocimiento | Apoyo en los scripts de Python de preparación y verificación de datos y en la interfaz Streamlit | Revisado y ejecutado por el autor; la interfaz sigue sin decidir nada |
| 4 | Revisión contra el enunciado | Comparó la versión 2 con la rúbrica y listó los pendientes de la entrega | Lista de control usada por el autor; no se entrega |
| 5 | Documentación | Apoyo en la redacción del README, de `EVIDENCIA.md` y del guion del video | Cada cifra se tomó de `resultados/` y cada línea de `EVIDENCIA.md` se comprobó contra el código |
| 6 | Edición del video | Unió los clips, recortó pausas, incrustó los subtítulos y el nombre en pantalla, hizo zoom al código y normalizó el audio | Con las reglas que fijó el autor en el prompt (solo cortes, zoom y transiciones, sin alterar la demostración); el autor revisó el video final |
| 7 | Anexo de IA | Redactó la declaración y este material complementario | Revisado por el autor |

Las preguntas de la prueba ciega son datos de prueba, no conocimiento del sistema: la herramienta escribió el texto de cada pregunta, pero no su respuesta esperada. Las etiquetas (lecturas aceptables y resúmenes que deberían servir) se escribieron a mano en los mismos archivos `.pl` y se guardaron en git antes de ejecutar.

## Prompts de los usos 1 y 2: prueba ciega

## Prueba ciega, conjunto A

**Prompt.** El subagente recibió solo una descripción de negocio de los datos (ventas declaradas al SRI en 2023, por tiempo y por lugar) y la petición de escribir 30 preguntas en español como las haría un usuario. No recibió el código, la gramática ni los ejemplos del sistema. El código se congeló antes con la etiqueta git `prueba-ciega`.


Texto del prompt (reconstrucción):

> Eres una persona de negocio que trabaja con datos de ventas del Ecuador y no sabe programar. Tienes acceso a las ventas declaradas al Servicio de Rentas Internas (SRI) en 2023: el total vendido por mes, por provincia y por cantón, para las 24 provincias del país. Escribe 30 preguntas en español que le harías a un sistema que responde con esos datos, tal como las escribirías tú: unas formales y otras informales, unas largas y otras cortas, sin cuidar tildes ni mayúsculas. Varía lo que preguntas: totales, promedios, cortes por mes, por año, por provincia o por cantón, preguntas sobre un lugar o un mes concreto, y algunas que estos datos no puedan responder. No expliques las preguntas ni las agrupes: entrega solo la lista numerada.

**Respuesta.** Las 30 preguntas, tal como se guardaron en `pruebas/preguntas_ciegas_a.pl`:

| Id | Pregunta |
| --- | --- |
| c01 | ¿Cuánto se vendió en total en Pichincha en 2023? |
| c02 | dame las ventas por mes de guayaquil |
| c03 | Muéstrame el promedio de ventas por provincia |
| c04 | facturacion total del pais |
| c05 | ¿Cuál fue la venta promedio diaria en Cuenca? |
| c06 | ventas anuales por canton en manabi |
| c07 | ¿Cuánto facturó Santo Domingo en marzo? |
| c08 | Total vendido por provincia en diciembre |
| c09 | muestrame la media de ventas mensual en Loja |
| c10 | ¿Cuál es el monto vendido por día en Quito durante julio? |
| c11 | ventas totales Morona Santiago |
| c12 | Dame el total de ventas de Galápagos por mes |
| c13 | ¿Qué cantón vendió más en El Oro? |
| c14 | promedio de facturacion por canton |
| c15 | Ventas diarias del Ecuador en enero |
| c16 | ¿cuánto se vendió en Esmeraldas cada mes? |
| c17 | lo vendido en ambato por dia |
| c18 | Monto total de ventas por cantón en Tungurahua en agosto |
| c19 | dame la media anual de ventas en Sto. Domingo de los Tsáchilas |
| c20 | ¿Cuál fue el promedio de ventas en Machala en el mes de mayo? |
| c21 | VENTAS POR PROVINCIA |
| c22 | Facturación mensual de Santa Elena |
| c23 | ¿Cuánto vendió Manta en total? |
| c24 | ventas promedio por mes en zamora chinchipe |
| c25 | Muéstrame el total vendido en Ibarra en febrero |
| c26 | ¿Cuánto se vendió en Pichincha en 2022? |
| c27 | ventas por semana en Guayas |
| c28 | ¿Cuáles fueron los productos más vendidos en Cuenca? |
| c29 | Dame las ventas del sector comercio por provincia |
| c30 | ¿Quiénes son los clientes que más compraron en Quito? |

## Prueba ciega, conjunto B (validación)

**Prompt.** Un segundo subagente, con el rol de periodista de datos, recibió la misma descripción de negocio y la petición de escribir 30 preguntas nuevas. Tampoco tuvo acceso al código. El código corregido se congeló antes con la etiqueta git `prueba-ciega-b`.

Texto del prompt (reconstrucción):

> Eres periodista de datos y estás preparando una nota sobre las ventas en el Ecuador. Tienes acceso a las ventas declaradas al Servicio de Rentas Internas (SRI) en 2023: el total vendido por mes, por provincia y por cantón, para las 24 provincias del país. Escribe 30 preguntas en español que le harías a un sistema que responde con esos datos, con tu propio vocabulario de periodista: totales, promedios, comparaciones por mes, por año, por provincia o por cantón, preguntas sobre un lugar o un mes concreto, y algunas que estos datos no puedan responder. Escribe como lo harías con prisa, sin corregir erratas. No expliques las preguntas ni las agrupes: entrega solo la lista numerada.

**Respuesta.** Las 30 preguntas, tal como se guardaron en `pruebas/preguntas_ciegas_b.pl`:

| Id | Pregunta |
| --- | --- |
| b01 | ¿Cuánto vendió en total la provincia de Manabí durante 2023? |
| b02 | ventas promedio por mes en Loja |
| b03 | Dame el total de ingresos por ventas de cada provincia |
| b04 | cuanto se vendio en Galápagos mes a mes |
| b05 | ¿Cuál fue el monto promedio de ventas por cantón en la provincia de Pichincha? |
| b06 | Quiero saber lo recaudado por ventas a nivel nacional en marzo de 2023 |
| b07 | suma de ventas por canton en morona santiago |
| b08 | ¿Cuánto se vendió en Samborondón en diciembre? |
| b09 | ventas diarias de Cuenca |
| b10 | Muéstrame la media de ventas mensual de todo el país |
| b11 | total ventas Guayaquil 2023 |
| b12 | ¿Cuál es el promedio de ventas en cada cantón de Orellana? |
| b13 | ventas de Ecuador en 2022 comparadas con 2023 |
| b14 | ¿Cuánto vendió el cantón Pedro Moncayo, en Pichincha, mes por mes? |
| b15 | monto total de ventas por año en Sucumbíos |
| b16 | lo que se vendio en Esmeraldas en julio |
| b17 | Necesito las ventas por hora del día en Quito |
| b18 | ¿En promedio cuánto se vendió cada día en Santa Elena? |
| b19 | ventas totales por provincias en el mes de agosto |
| b20 | ¿Cuánto vendieron las personas naturales frente a las sociedades en Tungurahua? |
| b21 | promedo de ventas en Zamora Chinchipe por mes |
| b22 | ingresos por ventas mensualmente en el cantón Chordeleg |
| b23 | ¿Cuál fue la suma de ventas de todo el Ecuador en 2023? |
| b24 | ventas semanales en Ambato |
| b25 | Dame el total vendido en Isabela, Galápagos, en enero |
| b26 | ¿Cuánto se vendió de combustibles en El Oro? |
| b27 | monto de ventas por cantones de Bolívar día a día |
| b28 | ventas en Pastaza en febrero por canton |
| b29 | ¿Cuál es el promedio anual de ventas de la provincia de Carchi? |
| b30 | cuanto crecieron las ventas de Imbabura respecto al 2021 |

Las erratas y la escritura informal de algunas preguntas («promedo», minúsculas, sin tildes) son de la respuesta original y se conservaron a propósito.

## Prompts de los usos 3 a 7



### Uso 3. Código de apoyo fuera de la base de conocimiento

**3a. Datos nacionales** 

> Adapta `scripts/preparar_datos.py` para que use las 24 provincias y todos los cantones de la DPA 2026, no solo Azuay, Cañar y Loja. El SRI escribe algunos cantones distinto que la DPA (por ejemplo «Quito» y «Distrito Metropolitano de Quito», o La Concordia, que el SRI registra en Esmeraldas): crúzalos con una tabla de equivalencias explícita. Descarta la «Zona en estudio» y las filas sin provincia o sin sector, e informa cuántas se descartan.

Resultado: `scripts/preparar_datos.py` (tabla `EQUIVALENCIAS`), `datos/procesados/*.csv` y el archivo generado `prolog/datos_dpa.pl`. Commit «Catalogo nacional: 24 provincias y 222 cantones de la DPA».

**3b. Comprobación numérica**

> Amplía `scripts/verificar_exactitud.py` a las 24 provincias, mostrando el nombre real de cada una. Además de comparar la suma reagregada y el promedio de promedios contra los datos del SRI, calcula el promedio como suma / conteo desde el resumen r6 y reporta su error.

Resultado: `scripts/verificar_exactitud.py` y `resultados/exactitud.csv`. Commits «Medidas derivadas…» (parte de Python) y «Comprobacion numerica con el nombre real de cada provincia».

**3c. Interfaz**

> En `interfaz/app.py`, muestra los filtros que devuelve Prolog junto a la interpretación de la pregunta, agrega ejemplos con filtros, un formulario «Otro nombre para un valor» que envíe a `/api/aprender/alias`, resúmenes con varias funciones y el promedio derivado de r6 en la comprobación numérica. Acepta el parámetro `?pregunta=` para poder repetir la captura de la Fig. 3. La interfaz no debe decidir nada: solo envía y muestra.

Resultado: `interfaz/app.py`. Commit «Servidor e interfaz: filtros, medidas derivadas y alias» (parte de la interfaz).

**3d. Depuración** 

> Al ejecutar los scripts y la interfaz aparece este error: [mensaje de error]. Encuentra la causa y corrígela sin cambiar las reglas de `prolog/`.

Resultado: correcciones en los scripts de Python y en la interfaz, incluidas en los commits anteriores.

**3e. Protocolo de la prueba ciega** 

> Diseña una prueba ciega que mida el sistema con preguntas que no se usaron para construirlo: congela el código con una etiqueta git antes de generar las preguntas, guarda las etiquetas (lecturas aceptables y resúmenes que deberían servir) antes de ejecutar, y evalúa el conjunto de validación una sola vez. Escribe `pruebas/evaluar_ciegas.pl` para calcular exactitud, precisión y sensibilidad sobre los pares (pregunta, resumen), frente a la línea base, y explica en el README cómo repetir la corrida con el código congelado usando `git worktree`.

Resultado: etiquetas git `prueba-ciega` y `prueba-ciega-b`, `pruebas/evaluar_ciegas.pl`, `resultados/ciegas_*.csv` y la sección «Prueba ciega» del README.

### Uso 4. Revisión contra el enunciado

**4a.**

> Compara la versión 2 del proyecto con la rúbrica del enunciado (criterios A1 a A8 del artículo y V1 a V6 del video). Para cada criterio indica si se cumple y con qué evidencia, y lista lo pendiente antes de la entrega.

Resultado: una lista de control de uso personal, que no forma parte de la entrega. Entre otros pendientes, señaló que este anexo debía declarar que las preguntas ciegas las escribió un modelo de lenguaje.

### Uso 5. Documentación

**5a. README** 

> Actualiza el README para la versión 2: una tabla con las mejoras (antes y ahora), el uso de filtros y alias en la interfaz, los resultados con 120 casos, la comprobación del promedio derivado y una sección de la prueba ciega con los pasos para repetirla, incluida la corrida con el código congelado.

Resultado: `README.md`. Commits «Documentacion de la version 2…», «Prueba ciega en el articulo, README…» y «README: como repetir la prueba ciega con el codigo congelado».

**5b. EVIDENCIA.md**

> Actualiza `documentacion/EVIDENCIA.md` con los números de línea del código actual y agrega filas para los predicados nuevos (filtros, medidas derivadas y alias), con la consulta que demuestra cada característica.

Resultado: `documentacion/EVIDENCIA.md`.

**5d. Guion del video**

> Escribe el guion del video de la versión 2, de máximo 5 minutos, siguiendo la Tabla 3 del enunciado: demo en vivo con filtros y medida derivada, el ciclo de aprendizaje con «Sto. Domingo» y el reinicio del servidor, las características declarativas sobre el código y en consola, y los resultados frente a la línea base y la prueba ciega.

Resultado: el guion usado para grabar el video (no forma parte de la entrega).

### Uso 6. Edición del video (texto original)

> Edita este video de demostración de software (grabación de pantalla con mi voz). Reglas:
>
> 1. DURACIÓN: el resultado final debe durar 5:00 o menos. Si se pasa, recorta silencios, pausas largas, esperas de carga y errores de tipeo. Nunca recortes resultados en pantalla ni frases completas.
> 2. NO ALTERES LA DEMO: no aceleres, reordenes ni reemplaces lo que hace el programa. Se permiten solo cortes, zoom y transiciones simples. El cierre y la reapertura del servidor (ventana "Servidor Prolog PD5") deben verse completos, aunque sea en pocos segundos, pero si nos pasamos de aun no cortamos los 8 segundos que nos sobran puedes acelerar ciertas partes del video sin que estas sean poco legibles.
> 3. SUBTÍTULOS: incrusta (quemados en la imagen, no como archivo aparte) subtítulos en español de todo lo que digo, sincronizados con el audio, en la parte inferior, letra blanca con fondo negro semitransparente, legibles y de máximo 2 líneas. Respeta los términos técnicos tal cual: Prolog, DCG, foldl, assert, backtracking, r1, r6, se_agrega_en, puede_responder.
> 4. NOMBRE EN PANTALLA: en los primeros 5 segundos, y cada vez que vuelva a hablar después de un corte largo, muestra abajo a la izquierda "Hernan Andres Merchan Rodriguez" durante 4 segundos, sin tapar los subtítulos.
> 5. ZOOM: cuando se muestre código o la consola, haz zoom a la zona que señalo para que el texto se lea en una pantalla de laptop.
> 6. AUDIO: normaliza el volumen y quita el ruido de fondo, sin música.
> 7. EXPORTA: MP4, 1920x1080, 30 fps.
>
> Si algo de estas reglas no se puede cumplir, avísame en lugar de improvisar.

Resultado: el video de funcionamiento de la versión 2, a partir de los clips grabados por el autor, con barras negras para llegar a 1920×1080 (decisión del autor). El autor revisó el video final.

### Uso 7. Este anexo (texto original)

Mensajes del autor, en orden:
> Necesito una versión ampliada del anexo de uso de IA que creamos, usando como referencia el documento guía que adjunto. Revisa ambos por tu cuenta antes de redactar.
>
> **Contexto**
> - Las modificaciones son mejoras que hice por mi cuenta, fuera del trabajo del grupo, así que la autoría del anexo es únicamente mía.

>
> **Qué debe cumplir el anexo**
> - Mantener la estructura, el enfoque y las bases del anexo original, ampliándolo solo donde haga falta.
> - Declarar que esta vez la IA tuvo un impacto mayor y explicar en qué.
> - Respetar este límite: "la IA no generó hechos, reglas ni predicados de la base de conocimiento". Si encuentras algo que lo contradiga, avísame en lugar de afirmarlo.
> - Incluir los prompts de los subagentes y también los de las demás tareas que se mencionen (por ejemplo, depuración).
>
> **Entrega**
> Únicamente el archivo del anexo.

Resultado: la sección A.2 del anexo del artículo y esta segunda parte de `documentacion/ANEXO_IA.md`.
