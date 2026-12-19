## Klasse-B-Werte der Reederei-Identität (Story 003; GDD Formel `name_live`, ADR-0004 Abschnitt 1): `name_max`, die
## Höchstlänge des Namens in Unicode-Codepunkten. Der Wert betrifft nur die Annahme am Gründungsblatt, nie Zustand
## oder Prüfsumme. Der Lader prüft ihn mit den übrigen Klasse-B-Werten (Bereich in `WeltSchema.IDENTITAET_STELLSCHRAUBEN`)
## und baut das Objekt aus den geltenden Werten. Unveränderlich nach dem Bau.
class_name IdentitaetStellschrauben
extends RefCounted

## Höchstlänge des Namens in Zeichen (16 bis 32, Start 24).
var name_max: int:
	get:
		return _name_max

var _name_max: int = 0


func _init(name_max_: int) -> void:
	_name_max = name_max_
