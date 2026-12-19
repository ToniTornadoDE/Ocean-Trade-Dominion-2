# Messbericht (Entwurf): Speicherbedarf mit `navigator.storage.estimate` (Story spielstand/042, AC-43, TR-spielstand-014)

Stand: 2026-12-19. **Status: offen.** `o_idb`, `o_eintrag` und `klein_bytes` sind noch nicht gemessen; die Prüfung von `speicher_bytes` fehlt.

Formel (GDD `design/gdd/spielstand.md`): `speicher_bytes = 2 · platz_bytes + Σ_j (eintrag_bytes_j + o_eintrag) + klein_bytes + o_idb`

## 1. Vorhandener Browserwert (Chromium-Desktop, kein Gerätewert)

Aus `production/qa/evidence/spielstand-028-bruecke-chromium.md` (Koordinator-Lauf 2026-12-19, Web-Export „Spieler“, Chromium über das Playwright-Plugin, frischer Browser-Kontext): `schaetzen` meldet **Quota 10 737 565 696 Byte, belegt 147 456 Byte** bei frischer Seite, gleich dem direkten `navigator.storage.estimate()`.

Einordnung: Das ist die Grundlast der frischen Seite in Chromium-Desktop. Es ist weder ein Wert „vor und nach dem Anlegen einer Welt“ noch `o_idb` im Sinn des GDD; der Wert kann Anteile außerhalb von IndexedDB enthalten. 147 456 = 36 · 4 096; ob Chromium die Belegung in 4-KiB-Schritten meldet, ist nicht geprüft.

## 2. Headless-Größen

`platz_bytes` headless: 28 002 bis 29 092 Byte (frisch gegründete Welt, 2 Linien, 120 Schiffe; `production/qa/evidence/spielstand-messung-platzschreiben.md`). `eintrag_bytes` ist headless nicht gemessen.

## 3. Ausstehende Browsermessung (Koordinator, Chromium)

Festlegung: N = 1 000 Journal-Einträge (groß genug, dass ein Zuwachs je Eintrag über eine mögliche 4-KiB-Quantisierung hinaus sichtbar ist).

1. Frischer Browser-Kontext, Testbau mit Kern und Spielstand (Gerüst unter `tests/web/`, andere Lane). `estimate` lesen: E0.
2. Welt gründen, auf `welt_angelegt` mit `ok` warten (zwei Plätze, Generation, Einträge in `klein`). `estimate` lesen: E1. Dazu die Bytes beider Plätze (Länge der Werte in `plaetze`) und der Werte in `klein` lesen.
3. N Spielerkommandos annehmen lassen, bis N Einträge im Store `journal` bestätigt sind. `estimate` lesen: E2. Dazu die Summe der Wertlängen in `journal`.
4. Auswerten: `o_idb ≈ E1 − E0 − 2 · platz_bytes − klein_bytes`; `o_eintrag ≈ (E2 − E1) / N − Mittel(eintrag_bytes)`; `speicher_bytes` nach Formel gegen E2 − E0 prüfen.

Einschränkung: `SpeicherBruecke.klein_schreiben` liefert heute -1 (Store `klein` im Produktionsweg nicht verdrahtet). `klein_bytes` ist damit nur das, was Gründung und Beanspruchen schreiben.

## 4. Referenzgerät

| Messung | Wert am iPhone | Urteil |
|---|---|---|
| `o_idb`, `o_eintrag`, `klein_bytes`, Prüfung `speicher_bytes` | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |
