import streamlit as st
import os

# --- Layout & Logo ---
st.set_page_config(page_title="Preisrechner – COMPENSION", layout="centered")

# Logo anzeigen (falls vorhanden)
logo_path = "COMPENSION_Claim_Logo_rgb.png"
if os.path.exists(logo_path):
    st.image(logo_path, width=300)

# Überschrift und Einleitung
st.markdown(
    """
    <div style='text-align: center;'>
        <h1 style='color:#005B94;'>Preisrechner</h1>
        <p>Berechne den Preis für das Produkt <strong>benefito</strong> auf Basis der Mitarbeiteranzahl.</p>
    </div>
    """,
    unsafe_allow_html=True
)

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
mitarbeiterzahl = st.number_input(
    "Anzahl der Mitarbeiter eingeben:",
    min_value=1,
    value=1,
    step=1,
    format="%d"
)

# --- Preisermittlung ---
def berechne_preis(mitarbeiter):
    """
    Berechnet den Preis pro Mitarbeiter und Gesamtpreis
    basierend auf der Preisstaffel.

    Args:
        mitarbeiter (int): Anzahl der Mitarbeiter

    Returns:
        tuple: (Einzelpreis, Gesamtpreis) oder (None, None) falls keine Staffel passt
    """
    for grenze, preis in preisstaffel:
        if mitarbeiter <= grenze:
            gesamt = mitarbeiter * preis
            return preis, gesamt
    return None, None

# --- Ergebnis anzeigen ---
if mitarbeiterzahl and mitarbeiterzahl > 0:
    st.markdown("---")
    st.subheader("📊 Ergebnis")

    einzelpreis, gesamtpreis = berechne_preis(mitarbeiterzahl)

    if einzelpreis is None:
        st.warning("⚠️ Für mehr als 2.000 Mitarbeiter ist eine individuelle Vereinbarung erforderlich.")
    else:
        col1, col2 = st.columns(2)

        with col1:
            st.metric(
                label="Einzelpreis pro Mitarbeiter",
                value=f"{einzelpreis:.2f} €"
            )

        with col2:
            st.metric(
                label="Gesamtbetrag",
                value=f"{gesamtpreis:,.2f} €"
            )

        st.info(f"💡 Bei {mitarbeiterzahl:,} Mitarbeiter{'n' if mitarbeiterzahl != 1 else ''} zahlen Sie **{gesamtpreis:,.2f} €**")

# --- Footer ---
st.markdown("---")
st.markdown(
    """
    <div style='text-align: center; color: #666; font-size: 0.9em;'>
        <p>COMPENSION GmbH | Preisrechner für benefito</p>
    </div>
    """,
    unsafe_allow_html=True
)
