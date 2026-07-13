#!/usr/bin/env python3
"""
Setup-Script zum Verwalten von Beratern
Ermöglicht das Hinzufügen, Auflisten und Deaktivieren von Beratern
"""
import sys
from auth_utils import AuthManager


def print_menu():
    """Zeigt das Menü an"""
    print("\n" + "="*50)
    print("COMPENSION Preisrechner - Berater-Verwaltung")
    print("="*50)
    print("1. Neuen Berater hinzufügen")
    print("2. Alle Berater auflisten")
    print("3. Berater deaktivieren")
    print("4. Beenden")
    print("="*50)


def add_berater(auth_manager: AuthManager):
    """Fügt einen neuen Berater hinzu"""
    print("\n--- Neuen Berater hinzufügen ---")

    username = input("Benutzername: ").strip()
    if not username:
        print("❌ Benutzername darf nicht leer sein!")
        return

    name = input("Vollständiger Name: ").strip()
    if not name:
        print("❌ Name darf nicht leer sein!")
        return

    telefonnummer = input("Telefonnummer (z.B. +49171123456 oder 0171123456): ").strip()
    if not telefonnummer:
        print("❌ Telefonnummer darf nicht leer sein!")
        return

    password = input("Passwort: ").strip()
    if not password:
        print("❌ Passwort darf nicht leer sein!")
        return

    password_confirm = input("Passwort bestätigen: ").strip()
    if password != password_confirm:
        print("❌ Passwörter stimmen nicht überein!")
        return

    if auth_manager.add_berater(username, password, telefonnummer, name):
        print(f"✅ Berater '{name}' erfolgreich hinzugefügt!")
    else:
        print(f"❌ Fehler: Benutzername '{username}' existiert bereits!")


def list_berater():
    """Listet alle Berater auf"""
    import sqlite3

    print("\n--- Berater-Liste ---")

    conn = sqlite3.connect("preisrechner.db")
    cursor = conn.cursor()

    cursor.execute("""
        SELECT id, username, name, telefonnummer, aktiv, erstellt_am
        FROM berater
        ORDER BY id
    """)

    berater = cursor.fetchall()
    conn.close()

    if not berater:
        print("Keine Berater gefunden.")
        return

    print(f"\n{'ID':<5} {'Username':<20} {'Name':<25} {'Telefon':<20} {'Aktiv':<10} {'Erstellt':<20}")
    print("-" * 100)

    for b in berater:
        berater_id, username, name, telefon, aktiv, erstellt = b
        aktiv_status = "✓ Ja" if aktiv else "✗ Nein"
        print(f"{berater_id:<5} {username:<20} {name:<25} {telefon:<20} {aktiv_status:<10} {erstellt:<20}")


def deactivate_berater():
    """Deaktiviert einen Berater"""
    import sqlite3

    print("\n--- Berater deaktivieren ---")
    list_berater()

    try:
        berater_id = int(input("\nID des zu deaktivierenden Beraters: ").strip())
    except ValueError:
        print("❌ Ungültige ID!")
        return

    confirm = input(f"Berater mit ID {berater_id} wirklich deaktivieren? (ja/nein): ").strip().lower()
    if confirm != 'ja':
        print("Abgebrochen.")
        return

    conn = sqlite3.connect("preisrechner.db")
    cursor = conn.cursor()

    cursor.execute("UPDATE berater SET aktiv = 0 WHERE id = ?", (berater_id,))
    rows_affected = cursor.rowcount

    conn.commit()
    conn.close()

    if rows_affected > 0:
        print(f"✅ Berater mit ID {berater_id} wurde deaktiviert!")
    else:
        print(f"❌ Kein Berater mit ID {berater_id} gefunden!")


def main():
    """Hauptfunktion"""
    auth_manager = AuthManager()

    while True:
        print_menu()
        choice = input("\nWählen Sie eine Option (1-4): ").strip()

        if choice == '1':
            add_berater(auth_manager)
        elif choice == '2':
            list_berater()
        elif choice == '3':
            deactivate_berater()
        elif choice == '4':
            print("\nAuf Wiedersehen!")
            sys.exit(0)
        else:
            print("❌ Ungültige Auswahl! Bitte wählen Sie 1-4.")


if __name__ == "__main__":
    main()
