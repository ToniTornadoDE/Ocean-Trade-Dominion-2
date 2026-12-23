# Evidence: karte/025 (Engpass-Marke: Gründe, Auswahl der drei, fremder Stau)

Stand 2026-12-22. Web-Testbau (Preset „Testbau“), Chromium headless über das Playwright-Plugin, Viewport 390 × 844, eigener
statischer Server auf eigenem Port, per PID beendet. Route `?szene=karte_zeichenliste&fall=r25_<fall>` (Beleg-Skript
`tests/web/karte/karte_engpass_beleg.gd`): echte `Karte` mit Fake-Welt (Linien Hamburg–Lissabon–Dakar und Rotterdam–Lissabon
des Spielers, F1-Linie Santos–Kapstadt), Safe Area 47/34, `leiste_h` 72, reduzierte Bewegung an. Die Engpässe der Fälle
`r25_stau` bis `r25_frachtberg` baut der echte `EngpassBesitzerSicht.eintrag_bauen` mit den Regeldaten E0
(`tests/fixtures/engpass_und_grundsaetze/regeldaten_e0.json`: `stau_dauer_s` 21 600, `umstieg_grenze_teu` 600); die Karte
liest sie über die Sicht `&"engpass"` und `besitzer_sicht(spieler)`. Prüfhafen ist 3 (Lissabon).

| Bild | Kriterium | Inhalt |
|---|---|---|
| `eg-stau-ohne-marke.png` | Engpass AC-33 (1) | Stau seit 21 599 s: kein Eintrag (`eintrag=false`), keine Marke. |
| `eg-kai-engpass.png`, `karte-025/eg-kai-engpass-lupe-lissabon.png` | AC-33 (2) | Stau seit 21 600 s: Kai 1000 ‰, genau ein gefüllter Rhombus `#ec4c20`, Diagonale 16 dp, Rand 2 dp Knochenweiß, Einschnitt an der vom Hafen abgewandten Spitze; im routenfreien Sektor 5. |
| `eg-beide-gruende.png` | AC-33 (3) | Stau seit 32 400 s (Kai 1500 ‰) und w 780 (1300 ‰): Gründe `[KAI, UMSTIEG]`, eine Marke, Frachtpunkte 780. |
| `eg-umstieg-engpass.png` | AC-34 (1) | w 600: Grund `[UMSTIEG]`, Marke und 5 Punkte. |
| `eg-frachtberg-ohne-marke.png` | AC-34 (2) | 600 TEU Ladung, w 0: kein Eintrag, 5 Punkte, keine Marke. |
| `eg-drei-von-fuenf.png` | AC-35 (1) | Fünf Engpässe des Spielers (Folge 4, 2, 3, 1, 6): Marken nur an 2, 3, 4 (`marken=[2, 3, 4]`; die Auswahl der drei trifft `EngpassBesitzerSicht.liste_setzen`). |
| `eg-fremder-stau.png` | AC-35 (2), AC-38 | Lupe um Santos (5): Stau der F1 ohne Marke; die Karte liest nur `besitzer_sicht(spieler)`. |

Kein Pulsieren, Glühen oder roter Text: die Marke ist ein ruhiges Polygon ohne Tween außer dem Einsetzen (Story 026).

Konsole (`KARTE_BELEG_025`, Auszug):

```text
fall=r25_stau eintrag=false gruende=[] schwere_pm=0
fall=r25_kai eintrag=true gruende=[0] schwere_pm=1000
fall=r25_kai marke=3 farbe=ec4c20 deckkraft=1.00 diagonale=16.0 rand_strich=2.0 sektor=5 rueckfall= route=14.8 ring=4.0 name=74.3 punkte=- bildrand=133.1
fall=r25_beide eintrag=true gruende=[0, 1] schwere_pm=1500
fall=r25_umstieg eintrag=true gruende=[1] schwere_pm=1000
fall=r25_frachtberg eintrag=false gruende=[] schwere_pm=0
fall=r25_drei marken=[2, 3, 4]
```

Unit-Tests: `tests/unit/karte/karte_engpass_test.gd` (Umriss, Sektor der Platzwahl, nur drei der Liste und kein fremder Stau).

## Offen

- EO: Panel „Kai und Umstieg“ bzw. „Umstieg“ (AC-33, AC-34) und die Liste mit „und 2 weitere“ in Knochen-Zwei (AC-35).
- Die Taktringe (Ringstapel) sind noch nicht gezeichnet; die Platzwahl rechnet ihren Platz mit vier Ringen mit.
- Sign-off `art-director`: offen (Lean-Lauf).

**Nachtrag 2026-12-23 (Panel und Liste belegt, alle Bilder neu aufgenommen):** `eg-stau-ohne-marke.png`, `eg-kai-engpass.png` und
`eg-beide-gruende.png` zeigen jetzt die Kette aus zwei wartenden Schiffen. `eg-hafen-panel-kai-und-umstieg.png`: Titel „Lissabon ·
Kai und Umstieg“ (AC-33). `eg-hafen-panel-umstieg.png`: „Lissabon · Umstieg“ (AC-34). `eg-liste-und-2-weitere.png`: „und 2 weitere“
ohne Marke, gemessen `#c8c0b0` (Knochen-Zwei), auf dem Stand mit der neuen Liste aus 8a562cd7 (AC-35). Fälle `g_panel_beide`,
`g_panel_umstieg`, `g_liste` in `tests/web/karte/karte_gegenstuecke_beleg.gd`, Wortlaute aus `HostBrennpunktTexte`. Die Werte
„Kai-Last 0 %“ und „Stau seit 9 h“ in den Panels sind Platzhalter der Beleg-Szene. Offen ist nur die Bildabnahme.
