"""
app.py  -  Interfaz del proyecto PD5 (Streamlit)
La interfaz SOLO captura datos y muestra resultados. Cada accion se envia
al servidor Prolog (prolog/servidor.pl) por HTTP/JSON, y Prolog es quien
decide, explica y aprende.

Ejecutar (con el servidor Prolog ya iniciado):
    streamlit run interfaz/app.py
"""
import csv
import html
import os
import shutil
import subprocess

import requests
import streamlit as st

SERVIDOR = os.environ.get("PD5_SERVIDOR", "http://127.0.0.1:8085")
RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

EJEMPLOS = [
    "¿Cuánto se vendió por mes y provincia?",
    "Ventas por año y provincia",
    "Ventas por día y cantón",
    "Ventas por producto",
    "Promedio de ventas por provincia",
    "Ventas por trimestre y provincia",
    "Ventas totales",
    "Ventas por mes en Azuay",
    "Ventas por año en el cantón Cuenca",
    "Venta promedio por cantón en la provincia de Loja",
    "Ventas por mes en Sto. Domingo",
]

NOMBRES = {"dia": "día", "anio": "año", "canton": "cantón", "pais": "país",
           "categoria": "categoría", "geografia": "geografía", "maximo": "máximo",
           "minimo": "mínimo", "conteo_distinto": "conteo distinto",
           "desconocida": "desconocida"}

st.set_page_config(page_title="PD5 · Resúmenes y preguntas", layout="centered")

st.markdown("""
<style>
  #MainMenu, footer, [data-testid="stDecoration"] {visibility: hidden;}
  .block-container {padding-top: 2.5rem; max-width: 860px;}
  h1, h2, h3 {letter-spacing: -0.01em; font-weight: 600;}
  .sobre {font-size: .72rem; letter-spacing: .12em; text-transform: uppercase;
          color: #6B7685; margin-bottom: .25rem;}
  .titulo {font-size: 1.7rem; font-weight: 600; color: #1A2332; margin: 0 0 .3rem 0;}
  .bajada {color: #5B6675; font-size: .95rem; margin-bottom: 1.6rem;}
  .etiqueta {font-size: .72rem; letter-spacing: .08em; text-transform: uppercase;
             color: #6B7685; margin: 1.2rem 0 .4rem 0;}
  .chip {display: inline-block; font-family: ui-monospace, Consolas, monospace;
         font-size: .8rem; background: #F4F6F8; border: 1px solid #E3E6EA;
         border-radius: 4px; padding: 2px 8px; margin: 0 6px 6px 0; color: #1A2332;}
  .tarjeta {border: 1px solid #E3E6EA; border-left: 3px solid #C9CED6;
            border-radius: 6px; padding: 14px 18px; margin-bottom: 12px;}
  .tarjeta.si {border-left-color: #2E6B4F;}
  .tarjeta.no {border-left-color: #9B3B3B;}
  .cabeza {display: flex; justify-content: space-between; align-items: baseline;}
  .rid {font-family: ui-monospace, Consolas, monospace; color: #6B7685;
        font-size: .85rem; margin-right: 8px;}
  .rdesc {font-weight: 600; color: #1A2332;}
  .estado {font-size: .72rem; letter-spacing: .08em; text-transform: uppercase;
           font-weight: 600; padding: 2px 8px; border-radius: 3px;}
  .estado.si {color: #2E6B4F; background: #EAF2EE;}
  .estado.no {color: #9B3B3B; background: #F6ECEC;}
  .meta {font-size: .8rem; color: #6B7685; margin: 4px 0 10px 0;}
  .motivos {list-style: none; padding: 0; margin: 0;}
  .motivos li {position: relative; padding-left: 16px; margin: 4px 0;
               font-size: .92rem; color: #2B3442;}
  .motivos li:before {content: ""; position: absolute; left: 2px; top: .55em;
                      width: 6px; height: 6px; border-radius: 50%;}
  .motivos li.si:before {background: #2E6B4F;}
  .motivos li.no:before {background: #9B3B3B;}
  .resumen-linea {font-size: .92rem; color: #2B3442; margin: .2rem 0 1rem 0;}
  .resumen-linea b {color: #1A2332;}
  .chip.filtro {background: #EEF3F8; border-color: #D3DEEA;}
  .chip.desconocido {background: #F6ECEC; border-color: #E8CFCF; color: #9B3B3B;}
</style>
""", unsafe_allow_html=True)

