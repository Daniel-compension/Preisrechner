# c-orchestra.de Setup für 2FA WhatsApp-Codes

## Zweck
Diese Anleitung zeigt, wie Sie c-orchestra.de so konfigurieren, dass 2FA-Codes automatisch per WhatsApp an Berater gesendet werden.

---

## Schritt-für-Schritt Anleitung

### 1. In c-orchestra.de einloggen

Gehen Sie zu: https://c-orchestra.de

### 2. Neues Szenario erstellen

1. Klicken Sie auf **"Neues Szenario"** oder **"Create Scenario"**
2. Name: `Preisrechner 2FA WhatsApp`
3. Beschreibung: `Sendet 2FA-Verifizierungscodes per WhatsApp`

### 3. Webhook-Trigger hinzufügen

**Schritt 1: Webhook-Modul hinzufügen**
- Suchen Sie nach "Webhooks" oder "HTTP"
- Wählen Sie **"Custom Webhook"** oder **"Webhook empfangen"**
- Klicken Sie auf **"Create webhook"**

**Schritt 2: Webhook konfigurieren**
- **Webhook-Name**: `2FA Code Empfang`
- **Method**: `POST`
- **Data structure**: Automatisch erkennen (oder manuell definieren)

**Schritt 3: Webhook-URL kopieren**
- Kopieren Sie die generierte URL (z.B. `https://hook.c-orchestra.de/xxxxx`)
- **WICHTIG**: Speichern Sie diese URL für später!

### 4. Test-Daten senden (optional aber empfohlen)

Senden Sie Test-Daten, damit c-orchestra.de die Struktur erkennt:

```bash
curl -X POST https://ihre-webhook-url \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "491701234567",
    "message": "🔐 COMPENSION Preisrechner\n\nIhr Verifizierungscode: 123456\n\nDieser Code ist 5 Minuten gültig.",
    "code": "123456"
  }'
```

Nach dem Senden sollte c-orchestra.de die Datenstruktur erkannt haben.

### 5. WhatsApp-Modul hinzufügen

**Schritt 1: WhatsApp-Modul suchen**
- Klicken Sie auf das **+** nach dem Webhook
- Suchen Sie nach Ihrem WhatsApp-Modul
  - Mögliche Namen: "WhatsApp Business", "WhatsApp API", "Cloud API"
  - Falls noch nicht verbunden, verbinden Sie zuerst Ihr WhatsApp-Konto

**Schritt 2: WhatsApp-Aktion wählen**
- Wählen Sie **"Nachricht senden"** oder **"Send Message"**

**Schritt 3: WhatsApp-Nachricht konfigurieren**

**Wichtig**: Es gibt zwei Modi - **mit Template** (empfohlen) oder **ohne Template**

---

### Option A: MIT Template (empfohlen - Meta-konform)

**Voraussetzung**: Template in Meta Business Manager genehmigt (siehe META_WHATSAPP_TEMPLATE.md)

**WhatsApp-Modul konfigurieren:**

- **Typ**: Template Message
- **Template-Name**: `compension_preisrechner_2fa`
- **Sprache**: `de`
- **Parameter 1 ({{1}})**: `{{1.code}}` ← Der 6-stellige Code vom Webhook

**Vorteil**: 
- ✅ Meta-konform
- ✅ Keine 24h-Beschränkung
- ✅ Höhere Zustellrate

---

### Option B: OHNE Template (nur für Tests)

**ACHTUNG**: Funktioniert nur innerhalb 24h nach letzter Nachricht des Benutzers!

**Empfänger-Nummer:**
```
{{1.phone}}
```

**Nachrichtentext:**
```
{{1.message}}
```
*(Komplette formatierte Nachricht vom Webhook)*

**Nachteil**: 
- ❌ Nur innerhalb 24h-Fenster
- ❌ Meta kann Account sperren bei Missbrauch

### 6. Fehlerbehandlung hinzufügen (optional)

