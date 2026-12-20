## Formeln der KI-Reederei (Story ki/006 bis ki/008, GDD Formulas „Reserve“, „Fehlbestand und Soll“, „Schiffsklasse“, „Offene Ladung“).
## Nur Ganzzahlen, reine Funktionen.
class_name KiFormeln
extends RefCounted

## Kennungen der beiden Schiffsklassen in den Weltdaten (Küstenfrachter K, Hochseefrachter H).
const KLASSE_KUESTENFRACHTER: int = 1
const KLASSE_HOCHSEEFRACHTER: int = 2


## `fehlbestand(L) = max(0, schiffe_bedarf(L) − schiffe_zugeteilt(L))`: nie negativ.
static func fehlbestand(schiffe_bedarf: int, schiffe_zugeteilt: int) -> int:
	return maxi(0, schiffe_bedarf - schiffe_zugeteilt)


## `ki_soll(L) = schiffe_zugeteilt(L) + min(frei, fehlbestand(L))`: das Soll von `schiffszahl_setzen` in S1.
static func ki_soll(schiffe_zugeteilt: int, frei: int, fehlbestand_: int) -> int:
	return schiffe_zugeteilt + mini(frei, fehlbestand_)


## `ki_klasse(L)`: Hochseefrachter, wenn `laenge_sm` mindestens `ki_hochsee_sm` beträgt, sonst Küstenfrachter.
static func ki_klasse(laenge_sm: int, ki_hochsee_sm: int) -> int:
	return KLASSE_HOCHSEEFRACHTER if laenge_sm >= ki_hochsee_sm else KLASSE_KUESTENFRACHTER


## `ki_reserve = ki_reserve_tage · Σ_c n_c · betriebskosten_tag_c` mit der Flotte vor dem Kauf.
## [param flotte] bildet die Klassenkennung auf die Zahl eigener Schiffe ab, [param betriebskosten_tag] die Klassenkennung
## auf die Betriebskosten je Tag (Weltdaten). Eine Klasse ohne Eintrag kostet 0.
static func ki_reserve(reserve_tage: int, flotte: Dictionary, betriebskosten_tag: Dictionary) -> int:
	var summe: int = 0
	for klasse: int in flotte:
		summe += (flotte[klasse] as int) * (betriebskosten_tag.get(klasse, 0) as int)
	return reserve_tage * summe


## `offen(z) = welt_wartend(z, hub) + welt_wartend(hub, z)`: unabgeholte Welt-Ladung des Hafenpaars (S6). [param zum_hub]
## wartet an z mit Ziel Hub, [param vom_hub] am Hub mit Ziel z. Ein Ziel kommt infrage, wenn `offen(z)` mindestens
## `ki_schwelle_teu` beträgt.
static func offen(zum_hub: int, vom_hub: int) -> int:
	return zum_hub + vom_hub
