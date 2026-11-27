# -*- coding: utf-8 -*-
"""
Genera el informe de la Fase I de Senda (Programación Móvil) a partir de la
plantilla Word de UIDE (portada, encabezado y pie se conservan).

Uso:   python generar_informe.py
Salida: GA_S5_FaseI_Grupo.docx  (editable; los datos pendientes salen resaltados en amarillo)

Convenciones del texto:  **negrita**   __cursiva__   [[dato pendiente]] -> resaltado en amarillo
Capturas: si existen en ../capturas/{maria|aurora|steven}_{carga|error|vacio|datos}.png se insertan solas.
"""
import copy
import os
import re

from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK, WD_COLOR_INDEX
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

AQUI = os.path.dirname(os.path.abspath(__file__))
PLANTILLA = os.path.join(AQUI, "plantilla_UIDE.docx")
FIGURAS = os.path.join(AQUI, "..", "figuras")
CAPTURAS = os.path.join(AQUI, "..", "capturas")
VISTA_PREVIA = os.path.join(AQUI, "..", "vista_previa")
SALIDA = os.path.join(AQUI, "GA_S5_FaseI_Grupo4.docx")

BURDEOS = RGBColor(0x99, 0x18, 0x44)  # color del logo de UIDE
FUENTE = "Calibri"

# ---- Datos que solo el equipo conoce: complétalos aquí o directamente en el Word ----
GRUPO = "4"
REPO = "https://github.com/majojgg/SENDA"
VIDEOS = [
    ("María · Mis carreras (archivo «PANTALLAS MARIA (2).mp4»)", "https://drive.google.com/file/d/1Punxvf9dzLRkat0eFYTkNvT57IJgH-Pl/view?usp=drive_link"),
    ("Video de pantalla en el teléfono (archivo «FullSizeRender.mov»)", "https://drive.google.com/file/d/1nP5fknr45hQZ2u5dvoy78XcoSFDLr270/view?usp=sharing"),
    ("Carpeta de Drive «PRESENTACION SENDA SEMANA 5» con más videos de las pantallas", "https://drive.google.com/drive/folders/15rEBxUEoYRmmd3FIpe56qSnymrBVHZKL?usp=share_link"),
]

# ----------------------------------------------------------------------------------------
doc = Document(PLANTILLA)
cuenta = {"tabla": 0, "figura": 0}


# ------------------------- utilidades de formato -------------------------
def _fuente(run, size=None, bold=None, italic=None, color=None):
    run.font.name = FUENTE
    rpr = run._element.get_or_add_rPr()
    rfonts = rpr.find(qn("w:rFonts"))
    if rfonts is None:
        rfonts = OxmlElement("w:rFonts")
        rpr.append(rfonts)
    for atributo in ("w:ascii", "w:hAnsi", "w:eastAsia", "w:cs"):
        rfonts.set(qn(atributo), FUENTE)
    if size:
        run.font.size = Pt(size)
    if bold is not None:
        run.bold = bold
    if italic is not None:
        run.italic = italic
    if color is not None:
        run.font.color.rgb = color


MARCAS = re.compile(r"(\*\*.+?\*\*|\[\[.+?\]\]|__.+?__)")


def runs(par, texto, size=11, bold=None, italic=None, color=None):
    for parte in MARCAS.split(texto):
        if not parte:
            continue
        if parte.startswith("**"):
            r = par.add_run(parte[2:-2])
            _fuente(r, size, True, italic, color)
        elif parte.startswith("[["):
            r = par.add_run("[" + parte[2:-2] + "]")
            _fuente(r, size, bold, italic, color)
            r.font.highlight_color = WD_COLOR_INDEX.YELLOW
        elif parte.startswith("__"):
            r = par.add_run(parte[2:-2])
            _fuente(r, size, bold, True, color)
        else:
            r = par.add_run(parte)
            _fuente(r, size, bold, italic, color)


def _formato(par, antes=0, despues=6, alinear=None, interlineado=1.15, sangria=None, primera=None, sigue=False):
    pf = par.paragraph_format
    pf.space_before = Pt(antes)
    pf.space_after = Pt(despues)
    pf.line_spacing = interlineado
    if alinear is not None:
        par.alignment = alinear
    # El estilo Normal de la plantilla trae ~3,2 cm de sangría: se fija en 0 salvo que se pida otra.
    pf.left_indent = Cm(sangria or 0)
    pf.first_line_indent = Cm(primera or 0)
    pf.right_indent = Cm(0)
    pf.keep_with_next = sigue


def P(texto, **kw):
    par = doc.add_paragraph()
    _formato(par, alinear=kw.pop("alinear", WD_ALIGN_PARAGRAPH.JUSTIFY), **{k: v for k, v in kw.items() if k in ("antes", "despues", "sigue")})
    runs(par, texto, size=kw.get("size", 11))
    return par


def H1(texto):
    par = doc.add_paragraph()
    try:
        par.style = doc.styles["Heading 1"]
    except KeyError:
        pass
    _formato(par, antes=14, despues=6, alinear=WD_ALIGN_PARAGRAPH.LEFT, sigue=True)
    runs(par, texto, size=15, bold=True, color=BURDEOS)
    return par


def H2(texto):
    par = doc.add_paragraph()
    try:
        par.style = doc.styles["Heading 2"]
    except KeyError:
        pass
    _formato(par, antes=8, despues=4, alinear=WD_ALIGN_PARAGRAPH.LEFT, sigue=True)
    runs(par, texto, size=12, bold=True, color=RGBColor(0x33, 0x33, 0x33))
    return par


def VINETAS(items, size=11):
    for texto in items:
        par = doc.add_paragraph()
        _formato(par, despues=3, alinear=WD_ALIGN_PARAGRAPH.JUSTIFY, sangria=0.9, primera=-0.5)
        runs(par, "•  " + texto, size=size)


def VINETA_ENLACE(etiqueta, url, size=10.5):
    """Viñeta con una etiqueta y el enlace completo, clicable en el Word y en el PDF."""
    par = doc.add_paragraph()
    _formato(par, despues=3, alinear=WD_ALIGN_PARAGRAPH.LEFT, sangria=0.9, primera=-0.5, interlineado=1.1)
    runs(par, "•\u00a0\u00a0" + etiqueta + ": ", size=size)
    rid = par.part.relate_to(url, "http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink", is_external=True)
    h = OxmlElement("w:hyperlink")
    h.set(qn("r:id"), rid)
    h.set(qn("w:history"), "1")
    r = OxmlElement("w:r")
    rpr = OxmlElement("w:rPr")
    rf = OxmlElement("w:rFonts")
    for a in ("w:ascii", "w:hAnsi", "w:cs"):
        rf.set(qn(a), FUENTE)
    rpr.append(rf)
    col = OxmlElement("w:color")
    col.set(qn("w:val"), "0563C1")
    rpr.append(col)
    sz = OxmlElement("w:sz")
    sz.set(qn("w:val"), str(int(size * 2)))
    rpr.append(sz)
    u = OxmlElement("w:u")
    u.set(qn("w:val"), "single")
    rpr.append(u)
    r.append(rpr)
    t = OxmlElement("w:t")
    t.text = url
    r.append(t)
    h.append(r)
    par._p.append(h)


def SALTO_PAGINA():
    par = doc.add_paragraph()
    par.add_run().add_break(WD_BREAK.PAGE)
    _formato(par, despues=0)


def _sombrear(celda, hex_color):
    tcpr = celda._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), hex_color)
    tcpr.append(shd)


