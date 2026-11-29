@echo off
rem Avvia MagicJin con Godot 4.7 (cerca Godot_v4.7.2-stable_win64.exe sul Desktop o accanto a questo file).
setlocal
cd /d "%~dp0"
title MagicJin

set "GODOT=%USERPROFILE%\Desktop\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" set "GODOT=%~dp0Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" (
  echo Non trovo Godot 4.7.2. Metti Godot_v4.7.2-stable_win64.exe sul Desktop oppure in questa cartella.
  pause
  exit /b 1
)
if not exist "project.godot" (
  echo Non trovo project.godot: avvia Play.bat dalla cartella del progetto.
  pause
  exit /b 1
)

rem Attenzione: il percorso del progetto si passa come punto, mai come virgolette con barra finale (la barra annulla le virgolette e Godot riceve un percorso sbagliato).
if not exist ".godot" (
  echo Prima apertura: importo le risorse, ci vorra qualche secondo...
  start "" /wait "%GODOT%" --headless --path . --import
)
start "" "%GODOT%" --path .
