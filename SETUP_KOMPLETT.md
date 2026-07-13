# Komplette 2FA-Einrichtung - Schritt für Schritt

Diese Anleitung führt Sie durch die komplette Einrichtung der WhatsApp-2FA für den Preisrechner.

---

## Überblick

```
┌─────────────────────────────────────────────────────────────┐
│                    SETUP-PROZESS                            │
└─────────────────────────────────────────────────────────────┘

1. Meta Business Manager
   ↓ Template erstellen & genehmigen lassen
   
2. c-orchestra.de
   ↓ Webhook & WhatsApp konfigurieren
   
3. Preisrechner
   ↓ .env konfigurieren & Berater anlegen
   
4. Testing
   ↓ Alles testen

5. FERTIG ✅
```

---

## Phase 1: Meta WhatsApp Template (ca. 24-48h)

### Schritt 1.1: Meta Business Manager öffnen

1. Gehen Sie zu: https://business.facebook.com
2. Wählen Sie Ihr Business Account
3. Klicken Sie auf: **WhatsApp Manager** → **Message Templates**

### Schritt 1.2: Neues Template erstellen

Klicken Sie auf **"Create Template"**

**Eingaben:**
- **Name**: `compension_preisrechner_2fa`
- **Kategorie**: `AUTHENTICATION` ← Wichtig!
- **Sprache**: `Deutsch (German)`

**Body Text:**
```
🔐 *COMPENSION Preisrechner - Login-Verifizierung*

Ihr Verifizierungscode lautet:

*{{1}}*

⏰ Gültigkeit: 5 Minuten
🔒 Einmalige Verwendung

Geben Sie diesen Code niemals an Dritte weiter!
```

**Button hinzufügen (optional):**
- **Typ**: `COPY_CODE`
- **Text**: `Code kopieren`

### Schritt 1.3: Template einreichen

1. Klicken Sie auf **"Submit"**
2. Warten Sie auf die Genehmigung (24-48h)
3. Sie erhalten eine E-Mail, wenn das Template genehmigt wurde

**Status prüfen:**
- Gehen Sie zu WhatsApp Manager → Message Templates
- Status sollte `APPROVED` sein

⏰ **WARTE-PHASE: 24-48 Stunden**

---

## Phase 2: c-orchestra.de konfigurieren (ca. 15 Min)

### Schritt 2.1: Neues Szenario erstellen

1. Login auf c-orchestra.de
2. **"Neues Szenario"** klicken
3. Name: `Preisrechner 2FA WhatsApp`

### Schritt 2.2: Webhook hinzufügen

1. Suchen Sie nach **"Webhooks"**
2. Wählen Sie **"Custom Webhook"**
3. Klicken Sie auf **"Create webhook"**
4. **WICHTIG**: Kopieren Sie die Webhook-URL!
   ```
   Beispiel: https://hook.c-orchestra.de/abc123xyz
   ```

### Schritt 2.3: WhatsApp-Modul hinzufügen

1. Klicken Sie auf das **+** nach dem Webhook
2. Suchen Sie Ihr **WhatsApp Business**-Modul
3. Wählen Sie **"Send Template Message"**

**Konfiguration:**
- **To (Empfänger)**: `{{1.phone}}`
- **Template Name**: `compension_preisrechner_2fa`
- **Language**: `de`
- **Template Variables**:
  - **Parameter 1**: `{{1.code}}`

### Schritt 2.4: Szenario aktivieren

1. Klicken Sie auf **"Save"**
2. Klicken Sie auf **"Turn ON"** / **"Aktivieren"**
3. Das Szenario läuft nun!

✅ **c-orchestra.de ist fertig konfiguriert**

---

## Phase 3: Preisrechner konfigurieren (ca. 10 Min)

### Schritt 3.1: Abhängigkeiten installieren

```bash
cd /pfad/zum/Preisrechner
pip install -r requirements.txt
```

### Schritt 3.2: .env-Datei erstellen

```bash
cp .env.example .env
nano .env
```

**Inhalt (.env):**
```env
# Webhook-URL von c-orchestra.de (aus Schritt 2.2)
WHATSAPP_WEBHOOK_URL=https://hook.c-orchestra.de/abc123xyz

# Template-Modus aktivieren
WHATSAPP_USE_TEMPLATE=true

# Template-Name (muss mit Meta übereinstimmen)
WHATSAPP_TEMPLATE_NAME=compension_preisrechner_2fa

# Sprache
WHATSAPP_TEMPLATE_LANGUAGE=de
```

Speichern mit: `CTRL+O`, `ENTER`, `CTRL+X`

### Schritt 3.3: Ersten Berater anlegen

```bash
python setup_berater.py
```

**Wählen Sie Option 1:**
```
Benutzername: max.mustermann
Vollständiger Name: Max Mustermann
Telefonnummer: +491701234567
Passwort: [Sicheres Passwort]
```

✅ **Preisrechner ist konfiguriert**

---

## Phase 4: Testing (ca. 10 Min)

### Test 1: Webhook-Verbindung

```bash
python test_webhook.py
```

**Erwartete Ausgabe:**
```
✅ Webhook ist erreichbar!
```

Falls Fehler: Prüfen Sie die Webhook-URL in `.env`

### Test 2: Test-Nachricht senden

Im `test_webhook.py` Dialog:
```
Möchten Sie eine Test-Nachricht senden? ja
Telefonnummer: +491701234567
```

