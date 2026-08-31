# Git-Grundeinstellungen für Alain Mazambi
# Ausführen: PowerShell in diesem Ordner öffnen und eingeben:
#   powershell -ExecutionPolicy Bypass -File .\git-einrichten.ps1

$ErrorActionPreference = 'Stop'

Write-Host ""
Write-Host "=== Git-Einrichtung ===" -ForegroundColor Cyan
Write-Host ""

# --- 1. Ist Git installiert? -------------------------------------------------

$git = Get-Command git -ErrorAction SilentlyContinue
if (-not $git) {
    Write-Host "Git ist nicht installiert (oder der PATH ist noch nicht aktiv)." -ForegroundColor Red
    Write-Host ""
    Write-Host "  winget install --id Git.Git"
    Write-Host ""
    Write-Host "Danach PowerShell NEU OEFFNEN und dieses Skript erneut ausfuehren."
    exit 1
}

Write-Host ("Gefunden: " + (git --version)) -ForegroundColor Green
Write-Host ""

# --- 2. Bisherige Einstellungen anzeigen -------------------------------------

$altName  = git config --global user.name
$altMail  = git config --global user.email

if ($altName -or $altMail) {
    Write-Host "Bisher eingetragen:" -ForegroundColor Yellow
    Write-Host ("  user.name  = " + $(if ($altName) { $altName } else { "(leer)" }))
    Write-Host ("  user.email = " + $(if ($altMail) { $altMail } else { "(leer)" }))
    Write-Host ""
    $antwort = Read-Host "Ueberschreiben? [j/N]"
    if ($antwort -notmatch '^[jJyY]') {
        Write-Host "Abgebrochen, nichts geaendert." -ForegroundColor Yellow
        exit 0
    }
    Write-Host ""
}

# --- 3. Setzen ---------------------------------------------------------------

git config --global user.name  "Alain Mazambi"
git config --global user.email "alainmaz@hotmail.com"

# Neue Repositories bekommen den Branch "main" statt "master"
git config --global init.defaultBranch main

# Zeilenenden: die Umsetzung regelt .gitattributes im Projekt, deshalb hier
# keine globale Umschreibung erzwingen.
git config --global core.autocrlf false

# Beim Ziehen keine Merge-Commits erfinden
git config --global pull.rebase true

# VS Code als Editor fuer Commit-Nachrichten und Konflikte
if (Get-Command code -ErrorAction SilentlyContinue) {
    git config --global core.editor "code --wait"
    Write-Host "VS Code als Git-Editor eingetragen." -ForegroundColor Green
}

# --- 4. Ergebnis -------------------------------------------------------------

Write-Host ""
Write-Host "Gesetzt:" -ForegroundColor Green
Write-Host ("  user.name          = " + (git config --global user.name))
Write-Host ("  user.email         = " + (git config --global user.email))
Write-Host ("  init.defaultBranch = " + (git config --global init.defaultBranch))
Write-Host ("  core.autocrlf      = " + (git config --global core.autocrlf))
Write-Host ("  pull.rebase        = " + (git config --global pull.rebase))
Write-Host ""
Write-Host ("Gespeichert in: " + $env:USERPROFILE + "\.gitconfig")
Write-Host ""
Write-Host "Naechster Schritt - Repository anlegen:" -ForegroundColor Cyan
Write-Host "  git init"
Write-Host "  git add ."
Write-Host '  git commit -m "Ausgangsstand: LaTeX-Layouts und Typst-Uebertragungen"'
Write-Host ""
