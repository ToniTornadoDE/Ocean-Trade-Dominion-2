## Vollständiger Verlauf für Fracht-Integrationstests: Fracht, Lauf und der Host-Ersatz, der
## `geplante_ereignisse()` nach jedem Ereignis einreiht. Nicht jeder Test nutzt jedes Feld.
class_name FrachtVerlauf
extends RefCounted

## Phase der Ereignisse `nachfrage_wandel`.
const PHASE_WANDEL: int = 5
## Phase der Ereignisse `fracht_entsteht`.
const PHASE_ENTSTEHT: int = 10

var fracht: Fracht
var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
var lauf: EreignisLauf
var spielzeit: Spielzeit
var fehler: Fehlerzaehler = Fehlerzaehler.new()
var stub: ZwStub = ZwStub.new()
var geplant: Dictionary = {}
## Falsch, sobald ein Einreihen abgelehnt wurde.
var einreihen_ok: bool = true


## Reiht alle noch nicht gemeldeten geplanten Ereignisse der Fracht in den Lauf ein.
func einreihen() -> void:
	for e: Ereignis in fracht.geplante_ereignisse():
		var schluessel: String = "%s/%d/%d" % [e.art, e.quelle, e.zeit]
		if geplant.has(schluessel):
			continue
		geplant[schluessel] = true
		var phase: int = PHASE_WANDEL if e.art == Fracht.EREIGNIS_NACHFRAGE_WANDEL else PHASE_ENTSTEHT
		einreihen_ok = lauf.ereignis_planen(e, phase) and einreihen_ok
