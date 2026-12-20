## Fake der Quellen von Teil 2 (einstieg/009): alle Antworten setzt der Test; die Zeit ist ein Zähler.
class_name FakeTeil2Quellen
extends Teil2Quellen

var ruhe: bool = true
var lauf: bool = false
var nachweis: bool = false
var live: bool = true
var bearbeitet: Array[bool] = []
var annehmbar: Array[bool] = []
var reduziert: bool = false
var zeit_ms: int = 0


## Setzt die Liste: je Eintrag bearbeitet und annehmbar.
func liste(p_bearbeitet: Array[bool], p_annehmbar: Array[bool]) -> void:
	bearbeitet = p_bearbeitet
	annehmbar = p_annehmbar


func entscheidung_in_ruhe() -> bool:
	return ruhe


func lauf_aktiv() -> bool:
	return lauf


func nachweis_bereit() -> bool:
	return nachweis


func kern_ist_live() -> bool:
	return live


func brennpunkte_anzahl() -> int:
	return bearbeitet.size()


func ist_bearbeitet(index: int) -> bool:
	return bearbeitet[index]


func hat_annehmbare_massnahme(index: int) -> bool:
	return annehmbar[index]


func bewegung_reduziert() -> bool:
	return reduziert


func jetzt_ms() -> int:
	return zeit_ms
