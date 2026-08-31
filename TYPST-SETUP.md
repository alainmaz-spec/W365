# Typst + VS Code einrichten (Windows)

Einmalig pro Rechner. Danach: Layout öffnen, `Strg+K` dann `V` — Vorschau läuft.

## 1. Typst installieren

PowerShell öffnen und ausführen:

```powershell
winget install --id Typst.Typst
```

Danach **PowerShell neu öffnen** (damit der neue PATH greift) und prüfen:

```powershell
typst --version
```

Erwartet: `typst 0.x.y (…)`. Kommt stattdessen „Der Befehl … wurde nicht
gefunden", war der PATH noch nicht aktualisiert — Terminal bzw. VS Code
komplett neu starten.

Falls winget nicht verfügbar ist: die ZIP von
<https://github.com/typst/typst/releases> herunterladen, nach
`C:\Programme\typst` entpacken und diesen Ordner in der Umgebungsvariable
`Path` ergänzen.

## 2. VS Code Erweiterung

Nur eine Erweiterung nötig: **Tinymist Typst** (`myriad-dreamin.tinymist`).
Sie enthält Sprachserver, Vorschau, Formatierung und Export.

Wenn du den W365-Ordner in VS Code öffnest, schlägt VS Code sie automatisch
vor (`.vscode/extensions.json`). Sonst manuell:

```powershell
code --install-extension myriad-dreamin.tinymist
```

**Nicht** zusätzlich installieren: `nvarner.typst-lsp` und
`mgt19937.typst-preview` — beide sind eingestellt, ihre Funktionen stecken in
Tinymist. Parallelbetrieb führt zu doppelten Fehlermeldungen.

## 3. Schrift Nunito

Die Layouts setzen `Nunito`. Ohne die Schrift zeigt die Vorschau die
Ersatzschrift und die Zeilenumbrüche weichen leicht vom Druck ab.

Nunito von <https://fonts.google.com/specimen/Nunito> laden, ZIP entpacken,
alle `.ttf` markieren → Rechtsklick → **Für alle Benutzer installieren**.

Alternative ohne Systeminstallation: einen Ordner `fonts` im W365-Ordner
anlegen, die `.ttf` hineinlegen und in `.vscode/settings.json` setzen:

```json
"tinymist.fontPaths": ["${workspaceFolder}/fonts"]
```

## 4. VS-Code-Einstellungen aktivieren

Die drei Konfigurationsdateien liegen im Ordner `vscode-vorlage`. Sie müssen
nach `.vscode` kopiert werden (dorthin darf ich nicht direkt schreiben).
PowerShell im W365-Ordner öffnen und ausführen:

```powershell
New-Item -ItemType Directory -Force .vscode | Out-Null
Copy-Item vscode-vorlage\*.json .vscode\ -Force
```

Oder im Explorer: Ordner `.vscode` anlegen und die drei `.json` hineinziehen.

Falls du dort schon eigene Einstellungen hast: nicht überschreiben, sondern
die Blöcke aus `vscode-vorlage\settings.json` in deine vorhandene Datei
einfügen.

## 5. Ordner öffnen

In VS Code: **Datei → Ordner öffnen** →
`C:\Users\alain\OneDrive\Dokumente\W365`

Wichtig ist der W365-Ordner als Wurzel, nicht ein Unterordner — sonst greifen
die Einstellungen unter `.vscode` nicht.

## Arbeiten mit den Layouts

| Aktion | Weg |
|---|---|
| Live-Vorschau | `Strg+K`, dann `V` (oder Vorschau-Symbol oben rechts) |
| PDF erzeugen | `Strg+Umschalt+B` |
| Andere Testdaten | `Strg+Umschalt+P` → „Run Task" → „Typst: mit anderen Testdaten kompilieren" |
| Dauerkompilierung | „Run Task" → „Typst: watch …" |
| Formatieren | passiert beim Speichern |

### Woher die Daten kommen

Die Layouts laden ihre Daten so:

```typst
#let data = json(sys.inputs.at("ifile", default: "beispieldaten.json"))
```

In der Cloud setzt die Druck-Pipeline `ifile`. Lokal ist der Schlüssel nicht
gesetzt, also greift der Default und `beispieldaten.json` **aus demselben
Ordner** wird geladen. Es ist damit egal, ob tinymist `--input` durchreicht
oder nicht — Vorschau, `typst compile` ohne Flags und die Cloud funktionieren
mit derselben Datei.

Die Zeile

```json
"tinymist.typstExtraArgs": ["--input", "ifile=beispieldaten.json"]
```

in `.vscode/settings.json` ist dadurch nur noch nützlich, wenn du dauerhaft
**andere** Testdaten sehen willst: Dateinamen ändern, Fenster neu laden
(`Strg+Umschalt+P` → „Developer: Reload Window"). Für einen einmaligen
Testlauf ist die Task „Typst: mit anderen Testdaten kompilieren" bequemer.

`beispieldaten.json` enthält Klasse 4 mit drei Fächern. Für die Oberstufen-
Layouts (`%LEVELS:11;12`) lohnt eine Kopie mit `"level": 11` und mehr Fächern.

## Wenn etwas nicht geht

**`dictionary does not contain key "ifile"`**
Das Layout liest `sys.inputs.ifile` ohne Default — tinymist reicht `--input`
nicht immer an die Vorschau durch. Zeile ersetzen durch:
`#let data = json(sys.inputs.at("ifile", default: "beispieldaten.json"))`
Beide Engstinger Layouts sind bereits umgestellt.

**Prüfen, was tatsächlich ankommt**
Vorübergehend `#repr(sys.inputs)` ins Dokument schreiben. Erscheint `(:)`,
sind keine Inputs gesetzt; erscheint `(ifile: "…")`, greifen die Settings.

**`error: file not found (searched at beispieldaten.json)`**
Die JSON liegt nicht im selben Ordner wie das geöffnete Layout, oder VS Code
wurde in einem Unterordner geöffnet.

**`unknown font family: nunito`**
Nur eine Warnung, das PDF entsteht trotzdem — siehe Schritt 3.

**Änderungen an `.vscode/settings.json` wirken nicht**
Fenster neu laden: `Strg+Umschalt+P` → „Developer: Reload Window".
