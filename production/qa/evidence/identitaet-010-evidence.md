# Evidence identitaet/010: Gründungsblatt an Host und Einstieg

**Lauf**: Koordinator, 2026-12-20. Web-Export Preset „Spieler“ (Debug, Produktweg `src/host/host.tscn`) in einen Scratchpad-Ordner, eigener statischer Server (gezielt per PID beendet), Chromium headless über das Playwright-Plugin, 390×844, leerer Speicher (neuer Ursprung, kein IndexedDB-Stand).

| Schritt | Erwartet | Ergebnis |
|---|---|---|
| Start ohne Speicher (L2) | Anleitung „Als App installieren“ mit „Im Browser probieren“ | `EINSTIEG: ANLEITUNG ios=nein`; Screenshot `identitaet-010-l2-anleitung.png` |
| „Im Browser probieren“ (L3) | Gründungsblatt gleitet ein, Fall LEER, Name leer, Minze vorgewählt, Heimathafen Hamburg, Knopf gesperrt | Screenshot `identitaet-010-l3-blatt.png` |
| Tipp aufs Namensfeld, „Nordlicht“, Enter, Farbe Blattgrün | HTML-Feld mit Fokus, Zähler 9/24, Hausfarbe Blattgrün, Knopf aktiv | Feld fokussiert (`activeElement` = INPUT); Screenshot `identitaet-010-l3-ausgefuellt.png` |
| „Reederei gründen“ | Gründung im Kern, Blatt gleitet ab, Einstieg wechselt zur Karte | Blatt weg, grauer Bildschirm (die Karte ist noch nicht gebaut, Epic Karte); IndexedDB `otd_spielstand` angelegt; Screenshot `identitaet-010-nach-gruendung.png` |
| Konsole bis hier | keine Fehler | 0 Fehler, 0 Warnungen |

L10 (Sheet nach gescheitertem Schreiben) ist im Browser nicht nachstellbar ohne Eingriff in IndexedDB; belegt durch `tests/integration/identitaet/gruendungsblatt_gruendung_test.gd` (Fälle L10, Ablehnung des Kerns, Abgleiten vor dem Wechsel) und den Kern-Fix `tests/integration/simulationskern/simulationskern_gruendung_gescheitert_test.gd`.

**Befund außerhalb dieser Story**: Nach einem Neuladen der Seite lädt die Welt, aber `SpeicherBruecke.klein_schreiben` (noch nicht verdrahtet, bekannt) und `platz_schreiben` (kein `PlatzSchreiber` nach dem Laden) liefern -1 mit `push_warning` (32 Konsolenzeilen). Der Spielstand wird nach dem Laden also nicht weiter gesichert. Als Folgearbeit an das Spielstand-Epic gemeldet.

Gerätelauf iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
