# WhatsApp Business API - Message Template für 2FA

## Warum ein Template?

Meta/WhatsApp erlaubt das Senden von Nachrichten außerhalb des 24-Stunden-Fensters nur mit **vorab genehmigten Message Templates**.

Für 2FA (Two-Factor Authentication) gibt es eine spezielle Template-Kategorie: **AUTHENTICATION**

---

## Template erstellen in Meta Business Manager

### Schritt 1: Meta Business Manager öffnen

1. Gehen Sie zu: https://business.facebook.com
2. Wählen Sie Ihr Business Account
3. Navigieren Sie zu: **WhatsApp Manager** → **Message Templates**

### Schritt 2: Neues Template erstellen

Klicken Sie auf **"Create Template"** / **"Vorlage erstellen"**

---

## Template-Konfiguration

### Template-Name:
```
compension_preisrechner_2fa
```
*(Nur Kleinbuchstaben, Zahlen und Unterstriche erlaubt)*

### Kategorie:
```
AUTHENTICATION
```
**WICHTIG**: Wählen Sie diese Kategorie für 2FA-Codes!

### Sprache:
```
Deutsch (German)
```

### Security Disclaimer:
```
Aktiviert ✓
```
*(Bei AUTHENTICATION-Templates automatisch aktiviert)*

---

## Template-Inhalt

### Body Text (Nachrichtentext):

```
🔐 *COMPENSION Preisrechner - Login-Verifizierung*

Ihr Verifizierungscode lautet:

*{{1}}*

⏰ Gültigkeit: 5 Minuten
🔒 Einmalige Verwendung

Geben Sie diesen Code niemals an Dritte weiter!
```

### Variablen:

- **{{1}}** = Der 6-stellige 2FA-Code

### Add Security Recommendation (wird automatisch hinzugefügt):

Meta fügt automatisch einen Sicherheitshinweis hinzu, der in etwa so aussieht:
```
⚠️ Zur Kontosicherheit: Facebook wird Sie niemals nach diesem Code fragen.
```

### Button (Optional - empfohlen für bessere UX):

**Button-Typ**: COPY_CODE
**Text**: Code kopieren
**Code**: {{1}}

Damit kann der Berater den Code direkt kopieren.

---

## Alternative: One-Time Password (OTP) Template

Falls verfügbar, nutzen Sie das spezielle **OTP-Template-Format**:

### Template-Typ: 
```
ONE_TIME_PASSWORD
```

### Body Text:
```
*{{1}}* ist dein COMPENSION Preisrechner Verifizierungscode. 

Gültigkeit: {{2}} Minuten.
```

### Variablen:
- **{{1}}** = 6-stelliger Code
- **{{2}}** = Gültigkeitsdauer (z.B. "5")

### Add Security Button:
```
✓ Aktiviert
```
Fügt automatisch einen "Copy Code" Button hinzu.

---

## Template einreichen

1. **Review**: Prüfen Sie alle Eingaben
2. **Submit**: Klicken Sie auf "Submit" / "Einreichen"
3. **Warten**: Meta prüft das Template (normalerweise innerhalb von 24 Stunden)
4. **Status prüfen**: Schauen Sie regelmäßig nach dem Genehmigungsstatus

---

## Nach der Genehmigung

### Template-ID notieren

Nach der Genehmigung erhalten Sie:
- **Template-Name**: `compension_preisrechner_2fa`
- **Template-ID**: `123456789` (Beispiel)
- **Status**: `APPROVED`

---

## Integration in c-orchestra.de

### Option 1: WhatsApp Business API direkt

Falls Sie die WhatsApp Business API direkt in c-orchestra.de nutzen:

**API-Aufruf:**
```json
{
  "messaging_product": "whatsapp",
  "to": "491701234567",
  "type": "template",
  "template": {
    "name": "compension_preisrechner_2fa",
    "language": {
      "code": "de"
    },
    "components": [
      {
        "type": "body",
        "parameters": [
          {
            "type": "text",
            "text": "123456"
          }
        ]
      },
      {
        "type": "button",
        "sub_type": "url",
        "index": 0,
        "parameters": [
          {
            "type": "text",
            "text": "123456"
          }
        ]
      }
    ]
  }
}
```

### Option 2: WhatsApp-Provider (z.B. Twilio, MessageBird, 360dialog)

Die meisten Provider haben eigene Wrapper für Templates:

**Beispiel mit Twilio:**
```json
{
  "ContentSid": "HX1234567890...",
  "ContentVariables": {
    "1": "123456"
  },
  "To": "whatsapp:+491701234567",
  "From": "whatsapp:+49..."
}
```

---

## Code-Anpassung für Template

Aktualisieren Sie `whatsapp_service.py`:

