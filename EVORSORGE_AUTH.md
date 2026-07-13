# eVorsorge-Authentifizierung mit 2FA

## Übersicht

Berater melden sich mit ihren **eVorsorge-Zugangsdaten** am Preisrechner an. Nach erfolgreicher Authentifizierung gegen die eVorsorge API wird ein 2FA-Code per WhatsApp versendet.

```
┌─────────────────────────────────────────────────────────────┐
│                  AUTHENTIFIZIERUNGS-FLOW                    │
└─────────────────────────────────────────────────────────────┘

1. Berater gibt eVorsorge-Zugangsdaten ein
   ↓
2. Preisrechner prüft gegen eVorsorge API
   ↓
3. Bei Erfolg: Telefonnummer holen
   - Von eVorsorge (falls vorhanden)
   - Oder aus lokaler Datenbank
   ↓
4. 2FA-Code generieren & per WhatsApp senden
   ↓
5. Berater gibt Code ein
   ↓
6. Bei Erfolg: Zugriff auf Preisrechner
```

---

## eVorsorge API-Konfiguration

### 1. .env-Datei erstellen

```bash
cp .env.example .env
nano .env
```

### 2. eVorsorge API-Einstellungen

```env
# eVorsorge API-URL
EVORSORGE_API_URL=https://api.evorsorge.de/v1

# Optional: API-Key (falls eVorsorge einen benötigt)
EVORSORGE_API_KEY=your_api_key_here

# Optional: Timeout in Sekunden
EVORSORGE_API_TIMEOUT=10
```

**WICHTIG**: Passen Sie `EVORSORGE_API_URL` an die tatsächliche URL Ihrer eVorsorge-Installation an!

---

## Telefonnummern-Verwaltung

### Warum lokale Telefonnummern?

Telefonnummern werden **lokal gespeichert**, da sie möglicherweise nicht in eVorsorge verfügbar sind:

- **Szenario 1**: Telefonnummer in eVorsorge vorhanden → wird automatisch übernommen
- **Szenario 2**: Keine Telefonnummer in eVorsorge → muss lokal hinterlegt werden

### Telefonnummer hinterlegen

```bash
python setup_telefonnummern.py
```

**Option 1: Telefonnummer hinterlegen**
1. eVorsorge Benutzername eingeben
2. Telefonnummer eingeben (z.B. +491701234567)
3. Optional: eVorsorge-Zugangsdaten verifizieren

**Option 2: Alle Telefonnummern auflisten**
- Zeigt alle hinterlegten Nummern

**Option 3: Telefonnummer aktualisieren**
- Ändert eine bestehende Nummer

**Option 4: API-Verbindungstest**
- Prüft, ob eVorsorge API erreichbar ist

---

## API-Endpunkte (Standard)

Der `evorsorge_client.py` geht von folgenden Standard-Endpunkten aus:

### Login/Authentifizierung
```
POST /auth/login
{
  "username": "max.mustermann",
  "password": "geheim"
}

Response (200 OK):
{
  "username": "max.mustermann",
  "id": "12345",
  "name": "Max Mustermann",
  "telefonnummer": "+491701234567",  // optional
  "email": "max@example.com",
  "token": "jwt_token_hier"  // optional
}
```

### Berater-Informationen
```
GET /berater/{username}
Authorization: Bearer {token}

Response (200 OK):
{
  "username": "max.mustermann",
  "name": "Max Mustermann",
  "telefonnummer": "+491701234567",
  ...
}
```

### Health-Check
```
GET /health

Response (200 OK):
{
  "status": "ok"
}
```

---

## Anpassung an Ihre eVorsorge API

Falls Ihre eVorsorge API andere Endpunkte oder Datenstrukturen nutzt, passen Sie `evorsorge_client.py` an:

### Beispiel: Andere Login-URL

```python
# In evorsorge_client.py, Methode authenticate()
response = self.session.post(
    f'{self.base_url}/api/v2/login',  # ← Ihre URL
    json={
        'username': username,
        'password': password
    },
    timeout=self.timeout
)
```

### Beispiel: Andere Response-Struktur

```python
# In evorsorge_client.py, Methode authenticate()
berater_data = {
    'username': data.get('benutzer'),  # ← Ihr Feldname
    'berater_id': data.get('berater_nr'),  # ← Ihr Feldname
    'name': data.get('vollname'),  # ← Ihr Feldname
    'telefonnummer': data.get('handy'),  # ← Ihr Feldname
    ...
}
```

### Beispiel: Basic Auth statt JSON

```python
response = self.session.post(
    f'{self.base_url}/auth/login',
    auth=(username, password),  # Basic Auth
    timeout=self.timeout
)
```

---

## Erste Schritte

### 1. eVorsorge API testen

```bash
python -c "from evorsorge_client import EVorsorgeClient; client = EVorsorgeClient(); client.test_connection()"
```

**Erwartete Ausgabe:**
```
✅ eVorsorge API erreichbar: https://api.evorsorge.de/v1
```

### 2. Manuellen Login testen

```bash
python -c "from evorsorge_client import EVorsorgeClient; client = EVorsorgeClient(); result = client.authenticate('TESTUSER', 'TESTPASS'); print(result)"
```

### 3. Telefonnummer hinterlegen

```bash
python setup_telefonnummern.py
```

