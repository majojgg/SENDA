# -*- coding: utf-8 -*-
"""Convierte guion.md en guion.html (con las fuentes de Senda incrustadas), listo para imprimir a PDF con Chrome."""
import base64
import html as h
import os
import re

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "..", ".."))


def fuente(nombre):
    ruta = os.path.join(RAIZ, "app", "assets", "fonts", nombre + ".ttf")
    return "data:font/ttf;base64," + base64.b64encode(open(ruta, "rb").read()).decode("ascii")


def inline(t):
    t = h.escape(t)
    t = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", t)
    return re.sub(r"`(.+?)`", r"<code>\1</code>", t)


lineas = open(os.path.join(AQUI, "guion.md"), encoding="utf-8").read().splitlines()
cuerpo, tabla = [], []


def cerrar_tabla():
    global tabla
    if not tabla:
        return
    filas = [[c.strip() for c in l.strip("|").split("|")] for l in tabla if not re.match(r"^\|[-\s|]+\|$", l)]
    t = "<table><thead><tr>" + "".join(f"<th>{inline(c)}</th>" for c in filas[0]) + "</tr></thead><tbody>"
    for f in filas[1:]:
        t += "<tr>" + "".join(f"<td>{inline(c)}</td>" for c in f) + "</tr>"
    cuerpo.append(t + "</tbody></table>")
    tabla = []


for l in lineas:
    if l.startswith("|"):
        tabla.append(l)
        continue
    cerrar_tabla()
    if not l.strip():
        continue
    if l.startswith("# "):
        cuerpo.append(f"<h1>{inline(l[2:])}</h1>")
    elif l.startswith("## "):
        cuerpo.append(f"<h2>{inline(l[3:])}</h2>")
    else:
        m = re.match(r"\*\*(María|Aurora|Steven):\*\* (.*)", l)
        if m:
            clase = {"María": "maria", "Aurora": "aurora", "Steven": "steven"}[m.group(1)]
            cuerpo.append(f"<p class='voz {clase}'><span class='quien'>{m.group(1)}</span>{inline(m.group(2))}</p>")
        else:
            cuerpo.append(f"<p>{inline(l)}</p>")
cerrar_tabla()

pagina = f"""<!doctype html>
<html lang="es"><head><meta charset="utf-8"><title>Guion Senda</title>
<style>
@font-face {{ font-family: 'Fredoka'; font-weight: 300 700; src: url({fuente('Fredoka')}) format('truetype'); }}
@font-face {{ font-family: 'Nunito Sans'; font-weight: 200 1000; src: url({fuente('NunitoSans')}) format('truetype'); }}
@page {{ size: A4; margin: 16mm 16mm 18mm; }}
* {{ -webkit-print-color-adjust: exact; print-color-adjust: exact; }}
body {{ font-family: 'Nunito Sans', 'Segoe UI', sans-serif; color: #1F4A33; background: #FBF8EF; font-size: 12.5pt; line-height: 1.5; margin: 0; }}
h1 {{ font-family: 'Fredoka', sans-serif; font-weight: 600; font-size: 25pt; color: #3F7A24; margin: 0 0 6pt; line-height: 1.1; }}
h2 {{ font-family: 'Fredoka', sans-serif; font-weight: 600; font-size: 16pt; margin: 18pt 0 6pt; break-after: avoid; border-bottom: 2px solid #DCE7CF; padding-bottom: 3pt; }}
p {{ margin: 0 0 8pt; }}
code {{ background: #EEF5E4; padding: 1pt 5pt; border-radius: 4pt; font-size: 11pt; }}
table {{ border-collapse: collapse; width: 100%; margin: 8pt 0 10pt; font-size: 11.5pt; }}
th {{ background: #3F7A24; color: #fff; text-align: left; padding: 6pt 8pt; }}
td {{ border: 1.5px solid #DCE7CF; padding: 6pt 8pt; background: #fff; vertical-align: top; }}
.voz {{ break-inside: avoid; padding: 9pt 12pt; border-radius: 10pt; background: #fff; border: 1.5px solid #DCE7CF; }}
.voz .quien {{ display: inline-block; font-weight: 800; font-size: 10.5pt; padding: 1pt 9pt; border-radius: 99pt; margin-right: 7pt; }}
.maria .quien {{ background: #CFE5F5; color: #1F6A99; }}
.aurora .quien {{ background: #E3DBF4; color: #5A3FA0; }}
.steven .quien {{ background: #F8D3C8; color: #A0482A; }}
</style></head><body>{''.join(cuerpo)}</body></html>"""
open(os.path.join(AQUI, "guion.html"), "w", encoding="utf-8").write(pagina)
print("guion.html listo")
