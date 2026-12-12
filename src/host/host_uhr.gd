## Wanduhr des Hosts (ADR-0003 §3; implementiert UhrPort aus ADR-0001).
##
## Liefert ganze Sekunden seit der Unix-Epoche (UTC), abgerundet. Dieselbe Instanz geht
## an Kern und Spielstand; in Tests ersetzt eine Fake-Uhr sie. Plausibilitätsprüfung und
## Rückfrage bei Zeitsprüngen bleiben im Kern: HostUhr reicht jeden Wert der Quelle durch.
## Zeitzonen-Versatz gehört nicht hierher (Host-Story 005).
class_name HostUhr
extends UhrPort

## Zeitquelle: Callable ohne Argumente, liefert Sekunden als float (mit Nachkommastellen).
var _quelle: Callable


## [param quelle] ersetzt die Systemzeit (Tests). Ungültig oder weggelassen: Systemzeit.
func _init(quelle: Callable = Callable()) -> void:
	_quelle = quelle if quelle.is_valid() else _systemzeit


## Liefert die Wanduhrzeit in ganzen Sekunden seit der Unix-Epoche (UTC), abgerundet.
## Ein Rücksprung der Quelle wird unverändert weitergegeben.
func jetzt_s() -> int:
	var sekunden: float = _quelle.call()
	return int(floor(sekunden))


## Standardquelle und einzige Stelle mit Time.get_unix_time_from_system().
func _systemzeit() -> float:
	return Time.get_unix_time_from_system()
