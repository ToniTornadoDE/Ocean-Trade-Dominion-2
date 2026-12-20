## Lebenslauf eines Fensters im Nachweis (Story nachweis/008, ADR-0006 §3, GDD Regel 1 mit Kern Regel 17): hält die
## Messwerte am Zwischenstand, das festgeschriebene `fenster_max_s`, das Ende und den gesicherten Hauptwert. Reiner Wertträger
## mit der Regel „ein gesicherter Hauptwert wird nie überschrieben“. Er hält nur [Messwerte] (Zahlen), nie eine Lesesicht.
class_name NachweisFenster
extends RefCounted

## Rückgabe von [method grenze_s], wenn das Fenster kein Ende kennt.
const KEINE_GRENZE: int = -1

## Spielzeit des Zwischenstands.
var t_z: int = 0
## Log-Index des ersten Eingriffs, dessen Annahme das Fenster öffnet (Index des Zwischenstands).
var log_index: int = -1
## Beim Anlegen des Zwischenstands festgeschriebenes `fenster_max_s`; -1 ohne bekannte Quelle.
var max_s: int = -1
## Messwerte am Zwischenstand (gelten für alle Verläufe des Fensters).
var zwischen: Messwerte = null
## Gesicherter Hauptwert am Fensterende; null, solange er nicht gesichert ist.
var haupt: Messwerte = null
## Festes Ende (Zielzeit, Form (b) oder gesichert); -1, solange keines feststeht.
var ende_s: int = -1


## Legt das Fenster an; [param p_zwischen] sind die am Zwischenstand gelesenen Werte.
func _init(p_t_z: int, p_log_index: int, p_max_s: int, p_zwischen: Messwerte) -> void:
	t_z = p_t_z
	log_index = p_log_index
	max_s = p_max_s
	zwischen = p_zwischen


## Wahr, wenn ein festes Ende feststeht (aus Zielzeit oder Form (b)); `t_z + max_s` gilt nicht als fest.
func ende_fest() -> bool:
	return ende_s >= 0


## Wahr, wenn der Hauptwert gesichert ist.
func ist_gesichert() -> bool:
	return haupt != null


## Spielzeit, an der das Fenster endet: das feste Ende, sonst `t_z + max_s`; [constant KEINE_GRENZE] ohne beides.
func grenze_s() -> int:
	if ende_fest():
		return ende_s
	if max_s >= 0:
		return t_z + max_s
	return KEINE_GRENZE


## Setzt das feste Ende, wenn noch keines feststeht und das Fenster nicht gesichert ist. Liefert wahr bei Wirkung.
func ende_setzen(t_ende: int) -> bool:
	if ende_fest() or ist_gesichert():
		return false
	ende_s = t_ende
	return true


## Sichert den Hauptwert genau einmal; liefert wahr bei Wirkung, falsch, wenn er schon gesichert war. Das Ende wird immer
## die Messsekunde: Hauptwert-Sekunde und Fensterende fallen nie auseinander (auch nicht bei Form (b) vor einer Zielzeit).
func sichern(werte: Messwerte) -> bool:
	if ist_gesichert():
		return false
	haupt = werte
	ende_s = werte.t_s
	return true