# Comunicacion con Prolog
def get(ruta):
    return requests.get(SERVIDOR + ruta, timeout=10).json()

def post(ruta, datos):
    return requests.post(SERVIDOR + ruta, json=datos, timeout=30).json()

def servidor_activo():
    try:
        get("/api/catalogo")
        return True
    except requests.RequestException:
        return False

def mostrar_resultado(r):
    (st.success if r.get("ok") else st.error)(r["mensaje"])

def nombre(x):
    return NOMBRES.get(x, x)

def chips(lista, a, b):
    return "".join(f'<span class="chip">{html.escape(nombre(x[a]))} · '
                   f'{html.escape(nombre(x[b]))}</span>' for x in lista)

def chips_filtros(filtros):
    salida = ""
    for f in filtros:
        if f["conocido"]:
            salida += (f'<span class="chip filtro">filtro · {html.escape(nombre(f["nivel"]))} = '
                       f'{html.escape(f["valor"])}</span>')
        else:
            salida += f'<span class="chip desconocido">filtro · ¿{html.escape(f["valor"])}?</span>'
    return salida

def bonito(atomo):
    return atomo.replace("_", " ").title()

def texto_pares(lista, a, b):
    return ", ".join(f"{nombre(x[a])} · {nombre(x[b])}" for x in lista) or "—"

def etiqueta(texto):
    st.markdown(f'<div class="etiqueta">{texto}</div>', unsafe_allow_html=True)

def tarjeta(r):
    clase = "si" if r["veredicto"] == "si" else "no"
    estado = "Sirve" if clase == "si" else "No sirve"
    base = "sí" if r["linea_base"] == "si" else "no"
    motivos = "".join(f'<li class="{"si" if e["cumple"] else "no"}">{html.escape(e["texto"])}</li>'
                      for e in r["explicacion"])
    st.markdown(f"""
<div class="tarjeta {clase}">
  <div class="cabeza">
    <div><span class="rid">{r['id']}</span><span class="rdesc">{html.escape(r['descripcion'])}</span></div>
    <span class="estado {clase}">{estado}</span>
  </div>
  <div class="meta">{html.escape(texto_pares(r['dimensiones'], 'dimension', 'nivel'))}
     &nbsp;|&nbsp; {html.escape(texto_pares(r['medidas'], 'medida', 'funcion'))}
     &nbsp;|&nbsp; línea base: {base}</div>
  <ul class="motivos">{motivos}</ul>
</div>""", unsafe_allow_html=True)
    if r["arboles"]:
        with st.expander(f"Árbol de prueba de {r['id']}"):
            for a in r["arboles"]:
                st.code("\n".join(a["lineas"]), language="prolog")

# Encabezado
st.markdown("""
<div class="sobre">Universidad del Azuay · Programación Declarativa · PD5</div>
<div class="titulo">¿Este resumen sirve para responder la pregunta?</div>
<div class="bajada">Las decisiones y sus explicaciones las calcula SWI-Prolog
sobre un catálogo de resúmenes de ventas del SRI (2023).</div>
""", unsafe_allow_html=True)

if not servidor_activo():
    st.error(f"No hay conexión con el servidor Prolog en {SERVIDOR}. "
             "Inícielo con: swipl prolog/servidor.pl")
    st.stop()

tab_consulta, tab_catalogo, tab_aprender, tab_evaluacion = st.tabs(
    ["Consulta", "Catálogo", "Aprendizaje", "Evaluación"])

