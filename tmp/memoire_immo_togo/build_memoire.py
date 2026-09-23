from pathlib import Path
from docx import Document
from docx.shared import Inches, Pt, RGBColor, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK, WD_LINE_SPACING
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.section import WD_SECTION
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.enum.style import WD_STYLE_TYPE


ROOT = Path(r"C:\Users\user\Documents\ChatGPT\IMMO_TG")
OUT = ROOT / "Livrables" / "Memoire_Immo_Togo.docx"
DIAG = ROOT / "tmp" / "memoire_immo_togo" / "diagrams"
LOGO = ROOT / "mobile" / "assets" / "branding" / "immo_togo_logo.png"

NAVY = "0B3A6E"
EMERALD = "169B62"
LIGHT_BLUE = "EAF1FA"
LIGHT_GREEN = "E9F7EF"
GREY = "666666"
LIGHT_GREY = "F0F2F5"
WHITE = "FFFFFF"
BLACK = "111111"


def set_cell_shading(cell, fill):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = tc_pr.find(qn("w:shd"))
    if shd is None:
        shd = OxmlElement("w:shd")
        tc_pr.append(shd)
    shd.set(qn("w:fill"), fill)


def set_cell_width(cell, width_cm):
    tc_pr = cell._tc.get_or_add_tcPr()
    tc_w = tc_pr.find(qn("w:tcW"))
    if tc_w is None:
        tc_w = OxmlElement("w:tcW")
        tc_pr.append(tc_w)
    tc_w.set(qn("w:w"), str(int(Cm(width_cm).emu / 635)))
    tc_w.set(qn("w:type"), "dxa")


def set_table_borders(table, color="B7C2D0", size="4"):
    tbl_pr = table._tbl.tblPr
    borders = tbl_pr.find(qn("w:tblBorders"))
    if borders is None:
        borders = OxmlElement("w:tblBorders")
        tbl_pr.append(borders)
    for edge in ("top", "left", "bottom", "right", "insideH", "insideV"):
        tag = qn(f"w:{edge}")
        el = borders.find(tag)
        if el is None:
            el = OxmlElement(f"w:{edge}")
            borders.append(el)
        el.set(qn("w:val"), "single")
        el.set(qn("w:sz"), size)
        el.set(qn("w:color"), color)


def set_repeat_table_header(row):
    tr_pr = row._tr.get_or_add_trPr()
    tbl_header = OxmlElement("w:tblHeader")
    tbl_header.set(qn("w:val"), "true")
    tr_pr.append(tbl_header)


def prevent_row_split(row):
    tr_pr = row._tr.get_or_add_trPr()
    cant_split = OxmlElement("w:cantSplit")
    tr_pr.append(cant_split)


def keep_with_next(paragraph, value=True):
    paragraph.paragraph_format.keep_with_next = value


def add_page_field(paragraph):
    run = paragraph.add_run()
    fld_char1 = OxmlElement("w:fldChar")
    fld_char1.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText")
    instr.set(qn("xml:space"), "preserve")
    instr.text = " PAGE "
    fld_char2 = OxmlElement("w:fldChar")
    fld_char2.set(qn("w:fldCharType"), "end")
    run._r.extend([fld_char1, instr, fld_char2])


def add_toc_field(paragraph):
    run = paragraph.add_run()
    fld_begin = OxmlElement("w:fldChar")
    fld_begin.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText")
    instr.set(qn("xml:space"), "preserve")
    instr.text = ' TOC \\o "1-3" \\h \\z \\u '
    fld_sep = OxmlElement("w:fldChar")
    fld_sep.set(qn("w:fldCharType"), "separate")
    fld_end = OxmlElement("w:fldChar")
    fld_end.set(qn("w:fldCharType"), "end")
    run._r.extend([fld_begin, instr, fld_sep, fld_end])


def add_bottom_border(paragraph, color=NAVY, size="6"):
    p_pr = paragraph._p.get_or_add_pPr()
    p_bdr = p_pr.find(qn("w:pBdr"))
    if p_bdr is None:
        p_bdr = OxmlElement("w:pBdr")
        p_pr.append(p_bdr)
    bottom = OxmlElement("w:bottom")
    bottom.set(qn("w:val"), "single")
    bottom.set(qn("w:sz"), size)
    bottom.set(qn("w:space"), "2")
    bottom.set(qn("w:color"), color)
    p_bdr.append(bottom)


def add_text(doc, text, bold=False, italic=False, align=WD_ALIGN_PARAGRAPH.JUSTIFY, after=4):
    p = doc.add_paragraph()
    p.alignment = align
    p.paragraph_format.space_after = Pt(after)
    p.paragraph_format.line_spacing = 1.08
    r = p.add_run(text)
    r.bold = bold
    r.italic = italic
    return p


def add_bullets(doc, items, level=0):
    for item in items:
        p = doc.add_paragraph(style="List Bullet" if level == 0 else "List Bullet 2")
        p.paragraph_format.space_after = Pt(2)
        p.paragraph_format.line_spacing = 1.05
        p.add_run(item)


def add_numbered(doc, items):
    for item in items:
        p = doc.add_paragraph(style="List Number")
        p.paragraph_format.space_after = Pt(2)
        p.add_run(item)


def add_heading(doc, text, level=1):
    p = doc.add_paragraph(text, style=f"Heading {level}")
    keep_with_next(p)
    return p