def _antes_de_look(tblpr, elemento):
    look = tblpr.find(qn("w:tblLook"))
    if look is not None:
        look.addprevious(elemento)
    else:
        tblpr.append(elemento)


def _bordes(tabla, color="BFBFBF"):
    tblpr = tabla._tbl.tblPr
    bordes = OxmlElement("w:tblBorders")
    for lado in ("top", "left", "bottom", "right", "insideH", "insideV"):
        b = OxmlElement(f"w:{lado}")
        b.set(qn("w:val"), "single")
        b.set(qn("w:sz"), "4")
        b.set(qn("w:space"), "0")
        b.set(qn("w:color"), color)
        bordes.append(b)
    _antes_de_look(tblpr, bordes)
    margenes = OxmlElement("w:tblCellMar")
    for lado, valor in (("top", 40), ("left", 80), ("bottom", 40), ("right", 80)):
        m = OxmlElement(f"w:{lado}")
        m.set(qn("w:w"), str(valor))
        m.set(qn("w:type"), "dxa")
        margenes.append(m)
    _antes_de_look(tblpr, margenes)


def _llenar_celda(celda, texto, size=9.5, bold=None, color=None):
    primera = True
    for linea in str(texto).split("\n"):
        par = celda.paragraphs[0] if primera else celda.add_paragraph()
        primera = False
        _formato(par, despues=1, alinear=WD_ALIGN_PARAGRAPH.LEFT, interlineado=1.0)
        if linea.startswith("• "):
            par.paragraph_format.left_indent = Cm(0.35)
            par.paragraph_format.first_line_indent = Cm(-0.35)
        runs(par, linea, size=size, bold=bold, color=color)


def LEYENDA(clase, titulo):
    cuenta[clase] += 1
    etiqueta = "Tabla" if clase == "tabla" else "Figura"
    a = doc.add_paragraph()
    _formato(a, antes=6, despues=0, alinear=WD_ALIGN_PARAGRAPH.LEFT, sigue=True)
    runs(a, f"{etiqueta} {cuenta[clase]}", size=11, bold=True)
    b = doc.add_paragraph()
    _formato(b, despues=4, alinear=WD_ALIGN_PARAGRAPH.LEFT, sigue=True)
    runs(b, titulo, size=11, italic=True)


def NOTA(texto):
    par = doc.add_paragraph()
    _formato(par, antes=3, despues=8, alinear=WD_ALIGN_PARAGRAPH.LEFT, interlineado=1.0)
    runs(par, "__Nota.__ " + texto, size=9)


def TABLA(titulo, encabezados, filas, anchos, size=9.5, nota=None):
    LEYENDA("tabla", titulo)
    t = doc.add_table(rows=1, cols=len(encabezados))
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.autofit = False
    _bordes(t)
    for i, e in enumerate(encabezados):
        c = t.rows[0].cells[i]
        _sombrear(c, "991844")
        _llenar_celda(c, e, size=size, bold=True, color=RGBColor(0xFF, 0xFF, 0xFF))
    trpr = t.rows[0]._tr.get_or_add_trPr()
    rep = OxmlElement("w:tblHeader")
    trpr.append(rep)
    for fila in filas:
        celdas = t.add_row().cells
        for i, v in enumerate(fila):
            if callable(v):
                v(celdas[i])
            else:
                _llenar_celda(celdas[i], v, size=size)
        trpr = t.rows[-1]._tr.get_or_add_trPr()
        trpr.append(OxmlElement("w:cantSplit"))
    for fila in t.rows:
        for i, ancho in enumerate(anchos):
            fila.cells[i].width = Cm(ancho)
    tblpr = t._tbl.tblPr
    tblw = tblpr.find(qn("w:tblW"))
    if tblw is None:
        tblw = OxmlElement("w:tblW")
        tblpr.append(tblw)
    tblw.set(qn("w:type"), "dxa")
    tblw.set(qn("w:w"), str(int(sum(anchos) * 567)))
    for gc, ancho in zip(t._tbl.tblGrid.findall(qn("w:gridCol")), anchos):
        gc.set(qn("w:w"), str(int(ancho * 567)))
    if nota:
        NOTA(nota)
    else:
        sp = doc.add_paragraph()
        _formato(sp, despues=4)
    return t


def FIGURA(titulo, archivo, ancho_cm, nota):
    LEYENDA("figura", titulo)
    par = doc.add_paragraph()
    _formato(par, despues=2, alinear=WD_ALIGN_PARAGRAPH.CENTER, interlineado=1.0)
    par.add_run().add_picture(os.path.join(FIGURAS, archivo), width=Cm(ancho_cm))
    NOTA(nota)


# ------------------------- portada (se conserva la del modelo) -------------------------
cuerpo = doc.element.body
parrafos = list(doc.paragraphs)


def poner_texto(par, texto):
    for r in par.runs[1:]:
        r._element.getparent().remove(r._element)
    par.runs[0].text = texto


def insertar_despues(par, texto, size=12, bold=False, resaltar=False):
    nuevo = copy.deepcopy(par._p)
    for hijo in list(nuevo):
        if hijo.tag != qn("w:pPr"):
            nuevo.remove(hijo)
    par._p.addnext(nuevo)
    from docx.text.paragraph import Paragraph

    np_ = Paragraph(nuevo, par._parent)
    np_.add_run()
    np_.alignment = WD_ALIGN_PARAGRAPH.CENTER
    np_.runs[0].text = texto
    np_.runs[0].font.size = Pt(size)
    np_.runs[0].bold = bold
    if resaltar:
        np_.runs[0].font.highlight_color = WD_COLOR_INDEX.YELLOW
    return np_


TITULO = "Senda: orientación vocacional con inteligencia artificial y minería de datos para jóvenes de Catacocha"

# Se rehace la portada con el mismo estilo del modelo (Times New Roman, centrada, logo y pie de UIDE)
# pero con los espacios repartidos de forma pareja.
for par in list(doc.paragraphs):
    par._p.getparent().remove(par._p)
for tbl in list(doc.tables):
    tbl._tbl.getparent().remove(tbl._tbl)


def PORTADA(texto, size=12, bold=False, antes=0, despues=0):
    par = doc.add_paragraph()
    _formato(par, antes=antes, despues=despues, alinear=WD_ALIGN_PARAGRAPH.CENTER, interlineado=1.15)
    r = par.add_run(texto)
    r.font.name = "Times New Roman"
    rpr = r._element.get_or_add_rPr()
    rf = rpr.find(qn("w:rFonts"))
    if rf is None:
        rf = OxmlElement("w:rFonts")
        rpr.append(rf)
    for a in ("w:ascii", "w:hAnsi", "w:eastAsia", "w:cs"):
        rf.set(qn(a), "Times New Roman")
    r.font.size = Pt(size)
    r.bold = bold
    return par


PORTADA(TITULO, size=20, bold=True, antes=10, despues=16)
PORTADA("Proyecto integrador – Fase I", size=14, despues=6)
PORTADA(f"Grupo {GRUPO}", size=14, bold=True, despues=6)
PORTADA("Cliente: Unidad Educativa Paltas (Catacocha) – Departamento de Consejería Estudiantil (DECE)", size=11, despues=52)
PORTADA("PROGRAMACIÓN MÓVIL", size=16, despues=8)
PORTADA(
    "Materias que integra el proyecto: Programación Móvil · Minería de Datos · Inteligencia Artificial · "
    "Estructura de Datos · Ingeniería de Software · Gestión y Seguridad en Redes",
    size=10,
    despues=52,
)
PORTADA("Integrantes", size=12, bold=True, despues=8)
PORTADA("María Guanca – Líder de la app", size=12, despues=6)
PORTADA("Aurora Zhuma – Líder de IA y datos; relación con el cliente", size=12, despues=6)
PORTADA("Steven Chininin – Líder de backend y seguridad; Scrum Master", size=12, despues=52)
PORTADA("UNIVERSIDAD INTERNACIONAL DEL ECUADOR", size=12, despues=6)
PORTADA("SEDE - LOJA", size=12, despues=6)
PORTADA("Paralelo “A”", size=12, despues=36)
PORTADA("Docente: Mgtr. Richard Armijos", size=12, despues=20)
PORTADA("26 de Noviembre de 2026", size=12)

