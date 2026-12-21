## `NW-Double` der Tests zur Test-Messung: baut eine [NachweisLesesicht] aus Hand-Werten, ohne Nachweis und Kern.
class_name NwDouble
extends RefCounted

var _sicht: NachweisLesesicht = NachweisLesesicht.new()


## Neues Fenster mit Beginn [param beginn_s] im Zustand [param zustand]; die Ergebnisse liegen frei.
func fenster(beginn_s: int, zustand: int = NachweisZustand.Wert.BEREIT) -> NachweisLesesicht.FensterSicht:
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.beginn_s = beginn_s
	f.zustand = zustand
	f.ergebnisse_da = zustand >= NachweisZustand.Wert.BEREIT and zustand != NachweisZustand.Wert.VERWORFEN
	_sicht.fenster.append(f)
	return f


## Bewerteter Eingriff mit Prognose.
static func bewertet(f: NachweisLesesicht.FensterSicht, id: int, art: StringName, sp: int, se: int, vergleich: int,
		abstand: int) -> void:
	var z: NachweisLesesicht.Zeile = _zeile(f, id, art)
	z.ermittelt = true
	z.sp = sp
	z.se = se
	z.vergleich = vergleich
	z.abstand = abstand
	z.abstand_da = true
	z.fuer_trefferquote = true


## Ermittelter Eingriff ohne Prognose (`vergleich` 9).
static func ohne_prognose(f: NachweisLesesicht.FensterSicht, id: int, art: StringName) -> void:
	var z: NachweisLesesicht.Zeile = _zeile(f, id, art)
	z.ermittelt = true
	z.se = 1
	z.vergleich = 9


## Eingriff „nicht ermittelt“.
static func nicht_ermittelt(f: NachweisLesesicht.FensterSicht, id: int, art: StringName) -> void:
	var z: NachweisLesesicht.Zeile = _zeile(f, id, art)
	z.ermittelt = false
	z.grund = &"zu_viele"


## Zeile „Rest“ am Ende des Fensters.
static func rest(f: NachweisLesesicht.FensterSicht) -> void:
	var z: NachweisLesesicht.Zeile = _zeile(f, 0, NachweisLesesicht.ART_REST)
	z.ermittelt = true


## Die gebaute Sicht.
func sicht() -> NachweisLesesicht:
	return _sicht


static func _zeile(f: NachweisLesesicht.FensterSicht, id: int, art: StringName) -> NachweisLesesicht.Zeile:
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.eingriff_id = id
	z.art = art
	z.zustand = f.zustand
	f.zeilen.append(z)
	return z
