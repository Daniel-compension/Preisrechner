"""
SMS-Service für 2FA-Code-Versand
Verwendet Twilio für SMS-Versand
"""
import os
from typing import Optional

# Lade Umgebungsvariablen aus .env-Datei
try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass  # python-dotenv ist optional


class SMSService:
    """Service für SMS-Versand via Twilio"""

    def __init__(self):
        # Twilio-Konfiguration aus Umgebungsvariablen
        self.account_sid = os.getenv('TWILIO_ACCOUNT_SID')
        self.auth_token = os.getenv('TWILIO_AUTH_TOKEN')
        self.from_number = os.getenv('TWILIO_PHONE_NUMBER')

        # Prüfen, ob Twilio verfügbar ist
        self.twilio_available = all([self.account_sid, self.auth_token, self.from_number])

        if self.twilio_available:
            try:
                from twilio.rest import Client
                self.client = Client(self.account_sid, self.auth_token)
            except ImportError:
                self.twilio_available = False
                print("Warnung: twilio-Bibliothek nicht installiert. SMS-Versand deaktiviert.")

    def send_2fa_code(self, telefonnummer: str, code: str) -> bool:
        """
        Sendet einen 2FA-Code per SMS

        Args:
            telefonnummer: Telefonnummer im internationalen Format (z.B. +491234567890)
            code: 6-stelliger Verifizierungscode

        Returns:
            True wenn erfolgreich, False bei Fehler
        """
        if not self.twilio_available:
            # Fallback: Code in der Konsole ausgeben (nur für Entwicklung!)
            print(f"\n{'='*50}")
            print(f"SMS würde gesendet an: {telefonnummer}")
            print(f"2FA-Code: {code}")
            print(f"{'='*50}\n")
            return True

        try:
            nachricht = f"Ihr COMPENSION Preisrechner Verifizierungscode: {code}\n\nDieser Code ist 5 Minuten gültig."

            message = self.client.messages.create(
                body=nachricht,
                from_=self.from_number,
                to=telefonnummer
            )

            return message.sid is not None

        except Exception as e:
            print(f"Fehler beim SMS-Versand: {e}")
            return False

    def format_phone_number(self, telefonnummer: str) -> str:
        """
        Formatiert Telefonnummer ins internationale Format

        Args:
            telefonnummer: Telefonnummer (z.B. 0171 1234567 oder +49 171 1234567)

        Returns:
            Formatierte Nummer im internationalen Format
        """
        # Entferne Leerzeichen, Bindestriche und Klammern
        nummer = telefonnummer.replace(' ', '').replace('-', '').replace('(', '').replace(')', '')

        # Wenn Nummer mit 0 beginnt, ersetze durch +49 (Deutschland)
        if nummer.startswith('0'):
            nummer = '+49' + nummer[1:]

        # Wenn Nummer nicht mit + beginnt, füge +49 hinzu
        if not nummer.startswith('+'):
            nummer = '+49' + nummer

        return nummer