seccion = doc.sections[0]
seccion.left_margin = Cm(2.5)
seccion.right_margin = Cm(2.5)
seccion.top_margin = Cm(4.3)
SALTO_PAGINA()

# ------------------------- 1. Resumen -------------------------
RESUMEN = (
    "Senda es una aplicación Android, hecha en Flutter, que ayuda a los estudiantes de segundo y tercero de "
    "bachillerato de la Unidad Educativa Paltas (Catacocha, Loja) a elegir carrera con información y reducir el riesgo de que la abandonen. En cinco sesiones, un tutor "
    "conversacional llamado Brote (API de Claude, llamada desde nuestro backend) les pregunta por sus gustos, "
    "materias, metas, valores y posibilidades reales de estudiar. Con esas respuestas, un modelo Random Forest, "
    "que se entrenará con 145 828 respuestas reales al test RIASEC, estima su perfil vocacional y un motor de "
    "similitud de coseno recomienda tres carreras con su porcentaje de afinidad. Luego la app muestra dónde "
    "estudiarlas: instituciones cercanas, con modalidad, costo y distancia en bus. Si el estudiante escribe "
    "frases de tristeza o ansiedad, lo deriva al DECE."
)
ESTADO = (
    "**Estado actual (semana 5):** el problema, los datos y el plan de minería de datos están definidos y la "
    "arquitectura en Firebase está diseñada. Cada integrante construyó una pantalla en Flutter que funciona en "
    "el teléfono con una API simulada y con sus estados de carga, error y vacío; las pantallas aún no están conectadas entre sí."
)
palabras = len((RESUMEN + " " + ESTADO.replace("**", "")).split())
assert palabras <= 200, f"El resumen tiene {palabras} palabras (máximo 200)"
print("Palabras del resumen:", palabras)

H1("1. Resumen")
P(RESUMEN)
P(ESTADO)

# ------------------------- 2. Cliente y problema -------------------------
H1("2. Cliente y problema")
H2("2.1 Quién es el cliente")
P(
    "El cliente es la **Unidad Educativa Paltas**, institución fiscal de Catacocha (cabecera del cantón Paltas, "
    "provincia de Loja), con código AMIE 11H01150 (Ministerio de Educación del Ecuador, 2021), Educación General "
    "Básica y Bachillerato, 929 estudiantes y 56 docentes (Escuelas Ecuador, 2026). El rector, Luis Alberto "
    "González Pardo, participó en la reunión con el equipo; la autorización del rectorado para el piloto se "
    "solicita en la semana 8 (sección 12). El piloto se hará con **20 estudiantes: 10 de segundo y 10 de tercero de bachillerato**, tomados "
    "de todos los paralelos de cada año (no 10 por paralelo). No se trabaja con estudiantes universitarios: lo que "
    "buscamos es que el estudiante decida bien antes de entrar a la universidad y no abandone después su carrera."
)
P(
    "El área con la que trabajamos es el **DECE** (Departamento de Consejería Estudiantil), responsable de la "
    "orientación vocacional. Persona de contacto: la psicóloga **María Estrella**, del DECE (su nombre completo y "
    "título profesional se confirman por escrito con el plantel). La reunión con el rector y con ella se hizo el "
    "sábado 14 de noviembre de 2026, de forma virtual (Tabla 1)."
)

H2("2.2 Qué problema tiene y cómo lo resuelve hoy")
P(
    "El proceso que queremos mejorar es la **orientación para elegir carrera** de los estudiantes de segundo y "
    "tercero de bachillerato. El piloto trabajará con 10 estudiantes de segundo y 10 de tercero."
)
P(
    "**Cómo debe funcionar un DECE.** El modelo oficial del Ministerio de Educación organiza el trabajo del DECE "
    "en procesos de promoción, prevención, detección, intervención, remisión, seguimiento e inclusión, dirigidos a "
    "los estudiantes, sus familias, los docentes y las autoridades. Cualquier conversación o entrevista con el "
    "estudiante debe hacerse en un espacio adecuado dentro de la institución y respetando la confidencialidad "
    "(Ministerio de Educación del Ecuador, 2016)."
)
P(
    "**Cómo lo hace el plantel hoy.** La U. E. Paltas cuenta con DECE. El informe de rendición de cuentas 2020 "
    "del Ministerio registraba tres profesionales DECE en el plantel y 126 bachilleres graduados en 2019–2020 "
    "(Ministerio de Educación del Ecuador, 2021); son datos históricos que no atribuimos al equipo actual. En la "
    "reunión virtual del 14 de noviembre de 2026 participaron el rector y la psicóloga del DECE, y el plantel nos "
    "compartió ejemplos de datos. El DECE se organiza con las modalidades del modelo oficial: entrevistas "
    "individuales, talleres grupales (por ejemplo, de desarrollo personal, autocuidado y habilidades para la vida), "
    "atención a los representantes legales y coordinación con los docentes tutores (Ministerio de Educación del "
    "Ecuador, 2016). Según lo conversado en la reunión, para comunicarse se apoya en un grupo de WhatsApp y en "
    "reuniones de vez en cuando, y en segundo y en tercero de bachillerato hay, como máximo, unos 30 estudiantes "
    "por aula. Todavía no está confirmado cuántos profesionales "
    "tiene hoy el DECE, cuántos estudiantes de segundo y tercero hay en total este año lectivo, ni el tiempo de "
    "atención por estudiante y la duración del proceso."
)
P("**Qué sale mal:**", despues=2)
VINETAS(
    [
        "**No hay tiempo para cada estudiante.** La norma fija un profesional del DECE por cada 450 estudiantes, "
        "pero se llegó a uno por cada 1300 (Beltrán, 2023). Aun después de las contrataciones de 2024 y 2025, solo "
        "el 54,4 % de las instituciones fiscales tiene acompañamiento del DECE (El Diario, 2025).",
        "**El resultado es genérico.** Los tests dan un tipo de personalidad, pero no explican por qué ni lo "
        "relacionan con la oferta académica real de la zona.",
        "**No se considera el dinero ni la distancia.** Loja está a unos 85 km (1 h 50 min en bus, de USD 3 a 11 "
        "por trayecto; Rome2Rio, 2026). Una mala elección implica perder matrícula, transporte y vivienda.",
        "**Consecuencia medible:** en 2023 el 20,46 % de los universitarios del país abandonó su carrera "
        "(Teleamazonas, 2023), y los especialistas lo relacionan con elegir carreras que no coinciden con los "
        "propios intereses (Cornejo Espinoza, 2025).",
    ]
)

