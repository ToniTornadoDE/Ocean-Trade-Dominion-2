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
| `live_pruefung.js` | nach dem Umschalten: Ist genau dieser Bau live, spielt er? Vier Bilder |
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

## Einen vorgegebenen Bau ausliefern

Liegt neben dem Bau-Ordner eine `summen.txt` (Format von `sha256sum`, Pfade `<ordnername>/<datei>` oder `./<datei>`), vergleichen
`pruefen` und `hochladen` jede Datei und die Dateizahl damit und brechen bei einer Abweichung ab. Ohne `summen.txt`
kommt nur ein Hinweis.

```bash
tools/deploy/deploy.sh pruefen <bau>/spieler
```

```bash
tools/deploy/deploy.sh hochladen <bau>/spieler
```

```bash
tools/deploy/deploy.sh aktivieren <release-id>
```

```bash
node tools/deploy/live_pruefung.js --bau <bau>/spieler --url https://<domain> --bilder <zielordner>
```

`live_pruefung.js` lädt jede Datei über die öffentliche Adresse und vergleicht ihre SHA-256 mit `summen.txt`. Erst das
belegt, dass genau dieser Bau live ist: Die Kennung im Release-Namen nennt nur den Commit, und `index.js` und
`index.wasm` können bei zwei Builds gleich sein. Cloudflare fügt je Abruf ein eigenes Skript in `index.html` ein; der
Vergleich lässt nur dieses Stück weg. Danach spielt das Skript in Chrome (390 × 844, Faktor 3) Start, Gründung,
Linienkauf und Rückkehr nach 26 Stunden durch und legt vier Bilder ab. Dauer etwa eine Minute.

- `--nur-auslieferung` prüft nur Dateien und Header (Sekunden).
- `--lokal` statt `--url` erprobt einen Bau vor dem Hochladen, ohne Header.
- Das Skript tippt auf feste Stellen. Bricht es mit `fehler.png` ab, zuerst das Bild ansehen: Vielleicht hat sich nur
  das Layout geändert (Tabellen `TIPP` und `FLAECHE`).

**Neue Fassung im Browser:** Alle Dateien kommen mit `Cache-Control: no-cache`, der Browser fragt also bei jedem Laden
nach. Unveränderte Dateien beantwortet der Server mit 304. Der ETag hängt an Änderungszeit und Größe, nach einem
Wechsel lädt deshalb auch ein unverändertes `index.wasm` neu. Eine schon offene Seite behält den alten Bau bis zum
nächsten Laden. Wer genau im Moment des Umschaltens lädt, kann alte und neue Dateien mischen; neu laden behebt das.

## Home-Screen-App nach dem Update auf dem iPhone

Gilt für den ersten Bau mit der App-Erkennung über `navigator.standalone` (ADR-0009 §6) und mit Manifest (ADR-0010).
Davor stand auch in der App „Probe im Browser“. Der Import auf dem Gründungsblatt kam mit `07ad98e0`.

**Das alte Symbol nicht löschen**, bevor die Welt im neuen Symbol geprüft ist. Mit dem Symbol geht sehr wahrscheinlich
auch der Spielstand der App verloren. Safari-Tab und App haben getrennte Speicher (Spike 3), im Tab liegt keine Kopie.

**1. Sichern (geht schon mit dem heutigen Live-Bau):**

1. Das Spiel über das vorhandene Symbol öffnen und „Probe im Browser“ antippen. Fehlt es: „Kontor“, nach unten
   wischen, „Spielstand“.
2. „Exportieren“, dann „Datei sichern / teilen“ und „In Dateien sichern“.
3. Zusätzlich „Als Text kopieren“ und den Text in eine Notiz einfügen (rund 12 000 Zeichen oder mehr).
4. In der Dateien-App nachsehen, dass `otd-<datum>.otd` da ist und nicht 0 Byte hat.

**2. Nach dem Upload:** Die App ganz schließen (App-Umschalter) und über dasselbe Symbol öffnen. Der neue Code kommt vom
Server. Einmal erscheint die Einführung („Überspringen“ links), nach längerer Pause zuerst das Rückkehr-Blatt. Fehlt „Probe im Browser“ und ist die Welt da, ist für den Spielstand nichts weiter nötig. Das alte Symbolbild
bleibt dann vermutlich.

**3. Neues Symbol, nur wenn „Probe im Browser“ stehen bleibt oder das neue Symbolbild gewünscht ist:** iOS liest
Manifest und Icon beim Anlegen des Symbols; ein vorhandenes übernimmt sie sehr wahrscheinlich nicht.

1. Noch einmal exportieren wie oben, damit der letzte Stand gesichert ist. Im alten Symbol danach nicht weiterspielen.
2. Die Seite in Safari öffnen und das neue Symbol **zusätzlich** anlegen; „Als Web-App öffnen“ bleibt an.
3. Das neue Symbol öffnen. Im Gründungsblatt nichts eingeben, sondern ganz unten „Spielstand importieren“ antippen.
4. „Datei wählen“ und die `.otd`-Datei nehmen, oder „Text einfügen“ mit dem Text aus der Notiz. Bei leerem Speicher kommt
   keine Rückfrage: Das Spiel lädt neu und zeigt die Welt. Die Einführung mit „Überspringen“ schließen.
