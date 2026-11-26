# -*- coding: utf-8 -*-
"""Dibuja el mapa de navegación de Senda (Figura 3) con las 6 pantallas de la Fase I marcadas."""
import os

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch

AQUI = os.path.dirname(os.path.abspath(__file__))
GRIS = ("#F3F3F3", "#8A8A8A")
MARIA = ("#CFE5F5", "#1F6A99")
AURORA = ("#E3DBF4", "#5A3FA0")
STEVEN = ("#F8D3C8", "#A0482A")

# nombre: (x, y, color, estrella)
NODOS = {
    "splash": (5.0, 11.4, "Splash", GRIS, ""),
    "bienvenida": (5.0, 10.3, "Bienvenida\n(qué es Senda, aviso de IA)", GRIS, ""),
    "registro": (5.0, 9.1, "Registro / Inicio de sesión", GRIS, ""),
    "consent": (3.2, 7.8, "Consentimiento\n(+ representante si < 18)", GRIS, ""),
    "panel": (7.4, 7.8, "Panel del orientador", GRIS, ""),
    "inicio": (4.6, 6.5, "Inicio\n(avance de las 5 sesiones)", GRIS, ""),
    "sesion": (1.4, 5.0, "Sesión con el tutor\n(chat)", AURORA, "★ Aurora 1"),
    "perfil": (3.9, 5.0, "Mi perfil RIASEC\n(radar)", GRIS, ""),
    "carreras": (6.4, 5.0, "Mis carreras\n(top 3)", MARIA, "★ María 1"),
    "ajustes": (8.8, 5.0, "Ajustes y privacidad\n(borrar mis datos)", GRIS, ""),
    "retos": (1.4, 3.5, "Mini retos\nde profesiones", AURORA, "★ Aurora 2"),
    "apoyo": (3.9, 3.5, "Apoyo / contacto\nDECE", GRIS, ""),
    "ficha": (6.4, 3.5, "Ficha de carrera", MARIA, "★ María 2"),
    "donde": (6.4, 2.0, "¿Dónde estudiar?", STEVEN, "★ Steven 1"),
    "detalle": (6.4, 0.6, "Detalle de institución\n(costo total, bus)", STEVEN, "★ Steven 2"),
}

# (origen, destino, texto, discontinua)
FLECHAS = [
    ("splash", "bienvenida", "", False),
    ("bienvenida", "registro", "", False),
    ("registro", "consent", "", False),
    ("registro", "panel", "rol orientador", False),
    ("consent", "inicio", "", False),
    ("inicio", "sesion", "", False),
    ("inicio", "perfil", "", False),
    ("inicio", "carreras", "", False),
    ("inicio", "ajustes", "", False),
    ("sesion", "retos", "", False),
    ("sesion", "apoyo", "alerta", True),
    ("carreras", "ficha", "", False),
    ("ficha", "donde", "", False),
    ("donde", "detalle", "", False),
]

fig, ax = plt.subplots(figsize=(9, 10.6), dpi=200)
ax.set_xlim(0, 10)
ax.set_ylim(-0.6, 12)
ax.axis("off")

ANCHO, ALTO = 2.35, 0.82
for clave, (x, y, texto, (fondo, borde), estrella) in NODOS.items():
    ax.add_patch(
        FancyBboxPatch((x - ANCHO / 2, y - ALTO / 2), ANCHO, ALTO, boxstyle="round,pad=0.02,rounding_size=0.18",
                       facecolor=fondo, edgecolor=borde, linewidth=1.6, zorder=3)
    )
    ax.text(x, y + (0.1 if estrella else 0), texto, ha="center", va="center", fontsize=7.9, color="#222222", zorder=4)
    if estrella:
        ax.text(x, y - 0.3, estrella, ha="center", va="center", fontsize=7.8, color=borde, fontweight="bold", zorder=4)


def borde_de(clave, hacia):
    x, y, *_ = NODOS[clave]
    hx, hy, *_ = NODOS[hacia]
    if abs(hy - y) > 0.1:
        return (x, y - ALTO / 2) if hy < y else (x, y + ALTO / 2)
    return (x + ANCHO / 2, y) if hx > x else (x - ANCHO / 2, y)


for a, b, texto, discontinua in FLECHAS:
    p1 = borde_de(a, b)
    p2 = borde_de(b, a)
    ax.add_patch(
        FancyArrowPatch(p1, p2, arrowstyle="-|>", mutation_scale=11, linewidth=1.3, color="#555555",
                        linestyle="--" if discontinua else "-", zorder=2)
    )
    if texto:
        ax.text((p1[0] + p2[0]) / 2, (p1[1] + p2[1]) / 2 + 0.17, texto, ha="center", fontsize=7.6, color="#555555", zorder=5,
                bbox=dict(facecolor="white", edgecolor="none", pad=0.6))

# leyenda
ley = [("María Guanca", MARIA), ("Aurora Zhuma", AURORA), ("Steven Chininin", STEVEN)]
ax.text(0.3, 2.3, "★ Pantallas de la Fase I\n    (2 por integrante)", fontsize=8.6, va="center", color="#222222", fontweight="bold")
for i, (nombre, (fondo, borde)) in enumerate(ley):
    y = 1.45 - i * 0.5
    ax.add_patch(FancyBboxPatch((0.35, y - 0.16), 0.45, 0.32, boxstyle="round,pad=0.01,rounding_size=0.08",
                                facecolor=fondo, edgecolor=borde, linewidth=1.4))
    ax.text(0.95, y, nombre, fontsize=8.4, va="center", color="#222222")

fig.savefig(os.path.join(AQUI, "figura3_mapa_navegacion.png"), bbox_inches="tight", facecolor="white")
print("figura guardada")
