"""
Authentifizierungs- und 2FA-Utilities für den Preisrechner
"""
import hashlib
import secrets
import sqlite3
from datetime import datetime, timedelta
from typing import Optional, Tuple
import os


class AuthManager:
    """Verwaltet Authentifizierung und 2FA"""

    def __init__(self, db_path: str = "preisrechner.db"):
        self.db_path = db_path
        self._init_database()

    def _init_database(self):
        """Initialisiert die Datenbank mit Benutzer- und 2FA-Tabellen"""
        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        # Beratertabelle
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS berater (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                username TEXT UNIQUE NOT NULL,
                password_hash TEXT NOT NULL,
                telefonnummer TEXT NOT NULL,
                name TEXT NOT NULL,
                aktiv INTEGER DEFAULT 1,
                erstellt_am TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)

        # 2FA-Code-Tabelle
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS twofa_codes (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                berater_id INTEGER NOT NULL,
                code TEXT NOT NULL,
                erstellt_am TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                abgelaufen_am TIMESTAMP NOT NULL,
                verwendet INTEGER DEFAULT 0,
                FOREIGN KEY (berater_id) REFERENCES berater(id)
            )
        """)

        conn.commit()
        conn.close()

    @staticmethod
    def hash_password(password: str) -> str:
        """Erstellt einen Hash für das Passwort"""
        return hashlib.sha256(password.encode()).hexdigest()

    def add_berater(self, username: str, password: str, telefonnummer: str, name: str) -> bool:
        """Fügt einen neuen Berater hinzu"""
        try:
            conn = sqlite3.connect(self.db_path)
            cursor = conn.cursor()

            password_hash = self.hash_password(password)
            cursor.execute(
                "INSERT INTO berater (username, password_hash, telefonnummer, name) VALUES (?, ?, ?, ?)",
                (username, password_hash, telefonnummer, name)
            )

            conn.commit()
            conn.close()
            return True
        except sqlite3.IntegrityError:
            return False

    def verify_credentials(self, username: str, password: str) -> Optional[Tuple[int, str, str]]:
        """
        Überprüft Benutzername und Passwort
        Returns: (berater_id, telefonnummer, name) wenn korrekt, None sonst
        """
        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        password_hash = self.hash_password(password)
        cursor.execute(
            "SELECT id, telefonnummer, name FROM berater WHERE username = ? AND password_hash = ? AND aktiv = 1",
            (username, password_hash)
        )

        result = cursor.fetchone()
        conn.close()

        return result if result else None

    def generate_2fa_code(self, berater_id: int) -> str:
        """Generiert einen 6-stelligen 2FA-Code"""
        code = ''.join([str(secrets.randbelow(10)) for _ in range(6)])

        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        # Code ist 5 Minuten gültig
        abgelaufen_am = datetime.now() + timedelta(minutes=5)

        cursor.execute(
            "INSERT INTO twofa_codes (berater_id, code, abgelaufen_am) VALUES (?, ?, ?)",
            (berater_id, code, abgelaufen_am.isoformat())
        )

        conn.commit()
        conn.close()

        return code

    def verify_2fa_code(self, berater_id: int, code: str) -> bool:
        """Überprüft den 2FA-Code"""
        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        cursor.execute(
            """
            SELECT id FROM twofa_codes
            WHERE berater_id = ?
            AND code = ?
            AND verwendet = 0
            AND datetime(abgelaufen_am) > datetime('now')
            ORDER BY erstellt_am DESC
            LIMIT 1
            """,
            (berater_id, code)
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

    def get_telefonnummer(self, berater_id: int) -> Optional[str]:
        """Holt die Telefonnummer eines Beraters"""
        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        cursor.execute("SELECT telefonnummer FROM berater WHERE id = ?", (berater_id,))
        result = cursor.fetchone()

        conn.close()
        return result[0] if result else None

    def cleanup_old_codes(self):
        """Entfernt abgelaufene 2FA-Codes (älter als 24 Stunden)"""
        conn = sqlite3.connect(self.db_path)
        cursor = conn.cursor()

        vor_24h = datetime.now() - timedelta(hours=24)
        cursor.execute(
            "DELETE FROM twofa_codes WHERE datetime(erstellt_am) < datetime(?)",
            (vor_24h.isoformat(),)
        )

        conn.commit()
        conn.close()
