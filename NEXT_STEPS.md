# Nächste Schritte für das Dashboard

## Status

✅ HTML-Struktur erstellt
✅ CSS Styling vollständig (COMPENSION Farbpalette)
✅ Responsive Layout implementiert
✅ UI-Komponenten fertig
✅ Dokumentation erstellt
⚠️ **JavaScript muss noch inline eingefügt werden**

## JavaScript Integration

Die `dashboard.html` Datei hat aktuell diese Zeile (1104):
```html
<script src="dashboard.js"></script>
```

Diese muss ersetzt werden durch das vollständige inline `<script>...</script>` Block aus dem Original.

### Erforderliches JavaScript umfasst:

1. **Konfiguration & State**
   - API Base URLs (V1/V2)
   - Access Token Management
   - Selected Company/Person State
   - Display Period State

2. **API Functions**
   - `apiV2()` - V2 API Calls mit Bearer Token
   - `apiV1()` - V1 API Calls mit Token Parameter
   - Error Handling & JSON Parsing

3. **Authentication**
   - `doLogin()` - Login mit Username/Password
   - `doLogout()` - Logout und State Reset
   - Token Storage

4. **Company Management**
   - `runCompanySearch()` - Mandantensuche
   - `selectCompany()` - Mandant auswählen
   - `loadCompanyDetails()` - Firmendetails laden
   - `clearCompanySelectionUI()` - UI Reset

5. **KPI Loading**
   - `loadCompanyKpis()` - KPIs berechnen
   - `fetchAllCompanyPersons()` - Alle Mitarbeiter laden
   - Beitragssummen aggregieren

6. **Contract Overview Widget**
   - `fetchAllCompanyContracts()` - Alle Verträge laden
   - `loadContractOverview()` - Übersicht rendern
   - `populateContractFilters()` - Filter befüllen
   - `renderContractOverview()` - Tabelle rendern mit Filtern

7. **Person Management**
   - `searchPersons()` - Mitarbeitersuche
   - `selectPerson()` - Person auswählen
   - `loadPersonDetails()` - Personendaten laden
   - `renderPersonResults()` - Suchergebnisse anzeigen

8. **Contract Management**
   - `loadPersonContracts()` - Verträge einer Person laden
   - `renderContractsTablesFiltered()` - bAV/bKV Tabellen rendern
   - `openContractModal()` - Modal für Vertragsdetails
   - `loadContractDetails()` - Vollständige Vertragsdaten laden

9. **Helper Functions**
   - `euro()` - Währungsformatierung
   - `formatDate()` - Datumsformatierung
   - `humanStatus()` - Status-Mapping
   - `resolveInsurerLogo()` - Logo-Pfade
   - `renderDonut()` - SVG Donut Chart
   - `renderObjectRecursive()` - JSON Debug-Tabelle

10. **Event Listeners**
    - Login/Logout Buttons
    - Company Search
    - Person Search
    - Contract Filters
    - Modal Close
    - CSV Export
    - Period Select (Jahr/Monat)

11. **CSV Export**
    - `btnExportCsv` Handler
    - Vertragsdaten als CSV formatieren
    - Download-Link generieren

12. **Initialization**
    - `setLogoSrc()` - Logo laden (Fallback-Chain)
    - `refreshPeriodLabels()` - UI Labels aktualisieren
    - Initial UI State setzen

## Schnelle Integration

Um das JavaScript hinzuzufügen:

```bash
# 1. Original HTML-Datei öffnen (mit komplettem JavaScript)
# 2. Zeilen ~1104 bis ~2300 kopieren (das <script>...</script> Block)
# 3. In dashboard.html Zeile 1104 einfügen:

# Mit sed (Linux/Mac):
sed -i '1104d' dashboard.html  # Alte Zeile löschen
# Dann manuell das <script> Block einfügen

# ODER: Python-Script verwenden
python3 << 'EOF'
with open('dashboard_vollständig.html', 'r') as f:
    full = f.read()
# Extrahiere JavaScript zwischen <script> und </script>
start = full.find('<script>')
end = full.find('</script>', start) + 9
js_block = full[start:end]

# Lese aktuelle dashboard.html
with open('dashboard.html', 'r') as f:
    current = f.read()

# Ersetze die Zeile
new = current.replace('    <script src="dashboard.js"></script>', js_block)

with open('dashboard.html', 'w') as f:
    f.write(new)
EOF
```

## Verification

Nach dem Einfügen:

1. Datei in Browser öffnen
2. Browser Console überprüfen (keine Errors)
3. Entwickler-Tools → Network → API-Calls beobachten
4. Login testen
5. Mandant auswählen
6. Mitarbeiter suchen
7. Vertragsdetails öffnen

## Empfohlener Workflow

1. JavaScript aus Original extrahieren
2. Als `dashboard-inline.html` speichern
3. Testen
4. Committen:
   ```bash
   git add dashboard.html
   git commit -m "Add complete inline JavaScript to dashboard"
   git push
   ```

