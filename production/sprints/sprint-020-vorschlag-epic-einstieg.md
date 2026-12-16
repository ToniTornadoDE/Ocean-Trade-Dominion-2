# Vorschlag: Epic Einstieg (S20-A5)

> **Status**: Vorschlag, nicht angelegt
> **Erstellt**: 2026-12-16 für producer (Aufgabe S20-A5, Übertrag S19-A2)
> **Befunde**: B2 und B23 in `production/sprints/sprint-019.md`
> **Entscheidung offen**: Der Nutzer entscheidet, ob das Epic unter `production/epics/einstieg/` angelegt wird und ob danach `/create-stories einstieg` läuft.

## Overview

Das Epic Einstieg baut die Ablaufsteuerung beim Start, wie sie das GDD `design/gdd/einstieg.md` beschreibt. Sie liest das Ladeergebnis des Spielstands (L1 bis L10) und den Kontext Safari-Tab oder Home-Screen-App und zeigt danach genau einen Bildschirm: die Installationsanleitung, das Gründungsblatt der Reederei-Identität, die Meldung des Spielstands oder die Karte. Nach der Gründung führt der Einstieg den Spieler in zwei Teilen bis zum ersten bearbeiteten Brennpunkt. Technisch ist der Einstieg die Stelle, die den Host für den echten Spielstart aufruft. Genau diese Stelle fehlt heute im Produktionscode, und deshalb ist das Epic auch für die bereits fertigen Foundation- und Core-Epics nötig.

## Layer

Das GDD nennt in seiner Kurzreferenz den Layer `Polish` und die Priorität `MVP`. Die Architektur (`docs/architecture/architecture.md`, Tabelle der Module) ordnet den Einstieg der Schicht Presentation unter `src/anzeige/einstieg/` zu. Für `production/epics/index.md` schlage ich deshalb den Layer Presentation vor. Der Teil, der nur den Host startet, ist allerdings Foundation-nah und kann als erste Story vor allen sichtbaren Bildschirmen laufen.

## GDD-Bezug

- **GDD**: `design/gdd/einstieg.md`, Status Approved (Re-Review vom 2026-11-20, Nachzüge bis 2026-12-11). Das GDD nennt Mockups unter `.playwright-mcp/` (`ei-kontext.png`, `ei-overview.png`, `ei-overview-entwurf.png`), die am 2026-12-16 nicht im Arbeitsbaum liegen; die UX-Spec liegt unter `design/ux/einstieg.md`.
- **Anforderungen**: TR-einstieg-001 bis TR-einstieg-010 in `docs/architecture/tr-registry.yaml`. Die Stories sollen sie beim Anlegen frisch lesen.
- **Governing ADRs (vorläufig)**: ADR-0001 (Kern-Status meldet die Gründung, der Einstieg übernimmt nach Live), ADR-0002 (§15 `EigenabschnittQuelle` für den eigenen Abschnitt `einstieg`, §17 Ladeergebnis L10), ADR-0003 (Host, Hauptschleife und Web-Plattform) und ADR-0007 (Lesesichten und Ereignisstrom für die Anzeige). Die endgültige Liste legt `/create-stories einstieg` gegen das Control Manifest fest.
- **Abhängige Epics**: Spielstand, Host, Reederei-Identität sowie Brennpunkte und Maßnahmen (für den zweiten Teil der Führung) sind angelegt. Karte und Netzdarstellung, Entscheidungs-Oberfläche sowie Zeitraffer, Rückkehr und Logbuch haben noch kein Epic; der zweite Teil der Führung und die Bildschirme hängen an ihnen.

## Warum das Epic jetzt nötig ist

Der Host kann den echten Spielstart bereits ausführen, aber niemand im Produktionscode löst ihn aus. In `src/host/host.gd` steht der Schalter `systeme_starten` in `Host.Eingaben` (Zeile 108) mit der Vorgabe `false`. Der Doc-Kommentar darüber sagt, dass er so bleibt, „bis der Einstieg es setzt“. Nur wenn der Schalter gesetzt ist, ruft `Host.starten` in Zeile 250 und 251 `HostStart.starten` auf; erst dort werden die Fachsysteme gebaut und angemeldet, `Kern.starten` gerufen und der Startweg ausgeführt. Im Ordner `src/` setzt keine Datei den Schalter auf `true`. Die Hauptszene `src/host/host.tscn` bindet nur `host.gd` ein, und keine Datei in `src/` baut `Host.Eingaben` oder ruft `Host.starten`. Den Schalter setzt bisher nur der Integrationstest `tests/integration/host/host_spielstart_test.gd`.

Daraus folgen die beiden offenen Befunde aus Sprint 19:

- **B2**: `systeme_starten` hat keinen Produktionsaufrufer. Der Befund ist dem producer mit dem Epic Einstieg zugewiesen.
- **B23**: `fracht/029` AC-B2 verlangt den Aufruf des Startwegs im Spiel. `HostStart.starten` ruft `Startweg.vor_start` und `nach_start`, aber nur hinter `systeme_starten`; die Ursache ist dieselbe wie bei B2.

Die Story `host/024` hat die Startstelle selbst geliefert. Sie liegt nur deshalb im Epic Host, weil es kein Epic Einstieg gab (Abschnitt Context der Story). Der Aufrufer dieser Startstelle gehört nach GDD und Architektur in den Einstieg. Solange er fehlt, startet das ausgelieferte Spiel keine Fachsysteme, obwohl ihre Epics weitgehend Complete sind.

## Vorgeschlagener Zuschnitt für `/create-stories einstieg`

1. **Produktionsaufrufer**: Die Hauptszene baut die `Host.Eingaben` mit `systeme_starten = true` und ruft `Host.starten`. Ein Integrationstest startet über die Hauptszene, prüft angemeldete Systeme und E = 0 und schließt damit B2 und B23. Diese Story braucht keine Bildschirme und kann vor allen anderen laufen.
2. **Verteilung auf einen Bildschirm** nach Ladeergebnis L1 bis L10 und Kontext Tab oder App (TR-einstieg-002), zunächst mit Platzhalter-Bildschirmen.
3. **Ladebildschirm**, statisch bis zum Ladeergebnis (TR-einstieg-001).
4. **Eigener Abschnitt `einstieg`** im Spielstand über `EigenabschnittQuelle` (ADR-0002 §15).
5. **Installationsanleitung im Tab** und **Führung Teil 1 und Teil 2**, sobald die Epics Karte und Entscheidungs-Oberfläche Stories haben.

Die Zahl und der Schnitt der Stories sind ein Vorschlag. `/create-stories einstieg` prüft sie gegen das GDD, die TR-Einträge und das Control Manifest.

## Was dieser Vorschlag nicht tut

Er legt weder `production/epics/einstieg/` noch eine EPIC.md an und ändert `production/epics/index.md` nicht um eine Zeile Einstieg. Beides geschieht erst nach der Entscheidung des Nutzers.
