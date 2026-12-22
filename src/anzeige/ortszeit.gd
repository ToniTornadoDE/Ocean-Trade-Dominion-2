## Ortszeit des Geräts für die Anzeige (zeitraffer/019; GDD `zeitraffer-rueckkehr-logbuch.md` UI Requirements): die
## einzige Stelle, die Weltzeit in Ortszeit umrechnet. Kern, Spielstand und Stichtage bleiben bei Weltzeit (UTC).
##
## Der Versatz kommt vom Host (`HostEingaenge.zeitzone_versatz_s`, ADR-0003 §3). Er gilt für alle gezeigten Zeiten,
## auch für ältere: Nach einer Zeitumstellung stehen Einträge von davor eine Stunde verschoben.
class_name Ortszeit
extends RefCounted

## Aktueller Versatz gegen UTC in s, Osten positiv.
var versatz_s: int = 0
var _quelle: Callable = Callable()


## [param quelle] ist `func() -> int` (Versatz in s); ohne sie gilt Weltzeit.
func _init(quelle: Callable = Callable()) -> void:
	_quelle = quelle
	auffrischen()


## Liest den Versatz neu (Beginn eines Besuchs: Reise oder Zeitumstellung seit dem letzten).
func auffrischen() -> void:
	versatz_s = int(_quelle.call()) if _quelle.is_valid() else 0


## Weltzeit [param t_s] (s) als Sekunden der Ortszeit; nur zum Anzeigen, nie zum Rechnen im Kern.
func lokal(t_s: int) -> int:
	return t_s + versatz_s
