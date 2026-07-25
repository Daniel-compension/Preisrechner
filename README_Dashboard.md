# COMPENSION Dashboard

## Überblick

Dieses Repository enthält zwei Anwendungen:

1. **Preisrechner** (`main.py`) - Eine Streamlit-basierte Anwendung zur Berechnung von Preisen für das Produkt "benefito"
2. **Dashboard** (`dashboard.html`) - Ein umfassendes HTML-Dashboard zur Verwaltung von Mandanten, Mitarbeitern und Verträgen

## Dashboard Funktionen

Das Dashboard (`dashboard.html`) bietet folgende Funktionen:

### Hauptfeatures
- **Authentifizierung**: Login-System mit Token-basierter Authentifizierung
- **Mandantenverwaltung**: Suche und Auswahl von Firmen/Mandanten
- **Mitarbeitersuche**: Suche nach Vor- und Nachnamen
- **Vertragsverwaltung**: Anzeige von bAV (betriebliche Altersvorsorge) und bKV (betriebliche Krankenversicherung) Verträgen
- **KPIs**: Übersicht über Kennzahlen (Mitarbeiteranzahl, Verträge, Beiträge)
- **Vertragsübersicht**: Gruppierte Darstellung der Verträge nach Versicherern

### Design
- COMPENSION Farbpalette: Pistachio (#D3D800), Light Grey (#F7F6F7), White (#FFFFFF)
- Responsive Design für Desktop, Tablet und Mobile
- Moderne UI mit Cards, Shadows und Hover-Effekten

### API Integration
Das Dashboard nutzt die COMPENSION Portal API:
- **V2 API**: Für Mandanten, Personen und Verträge
- **V1 API**: Für Ansprechpartner
- Base URL: `/portal/app/api`

## Installation & Nutzung

### Preisrechner
```bash
pip install -r requirements.txt
streamlit run main.py
```

### Dashboard
Die `dashboard.html` Datei kann direkt in einem Webbrowser geöffnet werden oder über einen Webserver bereitgestellt werden.

**Wichtig**: Das Dashboard benötigt Zugriff auf die COMPENSION Portal API. Stellen Sie sicher, dass:
1. Die API unter `/portal/app/api` erreichbar ist
2. Gültige Zugangsdaten vorhanden sind
3. CORS-Einstellungen korrekt konfiguriert sind

## Technische Details

### Dashboard Struktur
- **HTML/CSS**: Vollständig inline, keine externen Abhängigkeiten
- **JavaScript**: Vanilla JS, keine Frameworks
- **Responsiv**: Breakpoints bei 1200px, 960px, 680px

### Komponenten
1. **Sidebar**: Mandanten- und Mitarbeitersuche
2. **Hauptbereich**: 
   - Firmendaten & Kontakt
   - KPIs & Vertragsübersicht
   - Mitarbeiterdetails & Verträge
3. **Modals**: Detailansicht für einzelne Verträge

## Browser-Kompatibilität
- Chrome/Edge (empfohlen)
- Firefox
- Safari
- Moderne Mobile Browser

## Hinweise
- Die Datei verwendet CSS Custom Properties (CSS Variables)
- JavaScript nutzt moderne ES6+ Features
- Keine IE11 Unterstützung

