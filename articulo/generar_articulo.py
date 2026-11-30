"""
generar_articulo.py
-------------------
Genera el artículo (Entregable 1) en Word a partir de la plantilla OFICIAL de
Springer LNCS (splnproc2510.docm), usando sus estilos sin modificarlos:
papertitle, author, address, abstract, keywords, heading1, heading2, p1a,
Normal, tablecaption, figurecaption, image, programcode, referenceitem.

La plantilla se descarga de la página de Springer para autores de LNCS:
  https://link.springer.com/series/558/information-for-authors-and-editors
  (Microsoft Word Proceedings Template ZIP -> splnproc2510.docm)

Uso:
  python articulo/generar_articulo.py RUTA/splnproc2510.docm

Salida: articulo/PF_PD5_Merchan_Maldonado_Rojas.docx (sin macros)

Marcado de texto en este script:  *cursiva*  **negrita**  `código`
"""
import os
import re
import struct
import sys
import zipfile
from xml.sax.saxutils import escape

AQUI = os.path.dirname(os.path.abspath(__file__))
SALIDA = os.path.join(AQUI, "PF_PD5_Merchan_Maldonado_Rojas.docx")
FIGURA = os.path.join(AQUI, "figuras", "arquitectura.png")

# ======================================================================
# Utilidades XML
# ======================================================================

def runs(texto, base_rpr=""):
    """Convierte el marcado *cursiva*, **negrita** y `código` en runs."""
    salida = []
    for parte in re.split(r"(\*\*[^*]+\*\*|\*[^*]+\*|`[^`]+`)", texto):
        if not parte:
            continue
        rpr = base_rpr
        if parte.startswith("**"):
            parte, rpr = parte[2:-2], rpr + "<w:b/>"
        elif parte.startswith("*"):
            parte, rpr = parte[1:-1], rpr + "<w:i/>"
        elif parte.startswith("`"):
            parte = parte[1:-1]
            rpr = rpr + '<w:rFonts w:ascii="Courier New" w:hAnsi="Courier New"/><w:sz w:val="18"/>'
        rpr_xml = f"<w:rPr>{rpr}</w:rPr>" if rpr else ""
        salida.append(f'<w:r>{rpr_xml}<w:t xml:space="preserve">{escape(parte)}</w:t></w:r>')
    return "".join(salida)


def p(estilo, texto="", extra_ppr="", contenido=None):
    ppr = f'<w:pPr><w:pStyle w:val="{estilo}"/>{extra_ppr}</w:pPr>'
    return f"<w:p>{ppr}{contenido if contenido is not None else runs(texto)}</w:p>"


def campo_seq(nombre, numero):
    b = "<w:rPr><w:b/></w:rPr>"
    return (f'<w:r>{b}<w:fldChar w:fldCharType="begin"/></w:r>'
            f'<w:r>{b}<w:instrText xml:space="preserve"> SEQ "{nombre}" \\* MERGEFORMAT </w:instrText></w:r>'
            f'<w:r>{b}<w:fldChar w:fldCharType="separate"/></w:r>'
            f'<w:r><w:rPr><w:b/><w:noProof/></w:rPr><w:t>{numero}</w:t></w:r>'
            f'<w:r>{b}<w:fldChar w:fldCharType="end"/></w:r>')


CONTADOR = {"Table": 0, "Figure": 0}


def leyenda_tabla(texto):
    CONTADOR["Table"] += 1
    n = CONTADOR["Table"]
    c = (runs("Tabla ", "<w:b/>") + campo_seq("Table", n) + runs(".", "<w:b/>") + runs(" " + texto))
    return p("tablecaption", contenido=c)


def leyenda_figura(texto):
    CONTADOR["Figure"] += 1
    n = CONTADOR["Figure"]
    c = (runs("Fig. ", "<w:b/>") + campo_seq("Figure", n) + runs(".", "<w:b/>") + runs(" " + texto))
    return p("figurecaption", contenido=c)


