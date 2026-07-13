# Zwei-Faktor-Authentifizierung (2FA) für den Preisrechner

## Übersicht

Der Preisrechner wurde um ein vollständiges 2-Faktor-Authentifizierungssystem erweitert. Berater müssen sich nun mit Benutzername und Passwort anmelden und erhalten anschließend einen 6-stelligen Verifizierungscode per WhatsApp auf ihre hinterlegte Telefonnummer.

## Features

- ✅ Sichere Passwort-Authentifizierung (SHA-256 Hash)
- ✅ WhatsApp-basierte 2FA mit 6-stelligen Codes
- ✅ Integration mit c-orchestra.de Automator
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

### 2. WhatsApp-Webhook-Konfiguration (für WhatsApp-Versand)

#### Webhook in c-orchestra.de erstellen

1. Loggen Sie sich in c-orchestra.de ein
2. Erstellen Sie einen neuen Workflow/Szenario
3. Fügen Sie einen **Webhook-Trigger** hinzu
4. Fügen Sie einen **WhatsApp-Schritt** hinzu:
   - Empfänger: `{{phone}}` (aus Webhook-Daten)
   - Nachricht: `{{message}}` (aus Webhook-Daten)
5. Kopieren Sie die Webhook-URL

Detaillierte Anleitung: [WHATSAPP_SETUP.md](WHATSAPP_SETUP.md)

#### Umgebungsvariablen konfigurieren

Erstellen Sie eine `.env`-Datei im Projektverzeichnis:

```bash
cp .env.example .env
```

Tragen Sie Ihre Webhook-URL ein:

```env
WHATSAPP_WEBHOOK_URL=https://ihre-c-orchestra-webhook-url.de
WHATSAPP_WEBHOOK_API_KEY=optional_api_key
```

**Hinweis:** Ohne Webhook-Konfiguration werden die Codes in der Konsole ausgegeben (nur für Entwicklung/Tests geeignet).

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
2. **WhatsApp-Versand**: Bei erfolgreicher Anmeldung wird ein 6-stelliger Code per WhatsApp an die hinterlegte Telefonnummer gesendet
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
- `whatsapp_service.py` - WhatsApp-Versand via Webhook/c-orchestra.de
- `setup_berater.py` - Verwaltungstool für Berater
- `preisrechner.db` - SQLite-Datenbank (wird automatisch erstellt)

### Datenbankschema

#### Tabelle: `berater`
- `id` - Eindeutige ID
- `username` - Benutzername (unique)
- `password_hash` - SHA-256 Hash des Passworts
- `telefonnummer` - Telefonnummer für WhatsApp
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

### Problem: WhatsApp-Nachrichten werden nicht versendet

**Lösung 1**: Überprüfen Sie die Webhook-URL in der `.env`-Datei

**Lösung 2**: Stellen Sie sicher, dass der c-orchestra.de Workflow aktiv ist

**Lösung 3**: Testen Sie die Webhook-Verbindung (siehe WHATSAPP_SETUP.md)

**Lösung 4 (Entwicklung)**: Ohne Webhook-Config werden Codes in der Konsole ausgegeben

### Problem: Code ist abgelaufen

**Lösung**: Codes sind nur 5 Minuten gültig. Melden Sie sich erneut an, um einen neuen Code zu erhalten.

### Problem: Berater kann sich nicht anmelden

**Lösung 1**: Überprüfen Sie mit `setup_berater.py` (Option 2), ob der Berater existiert und aktiv ist

**Lösung 2**: Stellen Sie sicher, dass Benutzername und Passwort korrekt sind

## Kosten

### WhatsApp-Kosten

Die Kosten hängen von Ihrem c-orchestra.de Plan und WhatsApp-Provider ab.

**Geschätzter Aufwand**:
- 1 Login = 1 WhatsApp-Nachricht
- 100 Logins/Monat = 100 WhatsApp-Nachrichten

Prüfen Sie die Preise bei Ihrem WhatsApp Business API Provider oder in Ihrem c-orchestra.de Account.

## Support

Bei Fragen oder Problemen wenden Sie sich bitte an den technischen Support.