def add_table(doc, headers, rows, widths=None, caption=None):
    if caption:
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_after = Pt(4)
        r = p.add_run(caption)
        r.bold = True
        r.font.size = Pt(9)
        keep_with_next(p)
    table = doc.add_table(rows=1, cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    set_table_borders(table)
    hdr = table.rows[0]
    set_repeat_table_header(hdr)
    prevent_row_split(hdr)
    for i, text in enumerate(headers):
        cell = hdr.cells[i]
        if widths:
            set_cell_width(cell, widths[i])
        set_cell_shading(cell, NAVY)
        cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_after = Pt(0)
        r = p.add_run(str(text))
        r.bold = True
        r.font.color.rgb = RGBColor(255, 255, 255)
        r.font.size = Pt(8.5)
    for ridx, row in enumerate(rows):
        tr = table.add_row()
        prevent_row_split(tr)
        for i, value in enumerate(row):
            cell = tr.cells[i]
            if widths:
                set_cell_width(cell, widths[i])
            if ridx % 2 == 0:
                set_cell_shading(cell, LIGHT_GREY)
            cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
            p = cell.paragraphs[0]
            p.paragraph_format.space_after = Pt(0)
            p.paragraph_format.line_spacing = 1.0
            r = p.add_run(str(value))
            r.font.size = Pt(8.3)
    doc.add_paragraph().paragraph_format.space_after = Pt(0)
    return table


def add_figure(doc, filename, caption, width=15.7):
    path = DIAG / filename
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = Pt(3)
    p.add_run().add_picture(str(path), width=Cm(width))
    cap = doc.add_paragraph()
    cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
    cap.paragraph_format.space_after = Pt(8)
    r = cap.add_run(caption)
    r.bold = True
    r.italic = True
    r.font.size = Pt(9)
    r.font.color.rgb = RGBColor.from_string(GREY)
    return p


def add_code(doc, code, caption=None):
    if caption:
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.add_run(caption).bold = True
        keep_with_next(p)
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    set_table_borders(table, "CCD4DE", "4")
    cell = table.cell(0, 0)
    set_cell_width(cell, 16.0)
    set_cell_shading(cell, "F7F9FB")
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    p.paragraph_format.line_spacing = 1.0
    r = p.add_run(code)
    r.font.name = "Courier New"
    r._element.rPr.rFonts.set(qn("w:eastAsia"), "Courier New")
    r.font.size = Pt(7.5)
    return table


def chapter_page(doc, number, title):
    p = doc.add_paragraph()
    p.paragraph_format.page_break_before = True
    p.paragraph_format.space_before = Pt(125)
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run(f"CHAPITRE {number} : {title.upper()}")
    r.bold = True
    r.font.name = "Times New Roman"
    r.font.size = Pt(18)
    r.font.color.rgb = RGBColor.from_string(NAVY)
    p.paragraph_format.space_after = Pt(18)
    line = doc.add_paragraph("―" * 26)
    line.alignment = WD_ALIGN_PARAGRAPH.CENTER
    line.runs[0].font.color.rgb = RGBColor(180, 180, 180)
    doc.add_page_break()


doc = Document()
section = doc.sections[0]
section.page_width = Cm(21.0)
section.page_height = Cm(29.7)
section.top_margin = Cm(2.0)
section.bottom_margin = Cm(2.0)
section.left_margin = Cm(2.5)
section.right_margin = Cm(2.0)
section.header_distance = Cm(0.8)
section.footer_distance = Cm(0.8)

# Styles
styles = doc.styles
normal = styles["Normal"]
normal.font.name = "Times New Roman"
normal._element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
normal.font.size = Pt(10.5)
normal.font.color.rgb = RGBColor.from_string(BLACK)
normal.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
normal.paragraph_format.space_after = Pt(4)
normal.paragraph_format.line_spacing = 1.08

for level, size in ((1, 13), (2, 11.5), (3, 10.5)):
    st = styles[f"Heading {level}"]
    st.font.name = "Times New Roman"
    st._element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
    st.font.size = Pt(size)
    st.font.bold = True
    st.font.color.rgb = RGBColor.from_string(NAVY)
    st.paragraph_format.space_before = Pt(8 if level == 1 else 6)
    st.paragraph_format.space_after = Pt(4)
    st.paragraph_format.keep_with_next = True

for style_name in ("List Bullet", "List Bullet 2", "List Number"):
    st = styles[style_name]
    st.font.name = "Times New Roman"
    st._element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
    st.font.size = Pt(10.5)

caption_style = styles.add_style("FigureCaption", WD_STYLE_TYPE.PARAGRAPH)
caption_style.font.name = "Times New Roman"
caption_style.font.size = Pt(9)
caption_style.font.bold = True
caption_style.font.italic = True
caption_style.font.color.rgb = RGBColor.from_string(GREY)

# Header/footer
header = section.header
hp = header.paragraphs[0]
hp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
hr = hp.add_run("IPNET — MÉMOIRE DE LICENCE — GÉNIE LOGICIEL — IMMO TOGO")
hr.italic = True
hr.font.name = "Times New Roman"
hr.font.size = Pt(7.5)
hr.font.color.rgb = RGBColor.from_string(GREY)
add_bottom_border(hp, NAVY, "5")

footer = section.footer
fp = footer.paragraphs[0]
fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
add_bottom_border(fp, NAVY, "5")
fr = fp.add_run("IPNET — MÉMOIRE DE LICENCE — GL — IMMO TOGO  •  ")
fr.italic = True
fr.font.name = "Times New Roman"
fr.font.size = Pt(7.5)
fr.font.color.rgb = RGBColor.from_string(GREY)
add_page_field(fp)

# Cover
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("RÉPUBLIQUE TOGOLAISE\nTravail – Liberté – Patrie")
r.bold = True
r.font.size = Pt(11)
r.font.color.rgb = RGBColor.from_string(NAVY)
p.paragraph_format.space_after = Pt(8)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("MINISTÈRE DE L’ENSEIGNEMENT SUPÉRIEUR\nET DE LA RECHERCHE")
r.bold = True
r.font.size = Pt(10)

if LOGO.exists():
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run().add_picture(str(LOGO), width=Cm(2.8))
    p.paragraph_format.space_after = Pt(2)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("INSTITUT POLYTECHNIQUE DES NOUVELLES TECHNOLOGIES\n(IPNET INSTITUTE OF TECHNOLOGY)")
r.bold = True
r.font.size = Pt(10.5)
r.font.color.rgb = RGBColor.from_string(NAVY)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.add_run("MÉMOIRE DE FIN DE FORMATION\nPour l’obtention de la Licence Professionnelle\nOption : Génie Logiciel").bold = True
p.paragraph_format.space_before = Pt(8)
p.paragraph_format.space_after = Pt(14)

title_box = doc.add_table(rows=1, cols=1)
title_box.alignment = WD_TABLE_ALIGNMENT.CENTER
title_box.autofit = False
cell = title_box.cell(0, 0)
set_cell_width(cell, 16.0)
set_cell_shading(cell, LIGHT_BLUE)
set_table_borders(title_box, NAVY, "12")
tp = cell.paragraphs[0]
tp.alignment = WD_ALIGN_PARAGRAPH.CENTER
tp.paragraph_format.space_before = Pt(10)
tp.paragraph_format.space_after = Pt(10)
tr = tp.add_run("CONCEPTION ET DÉVELOPPEMENT D’UNE PLATEFORME MOBILE ET WEB DE MISE EN RELATION DIRECTE ENTRE PROPRIÉTAIRES ET CHERCHEURS DE LOGEMENTS AU TOGO : CAS D’IMMO TOGO")
tr.bold = True
tr.font.size = Pt(16)
tr.font.color.rgb = RGBColor.from_string(NAVY)

add_text(doc, "Présenté et soutenu par : [Votre NOM et Prénoms]", bold=True, align=WD_ALIGN_PARAGRAPH.CENTER, after=6)
add_text(doc, "Promotion : 2025–2026", bold=True, align=WD_ALIGN_PARAGRAPH.CENTER, after=10)

jury = doc.add_table(rows=4, cols=2)
jury.alignment = WD_TABLE_ALIGNMENT.CENTER
jury.autofit = False
for row, (role, name) in zip(jury.rows, [
    ("Président du jury", "[À renseigner]"),
    ("Directeur de mémoire", "[À renseigner]"),
    ("Examinateur", "[À renseigner]"),
    ("Maître de stage", "[À renseigner]"),
]):
    prevent_row_split(row)
    for i, value in enumerate((role, name)):
        set_cell_width(row.cells[i], 7.5)
        p = row.cells[i].paragraphs[0]
        p.paragraph_format.space_after = Pt(0)
        p.add_run(value).bold = i == 0
set_table_borders(jury, "D2D8E0", "4")

# Front matter
doc.add_page_break()
add_heading(doc, "DÉDICACE", 1)
add_text(doc, "À ma famille, à mes enseignants et à toutes les personnes qui soutiennent la formation, l’innovation et l’entrepreneuriat numérique au Togo. Cette page peut être personnalisée avant la soutenance.", italic=True, align=WD_ALIGN_PARAGRAPH.CENTER)

doc.add_page_break()
add_heading(doc, "REMERCIEMENTS", 1)
add_text(doc, "La réalisation de ce mémoire est le résultat d’un apprentissage académique, d’un travail de conception et d’une démarche d’ingénierie logicielle appliquée à une problématique locale. Nous adressons nos remerciements à la direction et au corps enseignant de l’IPNET Institute of Technology pour l’encadrement pédagogique et les connaissances transmises.")
add_text(doc, "Nous remercions également les personnes ayant contribué, par leurs observations et leurs retours, à préciser les réalités de la recherche de logement au Togo : difficulté d’identifier les offres réellement disponibles, manque d’informations sur les commodités, coûts d’entrée parfois mal compris et multiplication des intermédiaires informels.")
add_text(doc, "Enfin, nous exprimons notre reconnaissance à nos proches pour leur soutien moral. Les noms des encadreurs, membres du jury et partenaires devront être complétés dans la version définitive.")

doc.add_page_break()
add_heading(doc, "AVANT-PROPOS", 1)
add_text(doc, "Ce mémoire s’inscrit dans le cadre de la formation en Génie Logiciel. Il présente la conception et la réalisation d’Immo Togo, une application mobile et web destinée à rapprocher directement les propriétaires de biens immobiliers et les personnes recherchant un logement. Le projet mobilise les compétences acquises en analyse des besoins, modélisation UML, développement mobile multiplateforme, conception d’API REST, sécurité applicative, bases de données relationnelles, stockage de médias et déploiement.")
add_text(doc, "Le document décrit le problème traité, les choix d’architecture, les modèles de données, les principaux parcours utilisateur, les mécanismes de sécurité et les conditions d’exploitation. Il ne présente pas Immo Togo comme un service de paiement : l’application facilite exclusivement la découverte des annonces et la prise de contact par appel téléphonique ou WhatsApp.")

doc.add_page_break()
add_heading(doc, "RÉSUMÉ", 1)
add_text(doc, "La recherche de logement au Togo repose encore largement sur le bouche-à-oreille, les affiches, les groupes de messagerie et des intermédiaires informels. Cette situation rend difficile la vérification de la disponibilité des biens, la comparaison des loyers, la compréhension des cautions et l’identification précise des commodités essentielles telles que l’eau, l’électricité ou les sanitaires. Immo Togo répond à ce besoin par une plateforme mobile et web de publication et de consultation d’annonces immobilières, sans paiement en ligne.")
add_text(doc, "Le visiteur peut consulter les nouveautés sans créer de compte, rechercher un logement selon le type de bien, la ville, le quartier, le budget, les commodités et le nombre maximal de mois de caution, puis localiser les offres proches de sa position. La fiche d’un bien présente une galerie de une à six photos, le prix mensuel, le total estimé d’entrée, les caractéristiques locales et les coordonnées du propriétaire. Celui-ci dispose d’un compte sécurisé lui permettant de publier, modifier, supprimer et changer le statut de ses annonces. La solution utilise Flutter pour les interfaces mobile et web, Spring Boot pour l’API REST sécurisée par JWT, PostgreSQL pour les données relationnelles et Cloudinary pour les images.")
add_text(doc, "Mots-clés : immobilier, Togo, Flutter, Spring Boot, PostgreSQL, Cloudinary, JWT, géolocalisation, UML, PlantUML.", bold=True)

add_heading(doc, "ABSTRACT", 1)
add_text(doc, "Housing searches in Togo still rely heavily on word of mouth, informal intermediaries and social messaging groups. This makes it difficult to verify availability, compare rent and deposits, and understand essential amenities. Immo Togo is a mobile and web platform that connects property owners directly with housing seekers. It does not process online payments; contact is made through phone calls or a prefilled WhatsApp message.")
add_text(doc, "Visitors can browse recent listings without an account, filter properties and discover nearby offers using device location. Owners authenticate to create and manage listings with one to six photos. The solution is based on Flutter, Spring Boot, PostgreSQL, Cloudinary and JWT security.")

doc.add_page_break()
add_heading(doc, "GLOSSAIRE ET SIGLES", 1)
add_table(doc, ["Sigle / terme", "Définition"], [
    ("API REST", "Interface HTTP exposant des ressources au moyen de méthodes standardisées."),
    ("BLoC / Riverpod", "Approches Flutter utilisées pour séparer l’état de l’interface et la logique métier."),
    ("Cloudinary", "Service externe de stockage, transformation et diffusion des photos."),
    ("DTO", "Objet de transfert servant à échanger des données sans exposer directement les entités JPA."),
    ("FCFA", "Franc de la Communauté Financière Africaine, monnaie d’affichage des loyers."),
    ("GPS", "Système de positionnement utilisé, avec autorisation, pour rechercher autour de soi."),
    ("JPA", "Spécification Java de persistance objet-relationnel."),
    ("JWT", "Jeton signé utilisé pour authentifier les requêtes protégées."),
    ("TdE", "Togolaise des Eaux."),
    ("CEET", "Compagnie Énergie Électrique du Togo."),
    ("UML", "Langage normalisé de modélisation des systèmes logiciels."),
], [4.2, 11.6], "Tableau 1 : Glossaire principal")

doc.add_page_break()
add_heading(doc, "TABLE DES MATIÈRES", 1)
toc_p = doc.add_paragraph()
add_toc_field(toc_p)
add_text(doc, "Remarque : la table des matières est un champ Word. Sélectionner « Mettre à jour toute la table » après toute modification importante.", italic=True, align=WD_ALIGN_PARAGRAPH.LEFT)

# Introduction
doc.add_page_break()
add_heading(doc, "INTRODUCTION GÉNÉRALE", 1)
add_heading(doc, "1. Contexte", 2)
add_text(doc, "Le logement constitue un besoin fondamental. Dans les centres urbains togolais, notamment à Lomé, la mobilité des étudiants, des jeunes actifs, des familles et des commerçants entretient une demande permanente de chambres, de chambres-salons, d’appartements, de maisons entières, de villas et de boutiques. Pourtant, l’information disponible reste dispersée. Une annonce peut circuler longtemps après la location du bien, omettre les frais d’entrée, ne pas préciser si l’eau ou l’électricité sont partagées, ou encore nécessiter plusieurs déplacements avant de découvrir les conditions réelles.")
add_text(doc, "L’usage croissant du smartphone offre l’opportunité de centraliser ces informations. Une application adaptée au contexte local doit cependant tenir compte de la qualité variable des connexions mobiles, du rôle central du téléphone et de WhatsApp, du paiement en espèces ou par accord direct, ainsi que de la nécessité d’expliquer les notions de caution et d’avance. Le projet Immo Togo adopte donc une approche légère, transparente et orientée vers le contact direct.")
add_heading(doc, "2. Problématique", 2)
add_text(doc, "Comment concevoir une plateforme fiable, simple et accessible permettant aux propriétaires togolais de publier leurs biens et aux chercheurs de logement de les comparer et de les localiser, tout en supprimant les intermédiaires informels et sans créer de mécanisme de paiement en ligne ?")
add_heading(doc, "3. Objectifs", 2)
add_bullets(doc, [
    "Centraliser des annonces structurées, illustrées et actualisées.",
    "Rendre visibles le loyer, le nombre de mois de caution et le total estimé d’entrée.",
    "Décrire les commodités locales : compteur électrique, source d’eau, sanitaires, cuisine, garage et autres équipements.",
    "Permettre une recherche multicritère et une recherche par proximité géographique.",
    "Offrir au propriétaire un tableau de bord simple pour gérer la disponibilité de ses biens.",
    "Sécuriser les opérations protégées sans imposer un compte au simple visiteur.",
    "Optimiser l’affichage des images pour les connexions 3G/4G faibles."
])
add_heading(doc, "4. Démarche et délimitation", 2)
add_text(doc, "La démarche suit un cycle itératif : collecte des besoins, modélisation UML, conception de l’API et du schéma relationnel, développement des interfaces, intégration des services externes, tests puis préparation du déploiement. Le périmètre fonctionnel couvre la consultation, la recherche, les favoris locaux, la géolocalisation, l’authentification propriétaire, la publication et la gestion des annonces. L’administration avancée, la vérification juridique des titres de propriété, la signature de bail et le paiement électronique sont placés hors périmètre ou en perspectives.")

chapter_page(doc, 1, "Présentation du cadre de formation et du projet")
add_heading(doc, "Introduction", 1)
add_text(doc, "Ce chapitre situe le travail dans son environnement académique et présente la finalité générale d’Immo Togo. Il établit le lien entre les compétences de Génie Logiciel et la réalisation d’un produit numérique répondant à un besoin local.")
add_heading(doc, "1.1. Présentation de l’IPNET", 1)
add_text(doc, "L’IPNET Institute of Technology est un établissement d’enseignement supérieur orienté vers les nouvelles technologies. La formation en Génie Logiciel vise notamment la maîtrise des méthodes d’analyse, de la programmation, des bases de données, des architectures distribuées, de la sécurité et de la conduite de projet. Le mémoire de fin de formation permet de mobiliser ces acquis dans une réalisation cohérente et documentée.")
add_heading(doc, "1.2. Origine du projet", 1)
add_text(doc, "L’idée d’Immo Togo part d’un constat simple : la recherche d’un logement disponible peut nécessiter de nombreux appels, déplacements et recommandations. Les plateformes généralistes ne décrivent pas toujours les spécificités locales. À l’inverse, les groupes de messagerie fournissent une information rapide mais peu structurée et difficile à filtrer. Le projet propose une base d’annonces normalisées dans laquelle le propriétaire reste l’interlocuteur direct.")
add_heading(doc, "1.3. Parties prenantes", 1)
add_table(doc, ["Partie prenante", "Attentes", "Responsabilités"], [
    ("Chercheur / visiteur", "Trouver rapidement une offre pertinente et disponible.", "Définir ses critères, vérifier les informations et contacter le propriétaire."),
    ("Propriétaire", "Publier et gérer ses biens sans dépendre d’un intermédiaire.", "Fournir des informations exactes, des photos licites et actualiser le statut."),
    ("Administrateur", "Maintenir un catalogue fiable et conforme.", "Modérer les contenus signalés et gérer les comptes si le module est activé."),
    ("Équipe technique", "Garantir disponibilité, sécurité et maintenabilité.", "Superviser l’API, la base de données, les médias et les versions clientes."),
], [3.2, 6.1, 6.5], "Tableau 2 : Parties prenantes d’Immo Togo")
add_heading(doc, "1.4. Vision du produit", 1)
add_text(doc, "Immo Togo doit devenir un point d’accès simple aux offres immobilières locales. La valeur du produit ne repose pas sur une transaction financière intégrée mais sur la qualité de l’information : photos récentes, localisation compréhensible, caractéristiques vérifiables, conditions d’entrée calculées et coordonnées directes. La confiance se construit aussi par la capacité du propriétaire à marquer immédiatement une annonce comme louée.")
add_heading(doc, "Conclusion", 1)
add_text(doc, "Le cadre de formation fournit les méthodes nécessaires à la réalisation du projet. Immo Togo constitue une application complète mobilisant conception, développement mobile et web, API sécurisée, stockage relationnel, gestion de médias et géolocalisation.")

chapter_page(doc, 2, "Étude préalable et choix techniques")
add_heading(doc, "Introduction", 1)
add_text(doc, "L’étude préalable transforme une idée générale en exigences mesurables. Elle examine les pratiques existantes, les contraintes du contexte, les règles de gestion et les choix techniques nécessaires.")
add_heading(doc, "2.1. Étude de l’existant", 1)
add_text(doc, "Les moyens courants sont le bouche-à-oreille, les pancartes, les démarcheurs, les groupes WhatsApp ou Facebook et les sites d’annonces généralistes. Le bouche-à-oreille est accessible mais limité à un réseau personnel. Les intermédiaires accélèrent parfois la recherche, mais peuvent facturer plusieurs visites sans garantir la disponibilité. Les groupes sociaux permettent une forte diffusion, mais les publications deviennent rapidement difficiles à retrouver et manquent d’un format homogène.")
add_heading(doc, "2.2. Critique de l’existant", 1)
add_bullets(doc, [
    "Informations financières incomplètes : loyer indiqué sans avance, caution ou frais de visite.",
    "Descriptions imprécises des compteurs, de l’eau, des sanitaires et de la cuisine.",
    "Annonces obsolètes continuant à générer des appels après la location.",
    "Absence de filtres combinés et de tri par proximité.",
    "Qualité et poids des photos inadaptés aux connexions mobiles faibles.",
    "Dépendance à un intermédiaire dont le rôle et les frais ne sont pas toujours transparents."
])
add_heading(doc, "2.3. Exigences fonctionnelles", 1)
add_table(doc, ["Code", "Exigence", "Priorité"], [
    ("F01", "Afficher les nouveautés par date de publication, sans compte.", "Haute"),
    ("F02", "Filtrer par type, ville, quartier, budget, commodités et caution maximale.", "Haute"),
    ("F03", "Rechercher les annonces dans un rayon autour de la position autorisée.", "Haute"),
    ("F04", "Afficher une fiche détaillée avec 1 à 6 photos et calcul du total d’entrée.", "Haute"),
    ("F05", "Déclencher un appel ou ouvrir WhatsApp avec un message prérempli.", "Haute"),
    ("F06", "Inscrire et authentifier un propriétaire.", "Haute"),
    ("F07", "Créer, modifier, supprimer et changer le statut d’une annonce.", "Haute"),
    ("F08", "Demander le nombre de chambres pour une chambre-salon.", "Moyenne"),
    ("F09", "Gérer des favoris localement.", "Moyenne"),
    ("F10", "Modérer des annonces via un rôle administrateur optionnel.", "Basse"),
], [1.5, 12.3, 2.0], "Tableau 3 : Exigences fonctionnelles")
add_heading(doc, "2.4. Exigences non fonctionnelles", 1)
add_table(doc, ["Domaine", "Exigence vérifiable"], [
    ("Performance", "Pagination des annonces, miniatures transformées et requêtes filtrées indexées."),
    ("Sécurité", "Mots de passe hachés, JWT signé, contrôle de propriété et validation des entrées."),
    ("Disponibilité", "Gestion explicite des erreurs réseau et possibilité de relancer une requête."),
    ("Accessibilité", "Contrastes lisibles, icônes accompagnées de libellés et zones tactiles suffisantes."),
    ("Compatibilité", "Application Android et interface web responsive partageant les mêmes contrats API."),
    ("Maintenabilité", "Séparation présentation/domaine/données et couches contrôleur/service/repository."),
    ("Confidentialité", "Collecte minimale des données et géolocalisation uniquement après consentement."),
], [4.0, 11.8], "Tableau 4 : Exigences non fonctionnelles")
add_heading(doc, "2.5. Règles de gestion", 1)
add_numbered(doc, [
    "Une annonce possède au minimum une photo et au maximum six photos.",
    "Le prix mensuel et le nombre de mois de caution sont strictement positifs ou nuls selon les règles de validation retenues.",
    "Le montant total d’entrée est calculé par : prix mensuel × nombre de mois de caution + frais éventuels.",
    "Une annonce louée ou masquée n’apparaît plus parmi les offres disponibles publiques.",
    "Seul le propriétaire de l’annonce, ou un administrateur autorisé, peut la modifier ou la supprimer.",
    "Le nombre de chambres est obligatoire pour le type Chambre-Salon et demeure borné par une valeur raisonnable.",
    "La position GPS ne peut être lue qu’après autorisation explicite de l’utilisateur.",
    "Aucun paiement de loyer, de caution ou de frais n’est traité par Immo Togo."
])
add_heading(doc, "2.6. Architecture retenue", 1)
add_text(doc, "La solution adopte une architecture client-serveur. Les applications Flutter consomment une API REST Spring Boot. La logique de validation et d’autorisation est centralisée dans le backend. PostgreSQL stocke les comptes, annonces, caractéristiques et références de médias. Cloudinary reçoit les fichiers image et renvoie des URL sécurisées et transformables. Cette séparation permet de faire évoluer le mobile et le web sans dupliquer les règles métier.")
add_figure(doc, "ImmoTogo_Architecture_Composants.png", "Figure 1 : Architecture générale des composants Immo Togo", 15.8)
add_heading(doc, "2.7. Choix technologiques", 1)
add_table(doc, ["Technologie", "Rôle", "Justification"], [
    ("Flutter / Dart", "Applications mobile et web", "Base de code partagée, widgets réutilisables et interface adaptée au mobile-first."),
    ("Riverpod", "Gestion d’état", "Dépendances testables et séparation claire entre l’état et les pages."),
    ("Spring Boot / Java", "API REST", "Écosystème mature, validation, sécurité et accès JPA."),
    ("PostgreSQL", "Base relationnelle", "Contraintes, transactions, index et filtres géographiques calculables."),
    ("Cloudinary", "Photos", "Téléversement, CDN, transformations et optimisation des images."),
    ("JWT", "Authentification", "Jeton stateless adapté aux clients mobile et web."),
    ("PlantUML", "Modélisation", "Diagrammes versionnables sous forme de texte."),
], [3.0, 4.2, 8.6], "Tableau 5 : Choix techniques")
add_heading(doc, "2.8. Planification", 1)
add_table(doc, ["Itération", "Objectif", "Livrable"], [
    ("1", "Cadrage et schéma de données", "Backlog, règles, migrations PostgreSQL"),
    ("2", "Catalogue public", "Nouveautés, recherche, détail et filtres"),
    ("3", "Sécurité propriétaire", "Inscription, connexion, JWT et profil"),
    ("4", "Publication", "Formulaire multi-étapes, photos et localisation"),
    ("5", "Gestion et contact", "Tableau de bord, statuts, appel et WhatsApp"),
    ("6", "Qualité et déploiement", "Tests, documentation et builds"),
], [2.0, 6.0, 7.8], "Tableau 6 : Découpage itératif")
add_heading(doc, "Conclusion", 1)
add_text(doc, "L’étude préalable établit un périmètre cohérent : une plateforme d’information et de contact, transparente sur les coûts et adaptée aux usages locaux. Les choix retenus favorisent une architecture maintenable et un fonctionnement commun au mobile et au web.")

chapter_page(doc, 3, "Analyse et conception")
add_heading(doc, "Introduction", 1)
add_text(doc, "La modélisation formalise les interactions et les responsabilités avant l’implémentation. Les diagrammes de ce chapitre sont générés à partir de sources PlantUML afin de rester modifiables, reproductibles et cohérents avec le code.")
add_heading(doc, "3.1. Diagramme de contexte", 1)
add_text(doc, "Le système se situe entre trois acteurs humains et plusieurs services techniques. Le chercheur consulte le catalogue et déclenche la prise de contact. Le propriétaire alimente et maintient ses annonces. L’administrateur, lorsqu’il est activé, intervient sur la modération. Les services externes restent limités à la base de données, au stockage d’images, au GPS de l’appareil et aux applications de communication.")
add_figure(doc, "ImmoTogo_Contexte_Systeme.png", "Figure 2 : Diagramme de contexte système", 15.8)
add_heading(doc, "3.2. Cas d’utilisation", 1)
add_text(doc, "La consultation des nouveautés et la recherche sont publiques. L’authentification est requise dès qu’une opération modifie le catalogue. Le contact direct ne crée aucune transaction dans la base : l’application délègue l’appel et WhatsApp aux applications installées sur l’appareil.")
add_figure(doc, "ImmoTogo_Cas_Utilisation.png", "Figure 3 : Diagramme des cas d’utilisation", 8.3)
add_heading(doc, "3.3. Organisation des packages", 1)
add_text(doc, "Le frontend Flutter est organisé autour d’un noyau transversal et de fonctionnalités. Chaque fonctionnalité regroupe présentation, état, domaine et accès aux données. Le backend Spring Boot sépare les contrôleurs REST, les services métier, les DTO, les entités JPA, les repositories, la sécurité et les configurations d’infrastructure.")
add_figure(doc, "ImmoTogo_Packages.png", "Figure 4 : Diagramme de packages", 15.7)
add_heading(doc, "3.4. Parcours de publication", 1)
add_text(doc, "Le formulaire de publication se déroule en étapes pour limiter la charge cognitive. Il commence par le type de bien et la localisation, poursuit avec les conditions financières, les commodités et les photos, puis demande une confirmation. Si le type Chambre-Salon est sélectionné, le nombre de chambres devient obligatoire. Les images sont contrôlées avant envoi et les coordonnées GPS restent facultatives lorsque l’utilisateur refuse la permission.")
add_figure(doc, "ImmoTogo_Activite_Publication.png", "Figure 5 : Diagramme d’activité — publication d’une annonce", 5.5)
add_heading(doc, "3.5. Séquence de publication", 1)
add_text(doc, "Le client envoie les médias au service dédié, reçoit leurs URL puis soumet le DTO de création. Le backend valide le jeton, contrôle les règles métier, rattache l’annonce au propriétaire authentifié et persiste l’ensemble dans une transaction. Une erreur de média ou de validation est renvoyée sous une forme exploitable par l’interface.")
add_figure(doc, "ImmoTogo_Sequence_Publication.png", "Figure 6 : Diagramme de séquence — publication", 14.3)
add_heading(doc, "3.6. Séquence de recherche par proximité", 1)
add_text(doc, "Après consentement, Flutter récupère latitude et longitude. Le filtre inclut un rayon en kilomètres. Le backend réduit d’abord l’espace de recherche au moyen d’une boîte englobante, puis calcule la distance avec une formule géodésique. Cette approche évite de transférer tout le catalogue au terminal et permet un tri du plus proche au plus éloigné.")
add_figure(doc, "ImmoTogo_Sequence_Recherche_Proximite.png", "Figure 7 : Diagramme de séquence — recherche autour de soi", 14.8)
add_heading(doc, "3.7. Modèle de classes", 1)
add_text(doc, "Le modèle applicatif fait apparaître les pages Flutter, les objets de domaine et les repositories clients, ainsi que les couches REST, service, sécurité et persistance du backend. Le contrat JSON constitue la frontière entre les deux applications.")
add_figure(doc, "ImmoTogo_Classes_Applicatives.png", "Figure 8 : Diagramme de classes applicatives Flutter et Spring Boot", 15.5)
add_heading(doc, "3.8. Modèle de données", 1)
add_figure(doc, "ImmoTogo_Modele_Donnees.png", "Figure 9 : Modèle relationnel principal", 10.5)
add_table(doc, ["Entité", "Responsabilité", "Contraintes majeures"], [
    ("owner", "Compte du propriétaire", "Téléphone unique, mot de passe haché, rôle et statut"),
    ("listing", "Informations générales, financières et géographiques", "Prix positif, statut contrôlé, propriétaire obligatoire"),
    ("listing_photo", "URL et ordre des images", "1 à 6 éléments par annonce"),
    ("listing_amenity", "Équipements optionnels", "Valeurs normalisées ou booléennes"),
    ("refresh_token", "Renouvellement sécurisé de session", "Expiration et révocation"),
], [3.2, 7.0, 5.6], "Tableau 7 : Entités persistantes")
add_heading(doc, "Conclusion", 1)
add_text(doc, "L’analyse clarifie les limites du système, le partage des responsabilités et les flux sensibles. Les modèles PlantUML servent à la fois de documentation et de support de communication entre les développeurs et les parties prenantes.")

chapter_page(doc, 4, "Réalisation de la solution")
add_heading(doc, "Introduction", 1)
add_text(doc, "La réalisation concrétise les modèles précédents. Cette partie décrit le backend, la base PostgreSQL, l’intégration Cloudinary, le frontend Flutter, la géolocalisation et les mécanismes de sécurité.")
add_heading(doc, "4.1. Backend Spring Boot", 1)
add_text(doc, "L’API expose des ressources publiques pour le catalogue et des ressources protégées pour le propriétaire. Les contrôleurs restent minces : ils valident la forme de la requête, délèguent au service et transforment la réponse en DTO. Les services appliquent les règles de gestion et ouvrent les transactions. Les repositories JPA assurent la lecture et l’écriture dans PostgreSQL.")
add_table(doc, ["Méthode", "Route", "Accès", "Usage"], [
    ("POST", "/api/auth/register", "Public", "Créer un compte propriétaire"),
    ("POST", "/api/auth/login", "Public", "Obtenir les jetons"),
    ("GET", "/api/listings", "Public", "Rechercher et filtrer"),
    ("GET", "/api/listings/{id}", "Public", "Consulter une fiche"),
    ("GET", "/api/listings/nearby", "Public", "Chercher par rayon"),
    ("POST", "/api/owner/listings", "JWT", "Publier une annonce"),
    ("PUT", "/api/owner/listings/{id}", "JWT + propriété", "Modifier"),
    ("PATCH", "/api/owner/listings/{id}/status", "JWT + propriété", "Changer le statut"),
    ("DELETE", "/api/owner/listings/{id}", "JWT + propriété", "Supprimer"),
    ("POST", "/api/media/images", "JWT", "Téléverser une photo"),
], [1.6, 6.2, 3.0, 5.0], "Tableau 8 : Principaux endpoints REST")
add_heading(doc, "4.2. Validation et calcul financier", 1)
add_text(doc, "Le montant d’entrée est un résultat métier et non un montant à payer dans l’application. Il doit être calculé de manière identique au backend et affiché par le frontend. Le serveur demeure la référence afin d’éviter qu’un client ancien ou modifié n’enregistre une valeur incohérente.")
add_code(doc, "public long totalEntree(long prixMensuel, int mois, Long frais) {\n    long fraisEffectifs = frais == null ? 0L : frais;\n    return Math.addExact(Math.multiplyExact(prixMensuel, mois), fraisEffectifs);\n}", "Extrait 1 : Calcul défensif du total d’entrée")
add_heading(doc, "4.3. Schéma PostgreSQL et index", 1)
add_text(doc, "Les migrations créent les types contrôlés, les tables, les clés étrangères et les index utilisés par les filtres. Un index composite sur le statut, la date de publication et la ville accélère le flux Nouveautés. Les colonnes latitude et longitude sont indexées pour réduire les candidats lors d’une recherche par proximité.")
add_code(doc, "CREATE INDEX idx_listing_public_feed\n    ON listings (status, published_at DESC, city);\n\nALTER TABLE listings ADD CONSTRAINT ck_listing_photos_note\n    CHECK (monthly_price > 0 AND deposit_months >= 0);", "Extrait 2 : Index et contraintes PostgreSQL")
add_heading(doc, "4.4. Sécurité JWT", 1)
add_text(doc, "Lors de la connexion, le backend vérifie le mot de passe haché et produit un jeton d’accès à durée courte. Le filtre JWT extrait le jeton de l’en-tête Authorization, contrôle la signature et installe l’identité dans le contexte Spring Security. Les services vérifient ensuite que l’identifiant de propriétaire de la ressource correspond à l’identité authentifiée. La simple possession d’un identifiant d’annonce ne suffit donc pas à la modifier.")
add_bullets(doc, [
    "Secret JWT long, aléatoire et fourni par variable d’environnement.",
    "Aucun secret PostgreSQL ou Cloudinary commité dans le dépôt.",
    "Mots de passe hachés avec un algorithme adaptatif.",
    "Validation des types MIME, tailles et nombres de photos.",
    "Limitation CORS aux origines web autorisées en production.",
    "Messages d’erreur sans trace technique ni secret."
])
add_heading(doc, "4.5. Intégration Cloudinary", 1)
add_text(doc, "Le client sélectionne une photo depuis la galerie ou l’appareil photo. Le backend vérifie le fichier, l’envoie dans un dossier logique Immo Togo et conserve l’URL sécurisée ainsi que l’identifiant public. L’affichage utilise des variantes redimensionnées pour les cartes et une image plus détaillée pour la galerie. Cette stratégie réduit le volume transféré en connexion lente.")
add_heading(doc, "4.6. Frontend Flutter", 1)
add_text(doc, "L’application présente quatre destinations principales : Nouveautés, Recherche, Favoris et Profil. Nouveautés est un flux chronologique sans barre de recherche, automatiquement rechargé lorsqu’une annonce devient disponible. Recherche concentre les filtres et la fonctionnalité Autour de moi. La fiche détaille les conditions d’entrée et maintient visibles les actions Appeler et WhatsApp.")
add_table(doc, ["Couche Flutter", "Éléments", "Rôle"], [
    ("Présentation", "Pages, cartes, badges, formulaires", "Afficher l’état et recueillir les actions"),
    ("État", "Providers / Notifiers", "Chargement, pagination, erreurs et soumission"),
    ("Domaine", "Listing, Filters, Owner", "Modèles indépendants de l’interface"),
    ("Données", "Repositories, Dio, stockage local", "Appels REST, sérialisation et favoris"),
    ("Core", "Thème, configuration, utilitaires", "Comportements transversaux"),
], [3.2, 5.4, 7.2], "Tableau 9 : Organisation du frontend Flutter")
add_heading(doc, "4.7. Géolocalisation", 1)
add_text(doc, "L’application vérifie d’abord si le service de localisation est actif, puis demande la permission. Un refus simple permet de continuer avec la recherche classique. Un refus permanent affiche une explication et propose l’ouverture des paramètres, sans bloquer l’application. Les coordonnées sont utilisées pour la requête courante ; leur conservation permanente n’est pas nécessaire pour le visiteur.")
add_code(doc, "final permission = await Geolocator.checkPermission();\nif (permission == LocationPermission.denied) {\n  await Geolocator.requestPermission();\n}\nfinal position = await Geolocator.getCurrentPosition();\nawait ref.read(searchProvider.notifier).nearby(\n  position.latitude, position.longitude, radiusKm,\n);", "Extrait 3 : Principe de recherche autour de soi")
add_heading(doc, "4.8. Contact direct", 1)
add_text(doc, "Le bouton Appeler construit une URI tel: à partir du numéro normalisé. Le bouton WhatsApp encode un message contenant le titre, le quartier et le prix. Le système vérifie que l’URI peut être ouverte avant de la déléguer à l’application correspondante. Aucune conversation ni donnée de paiement n’est stockée par Immo Togo.")
add_code(doc, "Bonjour, je vous contacte depuis l’application concernant votre offre\n« [Titre de l’annonce] » à [Quartier], proposée à [Prix] FCFA.", "Extrait 4 : Modèle du message WhatsApp")
add_heading(doc, "4.9. Tests", 1)
add_table(doc, ["Niveau", "Objet", "Exemples"], [
    ("Unitaire", "Règles isolées", "Total d’entrée, validation du nombre de chambres, mapping DTO"),
    ("Repository", "Requêtes PostgreSQL", "Filtres combinés, pagination, statut disponible"),
    ("API", "Contrats HTTP", "Authentification, contrôle de propriété, erreurs 400/401/403/404"),
    ("Widget", "Composants Flutter", "Carte annonce, état vide, formulaire conditionnel"),
    ("Intégration", "Parcours complet", "Publication avec photos puis affichage dans Nouveautés"),
    ("Terrain", "Appareil réel", "GPS, caméra, appel et ouverture WhatsApp sur Pixel 7"),
], [2.5, 5.0, 8.3], "Tableau 10 : Stratégie de tests")
add_heading(doc, "Conclusion", 1)
add_text(doc, "La réalisation associe une API centralisant les règles, une base relationnelle contrainte, un service média spécialisé et une interface Flutter modulaire. Les fonctionnalités de localisation et de photos sont intégrées au même flux métier que la publication et la recherche.")

chapter_page(doc, 5, "Déploiement, configuration et exploitation")
add_heading(doc, "Introduction", 1)
add_text(doc, "Le déploiement doit reproduire un environnement sûr sans inscrire les secrets dans le code. Les procédures suivantes distinguent le poste de développement et l’environnement de production.")
add_heading(doc, "5.1. Prérequis", 1)
add_bullets(doc, [
    "Java compatible avec la version Spring Boot du projet et Maven Wrapper.",
    "PostgreSQL avec une base immo_togo et un utilisateur dédié.",
    "Flutter SDK, Android SDK et Chrome pour le client web.",
    "Compte Cloudinary et variables cloud name, API key et API secret.",
    "Secret JWT d’au moins 256 bits et URL publique de l’API."
])
add_heading(doc, "5.2. Variables d’environnement", 1)
add_table(doc, ["Variable", "Description", "Secret"], [
    ("DB_URL", "URL JDBC PostgreSQL", "Non, mais spécifique à l’environnement"),
    ("DB_USERNAME", "Utilisateur de la base", "Oui"),
    ("DB_PASSWORD", "Mot de passe PostgreSQL", "Oui"),
    ("JWT_SECRET", "Clé de signature des jetons", "Oui, critique"),
    ("CLOUDINARY_CLOUD_NAME", "Nom du compte Cloudinary", "Non"),
    ("CLOUDINARY_API_KEY", "Clé d’API", "Oui"),
    ("CLOUDINARY_API_SECRET", "Secret d’API", "Oui, critique"),
    ("API_BASE_URL", "Adresse consommée par Flutter", "Non"),
], [4.6, 7.3, 3.9], "Tableau 11 : Configuration externe")
add_text(doc, "Dans le document et le dépôt, les valeurs sensibles doivent rester masquées. Si un secret a été partagé dans une capture, un historique ou un message, il convient de le révoquer et d’en générer un nouveau avant le déploiement.")
add_heading(doc, "5.3. Déploiement du backend", 1)
add_numbered(doc, [
    "Créer la base PostgreSQL et l’utilisateur applicatif avec des privilèges limités.",
    "Définir les variables d’environnement PostgreSQL, Cloudinary et JWT.",
    "Exécuter les migrations et vérifier l’intégrité du schéma.",
    "Construire le fichier JAR avec les tests activés.",
    "Démarrer le service derrière HTTPS et un reverse proxy.",
    "Contrôler l’endpoint de santé et effectuer un test d’inscription, publication et recherche."
])
add_heading(doc, "5.4. Déploiement Flutter Web", 1)
add_text(doc, "Le build web reçoit l’URL HTTPS de l’API. Les origines autorisées doivent être déclarées côté backend. Les fichiers générés sont servis par un hébergeur statique ou un serveur web configuré pour rediriger les routes clientes vers index.html. Les photos restent distribuées par Cloudinary.")
add_heading(doc, "5.5. Installation Android", 1)
add_text(doc, "Pour un test local sur un Pixel 7, le débogage USB doit être activé et l’appareil autorisé. L’API locale doit écouter sur l’interface réseau du PC et le pare-feu doit autoriser le port choisi. Le mobile et le PC doivent partager le même réseau. Pour la production, l’application utilise une URL HTTPS publique et un paquet signé.")
add_heading(doc, "5.6. Architecture de déploiement", 1)
add_figure(doc, "ImmoTogo_Deploiement.png", "Figure 10 : Diagramme de déploiement", 14.5)
add_heading(doc, "5.7. Exploitation et sauvegarde", 1)
add_bullets(doc, [
    "Journaliser les erreurs fonctionnelles et techniques sans enregistrer les mots de passe ou jetons.",
    "Surveiller le temps de réponse, le taux d’erreur, l’espace PostgreSQL et les échecs d’upload.",
    "Sauvegarder quotidiennement PostgreSQL et tester régulièrement une restauration.",
    "Conserver les migrations versionnées et documenter chaque changement de schéma.",
    "Supprimer dans Cloudinary les médias orphelins après vérification transactionnelle.",
    "Renouveler périodiquement les secrets et immédiatement en cas d’exposition."
])
add_heading(doc, "5.8. Critères de mise en production", 1)
add_table(doc, ["Contrôle", "Critère d’acceptation"], [
    ("Catalogue", "Pagination, filtres, nouveauté et détail fonctionnent sur mobile et web."),
    ("Propriétaire", "Inscription, connexion, création, modification, statut et suppression validés."),
    ("Photos", "1 à 6 images uploadées, affichées et optimisées."),
    ("Localisation", "Permissions, rayon et états de refus testés sur appareil réel."),
    ("Sécurité", "Secrets externes, HTTPS, JWT et autorisations vérifiés."),
    ("Données", "Migration exécutée et sauvegarde/restauration testées."),
], [4.0, 11.8], "Tableau 12 : Liste de contrôle avant lancement")
add_heading(doc, "Conclusion", 1)
add_text(doc, "La mise en production exige autant de rigueur que le développement. La séparation de la configuration, la vérification des secrets, la sauvegarde et les tests de bout en bout réduisent fortement le risque opérationnel.")

chapter_page(doc, 6, "Guide d’utilisation")
add_heading(doc, "Introduction", 1)
add_text(doc, "Ce chapitre présente les parcours fonctionnels des utilisateurs. Les libellés correspondent à l’interface mobile et à sa version web responsive.")
add_heading(doc, "6.1. Parcours du visiteur", 1)
add_heading(doc, "6.1.1. Consulter les nouveautés", 2)
add_text(doc, "Au lancement, l’onglet Nouveautés affiche les offres disponibles les plus récentes. Il ne contient pas de barre de recherche. Un geste d’actualisation sur mobile, ou le bouton équivalent sur le web, recharge la première page. Chaque carte présente la photo principale, le type de bien, le quartier, le prix mensuel et quelques badges essentiels.")
add_heading(doc, "6.1.2. Rechercher et filtrer", 2)
add_text(doc, "L’onglet Recherche permet de saisir ou sélectionner la ville, le quartier, le type de logement et le budget maximal. Les filtres avancés portent sur l’électricité, l’eau, les sanitaires, le garage et le nombre maximal de mois de caution. Pour Chambre-Salon, le nombre de chambres peut être précisé afin de distinguer une, deux ou trois chambres-salons.")
add_heading(doc, "6.1.3. Trouver autour de moi", 2)
add_numbered(doc, [
    "Ouvrir Recherche puis activer Autour de moi.",
    "Autoriser l’accès à la position lorsque le système le demande.",
    "Choisir un rayon de recherche adapté.",
    "Consulter la liste triée par proximité et ouvrir la carte ou la fiche souhaitée.",
    "En cas de refus, poursuivre avec les critères de ville et de quartier."
])
add_heading(doc, "6.1.4. Lire une fiche et contacter", 2)
add_text(doc, "La fiche détaille la galerie, le statut, la localisation, les conditions d’entrée, les commodités et la description. La section financière sépare le loyer mensuel, le nombre de mois d’avance ou de caution, les frais éventuels et le total estimé. Appeler ouvre le composeur téléphonique ; WhatsApp ouvre un message prérempli que l’utilisateur peut modifier avant envoi.")
add_heading(doc, "6.1.5. Gérer les favoris", 2)
add_text(doc, "L’icône cœur ajoute ou retire une annonce des favoris enregistrés localement. Si l’annonce devient louée ou masquée, l’utilisateur est informé lors de la prochaine synchronisation et ne peut plus la considérer comme disponible.")
add_heading(doc, "6.2. Parcours du propriétaire", 1)
add_heading(doc, "6.2.1. Créer un compte", 2)
add_text(doc, "Le propriétaire renseigne son nom, son numéro de téléphone et un mot de passe conforme aux règles affichées. Après authentification, le profil et le tableau de bord sont accessibles. Les erreurs de connexion restent volontairement génériques afin de ne pas confirmer l’existence d’un compte.")
add_heading(doc, "6.2.2. Publier une annonce", 2)
add_numbered(doc, [
    "Choisir le type de bien et saisir la ville, le quartier et un repère proche.",
    "Si nécessaire, enregistrer la position GPS du bien avec l’accord de l’utilisateur.",
    "Saisir le loyer mensuel, le nombre de mois de caution ou d’avance et les frais éventuels.",
    "Décrire l’électricité, l’eau, les sanitaires, la cuisine et les équipements.",
    "Pour Chambre-Salon, indiquer obligatoirement le nombre de chambres.",
    "Sélectionner entre une et six photos, vérifier leur ordre puis confirmer.",
    "Relire le récapitulatif et publier. L’annonce apparaît ensuite dans Nouveautés."
])
add_heading(doc, "6.2.3. Gérer les annonces", 2)
add_text(doc, "Le tableau de bord affiche les annonces du propriétaire, leur statut et leur date. Le commutateur Disponible/Loué permet de stopper rapidement les appels. Modifier rouvre le formulaire avec les valeurs existantes. Supprimer demande une confirmation et retire l’annonce du catalogue public.")
add_heading(doc, "6.3. Parcours administrateur optionnel", 1)
add_text(doc, "L’administrateur peut rechercher une annonce signalée, la masquer, consulter l’historique minimal de modération et suspendre un compte selon la politique de la plateforme. Ce rôle ne doit pas pouvoir lire les mots de passe ni usurper silencieusement le compte d’un propriétaire.")
add_heading(doc, "6.4. Gestion des erreurs usuelles", 1)
add_table(doc, ["Situation", "Réponse de l’application"], [
    ("Pas de connexion", "Afficher un état hors ligne et proposer Réessayer sans perdre les champs saisis."),
    ("Permission GPS refusée", "Expliquer l’utilité et conserver la recherche manuelle."),
    ("Photo trop volumineuse", "Compresser ou demander une autre photo avec une limite claire."),
    ("Jeton expiré", "Renouveler la session ou rediriger vers la connexion sans publier deux fois."),
    ("Annonce déjà louée", "Afficher le nouveau statut et désactiver les actions de contact."),
    ("WhatsApp absent", "Proposer l’appel ou la copie du numéro."),
], [5.0, 10.8], "Tableau 13 : Traitement des incidents côté utilisateur")
add_heading(doc, "Conclusion", 1)
add_text(doc, "Les parcours privilégient des actions courtes et explicites. Le visiteur obtient rapidement une information complète ; le propriétaire maîtrise l’actualisation de son catalogue ; l’administration reste limitée à la qualité et à la conformité du service.")

# General conclusion
doc.add_page_break()
add_heading(doc, "CONCLUSION GÉNÉRALE ET PERSPECTIVES", 1)
add_text(doc, "Ce mémoire a présenté la conception et la réalisation d’Immo Togo, une application mobile et web consacrée à la mise en relation directe entre propriétaires et chercheurs de logements. Le projet répond à plusieurs difficultés observées sur le marché local : dispersion des annonces, manque de précision sur les commodités, incompréhension des coûts d’entrée, offres obsolètes et dépendance aux intermédiaires informels.")
add_text(doc, "La solution structure chaque annonce autour d’informations générales, financières, géographiques et techniques. Elle rend le calcul d’entrée immédiatement lisible, accepte une à six photos, prend en compte les spécificités comme le Cashpower, la TdE, le forage ou les sanitaires partagés, et permet d’indiquer le nombre de chambres d’une chambre-salon. Le flux Nouveautés reflète les publications récentes tandis que la Recherche concentre les filtres et la découverte autour de la position de l’utilisateur.")
add_text(doc, "Sur le plan technique, Flutter assure une expérience cohérente sur mobile et web. Spring Boot centralise les règles métier et la sécurité JWT. PostgreSQL apporte l’intégrité relationnelle et les performances de recherche. Cloudinary prend en charge les images et leurs transformations. PlantUML rend la conception versionnable. L’absence volontaire de paiement en ligne maintient le produit dans son rôle : informer et faciliter le contact direct.")
add_heading(doc, "Perspectives", 2)
add_bullets(doc, [
    "Vérification progressive des propriétaires et signalement communautaire encadré.",
    "Notifications push lors de la publication d’une offre correspondant à des critères enregistrés.",
    "Carte interactive et recherche par zone dessinée, dans le respect du consentement géographique.",
    "Mode hors ligne limité avec cache des dernières annonces consultées.",
    "Tableau de bord statistique sur les vues et contacts, sans traçage intrusif.",
    "Internationalisation et extension à d’autres villes ou pays de la sous-région.",
    "Audit de sécurité, tests de charge et observabilité renforcée avant montée en audience."
])
add_text(doc, "Immo Togo constitue ainsi une base fonctionnelle, réaliste et extensible. Sa réussite dépendra autant de la qualité logicielle que de la fraîcheur des annonces, de la responsabilisation des propriétaires et de la confiance instaurée auprès des utilisateurs.")

doc.add_page_break()
add_heading(doc, "BIBLIOGRAPHIE ET WEBOGRAPHIE", 1)
add_heading(doc, "Bibliographie", 2)
add_numbered(doc, [
    "GAMMA, Erich et al. Design Patterns: Elements of Reusable Object-Oriented Software. Addison-Wesley, 1994.",
    "FOWLER, Martin. Patterns of Enterprise Application Architecture. Addison-Wesley, 2002.",
    "SOMMERVILLE, Ian. Software Engineering. Pearson.",
    "EVANS, Eric. Domain-Driven Design. Addison-Wesley, 2003.",
])
add_heading(doc, "Webographie", 2)
add_numbered(doc, [
    "Flutter, Documentation officielle : https://docs.flutter.dev/",
    "Dart, Documentation officielle : https://dart.dev/guides",
    "Spring Boot, Documentation officielle : https://docs.spring.io/spring-boot/",
    "Spring Security, Documentation officielle : https://docs.spring.io/spring-security/",
    "PostgreSQL, Documentation officielle : https://www.postgresql.org/docs/",
    "Cloudinary, Documentation développeur : https://cloudinary.com/documentation",
    "PlantUML, Guide officiel : https://plantuml.com/",
    "OWASP, API Security Top 10 : https://owasp.org/www-project-api-security/",
    "Geolocator for Flutter, documentation du package : https://pub.dev/packages/geolocator",
    "RFC 7519 — JSON Web Token : https://www.rfc-editor.org/rfc/rfc7519",
])
add_text(doc, "Les liens doivent être vérifiés et les dates de consultation ajoutées conformément aux règles bibliographiques de l’établissement avant le dépôt final.", italic=True)

doc.add_page_break()
add_heading(doc, "ANNEXE A — CATALOGUE DES DIAGRAMMES PLANTUML", 1)
add_text(doc, "Les diagrammes intégrés au mémoire ont été rendus à partir du fichier source « Diagrammes_Immo_Togo_PlantUML.puml ». Le catalogue comprend les cas d’utilisation, le contexte système, les packages, les activités, les séquences, les classes, le modèle de données, les composants, le déploiement et le cycle de vie d’une annonce. Le maintien du texte PlantUML avec le code source permet de régénérer les figures après toute évolution.")
add_heading(doc, "Annexe A.1. Exemple de source PlantUML", 2)
add_code(doc, "@startuml\nactor Chercheur\nactor Propriétaire\nrectangle \"Immo Togo\" {\n  usecase \"Rechercher un logement\" as Search\n  usecase \"Publier une annonce\" as Publish\n}\nChercheur --> Search\nPropriétaire --> Publish\n@enduml")

doc.add_page_break()
add_heading(doc, "ANNEXE B — MATRICE DE TRAÇABILITÉ", 1)
add_table(doc, ["Besoin", "Conception", "Composant", "Test attendu"], [
    ("Nouveautés actualisées", "Cas d’utilisation UCNews", "PublicListingController + HomePage", "Nouvelle annonce visible en tête"),
    ("Recherche multicritère", "ListingFilters", "Specifications JPA + SearchPage", "Combinaison type/ville/prix/caution"),
    ("Maisons alentour", "Séquence proximité", "Endpoint nearby + Geolocator", "Résultats dans le rayon"),
    ("Photos 1 à 6", "Activité publication", "MediaService + ImagePicker", "Rejet de 0 ou plus de 6"),
    ("Contact direct", "Séquence contact", "url_launcher", "Ouverture téléphone/WhatsApp"),
    ("Gestion propriétaire", "Cas d’utilisation Owner", "JWT + OwnerDashboardPage", "Contrôle de propriété"),
    ("Nombre de chambres", "Règle conditionnelle", "DTO + formulaire", "Obligatoire pour Chambre-Salon"),
], [3.4, 4.0, 5.2, 3.2], "Tableau 14 : Traçabilité besoins–réalisation–tests")

# Document properties and update fields
core = doc.core_properties
core.title = "Mémoire de Licence — Immo Togo"
core.subject = "Conception et développement d’une plateforme immobilière mobile et web au Togo"
core.author = "[Votre NOM et Prénoms]"
core.keywords = "Immo Togo, Flutter, Spring Boot, PostgreSQL, Cloudinary, JWT, PlantUML"

settings = doc.settings._element
update_fields = settings.find(qn("w:updateFields"))
if update_fields is None:
    update_fields = OxmlElement("w:updateFields")
    settings.append(update_fields)
update_fields.set(qn("w:val"), "true")

OUT.parent.mkdir(parents=True, exist_ok=True)
doc.save(OUT)
print(OUT)
