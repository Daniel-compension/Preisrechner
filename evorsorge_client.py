"""
eVorsorge API Client für Authentifizierung und Berater-Daten
"""
import os
import requests
from typing import Optional, Dict, Any
from datetime import datetime, timedelta

try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass


class EVorsorgeClient:
    """Client für die eVorsorge REST API"""

    def __init__(self):
        # API-Konfiguration aus Umgebungsvariablen
        self.base_url = os.getenv('EVORSORGE_API_URL', 'https://api.evorsorge.de/v1')
        self.api_key = os.getenv('EVORSORGE_API_KEY', '')
        self.timeout = int(os.getenv('EVORSORGE_API_TIMEOUT', '10'))

        # Session für bessere Performance
        self.session = requests.Session()
        self.session.headers.update({
            'Content-Type': 'application/json',
            'Accept': 'application/json'
        })

        # API-Key im Header, falls vorhanden
        if self.api_key:
            self.session.headers.update({
                'X-API-Key': self.api_key,
                'Authorization': f'Bearer {self.api_key}'
            })

    def authenticate(self, username: str, password: str) -> Optional[Dict[str, Any]]:
        """
        Authentifiziert einen Berater gegen die eVorsorge API

        Args:
            username: eVorsorge Benutzername
            password: eVorsorge Passwort

        Returns:
            Dict mit Berater-Daten bei Erfolg:
            {
                'username': 'max.mustermann',
                'berater_id': '12345',
                'name': 'Max Mustermann',
                'telefonnummer': '+491701234567',
                'email': 'max@example.com',
                'token': 'jwt_token_hier'  # falls eVorsorge einen zurückgibt
            }
            None bei Fehler
        """
        try:
            # OPTION 1: Separate Login-Endpoint
            # Passen Sie die URL und Payload an Ihre eVorsorge API an
            response = self.session.post(
                f'{self.base_url}/auth/login',
                json={
                    'username': username,
                    'password': password
                },
                timeout=self.timeout
            )

            # Erfolgreiche Authentifizierung
            if response.status_code == 200:
                data = response.json()

                # Berater-Daten extrahieren (Struktur an eVorsorge anpassen!)
                berater_data = {
                    'username': data.get('username', username),
                    'berater_id': data.get('id') or data.get('berater_id') or data.get('user_id'),
                    'name': data.get('name') or data.get('full_name') or data.get('display_name'),
                    'telefonnummer': data.get('telefonnummer') or data.get('phone') or data.get('mobile'),
                    'email': data.get('email'),
                    'token': data.get('token') or data.get('access_token') or data.get('jwt')
                }

                print(f"✅ eVorsorge Login erfolgreich: {berater_data['name']}")
                return berater_data

            # Ungültige Credentials
            elif response.status_code == 401:
                print(f"❌ eVorsorge Login fehlgeschlagen: Ungültige Zugangsdaten")
                return None

            # Anderer Fehler
            else:
                print(f"❌ eVorsorge API Fehler: Status {response.status_code}")
                print(f"Response: {response.text}")
                return None

        except requests.exceptions.Timeout:
            print(f"❌ eVorsorge API Timeout nach {self.timeout}s")
            return None
        except requests.exceptions.ConnectionError:
            print(f"❌ eVorsorge API nicht erreichbar: {self.base_url}")
            return None
        except Exception as e:
            print(f"❌ eVorsorge API Fehler: {e}")
            return None

    def verify_credentials(self, username: str, password: str) -> Optional[Dict[str, Any]]:
        """
        Alias für authenticate() - für Kompatibilität mit bestehendem Code

        Args:
            username: eVorsorge Benutzername
            password: eVorsorge Passwort

        Returns:
            Berater-Daten bei Erfolg, None bei Fehler
        """
        return self.authenticate(username, password)

    def get_berater_info(self, username: str, token: str = None) -> Optional[Dict[str, Any]]:
        """
        Holt zusätzliche Berater-Informationen von eVorsorge

        Args:
            username: eVorsorge Benutzername
            token: Optional - JWT Token falls von authenticate() zurückgegeben

        Returns:
            Dict mit Berater-Informationen oder None
        """
        try:
            headers = {}
            if token:
                headers['Authorization'] = f'Bearer {token}'

            response = self.session.get(
                f'{self.base_url}/berater/{username}',
                headers=headers,
                timeout=self.timeout
            )

            if response.status_code == 200:
                return response.json()
            else:
                print(f"⚠️ Berater-Info nicht verfügbar: Status {response.status_code}")
                return None

        except Exception as e:
            print(f"⚠️ Fehler beim Abrufen der Berater-Info: {e}")
            return None

    def test_connection(self) -> bool:
        """
        Testet die Verbindung zur eVorsorge API

        Returns:
            True wenn API erreichbar ist
        """
        try:
            # Versuche einen einfachen Endpoint (z.B. /health, /status, /ping)
            response = self.session.get(
                f'{self.base_url}/health',
                timeout=5
            )

            if response.status_code in [200, 204]:
                print(f"✅ eVorsorge API erreichbar: {self.base_url}")
                return True
            else:
                print(f"⚠️ eVorsorge API antwortet mit Status: {response.status_code}")
                return False

        except requests.exceptions.ConnectionError:
            print(f"❌ eVorsorge API nicht erreichbar: {self.base_url}")
            return False
        except Exception as e:
            print(f"❌ eVorsorge API Test fehlgeschlagen: {e}")
            return False


