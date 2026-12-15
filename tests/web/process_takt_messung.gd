## Auswertung der `_process`-Takt-Messung (Host-Story 020, ADR-0003 Pruefungen (1) und (2)). Reine Logik ohne
## Engine-Zugriff: die Szene fuettert [method probe] mit Uhr (ms) und `Engine.get_process_frames()`.
## Eine Probe ist eine volle Sekunde; die erste Probe nach einem Wechsel der Einstellung zaehlt nicht mit.
class_name ProzessTaktMessung
extends RefCounted

## Mindestdauer eines Falls in Sekunden (Story: mindestens 10 s).
const DAUER_S: int = 12
## Ein Fall laeuft im vollen Takt, wenn die Rate mindestens diesen Anteil der Bezugsrate erreicht (in Promille).
const VOLLER_TAKT_PM: int = 900
## Ein Deckel drosselt, wenn die Rate hoechstens deckel * 1,25 betraegt.
const DECKEL_TOLERANZ_PM: int = 1250

## Name des Falls, etwa "low_an_zeichnen_max0".
var name: String = ""
var low_processor_mode: bool = true
var max_fps: int = 0
var zeichnen: bool = true
## Rate je Probe (Aufrufe je Sekunde laut `Engine.get_process_frames()`).
var raten: Array[float] = []
## Bezugsrate je Probe (`requestAnimationFrame` je Sekunde); leer ausserhalb des Webs.
var bezug_raten: Array[float] = []
var _start_ms: int = -1
var _start_frames: int = 0
var _start_bezug: int = 0
var _verworfen: bool = false


func _init(name_: String, low: bool, deckel: int, zeichnen_: bool) -> void:
	name = name_
	low_processor_mode = low
	max_fps = deckel
	zeichnen = zeichnen_


## Meldet den Stand. Liefert true, sobald [constant DAUER_S] Proben vorliegen. `bezug` ist der
## rAF-Zaehler oder -1 ausserhalb des Webs.
func probe(jetzt_ms: int, frames: int, bezug: int) -> bool:
	if _start_ms < 0:
		_start_ms = jetzt_ms
		_start_frames = frames
		_start_bezug = bezug
		return false
	var dauer_ms: int = jetzt_ms - _start_ms
	if dauer_ms < 1000:
		return false
	if _verworfen:
		raten.append(float(frames - _start_frames) * 1000.0 / float(dauer_ms))
		if bezug >= 0:
			bezug_raten.append(float(bezug - _start_bezug) * 1000.0 / float(dauer_ms))
	_verworfen = true
	_start_ms = jetzt_ms
	_start_frames = frames
	_start_bezug = bezug
	return raten.size() >= DAUER_S


## Median einer Zahlenfolge; 0.0 bei leerer Folge.
static func median(werte: Array[float]) -> float:
	if werte.is_empty():
		return 0.0
	var sortiert: Array[float] = werte.duplicate()
	sortiert.sort()
	var n: int = sortiert.size()
	if n % 2 == 1:
		return sortiert[n / 2]
	return (sortiert[n / 2 - 1] + sortiert[n / 2]) / 2.0


## Kleinste und groesste Rate als [min, max]; [0, 0] bei leerer Folge.
static func spanne(werte: Array[float]) -> Array[float]:
	if werte.is_empty():
		return [0.0, 0.0]
	var klein: float = werte[0]
	var gross: float = werte[0]
	for w: float in werte:
		klein = minf(klein, w)
		gross = maxf(gross, w)
	return [klein, gross]


## "voller Takt", wenn die Median-Rate mindestens [constant VOLLER_TAKT_PM] der Bezugsrate erreicht,
## "nicht voller Takt" darunter, "ohne Bezug" bei Bezugsrate 0.
static func urteil_voller_takt(rate: float, bezug: float) -> String:
	if bezug <= 0.0:
		return "ohne Bezug"
	if rate * 1000.0 >= bezug * float(VOLLER_TAKT_PM):
		return "voller Takt"
	return "nicht voller Takt"


## "drosselt", wenn die Rate des Deckel-Falls hoechstens deckel * 1,25 betraegt und unter der Haelfte der Rate
## ohne Deckel liegt; sonst "drosselt nicht". Ein Deckel von 0 ist keiner.
static func urteil_deckel(rate_deckel: float, rate_ohne: float, deckel: int) -> String:
	if deckel <= 0:
		return "kein Deckel"
	if rate_deckel * 1000.0 <= float(deckel) * float(DECKEL_TOLERANZ_PM) and rate_deckel * 2.0 < rate_ohne:
		return "drosselt"
	return "drosselt nicht"


## Die Kennzahlen des Falls fuer Anzeige und Protokoll.
func zusammenfassung() -> Dictionary:
	var s: Array[float] = spanne(raten)
	return {
		"fall": name,
		"low_processor_mode": low_processor_mode,
		"max_fps": max_fps,
		"zeichnen": zeichnen,
		"proben": raten.size(),
		"rate_median": snappedf(median(raten), 0.1),
		"rate_min": snappedf(s[0], 0.1),
		"rate_max": snappedf(s[1], 0.1),
		"bezug_median": snappedf(median(bezug_raten), 0.1),
		"raten": raten.map(func(r: float) -> float: return snappedf(r, 0.1)),
	}


## Der Ablaufplan: erst `max_fps` 0 (ohne und mit Zeichnen), dann Deckel (ohne und mit Zeichnen);
## `low_processor_mode` bleibt in allen Faellen an (ADR-0003: dauerhaft an).
static func plan(deckel: int) -> Array[ProzessTaktMessung]:
	var faelle: Array[ProzessTaktMessung] = []
	faelle.append(ProzessTaktMessung.new("low_an_ohne_zeichnen_max0", true, 0, false))
	faelle.append(ProzessTaktMessung.new("low_an_mit_zeichnen_max0", true, 0, true))
	faelle.append(ProzessTaktMessung.new("low_an_ohne_zeichnen_deckel", true, deckel, false))
	faelle.append(ProzessTaktMessung.new("low_an_mit_zeichnen_deckel", true, deckel, true))
	return faelle