H2("2.3 Evidencia del contacto con el cliente")
TABLA(
    "Evidencia y registro del contacto con el cliente",
    ["Campo", "Detalle"],
    [
        [
            "Fuentes públicas revisadas",
            "• Informe de rendición de cuentas 2020, distrito 11D03: código AMIE, tres profesionales DECE (2020) y 126 bachilleres 2019–2020.\n"
            "• Modelo de funcionamiento de los DECE (Ministerio de Educación, 2016).\n"
            "• 929 estudiantes y 56 docentes (Escuelas Ecuador, 2026).",
        ],
        ["Fecha y lugar de la reunión", "Sábado 14 de noviembre de 2026, 10:00 a. m., reunión virtual por Zoom, coordinada con el rector por WhatsApp el 10 de noviembre (Figura 4, Anexo A)."],
        [
            "Participantes",
            "U. E. Paltas: Luis Alberto González Pardo (rector) y la psicóloga María Estrella (DECE).\n"
            "Por Senda: María Guanca, Aurora Zhuma y Steven Chininin.",
        ],
        [
            "Preguntas que guiaron la reunión",
            "1. ¿Cómo orientan hoy a los estudiantes de segundo y tercero de bachillerato para elegir carrera?\n"
            "2. ¿Cuántos profesionales tiene el DECE y cuántos estudiantes atiende cada uno?\n"
            "3. ¿Qué instrumentos y medios usan (tests, fichas, Excel, grupos de WhatsApp, reuniones) y cuánto tiempo toma el proceso por estudiante?\n"
            "4. ¿Saben a qué carreras e instituciones fueron los bachilleres del año pasado?\n"
            "5. ¿Qué dificultades económicas o de distancia mencionan las familias al elegir dónde estudiar?\n"
            "6. ¿Qué frases o situaciones deberían activar una derivación al DECE?\n"
            "7. ¿Qué autorizaciones se necesitan (rectorado, Distrito, representantes) para probar la app con 20 estudiantes (10 de 2.º y 10 de 3.º) y cómo se protegen sus datos?",
        ],
        [
            "Hallazgos principales",
            "• El rector y la psicóloga del DECE participaron en la reunión y conocen el proyecto; la autorización formal del piloto se solicita en la semana 8.\n"
            "• El DECE es el punto de contacto para la orientación vocacional y para recibir las alertas de apoyo; por eso Senda deriva a esta oficina y no decide por el estudiante.\n"
            "• Con 929 estudiantes y una norma de un profesional por cada 450, la atención individual depende del número de profesionales, que falta confirmar.\n"
            "• El DECE se organiza con las modalidades del modelo oficial (entrevistas individuales, talleres grupales, atención a los representantes y coordinación con tutores) y se apoya en un grupo de WhatsApp y reuniones ocasionales.\n"
            "• En segundo y en tercero hay, como máximo, unos 30 estudiantes por aula.\n"
            "• Probar la app con menores requiere autorización del rectorado y consentimiento firmado de los representantes (LOPDP).\n"
            "• La información que necesitamos (estudiantes de segundo y tercero por año, instrumentos actuales y destinos universitarios) todavía no se entrega completa.",
        ],
        [
            "Datos o documentos entregados",
            "El plantel compartió ejemplos de datos. La información completa que necesitamos (n.º de bachilleres por año, formato del test actual y lista de destinos universitarios) aún está pendiente de entrega.",
        ],
        [
            "Pendiente de confirmar con el plantel",
            "• Nombre completo y título profesional de la psicóloga María Estrella como responsable del DECE.\n"
            "• Cuántos profesionales conforman hoy el departamento.\n"
            "• Cuántos estudiantes de segundo y de tercero hay en total este año lectivo (por aula, unos 30 como máximo).\n"
            "• Tiempo de atención por estudiante y duración del proceso.\n"
            "• Cómo se enteran de que un estudiante necesita ayuda (estudiante, docentes, padres u observación).\n"
            "• Si hacen charlas, talleres, entrevistas individuales o actividades con universidades.\n"
            "• Cada cuánto hacen el seguimiento y cuándo cierran un caso.\n"
            "• La información y los datos que faltan por entregar.",
        ],
        ["Evidencia gráfica", "Anexo A: conversación por WhatsApp con el rector para coordinar la reunión (Figura 4)."],
    ],
    [4.2, 11.8],
)

# ------------------------- 3. Usuarios -------------------------
H1("3. Usuarios")
TABLA(
    "Tipos de usuario de Senda",
    ["Usuario", "Quién es", "Qué hace en la app"],
    [
        ["Estudiante", "Estudiante de 2.º o 3.º de bachillerato de la U. E. Paltas (piloto: 10 de cada año)",
         "Se registra, completa las cinco sesiones con el tutor y los mini retos, ve su radar RIASEC, su top 3 de carreras y dónde estudiarlas, y puede borrar sus datos."],
        ["Representante legal", "Padre, madre o tutor del menor de 18 años",
         "Autoriza el uso de la app desde un enlace de consentimiento y revisa con el estudiante los costos del módulo «¿Dónde estudiar?»."],
        ["Orientador del DECE", "Profesional del DECE de la U. E. Paltas",
         "Entra con rol de orientador, ve los perfiles de los estudiantes que dieron permiso y recibe las alertas de apoyo."],
        ["Administrador", "Integrante del equipo Senda",
         "Carga y actualiza cada semestre el catálogo de instituciones y carreras (D4) y la lista de frases de riesgo validada con el DECE."],
    ],
    [3.2, 4.6, 8.2],
)

# ------------------------- 4. Objetivos -------------------------
H1("4. Objetivos")
P(
    "**Objetivo general.** Desarrollar una aplicación móvil en Flutter que, mediante sesiones con un tutor de "
    "inteligencia artificial y modelos de minería de datos, ayude a los estudiantes de bachillerato de la Unidad "
    "Educativa Paltas a construir su perfil vocacional y a elegir con información una carrera que puedan costear y "
    "alcanzar, para reducir el riesgo de que la abandonen."
)
P("**Objetivos específicos** (comprobables en la semana 16):", despues=3)
VINETAS(
    [
        "**OE1.** Implementar las cinco sesiones con el tutor, con su perfil RIASEC en radar y el top 3 de carreras, en una app Android publicada en prueba interna de Google Play y demostrada en el teléfono.",
        "**OE2.** Entrenar un modelo Random Forest que estime el perfil RIASEC dominante con un F1 macro mayor a 0,80 en validación cruzada de 5 particiones, consumido por la app a través de la API de Senda.",
        "**OE3.** Ofrecer el módulo «¿Dónde estudiar?» con al menos 20 ofertas verificadas de instituciones de Paltas, Loja y la región, cada una con costo, modalidad, distancia, fuente y fecha de consulta.",
        "**OE4.** Validar la app con 20 estudiantes de la U. E. Paltas (10 de segundo y 10 de tercero de bachillerato) y lograr que al menos el 70 % considere útil la recomendación en una encuesta de utilidad, con el 100 % de las frases de riesgo de prueba detectadas por la alerta.",
    ]
)

