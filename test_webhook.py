#!/usr/bin/env python3
"""
Test-Script für WhatsApp-Webhook-Verbindung
"""
import sys
from whatsapp_service import WhatsAppService


def main():
    print("\n" + "="*50)
    print("WhatsApp-Webhook Test")
    print("="*50 + "\n")

    service = WhatsAppService()

    if not service.webhook_available:
        print("❌ Keine Webhook-URL konfiguriert!")
        print("\nBitte erstellen Sie eine .env-Datei mit:")
        print("WHATSAPP_WEBHOOK_URL=https://ihre-c-orchestra-webhook-url.de")
        sys.exit(1)

    print(f"Webhook-URL: {service.webhook_url}")
    print(f"API-Key konfiguriert: {'Ja' if service.api_key else 'Nein'}")
    print("\n" + "-"*50)
    print("Test 1: Webhook-Verbindung testen")
    print("-"*50 + "\n")

    if service.test_webhook():
        print("\n✅ Webhook ist erreichbar!")
    else:
        print("\n❌ Webhook-Test fehlgeschlagen!")
        print("\nBitte prüfen Sie:")
        print("1. Ist die Webhook-URL korrekt?")
        print("2. Ist der c-orchestra.de Workflow aktiv?")
        print("3. Ist die URL erreichbar?")
        sys.exit(1)

    print("\n" + "-"*50)
    print("Test 2: Test-Nachricht senden (optional)")
    print("-"*50 + "\n")

    antwort = input("Möchten Sie eine Test-Nachricht senden? (ja/nein): ").strip().lower()

    if antwort == 'ja':
        telefon = input("Telefonnummer (z.B. +491701234567): ").strip()

        if telefon:
            formatted = service.format_phone_number(telefon)
            print(f"\nFormatierte Nummer: {formatted}")
            print("Sende Test-Nachricht...")

            if service.send_2fa_code(formatted, "999999"):
                print("\n✅ Test-Nachricht erfolgreich gesendet!")
                print("Bitte prüfen Sie, ob die WhatsApp-Nachricht angekommen ist.")
            else:
                print("\n❌ Fehler beim Senden der Test-Nachricht!")
                sys.exit(1)
        else:
            print("Keine Telefonnummer eingegeben. Test übersprungen.")
    else:
        print("Test übersprungen.")

    print("\n" + "="*50)
    print("✅ Alle Tests erfolgreich!")
    print("="*50 + "\n")


if __name__ == "__main__":
    main()
