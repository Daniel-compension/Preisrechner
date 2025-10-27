import tkinter as tk
from tkinter import ttk
from PIL import Image, ImageTk
import os

class PreisrechnerApp:
    def __init__(self, root):
        self.root = root
        self.root.title("Preisrechner – COMPENSION")
        self.root.geometry("600x700")
        self.root.resizable(False, False)

        # Farben
        self.bg_color = "#FFFFFF"
        self.primary_color = "#005B94"
        self.success_color = "#28a745"
        self.info_color = "#17a2b8"
        self.warning_color = "#ffc107"

        self.root.configure(bg=self.bg_color)

        # Preisstaffel
        self.preisstaffel = [
            (50, 8.41),
            (100, 7.98),
            (200, 7.11),
            (400, 6.71),
            (750, 6.19),
            (1000, 6.09),
            (1500, 4.64),
            (2000, 3.63),
        ]

        self.create_widgets()

    def create_widgets(self):
        # Container für besseres Layout
        main_frame = tk.Frame(self.root, bg=self.bg_color)
        main_frame.pack(fill=tk.BOTH, expand=True, padx=20, pady=20)

        # Logo
        try:
            logo_path = "COMPENSION_Claim_Logo_rgb.png"
            if os.path.exists(logo_path):
                logo_image = Image.open(logo_path)
                # Größe anpassen
                logo_image = logo_image.resize((300, int(300 * logo_image.height / logo_image.width)), Image.Resampling.LANCZOS)
                self.logo_photo = ImageTk.PhotoImage(logo_image)
                logo_label = tk.Label(main_frame, image=self.logo_photo, bg=self.bg_color)
                logo_label.pack(pady=(0, 20))
        except Exception as e:
            print(f"Logo konnte nicht geladen werden: {e}")

        # Überschrift
        title_label = tk.Label(
            main_frame,
            text="Preisrechner",
            font=("Arial", 24, "bold"),
            fg=self.primary_color,
            bg=self.bg_color
        )
        title_label.pack(pady=(0, 10))

        # Untertitel
        subtitle_label = tk.Label(
            main_frame,
            text="Berechne den Preis für das Produkt benefito\nauf Basis der Mitarbeiteranzahl.",
            font=("Arial", 11),
            fg="#666666",
            bg=self.bg_color,
            justify=tk.CENTER
        )
        subtitle_label.pack(pady=(0, 30))

        # Eingabebereich
        input_frame = tk.Frame(main_frame, bg=self.bg_color)
        input_frame.pack(pady=10)

        input_label = tk.Label(
            input_frame,
            text="Anzahl der Mitarbeiter eingeben:",
            font=("Arial", 12),
            bg=self.bg_color
        )
        input_label.pack(pady=(0, 10))

        # Eingabefeld mit Validierung
        vcmd = (self.root.register(self.validate_number), '%P')
        self.mitarbeiter_entry = tk.Entry(
            input_frame,
            font=("Arial", 14),
            width=20,
            justify=tk.CENTER,
            validate='key',
            validatecommand=vcmd
        )
        self.mitarbeiter_entry.pack(pady=(0, 20))
        self.mitarbeiter_entry.bind('<Return>', lambda e: self.berechne_preis())

        # Berechnen-Button
        self.berechnen_button = tk.Button(
            input_frame,
            text="Preis berechnen",
            font=("Arial", 12, "bold"),
            bg=self.primary_color,
            fg="white",
            activebackground="#004275",
            activeforeground="white",
            cursor="hand2",
            padx=30,
            pady=10,
            command=self.berechne_preis
        )
        self.berechnen_button.pack()

        # Trennlinie
        separator = ttk.Separator(main_frame, orient='horizontal')
        separator.pack(fill='x', pady=20)

        # Ergebnisbereich
        self.result_frame = tk.Frame(main_frame, bg=self.bg_color)
        self.result_frame.pack(fill=tk.BOTH, expand=True)

        result_title = tk.Label(
            self.result_frame,
            text="📊 Ergebnis",
            font=("Arial", 16, "bold"),
            fg=self.primary_color,
            bg=self.bg_color
        )
        result_title.pack(pady=(0, 20))

        self.result_label = tk.Label(
            self.result_frame,
            text="Geben Sie die Mitarbeiteranzahl ein und klicken Sie auf 'Preis berechnen'",
            font=("Arial", 11),
            fg="#666666",
            bg=self.bg_color,
            wraplength=500,
            justify=tk.CENTER
        )
        self.result_label.pack()

    def validate_number(self, value):
        """Validiert, dass nur Zahlen eingegeben werden"""
        if value == "":
            return True
        try:
            int(value)
            return True
        except ValueError:
            return False

    def berechne_preis(self):
        """Berechnet den Preis basierend auf der Mitarbeiteranzahl"""
        try:
            mitarbeiter = int(self.mitarbeiter_entry.get())

            if mitarbeiter < 1:
                self.show_error("Bitte geben Sie mindestens 1 Mitarbeiter ein.")
                return

            # Preis ermitteln
            einzelpreis = None
            gesamtpreis = None

            for grenze, preis in self.preisstaffel:
                if mitarbeiter <= grenze:
                    einzelpreis = preis
                    gesamtpreis = mitarbeiter * preis
                    break

            # Ergebnis anzeigen
            if einzelpreis is None:
                self.show_warning("Individuelle Vereinbarung\n\nFür mehr als 2000 Mitarbeiter kontaktieren Sie uns bitte für ein individuelles Angebot.")
            else:
                self.show_success(
                    f"Einzelpreis: {einzelpreis:.2f} € pro Mitarbeiter\n\n"
                    f"Gesamtbetrag: {gesamtpreis:,.2f} € für {mitarbeiter:,} Mitarbeiter"
                )

        except ValueError:
            self.show_error("Bitte geben Sie eine gültige Zahl ein.")

    def show_success(self, message):
        """Zeigt eine Erfolgsmeldung"""
        self.result_label.config(
            text=message,
            fg=self.success_color,
            font=("Arial", 12, "bold")
        )

    def show_warning(self, message):
        """Zeigt eine Warnmeldung"""
        self.result_label.config(
            text=message,
            fg=self.warning_color,
            font=("Arial", 12, "bold")
        )

    def show_error(self, message):
        """Zeigt eine Fehlermeldung"""
        self.result_label.config(
            text=message,
            fg="#dc3545",
            font=("Arial", 12)
        )

def main():
    root = tk.Tk()
    app = PreisrechnerApp(root)
    root.mainloop()

if __name__ == "__main__":
    main()