**Schritt 1: Error Handler hinzufügen**
- Rechtsklick auf WhatsApp-Modul
- Wählen Sie **"Add error handler"**

**Schritt 2: Fallback konfigurieren**
- Bei Fehler → E-Mail an Admin senden
- Oder: Slack-Benachrichtigung
- Oder: Fehler in Datenbank loggen

### 7. Szenario aktivieren

1. Klicken Sie auf **"Speichern"** oder **"Save"**
2. Klicken Sie auf **"Aktivieren"** oder **"Turn ON"**
3. Das Szenario läuft nun automatisch bei jedem Webhook-Aufruf

### 8. Webhook-URL im Preisrechner hinterlegen

**Schritt 1: .env-Datei erstellen**
```bash
cd /pfad/zum/Preisrechner
cp .env.example .env
nano .env
```

**Schritt 2: Webhook-URL eintragen**
```env
WHATSAPP_WEBHOOK_URL=https://hook.c-orchestra.de/xxxxx
```

**Schritt 3: Optional - API-Key hinzufügen**
Falls Sie den Webhook absichern möchten:
```env
WHATSAPP_WEBHOOK_API_KEY=ihr_sicherer_key_12345
```

Dann in c-orchestra.de im Webhook-Modul einen Filter hinzufügen:
```
Header "X-API-Key" = "ihr_sicherer_key_12345"
```

### 9. Test durchführen

**Schritt 1: Test-Script ausführen**
```bash
python test_webhook.py
```

Das Script wird:
1. Webhook-Verbindung prüfen
2. Optional: Test-Nachricht senden

**Schritt 2: Echten Login-Test**
```bash
streamlit run main.py
```

1. Melden Sie sich mit einem Berater-Account an
2. Prüfen Sie, ob die WhatsApp-Nachricht ankommt
3. Geben Sie den Code ein

---

## Datenfluss verstehen

```
┌─────────────────┐
│  Preisrechner   │
│   (main.py)     │
└────────┬────────┘
         │ HTTP POST
         │ {phone, message, code}
         ↓
┌─────────────────┐
│  c-orchestra.de │
│   Webhook       │
└────────┬────────┘
         │ empfängt Daten
         ↓
┌─────────────────┐
│  c-orchestra.de │
│   WhatsApp      │
└────────┬────────┘
         │ sendet WhatsApp
         ↓
┌─────────────────┐
│   WhatsApp      │
│   Berater       │
└─────────────────┘
```

---

## Payload-Struktur (Referenz)

Der Preisrechner sendet unterschiedliche Payloads je nach Konfiguration:

### MIT Template (WHATSAPP_USE_TEMPLATE=true):

```json
{
  "phone": "491701234567",
  "use_template": true,
  "template_name": "compension_preisrechner_2fa",
  "template_language": "de",
  "template_variables": ["123456"],
  "code": "123456",
  "message": "🔐 COMPENSION...(Fallback)"
}
```

**In c-orchestra.de verwenden:**
- Template-Name: `{{1.template_name}}`
- Sprache: `{{1.template_language}}`
- Variable 1: `{{1.template_variables[0]}}` oder einfacher `{{1.code}}`

### OHNE Template (WHATSAPP_USE_TEMPLATE=false):

```json
{
  "phone": "491701234567",
  "use_template": false,
  "message": "🔐 *COMPENSION Preisrechner*\n\nIhr Verifizierungscode: *123456*\n...",
  "code": "123456"
}
```

**In c-orchestra.de verwenden:**
- Nachricht: `{{1.message}}`

### Feld-Beschreibungen:

| Feld | Typ | Beschreibung | Beispiel |
|------|-----|--------------|----------|
| `phone` | string | Telefonnummer ohne + | `"491701234567"` |
| `use_template` | boolean | Template-Modus aktiv? | `true` oder `false` |
| `template_name` | string | Meta Template-Name | `"compension_preisrechner_2fa"` |
| `template_language` | string | Template-Sprache | `"de"` |
| `template_variables` | array | Array mit Variablen | `["123456"]` |
| `code` | string | 6-stelliger Code | `"123456"` |
| `message` | string | Formatierte Nachricht (Fallback) | `"🔐 COMPENSION..."` |