# Consulta
with tab_consulta:
    ejemplo = st.selectbox("Ejemplos", ["Escribir una pregunta"] + EJEMPLOS,
                           label_visibility="collapsed")
    with st.form("consulta", border=False):
        c1, c2 = st.columns([5, 1], vertical_alignment="bottom")
        # Enlace directo a una pregunta: http://localhost:8501/?pregunta=ventas+por+mes+en+Azuay
        inicial = st.query_params.get("pregunta", "")
        texto = c1.text_input("Pregunta", inicial if ejemplo == "Escribir una pregunta" else ejemplo,
                              placeholder="ventas por mes y provincia")
        enviar = c2.form_submit_button("Consultar", type="primary", use_container_width=True)
    if enviar and texto.strip():
        st.session_state["respuesta"] = post("/api/consultar", {"texto": texto})
    elif "respuesta" not in st.session_state and inicial:
        st.session_state["respuesta"] = post("/api/consultar", {"texto": inicial})

    resp = st.session_state.get("respuesta")
    if resp:
        if not resp["entendida"]:
            st.warning(resp["mensaje"])
        else:
            etiqueta("Interpretación")
            st.markdown(chips(resp["dimensiones"], "dimension", "nivel")
                        + chips(resp["medidas"], "medida", "funcion")
                        + chips_filtros(resp.get("filtros", [])), unsafe_allow_html=True)
            if resp["sirven"]:
                linea = (f"Sirven <b>{len(resp['sirven'])}</b> de {len(resp['resultados'])} resúmenes. "
                         f"El más cercano a la pregunta es <b>{resp['mejor']}</b>.")
            else:
                linea = "Ningún resumen del catálogo sirve para esta pregunta."
            st.markdown(f'<div class="resumen-linea">{linea}</div>', unsafe_allow_html=True)

            orden = sorted(resp["resultados"], key=lambda r: (r["veredicto"] != "si", r["id"]))
            for r in orden:
                tarjeta(r)

# Catalogo
with tab_catalogo:
    cat = get("/api/catalogo")
    etiqueta("Resúmenes")
    st.dataframe([{"Id": r["id"], "Descripción": r["descripcion"],
                   "Dimensiones": texto_pares(r["dimensiones"], "dimension", "nivel"),
                   "Medidas": texto_pares(r["medidas"], "medida", "funcion"),
                   "Origen": r["origen"]} for r in cat["resumenes"]],
                 hide_index=True, use_container_width=True)
    c1, c2 = st.columns(2)
    with c1:
        etiqueta("Jerarquías")
        st.dataframe([{"Nivel": nombre(j["fino"]), "Se agrega en": nombre(j["grueso"]),
                       "Origen": j["origen"]} for j in cat["jerarquia"]],
                     hide_index=True, use_container_width=True)
    with c2:
        etiqueta("Funciones de agregación")
        formulas = {d["funcion"]: d["formula"] for d in cat.get("derivadas", [])}
        st.dataframe([{"Función": nombre(m["funcion"]),
                       "Reagregable": "sí" if m["reagregable"] else "no",
                       "Se calcula como": formulas.get(m["funcion"], "")}
                      for m in cat["medidas"]], hide_index=True, use_container_width=True)
    etiqueta("Miembros reales en la base de conocimiento (DPA del INEC, 2023)")
    st.dataframe([{"Nivel": nombre(m["nivel"]), "Cantidad": m["cantidad"]}
                  for m in cat.get("miembros", [])], hide_index=True, use_container_width=True)

