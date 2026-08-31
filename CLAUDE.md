# Zeugnis-Layouts: LaTeX → Typst

Dieser Ordner enthält Zeugnis-Layouts für die Waldorf-Schulverwaltung
(Cloud-Druckdienst). Die Layouts werden schrittweise von LaTeX/FreeMarker auf
Typst umgestellt. Diese Datei beschreibt die Konventionen, damit weitere
Übertragungen im selben Stil entstehen.

## Dateikonventionen

Jedes Typst-Layout besteht aus **zwei** Dateien:

| Datei | Inhalt |
|---|---|
| `<Name>` (ohne Endung) | Definitionskopf: `%DEFINITION`, `%TYPST`, `%REPORT_FIELD`, `%STUDENT_FIELD`, `%LEVELS`, `%HAS_GUARDS` … – kein Body |
| `<Name>.typ` | Der eigentliche Typst-Code |

Die Definitionsdatei wird in die Cloud importiert; sie ist bei `%TYPST` rein
strukturgebend. Der Typst-Code wird anschließend in der Zeugnis-Übersicht im
Reiter „Layout" eingefügt.

Bestand:

- `Textzeugnis Engstingen vereinheitlicht` + `Textzeugnis Engstingen.typ` — übertragen
- `Notenzeugnis 11-12 Engstingen typst` + `Notenzeugnis 11-12 Engstingen.typ` — übertragen
- `Hauptschulzeugnis Engstingen typst` + `Hauptschulzeugnis Engstingen.typ` — übertragen
- `Notenzeugnis 11-12 Engstingen`, `Hauptschulzeugnis Engstingen` — LaTeX-Originale,
  bleiben als Referenz liegen

Damit sind alle Engstinger Layouts übertragen.
- `beispieldaten.json` — Beispiel-Input zum lokalen Testen

**Regel:** LaTeX-Originale werden nicht überschrieben. Die Typst-Variante kommt
als neue Datei daneben.

## Datenmodell (TypstReportData)

Die Cloud übergibt genau **einen** Schüler pro Dokument als JSON:

```typst
// In der Cloud liefert die Pipeline den Pfad über --input ifile=...,
// lokal wird auf die Beispieldaten im selben Ordner zurückgefallen.
#let data = json(sys.inputs.at("ifile", default: "beispieldaten.json"))
#let student = data.student
```

**Immer `sys.inputs.at(...)` mit Default schreiben, nie `sys.inputs.ifile`.**
Ohne Default bricht das Layout überall ab, wo kein `--input` gesetzt ist —
in der VS-Code-Vorschau (tinymist), im Online-Editor typst.app und bei einem
schnellen `typst compile` ohne Flag: `dictionary does not contain key "ifile"`.
Mit Default läuft dieselbe Datei unverändert in allen vier Umgebungen.
Voraussetzung: `beispieldaten.json` liegt neben der `.typ`-Datei.

Kein `<#list klasse as schueler>`-Äquivalent — die Schleife über die Klasse
macht die Pipeline, nicht das Layout. Entsprechend entfällt auch der
abschließende `\pagebreak` je Schüler.

Struktur (siehe `beispieldaten.json`):

- `data.school` — `name`, `street`, `zip`, `city`, `type`
- `data.schoolyear`, `data.level`, `data.gradeLetter`, `data.date`, `data.longDate`
- `data.globals` — schulweite Felder, z. B. `Schulleitung`, `Zeugniskonferenz`
- `data.hasLogo`, `data.printFont`
- `data.student` — `firstname`, `lastname`, `name`, `female`, `birthday`,
  `birthplace`, `street`, `zip`, `city`, `nationality`, `entry`, `groupShortcut`
- `data.student.fields` / `.fieldsByKey` — Schülerfelder
- `data.student.courses[]` — `heading`, `signature`, `subject`,
  `subjectShortcut`, `categories`, `teachers[]`, `fields`, `fieldsByKey`

Ein **Feld** (in `fields` und `fieldsByKey`) hat immer:
`name`, `key`, `text`, `pretext`, `mainText`, `hasMark`, `mark`, `markLong`,
`markNumber`, `number`, `title`, `poem`, `author`.

- Textfelder → `text` (bzw. `pretext`/`mainText` bei `usePretext`)
- Notenfelder → `mark` (Kurznote, z. B. `2`, `2-3`) und `markLong` (`gut`)
- Zahlenfelder → `number`
- Spruchfelder → `title`, `poem`, `author`

`fields` enthält je Objekt nur die belegten Felder, `fieldsByKey` alle
deklarierten (Schlüssel = Feldname in GROSSBUCHSTABEN mit `_` statt Leerzeichen).
Zugriff nie über Index (`felder[0]`), immer über den Feldnamen.

## Standard-Helfer

Diese Helfer stehen am Anfang jedes Layouts (kopieren, nur Benötigtes behalten):

```typst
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

// Kurznote eines Fachzeugnisses per Feldname.
#let course-mark(course, name) = {
  let hit = course.fields.find(f => f.name == name)
  if hit == none { "" } else { hit.mark }
}
```

Weitere Helfer im Textzeugnis: `with-linebreaks`, `paragraphs`, `report-text`
(Blocksatz + Silbentrennung), `verse` (Gedichtblock, zentriert über der
längsten Zeile — Gegenstück zu `\settowidth{\versewidth}`).

