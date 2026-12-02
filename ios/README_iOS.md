# COMPENSION Mitarbeiter-App (iOS)

Native SwiftUI-App für iPhone und iPad.

## Funktionen

| Tab | Funktion |
|-----|----------|
| Übersicht | Dashboard mit Vertragsübersicht und Schnellzugriff |
| Verträge | bAV- und bKV-Verträge mit Detailansicht |
| Rechnung | Rechnungen einreichen mit Foto-Upload |
| Anna | KI-Assistentin für bKV-Fragen (Text + Sprache) |
| Profil | Persönliche Daten, Dokumente, Einstellungen |

## Voraussetzungen

- macOS 13+ mit Xcode 15+
- iOS Deployment Target: 16.0
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) für die Projekterstellung

## Setup

### 1. XcodeGen installieren (einmalig)

```bash
brew install xcodegen
```

### 2. Xcode-Projekt generieren

```bash
cd ios/
xcodegen generate
open Compension.xcodeproj
```

### 3. Server-URL konfigurieren

In `Compension/Managers/APIClient.swift` Zeile 9:

```swift
var baseURL: String = "https://portal.compension.de"
```

Oder direkt in der App unter **Profil → Einstellungen → Server-URL** ändern.

### 4. Signing konfigurieren

In Xcode: Targets → Compension → Signing & Capabilities → Team auswählen.

## Dateistruktur

```
ios/
├── project.yml                  # XcodeGen Projektdefinition
├── Compension/
│   ├── App/
│   │   ├── CompensionApp.swift  # App-Einstiegspunkt + Brand-Colors
│   │   └── ContentView.swift   # Login-Routing
│   ├── Managers/
│   │   ├── AuthManager.swift   # Login-State (ObservableObject)
│   │   └── APIClient.swift     # HTTP-Client (Orchestra V2 API)
│   ├── Models/
│   │   └── Models.swift        # User, Contract, Document, Invoice, Anna
│   └── Views/
│       ├── Login/LoginView.swift
│       ├── Main/MainTabView.swift
│       ├── Home/HomeView.swift
│       ├── Contracts/ContractsView.swift
│       ├── Contracts/ContractDetailView.swift
│       ├── Invoices/InvoiceView.swift
│       ├── Anna/AnnaView.swift
│       ├── Profile/ProfileView.swift
│       └── Documents/DocumentsView.swift
```

## API-Endpunkte

Die App verwendet die Orchestra V2 REST-API:

| Funktion | Endpoint |
|----------|----------|
| Login | `POST /v2/auth/login` |
| Verträge | `GET /v2/contracts?personId=X` |
| Dokumente | `GET /v2/documents?personId=X` |
| Rechnung einreichen | `POST /v2/invoices` (multipart) |
| Anna | `POST /v2/assistant/anna` |

## Anna – bKV-Assistentin

Anna unterstützt:
- **Text-Chat**: Tippen und senden
- **Sprachsteuerung**: Mikrofon-Button (wie Siri/Alexa)
- **Vordefinierte Antworten**: Fallback wenn API nicht erreichbar
- **Themen**: Zahnbehandlung, Sehhilfen, Erstattungsablauf, Wartezeiten

Für einen vollwertigen KI-Backend kann `APIClient.sendAnnaMessage()` mit dem Claude API-Endpunkt verbunden werden.

## Farben (COMPENSION Brand)

```swift
Color.pistachio  // #D3D800
Color.lightGrey  // #F7F6F7
Color.darkText   // #1A1A2E
```