**Prüfen Sie:**
- ✅ WhatsApp-Nachricht kam an?
- ✅ Nachricht nutzt das Template?
- ✅ Code ist sichtbar?

### Test 3: Kompletter Login-Flow

```bash
streamlit run main.py
```

1. Gehen Sie zur Login-Seite
2. Melden Sie sich mit dem Test-Berater an
3. Prüfen Sie: WhatsApp-Nachricht erhalten?
4. Geben Sie den Code ein
5. Prüfen Sie: Erfolgreich eingeloggt?

✅ **Wenn alle Tests erfolgreich: FERTIG!**

---

## Checkliste

### ☐ Meta Business Manager
- ☐ Template erstellt
- ☐ Template genehmigt (Status: APPROVED)
- ☐ Template-Name notiert: `compension_preisrechner_2fa`

### ☐ c-orchestra.de
- ☐ Szenario erstellt
- ☐ Webhook konfiguriert
- ☐ Webhook-URL kopiert
- ☐ WhatsApp-Modul hinzugefügt
- ☐ Template-Name konfiguriert
- ☐ Szenario aktiviert

### ☐ Preisrechner
- ☐ Dependencies installiert
- ☐ .env-Datei erstellt
- ☐ Webhook-URL eingetragen
- ☐ Template-Modus aktiviert (true)
- ☐ Mindestens 1 Berater angelegt

### ☐ Testing
- ☐ test_webhook.py erfolgreich
- ☐ Test-Nachricht empfangen
- ☐ Login-Flow funktioniert

---

## Troubleshooting

### Problem: Template wird nicht genehmigt

**Lösung:**
- Prüfen Sie, dass Kategorie `AUTHENTICATION` ist
- Nutzen Sie exakt den Text aus dieser Anleitung
- Warten Sie 48h, manchmal dauert es länger

### Problem: Webhook nicht erreichbar

**Lösung:**
```bash
# Prüfen Sie die URL
echo $WHATSAPP_WEBHOOK_URL

# Testen Sie manuell
curl -X POST $WHATSAPP_WEBHOOK_URL \
  -H "Content-Type: application/json" \
  -d '{"test": true}'
```

Wenn Fehler: Prüfen Sie, ob c-orchestra.de Szenario aktiviert ist.

### Problem: WhatsApp-Nachricht kommt nicht an

**Checkliste:**
1. ☐ Template in Meta genehmigt?
2. ☐ Template-Name richtig geschrieben?
3. ☐ Telefonnummer korrekt? (Format: 491234567890)
4. ☐ c-orchestra.de Szenario aktiviert?
5. ☐ WhatsApp Business API verbunden?

**Debug in c-orchestra.de:**
1. Gehen Sie zu: **Scenario** → **History**
2. Schauen Sie sich die letzten Ausführungen an
3. Prüfen Sie auf Fehler

### Problem: Code wird nicht angezeigt

**Lösung:**
- Schauen Sie in die Terminal/Konsole (wo `streamlit run` läuft)
- Dort sehen Sie Debug-Ausgaben
- Falls "WhatsApp würde gesendet" → `.env` nicht korrekt

---

## Kosten-Übersicht

### Einmalig:
- Meta WhatsApp Business API Setup: Kostenlos
- c-orchestra.de Account: Je nach Plan
- Preisrechner Setup: Kostenlos

### Laufend (pro Monat):
- Meta WhatsApp Template-Nachrichten: ~0,01 € pro Nachricht
- c-orchestra.de: Operations (je nach Plan)

**Beispiel bei 100 Logins/Tag:**
- 3.000 Nachrichten/Monat
- WhatsApp: ~30 €/Monat
- c-orchestra.de: Je nach Plan

---

## Sicherheit & Compliance

### ✅ DSGVO-konform
- Berater haben Telefonnummern selbst hinterlegt
- 2FA dient der Sicherheit (berechtigtes Interesse)
- Keine Marketing-Nachrichten

### ✅ WhatsApp Business Policy
- AUTHENTICATION-Template ist zugelassen
- Keine Spam-Nachrichten
- Nur bei Login-Versuch

### ✅ Technische Sicherheit
- SHA-256 Passwort-Hashing
- Codes nur 5 Minuten gültig
- Einmalige Verwendung
- Automatische Bereinigung alter Codes

---

## Support & Dokumentation

### Detaillierte Anleitungen:
- **META_WHATSAPP_TEMPLATE.md** - Meta Template-Erstellung
- **C-ORCHESTRA_2FA_SETUP.md** - c-orchestra.de Details
- **WHATSAPP_SETUP.md** - WhatsApp-Integration
- **README_2FA.md** - Vollständige 2FA-Dokumentation
- **QUICKSTART.md** - Schnellstart

### Bei Problemen:
1. Prüfen Sie diese Dokumentation
2. Schauen Sie in c-orchestra.de History
3. Nutzen Sie `test_webhook.py` zum Debuggen
4. Prüfen Sie Terminal-Output vom Preisrechner

---

## Produktiv-Gehen

Wenn alle Tests erfolgreich sind:

1. ✅ Weitere Berater anlegen: `python setup_berater.py`
2. ✅ Monitoring einrichten in c-orchestra.de
3. ✅ Berater über neue 2FA informieren
4. ✅ Erste Logins begleiten

**Viel Erfolg! 🚀**