def tabla(cabecera, filas, anchos, alineacion=None):
    """Tabla al estilo de la plantilla LNCS: filetes arriba, bajo la cabecera y abajo."""
    total = sum(anchos)
    alineacion = alineacion or ["left"] * len(anchos)
    grid = "".join(f'<w:gridCol w:w="{a}"/>' for a in anchos)

    def celda(texto, ancho, jc, bordes):
        tcb = "".join(f'<w:{b} w:val="single" w:sz="{s}" w:space="0" w:color="000000"/>' for b, s in bordes)
        tcb = f"<w:tcBorders>{tcb}</w:tcBorders>" if tcb else ""
        contenido = runs(texto, '<w:sz w:val="16"/><w:szCs w:val="16"/>')
        par = (f'<w:p><w:pPr><w:ind w:firstLine="0"/><w:jc w:val="{jc}"/>'
               f'<w:rPr><w:sz w:val="16"/><w:szCs w:val="16"/></w:rPr></w:pPr>'
               f'{contenido}</w:p>')
        return f'<w:tc><w:tcPr><w:tcW w:w="{ancho}" w:type="dxa"/>{tcb}</w:tcPr>{par}</w:tc>'

    def fila(valores, bordes, negrita=False):
        celdas = "".join(celda(f"**{v}**" if negrita and v else v, a, j, bordes)
                         for v, a, j in zip(valores, anchos, alineacion))
        return f'<w:tr><w:trPr><w:cantSplit/><w:jc w:val="center"/></w:trPr>{celdas}</w:tr>'

    xml = [f'<w:tbl><w:tblPr><w:tblW w:w="{total}" w:type="dxa"/><w:jc w:val="center"/>'
           f'<w:tblLayout w:type="fixed"/><w:tblCellMar><w:left w:w="57" w:type="dxa"/>'
           f'<w:right w:w="57" w:type="dxa"/></w:tblCellMar></w:tblPr><w:tblGrid>{grid}</w:tblGrid>',
           fila(cabecera, [("top", 12), ("bottom", 6)])]
    for i, f in enumerate(filas):
        xml.append(fila(f, [("bottom", 12)] if i == len(filas) - 1 else []))
    xml.append("</w:tbl>")
    return "".join(xml)


def codigo(lineas):
    return "".join(
        f'<w:p><w:pPr><w:pStyle w:val="programcode"/></w:pPr>'
        f'<w:r><w:rPr><w:sz w:val="16"/></w:rPr><w:t xml:space="preserve">{escape(l)}</w:t></w:r></w:p>'
        for l in lineas)


def imagen(rid, ancho_cm):
    with open(FIGURA, "rb") as f:
        f.read(16)
        w, h = struct.unpack(">II", f.read(8))
    cx = int(ancho_cm * 360000)
    cy = int(cx * h / w)
    return (f'<w:p><w:pPr><w:pStyle w:val="image"/></w:pPr><w:r><w:drawing>'
            f'<wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="{cx}" cy="{cy}"/>'
            f'<wp:docPr id="1" name="arquitectura"/><a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">'
            f'<a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
            f'<pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">'
            f'<pic:nvPicPr><pic:cNvPr id="1" name="arquitectura.png"/><pic:cNvPicPr/></pic:nvPicPr>'
            f'<pic:blipFill><a:blip r:embed="{rid}"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
            f'<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="{cx}" cy="{cy}"/></a:xfrm>'
            f'<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic>'
            f'</wp:inline></w:drawing></w:r></w:p>')


def recuadro_pendiente(texto, alto_cm=3.2):
    """Marcador para la captura que el equipo debe insertar."""
    alto = int(alto_cm * 567)
    contenido = runs(texto, '<w:color w:val="808080"/><w:sz w:val="18"/>')
    return (f'<w:tbl><w:tblPr><w:tblW w:w="6200" w:type="dxa"/><w:jc w:val="center"/>'
            f'<w:tblBorders><w:top w:val="dashed" w:sz="6" w:space="0" w:color="808080"/>'
            f'<w:left w:val="dashed" w:sz="6" w:space="0" w:color="808080"/>'
            f'<w:bottom w:val="dashed" w:sz="6" w:space="0" w:color="808080"/>'
            f'<w:right w:val="dashed" w:sz="6" w:space="0" w:color="808080"/></w:tblBorders></w:tblPr>'
            f'<w:tblGrid><w:gridCol w:w="6200"/></w:tblGrid><w:tr><w:trPr><w:trHeight w:val="{alto}"/></w:trPr>'
            f'<w:tc><w:tcPr><w:tcW w:w="6200" w:type="dxa"/><w:vAlign w:val="center"/></w:tcPr>'
            f'<w:p><w:pPr><w:ind w:firstLine="0"/><w:jc w:val="center"/></w:pPr>'
            f'{contenido}</w:p></w:tc></w:tr></w:tbl>')


def nota_al_pie_ref(n):
    return f'<w:r><w:rPr><w:rStyle w:val="footnote reference"/></w:rPr><w:footnoteReference w:id="{n}"/></w:r>'


# ======================================================================
# Contenido del artículo
# ======================================================================

TITULO = "¿Este resumen sirve para responder esta pregunta? Decisión explicable sobre resúmenes agregados con Prolog"
AUTORES = "Hernan Andres Merchan Rodriguez, Alan Daniel Maldonado Correa y Marco Rafael Rojas Vintimilla"
AFILIACION = "Escuela de Ingeniería en Ciencias de la Computación, Universidad del Azuay, Cuenca, Ecuador"

