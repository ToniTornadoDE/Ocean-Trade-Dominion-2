# Auslieferung des Web-Builds auf einen eigenen Server (Entwurf)

Stand: Entwurf vom 2026-12-22. Grundlage: ADR-0012 §1 und §2 (Build, Header), ADR-0010
(Service Worker, Startadresse), ADR-0003 (Single-Thread, HTTPS-Pflicht). Der öffentliche Ort ist
noch eine Entscheidung des Nutzers; die Dateien hier setzen nichts davon voraus.

Im Repository stehen nur Platzhalter (`<server>`, `<domain>`, `<benutzer>`). Die echten Werte
stehen in `tools/deploy/deploy.local.env`; die Datei ist per `tools/deploy/.gitignore` ausgeschlossen.

## Dateien

| Datei | Zweck |
|---|---|
| `../build/web-build.sh` | Export eines Presets, Vorkompression `.br`/`.gz`, Größenbericht |
| `deploy.sh` | Hochladen, Prüfsummen, Symlink umsetzen, Rückschalten, Aufräumen, Header prüfen |
| `deploy.local.env.beispiel` | Vorlage für die lokale Konfiguration |
| `nginx/otd-web-acme.conf.entwurf` | vorübergehender HTTP-vHost für die erste Zertifikatsausstellung |
| `nginx/otd-web.conf.entwurf` | endgültiger vHost (HTTPS, Header, vorkomprimierte Dateien) |

## Aufbau auf dem Server

```
<web-wurzel>/                 z. B. /srv/otd-web, gehört dem Deploy-Benutzer
├── releases/<release-id>/    ein Build je Ordner, <release-id> = <Build-Kennung>-<HHMMSS UTC>
├── manifests/<release-id>.sha256
├── staging/                  Zwischenablage beim Hochladen
├── current -> releases/<release-id>    nginx-root
└── previous                  Release-ID vor dem letzten Umschalten
```

Die Ablage ist vollständig getrennt von anderen Anwendungen auf dem Server. Ein gewöhnlicher
Deploy braucht weder root noch ein Neuladen von nginx: nginx löst den Symlink je Anfrage auf.

## Ersteinrichtung (einmalig, mit root, erst nach Freigabe)

Reihenfolge einhalten; jeder Schritt ist für sich prüfbar.

1. **DNS:** Eintrag für `<domain>` auf den Server anlegen. Liegt die Zone bei einem Proxy-Dienst
   (etwa Cloudflare), den Eintrag zuerst **ohne Proxy** (nur DNS) anlegen. Mit Proxy und
   erzwungenem HTTPS liefe die HTTP-01-Prüfung sonst ins Leere.
   Prüfen: `dig +short A <domain>` zeigt die Server-Adresse.
2. **Brotli-Modul** (optional, empfohlen): `apt install libnginx-mod-http-brotli-static`
   (Debian-Paket, lädt sich über `/etc/nginx/modules-enabled/`). Ohne Modul in
   `otd-web.conf.entwurf` die Zeile `brotli_static on;` auskommentieren; dann gibt es nur gzip.
3. **Ablage:** `install -d -o <benutzer> -g <benutzer> -m 755 <web-wurzel> <web-wurzel>/releases <web-wurzel>/manifests <web-wurzel>/staging`
4. **ACME-vHost:** `nginx/otd-web-acme.conf.entwurf` mit ersetzten Platzhaltern nach
   `/etc/nginx/sites-available/otd-web.conf`, Symlink in `sites-enabled/`, dann `nginx -t` und
   `systemctl reload nginx`.
5. **Zertifikat:** `certbot certonly --webroot -w <acme-wurzel> -d <domain>`. Die Erneuerung läuft
   danach über den vorhandenen `certbot.timer` mit demselben Webroot.
6. **TLS-vHost:** dieselbe Datei durch `nginx/otd-web.conf.entwurf` (Platzhalter ersetzt)
   ersetzen, `nginx -t`, `systemctl reload nginx`. Vor dem ersten Release liefert der vHost 404,
   weil `current` noch fehlt.
7. **Optional Proxy:** erst jetzt den DNS-Eintrag auf „Proxy“ umstellen, falls gewünscht. Dann
   prüfen, dass der Proxy `.br` nicht neu packt und die Header durchlässt (`deploy.sh online`).

## Gewöhnlicher Deploy

```bash
tools/build/web-build.sh --sauber spieler
```

```bash
tools/deploy/deploy.sh pruefen
```

```bash
tools/deploy/deploy.sh hochladen
```

```bash
tools/deploy/deploy.sh aktivieren <release-id>
```

```bash
tools/deploy/deploy.sh online
```

- `--sauber` exportiert aus einem Auszug von `HEAD`; nur dann enthält der Build genau den Stand,
  den die Build-Kennung nennt. `deploy.sh` lehnt Builds aus einer Arbeitskopie mit
  uncommitteten Änderungen ab.
- `hochladen` legt das Release erst in `staging/` ab, vergleicht alle SHA-256-Prüfsummen und die
  Dateizahl und verschiebt es erst danach nach `releases/`. `current` bleibt unverändert.
- `aktivieren` prüft die Prüfsummen erneut und setzt `current` atomar um (`ln -sfn` auf einen
  Zwischennamen, dann `mv -T`).
- Jeder Befehl außer `liste` und `online` nimmt `--trocken` an und zeigt dann nur die Befehle für
  den Server.

## Rückschalten

```bash
tools/deploy/deploy.sh zurueck
```

Schaltet `current` auf das in `previous` vermerkte Release; ein zweiter Aufruf schaltet wieder
vor. Geräte mit Service Worker zeigen das ältere Release erst nach ihrem nächsten Update-Abgleich
(ADR-0010).

## Aufräumen

```bash
tools/deploy/deploy.sh aufraeumen 5
```

Behält die 5 neuesten Releases, nie `current` und `previous`. Ein Spieler-Build belegt etwa
das Dreifache des rohen Exports (roh + `.br` + `.gz`).

## Probebetrieb ohne Server

Mit `OTD_SSH_ZIEL="lokal"` und einem lokalen Ordner als `OTD_WEB_WURZEL` laufen alle
Fernskripte lokal; so lässt sich der Ablauf ohne Server prüfen:

```bash
OTD_DEPLOY_KONFIG=/pfad/zu/probe.env tools/deploy/deploy.sh hochladen
```

## Header (ADR-0012 §2)

| Datei | Cache-Control | weitere |
|---|---|---|
| alle | `no-cache` mit `ETag` | `X-Content-Type-Options: nosniff` |
| `.wasm` | wie oben | `Content-Type: application/wasm` |
| vorkomprimiert | wie oben | `Content-Encoding: br` bzw. `gzip`, `Vary: Accept-Encoding` |
| `/` | — | `302` auf `/index.html` |

Keine COOP/COEP-Header (Single-Thread). Die CSP steht zuerst nur berichtend
(`Content-Security-Policy-Report-Only`); Begründung im Kommentar des vHosts.
`deploy.sh online` prüft diese Punkte gegen die öffentliche Adresse.
