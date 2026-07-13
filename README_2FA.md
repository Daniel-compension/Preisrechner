# Zwei-Faktor-Authentifizierung (2FA) für den Preisrechner

## Übersicht

Der Preisrechner wurde um ein vollständiges 2-Faktor-Authentifizierungssystem erweitert. Berater müssen sich nun mit Benutzername und Passwort anmelden und erhalten anschließend einen 6-stelligen Verifizierungscode per SMS auf ihre hinterlegte Telefonnummer.

## Features

- ✅ Sichere Passwort-Authentifizierung (SHA-256 Hash)
- ✅ SMS-basierte 2FA mit 6-stelligen Codes
- ✅ Code-Ablauf nach 5 Minuten
- ✅ Einmalige Code-Verwendung
- ✅ SQLite-Datenbank für Benutzerverwaltung
- ✅ Verwaltungstool für Berater
- ✅ Session-Management in Streamlit

## Installation

### 1. Abhängigkeiten installieren

```bash
pip install -r requirements.txt
```

### 2. Twilio-Konfiguration (für SMS-Versand)

#### Twilio-Konto erstellen

1. Registrieren Sie sich bei [Twilio](https://www.twilio.com/try-twilio)
2. Holen Sie sich Ihre Zugangsdaten von der [Twilio Console](https://console.twilio.com)
3. Kaufen oder konfigurieren Sie eine Telefonnummer bei Twilio

#### Umgebungsvariablen konfigurieren

Erstellen Sie eine `.env`-Datei im Projektverzeichnis:

```bash
cp .env.example .env
```

Tragen Sie Ihre Twilio-Zugangsdaten ein:

```env
TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
TWILIO_AUTH_TOKEN=your_auth_token_here
TWILIO_PHONE_NUMBER=+491234567890
```

**Hinweis:** Ohne Twilio-Konfiguration werden die Codes in der Konsole ausgegeben (nur für Entwicklung/Tests geeignet).

### 3. Ersten Berater anlegen

Führen Sie das Setup-Script aus:

```bash
python setup_berater.py
```

Wählen Sie Option 1 und geben Sie die Daten ein:

```
Benutzername: max.mustermann
Vollständiger Name: Max Mustermann
Telefonnummer: +491701234567 (oder 01701234567)
Passwort: [Ihr sicheres Passwort]
```

## Verwendung

### Anwendung starten

```bash
streamlit run main.py
```

### Login-Prozess

1. **Login-Seite**: Geben Sie Benutzername und Passwort ein
2. **SMS-Versand**: Bei erfolgreicher Anmeldung wird ein 6-stelliger Code an die hinterlegte Telefonnummer gesendet
3. **2FA-Verifizierung**: Geben Sie den erhaltenen Code ein
4. **Preisrechner**: Nach erfolgreicher Verifizierung können Sie den Preisrechner verwenden

### Berater verwalten

Mit dem `setup_berater.py`-Script können Sie:

1. **Neue Berater hinzufügen**
2. **Alle Berater auflisten**
3. **Berater deaktivieren**

## Architektur

### Dateien

- `main.py` - Hauptanwendung mit Login, 2FA und Preisrechner
- `auth_utils.py` - Authentifizierungs- und 2FA-Logik
- `sms_service.py` - SMS-Versand via Twilio
- `setup_berater.py` - Verwaltungstool für Berater
- `preisrechner.db` - SQLite-Datenbank (wird automatisch erstellt)

### Datenbankschema

#### Tabelle: `berater`
- `id` - Eindeutige ID
- `username` - Benutzername (unique)
- `password_hash` - SHA-256 Hash des Passworts
- `telefonnummer` - Telefonnummer für SMS
- `name` - Vollständiger Name
- `aktiv` - Status (1 = aktiv, 0 = deaktiviert)
- `erstellt_am` - Erstellungszeitpunkt

#### Tabelle: `twofa_codes`
- `id` - Eindeutige ID
- `berater_id` - Referenz zum Berater
- `code` - 6-stelliger Verifizierungscode
- `erstellt_am` - Erstellungszeitpunkt
- `abgelaufen_am` - Ablaufzeitpunkt (erstellt_am + 5 Minuten)
- `verwendet` - Status (0 = unbenutzt, 1 = verwendet)

## Sicherheitsaspekte

### ✅ Implementierte Sicherheitsmaßnahmen

1. **Passwort-Hashing**: Passwörter werden mit SHA-256 gehasht gespeichert
2. **Code-Ablauf**: 2FA-Codes sind nur 5 Minuten gültig
3. **Einmaliger Code**: Codes können nur einmal verwendet werden
4. **Code-Cleanup**: Alte Codes werden automatisch entfernt
5. **Session-Management**: Sichere Session-Verwaltung über Streamlit

### 🔒 Empfohlene Zusatzmaßnahmen (optional)

1. **HTTPS**: Betreiben Sie die Anwendung über HTTPS
2. **Rate-Limiting**: Begrenzen Sie Login-Versuche
3. **Passwort-Komplexität**: Erzwingen Sie starke Passwörter
4. **Audit-Logging**: Protokollieren Sie Login-Versuche

## Troubleshooting

### Problem: SMS werden nicht versendet

**Lösung 1**: Überprüfen Sie die Twilio-Konfiguration in der `.env`-Datei

**Lösung 2**: Stellen Sie sicher, dass die Telefonnummer im richtigen Format ist (+491234567890)

**Lösung 3**: Überprüfen Sie Ihr Twilio-Guthaben

**Lösung 4 (Entwicklung)**: Ohne Twilio-Config werden Codes in der Konsole ausgegeben

### Problem: Code ist abgelaufen

**Lösung**: Codes sind nur 5 Minuten gültig. Melden Sie sich erneut an, um einen neuen Code zu erhalten.

### Problem: Berater kann sich nicht anmelden

**Lösung 1**: Überprüfen Sie mit `setup_berater.py` (Option 2), ob der Berater existiert und aktiv ist

**Lösung 2**: Stellen Sie sicher, dass Benutzername und Passwort korrekt sind

## Kosten

### Twilio-Kosten (Stand 2026)

- **SMS Deutschland**: ca. 0,075 € pro SMS
- **SMS International**: variiert je nach Land

**Geschätzter Aufwand**:
- 1 Login = 1 SMS = ~0,075 €
- 100 Logins/Monat = ~7,50 €/Monat

## Support

Bei Fragen oder Problemen wenden Sie sich bitte an den technischen Support.
