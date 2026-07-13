"""
WhatsApp-Service für 2FA-Code-Versand
Sendet Codes via Webhook an einen Automator (Make.com, n8n, etc.)
"""
import os
import requests
from typing import Optional

try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass


class WhatsAppService:
    """Service für WhatsApp-Versand via Webhook/Automator"""

    def __init__(self):
        # Webhook-URL aus Umgebungsvariablen
        self.webhook_url = os.getenv('WHATSAPP_WEBHOOK_URL')
        self.webhook_available = bool(self.webhook_url)

        # Optional: API-Key für Webhook-Authentifizierung
        self.api_key = os.getenv('WHATSAPP_WEBHOOK_API_KEY', '')

        # Template-Konfiguration (für Meta WhatsApp Business API)
        self.use_template = os.getenv('WHATSAPP_USE_TEMPLATE', 'false').lower() == 'true'
        self.template_name = os.getenv('WHATSAPP_TEMPLATE_NAME', 'compension_preisrechner_2fa')
        self.template_language = os.getenv('WHATSAPP_TEMPLATE_LANGUAGE', 'de')

    def send_2fa_code(self, telefonnummer: str, code: str) -> bool:
        """
        Sendet einen 2FA-Code per WhatsApp über Webhook

        Args:
            telefonnummer: Telefonnummer im internationalen Format (z.B. +491234567890)
            code: 6-stelliger Verifizierungscode

        Returns:
            True wenn erfolgreich, False bei Fehler
        """
        if not self.webhook_available:
            # Fallback: Code in der Konsole ausgeben (nur für Entwicklung!)
            print(f"\n{'='*50}")
            print(f"WhatsApp würde gesendet an: {telefonnummer}")
            print(f"2FA-Code: {code}")
            print(f"{'='*50}\n")
            return True

        try:
            # Nachricht formatieren (speziell für 2FA optimiert)
            nachricht = f"""🔐 *COMPENSION Preisrechner - 2FA Login*

Ihr Verifizierungscode lautet:

*{code}*

⏰ Gültigkeit: 5 Minuten
🔒 Einmalige Verwendung

⚠️ *WICHTIG:* Geben Sie diesen Code niemals an Dritte weiter!

Sie haben diese Nachricht erhalten, weil sich jemand mit Ihren Login-Daten angemeldet hat. Falls Sie das nicht waren, ändern Sie bitte sofort Ihr Passwort."""

            # Webhook-Payload erstellen
            if self.use_template:
                # Template-Modus: Für Meta WhatsApp Business API
                payload = {
                    "phone": telefonnummer,
                    "use_template": True,
                    "template_name": self.template_name,
                    "template_language": self.template_language,
                    "template_variables": [code],  # Array von Variablen für {{1}}, {{2}}, etc.
                    "code": code,
                    "message": nachricht  # Als Fallback
                }
            else:
                # Standard-Modus: Freitext-Nachricht
                payload = {
                    "phone": telefonnummer,
                    "use_template": False,
                    "message": nachricht,
                    "code": code
                }

            # Headers
            headers = {
                "Content-Type": "application/json"
            }

            # API-Key hinzufügen, falls konfiguriert
            if self.api_key:
                headers["X-API-Key"] = self.api_key

            # Webhook aufrufen
            response = requests.post(
                self.webhook_url,
                json=payload,
                headers=headers,
                timeout=10
            )

            # Erfolg prüfen
            if response.status_code in [200, 201, 202]:
                print(f"✅ WhatsApp-Code erfolgreich an {telefonnummer} gesendet")
                return True
            else:
                print(f"❌ Webhook-Fehler: Status {response.status_code}")
                print(f"Response: {response.text}")
                return False

        except requests.exceptions.Timeout:
            print("❌ Webhook-Timeout: Automator antwortet nicht")
            return False
        except requests.exceptions.ConnectionError:
            print("❌ Webhook-Verbindungsfehler: Automator nicht erreichbar")
            return False
        except Exception as e:
            print(f"❌ Fehler beim WhatsApp-Versand: {e}")
            return False

    def format_phone_number(self, telefonnummer: str) -> str:
        """
        Formatiert Telefonnummer ins internationale Format für WhatsApp

        Args:
            telefonnummer: Telefonnummer (z.B. 0171 1234567 oder +49 171 1234567)

        Returns:
            Formatierte Nummer im internationalen Format (ohne + für WhatsApp)
        """
        # Entferne Leerzeichen, Bindestriche und Klammern
        nummer = telefonnummer.replace(' ', '').replace('-', '').replace('(', '').replace(')', '')

        # Entferne + falls vorhanden
        if nummer.startswith('+'):
            nummer = nummer[1:]

        # Wenn Nummer mit 0 beginnt, ersetze durch 49 (Deutschland)
        if nummer.startswith('0'):
            nummer = '49' + nummer[1:]

        # Wenn Nummer nicht mit Ländercode beginnt, füge 49 hinzu
        if not nummer.startswith('49'):
            nummer = '49' + nummer

        return nummer

    def test_webhook(self) -> bool:
        """
        Testet die Webhook-Verbindung

        Returns:
            True wenn Webhook erreichbar ist
        """
        if not self.webhook_available:
            print("❌ Keine Webhook-URL konfiguriert")
            return False

        try:
            test_payload = {
                "test": True,
                "message": "Webhook-Verbindungstest"
            }

            headers = {
                "Content-Type": "application/json"
            }

            if self.api_key:
                headers["X-API-Key"] = self.api_key

            response = requests.post(
                self.webhook_url,
                json=test_payload,
                headers=headers,
                timeout=5
            )

            if response.status_code in [200, 201, 202]:
                print("✅ Webhook ist erreichbar")
                return True
            else:
                print(f"⚠️ Webhook antwortet mit Status {response.status_code}")
                return False

        except Exception as e:
            print(f"❌ Webhook-Test fehlgeschlagen: {e}")
            return False
