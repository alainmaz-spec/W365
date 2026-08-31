# Git für die Zeugnis-Layouts

Zweck: jede Änderung an den Layouts ist nachvollziehbar und rücknehmbar. Beim
Umstellen von LaTeX auf Typst ist das die Sicherheitsleine — ein `git diff`
zeigt sofort, was sich seit dem letzten funktionierenden Stand geändert hat.

## 1. Installieren

PowerShell öffnen:

```powershell
winget install --id Git.Git
```

Danach **PowerShell und VS Code neu starten** und prüfen:

```powershell
git --version
```

Alternative ohne winget: Installer von <https://git-scm.com/install/windows>.
Bei den Optionen alles auf Standard lassen; als Editor VS Code auswählen.

## 2. Einmalig einrichten

```powershell
git config --global user.name "Alain Mazambi"
git config --global user.email "alainmaz@hotmail.com"
git config --global init.defaultBranch main
```

Name und E-Mail stehen später in jedem Commit — bei einem rein lokalen
Repository ist das unkritisch, bei einem späteren GitHub-Remote sichtbar.

## 3. Repository anlegen

PowerShell im Ordner `W365` öffnen (im Explorer: Umschalt+Rechtsklick →
„In Terminal öffnen"):

```powershell
git init
git add .
git commit -m "Ausgangsstand: LaTeX-Layouts und Typst-Übertragungen"
```

`.gitignore` und `.gitattributes` liegen bereits im Ordner. Ignoriert werden
erzeugte PDFs und Windows-Beifang wie `desktop.ini`; die Layouts, die
Beispieldaten, die `.vscode`-Einstellungen und die Dokumentation kommen mit
ins Repository.

## 4. Arbeiten in VS Code

Git ist eingebaut, keine Erweiterung nötig. Linke Leiste, drittes Symbol
(„Quellcodeverwaltung", `Strg+Umschalt+G`):

| Aufgabe | Weg |
|---|---|
| Was habe ich geändert? | Datei in der Liste anklicken → Vergleich links/rechts |
| Änderung übernehmen | Nachricht eintippen → Häkchen „Commit" |
| Einzelne Änderung verwerfen | Rechtsklick auf die Datei → „Änderungen verwerfen" |
| Verlauf einer Datei | Rechtsklick im Editor → „Timeline" unten in der Explorer-Leiste |

Faustregel: ein Commit pro abgeschlossener Änderung, nicht pro Arbeitstag.
Gute Nachricht: „Notenzeugnis: Punktlinie grau, Spaltenabstand 2,5 cm".

## 5. Achtung: OneDrive

Der Ordner liegt unter OneDrive. Das funktioniert für **einen** Rechner, hat
aber zwei Haken:

- OneDrive synchronisiert auch den versteckten `.git`-Ordner. Wenn zwei
  Rechner gleichzeitig darauf schreiben, kann das Repository beschädigt
  werden. Symptom: `error: object file … is empty`.
- „Dateien bei Bedarf" (Cloud-Symbol statt grünem Haken) kann dazu führen,
  dass Git Dateien nicht lesen kann.

Solange nur dieser Rechner das Repository benutzt, ist das unproblematisch.
Sobald ein zweiter Rechner oder eine zweite Person dazukommt: Arbeitskopie
aus OneDrive herausnehmen (z. B. nach `C:\Projekte\W365`) und über ein echtes
Remote synchronisieren.

## 6. Optional: Remote

```powershell
git remote add origin <URL>
git push -u origin main
```

Vorher prüfen, ob echte Schülerdaten im Ordner liegen — `beispieldaten.json`
enthält nur Musterdaten, aber Testexporte aus der Cloud enthalten unter
Umständen Namen, Geburtsdaten und Noten. Solche Dateien gehören nicht in ein
Repository, schon gar nicht in ein öffentliches. Im Zweifel vorher in die
`.gitignore` aufnehmen.

## Wenn etwas schiefgeht

| Meldung | Bedeutung |
|---|---|
| `fatal: not a git repository` | PowerShell steht nicht im W365-Ordner |
| `Please tell me who you are` | Schritt 2 wurde übersprungen |
| `warning: LF will be replaced by CRLF` | harmlos, regelt `.gitattributes` |
| `error: object file … is empty` | OneDrive-Konflikt, siehe Schritt 5 |

Letzten Commit rückgängig machen, Änderungen behalten:

```powershell
git reset --soft HEAD~1
```

Alle Änderungen seit dem letzten Commit verwerfen (nicht umkehrbar):

```powershell
git restore .
```
