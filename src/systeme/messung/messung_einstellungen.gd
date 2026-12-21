## Klasse-B-Werte der Test-Messung (GDD `test-messung.md` Regel 2, Tuning Knobs; ADR-0004 §1). Sie stehen außerhalb der
## Regeldaten-Version: Umschalten ändert weder Version noch Zwischenstände.
class_name MessungEinstellungen
extends RefCounted

## true: Die Messung schreibt (Zustand Läuft oder Voll); false: Zustand Aus.
var aktiv: bool = true
## Länge einer Runde in Tagen; wirkt nur in der Auswertung und in `LWME`.
var test_tage: int = 14

var _grenzen: MessungGrenzen = null


## Neue Einstellungen.
func _init(aktiv_: bool, grenzen_: MessungGrenzen, test_tage_: int) -> void:
	aktiv = aktiv_
	_grenzen = grenzen_
	test_tage = test_tage_


## Aus den geprüften Werten der Gruppe `messung` des Laders (Ganzzahlen; `messung_aktiv` 0 oder 1).
static func aus_werten(werte: Dictionary) -> MessungEinstellungen:
	var g: MessungGrenzen = MessungGrenzen.new(werte[&"besuche_max"], werte[&"eingriffe_max"], werte[&"builds_max"],
			werte[&"weltwechsel_max"])
	return MessungEinstellungen.new((werte[&"messung_aktiv"] as int) == 1, g, werte[&"test_tage"])


## Die Höchstzahlen der Listen.
func grenzen() -> MessungGrenzen:
	return _grenzen