```python
# Für Template-basierte Nachrichten
payload = {
    "phone": telefonnummer,
    "template_name": "compension_preisrechner_2fa",
    "template_language": "de",
    "template_variables": [code],
    "code": code
}
```

Und in c-orchestra.de:
1. Empfangen Sie diese Daten im Webhook
2. Rufen Sie WhatsApp API mit Template auf
3. Setzen Sie `{{1}}` = `{{webhook.code}}`

---

## Wichtige Hinweise

### ✅ Vorteile von Authentication Templates:

1. **Höhere Zustellrate** - Von Meta priorisiert
2. **Compliance** - Entspricht WhatsApp-Richtlinien
3. **Keine 24h-Beschränkung** - Templates können jederzeit gesendet werden
4. **Professionell** - Einheitliches Format
5. **Copy-Button** - Bessere User Experience

### ⚠️ Einschränkungen:

1. **Genehmigung erforderlich** - Dauert 1-48 Stunden
2. **Fester Text** - Nur Variablen können geändert werden
3. **Nicht editierbar** - Nach Genehmigung nicht mehr änderbar (neue Version erstellen)

### 🔄 Template-Updates:

Um den Text zu ändern:
1. Erstellen Sie ein neues Template mit anderem Namen
2. Reichen Sie es zur Genehmigung ein
3. Nach Genehmigung: Code anpassen, um neues Template zu nutzen

---

## Fallback: Ohne Template (Entwicklung)

Für Tests OHNE Template (nur wenn Berater vorher dem WhatsApp-Kontakt zugestimmt haben):

```python
# Nur für Tests - nicht für Produktion!
payload = {
    "phone": telefonnummer,
    "message": f"Ihr 2FA-Code: {code}",
    "code": code
}
```

**ACHTUNG**: Dies funktioniert nur:
- Innerhalb 24h nach letzter Nachricht des Benutzers
- ODER: Bei vorheriger Opt-in/Zustimmung
- Sonst wird die Nachricht abgelehnt!

---

## Testing

### Test-Nummer registrieren

In Meta Business Manager:
1. Fügen Sie Test-Telefonnummern hinzu
2. Diese können Template-Nachrichten empfangen, auch im Development Mode

### Test-Workflow:

1. Template in Meta erstellen → Genehmigung abwarten
2. Test-Nummer in Meta registrieren
3. c-orchestra.de Workflow mit Template konfigurieren
4. `test_webhook.py` ausführen mit Test-Nummer
5. Prüfen: WhatsApp-Nachricht angekommen?

---

## Kosten

**Template-Nachrichten (AUTHENTICATION-Kategorie):**
- Niedriger Preis als normale Messages
- Ca. 0,005 - 0,02 € pro Nachricht (je nach Provider und Region)
- Deutschland: ca. 0,01 € pro Nachricht

**Geschätzt:**
- 100 Logins/Tag = 100 Template-Nachrichten
- 3.000 Nachrichten/Monat ≈ 30 €/Monat

---

## Compliance & Datenschutz

### DSGVO-konform:

- ✅ Berater haben ihre Telefonnummer selbst hinterlegt
- ✅ 2FA dient der Kontosicherheit (berechtigtes Interesse)
- ✅ Code wird nur zum Zeitpunkt der Anmeldung gesendet
- ✅ Kein Marketing/Werbung

### WhatsApp Business Policy:

- ✅ AUTHENTICATION-Template ist für 2FA zugelassen
- ✅ Keine Spam-Nachrichten
- ✅ Nur bei tatsächlichem Login-Versuch

---

## Häufige Probleme

### Problem: Template wird abgelehnt

**Ursachen:**
- Text enthält Marketing-Sprache
- Falsche Kategorie gewählt
- Variable nicht korrekt formatiert

**Lösung:**
- Nutzen Sie genau den Text von oben
- Wählen Sie AUTHENTICATION-Kategorie
- Prüfen Sie {{1}} Syntax

### Problem: Nachricht kommt nicht an

**Ursachen:**
- Template noch nicht genehmigt
- Telefonnummer nicht im richtigen Format
- WhatsApp Business Nummer nicht verifiziert

**Lösung:**
- Prüfen Sie Template-Status in Meta
- Format: 491701234567 (ohne +)
- Verifizieren Sie Ihre Business-Nummer

---

## Nächste Schritte

1. ✅ Meta Business Manager öffnen
2. ✅ Template erstellen (siehe oben)
3. ✅ Genehmigung abwarten (1-48h)
4. ✅ Template-Name in c-orchestra.de konfigurieren
5. ✅ Code anpassen (siehe unten)
6. ✅ Testen mit Test-Nummer

Sobald das Template genehmigt ist, ist alles bereit für den Produktiv-Einsatz!