# ------------------------- 5. Alcance -------------------------
H1("5. Alcance")
P(
    "Las funciones principales se expresan como historias de usuario. Cada una tiene criterios de aceptación que "
    "usaremos como pruebas al cierre de cada sprint."
)
TABLA(
    "Historias de usuario y criterios de aceptación",
    ["ID", "Historia de usuario", "Criterios de aceptación"],
    [
        ["HU1", "Como **estudiante** quiero registrarme y dar mi consentimiento (y el de mi representante si soy menor) para usar la app de forma segura.",
         "• Registro con correo en Firebase Authentication.\n• Si la edad es menor a 18, la cuenta queda pendiente hasta que el representante acepte el consentimiento.\n• En Firestore se guarda un código de usuario, nunca el nombre junto a las respuestas."],
        ["HU2", "Como **estudiante** quiero conversar con el tutor en cinco sesiones para que conozca mis gustos, metas y posibilidades.",
         "• Se muestran las 5 sesiones con su estado (pendiente, en curso, terminada).\n• El tutor responde en menos de 5 s o muestra un estado de error con «Reintentar».\n• El avance se conserva si cierro la app.\n• La app avisa que se conversa con una IA."],
        ["HU3", "Como **estudiante** quiero ver mi perfil RIASEC y mis tres carreras recomendadas con su porcentaje de afinidad para entender qué me conviene.",
         "• Radar con los 6 puntajes, visible desde la primera sesión.\n• Top 3 ordenado por afinidad (0–100 %) con una explicación en lenguaje sencillo.\n• Se presenta como orientación, no como decisión (Asamblea Nacional del Ecuador, 2021, art. 21)."],
        ["HU4", "Como **estudiante y su familia** queremos ver dónde estudiar cada carrera, con costo y distancia, para planificar un presupuesto real.",
         "• Lista de instituciones ordenada por distancia desde Catacocha.\n• Muestra tipo, modalidad, costo por semestre y costo estimado (costo × semestres).\n• Filtros por presupuesto, pública/particular y modalidad.\n• Las ofertas sin costo publicado aparecen como «consultar»."],
        ["HU5", "Como **orientador del DECE** quiero recibir alertas y ver los perfiles de quienes me dieron permiso para acompañar a tiempo a los estudiantes.",
         "• Una frase de riesgo genera una alerta visible en el panel del orientador.\n• El orientador solo ve perfiles con «compartir con DECE» activado.\n• El orientador puede marcar la alerta como atendida."],
    ],
    [1.3, 6.2, 8.5],
)
P(
    "**Fuera del alcance de este semestre:** diagnóstico psicológico de cualquier tipo; uso con estudiantes universitarios "
    "(el piloto es solo con segundo y tercero de bachillerato); versión para iPhone; "
    "publicación abierta en Google Play (se llega a la prueba interna); instituciones fuera de la provincia de "
    "Loja y ciudades vecinas; trámites de inscripción, pagos o becas dentro de la app; panel web completo con "
    "reportes (solo un panel básico dentro de la app); chat entre estudiantes u orientadores; notificaciones a "
    "los representantes. Cualquier pedido nuevo del cliente se registra en el backlog para una fase posterior."
)

# ------------------------- 6. Datos y modelo de IA -------------------------
H1("6. Datos y modelo de IA")
H2("6.1 Para qué sirve el modelo")
P(
    "Senda usa tres modelos. Un **Random Forest** clasifica el perfil RIASEC dominante (R, I, A, S, E o C; Holland, 1997) a "
    "partir de respuestas parciales, para que el radar avance desde la primera sesión. Un **recomendador por "
    "similitud de coseno** calcula la afinidad entre el estudiante y cada carrera y filtra por presupuesto y "
    "modalidad. Un **clasificador de texto** (TF-IDF con regresión logística) extrae señales vocacionales de las "
    "respuestas abiertas y detecta frases de riesgo. El tutor conversacional (Claude) formula las preguntas y "
    "explica las recomendaciones, pero no calcula el perfil."
)
P(
    "**Por qué no basta un if.** El perfil depende de 48 respuestas que se combinan entre sí; una persona puede "
    "puntuar alto en tres tipos a la vez y las respuestas llegan incompletas. Una regla fija («si R > 4 entonces "
    "Agronomía») no maneja esas combinaciones ni aprende de datos reales. El modelo aprende los patrones de "
    "145 828 personas y compara al estudiante con unas 900 ocupaciones, algo inviable de escribir a mano. Para el "
    "texto libre ocurre lo mismo: los estudiantes expresan lo mismo de muchas maneras."
)
H2("6.2 Datos")
TABLA(
    "Fuentes de datos, volumen y legalidad",
    ["ID", "Fuente", "Registros y campos", "Autorización y anonimización"],
    [
        ["D1", "Respuestas al test RIASEC (Open-Source Psychometrics Project, 2018)", "145 828 tests; 48 ítems Likert 1–5, edad, educación, carrera", "Datos anónimos publicados para investigación; se descartan variables sensibles (religión, voto, orientación)"],
        ["D2", "O*NET 30.3 Career Interest Types (National Center for O*NET Development, 2026)", "8307 filas, ~900 ocupaciones con 6 puntajes", "CC BY 4.0"],
        ["D3", "Oferta académica de las IES (Secretaría de Educación Superior, Ciencia, Tecnología e Innovación [SENESCYT], 2025)", "Carreras vigentes; se filtra la provincia de Loja", "CC BY 4.0"],
        ["D4", "Instituciones cercanas a Catacocha (dataset propio)", "Decenas de ofertas; 20 variables (costo, modalidad, distancia, RIASEC, fuente y fecha)", "Información pública de sitios oficiales, con URL y fecha"],
        ["D5", "Respuestas en Senda de estudiantes de la U. E. Paltas", "20 conversaciones de prueba al inicio; crece con cada usuario", "Consentimiento del estudiante y del representante (LOPDP); código en lugar de nombre; el backend borra nombres, teléfonos y correos antes de guardar o enviar a la IA"],
    ],
    [1.1, 4.4, 4.9, 5.6],
)
P(
    "**Datos pendientes.** D1, D2 y D3 ya están descargados. D4 se completa en la semana 6. Las respuestas reales "
    "de D5 vendrán de los 20 estudiantes del piloto (10 de segundo y 10 de tercero) y se piden al rectorado y al DECE de la U. E. Paltas con el formulario de consentimiento; esperamos las "
    "primeras en la semana 11. Mientras tanto, el desarrollo se hace con 20 conversaciones ficticias."
)
H2("6.3 Entrenamiento")
P(
    "Se entrena en **Google Colab** con Python, pandas y scikit-learn, siguiendo las fases de KDD (Fayyad et al., 1996): selección, "
    "limpieza (respuestas al azar detectadas con la lista VCL, respuestas planas, duplicados), transformación a 6 "
    "puntajes normalizados y modelado. El cuaderno de análisis exploratorio y preprocesamiento de D1 ya está hecho "
    "(Senda_EDA_Preprocesamiento.ipynb) y se subirá a la carpeta modelo/ del repositorio. **Métricas de éxito:** F1 macro mayor a 0,80 para el "
    "Random Forest (validación cruzada de 5 particiones); coeficiente de silueta mayor a 0,25 para K-means; "
    "carrera real dentro del top 3 en al menos el 40 % de una muestra de D1; recall del 100 % sobre 20 frases de "
    "riesgo de prueba. Son metas planificadas: todavía no son resultados."
)
H2("6.4 Consumo desde la app")
P(
    "El modelo corre **detrás de una API**: el Random Forest se exporta a .pkl y los perfiles de carreras a JSON. "
    "Una Cloud Function en Python los carga y devuelve a la app el perfil y el top 3 en JSON. Elegimos la API y "
    "no TensorFlow Lite porque un Random Forest de scikit-learn no se convierte de forma directa a TFLite y porque "
    "el catálogo de carreras y costos cambia cada semestre sin que haya que publicar una versión nueva. Lo único "
    "que corre en el teléfono es el modo sin IA: con los mini retos, la app calcula los 6 puntajes y la similitud "
    "de coseno contra un JSON de carreras guardado en caché, para que funcione con mala conexión (frecuente en la "
    "zona rural)."
)

