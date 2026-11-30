"""
Genera la Figura 1 del artículo (arquitectura): figuras/arquitectura.png
Uso:  python articulo/figuras/arquitectura.py
"""
import os

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch

SALIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "arquitectura.png")
plt.rcParams["font.family"] = "DejaVu Serif"

fig, ax = plt.subplots(figsize=(6.2, 2.25), dpi=300)   # ~12.2 cm de ancho (LNCS)
ax.set_xlim(0, 12.2)
ax.set_ylim(0, 4.4)
ax.axis("off")


def caja(x, y, w, h, titulo, texto):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.02,rounding_size=0.15",
                                linewidth=0.8, edgecolor="#333333", facecolor="#F2F2F2"))
    ax.text(x + w / 2, y + h - 0.42, titulo, ha="center", va="center", fontsize=6.2, weight="bold")
    ax.text(x + w / 2, y + h / 2 - 0.25, texto, ha="center", va="center", fontsize=5.3,
            linespacing=1.35)


def flecha(x1, y1, x2, y2, texto=None, dy=0.22):
    ax.add_patch(FancyArrowPatch((x1, y1), (x2, y2), arrowstyle="-|>", mutation_scale=7,
                                 linewidth=0.8, color="#333333"))
    if texto:
        ax.text((x1 + x2) / 2, (y1 + y2) / 2 + dy, texto, ha="center", va="center",
                fontsize=5.0, style="italic")


caja(0.1, 1.9, 3.0, 2.3, "Interfaz", "Streamlit (Python)\ncaptura la pregunta\ny muestra la respuesta")
caja(4.6, 1.9, 3.0, 2.3, "Servidor SWI-Prolog", "reglas de decisión,\ngramática DCG,\nmeta-intérprete")
caja(9.1, 1.9, 3.0, 2.3, "Base de conocimiento", "jerarquías, medidas,\ncatálogo de resúmenes,\ndatos INEC y SRI")
caja(4.6, 0.05, 3.0, 1.35, "aprendido.db", "conocimiento aprendido\n(persistente)")

flecha(3.15, 3.45, 4.55, 3.45, "pregunta\n(HTTP)", dy=0.32)
flecha(4.55, 2.55, 3.15, 2.55, "respuesta\n(JSON)", dy=-0.34)
flecha(7.65, 3.05, 9.05, 3.05, "consulta")
flecha(6.1, 1.85, 6.1, 1.45)
ax.text(6.3, 1.65, "assert / retract", fontsize=5.0, style="italic", va="center")

fig.savefig(SALIDA, bbox_inches="tight", pad_inches=0.02)
print("Figura guardada en", SALIDA)
