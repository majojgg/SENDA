# -*- coding: utf-8 -*-
"""
Arma docs/presentacion/index.html (un solo archivo, sin internet salvo las fuentes de Google)
a partir de plantilla.html: incrusta a Brote y las capturas de las pantallas.

Uso:  python construir.py
"""
import base64
import io
import os

from PIL import Image

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "..", ".."))


def jpeg_b64(ruta, ancho, calidad=82):
    im = Image.open(ruta).convert("RGB")
    alto = int(im.height * ancho / im.width)
    im = im.resize((ancho, alto), Image.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, "JPEG", quality=calidad, optimize=True)
    return "data:image/jpeg;base64," + base64.b64encode(buf.getvalue()).decode("ascii")


html = open(os.path.join(AQUI, "plantilla.html"), encoding="utf-8").read()

# Fuentes dentro del archivo: la presentación se ve igual sin internet y en cualquier red.
for nombre in ("Fredoka", "NunitoSans"):
    ruta = os.path.join(RAIZ, "app", "assets", "fonts", nombre + ".ttf")
    datos = "data:font/ttf;base64," + base64.b64encode(open(ruta, "rb").read()).decode("ascii")
    html = html.replace(f"__FONT_{nombre}__", datos)

html = html.replace("__IMG_brote__", jpeg_b64(os.path.join(RAIZ, "app", "assets", "images", "brote.png"), 320, 86))

for persona in ("maria", "aurora", "steven"):
    for estado in ("carga", "error", "vacio", "datos"):
        ruta = os.path.join(RAIZ, "docs", "vista_previa", f"{persona}_1_{estado}.png")
        html = html.replace(f"__IMG_{persona}_{estado}__", jpeg_b64(ruta, 340, 80))

assert "__IMG_" not in html, "Quedaron imágenes sin reemplazar"

# index.html: página completa, se abre con doble clic en cualquier computadora.
completa = (
    '<!doctype html>\n<html lang="es">\n<head>\n<meta charset="utf-8">\n'
    '<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n</head>\n<body>\n'
    + html
    + "\n</body>\n</html>\n"
)
salida = os.path.join(AQUI, "index.html")
open(salida, "w", encoding="utf-8").write(completa)
print("Listo:", salida, round(len(completa) / 1024), "KB")

# index_artifact.html: solo el contenido, para publicarlo como página (la plataforma pone el encabezado).
open(os.path.join(AQUI, "index_artifact.html"), "w", encoding="utf-8").write(html)