class EVorsorgeAuthManager:
    """
    Authentifizierungs-Manager für eVorsorge mit lokaler Telefonnummer-Verwaltung

    Da Telefonnummern möglicherweise nicht in eVorsorge gespeichert sind,
    verwalten wir sie lokal in einer SQLite-Datenbank.
    """

    def __init__(self, db_path: str = "preisrechner.db"):
        self.db_path = db_path
        self.evorsorge_client = EVorsorgeClient()
        self._init_database()

    def _init_database(self):
        """Initialisiert die lokale Datenbank für Telefonnummern"""
        import sqlite3

        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        # Tabelle für Telefonnummern (pro eVorsorge-Username)
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS berater_telefon (
                username TEXT PRIMARY KEY,
                telefonnummer TEXT NOT NULL,
                name TEXT,
                aktualisiert_am TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)

        # 2FA-Code-Tabelle (wie vorher)
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS twofa_codes (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                username TEXT NOT NULL,
                code TEXT NOT NULL,
                erstellt_am TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                abgelaufen_am TIMESTAMP NOT NULL,
                verwendet INTEGER DEFAULT 0
            )
        """)

        conn.commit()
        conn.close()

    def authenticate(self, username: str, password: str) -> Optional[tuple]:
        """
        Authentifiziert gegen eVorsorge und holt Telefonnummer lokal

        Returns:
            (username, telefonnummer, name) bei Erfolg, None sonst
        """
        # Schritt 1: Gegen eVorsorge authentifizieren
        berater_data = self.evorsorge_client.authenticate(username, password)

        if not berater_data:
            return None

        # Schritt 2: Telefonnummer holen
        telefonnummer = berater_data.get('telefonnummer')

        # Falls keine Telefonnummer von eVorsorge: Aus lokaler DB holen
        if not telefonnummer:
            telefonnummer = self.get_telefonnummer(username)

            if not telefonnummer:
                print(f"⚠️ Keine Telefonnummer für {username} hinterlegt!")
                # TODO: Hier könnte man den Berater auffordern, eine Nummer zu hinterlegen
                return None

        # Telefonnummer lokal speichern/aktualisieren
        self.set_telefonnummer(username, telefonnummer, berater_data.get('name'))

        return (username, telefonnummer, berater_data.get('name'))

    def get_telefonnummer(self, username: str) -> Optional[str]:
        """Holt die Telefonnummer eines Beraters aus der lokalen DB"""
        import sqlite3

        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        cursor.execute(
            "SELECT telefonnummer FROM berater_telefon WHERE username = ?",
            (username,)
        )

        result = cursor.fetchone()
        conn.close()

        return result[0] if result else None

    def set_telefonnummer(self, username: str, telefonnummer: str, name: str = None):
        """Speichert/aktualisiert die Telefonnummer eines Beraters"""
        import sqlite3

        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        cursor.execute("""
            INSERT INTO berater_telefon (username, telefonnummer, name)
            VALUES (?, ?, ?)
            ON CONFLICT(username)
            DO UPDATE SET
                telefonnummer = excluded.telefonnummer,
                name = excluded.name,
                aktualisiert_am = CURRENT_TIMESTAMP
        """, (username, telefonnummer, name))

        conn.commit()
        conn.close()

    def generate_2fa_code(self, username: str) -> str:
        """Generiert einen 6-stelligen 2FA-Code"""
        import secrets
        import sqlite3

        code = ''.join([str(secrets.randbelow(10)) for _ in range(6)])

        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        # Code ist 5 Minuten gültig
        abgelaufen_am = datetime.now() + timedelta(minutes=5)

        cursor.execute(
            "INSERT INTO twofa_codes (username, code, abgelaufen_am) VALUES (?, ?, ?)",
            (username, code, abgelaufen_am.isoformat())
        )

        conn.commit()
        conn.close()

        return code

    def verify_2fa_code(self, username: str, code: str) -> bool:
        """Überprüft den 2FA-Code"""
        import sqlite3

        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        cursor.execute(
            """
            SELECT id FROM twofa_codes
            WHERE username = ?
            AND code = ?
            AND verwendet = 0
            AND datetime(abgelaufen_am) > datetime('now')
            ORDER BY erstellt_am DESC
            LIMIT 1
            """,
            (username, code)
        )

        result = cursor.fetchone()

        if result:
            # Code als verwendet markieren
            cursor.execute(
                "UPDATE twofa_codes SET verwendet = 1 WHERE id = ?",
                (result[0],)
            )
            conn.commit()
            conn.close()
            return True

        conn.close()
        return False

    def cleanup_old_codes(self):
        """Entfernt abgelaufene 2FA-Codes"""
        import sqlite3

        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        vor_24h = datetime.now() - timedelta(hours=24)
        cursor.execute(
            "DELETE FROM twofa_codes WHERE datetime(erstellt_am) < datetime(?)",
            (vor_24h.isoformat(),)
        )

        conn.commit()
        conn.close()
