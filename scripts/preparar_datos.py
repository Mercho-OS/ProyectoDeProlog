"""
preparar_datos.py
Prepara los datos reales del proyecto PD5 (script auxiliar; la logica de
decision esta en Prolog).

Entradas (datos/originales/, ver documentacion/FUENTES.md):
  - cdpa2026.xlsx        Division Politico-Administrativa del INEC
  - sri_ventas_2023.csv  Ventas declaradas al SRI por mes, canton y sector

Salidas:
  - prolog/datos_dpa.pl        hechos reales: 24 provincias, sus cantones,
                               los meses de 2023 y los nombres con que el
                               usuario puede escribirlos (alias_base/2)
  - datos/procesados/ventas_ecuador_2023.csv  filas limpias de todo el pais
  - datos/procesados/r1..r6.csv               los 6 resumenes del catalogo

Version 2 (catalogo nacional): se usan las 24 provincias del Ecuador. La
"Zona en estudio" de la DPA y las filas del SRI sin provincia (ND) se
descartan porque no pertenecen a ninguna provincia.

Uso:  python scripts/preparar_datos.py
"""
import csv
import os
import unicodedata
from collections import Counter, defaultdict

import openpyxl

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORIG = os.path.join(RAIZ, "datos", "originales")
PROC = os.path.join(RAIZ, "datos", "procesados")
EXCLUIR = {"90"}                         # Zona en estudio (no es provincia)
ANIO = "2023"
# El SRI escribe algunos cantones distinto que la DPA 2026 (o con la
# provincia anterior, como La Concordia). (provincia, canton) del SRI ->
# (provincia, canton) normalizados de la DPA.
EQUIVALENCIAS = {
    ("orellana", "orellana"): ("orellana", "francisco_de_orellana"),
    ("pichincha", "quito"): ("pichincha", "distrito_metropolitano_de_quito"),
    ("los_rios", "pueblo_viejo"): ("los_rios", "puebloviejo"),
    ("esmeraldas", "rio_verde"): ("esmeraldas", "rioverde"),
    ("guayas", "alfredo_baquerizo_moreno"): ("guayas", "alfredo_baquerizo_moreno_jujan"),
    ("esmeraldas", "la_concordia"): ("santo_domingo_de_los_tsachilas", "la_concordia"),
}
# Nombres cortos de uso comun que el usuario puede escribir en un filtro.
ALIAS_EXTRA = {
    "santo domingo": "santo_domingo_de_los_tsachilas",
    "quito": "distrito_metropolitano_de_quito",
    "jujan": "alfredo_baquerizo_moreno_jujan",
    "orellana canton": "francisco_de_orellana",
}
MESES = ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio",
         "agosto", "septiembre", "octubre", "noviembre", "diciembre"]


def normalizar(nombre):
    """'GIRON' -> 'giron', 'O?A' / 'ONA' -> 'ona', 'SANTA ISABEL' -> 'santa_isabel'."""
    texto = nombre.strip().lower().replace("?", "n").replace("ñ", "n")
    texto = unicodedata.normalize("NFD", texto)
    texto = "".join(c for c in texto if unicodedata.category(c) != "Mn")
    texto = texto.replace(" - ", " ").replace("-", " ").replace(".", " ")
    texto = texto.replace("(", " ").replace(")", " ")
    return "_".join(texto.split())


def etiqueta(nombre):
    """Nombre legible: 'SANTA ISABEL' -> 'Santa Isabel', 'O?A' -> 'Ona'."""
    return nombre.strip().replace("?", "Ñ").title()


def alias(atomo):
    """Como lo escribe el usuario, ya sin tildes: 'santa_isabel' -> 'santa isabel'."""
    return atomo.replace("_", " ")


