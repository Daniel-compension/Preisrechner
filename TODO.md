# TODOs für das Dashboard

## Aktuell

### 1. JavaScript inline einfügen
Die `dashboard.html` Datei benötigt noch das inline JavaScript. Aktuell referenziert sie `dashboard.js`, aber alle Skripte sollten inline sein.

**Zu ersetzen:**
```html
<script src="dashboard.js"></script>
```

**Durch:**
Das vollständige JavaScript aus dem ursprünglichen Template (ca. 400+ Zeilen JavaScript-Code mit allen Funktionen für):
- API-Calls (apiV2, apiV1)
- Authentifizierung (doLogin, doLogout)
- Firmensuche und -auswahl
- Mitarbeitersuche
- Vertragsanzeige
- KPI-Berechnung
- Modal-Funktionen
- CSV-Export

### 2. Logo-Dateien hinzufügen
Das Dashboard erwartet Versicherer-Logos im Ordner `/public/insurers/` oder `/assets/insurers/`:
- Allianz.svg.png
- Hallesche_Krankenversicherung_Logo_2020.svg (1).png
- R+V_Versicherung_Logo_2020.svg.png
- Gothaer.svg.png
- Axa.png
- SwissLife.png

### 3. COMPENSION Logo
Das Dashboard versucht, das Logo aus mehreren Pfaden zu laden:
- `/public/logo.png`
- `./public/logo.png`
- `/COMPENSION%202025%20-%20(gro%C3%9F)%20transparenter%20Hintergrund[81].png`
- `/portal/resources/cc/favicon-32x32.png`

## Zukünftig

- API-Endpunkte dokumentieren
- Testdaten für Entwicklung bereitstellen
- Error Handling verbessern
- Loading States optimieren

