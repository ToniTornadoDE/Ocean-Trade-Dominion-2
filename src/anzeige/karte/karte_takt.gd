## Bewegungstakt der Karte (Karte Regel 16, Formel `bildrate`; ADR-0007 §5; Stories karte/009, 029).
##
## `bildrate_ruhe = max(rate_rumpf, rate_zier)`. `rate_zier = zier_fps`, solange sich Belebung im Bild bewegt (Regel 17, Story
## 029). `rate_rumpf = welle_fps`, wenn ein eigener fahrender Rumpf im Bild ist und keine reduzierte Bewegung gilt; sonst
## `rumpf_fps`, wenn irgendein fahrender Rumpf im Bild ist; sonst 0. Gerechnet wird in Milli-Bildern je Sekunde (Ganzzahl,
## ADR-0004 §2), der Abstand zweier Bilder ist `1 000 000 / rate_milli` ms. Der Takt zählt mit dem `delta` des Bildes, nie mit
## der Wanduhr. Während Übergang oder Ziehen gilt die Bildrate des Geräts; das entscheidet die Karte, nicht der Takt.
class_name KarteTakt
extends RefCounted

## Bits von [method gemeinsam]: Das Bild ist für die Rümpfe fällig, für die Belebung fällig.
const RUMPF: int = 1
const ZIER: int = 2

var _seit_ms: float = 0.0
# Zeit des langsameren Takts seit seinem letzten Bild.
var _langsam_ms: float = 0.0


## `bildrate_ruhe` in Milli-Bildern je Sekunde: die höhere von [method rumpf_milli] und `zier_fps`, falls sich Belebung im
## Bild bewegt ([param belebt]).
static func bildrate_milli(eigener_faehrt: bool, fremder_faehrt: bool, reduziert: bool, w: KarteWerte,
		belebt: bool = false) -> int:
	return maxi(rumpf_milli(eigener_faehrt, fremder_faehrt, reduziert, w), zier_milli(belebt, w))


## `rate_zier` in Milli-Bildern je Sekunde.
static func zier_milli(belebt: bool, w: KarteWerte) -> int:
	return int(w.zier_fps) * 1000 if belebt else 0


## `rate_rumpf` in Milli-Bildern je Sekunde.
static func rumpf_milli(eigener_faehrt: bool, fremder_faehrt: bool, reduziert: bool, w: KarteWerte) -> int:
	if eigener_faehrt and not reduziert:
		return int(w.welle_fps) * 1000
	if eigener_faehrt or fremder_faehrt:
		return int(w.rumpf_fps_milli)
	return 0


## `bildrate_ruhe` in Bildern je Sekunde (Formel `bildrate`).
static func bildrate(eigener_faehrt: bool, fremder_faehrt: bool, reduziert: bool, w: KarteWerte,
		belebt: bool = false) -> float:
	return float(bildrate_milli(eigener_faehrt, fremder_faehrt, reduziert, w, belebt)) / 1000.0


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


## Zählt [param delta_ms] für beide Raten weiter und liefert die Bits [constant RUMPF] und [constant ZIER], für die ein Bild
## fällig ist. Bilder gibt es nur im Takt der höheren Rate; der langsamere nimmt das Bild, das seinem Abstand am nächsten
## liegt. So addieren sich die Raten nie, auch wenn ein Takt später beginnt.
func gemeinsam(delta_ms: float, rate_rumpf: int, rate_zier: int) -> int:
	var schnell: int = maxi(rate_rumpf, rate_zier)
	var langsam: int = mini(rate_rumpf, rate_zier)
	_langsam_ms = _langsam_ms + delta_ms if langsam > 0 else 0.0
	if not faellig(delta_ms, schnell):
		return 0
	if rate_rumpf == rate_zier:
		_langsam_ms = 0.0
		return RUMPF | ZIER
	var aus: int = RUMPF if rate_rumpf == schnell else ZIER
	var halb: float = float(abstand_ms(schnell)) * 0.5
	if langsam > 0 and _langsam_ms + halb >= float(abstand_ms(langsam)):
		_langsam_ms = clampf(_langsam_ms - float(abstand_ms(langsam)), -halb, halb)
		aus = RUMPF | ZIER
	return aus


## `true`, wenn nach einem weiteren Bild von [param delta_ms] ein Bild fällig wäre (Ankündigung im Bild davor).
func bald(delta_ms: float, rate_milli: int) -> bool:
	var abstand: int = abstand_ms(rate_milli)
	return abstand > 0 and _seit_ms + delta_ms >= float(abstand)


## Setzt den Zähler zurück (nach einem Bild aus anderem Grund).
func zuruecksetzen() -> void:
	_seit_ms = 0.0
	_langsam_ms = 0.0
