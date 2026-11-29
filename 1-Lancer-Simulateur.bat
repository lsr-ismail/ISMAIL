@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo Lancement du simulateur (une fenetre d'autorisation administrateur va s'ouvrir : cliquez Oui)...
powershell -NoProfile -ExecutionPolicy Bypass -File "Simulateur\Lancer-Simulateur.ps1"
pause