RESUMEN = (
    "Las plataformas que permiten a un modelo de lenguaje responder preguntas de negocio sin acceder "
    "a los datos crudos, como KORI, dependen de un catálogo de resúmenes agregados. Antes de usar un "
    "resumen hay que decidir si contiene la información que pide la pregunta: si sus dimensiones están "
    "a un nivel igual o más fino que el solicitado y si sus medidas pueden volver a agregarse sin perder "
    "exactitud. Este trabajo presenta una solución en SWI-Prolog que toma esa decisión y la explica. La "
    "base de conocimiento describe jerarquías de dimensiones (día–mes–año y cantón–provincia–país), "
    "funciones de agregación y un catálogo de cinco resúmenes construidos con datos reales de ventas del "
    "Servicio de Rentas Internas del Ecuador (2023) y con la división político-administrativa del INEC. "
    "Las preguntas en español se interpretan con una gramática DCG; la decisión se obtiene con predicados "
    "recursivos sobre las jerarquías y sobre las listas de dimensiones; un meta-intérprete construye el "
    "árbol de prueba, y el sistema aprende de forma persistente niveles, relaciones y resúmenes nuevos. "
    "En 65 casos con respuesta conocida, la solución acertó en todos e identificó la causa correcta, "
    "mientras que una línea base de coincidencia exacta alcanzó una exactitud de 78,5 % y una "
    "sensibilidad de 17,6 %. Con los datos reales se comprobó además que reagregar sumas es exacto y que "
    "promediar promedios produce errores de hasta 27 %.")

CLAVES = "Programación lógica · Prolog · OLAP · Reagregabilidad · Explicabilidad · Aprendizaje persistente."

ABSTRACT_EN = (
    "**Does this summary answer this question? Explainable decisions over aggregated summaries with "
    "Prolog.** Before a language model answers a business question from a catalog of pre-aggregated "
    "summaries, one must decide whether a summary has the requested dimensions at the same or a finer "
    "level and whether its measures can be re-aggregated exactly. We present an SWI-Prolog solution that "
    "makes and explains this decision, built on real 2023 sales data from Ecuador. On 65 test cases it "
    "was always correct, while an exact-match baseline reached 78.5 % accuracy and 17.6 % recall.")

REFERENCIAS = [
    "Kowalski, R.: Algorithm = logic + control. Commun. ACM **22**(7), 424–436 (1979). https://doi.org/10.1145/359131.359136",
    "Lloyd, J.W.: Foundations of Logic Programming. Springer, Heidelberg (1987). https://doi.org/10.1007/978-3-642-83189-8",
    "Robinson, J.A.: A machine-oriented logic based on the resolution principle. J. ACM **12**(1), 23–41 (1965). https://doi.org/10.1145/321250.321253",
    "Clark, K.L.: Negation as failure. In: Logic and Data Bases, pp. 293–322. Springer US (1978). https://doi.org/10.1007/978-1-4684-3384-5_11",
    "Pereira, F.C.N., Warren, D.H.D.: Definite clause grammars for language analysis—a survey of the formalism and a comparison with augmented transition networks. Artif. Intell. **13**(3), 231–278 (1980). https://doi.org/10.1016/0004-3702(80)90003-X",
    "Shapiro, E.Y.: Algorithmic Program Debugging. MIT Press, Cambridge (1983). ISBN 0-262-19218-7",
    "Sterling, L., Shapiro, E.: The Art of Prolog: Advanced Programming Techniques, 2nd edn. MIT Press, Cambridge (1994). ISBN 0-262-19338-8",
    "Wielemaker, J., Schrijvers, T., Triska, M., Lager, T.: SWI-Prolog. Theory Pract. Log. Program. **12**(1–2), 67–96 (2012). https://doi.org/10.1017/S1471068411000494",
    "Gray, J., Chaudhuri, S., Bosworth, A., Layman, A., Reichart, D., Venkatrao, M., Pellow, F., Pirahesh, H.: Data cube: a relational aggregation operator generalizing group-by, cross-tab, and sub-totals. Data Min. Knowl. Discov. **1**(1), 29–53 (1997). https://doi.org/10.1023/A:1009726021843",
    "Harinarayan, V., Rajaraman, A., Ullman, J.D.: Implementing data cubes efficiently. In: Proceedings of the 1996 ACM SIGMOD International Conference on Management of Data, pp. 205–216. ACM (1996). https://doi.org/10.1145/233269.233333",
    "Halevy, A.Y.: Answering queries using views: a survey. VLDB J. **10**(4), 270–294 (2001). https://doi.org/10.1007/s007780100054",
    "Lenz, H.-J., Shoshani, A.: Summarizability in OLAP and statistical data bases. In: Proceedings of the Ninth International Conference on Scientific and Statistical Database Management, pp. 132–143. IEEE (1997). https://doi.org/10.1109/SSDM.1997.621175",
    "Mazón, J.-N., Lechtenbörger, J., Trujillo, J.: A survey on summarizability issues in multidimensional modeling. Data Knowl. Eng. **68**(12), 1452–1469 (2009). https://doi.org/10.1016/j.datak.2009.07.010",
    "Hurtado, C.A., Mendelzon, A.O.: Reasoning about summarizability in heterogeneous multidimensional schemas. In: Database Theory — ICDT 2001. LNCS, pp. 375–389. Springer, Heidelberg (2001). https://doi.org/10.1007/3-540-44503-X_24",
    "Ceri, S., Gottlob, G., Tanca, L.: What you always wanted to know about Datalog (and never dared to ask). IEEE Trans. Knowl. Data Eng. **1**(1), 146–166 (1989). https://doi.org/10.1109/69.43410",
    "Yu, T., Zhang, R., Yang, K., Yasunaga, M., Wang, D., Li, Z., Ma, J., Li, I., Yao, Q., Roman, S., Zhang, Z., Radev, D.: Spider: a large-scale human-labeled dataset for complex and cross-domain semantic parsing and text-to-SQL task. In: Proceedings of the 2018 Conference on Empirical Methods in Natural Language Processing, pp. 3911–3921. ACL (2018). https://doi.org/10.18653/v1/D18-1425",
    "Kimball, R., Ross, M.: The Data Warehouse Toolkit: The Definitive Guide to Dimensional Modeling, 3rd edn. Wiley, Indianapolis (2013). ISBN 978-1-118-53080-1",
]