## LaTeX → Typst: Übersetzungstabelle

| LaTeX / FreeMarker | Typst |
|---|---|
| `<#list klasse as schueler> … </#list>` | entfällt (ein Schüler pro Dokument) |
| `<#list schueler.fachzeugnisse as fz>` | `for course in student.courses { … }` |
| `<#if fz.felder[0]??>` | `.filter(c => course-mark(c, "Note") != "")` |
| `${schueler.vorname}` | `student.firstname` |
| `${schueler.weiblich?string("ihre","seine")}` | `if student.female [ihre] else [seine]` |
| `${schule.name}` | `data.school.name` |
| `${klassenstufe}` | `data.level` |
| `${fz.ueberschrift}` | `course.heading` |
| `${fz.felder[0].kurznote}` / `.langnote` | `course-mark(c, "Note")` / `…markLong` |
| `\usepackage[…]{geometry}` | `#set page(margin: (inside:…, outside:…, top:…, bottom:…), binding: left)` |
| `twoside` | `binding: left` + Margins `inside`/`outside` |
| `fancyhdr` `\lhead`/`\cfoot` | `#set page(header: […], footer: […])` |
| `\hrulefill`, `\hrule` | `line(length: 100%, stroke: 0.5pt)` |
| `\dotfill` | `box(width: 1fr, repeat[.])` |
| `\vspace*{\fill}` | `#v(1fr)` |
| `\vspace{5mm}` | `#v(5mm)` |
| `\begin{multicols}{2}` | manueller `grid(columns: (1fr, 1fr), gutter: …)` mit `slice` (siehe unten) |
| `\begin{tabular}{p{7cm} p{1.4cm} p{7cm}}` | `grid(columns: (1fr, 1.4cm, 1fr), …)` |
| `\tab` (Paket tabto) | `grid(columns: (8cm, 1fr), …)` mit fester erster Spalte |
| `\fbox{\parbox{…}}` | `block(width: 100%, stroke: 0.5mm, inset: 4mm)[…]` |
| `\thispagestyle{plain}` (Kopf ab Seite 2) | `header: context { if counter(page).get().first() > 1 { … } }` |
| `\begin{spacing}{1.4}` | lokal `set par(leading: …)` + `row-gutter` im Raster |
| `\pagebreak` | `#pagebreak()`, für linke Seite `#pagebreak(to: "even")` |
| `\begin{Huge}` / `\Large` | `text(size: 26pt, weight: "bold")` / `text(size: 16pt, weight: "bold")` |
| `\renewcommand{\familydefault}{\sfdefault}` | `#set text(font: ("Nunito", "DejaVu Sans", "Helvetica", "Arial"))` |
| `\baselinestretch{1.8}` | `#set par(leading: …em, spacing: …em)` (nach Augenmaß nachziehen) |

**Zweispaltigkeit:** `#columns(2)` füllt in Typst erst Spalte 1 komplett, bevor
Spalte 2 beginnt — das entspricht nicht `multicols`. Stattdessen die Liste
selbst halbieren:

```typst
#{
  let half = calc.ceil(items.len() / 2)
  grid(columns: (1fr, 1fr), gutter: 2.5cm,
    for i in items.slice(0, half) { par(i) },
    for i in items.slice(half) { par(i) })
}
```

## Stilvorgaben

- Kopfkommentar: was das Layout ist, welche LaTeX-Definition es ersetzt, ein
  Hinweis auf `json(sys.inputs.ifile)` / `TypstReportData`.
- Abschnitte mit `// ---------- Titel ---------…` gliedern
  (`Helfer`, `Seiteneinrichtung`, `Titelseite`, … `Unterschriften`).
- Kommentare auf Deutsch; Abweichungen von der LaTeX-Vorlage begründen.
- Schrift einheitlich `("Nunito", "DejaVu Sans", "Helvetica", "Arial")`,
  Grundgröße 12pt, `lang: "de"`.
- Titel 26pt fett, Schülername 16pt fett — auch dort, wo LaTeX nicht fett
  setzte, damit die Layout-Familie einheitlich wirkt.
- Nie über Feldindizes zugreifen, immer über Feldnamen; fehlende Felder müssen
  leer durchlaufen, nicht abbrechen.
- Fächer/Abschnitte ohne Inhalt werden übersprungen (`if … != ""`).

## Lokal testen

```bash
typst compile --input ifile=beispieldaten.json "Layout.typ" out.pdf
pdftoppm -png -r 70 out.pdf page      # Seiten als Bild prüfen
```

`beispieldaten.json` hat `level: 4` und drei Fächer. Für Oberstufen-Layouts
(`%LEVELS:11;12`) die Datei kopieren, `level` anpassen und mehr Fächer
einsetzen. Immer zusätzlich prüfen:

- ungerade Fächeranzahl (Spaltenaufteilung),
- Fach ohne Note bzw. ohne Zeugnistext (muss verschwinden),
- gar keine Fächer (darf nicht abbrechen),
- Umbruch über mehrere Seiten.

Die Warnung `unknown font family: nunito` ist lokal normal — die Schrift steht
nur auf dem Druckserver zur Verfügung.
