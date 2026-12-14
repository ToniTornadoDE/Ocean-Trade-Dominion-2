## Test-Seams von Ereignisse (klein) (Ereignisse Story 003, GDD "Testvoraussetzungen", ADR-0008 §6, ADR-0005 §1).
##
## Jeder Eingriff wirkt nur, wenn [member KernEinstellungen.testbau] gesetzt ist. Im Spielerbetrieb liefert jeder
## Setzer `false` und ändert nichts; die Lesezugriffe bleiben bei den Vorgabewerten. Das Objekt hält die Vorgaben
## des Tests; die Module von Story 006 bis 008 lesen sie, sobald sie den Zustand besitzen.
##
## Der Schalter "ereignis_planen aus" gilt nur in einem Test-Fork: Im Hauptverlauf ist [method planen_aus_wirksam]
## immer `false` (GDD AC-26c braucht den Schalter nur im zweiten Fork).
class_name EreignisseSeams
extends RefCounted

var _einstellungen: KernEinstellungen
var _k: int = 0
var _naechste_planung: int = 0
var _liste: Array[Dictionary] = []
var _f: int = 0
var _planen_aus: bool = false


## [param einstellungen] wird nur gelesen; ohne `testbau` bleibt jeder Setzer wirkungslos.
func _init(einstellungen: KernEinstellungen) -> void:
	_einstellungen = einstellungen


## Ob die Seams wirken (Testbau).
func aktiv() -> bool:
	return _einstellungen != null and _einstellungen.testbau


## Setzt Planungszähler [param k], Zeit der nächsten Planung, die Liste der Ereignisse (je Eintrag ein Dictionary) und
## den Fehlerzähler [param f]. Liefert `false` und ändert nichts ohne Testbau.
func ereignisse_setzen(k: int, naechste_planung: int, liste: Array[Dictionary], f: int) -> bool:
	if not aktiv():
		return false
	_k = k
	_naechste_planung = naechste_planung
	_liste = liste.duplicate(true)
	_f = f
	return true


## Planungszähler k.
func k() -> int:
	return _k


## Zeit der nächsten Planung in Sekunden.
func naechste_planung() -> int:
	return _naechste_planung


## Fehlerzähler F.
func f() -> int:
	return _f


## Kopie der gesetzten Ereignisliste.
func liste() -> Array[Dictionary]:
	return _liste.duplicate(true)


## Die eigenen Einträge im Terminkalender: alle Ereignisse in [param schlange], deren Art eine der drei
## Ereignisarten von Ereignisse ist, in Ordnung des Kalenders.
func eigene_eintraege(schlange: EreignisWarteschlange) -> Array[Ereignis]:
	var treffer: Array[Ereignis] = []
	for e: Ereignis in schlange.eintraege_kopieren():
		if e.art == Ereignisse.EREIGNIS_PLANEN or e.art == Ereignisse.EREIGNIS_BEGINN or e.art == Ereignisse.EREIGNIS_ENDE:
			treffer.append(e)
	return treffer


## Schaltet "ereignis_planen aus" ein oder aus. Ohne Testbau wirkungslos (`false`).
func planen_aus_setzen(aus: bool) -> bool:
	if not aktiv():
		return false
	_planen_aus = aus
	return true


## Ob die Planung entfällt: nur mit Testbau, gesetztem Schalter und in einem Fork ([param im_fork]).
func planen_aus_wirksam(im_fork: bool) -> bool:
	return aktiv() and _planen_aus and im_fork
