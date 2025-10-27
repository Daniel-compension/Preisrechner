# COMPENSION Preisrechner - Windows-Anwendung

## Übersicht

Dies ist eine native Windows-GUI-Anwendung für den COMPENSION Preisrechner. Die Anwendung berechnet den Preis für das Produkt **benefito** basierend auf der Mitarbeiteranzahl.

## Versionen

Das Projekt enthält zwei Versionen:

1. **Web-Version** (`main.py`) - Streamlit-basierte Web-Anwendung
2. **Windows-Version** (`windows_app.py`) - Native Windows-GUI mit tkinter

## Windows-Anwendung verwenden

### Voraussetzungen

- Python 3.8 oder höher
- pip (Python Package Manager)

### Installation

1. Installieren Sie die erforderlichen Pakete:
```bash
pip install -r requirements_windows.txt
```

### Anwendung starten

```bash
python windows_app.py
```

## Standalone .exe-Datei erstellen

Mit PyInstaller können Sie eine eigenständige .exe-Datei erstellen, die ohne Python-Installation läuft.

### Schritt 1: PyInstaller installieren

```bash
pip install pyinstaller
```

### Schritt 2: .exe erstellen

**Einfache Version (Konsole sichtbar):**
```bash
pyinstaller --onefile --windowed --add-data "COMPENSION_Claim_Logo_rgb.png;." --icon=COMPENSION_Claim_Logo_rgb.png windows_app.py
```

**Erweiterte Version (empfohlen):**
```bash
pyinstaller --onefile ^
    --windowed ^
    --add-data "COMPENSION_Claim_Logo_rgb.png;." ^
    --name "COMPENSION_Preisrechner" ^
    --clean ^
    windows_app.py
```

### Parameter-Erklärung:

- `--onefile`: Erstellt eine einzelne .exe-Datei
- `--windowed`: Keine Konsole im Hintergrund (GUI-Modus)
- `--add-data`: Fügt das Logo zur .exe hinzu (Format: "quelle;ziel")
- `--name`: Name der fertigen Anwendung
- `--clean`: Bereinigt temporäre Dateien vor dem Build

### Schritt 3: .exe finden

Die fertige .exe-Datei finden Sie in:
```
dist/COMPENSION_Preisrechner.exe
```

oder bei der einfachen Version:
```
dist/windows_app.exe
```

## Funktionen

- ✅ Native Windows-GUI
- ✅ COMPENSION-Logo integration
- ✅ Preisstaffel-Berechnung (bis 2000 Mitarbeiter)
- ✅ Eingabevalidierung (nur Zahlen)
- ✅ Übersichtliche Ergebnisanzeige
- ✅ Individuelle Preisvereinbarung für >2000 Mitarbeiter

## Preisstaffel

| Mitarbeiter | Preis pro Mitarbeiter |
|-------------|----------------------|
| bis 50      | 8,41 €              |
| bis 100     | 7,98 €              |
| bis 200     | 7,11 €              |
| bis 400     | 6,71 €              |
| bis 750     | 6,19 €              |
| bis 1000    | 6,09 €              |
| bis 1500    | 4,64 €              |
| bis 2000    | 3,63 €              |
| über 2000   | Individuelle Vereinbarung |

## Hinweise

### Logo fehlt?

Stellen Sie sicher, dass die Datei `COMPENSION_Claim_Logo_rgb.png` im selben Verzeichnis wie die .exe-Datei liegt, wenn Sie die Anwendung ohne PyInstaller starten.

Bei Verwendung von PyInstaller mit `--add-data` wird das Logo in die .exe eingebettet.

### Probleme beim Erstellen der .exe?

1. Stellen Sie sicher, dass alle Abhängigkeiten installiert sind
2. Löschen Sie die Ordner `build` und `dist` sowie die `.spec`-Datei
3. Führen Sie PyInstaller erneut aus

### Antivirenprogramm blockiert die .exe?

Dies ist normal bei selbst erstellten .exe-Dateien. Sie können:
1. Eine Ausnahme in Ihrem Antivirenprogramm hinzufügen
2. Die .exe digital signieren (für professionelle Verteilung)

## Technische Details

- **GUI-Framework**: tkinter (Python Standard Library)
- **Bildverarbeitung**: Pillow (PIL)
- **Build-Tool**: PyInstaller
- **Python-Version**: 3.8+

## Support

Für Fragen oder Probleme kontaktieren Sie bitte COMPENSION.