def cuerpo():
    b = []
    H1 = lambda t: b.append(p("heading1", t))
    H2 = lambda t: b.append(p("heading2", t))
    P1 = lambda t: b.append(p("p1a", t))       # primer párrafo tras un encabezado
    P = lambda t: b.append(p("Normal", t))

    # ---------------- Título, autores, resumen ----------------
    b.append(p("papertitle", TITULO))
    b.append(p("author", AUTORES))
    b.append(p("address", AFILIACION))
    b.append(p("abstract", extra_ppr='<w:spacing w:after="0"/><w:ind w:firstLine="0"/>',
               contenido=runs("Resumen. ", "<w:b/><w:bCs/>") + runs(RESUMEN)))
    b.append(p("keywords", contenido=runs("Palabras clave:", "<w:b/><w:bCs/>") + runs(" " + CLAVES)))
    b.append(p("abstract", extra_ppr='<w:spacing w:after="0"/><w:ind w:firstLine="0"/>',
               contenido=runs("Abstract. ", "<w:b/><w:bCs/>") + runs(ABSTRACT_EN)))

    # ---------------- 1. Introducción ----------------
    H1("Introducción")
    P1("El proyecto KORI del LIDI parte de datos crudos con millones de filas y construye un *modelo "
       "semántico*, que explica qué significa cada columna, y un *catálogo de piezas*: resúmenes exactos "
       "y listos para usar. Con ellos, una inteligencia artificial puede responder preguntas de negocio "
       "sin ver las filas originales. Pero entonces ya no basta con generar una consulta: hay que elegir "
       "una pieza del catálogo que realmente contenga la respuesta.")
    P("Ese es el problema de este trabajo. Con un resumen de ventas por día y cantón se puede responder "
      "«ventas por mes y provincia», porque los días se juntan en meses y los cantones en provincias, "
      "pero no «ventas por producto», porque el producto no está en el resumen. Además, si la medida "
      "guardada es un promedio, volver a agregarla no da el valor correcto. Elegir mal produce respuestas "
      "plausibles pero erróneas, y no explicar la elección impide auditarla.")
    P("El objetivo es programar en Prolog la decisión de si una pregunta se puede responder con un "
      "resumen ya preparado, explicando por qué sí o por qué no. El grupo aporta: (i) una base de "
      "conocimiento con datos reales del Ecuador; (ii) reglas recursivas que consideran jerarquías, "
      "dimensiones sobrantes y reagregabilidad; (iii) explicaciones en español con árbol de prueba; "
      "(iv) aprendizaje persistente, y (v) una evaluación frente a una línea base, con una comprobación "
      "numérica sobre los datos.")

    # ---------------- 2. Fundamentos ----------------
    H1("Fundamentos y trabajos relacionados")
    H2("Fundamentos de programación lógica")
    P1("Un programa Prolog es un conjunto de cláusulas de Horn, hechos y reglas H ← B1, …, Bn, cuya "
       "lectura declarativa es «H es verdadero si B1, …, Bn lo son» [1, 2]. La ejecución sigue la "
       "resolución SLD, derivada del principio de resolución de Robinson [3]: el intérprete toma el "
       "objetivo más a la izquierda, lo *unifica* con la cabeza de una cláusula y, si una rama falla, "
       "vuelve atrás (*backtracking*) para probar la siguiente. La unificación calcula la sustitución más "
       "general que iguala dos términos, por lo que un predicado puede consultarse en varias direcciones. "
       "La negación por fallo (`\\+`) considera falso lo que no puede demostrarse [4]. Las gramáticas DCG "
       "escriben analizadores como reglas lógicas [5], y los meta-intérpretes permiten construir "
       "explicaciones y depurar [6, 7]. La implementación usa SWI-Prolog [8].")
    H2("Trabajos relacionados")
    P1("El cubo de datos [9] formalizó la agregación por todas las combinaciones de dimensiones, y "
       "Harinarayan et al. [10] modelaron las vistas agregadas como un retículo en el que una vista se "
       "calcula desde otra más detallada; ese retículo es nuestra idea base, pero ellos optimizan el costo "
       "dentro del gestor sin explicar la decisión. La reescritura de consultas usando vistas [11] resuelve "
       "un problema más general, a costa de una teoría que no produce explicaciones legibles. Lenz y "
       "Shoshani [12] y Mazón et al. [13] fijaron las condiciones de *reagregabilidad*: jerarquías "
       "disjuntas y completas, y compatibilidad entre medida y función de agregación; Hurtado y Mendelzon "
       "[14] razonaron sobre ellas en jerarquías heterogéneas. Implementamos la segunda condición y "
       "suponemos la primera, que se cumple en el calendario y en la división político-administrativa. "
       "Datalog [15] muestra que la recursión es natural en lógica; aquí se aplica al esquema del catálogo y "
       "no a los datos. Los enfoques de texto a SQL, como los evaluados en Spider [16], consultan tablas "
       "crudas sin garantizar que un resumen contenga la respuesta. Nuestra diferencia es reunir decisión, "
       "justificación en lenguaje natural y aprendizaje del esquema en un programa declarativo pequeño y "
       "auditable.")

    # ---------------- 3. Diseño ----------------
    H1("Diseño de la solución")
    H2("Arquitectura y origen de los datos")
    P1("La interfaz (Python con Streamlit) solo captura la pregunta y muestra la respuesta; se comunica "
       "por HTTP/JSON con un servidor de SWI-Prolog donde ocurren la decisión, la interpretación, la "
       "explicación y el aprendizaje (Fig. 1). Los datos provienen de la División Político-Administrativa "
       "2026 del INEC y de las ventas declaradas al SRI en 2023 (formulario 104, licencia CC-BY; 47 996 "
       "filas por mes, cantón y sector). Para una base de conocimiento pequeña se tomaron Azuay, Cañar y "
       "Loja: 7 959 filas y 38 cantones. Un script une ambas fuentes, genera los hechos con los miembros "
       "reales y calcula los cinco resúmenes del catálogo (Tabla 1).")
    b.append("__IMAGEN__")
    b.append(leyenda_figura("Arquitectura de la solución: interfaz → Prolog → base de conocimiento."))
    b.append(leyenda_tabla("Catálogo de resúmenes construidos con los datos del SRI."))
    b.append(tabla(["Id", "Dimensiones (nivel)", "Medida"],
                   [["r1", "tiempo (mes), geografía (cantón)", "ventas, suma"],
                    ["r2", "tiempo (año), geografía (provincia)", "ventas, suma"],
                    ["r3", "tiempo (mes), geografía (país)", "ventas, suma"],
                    ["r4", "tiempo (mes), geografía (cantón)", "ventas, promedio"],
                    ["r5", "geografía (cantón)", "ventas, suma"]],
                   [700, 3600, 1800]))
    H2("Representación del conocimiento y reglas")
    P1("Las dimensiones de un resumen o de una pregunta son listas de pares `Dimension-Nivel`, como en el "
       "modelado dimensional [17] (por ejemplo, `[tiempo-mes, geografia-canton]`), y las medidas son pares "
       "`Medida-Funcion`; así, saber si un resumen tiene una dimensión es una unificación. La jerarquía se "
       "guarda solo como pasos directos (`sube_base(dia, mes)`) y los indirectos se deducen por recursión, "
       "lo que evita inconsistencias al aprender un nivel. La reagregabilidad se declara por función "
       "(`reagregable(suma)`), porque depende de la agregación y no de la medida [12]. Los miembros reales "
       "(`ubicado_en(cuenca, azuay)`) no intervienen en la decisión, que es de esquema, pero ilustran la "
       "explicación; separar esquema y datos permite decidir sin leer las filas, como propone KORI.")
    P("Un resumen sirve cuando (1) cada dimensión pedida está en él a un nivel igual o más fino; (2) cada "
      "medida pedida está con la misma función, y (3) si hay que volver a agregar, porque se sube de nivel "
      "o sobra una dimensión, la función es reagregable. Cada comprobación produce un motivo `si(...)` o "
      "`no(...)`; el veredicto es negativo si hay algún motivo negativo, y los motivos se traducen a "
      "español. Si varios resúmenes sirven, se propone el de menor costo (niveles subidos más dimensiones "
      "colapsadas).")

    # ---------------- 4. Implementación ----------------
    H1("Implementación declarativa")
    b.append(p("p1a", contenido=runs(
        "La Tabla 2 resume dónde y cómo se usó cada característica de la programación declarativa; el "
        "código está en el repositorio del proyecto") + nota_al_pie_ref(1) + runs(".")))
    b.append(leyenda_tabla("Evidencia de las características declarativas (archivo:línea en el repositorio)."))
    b.append(tabla(
        ["Característica", "Predicado (archivo:línea)", "Cómo se usó en la solución", "Minuto"],
        [["Base de conocimiento", "resumen_base/4 (catalogo.pl:16)", "Catálogo, jerarquías y 38 cantones reales", ""],
         ["Recursividad (dominio)", "se_agrega_en/2 (reglas.pl:49)", "Saber si un nivel se junta en otro", ""],
         ["Recursividad (listas)", "revisar_dimensiones/3 (reglas.pl:97)", "Un motivo por cada dimensión pedida", ""],
         ["Aprendizaje", "aprender_jerarquia/3 (aprendizaje.pl:73)", "Guarda lo aprendido en aprendido.db", ""],
         ["Unificación", "revisar_dimension/4 (reglas.pl:107)", "member(D-NivelR, DimsR) da el nivel del resumen", ""],
         ["Backtracking", "camino/3 (reglas.pl:58)", "Prueba pasos de la jerarquía hasta hallar camino", ""],
         ["Negación por fallo", "revisar_dimension/4 (reglas.pl:105)", "Si no se demuestra la dimensión, falta", ""],
         ["Orden superior", "foldl/4, exclude/3 (reglas.pl:170, 122)", "Costo de los motivos; dimensiones sobrantes", ""],
         ["Multidireccional", "se_agrega_en/2 (reglas.pl:49)", "se_agrega_en(dia,X) y se_agrega_en(X,pais)", ""],
         ["Gramática DCG", "consulta//2 (parser.pl:45)", "Pregunta en español → dimensiones y medidas", ""],
         ["Explicación", "demostrar/2 (meta.pl:13)", "Meta-intérprete que arma el árbol de prueba", ""],
         ["Corte", "motivo_nivel/4 (reglas.pl:111)", "Corte rojo: «mismo nivel» no es también «subida»", ""]],
        [1300, 2300, 2650, 650], ["left", "left", "left", "center"]))
    H2("Recursividad y aprendizaje")
    P1("En la Fig. 2, `se_agrega_en/2` es la clausura transitiva de la relación directa `sube_a/2` (caso "
       "base: un paso; caso recursivo: pasar por un nivel intermedio), y `revisar_dimensiones/3` recorre "
       "la lista de dimensiones de la pregunta (caso base: lista vacía; caso recursivo: revisar la cabeza "
       "y continuar con el resto). El aprendizaje se declara con `library(persistency)`: cada "
       "`assert_`/`retractall_` se registra en `aprendido.db`, que se relee al iniciar. Antes de guardar "
       "una relación se valida que no cree un ciclo. En la demostración, el sistema no conoce el nivel "
       "*trimestre*; el usuario enseña mes → trimestre → año y, tras reiniciar, r1 pasa a servir para "
       "«ventas por trimestre y provincia».")
    b.append(codigo([
        "se_agrega_en(F, G) :- sube_a(F, G).                  % caso base",
        "se_agrega_en(F, G) :- sube_a(F, I), se_agrega_en(I, G). % recursivo",
        "revisar_dimensiones([], _, []).                      % caso base",
        "revisar_dimensiones([D-N|Resto], DimsR, [M|Ms]) :-   % recursivo",
        "    revisar_dimension(D, N, DimsR, M),",
        "    revisar_dimensiones(Resto, DimsR, Ms).",
        ":- persistent sube_aprendido(fino:atom, grueso:atom).",
        "aprender_jerarquia(F, G, error(ciclo)) :- se_agrega_en(G, F), !.",
        "aprender_jerarquia(F, G, ok) :- assert_sube_aprendido(F, G)."]))
    b.append(leyenda_figura("Recursividad (reglas.pl) y aprendizaje persistente (aprendizaje.pl), simplificados."))
    H2("Lectura declarativa y operacional")
    P1("Declarativamente, `se_agrega_en/2` dice: «un nivel se agrega en otro si sube directamente a él o "
       "si sube a un intermedio que se agrega en él»; no fija un orden de búsqueda y vale en cualquier "
       "dirección. Operacionalmente, para `?- se_agrega_en(dia, anio)` la primera cláusula busca "
       "`sube_a(dia, anio)` y falla; por backtracking la segunda unifica `Intermedio = mes` y llama a "
       "`se_agrega_en(mes, anio)`, que tiene éxito. Ambas lecturas dan el mismo resultado, pero no el mismo "
       "comportamiento: si se invierte el orden de las metas del caso recursivo, el significado no cambia, "
       "pero la recursión por la izquierda impide terminar cuando la respuesta es negativa. Por eso "
       "también el aprendizaje rechaza los ciclos.")

    # ---------------- 5. Experimentación ----------------
    H1("Experimentación y resultados")
    P1("Se combinaron 12 preguntas en español con los 5 resúmenes (60 casos) y se añadieron 5 casos que se "
       "evalúan tras enseñar el nivel trimestre: 65 casos, 17 de ellos con respuesta «sí». La respuesta "
       "esperada y su causa (por ejemplo, «falta la dimensión tiempo») se etiquetaron a mano antes de "
       "ejecutar el sistema, y cada pregunta se procesa desde su texto con la DCG. Se midieron exactitud, "
       "precisión, sensibilidad y F1 («sirve» como clase positiva) y la calidad de las explicaciones: el "
       "porcentaje de casos con veredicto correcto en que algún motivo unifica con la causa esperada. La "
       "línea base es la regla de un catálogo sin modelo semántico: un resumen sirve solo si tiene "
       "exactamente las mismas dimensiones y niveles que la pregunta.")
    P("La Tabla 3 muestra que la solución acertó los 65 casos e identificó la causa en todos. La línea base "
      "nunca dijo «sí» por error, pero solo reconoció 3 de los 17 resúmenes que sirven; sus 14 errores son "
      "casos que exigen subir por la jerarquía («ventas por año» desde un resumen mensual) o colapsar una "
      "dimensión («ventas totales»), justamente los que justifican tener un catálogo. La DCG interpretó 11 "
      "de 12 preguntas antes del aprendizaje; la restante usaba *trimestre* y se interpretó bien después "
      "de aprenderlo.")
    b.append(leyenda_tabla("Resultados en 65 casos con respuesta conocida."))
    b.append(tabla(["Método", "Aciertos", "Exactitud", "Precisión", "Sensibilidad", "F1", "Explicación"],
                   [["Prolog (este trabajo)", "65/65", "1,000", "1,000", "1,000", "1,000", "1,000"],
                    ["Línea base", "51/65", "0,785", "1,000", "0,176", "0,299", "—"]],
                   [1700, 750, 800, 800, 950, 650, 950],
                   ["left"] + ["center"] * 6))
    P("Para validar la reagregabilidad con los datos se recalcularon los totales por provincia desde r1 y "
      "desde el promedio de r4 (Tabla 4). La suma reagregada coincide al centavo con la real en las tres "
      "provincias; el promedio de promedios la subestima entre 10,5 % y 27,0 %, porque los cantones con "
      "más registros pesan igual que los pequeños. La Fig. 3 muestra la respuesta del sistema en la "
      "interfaz.")
    b.append(leyenda_tabla("Comprobación numérica con las ventas del SRI 2023 (USD)."))
    b.append(tabla(["Provincia", "Suma real", "Suma desde r1", "Promedio real", "Prom. de promedios", "Error"],
                   [["Azuay", "9 454 399 826,95", "9 454 399 826,95", "3 056 708,64", "2 231 333,91", "−27,0 %"],
                    ["Cañar", "1 032 785 120,29", "1 032 785 120,29", "679 911,20", "608 706,44", "−10,5 %"],
                    ["Loja", "2 149 213 461,42", "2 149 213 461,42", "642 131,30", "518 423,50", "−19,3 %"]],
                   [800, 1400, 1400, 1100, 1300, 750],
                   ["left"] + ["right"] * 5))
    b.append("__CAPTURA__")
    b.append(leyenda_figura("Interfaz: veredicto, explicación y árbol de prueba para una pregunta."))
    P("**Limitaciones.** Los casos fueron diseñados por el propio equipo: miden que las reglas cumplen la "
      "especificación, no su desempeño ante preguntas desconocidas. La gramática cubre un vocabulario "
      "reducido, el modelo supone jerarquías estrictas y completas [13], no hay filtros («solo Azuay») ni "
      "medidas derivadas, y el nivel país de r3 representa solo las tres provincias estudiadas.")

    # ---------------- 6. Conclusiones ----------------
    H1("Conclusiones y trabajo futuro")
    P1("Decidir si un resumen sirve para una pregunta se expresa naturalmente como programa lógico: las "
       "jerarquías son relaciones transitivas, la ausencia de una dimensión es negación por fallo y la "
       "explicación es el rastro de la demostración. El sistema eligió bien en todos los casos, explicó "
       "cada decisión y conservó lo aprendido tras reiniciarse, mientras la coincidencia exacta perdió 14 "
       "de 17 resúmenes útiles; con datos reales, ignorar la regla de los promedios produce errores de "
       "hasta 27 %. Como trabajo futuro se proponen filtros y medidas derivadas, preguntas de usuarios "
       "externos, un catálogo nacional y la integración en KORI, donde las explicaciones pueden servir como "
       "contexto verificable para el modelo de lenguaje.")

    # ---------------- Referencias ----------------
    b.append(p("heading1", "Referencias",
               extra_ppr='<w:numPr><w:ilvl w:val="0"/><w:numId w:val="0"/></w:numPr><w:ind w:left="567" w:hanging="567"/>'))
    for r in REFERENCIAS:
        b.append(p("referenceitem", r))

    # ---------------- Anexo (en blanco según el enunciado) ----------------
    b.append('<w:p><w:r><w:br w:type="page"/></w:r></w:p>')
    b.append(p("heading1", "Anexo: declaración de uso de inteligencia artificial",
               extra_ppr='<w:numPr><w:ilvl w:val="0"/><w:numId w:val="0"/></w:numPr><w:ind w:left="0" w:firstLine="0"/>'))
    b.append(p("p1a", "[PENDIENTE: según la sección 8 del enunciado, este anexo se completa cuando el "
                      "docente publique las indicaciones. No cuenta en la extensión del artículo.]"))
    return b


