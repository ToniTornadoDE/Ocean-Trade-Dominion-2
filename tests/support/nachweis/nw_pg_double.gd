## `PG-Double` des Nachweises (Story nachweis/002): bildet nur den Lesezugriff des Nachweises auf die Prognose-Ablage
## nach (ADR-0005 §7, Zeile Nachweis; Schlüssel `prognose` in `verwaltung`). Je Eingriffs-ID liefert es `delta` und
## `erl(Basis)` je erreichtem Messpunkt; ein Eintrag lässt sich entfernen. Der echte Laufzeitweg ist offen (Story
## nachweis/012); das Double legt ihn nicht fest und ist deshalb keine Lesesicht. Per `preload` laden; kein `class_name`.
extends RefCounted

# Eingriffs-ID -> {"delta": int, "erl_basis": Dictionary (Messpunkt -> erl(Basis))}.
var _eintraege: Dictionary = {}


## Legt den Eintrag der Eingriffs-ID an oder ersetzt ihn. [param erl_basis] bildet erreichte Messpunkte (Sekunden) auf
## `erl(Basis)` ab; nicht erreichte Messpunkte fehlen.
func eintrag_setzen(eingriffs_id: int, delta_: int, erl_basis_: Dictionary[int, int]) -> void:
	_eintraege[eingriffs_id] = {"delta": delta_, "erl_basis": erl_basis_.duplicate()}


## Entfernt den Eintrag; ohne Eintrag ohne Wirkung.
func eintrag_entfernen(eingriffs_id: int) -> void:
	_eintraege.erase(eingriffs_id)


## Ob die Ablage einen Eintrag für die Eingriffs-ID hält.
func hat(eingriffs_id: int) -> bool:
	return _eintraege.has(eingriffs_id)


## `delta` des Eintrags; 0 ohne Eintrag (prüfe vorher [method hat]).
func delta(eingriffs_id: int) -> int:
	return (_eintraege.get(eingriffs_id, {}) as Dictionary).get("delta", 0)


## Erreichte Messpunkte des Eintrags, aufsteigend; leer ohne Eintrag.
func messpunkte(eingriffs_id: int) -> Array[int]:
	var m: Array[int] = []
	var je: Dictionary = (_eintraege.get(eingriffs_id, {}) as Dictionary).get("erl_basis", {})
	for k: int in je.keys():
		m.append(k)
	m.sort()
	return m


## Ob der Messpunkt für die Eingriffs-ID erreicht ist.
func hat_messpunkt(eingriffs_id: int, messpunkt_s: int) -> bool:
	return messpunkte(eingriffs_id).has(messpunkt_s)


## `erl(Basis)` am Messpunkt; 0, wenn der Messpunkt nicht erreicht ist (prüfe vorher [method hat_messpunkt]).
func erl_basis(eingriffs_id: int, messpunkt_s: int) -> int:
	var je: Dictionary = (_eintraege.get(eingriffs_id, {}) as Dictionary).get("erl_basis", {})
	return je.get(messpunkt_s, 0)
