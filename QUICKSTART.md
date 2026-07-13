# Quick Start - 2FA Preisrechner

## Schnellstart (5 Minuten)

### 1. Abhängigkeiten installieren

```bash
pip install -r requirements.txt
```

### 2. Ersten Berater anlegen

```bash
python setup_berater.py
```

Wählen Sie **Option 1** und geben Sie ein:

- **Benutzername**: z.B. `max.mustermann`
- **Name**: z.B. `Max Mustermann`
- **Telefonnummer**: z.B. `+491701234567` oder `01701234567`
- **Passwort**: Ein sicheres Passwort

### 3. Anwendung starten

```bash
streamlit run main.py
```

Die Anwendung öffnet sich automatisch im Browser unter http://localhost:8501

### 4. Anmelden

1. Geben Sie Benutzername und Passwort ein
2. Ein 6-stelliger Code wird in der **Konsole** angezeigt (ohne Twilio-Config)
3. Geben Sie den Code ein
4. Fertig! Sie können den Preisrechner nutzen

---

## WhatsApp mit c-orchestra.de einrichten (optional)

Für echte WhatsApp-Nachrichten verbinden Sie Ihren c-orchestra.de Automator:

### Schritt 1: Webhook in c-orchestra.de erstellen

1. Loggen Sie sich in c-orchestra.de ein
2. Erstellen Sie einen neuen Workflow mit Webhook-Trigger
3. Fügen Sie einen WhatsApp-Schritt hinzu:
   - Empfänger: `{{phone}}`
   - Nachricht: `{{message}}`
4. Kopieren Sie die Webhook-URL

### Schritt 2: Webhook-URL konfigurieren

Erstellen Sie eine `.env`-Datei:

```bash
cp .env.example .env
```

Tragen Sie Ihre Webhook-URL ein:

```env
WHATSAPP_WEBHOOK_URL=https://ihre-c-orchestra-webhook-url.de
```

### Schritt 3: Neustart

```bash
streamlit run main.py
```

Jetzt werden echte WhatsApp-Nachrichten versendet!

Detaillierte Anleitung: [WHATSAPP_SETUP.md](WHATSAPP_SETUP.md)

---

## Tipps

### Weitere Berater hinzufügen

```bash
python setup_berater.py
```

Wählen Sie Option 1

### Alle Berater anzeigen

```bash
python setup_berater.py
```

Wählen Sie Option 2

### Berater deaktivieren

```bash
python setup_berater.py
```

Wählen Sie Option 3

### Telefonnummer-Format

✅ Akzeptiert:
- `+491701234567` (empfohlen)
- `01701234567`
- `0170 123 4567`

❌ Nicht akzeptiert:
- `1701234567` (ohne Vorwahl)

---

## Problemlösung

### Code wird nicht angezeigt?

Schauen Sie in die **Terminal/Konsole**, wo Sie `streamlit run main.py` ausgeführt haben.

### Login funktioniert nicht?

1. Überprüfen Sie Benutzername und Passwort
2. Nutzen Sie `setup_berater.py` (Option 2) um zu prüfen, ob der Berater aktiv ist

### Code ist abgelaufen?

Codes sind 5 Minuten gültig. Klicken Sie auf "Abbrechen" und melden Sie sich erneut an.

---

Weitere Details siehe: [README_2FA.md](README_2FA.md)