5. Name der Reederei, Linien und Kasse prüfen, die App schließen und noch einmal öffnen.
6. Erst dann das alte Symbol entfernen und das neue noch einmal öffnen. Die Exportdatei behalten.

**Belegt (Chrome, 390 × 844, 2026-12-23), Live-Bau `ac6a320` nach Kandidat `be25e20`:** Bauwechsel im selben Speicher
erhält Welt, Kasse, Linien und Schiffe; die Einführung kommt einmal; ein Schiffskauf danach ist nach zweimaligem Neuladen
genau einmal abgebucht. Export aus `ac6a320` als Datei und als Text, Import auf dem Gründungsblatt: dieselbe Welt.

**Nicht am iPhone geprüft:** Teilen-Menü und Import, ob `navigator.standalone` ohne Manifest `true` ist, was mit dem
Speicher beim Entfernen des Symbols geschieht und ob ein altes Symbol das Manifest übernimmt. Zu den letzten beiden Punkten
gibt es nur Angaben von Entwicklern, keine von Apple.

## Rückschalten

```bash
tools/deploy/deploy.sh zurueck
```

Schaltet `current` auf das in `previous` vermerkte Release; ein zweiter Aufruf schaltet wieder
vor. Geräte mit Service Worker zeigen das ältere Release erst nach ihrem nächsten Update-Abgleich
(ADR-0010).

**Achtung, Spielstände:** Builds ab `e566e334` (2026-12-22) schreiben Spielstände in Formatversion 2
(`PlatzFormat.FORMAT_VERSION`). Ältere Builds, auch `0221679`, lehnen diese Stände mit „Bitte aktualisieren“ ab. Nach
einem Rückschalten über diese Grenze kommen Spieler, die schon mit dem neuen Bau gespeichert haben, nicht an ihren
Stand, bis wieder ein Bau mit Version 2 live ist. Deshalb möglichst mit einem neuen Bau nach vorn beheben; zurück nur,
wenn der neue Bau gar nicht startet.

## Offline-Start: Reihenfolge und Abschalten

Grundlage: ADR-0010 (Entscheidung 7, Rollback plan), Story web-plattform/011. Stand 2026-12-23: Stufe 1 ist live, die
Stufen 2 und 3 sind nicht ausgeliefert.

| Stufe | Was der Bau enthält | Für Spieler | Zurück |
|---|---|---|---|
| 1 | kein Service Worker, keine `index.service.worker.js` | wie bisher | `zurueck` oder ein älteres Release |
| 2 | PWA-Option aus, `index.service.worker.js` ist der **Ersatz-Worker**; keine Seite registriert ihn | keine Änderung | auf Stufe 1, weil noch kein Gerät einen Worker hat |
| 3 | PWA-Option an, `index.service.worker.js` ist der Service Worker des Spiels | Start ohne Netz, neuer Bau ab dem zweiten Start | nur auf Stufe 2 oder ein späteres Release |

**Woran man den Erfolg erkennt**

- **Stufe 2:** `spieler.info` nennt `pwa=0`. `https://<domain>/index.service.worker.js` antwortet mit 200 und enthält
  `unregister`, aber kein `CACHED_FILES`. Nach einem Start hat der Browser keinen Service Worker und keinen Cache.
- **Stufe 3:** `spieler.info` nennt `pwa=1`. Nach einem Start **über die öffentliche Adresse** wird der Worker aktiv, es
  gibt genau einen Cache, und ein Start ohne Netz zeigt dieselbe Welt. Ein Lauf gegen einen lokalen Server reicht nicht:
  Cloudflare ändert die `index.html` bei jedem Abruf.

**Vor Stufe 3 nötig:** Stufe 2 war live, der Browser-Lauf mit echten Builds ist grün, der Lauf am iPhone (ADR-0010, O2 bis
O6) ist gemacht, und der Nutzer hat freigegeben.

**Abschalten nach Stufe 3:**

1. Prüfen, ob das Release der Stufe 2 die Formatversion der Spielstände lesen kann (siehe „Rückschalten“).
2. Das Release der Stufe 2 aktivieren: `tools/deploy/deploy.sh aktivieren <release-id>`.
3. Beim nächsten Start läuft auf Geräten mit Worker noch der alte Bau; dabei löscht der Ersatz-Worker die Caches des
   Spiels und meldet sich ab. Ab dem Start danach kommt der Bau der Stufe 2. Spielstände bleiben unberührt.

**Nie auf Stufe 1 zurückschalten, sobald Stufe 3 live war.** Dort fehlt die Datei, der Server antwortet mit 404, und Geräte
mit Worker bleiben auf dem fehlerhaften Bau. `zurueck` nur benutzen, wenn `previous` ein Release ab Stufe 2 nennt.
`aufraeumen` darf das Release der Stufe 2 nicht löschen, solange es der Rückweg ist.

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