# Aprendizaje
with tab_aprender:
    cat = get("/api/catalogo")
    dimensiones = [d["dimension"] for d in cat["dimensiones"]]
    niveles = {d["dimension"]: d["niveles"] for d in cat["dimensiones"]}
    todos_niveles = [n for d in dimensiones for n in niveles[d]]
    st.caption("Lo aprendido se guarda en prolog/aprendido.db y se conserva "
               "al reiniciar el servidor Prolog.")

    etiqueta("Nuevo nivel")
    with st.form("nivel"):
        c1, c2 = st.columns(2)
        dim = c1.selectbox("Dimensión", dimensiones, format_func=nombre)
        nuevo = c2.text_input("Nombre del nivel", placeholder="trimestre")
        if st.form_submit_button("Guardar nivel"):
            mostrar_resultado(post("/api/aprender/nivel", {"dimension": dim, "nivel": nuevo}))

    etiqueta("Nueva relación de jerarquía")
    with st.form("jerarquia"):
        c1, c2 = st.columns(2)
        fino = c1.selectbox("Nivel", todos_niveles, format_func=nombre)
        grueso = c2.selectbox("Se agrega en", todos_niveles, format_func=nombre)
        if st.form_submit_button("Guardar relación"):
            mostrar_resultado(post("/api/aprender/jerarquia", {"fino": fino, "grueso": grueso}))

    etiqueta("Nuevo resumen")
    with st.form("resumen"):
        c1, c2 = st.columns([1, 3])
        rid = c1.text_input("Identificador", placeholder="r6")
        desc = c2.text_input("Descripción", placeholder="Ventas por trimestre y provincia")
        elegidos = {}
        for col, d in zip(st.columns(len(dimensiones)), dimensiones):
            elegidos[d] = col.selectbox(nombre(d).capitalize(), ["—"] + niveles[d], format_func=nombre)
        c1, c2 = st.columns(2)
        medida = c1.selectbox("Medida", sorted({m["medida"] for m in cat["medidas"]}))
        funciones = c2.multiselect("Funciones", [m["funcion"] for m in cat["medidas"]],
                                   default=["suma"], format_func=nombre)
        if st.form_submit_button("Guardar resumen"):
            dims = [{"dimension": d, "nivel": n} for d, n in elegidos.items() if n != "—"]
            mostrar_resultado(post("/api/aprender/resumen", {
                "id": rid, "descripcion": desc, "dimensiones": dims,
                "medidas": [{"medida": medida, "funcion": f} for f in funciones]}))

    etiqueta("Otro nombre para un valor de los filtros")
    with st.form("alias"):
        c1, c2 = st.columns(2)
        alias = c1.text_input("Nombre nuevo", placeholder="Sto. Domingo")
        destino = c2.text_input("Es el mismo que", placeholder="Santo Domingo de los Tsáchilas")
        if st.form_submit_button("Guardar nombre"):
            mostrar_resultado(post("/api/aprender/alias", {"alias": alias, "destino": destino}))
    if cat.get("alias"):
        st.dataframe([{"Nombre aprendido": a["alias"], "Valor": a["valor"]} for a in cat["alias"]],
                     hide_index=True, use_container_width=True)

    st.write("")
    if st.button("Olvidar todo lo aprendido"):
        mostrar_resultado(post("/api/olvidar", {}))

# Evaluacion
def swipl():
    return (os.environ.get("SWIPL") or shutil.which("swipl")
            or r"C:\Program Files\swipl\bin\swipl.exe")

def leer_csv(nombre_archivo):
    ruta = os.path.join(RAIZ, "resultados", nombre_archivo)
    if not os.path.exists(ruta):
        return None
    with open(ruta, encoding="utf-8") as f:
        return list(csv.DictReader(f))

