@echo off
cd /d "%~dp0"
echo Compilation de BETONIA (derniere version du code)...
tasklist /FI "IMAGENAME eq central.exe" | find /I "central.exe" >nul
if not errorlevel 1 (
    echo.
    echo  BETONIA est deja ouvert : fermez-le d'abord, puis relancez ce fichier.
    echo.
    pause
    exit /b 1
)
dotnet build central.vbproj -c Debug -v q -nologo
if errorlevel 1 (
    echo.
    echo  La compilation a echoue : voir les messages ci-dessus.
    echo.
    pause
    exit /b 1
)
start "" "bin\Debug\net8.0-windows\central.exe"
