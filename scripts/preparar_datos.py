"""
preparar_datos.py
-----------------
Prepara los datos reales del proyecto PD5 (script auxiliar; la lógica de
decisión está en Prolog).

Entradas (datos/originales/, ver datos/FUENTES.md):
  - cdpa2026.xlsx        División Político-Administrativa del INEC
  - sri_ventas_2023.csv  Ventas declaradas al SRI por mes, cantón y sector

Salidas:
  - prolog/datos_dpa.pl        hechos reales: cantones, provincias, meses
  - datos/procesados/ventas_austro_2023.csv   filas limpias (Azuay, Cañar, Loja)
  - datos/procesados/r1..r5.csv               los 5 resúmenes del catálogo

Para mantener la base de conocimiento pequeña se usan solo las provincias
del Austro: Azuay, Cañar y Loja.

Uso:  python scripts/preparar_datos.py
"""
import csv
import os
import unicodedata
from collections import defaultdict

import openpyxl

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORIG = os.path.join(RAIZ, "datos", "originales")
PROC = os.path.join(RAIZ, "datos", "procesados")
PROVINCIAS = {"01", "03", "11"}          # Azuay, Cañar, Loja
ANIO = "2023"


def normalizar(nombre):
    """'GIRÓN' -> 'giron', 'O?A' / 'OÑA' -> 'ona', 'SANTA ISABEL' -> 'santa_isabel'."""
    texto = nombre.strip().lower().replace("?", "n").replace("ñ", "n")
    texto = unicodedata.normalize("NFD", texto)
    texto = "".join(c for c in texto if unicodedata.category(c) != "Mn")
    texto = texto.replace(" - ", " ").replace("-", " ")
    return "_".join(texto.split())


def etiqueta(nombre):
    """Nombre legible: 'SANTA ISABEL' -> 'Santa Isabel', 'O?A' -> 'Oña'."""
    return nombre.strip().replace("?", "Ñ").title()


def leer_dpa():
    """Devuelve {codigo_canton: (provincia_atom, prov_label, canton_atom, canton_label)}."""
    libro = openpyxl.load_workbook(os.path.join(ORIG, "cdpa2026.xlsx"), read_only=True)
    hoja = libro["CANTONES"]
    cantones = {}
    for fila in hoja.iter_rows(min_row=3, values_only=True):
        _, cod_prov, nom_prov, cod_can, nom_can = (list(fila) + [None] * 5)[:5]
        if not cod_prov or str(cod_prov) not in PROVINCIAS or not cod_can:
            continue
        cantones[str(cod_can)] = (normalizar(nom_prov), etiqueta(nom_prov),
                                  normalizar(nom_can), etiqueta(nom_can))
    return cantones


def q(atomo):
    """Átomo Prolog entre comillas simples."""
    return "'" + str(atomo).replace("'", "\\'") + "'"


def escribir_hechos(cantones):
    provincias = sorted({(p, pl) for p, pl, _, _ in cantones.values()})
    meses = [f"{ANIO}-{m:02d}" for m in range(1, 13)]
    lineas = [
        ":- encoding(utf8).",
        "/*  datos_dpa.pl  (GENERADO por scripts/preparar_datos.py; no editar a mano)",
        "    Miembros reales de los niveles, a partir de:",
        "      - DPA 2026 del INEC (cdpa2026.xlsx): provincias Azuay, Cañar y Loja",
        f"      - Meses del año {ANIO} cubiertos por las ventas del SRI",
        "    miembro(Nivel, Miembro).  ubicado_en(Miembro, Grupo).  etiqueta(Miembro, Nombre).",
        "*/",
        "",
        ":- discontiguous miembro/2, ubicado_en/2, etiqueta/2.",
        "",
        "miembro(pais, ecuador).",
        "etiqueta(ecuador, 'Ecuador').",
        "",
        "% Provincias",
    ]
    for p, pl in provincias:
        lineas += [f"miembro(provincia, {q(p)}).", f"ubicado_en({q(p)}, ecuador).",
                   f"etiqueta({q(p)}, {q(pl)})."]
    lineas += ["", "% Cantones (código DPA en el comentario)"]
    for cod, (p, _, c, cl) in sorted(cantones.items()):
        atomo = f"{c}" if c != p else f"{c}_canton"   # Cañar provincia vs. Cañar cantón
        lineas += [f"miembro(canton, {q(atomo)}).  ubicado_en({q(atomo)}, {q(p)}).  "
                   f"etiqueta({q(atomo)}, {q(cl)}).  % {cod}"]
    lineas += ["", f"% Tiempo: meses de {ANIO}", f"miembro(anio, {q(ANIO)}).",
               f"etiqueta({q(ANIO)}, {q(ANIO)})."]
    for m in meses:
        lineas += [f"miembro(mes, {q(m)}).  ubicado_en({q(m)}, {q(ANIO)}).  etiqueta({q(m)}, {q(m)})."]
    with open(os.path.join(RAIZ, "prolog", "datos_dpa.pl"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lineas) + "\n")
    return provincias