NOTA_1 = ("Repositorio: https://github.com/Mercho-OS/ProyectoDeProlog. "
          "Video de funcionamiento: [PENDIENTE: enlace al video].")


# ======================================================================
# Ensamblado del paquete .docx a partir de la plantilla
# ======================================================================

def construir(plantilla):
    z = zipfile.ZipFile(plantilla)
    doc = z.read("word/document.xml").decode("utf-8-sig")
    apertura = doc[:doc.index("<w:body>") + len("<w:body>")]
    sect = re.search(r"<w:sectPr.*?</w:sectPr>", doc, flags=re.S).group(0)

    partes = []
    for bloque in cuerpo():
        if bloque == "__IMAGEN__":
            partes.append(imagen("rIdFigArq", 12.0))
        elif bloque == "__CAPTURA__":
            partes.append(recuadro_pendiente(
                "[PENDIENTE: captura de la pestaña Consulta con la pregunta "
                "«¿Cuánto se vendió por mes y provincia?»]"))
        else:
            partes.append(bloque)
    documento = apertura + "".join(partes) + sect + "</w:body></w:document>"

    # Encabezados de página (running heads)
    h1 = z.read("word/header1.xml").decode("utf-8-sig").replace(
        "F. Author and S. Author", "H. A. Merchan Rodriguez et al.")
    h2 = z.read("word/header2.xml").decode("utf-8-sig").replace(
        "Contribution Title (shortened if too long) ",
        "Decisión explicable sobre resúmenes agregados con Prolog")

    # Nota al pie
    fn = z.read("word/footnotes.xml").decode("utf-8-sig")
    nota = ('<w:footnote w:id="1"><w:p><w:pPr><w:pStyle w:val="footnote text"/></w:pPr>'
            '<w:r><w:rPr><w:rStyle w:val="footnote reference"/></w:rPr><w:footnoteRef/></w:r>'
            f'<w:r><w:t xml:space="preserve"> {escape(NOTA_1)}</w:t></w:r></w:p></w:footnote>')
    fn = fn.replace("</w:footnotes>", nota + "</w:footnotes>")

    # Relaciones: quitar macros y el gráfico de ejemplo; agregar la figura
    rels = z.read("word/_rels/document.xml.rels").decode("utf-8-sig")
    rels = re.sub(r'<Relationship [^>]*Type="[^"]*/(vbaProject|chart)"[^>]*/>', "", rels)
    rels = rels.replace("</Relationships>",
                        '<Relationship Id="rIdFigArq" Type="http://schemas.openxmlformats.org/'
                        'officeDocument/2006/relationships/image" Target="media/arquitectura.png"/>'
                        "</Relationships>")
    raiz = z.read("_rels/.rels").decode("utf-8-sig")
    raiz = re.sub(r'<Relationship [^>]*customUI[^>]*/>', "", raiz)

    tipos = z.read("[Content_Types].xml").decode("utf-8-sig")
    tipos = tipos.replace("application/vnd.ms-word.document.macroEnabled.main+xml",
                          "application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml")
    tipos = re.sub(r'\s*<Override PartName="/word/(vbaData|charts/chart1)\.xml"[^>]*/>', "", tipos)
    tipos = re.sub(r'\s*<Default Extension="(bin|ICO)"[^>]*/>', "", tipos)
    tipos = tipos.replace('ContentType="image/.png"', 'ContentType="image/png"')

    omitir = ("word/vbaProject.bin", "word/vbaData.xml", "word/_rels/vbaProject.bin.rels",
              "word/charts/", "customUI/")
    reemplazos = {"word/document.xml": documento, "word/header1.xml": h1, "word/header2.xml": h2,
                  "word/footnotes.xml": fn, "word/_rels/document.xml.rels": rels,
                  "_rels/.rels": raiz, "[Content_Types].xml": tipos}

    with zipfile.ZipFile(SALIDA, "w", zipfile.ZIP_DEFLATED) as out:
        for item in z.infolist():
            nombre = item.filename
            if nombre.endswith("/") or nombre.startswith(omitir):
                continue
            if nombre in reemplazos:
                out.writestr(nombre, reemplazos[nombre].encode("utf-8"))
            else:
                out.writestr(nombre, z.read(nombre))
        out.write(FIGURA, "word/media/arquitectura.png")
    print("Artículo generado en", SALIDA)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Uso: python articulo/generar_articulo.py RUTA/splnproc2510.docm")
    construir(sys.argv[1])
