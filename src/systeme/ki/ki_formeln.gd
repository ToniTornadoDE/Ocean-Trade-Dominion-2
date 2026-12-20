## Formeln der KI-Reederei (Story ki/006, GDD Formulas „Reserve“). Nur Ganzzahlen, reine Funktionen.
class_name KiFormeln
extends RefCounted


## `ki_reserve = ki_reserve_tage · Σ_c n_c · betriebskosten_tag_c` mit der Flotte vor dem Kauf.
## [param flotte] bildet die Klassenkennung auf die Zahl eigener Schiffe ab, [param betriebskosten_tag] die Klassenkennung
## auf die Betriebskosten je Tag (Weltdaten). Eine Klasse ohne Eintrag kostet 0.
static func ki_reserve(reserve_tage: int, flotte: Dictionary, betriebskosten_tag: Dictionary) -> int:
	var summe: int = 0
	for klasse: int in flotte:
		summe += (flotte[klasse] as int) * (betriebskosten_tag.get(klasse, 0) as int)
	return reserve_tage * summe
