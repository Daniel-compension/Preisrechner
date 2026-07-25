# Installation & Deployment

## Dashboard vollständig machen

Die `dashboard.html` Datei benötigt noch das inline JavaScript. Es gibt zwei Möglichkeiten:

### Option 1: Manuelle Integration (Empfohlen für Produktion)

1. Öffnen Sie die ursprüngliche vollständige HTML-Datei, die alle inline Scripts enthält
2. Kopieren Sie den gesamten `<script>` Block (ca. Zeilen 1104-2500 im Original)
3. Ersetzen Sie in `dashboard.html` Zeile 1104:
   ```html
   <script src="dashboard.js"></script>
   ```
   durch den kompletten `<script>...</script>` Block

### Option 2: Build-System verwenden

Erstellen Sie ein einfaches Build-Script:

```bash
#!/bin/bash
# build-dashboard.sh

# Erstelle eine dashboard.js Datei mit allem JavaScript
# Dann binde sie ein oder inline sie

cat dashboard-template.html dashboard.js dashboard-footer.html > dashboard-complete.html
```

## Dateistruktur für Produktion

```
/
├── dashboard.html          # Hauptdatei (komplett mit inline JS)
├── public/
│   ├── logo.png           # COMPENSION Logo
│   └── insurers/          # Versicherer-Logos
│       ├── Allianz.svg.png
│       ├── Hallesche_Krankenversicherung_Logo_2020.svg (1).png
│       ├── R+V_Versicherung_Logo_2020.svg.png
│       ├── Gothaer.svg.png
│       ├── Axa.png
│       └── SwissLife.png
└── README_Dashboard.md
```

## API-Konfiguration

Das Dashboard benötigt Zugriff auf:
- **Base URL**: `/portal/app/api`
- **V2 Endpunkte**: `/v2/auth/token`, `/v2/companies/*`, `/v2/persons/*`, `/v2/contracts/*`
- **V1 Endpunkte**: `/ag/*/ansprechpartner/list`

### CORS Setup

Stellen Sie sicher, dass die API CORS-Header sendet:
```
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: GET, POST, OPTIONS
Access-Control-Allow-Headers: Authorization, Content-Type, Accept-Version
Access-Control-Allow-Credentials: true
```

## Deployment

### Lokale Entwicklung

```bash
# Einfacher Python HTTP Server
python3 -m http.server 8000
```

Dann öffnen Sie `http://localhost:8000/dashboard.html`

### Nginx Konfiguration

```nginx
server {
    listen 80;
    server_name dashboard.compension.local;
    
    root /var/www/compension-dashboard;
    index dashboard.html;
    
    location / {
        try_files $uri $uri/ =404;
    }
    
    # Proxy für API-Anfragen
    location /portal/app/api/ {
        proxy_pass http://api-server:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### Apache Konfiguration

```apache
<VirtualHost *:80>
    ServerName dashboard.compension.local
    DocumentRoot /var/www/compension-dashboard
    
    <Directory /var/www/compension-dashboard>
        Options Indexes FollowSymLinks
        AllowOverride None
        Require all granted
    </Directory>
    
    # Proxy für API
    ProxyPass /portal/app/api/ http://api-server:8080/portal/app/api/
    ProxyPassReverse /portal/app/api/ http://api-server:8080/portal/app/api/
</VirtualHost>
```

## Browser-Anforderungen

Minimale Browser-Versionen:
- Chrome/Edge: Version 90+
- Firefox: Version 88+
- Safari: Version 14+
- Mobile Safari/Chrome: Aktuelle Versionen

**Nicht unterstützt:** Internet Explorer (alle Versionen)

## Sicherheitshinweise

1. **Authentifizierung**: Tokens werden im Session-Speicher gehalten
2. **HTTPS**: Für Produktion immer HTTPS verwenden
3. **CSP**: Content Security Policy konfigurieren
4. **API-Keys**: Niemals hardcoded in der Datei speichern