# ------------------------- 7. Arquitectura -------------------------
H1("7. Arquitectura e infraestructura")
FIGURA(
    "Arquitectura de Senda y datos que viajan entre componentes",
    "figura1_arquitectura.png",
    16.0,
    "Elaboración propia. La app nunca llama directamente a la API de Claude: la clave y la anonimización están en el backend.",
)
P(
    "**Backend.** Usamos Firebase (Google, 2026a): Authentication para las cuentas y Cloud Functions en Python como API propia de "
    "Senda, con los endpoints /chat (siguiente pregunta del tutor), /perfil (perfil y top 3) y /ofertas "
    "(instituciones filtradas). Las Functions guardan la clave de Claude, anonimizan el texto y aplican el filtro "
    "de presupuesto."
)
P(
    "**Base de datos.** Cloud Firestore con cinco colecciones principales (Figura 2): usuarios, sesiones (con la "
    "subcolección mensajes), perfiles, ofertas y alertas."
)
FIGURA(
    "Modelo entidad-relación de las colecciones de Firestore",
    "figura2_entidad_relacion.png",
    14.5,
    "Elaboración propia. En Firestore las relaciones se implementan guardando el código de usuario o el id de oferta como referencia.",
)
P(
    "**Despliegue.** Hoy no hay backend desplegado: las pantallas consumen una API simulada dentro de la app y el "
    "backend se desarrollará en local con Firebase Emulator Suite. En la semana 9 se despliega en Firebase en la "
    "nube (plan Blaze, que tiene una cuota gratuita y es obligatorio para que las Functions llamen a APIs "
    "externas), antes de la Fase II."
)
P(
    "**Modelo de IA.** Se entrena con D1, D2 y D4 en Colab y se valida con D5. La app lo consume a través de la "
    "API de Senda (detalle en la sección 6)."
)
P(
    "**Reparto.** María Guanca: app Flutter y consumo de la API. Steven Chininin: Cloud Functions, Firestore, "
    "reglas de seguridad y despliegue. Aurora Zhuma: modelos en Colab, prompts del tutor, datasets D4 y D5."
)
P(
    "**Por qué.** Firebase no necesita administrar servidores, tiene cuota gratuita y su SDK para Flutter es "
    "oficial. Python en las Functions permite cargar directamente los modelos de scikit-learn que entrenamos en "
    "Minería de Datos. Usamos Claude y no Gemini porque los términos de Gemini prohíben su uso en aplicaciones "
    "dirigidas a menores de 18 años (Google, 2024), mientras que Anthropic lo permite con salvaguardas "
    "(Anthropic, 2026)."
)

# ------------------------- 8. Diseño de la app -------------------------
H1("8. Diseño de la app")
FIGURA(
    "Mapa de navegación de Senda",
    "figura3_mapa_navegacion.png",
    11.0,
    "Elaboración propia. Las pantallas marcadas con ★ son las que construye cada integrante en la Fase I.",
)
P(
    "Para la Fase I cada integrante construyó **una pantalla** en Flutter (Google, 2026b; carpeta app/lib/screens/maria, aurora y "
    "steven). Mientras el backend se termina, las tres consumen una **API simulada**: llaman con el paquete http a "
    "rutas REST reales (GET /perfil/{codigo}, GET /chat/historial, POST /chat y GET /ofertas) y un MockClient "
    "responde con archivos JSON de app/assets/api, con retardo artificial. En cada pantalla, el ícono del frasco "
    "cambia el modo de la API (con datos, carga lenta, error de conexión y sin datos) y así se muestran los cuatro "
    "estados en el teléfono. Cuando exista el backend en Firebase solo cambian el cliente y la URL base "
    "(app/lib/services). Los datos de las pantallas de María y Aurora son de ejemplo del prototipo; los de "
    "Steven son ofertas tomadas del dataset D4, consultadas en noviembre de 2026. El repositorio ya trae una "
    "segunda pantalla de apoyo por integrante, que se presentará en la Fase II."
)
TABLA(
    "Pantalla de cada integrante",
    ["Integrante", "Pantalla y widgets", "API que consume", "Estados"],
    [
        ["María Guanca",
         "**Mis carreras (top 3):** ListView de Cards con nombre, % de afinidad (LinearProgressIndicator) y explicación de Brote; radar RIASEC con fl_chart; RefreshIndicator",
         "GET /perfil/{codigo} (simulada): JSON con 6 puntajes y top 3",
         "Carga: CircularProgressIndicator\nError: mensaje + «Reintentar»\nVacío: «Completa tu primera sesión»\nCon datos"],
        ["Aurora Zhuma",
         "**Sesión con el tutor:** chat con ListView de burbujas, TextField, botón enviar, respuestas rápidas, indicador «Brote está escribiendo…» y mascota",
         "GET /chat/historial y POST /chat (simuladas): historial y siguiente pregunta del tutor",
         "Carga: indicador de escritura\nError: burbuja con «Reintentar»\nVacío: saludo inicial\nCon datos"],
        ["Steven Chininin",
         "**¿Dónde estudiar?:** ListView de instituciones, DropdownButton de carrera, Slider de presupuesto y FilterChips (tipo y modalidad); costo por semestre, costo de la carrera y distancia",
         "GET /ofertas?carrera=…&presupuesto=…&tipo=…&modalidad=… (simulada con datos de D4)",
         "Carga: esqueleto (shimmer)\nError: «Sin conexión» + reintentar\nVacío: «No hay ofertas con ese presupuesto»\nCon datos"],
    ],
    [2.3, 5.8, 3.9, 4.0],
)


CLAVES = {"María": "maria", "Aurora": "aurora", "Steven": "steven"}


def celda_captura(persona, estado, ancho=2.9):
    """Busca primero una captura real en docs/capturas y, si no hay, la vista previa de docs/vista_previa."""

    def f(celda):
        ruta = None
        for carpeta in (CAPTURAS, VISTA_PREVIA):
            for ext in ("png", "jpg", "jpeg"):
                c = os.path.join(carpeta, f"{CLAVES[persona]}_1_{estado}.{ext}")
                if os.path.exists(c):
                    ruta = c
                    break
            if ruta:
                break
        par = celda.paragraphs[0]
        _formato(par, despues=0, alinear=WD_ALIGN_PARAGRAPH.CENTER, interlineado=1.0)
        if ruta:
            par.add_run().add_picture(ruta, width=Cm(ancho))
        else:
            runs(par, "[[captura]]", size=9)

    return f


P(
    "Pantalla de cada integrante en sus cuatro estados: carga, error, vacío y con datos.",
    despues=2,
)
NOMBRES_PANTALLA = {
    "María": "María\nMis carreras",
    "Aurora": "Aurora\nSesión con el tutor",
    "Steven": "Steven\n¿Dónde estudiar?",
}
filas = []
for persona in ("María", "Aurora", "Steven"):
    filas.append([NOMBRES_PANTALLA[persona]] + [celda_captura(persona, e) for e in ("carga", "error", "vacio", "datos")])
TABLA(
    "Capturas de las pantallas",
    ["Pantalla", "Carga", "Error", "Vacío", "Con datos"],
    filas,
    [3.0, 3.25, 3.25, 3.25, 3.25],
    size=9,
)
P("**Videos de las pantallas funcionando en el teléfono** (Google Drive):", despues=3)
for _etq, _url in VIDEOS:
    VINETA_ENLACE(_etq, _url)

