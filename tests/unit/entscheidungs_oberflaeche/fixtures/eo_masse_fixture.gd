## Fixtures der Formel-Tests der Entscheidungs-Oberfläche (GDD `entscheidungs-oberflaeche.md`, Acceptance Criteria,
## Fixtures). Die Startwerte entsprechen `assets/data/darstellung/oberflaeche.json`; die Tests bauen
## [OberflaecheMasse] über [method OberflaecheMasse.aus_text] ohne Datei-I/O.
extends RefCounted

## `EO_REF`: 390 × 844 dp, Safe Area 47 oben und 34 unten.
const REF: Dictionary = {"b": 390.0, "h": 844.0, "safe_o": 47.0, "safe_u": 34.0}
## `EO_SE`: 375 × 667 dp, Safe Area 20 und 0.
const SE: Dictionary = {"b": 375.0, "h": 667.0, "safe_o": 20.0, "safe_u": 0.0}
## `EO_KLEIN`: 320 × 568 dp, Safe Area 20 und 0.
const KLEIN: Dictionary = {"b": 320.0, "h": 568.0, "safe_o": 20.0, "safe_u": 0.0}

## Startwerte aller Datenfelder (GDD Formulas, Spalte „data file“, und Maße aus Regel 1, `kopf_h`, UX `hauptbildschirm.md`).
const STARTWERTE: Dictionary = {
	"leiste_h": 72,
	"pille_h": 44,
	"pille_innenrand": 12,
	"bedien_min": 44,
	"rand_ui": 16,
	"luecke": 8,
	"daumen_anteil": 0.3333333333333333,
	"knopf_h": 48,
	"rand_unten": 16,
	"griff_h": 12,
	"titel_h": 44,
	"kopf_min": 68,
	"karte_rest": 200,
	"sheet_min": 240,
	"einsatz_h": 160,
	"zieh_zu_max": 96,
	"zieh_zu_anteil": 0.3,
	"zug_ab": 8,
	"eintrag_h": 48,
	"rueckfahrt_ms": 150,
	"griff_b": 36,
	"griff_dicke": 5,
	"sheet_radius": 12,
	"pille_radius": 22,
	"pille_kante": 2,
	"pille_schrift": 13,
	"leiste_kante": 1,
	"farben": {"sheet_grund": "#184C58", "griff": "#C8C0B0", "leiste_grund": "#082C38", "leiste_kante": "#184C58",
			"pille_voll": "#ECE4D4", "pille_voll_schrift": "#0C3440", "pille_umriss": "#C8C0B0",
			"pille_umriss_schrift": "#ECE4D4", "pille_druck": "#C8C0B0"},
}

## Karte `rand_oben` und `rand_oben_band` (Karte und Netzdarstellung; GDD `sheet_oben`, `kf_oben`): Fixture-Eingabe,
## kein Wert dieser Klasse.
const RAND_OBEN: float = 24.0
const RAND_OBEN_BAND: float = 44.0


## Startwerte als JSON-Text, mit [param abweichungen] überschrieben.
static func text(abweichungen: Dictionary = {}) -> String:
	var d: Dictionary = STARTWERTE.duplicate()
	d.merge(abweichungen, true)
	return JSON.stringify(d)


## [OberflaecheMasse] auf Startwert, mit [param abweichungen] überschrieben.
static func masse(abweichungen: Dictionary = {}) -> OberflaecheMasse:
	return OberflaecheMasse.aus_text(text(abweichungen))


## `kf_oben` des Bilds [param bild]: `safe_o + rand_oben`, mit stehendem Hinweisband `safe_o + rand_oben_band`.
static func kf_oben(bild: Dictionary, mit_band: bool = false) -> float:
	return float(bild["safe_o"]) + (RAND_OBEN_BAND if mit_band else RAND_OBEN)