---

## Best Practices

### ✅ Empfehlungen:

1. **Nutzen Sie `{{1.message}}`** - Die Nachricht ist bereits formatiert
2. **Aktivieren Sie Fehlerbehandlung** - Damit Sie bei Problemen informiert werden
3. **Testen Sie mit echter Nummer** - Senden Sie sich selbst eine Test-Nachricht
4. **Überwachen Sie das Szenario** - Prüfen Sie regelmäßig die Logs in c-orchestra.de
5. **Sichern Sie den Webhook ab** - Nutzen Sie einen API-Key

### ⚠️ Häufige Fehler:

1. **Falsches Telefonnummer-Format**
   - ❌ `+491234567890` (mit +)
   - ✅ `491234567890` (ohne +)

2. **WhatsApp-Nummer nicht verifiziert**
   - Stellen Sie sicher, dass die Nummer in WhatsApp Business registriert ist

3. **Szenario nicht aktiviert**
   - Vergessen Sie nicht, das Szenario zu aktivieren!

4. **Webhook-URL falsch**
   - Kopieren Sie die vollständige URL inklusive https://

---

## Telefonnummer-Format

### In der Berater-Datenbank (egal welches Format):
- `+491701234567` ✅
- `01701234567` ✅
- `0170 123 4567` ✅
- `+49 170 1234567` ✅

### An c-orchestra.de (automatisch konvertiert):
- `491701234567` (ohne + und Leerzeichen)

---

## Sicherheit

### Webhook absichern

**Option 1: API-Key im Header**
```env
WHATSAPP_WEBHOOK_API_KEY=geheim_xyz123
```

In c-orchestra.de: Filter hinzufügen
```
Header "X-API-Key" = "geheim_xyz123"
```

**Option 2: IP-Whitelist**
- Beschränken Sie in c-orchestra.de die erlaubten IPs

**Option 3: HTTPS**
- Wird von c-orchestra.de standardmäßig verwendet ✅

---

## Monitoring & Logs

### In c-orchestra.de:

1. **Execution History** - Zeigt alle Webhook-Aufrufe
2. **Errors** - Zeigt fehlgeschlagene Durchläufe
3. **Statistics** - Übersicht über Erfolgsrate

### Im Preisrechner:

```bash
# Webhook-Verbindung testen
python test_webhook.py

# Logs in der Konsole prüfen
streamlit run main.py
# Schauen Sie auf Ausgaben wie:
# ✅ WhatsApp-Code erfolgreich an ... gesendet
# ❌ Webhook-Fehler: ...
```

---

## Kosten

Die Kosten hängen von Ihrem c-orchestra.de Plan und WhatsApp Business API Provider ab.

**Typische Kosten:**
- c-orchestra.de: Operations/Ausführungen
- WhatsApp Business API: Pro Nachricht (ca. 0,005 - 0,05 € je nach Provider)

**Geschätzt für 100 Berater:**
- 2 Logins/Tag/Berater = 200 2FA-Nachrichten/Tag
- ~6.000 Nachrichten/Monat
- Kosten: Je nach Provider ca. 30-300 €/Monat

---

## Support

Bei Problemen:
1. Prüfen Sie c-orchestra.de Execution History
2. Prüfen Sie Preisrechner Konsolen-Output
3. Nutzen Sie `test_webhook.py` zum Debuggen
4. Kontaktieren Sie c-orchestra.de Support bei Webhook-Problemen

---

## Nächste Schritte

Nach erfolgreichem Setup:

1. ✅ Webhook-URL ist konfiguriert
2. ✅ c-orchestra.de Szenario läuft
3. ✅ Test erfolgreich

**Dann:**
- Fügen Sie weitere Berater hinzu: `python setup_berater.py`
- Testen Sie den kompletten Login-Flow
- Monitoren Sie die ersten Logins in c-orchestra.de