# ------------------------- 9. Integración con las materias -------------------------
H1("9. Integración con las materias del semestre")
TABLA(
    "Aporte de cada materia al proyecto",
    ["Materia", "Qué ya aprendieron ahí", "Qué parte del proyecto sale de eso", "Evidencia", "Responsable"],
    [
        ["Programación Móvil (Richard Armijos)",
         "Widgets de Flutter, layouts, consumo de APIs con http, estados de carga/error/vacío",
         "Las tres pantallas de la sección 8 (radar con fl_chart y «Mis carreras», chat con el tutor y «¿Dónde estudiar?»), la API simulada con MockClient y el mapa de navegación. Semana 13: Riverpod y pruebas; semana 15: prueba interna en Google Play",
         "Código en app/ (lib/screens, lib/services), pruebas de widget de las pantallas (flutter test) y capturas",
         "María Guanca (cada integrante, su pantalla)"],
        ["Minería de Datos (Byron Jaramillo)",
         "Proceso KDD (selección, preprocesamiento, transformación, minería y evaluación), limpieza de datos, K-means, Random Forest, similitud de coseno, minería de texto y métricas",
         "Datasets D1–D5, el perfil RIASEC, los clústeres, el modelo que predice el perfil dominante, el motor de afinidad con filtro de presupuesto y la alerta de apoyo (sección 6)",
         "Informe de Minería de Datos (24 nov 2026) y cuaderno de Colab de EDA y preprocesamiento de D1 (se sube a modelo/)",
         "Aurora Zhuma"],
        ["Inteligencia Artificial (Milton Palacios)",
         "Modelos de clasificación y agrupamiento (Random Forest, clústeres) y uso de un modelo de lenguaje (LLM) con instrucciones o prompts",
         "El tutor Brote (Claude Haiku) con prompt socrático que adapta sus preguntas al perfil que se forma y explica las recomendaciones, el modo guiado sin IA y la descripción de cada tipo de perfil. Aporta en la semana 14 (IA en la app)",
         "Prompts del tutor en backend/prompts (semana 7), pruebas con 20 conversaciones ficticias y la pantalla del chat (app/lib/screens/aurora)",
         "Aurora Zhuma"],
        ["Estructura de Datos (Charlie Cárdenas)",
         "Tablas hash, colas de prioridad (heap) y grafos con recorrido BFS",
         "Tabla de carreras con claves únicas (id_oferta) y tabla hash para buscar fichas en O(1), heap para el top 3 y grafo de carreras parecidas recorrido con BFS. Aporta en las semanas 11 y 12",
         "Estructuras en backend/ y app/lib/core, con pruebas (semanas 11 y 12)",
         "María Guanca"],
        ["Ingeniería de Software (Charlie Cárdenas)",
         "Requisitos e historias de usuario, Scrum, diagramas UML y pruebas",
         "Historias de usuario de la sección 5, contratos de la API (/perfil, /chat y /ofertas, ya aplicados en la API simulada), esquema de datos en JSON, diagramas UML, pruebas del cálculo de afinidad y el tablero de GitHub Projects con el que seguimos el cronograma de la sección 11",
         "docs/ (este informe y el análisis de coherencia), tablero de GitHub Projects y pruebas de widget",
         "Steven Chininin"],
        ["Gestión y Seguridad en Redes (Juan Sanmartín)",
         "Clasificación de datos por sensibilidad, listas de control de acceso (ACL), VPN IPsec y registro Syslog",
         "Clasificación de los datos del proyecto por sensibilidad, reglas de seguridad de Firestore, HTTPS y topología de la red del orientador con ACL, VPN IPsec y Syslog. Aporta en las semanas 7 y 14",
         "Topología en Packet Tracer en docs/redes (semana 7)",
         "Steven Chininin"],
    ],
    [2.7, 3.0, 4.9, 3.3, 2.1],
    size=9,
)

# ------------------------- 10. Reparto -------------------------
H1("10. Reparto del trabajo")
TABLA(
    "Responsabilidades de cada integrante",
    ["Integrante", "Rol", "Partes que construye", "Materias cuyo aporte lidera"],
    [
        ["María Guanca", "Líder de la app",
         "Pantalla «Mis carreras» (radar y top 3), navegación, ficha de carrera, gestión de estado, publicación en Google Play",
         "Programación Móvil, Estructura de Datos"],
        ["Aurora Zhuma", "Líder de IA y datos; relación con el cliente",
         "Pantalla del tutor, modelos en Colab, prompts, datasets D4 y D5, contacto con el DECE",
         "Minería de Datos, Inteligencia Artificial"],
        ["Steven Chininin", "Líder de backend y seguridad; Scrum Master",
         "Pantalla «¿Dónde estudiar?», Cloud Functions, Firestore, reglas de seguridad, despliegue, tablero Scrum",
         "Ingeniería de Software, Gestión y Seguridad en Redes"],
    ],
    [3.0, 3.6, 6.0, 3.4],
    nota="Los tres programan; el rol indica de qué responde cada uno ante el equipo y los docentes.",
)

# ------------------------- 11. Cronograma -------------------------
H1("11. Cronograma")
P(
    "Trabajamos con Scrum en sprints de dos semanas. Las semanas 9 y 10 coinciden con Navidad y Año Nuevo, así "
    "que dejamos lo fuerte de la Fase II terminado hasta el 23 de diciembre y en esas semanas solo hay tareas cortas."
)
TABLA(
    "Cronograma de la semana 6 a la semana 16",
    ["Sem.", "Inicio", "Qué estará terminado", "Quién", "Cómo se comprueba"],
    [
        ["6", "30 nov", "Navegación entre las pantallas de los tres integrantes; backend local en el emulador con /ofertas; D4 completo; integración de D1–D4", "María, Steven, Aurora", "Commit + demo en el teléfono"],
        ["7", "7 dic", "Registro y consentimiento (HU1); Firestore con las 5 colecciones; /chat con Claude para las sesiones 1 y 2; clustering K-means", "Steven, Aurora, María", "Commit + video del registro"],
        ["8", "14 dic", "Sesiones 3 a 5 y mini retos; modo guiado sin IA; radar con fl_chart conectado a /perfil; primer entrenamiento del Random Forest; solicitud de D5 al plantel", "Todos", "Demo + cuaderno"],
        ["9", "21 dic", "Semana corta (Navidad). Random Forest y motor de afinidad con filtro de presupuesto terminados; despliegue de las Functions en Firebase; informe de la Fase II listo hasta el 23 dic", "Steven, Aurora", "Cuaderno con F1 + URL del backend + PDF"],
        ["10", "28 dic", "**Fase II del proyecto:** presentación y demo con la app conectada al backend en la nube (cinco sesiones, radar y modo sin IA)", "Todos", "Demo en el teléfono"],
        ["11", "4 ene", "Top 3, ficha de carrera y «¿Dónde estudiar?» con datos reales de Firestore y filtros (HU3, HU4)", "María, Steven", "Commit + video"],
        ["12", "11 ene", "Evaluación y ajuste de modelos; informe integrador actualizado", "Aurora, Steven", "Métricas + PDF"],
        ["13", "18 ene", "**Gestión de estado con Riverpod** y pruebas unitarias y de widget (cálculo de afinidad, estados de pantalla)", "María, Steven", "flutter test en GitHub Actions"],
        ["14", "25 ene", "**IA en la app:** alerta de apoyo con minería de texto, panel del orientador (HU5) y **análisis LOPDP**", "Aurora, Steven", "Recall sobre 20 frases + documento"],
        ["15", "1 feb", "**Publicación en Google Play (prueba interna);** pruebas con los 20 estudiantes del piloto de la U. E. Paltas y encuesta de utilidad", "María, Aurora", "Enlace de prueba interna + resultados"],
        ["16", "8 feb", "**Entrega final:** repositorio, Android App Bundle firmado y demostración en el teléfono", "Todos", "AAB + demo"],
    ],
    [1.1, 1.5, 7.4, 2.8, 3.2],
    size=9,
)

