import streamlit as st
from evorsorge_client import EVorsorgeAuthManager
from whatsapp_service import WhatsAppService

# --- Layout & Logo ---
st.set_page_config(page_title="Preisrechner – COMPENSION", layout="centered")

# Initialisiere eVorsorge Auth Manager und WhatsApp Service
auth_manager = EVorsorgeAuthManager()
whatsapp_service = WhatsAppService()

# Initialisiere Session State
if 'authenticated' not in st.session_state:
    st.session_state.authenticated = False
if 'awaiting_2fa' not in st.session_state:
    st.session_state.awaiting_2fa = False
if 'username' not in st.session_state:
    st.session_state.username = None
if 'berater_name' not in st.session_state:
    st.session_state.berater_name = None
if 'telefonnummer' not in st.session_state:
    st.session_state.telefonnummer = None

# Logo anzeigen
st.image("COMPENSION_Claim_Logo_rgb.png", width=300)


def login_page():
    """Zeigt die Login-Seite an"""
    st.markdown(
        """
        <div style='text-align: center;'>
            <h1 style='color:#005B94;'>COMPENSION – Login</h1>
            <p>Bitte melden Sie sich mit Ihren <strong>eVorsorge-Zugangsdaten</strong> an.</p>
        </div>
        """,
        unsafe_allow_html=True
    )

    st.markdown("---")

    with st.form("login_form"):
        username = st.text_input("eVorsorge Benutzername")
        password = st.text_input("eVorsorge Passwort", type="password")
        submit = st.form_submit_button("Anmelden")

        if submit:
            if username and password:
                result = auth_manager.authenticate(username, password)

                if result:
                    evorsorge_username, telefonnummer, name = result
                    st.session_state.username = evorsorge_username
                    st.session_state.berater_name = name
                    st.session_state.telefonnummer = telefonnummer

                    # 2FA-Code generieren und senden
                    code = auth_manager.generate_2fa_code(evorsorge_username)
                    formatted_number = whatsapp_service.format_phone_number(telefonnummer)

                    if whatsapp_service.send_2fa_code(formatted_number, code):
                        st.session_state.awaiting_2fa = True
                        st.success(f"Ein Verifizierungscode wurde per WhatsApp an Ihre Nummer gesendet: {telefonnummer[-4:].rjust(len(telefonnummer), '*')}")
                        st.rerun()
                    else:
                        st.error("Fehler beim Senden des Verifizierungscodes. Bitte kontaktieren Sie den Administrator.")
                else:
                    st.error("Ungültige eVorsorge-Zugangsdaten oder keine Telefonnummer hinterlegt.")
            else:
                st.warning("Bitte geben Sie Benutzername und Passwort ein.")


def twofa_page():
    """Zeigt die 2FA-Verifizierungsseite an"""
    st.markdown(
        """
        <div style='text-align: center;'>
            <h1 style='color:#005B94;'>🔐 Zwei-Faktor-Authentifizierung</h1>
            <p>Zum Schutz Ihres Accounts benötigen wir eine Bestätigung.</p>
            <p><strong>Bitte geben Sie den 6-stelligen Code ein, der per WhatsApp an Ihr Handy gesendet wurde.</strong></p>
        </div>
        """,
        unsafe_allow_html=True
    )

    st.info("💡 Der Code ist 5 Minuten gültig und kann nur einmal verwendet werden.")

    st.markdown("---")

    with st.form("2fa_form"):
        code = st.text_input("Verifizierungscode", max_chars=6)
        col1, col2 = st.columns(2)

        with col1:
            submit = st.form_submit_button("Verifizieren", use_container_width=True)
        with col2:
            cancel = st.form_submit_button("Abbrechen", use_container_width=True)

        if submit:
            if code and len(code) == 6:
                if auth_manager.verify_2fa_code(st.session_state.username, code):
                    st.session_state.authenticated = True
                    st.session_state.awaiting_2fa = False
                    st.success("Erfolgreich angemeldet!")
                    st.rerun()
                else:
                    st.error("Ungültiger oder abgelaufener Code. Bitte versuchen Sie es erneut.")
            else:
                st.warning("Bitte geben Sie einen 6-stelligen Code ein.")

        if cancel:
            st.session_state.awaiting_2fa = False
            st.session_state.username = None
            st.session_state.berater_name = None
            st.session_state.telefonnummer = None
            st.rerun()


def calculator_page():
    """Zeigt den Preisrechner an"""
    # Überschrift und Einleitung
    st.markdown(
        f"""
        <div style='text-align: center;'>
            <h1 style='color:#005B94;'>benefito Preisrechner</h1>
            <p>Berechne den Preis auf Basis der Mitarbeiteranzahl.</p>
            <p><small>Angemeldet als: <strong>{st.session_state.berater_name}</strong></small></p>
        </div>
        """,
        unsafe_allow_html=True
    )

    # Logout-Button
    if st.button("Abmelden", type="secondary"):
        st.session_state.authenticated = False
        st.session_state.awaiting_2fa = False
        st.session_state.username = None
        st.session_state.berater_name = None
        st.session_state.telefonnummer = None
        st.rerun()

    st.markdown("---")

    # --- Preisstaffel als Liste ---
    preisstaffel = [
        (50, 8.41),
        (100, 7.98),
        (200, 7.11),
        (400, 6.71),
        (750, 6.19),
        (1000, 6.09),
        (1500, 4.64),
        (2000, 3.63),
    ]

    # --- Eingabe ---
    mitarbeiterzahl = st.number_input("Anzahl der Mitarbeiter eingeben:", min_value=1, step=1)

    # --- Preisermittlung ---
    def berechne_preis(mitarbeiter):
        for grenze, preis in preisstaffel:
            if mitarbeiter <= grenze:
                gesamt = mitarbeiter * preis
                return preis, gesamt
        return None, None

    # --- Ergebnis anzeigen ---
    if mitarbeiterzahl:
        st.markdown("---")
        st.subheader("📊 Ergebnis")

        einzelpreis, gesamtpreis = berechne_preis(mitarbeiterzahl)

        if einzelpreis is None:
            st.warning("Individuelle Vereinbarung")
        else:
            st.success(f"Einzelpreis: **{einzelpreis:.2f} €** pro Mitarbeiter")
            st.info(f"Gesamtbetrag: **{gesamtpreis:,.2f} €** für {mitarbeiterzahl:.0f} Mitarbeiter")


# --- Hauptlogik ---
# Alte 2FA-Codes aufräumen
auth_manager.cleanup_old_codes()

# Routing basierend auf Authentifizierungsstatus
if st.session_state.authenticated:
    calculator_page()
elif st.session_state.awaiting_2fa:
    twofa_page()
else:
    login_page()
