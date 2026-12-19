## Fixture „zweites Schiff“ der Prognose (GDD prognose.md AC-16): Folgen des Kandidaten für Mehr-Erlös und
## Mehr-Betrieb an den fünf Messpunkten von `P0` (illustrativ, aus der GDD).
extends RefCounted

const WA_DOUBLE: GDScript = preload("res://tests/fixtures/prognose/prognose_wa_double.gd")

const MEHR_ERLOES: Array[int] = [0, 100_000, 500_000, 1_300_000, 2_800_000]
const MEHR_BETRIEB: Array[int] = [33_333, 133_333, 400_000, 800_000, 1_600_000]


## Der Fork des Kandidaten: `basis` plus Mehr-Erlös und Mehr-Betrieb an `start_s + messpunkte_s[i]`.
static func fork_double(basis: PrognoseWertQuelle, start_s: int, messpunkte_s: Array[int]) -> PrognoseWertQuelle:
	var erloes: Dictionary = {start_s: basis.wert_kumuliert(PrognoseWertQuelle.ART_ERLOES, start_s)}
	var ergebnis: Dictionary = {start_s: basis.wert_kumuliert(PrognoseWertQuelle.ART_BETRIEBSERGEBNIS, start_s)}
	for i: int in messpunkte_s.size():
		var t: int = start_s + messpunkte_s[i]
		erloes[t] = basis.wert_kumuliert(PrognoseWertQuelle.ART_ERLOES, t) + MEHR_ERLOES[i]
		ergebnis[t] = basis.wert_kumuliert(PrognoseWertQuelle.ART_BETRIEBSERGEBNIS, t) + MEHR_ERLOES[i] - MEHR_BETRIEB[i]
	return WA_DOUBLE.skript({PrognoseWertQuelle.ART_ERLOES: erloes, PrognoseWertQuelle.ART_BETRIEBSERGEBNIS: ergebnis})