Wählen Sie Option 1 und geben Sie ein:
- eVorsorge Benutzername
- Telefonnummer
- Optional: Zugangsdaten prüfen

### 4. Preisrechner starten

```bash
streamlit run main.py
```

Testen Sie den Login:
1. eVorsorge Benutzername + Passwort eingeben
2. WhatsApp-Code empfangen
3. Code eingeben → Zugriff

---

## Datenbank-Schema

### Tabelle: `berater_telefon`

Speichert Telefonnummern für eVorsorge-Benutzer:

```sql
CREATE TABLE berater_telefon (
    username TEXT PRIMARY KEY,
    telefonnummer TEXT NOT NULL,
    name TEXT,
    aktualisiert_am TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)
```

### Tabelle: `twofa_codes`

Speichert 2FA-Codes:

```sql
CREATE TABLE twofa_codes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL,
    code TEXT NOT NULL,
    erstellt_am TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    abgelaufen_am TIMESTAMP NOT NULL,
    verwendet INTEGER DEFAULT 0
)
```

**Keine Passwörter**: Passwörter werden **nicht** lokal gespeichert, sondern gegen eVorsorge geprüft!

---

## Sicherheit

### ✅ Was ist sicher:

1. **Keine lokalen Passwörter** - Alle Passwörter werden gegen eVorsorge API geprüft
2. **2FA für jeden Login** - Auch bei korrekten eVorsorge-Zugangsdaten
3. **Codes nur 5 Minuten gültig** - Zeitlich begrenzt
4. **Einmalige Verwendung** - Code kann nur einmal genutzt werden
5. **Automatische Bereinigung** - Alte Codes werden gelöscht

### ⚠️ Wichtige Hinweise:

1. **HTTPS verwenden** - Betreiben Sie die Anwendung über HTTPS
2. **API-Key schützen** - Speichern Sie EVORSORGE_API_KEY sicher in .env
3. **.env nicht committen** - In .gitignore (bereits enthalten)
4. **Telefonnummern verifizieren** - Stellen Sie sicher, dass Nummern korrekt sind

---

## Fehlerbehandlung

### Problem: eVorsorge API nicht erreichbar

**Symptom:**
```
❌ eVorsorge API nicht erreichbar: https://api.evorsorge.de/v1
```

**Lösung:**
1. Prüfen Sie EVORSORGE_API_URL in .env
2. Testen Sie die URL im Browser oder mit curl
3. Prüfen Sie Firewall/Netzwerk-Einstellungen
4. Ist die eVorsorge API online?

### Problem: Login funktioniert nicht

**Symptom:**
```
❌ eVorsorge Login fehlgeschlagen: Ungültige Zugangsdaten
```

**Lösung:**
1. Prüfen Sie Benutzername und Passwort
2. Testen Sie die Zugangsdaten direkt in eVorsorge
3. Schauen Sie in die Konsole für detaillierte Fehler

### Problem: Keine Telefonnummer

**Symptom:**
```
⚠️ Keine Telefonnummer für username hinterlegt!
```

**Lösung:**
1. Führen Sie `setup_telefonnummern.py` aus
2. Wählen Sie Option 1
3. Hinterlegen Sie die Telefonnummer

### Problem: 401 Unauthorized

**Symptom:**
```
❌ eVorsorge API Fehler: Status 401
```

**Lösung:**
1. Prüfen Sie EVORSORGE_API_KEY in .env
2. Ist der API-Key korrekt?
3. Ist der API-Key noch gültig?

---

## Migration von lokalem Auth

Falls Sie vorher das lokale Authentifizierungssystem (`auth_utils.py`) genutzt haben:

### Daten migrieren

Die Telefonnummern können übernommen werden:

```sql
-- Telefonnummern aus alter berater-Tabelle übernehmen
INSERT INTO berater_telefon (username, telefonnummer, name)
SELECT username, telefonnummer, name
FROM berater;
```

### Alte Tabelle löschen (optional)

```sql
DROP TABLE IF EXISTS berater;
```

**Hinweis**: Die `twofa_codes` Tabelle bleibt erhalten und funktioniert weiter.

---

## Entwicklung ohne eVorsorge API

Für lokale Tests ohne eVorsorge API:

### Mock-Modus aktivieren

Bearbeiten Sie `evorsorge_client.py`:

```python
def authenticate(self, username: str, password: str) -> Optional[Dict[str, Any]]:
    # MOCK-MODUS für Entwicklung
    if username == "test" and password == "test":
        return {
            'username': 'test',
            'berater_id': '99999',
            'name': 'Test Berater',
            'telefonnummer': None,  # Wird aus lokaler DB geholt
            'email': 'test@example.com'
        }
    
    # Normaler Ablauf...
```

---

## Support

Bei Fragen oder Problemen:
1. Prüfen Sie diese Dokumentation
2. Testen Sie mit `setup_telefonnummern.py` Option 4
3. Schauen Sie in die Konsolen-Ausgabe
4. Prüfen Sie die eVorsorge API-Dokumentation

---

## Nächste Schritte

1. ✅ eVorsorge API-URL konfigurieren
2. ✅ API-Verbindung testen
3. ✅ Telefonnummern hinterlegen
4. ✅ Login testen
5. ✅ WhatsApp 2FA konfigurieren (siehe SETUP_KOMPLETT.md)
6. ✅ Produktiv gehen
