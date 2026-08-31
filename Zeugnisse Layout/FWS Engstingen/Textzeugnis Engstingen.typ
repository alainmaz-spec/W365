// Textzeugnis Engstingen (Typst): ein Layout für Unter- und Oberstufe.
// Ersetzt die zwei LaTeX-Definitionen des alten "Textzeugnis OS und US":
// die Spruch-Seite erscheint nur, wenn "Zeugnisspruchtext" gefüllt ist
// (die Spruch-Felder sind per STUDENTS:1,...,7 auf die Unterstufe beschränkt).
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

// Feld eines Fachzeugnisses per Name.
#let course-text(course, name) = {
  let hit = course.fields.find(f => f.name == name)
  if hit == none { "" } else { hit.text }
}

// Einfacher Zeilenumbruch bleibt Zeilenumbruch.
#let with-linebreaks(t) = {
  for (i, line) in t.split("\n").enumerate() {
    if i > 0 { linebreak() }
    line
  }
}

// Leerzeile trennt Absätze, einfacher Umbruch bleibt erhalten.
#let paragraphs(t, justify: false) = {
  for p in t.split("\n\n").filter(p => p.trim() != "") {
    par(justify: justify, with-linebreaks(p))
  }
}

// Zeugnistexte: Blocksatz mit automatischer Silbentrennung.
#let report-text(t) = text(hyphenate: true, paragraphs(t, justify: true))

// Gedicht: linksbündiger Block (kein Blocksatz), zentriert über der längsten
// Zeile (das Typst-Gegenstück zu \settowidth{\versewidth} der LaTeX-Vorlage).
#let verse(t) = context {
  let widest = t.split("\n")
    .map(l => measure([#l]).width)
    .fold(0pt, (a, b) => if b > a { b } else { a })
  align(center, block(width: widest, align(left, paragraphs(t))))
}

// ---------- Seiteneinrichtung -----------------------------------------------

#set page(paper: "a4",
  margin: (inside: 2.5cm, outside: 2.5cm, top: 3cm, bottom: 3cm),
  binding: left)
#set text(font: ("Nunito", "DejaVu Sans", "Helvetica", "Arial"), size: 12pt, lang: "de")
#set par(justify: false)

// ---------- Titelseite ------------------------------------------------------

#v(4cm)
#text(size: 26pt, weight: "bold")[Jahreszeugnis]

für die #{data.level}. Klasse

#v(2cm)

#text(size: 16pt, weight: "bold")[#student.name]

geboren am #student.birthday in #student.birthplace

#v(1fr)

#align(center, text(size: 8pt)[
  Die #data.school.name ist staatlich genehmigt und arbeitet nach dem Lehrplan der
  Freien Waldorfschulen in einem durchgehenden Unterrichtsgang von zwölf Jahren.

  #line(length: 100%, stroke: 0.4pt)

  #data.school.name #h(0.75em) | #h(0.75em) #data.school.street, #data.school.zip #data.school.city
])

// ---------- Ab hier mit Kopf- und Fußzeile ----------------------------------

#set page(
  header: [
    #set text(size: 8pt)
    #student.name #h(1fr) Klasse #data.level #h(1fr) Schuljahr #data.schoolyear
    #v(-0.5em)
    #line(length: 100%, stroke: 0.4pt)
  ],
  footer: [
    #set text(size: 8pt)
    #line(length: 100%, stroke: 0.4pt)
    #v(-0.5em)
    #data.school.name #h(1fr) Seite #context counter(page).display("1 von 1", both: true)
  ],
)

// ---------- Fächerübersicht -------------------------------------------------

#text(weight: "bold")[In diesem Zeugnis sind Beurteilungen zu folgenden Fächern enthalten:]

#v(0.5em)

// Zwei ausgeglichene Spalten (typst-columns würden erst Spalte 1 volllaufen lassen).
#{
  let subjects = student.courses.map(c => c.heading)
  let half = calc.ceil(subjects.len() / 2)
  grid(columns: (1fr, 1fr), gutter: 16pt,
    for s in subjects.slice(0, half) { par(s) },
    for s in subjects.slice(half) { par(s) })
}

#line(length: 100%, stroke: 0.2pt + gray)

// ---------- Zeugnisspruch (nur wenn gefüllt, d. h. Unterstufe) --------------

#if field-text("Zeugnisspruchtext") != "" [
  #v(1em)
  #text(weight: "bold", size: 14pt)[Zeugnisspruch]

  #v(1em)

  #if field-text("Zeugnisspruch Titel") != "" [
    #align(center, text(style: "italic", size: 14pt)[#field-text("Zeugnisspruch Titel")])
    #v(0.5em)
  ]

  #verse(field-text("Zeugnisspruchtext"))

  #if field-text("Zeugnisspruch-Autor") != "" [
    #v(0.5em)
    #align(right, text(size: 9pt, style: "italic")[#field-text("Zeugnisspruch-Autor")])
  ]

  #v(1fr)
  #pagebreak()
]

// ---------- Fachzeugnisse ---------------------------------------------------

#for course in student.courses {
  let entry = course-text(course, "Zeugnistext")
  if entry != "" [
    #v(1em)
    #block(sticky: true, text(weight: "bold", size: 14pt)[#course.heading])
    #v(0.4em)
    #report-text(entry)
    #v(0.3em)
    #align(right)[#course.signature]
  ]
}

// ---------- Unterschriften (linke Seite, am Seitenende) ---------------------

#pagebreak(to: "even")

#v(1fr)

#if field-text("Fehltage") != "" [
  Fehltage in diesem Schuljahr: #field-text("Fehltage")
  #v(0.5cm)
]

#data.school.city, den #data.date

#v(1cm)

#grid(columns: (1fr, 1.5cm, 1fr),
  [#line(length: 100%, stroke: 0.5pt) #v(0.2em) Für die Klassenbetreuung], [],
  [#line(length: 100%, stroke: 0.5pt) #v(0.2em) Für die Schulleitung])

#v(0.8cm)

#line(length: 100%, stroke: 0.5pt)

#v(0.2em)

Zur Kenntnis genommen der/die Erziehungsberechtigte

#v(0.5cm)
