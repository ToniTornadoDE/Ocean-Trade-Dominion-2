## Bewegungstakt der Karte (Karte Regel 16, Formel `bildrate`; ADR-0007 §5; Story karte/009).
##
## `bildrate_ruhe = welle_fps`, wenn ein eigener fahrender Rumpf im Bild ist und keine reduzierte Bewegung gilt; sonst
## `rumpf_fps`, wenn irgendein fahrender Rumpf im Bild ist; sonst 0. Gerechnet wird in Milli-Bildern je Sekunde (Ganzzahl,
## ADR-0004 §2), der Abstand zweier Bilder ist `1 000 000 / rate_milli` ms. Der Takt zählt mit dem `delta` des Bildes, nie mit
## der Wanduhr. Während Übergang oder Ziehen gilt die Bildrate des Geräts; das entscheidet die Karte, nicht der Takt.
class_name KarteTakt
extends RefCounted

var _seit_ms: float = 0.0


## `bildrate_ruhe` in Milli-Bildern je Sekunde.
static func bildrate_milli(eigener_faehrt: bool, fremder_faehrt: bool, reduziert: bool, w: KarteWerte) -> int:
	if eigener_faehrt and not reduziert:
		return int(w.welle_fps) * 1000
	if eigener_faehrt or fremder_faehrt:
		return int(w.rumpf_fps_milli)
	return 0


## `bildrate_ruhe` in Bildern je Sekunde (Formel `bildrate`).
static func bildrate(eigener_faehrt: bool, fremder_faehrt: bool, reduziert: bool, w: KarteWerte) -> float:
	return float(bildrate_milli(eigener_faehrt, fremder_faehrt, reduziert, w)) / 1000.0


## Abstand zweier Bilder in ms bei [param rate_milli]; 0 bei Rate 0 (kein Takt).
static func abstand_ms(rate_milli: int) -> int:
	return 1000000 / rate_milli if rate_milli > 0 else 0


## Zählt [param delta_ms] weiter. `true`, wenn bei [param rate_milli] ein Bild fällig ist (der Zähler beginnt dann neu).
## Rate 0 setzt den Zähler zurück.
func faellig(delta_ms: float, rate_milli: int) -> bool:
	var abstand: int = abstand_ms(rate_milli)
	if abstand <= 0:
		_seit_ms = 0.0
		return false
	_seit_ms += delta_ms
	if _seit_ms >= float(abstand):
		_seit_ms = fmod(_seit_ms, float(abstand))
		return true
	return false


## `true`, wenn nach einem weiteren Bild von [param delta_ms] ein Bild fällig wäre (Ankündigung im Bild davor).
func bald(delta_ms: float, rate_milli: int) -> bool:
	var abstand: int = abstand_ms(rate_milli)
	return abstand > 0 and _seit_ms + delta_ms >= float(abstand)


## Setzt den Zähler zurück (nach einem Bild aus anderem Grund).
func zuruecksetzen() -> void:
	_seit_ms = 0.0