with tab_evaluacion:
    st.caption("Ejecuta en Prolog los casos con respuesta conocida (pruebas/evaluar.pl) "
               "y compara la solución con la línea base de coincidencia exacta.")
    if st.button("Ejecutar evaluación", type="primary"):
        salidas = []
        with st.spinner("Evaluando casos en Prolog"):
            for args in (["evaluar.pl"], ["evaluar_ciegas.pl", "a"], ["evaluar_ciegas.pl", "b"]):
                r = subprocess.run([swipl(), os.path.join(RAIZ, "pruebas", args[0])] + args[1:],
                                   capture_output=True, text=True, encoding="utf-8", cwd=RAIZ)
                salidas.append(r.stdout + r.stderr)
        with st.expander("Salida de Prolog"):
            st.code("\n".join(salidas), language="text")

    metricas = leer_csv("metricas.csv")
    if metricas:
        m = {f["metodo"]: f for f in metricas}
        p, b = m["prolog"], m["linea_base"]
        etiqueta(f"Resultados · {p['casos']} casos")
        def pct(x):
            return f"{100 * float(x):.1f} %"

        def dif(campo):
            return f"{100 * (float(p[campo]) - float(b[campo])):+.1f} pts vs. base"

        c1, c2, c3, c4 = st.columns(4)
        c1.metric("Exactitud", pct(p["exactitud"]), dif("exactitud"))
        c2.metric("Sensibilidad", pct(p["sensibilidad"]), dif("sensibilidad"))
        c3.metric("F1", pct(p["f1"]), dif("f1"))
        c4.metric("Explicación correcta", pct(p["calidad_explicacion"]))
        st.dataframe([{"Método": "Prolog" if f["metodo"] == "prolog" else "Línea base",
                       "Aciertos": f"{f['aciertos']}/{f['casos']}", "Exactitud": f["exactitud"],
                       "Precisión": f["precision"], "Sensibilidad": f["sensibilidad"],
                       "F1": f["f1"], "Explicación": f["calidad_explicacion"]} for f in metricas],
                     hide_index=True, use_container_width=True)

    # Prueba ciega: preguntas que no se usaron para construir el sistema
    conjuntos = [("A, código congelado", "ciegas_a_antes_metricas.csv"),
                 ("A, después de corregir", "ciegas_a_metricas.csv"),
                 ("B, validación", "ciegas_b_metricas.csv")]
    filas_ciegas = []
    for nombre, archivo in conjuntos:
        datos = leer_csv(archivo)
        if not datos:
            continue
        d = {(f["prueba"], f["metodo"]): f for f in datos}
        p, b = d[("extremo_a_extremo", "prolog")], d[("extremo_a_extremo", "linea_base")]
        lect = d[("dcg_lecturas_correctas", "-")]
        fuera = d[("fuera_de_alcance_rechazadas", "-")]
        tp, tb = d[("preguntas_todo_bien", "prolog")], d[("preguntas_todo_bien", "linea_base")]
        filas_ciegas.append({
            "Conjunto": nombre,
            "Lectura DCG": f"{lect['aciertos']}/{lect['casos']}",
            "Fuera de alcance rechazadas": f"{fuera['aciertos']}/{fuera['casos']}",
            "Preguntas bien (Prolog)": f"{tp['aciertos']}/{tp['casos']}",
            "Preguntas bien (base)": f"{tb['aciertos']}/{tb['casos']}",
            "Exactitud Prolog": p["exactitud"], "Sensibilidad Prolog": p["sensibilidad"],
            "Precisión Prolog": p["precision"],
            "Exactitud base": b["exactitud"], "Sensibilidad base": b["sensibilidad"]})
    if filas_ciegas:
        etiqueta("Prueba ciega · preguntas nuevas")
        st.dataframe(filas_ciegas, hide_index=True, use_container_width=True)
        st.caption("Preguntas escritas por un modelo de lenguaje sin acceso al código "
                   "(pruebas/preguntas_ciegas_a.pl y _b.pl). El conjunto A guió las correcciones "
                   "de la gramática; el B se generó después y se evaluó una sola vez.")

    exactitud = leer_csv("exactitud.csv")
    if exactitud:
        etiqueta("Comprobación numérica con datos del SRI")
        def usd(x):
            return f"$ {float(x):,.0f}".replace(",", " ")

        st.dataframe([{"Provincia": e.get("nombre") or bonito(e["provincia"]),
                       "Suma real": usd(e["suma_real"]), "Suma desde r1": usd(e["suma_desde_r1"]),
                       "Promedio real": usd(e["promedio_real"]),
                       "Promedio de promedios (r4)": usd(e["promedio_de_promedios_r4"]),
                       "Error": f"{float(e['error_promedio_pct']):.1f} %",
                       "Suma / conteo (r6)": usd(e["promedio_derivado_r6"]),
                       "Error r6": f"{float(e['error_derivado_pct']):.1f} %"}
                      for e in exactitud],
                     hide_index=True, use_container_width=True)
        st.caption("La suma reagregada coincide con la real. El promedio de promedios no; "
                   "el promedio derivado como suma / conteo sí.")

    casos = leer_csv("casos_resultados.csv")
    if casos:
        with st.expander(f"Detalle de los {len(casos)} casos"):
            st.dataframe(casos, hide_index=True, use_container_width=True)
