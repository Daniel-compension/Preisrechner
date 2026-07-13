#!/usr/bin/env python3
"""
Setup-Script zum Verwalten von Telefonnummern für eVorsorge-Berater
Passwörter werden gegen eVorsorge API geprüft - hier nur Telefonnummern
"""
import sys
from evorsorge_client import EVorsorgeAuthManager


def print_menu():
    """Zeigt das Menü an"""
    print("\n" + "="*50)
    print("COMPENSION - Telefonnummern-Verwaltung")
    print("="*50)
    print("1. Telefonnummer für Berater hinterlegen")
    print("2. Alle Telefonnummern auflisten")
    print("3. Telefonnummer aktualisieren")
    print("4. eVorsorge API-Verbindung testen")
    print("5. Beenden")
    print("="*50)


def add_telefonnummer(auth_manager: EVorsorgeAuthManager):
    """Fügt eine Telefonnummer für einen eVorsorge-Berater hinzu"""
    print("\n--- Telefonnummer hinterlegen ---")
    print("Hinweis: Der Berater muss in eVorsorge existieren!")
    print()

    username = input("eVorsorge Benutzername: ").strip()
    if not username:
        print("❌ Benutzername darf nicht leer sein!")
        return

    telefonnummer = input("Telefonnummer (z.B. +491701234567 oder 01701234567): ").strip()
    if not telefonnummer:
        print("❌ Telefonnummer darf nicht leer sein!")
        return

    name = input("Name des Beraters (optional): ").strip()

    # Optional: eVorsorge-Zugangsdaten verifizieren
    verify = input("Möchten Sie die eVorsorge-Zugangsdaten prüfen? (ja/nein): ").strip().lower()

    if verify == 'ja':
        password = input(f"eVorsorge Passwort für {username}: ").strip()
        if password:
            print("Prüfe eVorsorge-Zugangsdaten...")
            result = auth_manager.evorsorge_client.authenticate(username, password)
            if not result:
                print("❌ eVorsorge-Login fehlgeschlagen! Benutzername oder Passwort falsch.")
                return
            print("✅ eVorsorge-Zugangsdaten sind korrekt!")

            # Name von eVorsorge verwenden, falls vorhanden
            if result.get('name') and not name:
                name = result['name']

            # Telefonnummer von eVorsorge verwenden, falls vorhanden
            if result.get('telefonnummer'):
                print(f"ℹ️  Telefonnummer in eVorsorge gefunden: {result['telefonnummer']}")
                use_evorsorge = input("Diese Nummer verwenden? (ja/nein): ").strip().lower()
                if use_evorsorge == 'ja':
                    telefonnummer = result['telefonnummer']

    # Telefonnummer speichern
    auth_manager.set_telefonnummer(username, telefonnummer, name)
    print(f"✅ Telefonnummer für '{username}' erfolgreich hinterlegt!")


def list_telefonnummern():
    """Listet alle hinterlegten Telefonnummern auf"""
    import sqlite3

    print("\n--- Telefonnummern-Liste ---")

    conn = sqlite3.connect("preisrechner.db")
    cursor = conn.cursor()

    cursor.execute("""
        SELECT username, telefonnummer, name, aktualisiert_am
        FROM berater_telefon
        ORDER BY username
    """)

    nummern = cursor.fetchall()
    conn.close()

    if not nummern:
        print("Keine Telefonnummern hinterlegt.")
        return

    print(f"\n{'Username':<30} {'Telefon':<20} {'Name':<25} {'Aktualisiert':<20}")
    print("-" * 95)

    for username, telefon, name, aktualisiert in nummern:
        name_display = name or "(unbekannt)"
        print(f"{username:<30} {telefon:<20} {name_display:<25} {aktualisiert:<20}")


def update_telefonnummer(auth_manager: EVorsorgeAuthManager):
    """Aktualisiert eine Telefonnummer"""
    print("\n--- Telefonnummer aktualisieren ---")
    list_telefonnummern()

    username = input("\neVorsorge Benutzername: ").strip()
    if not username:
        print("❌ Benutzername darf nicht leer sein!")
        return

    # Aktuelle Nummer anzeigen
    aktuelle_nummer = auth_manager.get_telefonnummer(username)
    if aktuelle_nummer:
        print(f"Aktuelle Nummer: {aktuelle_nummer}")
    else:
        print(f"Keine Nummer für {username} hinterlegt.")

    neue_nummer = input("Neue Telefonnummer: ").strip()
    if not neue_nummer:
        print("❌ Telefonnummer darf nicht leer sein!")
        return

    name = input("Name (optional, Enter = keine Änderung): ").strip() or None

    auth_manager.set_telefonnummer(username, neue_nummer, name)
    print(f"✅ Telefonnummer für '{username}' aktualisiert!")


def test_api_connection(auth_manager: EVorsorgeAuthManager):
    """Testet die eVorsorge API-Verbindung"""
    print("\n--- eVorsorge API-Verbindungstest ---")

    if auth_manager.evorsorge_client.test_connection():
        print("\n✅ API-Verbindung erfolgreich!")
    else:
        print("\n❌ API-Verbindung fehlgeschlagen!")
        print("Bitte prüfen Sie:")
        print("1. Ist EVORSORGE_API_URL in .env korrekt?")
        print("2. Ist die eVorsorge API online?")
        print("3. Gibt es Firewall/Netzwerk-Probleme?")


def main():
    """Hauptfunktion"""
    auth_manager = EVorsorgeAuthManager()

    while True:
        print_menu()
        choice = input("\nWählen Sie eine Option (1-5): ").strip()

        if choice == '1':
            add_telefonnummer(auth_manager)
        elif choice == '2':
            list_telefonnummern()
        elif choice == '3':
            update_telefonnummer(auth_manager)
        elif choice == '4':
            test_api_connection(auth_manager)
        elif choice == '5':
            print("\nAuf Wiedersehen!")
            sys.exit(0)
        else:
            print("❌ Ungültige Auswahl! Bitte wählen Sie 1-5.")


if __name__ == "__main__":
    main()
