# Evidence: einstieg/008 Installationsanleitung im Tab

> **Story**: `production/epics/einstieg/story-008-installationsanleitung-im-tab.md`
> **GDD**: `design/gdd/einstieg.md` Regel 3, AC-3. **UX**: `design/ux/einstieg.md` Wireframe 2 (Variante Start), Mockup `design/ux/mockups/einstieg-block1.png`.
> **Stand**: Szene, Tests und Browserlauf fertig (Koordinator, 2026-12-19).

## Szene und Route

Preset `Testbau`, Szene `tests/web/einstieg_anleitung_test.tscn`:

- `?szene=einstieg_anleitung&ua=ios`: iOS-Text.
- `?szene=einstieg_anleitung&ua=allgemein`: allgemeiner Text.

Die Szene ersetzt die Erkennung von iOS durch den Parameter `ua` (die echte Erkennung ist `HostIos.erkennen`, ADR-0009 §6).
Sie baut `Einstieg` (leerer Speicher im Tab: Ergebnis L2, im Tab L3) und `Anleitung` ohne Host und zeigt nach dem Tipp einen
Platzhalter "Gründungsblatt (Platzhalter)". Der Tipp kommt vom Prüfer; bleibt er 300 s aus, endet die Szene mit `ENDE FEHLER Kein Tipp`.

## Produktweg (echter Host, echter User-Agent)

Route `?szene=einstieg_produkt` im Testbau-Export: `testgeruest_web.gd` wechselt auf `res://src/host/host.tscn`; der Host startet mit
`produktions_eingaben` (Fake nur über den Browser: frischer Kontext, leerer IndexedDB, Tab). Dort entscheidet der User-Agent (UA-Override
aus Playwright) über iOS (`HostIos.erkennen`). Steht die Anleitung, schreibt der Host einmal `EINSTIEG: ANLEITUNG ios=ja` oder
`EINSTIEG: ANLEITUNG ios=nein`.

**Lauf (Koordinator, 2026-12-19, zweiter Export nach den Review-Fixes):** Chromium über das Playwright-Plugin, je Fall frischer Kontext 390×844, deviceScaleFactor 2.

| User-Agent | Konsolenzeile | Screenshot |
| ---- | ---- | ---- |
| iPhone Safari (iOS 18, hasTouch) | `EINSTIEG: ANLEITUNG ios=ja` | `production/qa/evidence/einstieg-anleitung-produkt-ios.png` (Teilen-Symbol, Home-Bildschirm) |
| Linux Chrome 130 (ohne Touch) | `EINSTIEG: ANLEITUNG ios=nein` | `production/qa/evidence/einstieg-anleitung-produkt-allgemein.png` (Menü des Browsers, Startbildschirm) |

Keine Fehlerzeilen in der Konsole. Damit ist AC-2 mit echtem User-Agent über den Host belegt.

## Erwartete Konsolenzeilen (Testszene)

| Route | Zeile vor dem Tipp | Zeile nach dem Tipp | Schluss |
| ---- | ---- | ---- | ---- |
| `ua=ios` | `EINSTIEG_ANLEITUNG: ANLEITUNG text=ios knoepfe=1` | `EINSTIEG_ANLEITUNG: GRUENDUNGSBLATT offen` | `EINSTIEG_ANLEITUNG: ENDE BESTANDEN` |
| `ua=allgemein` | `EINSTIEG_ANLEITUNG: ANLEITUNG text=allgemein knoepfe=1` | `EINSTIEG_ANLEITUNG: GRUENDUNGSBLATT offen` | `EINSTIEG_ANLEITUNG: ENDE BESTANDEN` |

## Erwartetes Bild (vor dem Tipp)

Petrol-Grund `#0C3440`, unten das Sheet in Petrol-Hoch `#184C58` mit oberen Ecken Radius 12, ohne Griff:
Titel "Als App installieren", Satz "Dein Spielstand ist nur in der App dauerhaft sicher.", drei nummerierte Schritte
(Ziffernkreis 24 dp), leiser Hinweis "Im Browser bleibt dein Stand womöglich nur einige Tage.", ein Umriss-Knopf
"Im Browser probieren" (48 dp, volle Breite). Kein Install-Knopf.

- iOS: 1 "Tippe auf das Teilen-Symbol.", 2 "Wähle „Zum Home-Bildschirm“.", 3 "Öffne Ocean Trade Dominion vom Home-Bildschirm."
- Allgemein: 1 "Öffne das Menü deines Browsers.", 2 "Wähle „Zum Startbildschirm hinzufügen“.", 3 "Öffne Ocean Trade Dominion vom Startbildschirm."

Nach dem Tipp steht der Platzhalter "Gründungsblatt (Platzhalter)", die Anleitung ist weg.

Bekannte Abweichungen vom Mockup (Platzhalter bis zur Entscheidungs-Oberfläche): kein Hinweisband "Probe im Browser" darüber, keine Safe Area,
kein Schriftzug hinter dem Sheet, Standard-Schrift. Das Teilen-Symbol im ersten Schritt ist Text, kein Glyph.

## Belege

| Beleg | Datei | Status |
| ---- | ---- | ---- |
| Screenshot iOS-Text | `production/qa/evidence/einstieg-anleitung-ios.png` | vorhanden |
| Screenshot allgemeiner Text | `production/qa/evidence/einstieg-anleitung-allgemein.png` | vorhanden |
| Konsolenzeilen beider Routen | Abschnitt „Browserlauf“ | vorhanden |
| Screenshots Produktweg (echter UA) | `einstieg-anleitung-produkt-ios.png`, `einstieg-anleitung-produkt-allgemein.png` | vorhanden |
| Screenshot nach dem Tipp | `production/qa/evidence/einstieg-anleitung-nach-tipp.png` | vorhanden |
| Headless-Tests | `tests/unit/einstieg/anleitung_test.gd`, `tests/integration/einstieg/einstieg_anleitung_test.gd`, `tests/integration/einstieg/einstieg_anleitung_szene_test.gd` | grün |

## Handtest iPhone (Safari-Tab)

Anleitung, Texte, Tipp auf "Im Browser probieren" und Erkennung von iOS (`HostIos.erkennen`) am iPhone: nicht gemessen, vom Nutzer
am 2026-12-15 als erfolgreich angenommen.

## Browserlauf (Koordinator, 2026-12-19)

Chromium über das Playwright-Plugin, eigener Kontext je Fall, Viewport 390×844, deviceScaleFactor 2, Export `Testbau` aus dem Arbeitsstand vor dem Commit, lokal ausgeliefert.

| Route | Konsolenzeilen |
| ---- | ---- |
| `ua=ios` | `EINSTIEG_ANLEITUNG: ANLEITUNG text=ios knoepfe=1` |
| `ua=allgemein` | `EINSTIEG_ANLEITUNG: ANLEITUNG text=allgemein knoepfe=1` |
| `ua=ios`, Tipp auf „Im Browser probieren“ (390×844, Punkt 195/824) | `ANLEITUNG text=ios knoepfe=1`, `GRUENDUNGSBLATT offen`, `ENDE BESTANDEN` |

Das Bild entspricht der Beschreibung oben: Sheet unten mit Titel, Sicherheitssatz, drei nummerierten Schritten, leisem Hinweis und einem Umriss-Knopf; kein Install-Knopf. Die Texte für iOS und allgemein unterscheiden sich wie erwartet.
