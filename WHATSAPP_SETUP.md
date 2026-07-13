# WhatsApp 2FA Setup mit c-orchestra.de

## Übersicht

Der Preisrechner sendet 2FA-Codes per WhatsApp über einen Webhook an Ihren c-orchestra.de Automator.

## Webhook-Payload

Der Preisrechner sendet folgende Daten an Ihren Webhook:

```json
{
  "phone": "491701234567",
  "message": "🔐 *COMPENSION Preisrechner*\n\nIhr Verifizierungscode: *123456*\n\nDieser Code ist 5 Minuten gültig.\n\nBitte geben Sie den Code nicht an Dritte weiter.",
  "code": "123456"
}
```

### Payload-Felder:

- **phone**: Telefonnummer im Format `491701234567` (ohne +)
- **message**: Fertig formatierte WhatsApp-Nachricht mit Code
- **code**: Nur der 6-stellige Code (für zusätzliche Logik)

## Setup in c-orchestra.de

### Schritt 1: Webhook in c-orchestra.de erstellen

1. Loggen Sie sich in c-orchestra.de ein
2. Erstellen Sie ein neues Szenario/Workflow
3. Fügen Sie einen **Webhook-Trigger** hinzu
4. Kopieren Sie die generierte Webhook-URL

### Schritt 2: WhatsApp-Nachricht konfigurieren

Im c-orchestra.de Workflow:

1. Fügen Sie nach dem Webhook einen **WhatsApp-Schritt** hinzu
2. Konfigurieren Sie:
   - **Empfänger**: `{{phone}}` (aus Webhook-Daten)
   - **Nachricht**: `{{message}}` (aus Webhook-Daten)

### Schritt 3: Webhook-URL im Preisrechner hinterlegen

Erstellen Sie eine `.env`-Datei im Preisrechner-Verzeichnis:

```env
WHATSAPP_WEBHOOK_URL=https://ihre-c-orchestra-webhook-url.de
```

Optional mit API-Key:

```env
WHATSAPP_WEBHOOK_URL=https://ihre-c-orchestra-webhook-url.de
WHATSAPP_WEBHOOK_API_KEY=ihr_api_key
```

## Beispiel c-orchestra.de Workflow

```
1. Webhook-Trigger
   ↓ empfängt: phone, message, code
   
2. WhatsApp-Nachricht senden
   ↓ an: {{phone}}
   ↓ text: {{message}}
   
3. Erfolg zurückmelden (HTTP 200)
```

## Test der Verbindung

Sie können die Webhook-Verbindung testen:

```python
python -c "from whatsapp_service import WhatsAppService; ws = WhatsAppService(); ws.test_webhook()"
```

## Telefonnummer-Format

### Input (Berater-Datenbank):
- `+491701234567` ✅
- `01701234567` ✅
- `0170 123 4567` ✅

### Output (an c-orchestra.de):
- `491701234567` (ohne +)

WhatsApp benötigt Nummern im internationalen Format ohne das +-Zeichen.

## Entwicklungsmodus

Ohne `.env`-Konfiguration werden die Codes in der Konsole ausgegeben:

```
==================================================
WhatsApp würde gesendet an: 491701234567
2FA-Code: 123456
==================================================
```

Dies ist nützlich für Tests ohne WhatsApp-Verbindung.

## Fehlerbehebung

### Webhook nicht erreichbar

**Symptom**: "Webhook-Verbindungsfehler: Automator nicht erreichbar"

**Lösung**:
1. Prüfen Sie die Webhook-URL in der `.env`-Datei
2. Stellen Sie sicher, dass der c-orchestra.de Workflow aktiv ist
3. Testen Sie die URL mit curl:
   ```bash
   curl -X POST https://ihre-webhook-url \
     -H "Content-Type: application/json" \
     -d '{"test": true, "phone": "491701234567", "message": "Test"}'
   ```

### Webhook-Timeout

**Symptom**: "Webhook-Timeout: Automator antwortet nicht"

**Lösung**:
- Der Webhook sollte innerhalb von 10 Sekunden antworten
- Optimieren Sie Ihren c-orchestra.de Workflow
- Entfernen Sie unnötige Verzögerungen

### WhatsApp-Nachricht kommt nicht an

**Lösung**:
1. Prüfen Sie in c-orchestra.de, ob der Webhook-Trigger ausgelöst wurde
2. Überprüfen Sie das Telefonnummer-Format im Berater-Profil
3. Stellen Sie sicher, dass die WhatsApp-Integration in c-orchestra.de korrekt konfiguriert ist

## Sicherheit

### API-Key verwenden (empfohlen)

Schützen Sie Ihren Webhook mit einem API-Key:

1. Generieren Sie einen sicheren API-Key
2. Konfigurieren Sie c-orchestra.de, um den Key zu prüfen (Header: `X-API-Key`)
3. Setzen Sie den Key in `.env`:
   ```env
   WHATSAPP_WEBHOOK_API_KEY=ihr_sicherer_key
   ```

### HTTPS verwenden

Stellen Sie sicher, dass Ihre Webhook-URL HTTPS verwendet.

## Kosten

Die Kosten hängen von Ihrer c-orchestra.de Konfiguration und WhatsApp-Provider ab.

**Geschätzt**:
- 1 Login = 1 WhatsApp-Nachricht
- 100 Logins/Monat = 100 Nachrichten

Prüfen Sie die Preise bei Ihrem WhatsApp-Provider.

## Alternative: Direkte WhatsApp Business API

Falls Sie die WhatsApp Business API direkt nutzen möchten, können Sie `whatsapp_service.py` anpassen, um direkt mit der API zu kommunizieren statt über einen Webhook.
