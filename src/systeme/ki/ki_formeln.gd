## Formeln der KI-Reederei (Story ki/006 bis ki/009, GDD Formulas „Reserve“, „Fehlbestand und Soll“, „Schiffsklasse“, „Offene Ladung“, „Kreditlücke“).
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


## `kredit_luecke = preis_k + ki_reserve − kasse` (S8): was zum Kauf an Kasse fehlt. [param bedarf] ist `preis_k + ki_reserve`.
static func kredit_luecke(bedarf: int, kasse: int) -> int:
	return bedarf - kasse


## `frei_rahmen = max(0, kreditrahmen − schuld)` (S8): der noch offene Teil des Kreditrahmens.
static func frei_rahmen(kreditrahmen: int, schuld: int) -> int:
	return maxi(0, kreditrahmen - schuld)


## S8 greift bei `kasse ≥ 0` und `0 < kredit_luecke ≤ frei_rahmen`; Teilkredite gibt es nicht.
static func kredit_greift(kasse: int, luecke: int, frei_rahmen_: int) -> bool:
	return kasse >= 0 and luecke > 0 and luecke <= frei_rahmen_


## `ki_last_teu(L) = rund_div(kapazitaet_bezug(L) · ki_last_pm, 1000)` (S5): Schwelle wartender TEU je Richtung für einen
## dichteren Takt. [param kapazitaet_bezug] ist die Kapazität der Bezugsklasse der Linie.
static func ki_last_teu(kapazitaet_bezug: int, last_pm: int) -> int:
	return Festkomma.rund_div(kapazitaet_bezug * last_pm, 1000, Fehlerzaehler.new())


## Ruhezeit (GDD „Ruhezeit der Grundsätze“): wahr, wenn seit der letzten Änderung mindestens [param ruhe_s] Sekunden vergangen sind.
static func ruhe_vorbei(zeit: int, seit: int, ruhe_s: int) -> bool:
	return zeit - seit >= ruhe_s
