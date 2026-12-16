"""
verificar_exactitud.py
Comprobacion NUMERICA, con los datos reales del SRI, de las dos ideas en
las que se apoyan las reglas de Prolog:

  1. Una SUMA se puede volver a agregar: subir el resumen r1 (mes, canton)
     a (anio, provincia) da exactamente lo mismo que calcularlo desde las
     filas originales (y que el resumen r2).
  2. Un PROMEDIO no se puede volver a agregar: promediar los promedios de
     r4 (mes, canton) por provincia NO da el promedio real por provincia.
  3. (Version 2, medidas derivadas) El promedio SI se obtiene exacto como
     suma / conteo a partir del resumen r6 (mes, canton, suma y conteo).

No decide nada sobre preguntas (eso lo hace Prolog); solo genera evidencia
para el articulo.

Entradas: datos/procesados/*.csv (de preparar_datos.py) y prolog/datos_dpa.pl
Salida:   resultados/exactitud.csv

Uso:  python scripts/verificar_exactitud.py
"""
import csv
import os
import re
from collections import defaultdict

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROC = os.path.join(RAIZ, "datos", "procesados")
SALIDA = os.path.join(RAIZ, "resultados")

def leer(nombre):
    with open(os.path.join(PROC, nombre), encoding="utf-8") as f:
        return list(csv.DictReader(f))

def provincia_de_canton():
    """Lee ubicado_en(canton, provincia) de los hechos de Prolog."""
    texto = open(os.path.join(RAIZ, "prolog", "datos_dpa.pl"), encoding="utf-8").read()
    pares = re.findall(r"miembro\(canton, '([^']+)'\)\.\s+ubicado_en\('[^']+', '([^']+)'\)", texto)
    return dict(pares)

def nombres_provincia():
    """Lee etiqueta(provincia, Nombre) de los hechos de Prolog."""
    texto = open(os.path.join(RAIZ, "prolog", "datos_dpa.pl"), encoding="utf-8").read()
    return dict(re.findall(r"miembro\(provincia, '([^']+)'\)\.\s+ubicado_en\('[^']+', ecuador\)\.\s+"
                           r"etiqueta\('[^']+', '([^']+)'\)", texto))


def main():
    os.makedirs(SALIDA, exist_ok=True)
    filas = leer("ventas_ecuador_2023.csv")
    r1 = leer("r1_ventas_mes_canton.csv")
    r2 = {r["provincia"]: float(r["ventas_suma"]) for r in leer("r2_ventas_anio_provincia.csv")}
    r4 = leer("r4_promedio_mes_canton.csv")
    r6 = leer("r6_suma_conteo_mes_canton.csv")
    prov = provincia_de_canton()
    nombres = nombres_provincia()

    # Valores reales desde las filas originales
    suma_real, n_real = defaultdict(float), defaultdict(int)
    for f in filas:
        suma_real[f["provincia"]] += float(f["ventas"])
        n_real[f["provincia"]] += 1

    # 1. Suma: r1 -> (anio, provincia)
    suma_desde_r1 = defaultdict(float)
    for r in r1:
        suma_desde_r1[prov[r["canton"]]] += float(r["ventas_suma"])

    # 2. Promedio: promedio de los promedios de r4 por provincia
    proms = defaultdict(list)
    for r in r4:
        proms[prov[r["canton"]]].append(float(r["ventas_promedio"]))

    # 3. Promedio derivado: suma de sumas / suma de conteos desde r6
    suma_r6, conteo_r6 = defaultdict(float), defaultdict(int)
    for r in r6:
        suma_r6[prov[r["canton"]]] += float(r["ventas_suma"])
        conteo_r6[prov[r["canton"]]] += int(r["ventas_conteo"])

    resultado = []
    for p in sorted(suma_real):
        real_prom = suma_real[p] / n_real[p]
        prom_de_prom = sum(proms[p]) / len(proms[p])
        resultado.append({
            "provincia": p,
            "nombre": nombres.get(p, p),
            "suma_real": round(suma_real[p], 2),
            "suma_desde_r1": round(suma_desde_r1[p], 2),
            "suma_r2": round(r2[p], 2),
            "suma_exacta": abs(suma_real[p] - suma_desde_r1[p]) < 0.01 * len(r1),
            "promedio_real": round(real_prom, 2),
            "promedio_de_promedios_r4": round(prom_de_prom, 2),
            "error_promedio_pct": round(100 * (prom_de_prom - real_prom) / real_prom, 2),
            "promedio_derivado_r6": round(suma_r6[p] / conteo_r6[p], 2),
            "error_derivado_pct": round(100 * (suma_r6[p] / conteo_r6[p] - real_prom) / real_prom, 2) or 0.0,
        })

    with open(os.path.join(SALIDA, "exactitud.csv"), "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(resultado[0]))
        w.writeheader()
        w.writerows(resultado)
    for r in resultado:
        print(r)

if __name__ == "__main__":
    main()