def leer_dpa():
    """Devuelve {codigo_canton: (provincia_atom, prov_label, canton_atom, canton_label)}.

    El atomo de un canton es su nombre normalizado, salvo cuando chocaria:
      - con su propia provincia (Canar, Loja...)       -> canar_canton
      - con otra provincia o con un canton homonimo    -> bolivar_carchi
    """
    libro = openpyxl.load_workbook(os.path.join(ORIG, "cdpa2026.xlsx"), read_only=True)
    crudos = []
    for fila in libro["CANTONES"].iter_rows(min_row=3, values_only=True):
        _, cod_prov, nom_prov, cod_can, nom_can = (list(fila) + [None] * 5)[:5]
        if not cod_prov or not cod_can or str(cod_prov) in EXCLUIR:
            continue
        crudos.append((str(cod_can), normalizar(nom_prov), etiqueta(nom_prov),
                       normalizar(nom_can), etiqueta(nom_can)))
    provincias = {p for _, p, _, _, _ in crudos}
    repetidos = {c for c, n in Counter(c for _, _, _, c, _ in crudos).items() if n > 1}
    cantones = {}
    for cod, p, pl, c, cl in crudos:
        if c == p:
            atomo = f"{c}_canton"
        elif c in provincias or c in repetidos:
            atomo = f"{c}_{p}"
        else:
            atomo = c
        cantones[cod] = (p, pl, atomo, cl, c)
    return cantones


def q(atomo):
    """Atomo Prolog entre comillas simples."""
    return "'" + str(atomo).replace("'", "\\'") + "'"


def escribir_hechos(cantones):
    provincias = sorted({(p, pl) for p, pl, _, _, _ in cantones.values()})
    meses = [f"{ANIO}-{m:02d}" for m in range(1, 13)]
    lineas = [
        ":- encoding(utf8).",
        "% datos_dpa.pl (generado por scripts/preparar_datos.py; no editar a mano)",
        "% Miembros reales de los niveles, a partir de:",
        f"%   DPA 2026 del INEC (cdpa2026.xlsx): {len(provincias)} provincias y "
        f"{len(cantones)} cantones",
        f"%   meses del anio {ANIO} cubiertos por las ventas del SRI",
        "% miembro(Nivel, Miembro), ubicado_en(Miembro, Grupo), etiqueta(Miembro, Nombre)",
        "% alias_base(Texto, Miembro): como puede escribirlo el usuario en un filtro",
        "%   (minusculas, sin tildes, palabras separadas por un espacio)",
        "",
        ":- discontiguous miembro/2, ubicado_en/2, etiqueta/2, alias_base/2.",
        "",
        "miembro(pais, ecuador).",
        "etiqueta(ecuador, 'Ecuador').",
        "alias_base('ecuador', ecuador).",
        "",
        "% Provincias",
    ]
    for p, pl in provincias:
        lineas += [f"miembro(provincia, {q(p)}).  ubicado_en({q(p)}, ecuador).  "
                   f"etiqueta({q(p)}, {q(pl)}).  alias_base({q(alias(p))}, {q(p)})."]
    lineas += ["", "% Nombres cortos de uso comun"]
    lineas += [f"alias_base({q(t)}, {q(m)})." for t, m in ALIAS_EXTRA.items()]
    lineas += ["", "% Cantones (codigo DPA en el comentario)"]
    for cod, (p, _, a, cl, c) in sorted(cantones.items()):
        lineas += [f"miembro(canton, {q(a)}).  ubicado_en({q(a)}, {q(p)}).  "
                   f"etiqueta({q(a)}, {q(cl)}).  alias_base({q(alias(c))}, {q(a)}).  % {cod}"]
    lineas += ["", f"% Tiempo: meses de {ANIO}", f"miembro(anio, {q(ANIO)}).",
               f"etiqueta({q(ANIO)}, {q(ANIO)}).  alias_base({q(ANIO)}, {q(ANIO)})."]
    for i, m in enumerate(meses):
        lineas += [f"miembro(mes, {q(m)}).  ubicado_en({q(m)}, {q(ANIO)}).  "
                   f"etiqueta({q(m)}, {q(m)}).  alias_base({q(MESES[i])}, {q(m)})."]
    with open(os.path.join(RAIZ, "prolog", "datos_dpa.pl"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lineas) + "\n")
    return provincias


