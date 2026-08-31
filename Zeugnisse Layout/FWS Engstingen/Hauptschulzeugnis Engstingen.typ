// Hauptschulzeugnis Engstingen (Typst): Übertragung des gleichnamigen
// LaTeX-Layouts (%DEFINITION:Hauptschulzeugnis).
// Abgangszeugnis nach Klasse 9, dem Hauptschulabschluss gleichwertig:
// gerahmter Kopf, einspaltige Notenliste mit Kurz- und Langnote.
// Daten liefert die Cloud als JSON über sys.inputs.ifile (TypstReportData).

// In der Cloud liefert die Pipeline den Pfad über --input ifile=...,
// lokal wird auf die Beispieldaten daneben zurückgefallen.
#let data = json(sys.inputs.at("ifile", default: "beispieldaten.json"))
#let student = data.student

// ---------- Helfer ----------------------------------------------------------

// Feld eines Fachzeugnisses per Name; fehlende Felder liefern leeren Wert.
#let course-field(course, name) = course.fields.find(f => f.name == name)

// Fächer mit gesetzter Note (LaTeX griff ungeprüft auf felder[0] zu).
#let graded-courses = student.courses.filter(c => {
  let f = course-field(c, "Note")
  f != none and f.mark != ""
})

// ---------- Seiteneinrichtung -----------------------------------------------

// LaTeX hatte top=1cm plus \vspace*{1cm} im Text. Hier steckt beides im
// Rand, damit die Kopfzeile ab Seite 2 Platz hat; Seite 1 sieht gleich aus.
#set page(paper: "a4",
  margin: (inside: 2cm, outside: 2cm, top: 2cm, bottom: 3cm),
  binding: left,

  // Kopfzeile erst ab Seite 2 (LaTeX: \thispagestyle{plain} auf Seite 1).
  header: context {
    if counter(page).get().first() > 1 {
      set text(size: 9pt)
      [Abgangszeugnis für #student.name]
      v(0.4em)
      line(length: 100%, stroke: 0.4pt)
    }
  },

  footer: [
    #line(length: 100%, stroke: 0.4pt)
    #v(0.2em)
    #align(center, text(size: 9pt)[
      #data.school.name #h(0.75em) | #h(0.75em)
      #data.school.street #h(0.75em) | #h(0.75em)
      #data.school.zip #data.school.city
    ])
  ])

#set text(font: ("Nunito", "DejaVu Sans", "Helvetica", "Arial"), size: 12pt, lang: "de")
#set par(justify: false, leading: 0.95em, spacing: 1.4em)

// ---------- Titel -----------------------------------------------------------

#align(center, text(size: 17pt, weight: "bold")[Abgangszeugnis])

#v(0.5em)

// Gerahmter Kopf (LaTeX: \fbox um eine \parbox, fboxrule 0.5mm, fboxsep 4mm).
#block(width: 100%, stroke: 0.5mm, inset: 4mm)[
  für #h(2cm) #student.name

  Geboren am #student.birthday in #student.birthplace

  besuchte die Klassen 1 bis 9.
]

#v(5mm)

Für #{if student.female [ihre] else [seine]} Leistungen erhält
#student.firstname das folgende Zeugnis:

#v(5mm)

// ---------- Noten -----------------------------------------------------------

// LaTeX setzte die Note per \tab auf eine feste Position; hier übernimmt das
// ein Raster mit fester erster Spalte.
// Zeilenabstand wie \begin{spacing}{1.4} im LaTeX: rund 20pt Zeilenfall,
// damit auch 16 Fächer eines 9er-Zeugnisses auf die Seite passen.
#{
  set par(leading: 0.8em)
  grid(columns: (8cm, 1fr), row-gutter: 0.72em,
    ..graded-courses.map(c => {
      let f = course-field(c, "Note")
      (c.heading, [#f.mark#if f.markLong != "" [ (#f.markLong)]])
    }).flatten())
}

// ---------- Bemerkung -------------------------------------------------------

#v(1cm)

#line(length: 100%, stroke: 0.4pt)

#v(0.3cm)

Bemerkung: Das Zeugnis ist dem Hauptschulabschluss gleichwertig.

#v(1fr)

// ---------- Unterschriften --------------------------------------------------

#data.school.city, den #data.date

#v(0.5cm)

#grid(columns: (1fr, 1.4cm, 1fr),
  [#line(length: 100%, stroke: 0.5pt) #v(0.2em) Für die Klassenbetreuung], [],
  [#line(length: 100%, stroke: 0.5pt) #v(0.2em) Für die Schulleitung])