# ------------------------- 12. Riesgos -------------------------
H1("12. Riesgos")
TABLA(
    "Riesgos principales y plan de respuesta",
    ["Riesgo", "Qué hacemos si pasa"],
    [
        ["**El plantel no autoriza a tiempo las pruebas con menores o los representantes no firman el consentimiento** (sin datos D5).",
         "Pedimos la autorización en la semana 8, no al final. Si no llega para la semana 12, seguimos con conversaciones ficticias revisadas por el DECE y lo documentamos como limitación; no cambiamos el público del proyecto."],
        ["**El modelo no alcanza F1 > 0,80** o las recomendaciones no tienen sentido para carreras ecuatorianas.",
         "Volvemos a la fase de transformación de KDD (otras variables, ajuste de hiperparámetros), revisamos con el DECE la equivalencia O*NET–carreras y, si hace falta, mostramos el código Holland de tres letras en lugar de una sola predicción."],
        ["**Un integrante se atrasa** (vacaciones, carga de otras materias) **o falla un servicio externo** (cuota de Claude o Firebase).",
         "Revisión semanal en GitHub Projects; cada parte tiene un responsable suplente (María ↔ Steven en la app y el backend; Aurora ↔ Steven en los datos). Si falla la IA, la app pasa al modo sin IA y usamos Groq con datos ficticios para seguir desarrollando."],
    ],
    [6.0, 10.0],
)

# ------------------------- 13. Repositorio -------------------------
H1("13. Repositorio y evidencias")
P(f"**Repositorio del grupo:** {REPO}. Estructura:", despues=3)
VINETAS(
    [
        "**app/:** proyecto Flutter (lib/screens, lib/services, lib/models, lib/core; assets/api con los JSON de la API simulada).",
        "**backend/:** Cloud Functions en Python, reglas de Firestore y prompts del tutor (se llena desde la semana 6; hoy está vacío).",
        "**modelo/:** cuaderno de Colab del proceso KDD, modelos exportados (.pkl) y perfiles de carreras (JSON).",
        "**docs/:** este informe, figuras, vista previa de las pantallas y el análisis de coherencia; más adelante, historias de usuario y topología de red.",
    ]
)
P(
    "El README explica los requisitos (Flutter SDK, Firebase CLI, Python 3.11), cómo clonar, cómo correr "
    "flutter run en un teléfono Android con la depuración USB activada (con --dart-define=PANTALLA=maria, aurora o "
    "steven se abre directamente la pantalla de cada integrante, con maria1, aurora1 o steven1; cada carpeta de app/lib/screens trae su guía LEEME.md) y cómo apuntar la app a la API simulada o a la real."
)

P("**Videos de las pantallas** (Google Drive):", despues=3)
for _etq, _url in VIDEOS:
    VINETA_ENLACE(_etq, _url)

# ------------------------- Referencias -------------------------
H1("Referencias")
REFS = [
    "Anthropic. (2026). __Responsible use of Anthropic’s models: Guidelines for organizations serving minors__. https://support.claude.com/en/articles/9307344",
    "Asamblea Nacional del Ecuador. (2021). __Ley Orgánica de Protección de Datos Personales__. Registro Oficial, Quinto Suplemento 459.",
    "Beltrán. (2023). __Faltan psicólogos para cuidar la salud mental de los alumnos__. Primicias. https://primicias.ec/noticias/sociedad/deficit-psicologos-colegios-problemas",
    "Cornejo Espinoza. (2025). __Más de 158.000 jóvenes abandonan la universidad cada año en Ecuador: ¿Cómo cambiarlo?__ Diario Expreso. https://www.expreso.ec/buenavida/mas-de-158-000-jovenes-abandonan-la-universidad-cada-ano-en-ecuador-como-cambiarlo-262630.html",
    "El Diario. (2025, 29 de diciembre). __Gobierno amplía atención psicosocial en escuelas fiscales con más de 2.400 profesionales DECE__. https://www.eldiario.ec/ecuador/gobierno-amplia-atencion-psicosocial-en-escuelas-fiscales-con-mas-de-2-400-profesionales-dece-29122025/",
    "Escuelas Ecuador. (2026). __Escuelas y colegios en Loja: cantón Paltas__. https://escuelasecuador.com/loja",
    "Fayyad, U., Piatetsky-Shapiro, G., & Smyth, P. (1996). From data mining to knowledge discovery in databases. __AI Magazine, 17__(3), 37–54.",
    "Google. (2024). __Gemini API additional terms of service__. https://ai.google.dev/gemini-api/terms-archive/terms_05_14_24",
    "Google. (2026a). __Firebase documentation__. https://firebase.google.com/docs",
    "Google. (2026b). __Flutter documentation__. https://docs.flutter.dev",
    "Holland, J. L. (1997). __Making vocational choices: A theory of vocational personalities and work environments__ (3.ª ed.). Psychological Assessment Resources.",
    "Ministerio de Educación del Ecuador. (2016). __Modelo de funcionamiento de los Departamentos de Consejería Estudiantil__. https://educacion.gob.ec/wp-content/uploads/downloads/2016/07/modelodece_05072016.pdf",
    "Ministerio de Educación del Ecuador. (2021). __Informe de rendición de cuentas 2020: Dirección Distrital 11D03 Paltas-Educación__. https://educacion.gob.ec/wp-content/uploads/downloads/2021/05/11D03.pdf",
    "National Center for O*NET Development. (2026). __O*NET 30.3 Database: Career Interest Types__. U.S. Department of Labor. https://www.onetcenter.org/database.html",
    "Open-Source Psychometrics Project. (2018). __Answers to the Holland Code (RIASEC) Test__ [Conjunto de datos]. https://openpsychometrics.org/_rawdata/",
    "Rome2Rio. (2026). __Catacocha a Loja: bus, auto o taxi__. https://www.rome2rio.com/s/Catacocha/Loja",
    "Secretaría de Educación Superior, Ciencia, Tecnología e Innovación. (2025). __Oferta académica de las instituciones de educación superior__ [Conjunto de datos]. https://datosabiertos.gob.ec/dataset/b2c4bf96-7c3b-40d5-8f8c-3a7a929bdb4b",
    "Teleamazonas. (2023, 12 de septiembre). __Estudio Senescyt: deserción universitaria en Ecuador llega al 20,46 %__. https://www.teleamazonas.com/estudio-senescyt-desercion-universitaria-ecuador/",
]
for ref in REFS:
    par = doc.add_paragraph()
    _formato(par, despues=4, alinear=WD_ALIGN_PARAGRAPH.LEFT, sangria=1.0, primera=-1.0, interlineado=1.0)
    runs(par, ref, size=10)

# ------------------------- Anexo A -------------------------
_anexo = H1("Anexo A. Evidencia de la reunión con el cliente")
_anexo.paragraph_format.page_break_before = True
P(
    "El 10 de noviembre de 2026 coordinamos con el rector, por WhatsApp, la reunión virtual con el equipo: "
    "quedó para el sábado 14 de noviembre a las 10:00 a. m., por Zoom."
)
FIGURA(
    "Conversación por WhatsApp con el rector para coordinar la reunión virtual",
    "figura4_conversacion_rector.png",
    6.2,
    "Captura de pantalla del equipo, 10 de noviembre de 2026.",
)

doc.save(SALIDA)
print("Guardado:", SALIDA)
