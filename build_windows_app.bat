@echo off
echo ========================================
echo COMPENSION Preisrechner Build Script
echo ========================================
echo.

echo Installiere Abhängigkeiten...
pip install -r requirements_windows.txt

echo.
echo Erstelle .exe-Datei...
pyinstaller --onefile --windowed --add-data "COMPENSION_Claim_Logo_rgb.png;." --name "COMPENSION_Preisrechner" --clean windows_app.py

echo.
echo ========================================
echo Build abgeschlossen!
echo ========================================
echo Die .exe-Datei finden Sie in: dist\COMPENSION_Preisrechner.exe
echo.
pause
