# -*- coding: utf-8 -*-
"""Arma una hoja por integrante con sus 2 pantallas x 4 estados a partir de las imágenes de vista previa."""
import os

from PIL import Image, ImageDraw, ImageFont

AQUI = os.path.dirname(os.path.abspath(__file__))
FUENTE = r"C:\Windows\Fonts\arialbd.ttf"
NORMAL = r"C:\Windows\Fonts\arial.ttf"

PERSONAS = {
    "maria": ("María Guanca", ["1. Mis carreras", "2. Ficha de carrera"]),
    "aurora": ("Aurora Zhuma", ["1. Sesión con el tutor", "2. Mini retos de profesiones"]),
    "steven": ("Steven Chininin", ["1. ¿Dónde estudiar?", "2. Detalle de institución"]),
}
ESTADOS = [("carga", "Carga"), ("error", "Error"), ("vacio", "Vacío"), ("datos", "Con datos")]

ANCHO = 330  # ancho de cada pantalla en la hoja
GAP = 24
MARGEN = 30
ENCABEZADO = 90
FILA_TITULO = 46
COLUMNA_ETIQUETAS = 0

for clave, (nombre, titulos) in PERSONAS.items():
    imgs = {}
    for n in (1, 2):
        for e, _ in ESTADOS:
            im = Image.open(os.path.join(AQUI, f"{clave}_{n}_{e}.png")).convert("RGB")
            alto = int(im.height * ANCHO / im.width)
            imgs[(n, e)] = im.resize((ANCHO, alto), Image.LANCZOS)
    alto_pantalla = imgs[(1, "carga")].height
    ancho_hoja = MARGEN * 2 + 4 * ANCHO + 3 * GAP
    alto_hoja = ENCABEZADO + 2 * (FILA_TITULO + 28 + alto_pantalla + 30) + MARGEN
    hoja = Image.new("RGB", (ancho_hoja, alto_hoja), "#FBF8EF")
    d = ImageDraw.Draw(hoja)
    f_titulo = ImageFont.truetype(FUENTE, 34)
    f_sub = ImageFont.truetype(NORMAL, 17)
    f_fila = ImageFont.truetype(FUENTE, 24)
    f_est = ImageFont.truetype(FUENTE, 17)
    d.text((MARGEN, 22), f"{nombre} · mis 2 pantallas", font=f_titulo, fill="#1F4A33")
    d.text((MARGEN, 62), "Vista previa generada en la computadora (no son las capturas del teléfono)", font=f_sub, fill="#5E7A68")
    y = ENCABEZADO
    for n in (1, 2):
        d.text((MARGEN, y + 8), f"Pantalla {n} de 2 · {titulos[n - 1][3:]}", font=f_fila, fill="#3F7A24")
        y += FILA_TITULO
        for i, (e, etiqueta) in enumerate(ESTADOS):
            x = MARGEN + i * (ANCHO + GAP)
            d.text((x, y), etiqueta, font=f_est, fill="#1F4A33")
            marco = Image.new("RGB", (ANCHO + 4, alto_pantalla + 4), "#DCE7CF")
            hoja.paste(marco, (x - 2, y + 26))
            hoja.paste(imgs[(n, e)], (x, y + 28))
        y += 28 + alto_pantalla + 30
    salida = os.path.join(AQUI, f"hoja_{clave}.png")
    hoja.save(salida, optimize=True)
    print("hoja", clave, hoja.size)
