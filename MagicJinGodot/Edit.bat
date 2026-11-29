@echo off
rem Apre il progetto MagicJin nell'editor di Godot 4.7 (premi F5 per giocare).
setlocal
cd /d "%~dp0"
title MagicJin editor

set "GODOT=%USERPROFILE%\Desktop\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" set "GODOT=%~dp0Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" (
  echo Non trovo Godot 4.7.2. Metti Godot_v4.7.2-stable_win64.exe sul Desktop oppure in questa cartella.
  pause
  exit /b 1
)
if not exist "project.godot" (
  echo Non trovo project.godot: avvia Edit.bat dalla cartella del progetto.
  pause
  exit /b 1
)

rem Il percorso del progetto si passa come punto, mai come virgolette con barra finale.
start "" "%GODOT%" --path . --editor
