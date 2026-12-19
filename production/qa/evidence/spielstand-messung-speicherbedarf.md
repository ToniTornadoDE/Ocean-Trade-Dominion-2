# Messbericht: Speicherbedarf mit `navigator.storage.estimate` (Story spielstand/042, AC-43, TR-spielstand-014)

Stand: 2026-12-19. **Status: gemessen in Chromium-Desktop** (Abschnitt 3). `o_eintrag` und `klein_bytes` sind belegt; `o_idb` ist mit `navigator.storage.estimate` in Chromium nicht auflösbar (Abschnitt 3, Einordnung). Am iPhone nicht gemessen, vom Nutzer angenommen.

Formel (GDD `design/gdd/spielstand.md`): `speicher_bytes = 2 · platz_bytes + Σ_j (eintrag_bytes_j + o_eintrag) + klein_bytes + o_idb`

## 1. Vorhandener Browserwert (Chromium-Desktop, kein Gerätewert)

Aus `production/qa/evidence/spielstand-028-bruecke-chromium.md` (Koordinator-Lauf 2026-12-19, Web-Export „Spieler“, Chromium über das Playwright-Plugin, frischer Browser-Kontext): `schaetzen` meldet **Quota 10 737 565 696 Byte, belegt 147 456 Byte** bei frischer Seite, gleich dem direkten `navigator.storage.estimate()`.

Einordnung: Das ist die Grundlast der frischen Seite in Chromium-Desktop. Es ist weder ein Wert „vor und nach dem Anlegen einer Welt“ noch `o_idb` im Sinn des GDD; der Wert kann Anteile außerhalb von IndexedDB enthalten. 147 456 = 36 · 4 096; ob Chromium die Belegung in 4-KiB-Schritten meldet, ist nicht geprüft.

## 2. Headless-Größen

`platz_bytes` headless: 28 002 bis 29 092 Byte (frisch gegründete Welt, 2 Linien, 120 Schiffe; `production/qa/evidence/spielstand-messung-platzschreiben.md`). `eintrag_bytes` ist headless nicht gemessen.

## 3. Browsermessung (Koordinator, Chromium, 2026-12-19)

Szene `tests/web/spielstand_web_speicher_test.gd`, Route `index.html?szene=spielstand_speicher` im Export „Testbau“ (neuer Scratchpad-Ordner), Chromium über das Playwright-Plugin `playwright@claude-plugins-official`, frischer Browser-Kontext, Viewport 390 × 844. Echter `IdbAdapter`, Kern wie in Story 036 (Testsysteme). Laufzeit 28 s. Vor jedem `estimate` wartet die Szene 2 s.

Ablauf: Datenbank neu (E0) → Generation beanspruchen, Platz A und B bestätigen (E1, Wertlängen `plaetze` und `klein`) → N = 1 000 Journal-Einträge einzeln bestätigt (E2, Summe der Wertlängen `journal`).

| Wert | Gemessen |
|---|---|
| Quota | 10 737 565 696 Byte |
| E0 (nach Neuanlegen) | 147 456 Byte |
| E1 (nach 2 Plätzen) | 147 456 Byte |
| E2 (nach 1 000 Einträgen) | 442 368 Byte |
| `platz_bytes` (A, B) | 5 254 / 5 254 Byte (Testsysteme, keine gegründete Welt) |
| `klein_bytes` | 8 Byte (nur der Generationseintrag) |
| `journal_bytes` (Summe), `eintrag_bytes` (Mittel) | 188 000 Byte, 188 Byte |
| E2 − E0 | 294 912 Byte |
| `o_eintrag` = (E2 − E1) / N − `eintrag_bytes` | ≈ 107 Byte je Eintrag |
| `o_idb` = E1 − E0 − 2 · `platz_bytes` − `klein_bytes` | −10 516 Byte, **nicht aussagekräftig** |

**Einordnung:**
- E1 = E0: Zwei Plätze mit zusammen 10 516 Byte ändern die Meldung von `estimate` nicht. Chromium meldet die Belegung grob (alle Werte sind Vielfache von 4 096; E2 − E0 = 72 · 4 096) und zieht sie verzögert nach. `o_idb` ist mit diesem Messweg in Chromium deshalb nicht bestimmbar; der negative Wert ist ein Artefakt der Auflösung, kein Messergebnis.
- `o_eintrag` ≈ 107 Byte stützt sich auf einen Zuwachs von 294 912 Byte über 1 000 Einträge und ist damit gröber als ±4 Byte je Eintrag.
- Prüfung von `speicher_bytes`: Mit den gemessenen Werten ergibt die Formel 294 912 Byte und trifft E2 − E0. Die Prüfung ist zum Teil zirkulär, weil `o_eintrag` und `o_idb` aus denselben Messpunkten abgeleitet sind. Unabhängig belegt ist: Die Belegung wächst um etwa 295 Byte je bestätigtem Journal-Eintrag (188 Byte Nutzdaten).
- `platz_bytes` stammt von den Testsystemen (5 254 Byte), nicht von einer gegründeten Welt (headless 28 002 bis 29 092 Byte, Abschnitt 2).
- `klein_bytes` enthält nur den Generationseintrag; `SpeicherBruecke.klein_schreiben` liefert heute -1 (Store `klein` im Produktionsweg nicht verdrahtet).

Bild: `production/qa/evidence/spielstand-messung-speicherbedarf.png`.

## 4. Referenzgerät

| Messung | Wert am iPhone | Urteil |
|---|---|---|
| `o_idb`, `o_eintrag`, `klein_bytes`, Prüfung `speicher_bytes` | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |
