// Notenzeugnis 11-12 Engstingen (Typst): Übertragung des gleichnamigen
// LaTeX-Layouts (%DEFINITION:Notenzeugnis, %LEVELS:11;12).
// Ein Blatt je Schüler: Titel, Notenliste in zwei Spalten, Unterschriften.
// Daten liefert die Cloud als JSON über sys.inputs.ifile (TypstReportData).

// Daten: in der Cloud liefert die Pipeline den Pfad über --input ifile=...,
// lokal (VS Code, typst.app) wird auf die Beispieldaten daneben zurückgefallen.
#let data = json(sys.inputs.at("ifile", default: "beispieldaten.json"))
#let student = data.student

// ---------- Helfer ----------------------------------------------------------

// Feld des Schülers per Name; fehlende Felder liefern leeren Text.
#let field-text(name) = {
  let hit = student.fields.find(f => f.name == name)
  if hit == none { "" } else { hit.text }
}

// Kurznote eines Fachzeugnisses per Feldname ("2", "2-3", …); "" wenn leer.
#let course-mark(course, name) = {
  let hit = course.fields.find(f => f.name == name)
  if hit == none { "" } else { hit.mark }
}

// Fächer mit gesetzter Note (LaTeX: <#if fachzeugnis.felder[0]??>).
#let graded-courses = student.courses.filter(c => course-mark(c, "Note") != "")

// Punktlinie zwischen Fach und Note (LaTeX: \textcolor{gray}\dotfill).
#let dotfill = box(width: 1fr, inset: (x: 0.4em), text(fill: gray, repeat[.]))

// ---------- Seiteneinrichtung -----------------------------------------------

#set page(paper: "a4",
  margin: (inside: 2.7cm, outside: 2.5cm, top: 5.4cm, bottom: 3.5cm),
  binding: left,
  footer: align(left, text(size: 8pt)[
    #data.school.name #h(0.5em) | #h(0.5em)
    #data.school.street, #data.school.zip #data.school.city #h(0.5em) | #h(0.5em)
    Die #data.school.name ist staatlich genehmigt und arbeitet nach dem Lehrplan der
    Freien Waldorfschulen in einem durchgehenden Unterrichtsgang von zwölf Jahren.
  ]))
#set text(font: ("Nunito", "DejaVu Sans", "Helvetica", "Arial"), size: 12pt, lang: "de")
#set par(justify: false, leading: 1.1em, spacing: 1.6em)

// ---------- Titel -----------------------------------------------------------

#text(size: 26pt, weight: "bold")[Notenzeugnis]

für die #{data.level}. Klasse

#v(2cm)

#text(size: 16pt, weight: "bold")[#student.name]

Geboren am #student.birthday in #student.birthplace

#v(5mm)

Für #{if student.female [ihre] else [seine]} Leistungen erhält
#student.firstname das folgende Zeugnis:

#v(5mm)

// ---------- Noten -----------------------------------------------------------

// Zwei ausgeglichene Spalten (typst-columns würden erst Spalte 1 volllaufen
// lassen); Gegenstück zu \begin{multicols}{2} mit \columnsep 2.5cm.
#{
  let half = calc.ceil(graded-courses.len() / 2)
  let column(courses) = for c in courses {
    par[#c.heading #dotfill #strong(course-mark(c, "Note"))]
  }
  grid(columns: (1fr, 1fr), gutter: 2.5cm,
    column(graded-courses.slice(0, half)),
    column(graded-courses.slice(half)))
}

#v(1fr)

// ---------- Unterschriften --------------------------------------------------

#data.school.city, den #data.date

#v(0.5cm)

#grid(columns: (1fr, 1.4cm, 1fr),
  [#line(length: 100%, stroke: 0.5pt) #v(0.2em) Für die Klassenbetreuung], [],
  [#line(length: 100%, stroke: 0.5pt) #v(0.2em) Für die Schulleitung])
