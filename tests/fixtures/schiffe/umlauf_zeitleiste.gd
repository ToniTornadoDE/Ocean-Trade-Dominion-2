## Zeitleiste des Umlaufs aus GDD AC-23 (Schiffe Story 021): Klasse K an Hafen 1, Linie über die Häfen 1, 2, 3.
## Die Zeiten werden aus den Distanzen `W1` und den Regeldaten `S1` berechnet, nicht als Zahlen eingetippt:
## `reise_s` = Distanz · 150 für K, `liegezeit_s` = 1200 ohne Ladung.
class_name UmlaufZeitleiste
extends RefCounted

## Sekunden je Seemeile für Klasse K (GDD: 150).
const SEKUNDEN_JE_SM: int = 150
## Sekunden je Seemeile für Klasse H (GDD: 100).
const SEKUNDEN_JE_SM_H: int = 100
## Phasen der Sekunde (ADR-0005 §5): Kai frei, Ablegen, Ankunft.
const PHASE_LIEGEZEIT_ENDE: int = 20
const PHASE_ABFAHRT: int = 30
const PHASE_ANKUNFT: int = 40


## Distanz zweier Häfen in sm aus `W1`.
static func distanz(a: int, b: int) -> int:
	for d: Array in SchiffeFixture.W1:
		if (d[0] == a and d[1] == b) or (d[0] == b and d[1] == a):
			return d[2] as int
	return 0


## Fahrzeit zwischen zwei Häfen in Sekunden.
static func reise_s(a: int, b: int, sekunden_je_sm: int = SEKUNDEN_JE_SM) -> int:
	return distanz(a, b) * sekunden_je_sm


## Liegezeit ohne Ladung in Sekunden (zweiter Wert von `S1`).
static func liegezeit_s() -> int:
	return SchiffeFixture.S1[1]


## Zeitpunkte relativ zu T=0 als Dictionary: Schlüssel `ende_1` bis `ende_5` (liegezeit_ende und Abfahrt),
## `ankunft_1` bis `ankunft_4`, `t_ankunft_letzt` (Ankunft Hafen 2 nach der letzten Abfahrt).
static func punkte() -> Dictionary:
	var l: int = liegezeit_s()
	var ende_1: int = l
	var ankunft_1: int = ende_1 + reise_s(1, 2)
	var ende_2: int = ankunft_1 + l
	var ankunft_2: int = ende_2 + reise_s(2, 3)
	var ende_3: int = ankunft_2 + l
	var ankunft_3: int = ende_3 + reise_s(3, 2)
	var ende_4: int = ankunft_3 + l
	var ankunft_4: int = ende_4 + reise_s(2, 1)
	var ende_5: int = ankunft_4 + l
	return {
		"ende_1": ende_1, "ankunft_1": ankunft_1, "ende_2": ende_2, "ankunft_2": ankunft_2,
		"ende_3": ende_3, "ankunft_3": ankunft_3, "ende_4": ende_4, "ankunft_4": ankunft_4,
		"ende_5": ende_5, "t_ankunft_letzt": ende_5 + reise_s(1, 2),
	}