def leer_ventas(cantones):
    """Filas del SRI de todo el pais, unidas con la DPA por nombre normalizado."""
    por_nombre = {(p, c): (p, a) for p, _, a, _, c in cantones.values()}
    filas, sin_cruce, descartadas = [], Counter(), Counter()
    with open(os.path.join(ORIG, "sri_ventas_2023.csv"), encoding="latin-1", newline="") as f:
        for r in csv.DictReader(f, delimiter="|"):
            prov, can = normalizar(r["PROVINCIA"]), normalizar(r["CANTON"])
            prov, can = EQUIVALENCIAS.get((prov, can), (prov, can))
            if r["CODIGO_SECTOR_N1"] == "9":
                descartadas["sector no identificado"] += 1
                continue
            if prov == "nd":
                descartadas["sin provincia (ND)"] += 1
                continue
            clave = por_nombre.get((prov, can))
            if clave is None:
                sin_cruce[(r["PROVINCIA"], r["CANTON"])] += 1
                continue
            filas.append({
                "anio": ANIO,
                "mes": f"{ANIO}-{int(r['MES']):02d}",
                "provincia": clave[0], "canton": clave[1], "sector": r["CODIGO_SECTOR_N1"],
                "ventas": float(r["TOTAL_VENTAS"].replace(",", ".")),
            })
    return filas, sin_cruce, descartadas


def agrupar(filas, claves, funciones):
    """Agrupa las filas por las claves y calcula cada funcion sobre las ventas."""
    grupos = defaultdict(list)
    for f in filas:
        grupos[tuple(f[k] for k in claves)].append(f["ventas"])
    salida = []
    for k, valores in sorted(grupos.items()):
        fila = dict(zip(claves, k))
        for funcion in funciones:
            if funcion == "suma":
                fila["ventas_suma"] = round(sum(valores), 2)
            elif funcion == "promedio":
                fila["ventas_promedio"] = round(sum(valores) / len(valores), 2)
            elif funcion == "conteo":
                fila["ventas_conteo"] = len(valores)
        salida.append(fila)
    return salida


def guardar(nombre, filas):
    with open(os.path.join(PROC, nombre), "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(filas[0]))
        w.writeheader()
        w.writerows(filas)


def main():
    os.makedirs(PROC, exist_ok=True)
    cantones = leer_dpa()
    provincias = escribir_hechos(cantones)
    filas, sin_cruce, descartadas = leer_ventas(cantones)
    guardar("ventas_ecuador_2023.csv", filas)
    # Los 6 resumenes del catalogo (prolog/catalogo.pl)
    guardar("r1_ventas_mes_canton.csv", agrupar(filas, ["mes", "canton"], ["suma"]))
    guardar("r2_ventas_anio_provincia.csv", agrupar(filas, ["anio", "provincia"], ["suma"]))
    guardar("r3_ventas_mes_pais.csv",
            agrupar([dict(f, pais="ecuador") for f in filas], ["mes", "pais"], ["suma"]))
    guardar("r4_promedio_mes_canton.csv", agrupar(filas, ["mes", "canton"], ["promedio"]))
    guardar("r5_ventas_canton.csv", agrupar(filas, ["canton"], ["suma"]))
    guardar("r6_suma_conteo_mes_canton.csv",
            agrupar(filas, ["mes", "canton"], ["suma", "conteo"]))
    print(f"Provincias: {len(provincias)}  Cantones DPA: {len(cantones)}  "
          f"Filas SRI usadas: {len(filas)}")
    print(f"Cantones con ventas: {len({f['canton'] for f in filas})}")
    for motivo, n in descartadas.items():
        print(f"Filas descartadas ({motivo}): {n}")
    if sin_cruce:
        print("Sin cruce con la DPA:", dict(sin_cruce))


if __name__ == "__main__":
    main()