def leer_ventas(cantones):
    """Filas del SRI de las 3 provincias, unidas con la DPA por nombre normalizado."""
    por_nombre = {}
    for p, pl, c, cl in cantones.values():
        atomo = c if c != p else f"{c}_canton"
        por_nombre[(p, c)] = (p, pl, atomo, cl)
    filas, sin_cruce = [], set()
    with open(os.path.join(ORIG, "sri_ventas_2023.csv"), encoding="latin-1", newline="") as f:
        for r in csv.DictReader(f, delimiter="|"):
            prov, can = normalizar(r["PROVINCIA"]), normalizar(r["CANTON"])
            if prov not in {"azuay", "canar", "loja"}:
                continue
            if r["CODIGO_SECTOR_N1"] == "9":
                continue                     # sector no identificado
            clave = por_nombre.get((prov, can))
            if clave is None:
                sin_cruce.add((r["PROVINCIA"], r["CANTON"]))
                continue
            filas.append({
                "anio": r["AÑO"] if "AÑO" in r else r[list(r)[0]],
                "mes": f"{ANIO}-{int(r['MES']):02d}",
                "provincia": clave[0], "canton": clave[2], "sector": r["CODIGO_SECTOR_N1"],
                "ventas": float(r["TOTAL_VENTAS"].replace(",", ".")),
            })
    return filas, sin_cruce


def agrupar(filas, claves, funcion):
    grupos = defaultdict(list)
    for f in filas:
        grupos[tuple(f[k] for k in claves)].append(f["ventas"])
    salida = []
    for k, valores in sorted(grupos.items()):
        valor = sum(valores) if funcion == "suma" else sum(valores) / len(valores)
        salida.append(dict(zip(claves, k), **{f"ventas_{funcion}": round(valor, 2)}))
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
    filas, sin_cruce = leer_ventas(cantones)
    guardar("ventas_austro_2023.csv", filas)
    # Los 5 resúmenes del catálogo (prolog/catalogo.pl)
    guardar("r1_ventas_mes_canton.csv", agrupar(filas, ["mes", "canton"], "suma"))
    guardar("r2_ventas_anio_provincia.csv", agrupar(filas, ["anio", "provincia"], "suma"))
    guardar("r3_ventas_mes_pais.csv",
            agrupar([dict(f, pais="ecuador") for f in filas], ["mes", "pais"], "suma"))
    guardar("r4_promedio_mes_canton.csv", agrupar(filas, ["mes", "canton"], "promedio"))
    guardar("r5_ventas_canton.csv", agrupar(filas, ["canton"], "suma"))
    print(f"Provincias: {len(provincias)}  Cantones DPA: {len(cantones)}  Filas SRI usadas: {len(filas)}")
    print(f"Cantones con ventas: {len({f['canton'] for f in filas})}")
    if sin_cruce:
        print("Sin cruce con la DPA:", sorted(sin_cruce))


if __name__ == "__main__":
    main()
