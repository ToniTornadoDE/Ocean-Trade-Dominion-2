## Messszene der `_process`-Aufrufe je Sekunde (Host-Story 020; nur im Preset `testbau`, Aufruf `?szene=takt`).
## Vier Faelle zu je 12 s mit `low_processor_mode=true`: ohne und mit Zeichnen, je mit `Engine.max_fps` 0 und mit
## Deckel 10. Gezaehlt wird `Engine.get_process_frames()` je Sekunde; Bezug ist ein `requestAnimationFrame`-Zaehler.
## Die Anzeige liefert die Werte am iPhone ohne Konsole; das Ergebnis geht per POST an `/protokoll`.
extends Control

const DECKEL: int = 10
const PRAEFIX: String = "takt"

var _plan: Array[ProzessTaktMessung] = []
var _index: int = -1
var _aktuell: ProzessTaktMessung = null
var _zeichner: ColorRect = null
var _fertig: bool = false
var _umgebung: String = "headless"
var _alt_max: int = 0

@onready var _anzeige: Label = %Anzeige


func _ready() -> void:
	OS.low_processor_usage_mode = true
	_alt_max = Engine.max_fps
	_zeichner = ColorRect.new()
	_zeichner.custom_minimum_size = Vector2(40, 40)
	_zeichner.position = Vector2(8, 8)
	_zeichner.size = Vector2(40, 40)
	add_child(_zeichner)
	_zeichner.visible = false
	if OS.has_feature("web"):
		_umgebung = GeraeteBericht.umgebung_aus_user_agent(str(JavaScriptBridge.eval("navigator.userAgent", true)))
		JavaScriptBridge.eval("window.__rafZaehler=0; (function f(){window.__rafZaehler++; requestAnimationFrame(f)})()", true)
	_plan = ProzessTaktMessung.plan(DECKEL)
	_naechster_fall()


func _process(_delta: float) -> void:
	if _fertig or _aktuell == null:
		return
	if _aktuell.zeichnen:
		_zeichner.color = Color(randf(), randf(), randf())
	var bezug: int = -1
	if OS.has_feature("web"):
		bezug = int(JavaScriptBridge.eval("window.__rafZaehler", true))
	if _aktuell.probe(Time.get_ticks_msec(), Engine.get_process_frames(), bezug):
		_naechster_fall()
		return


func _kopf() -> String:
	return "Takt-Messung (%s), low_processor_mode=%s" % [_umgebung, OS.low_processor_usage_mode]


func _naechster_fall() -> void:
	_index += 1
	if _index >= _plan.size():
		_abschliessen()
		return
	_aktuell = _plan[_index]
	Engine.max_fps = _aktuell.max_fps
	_zeichner.visible = _aktuell.zeichnen
	# Der Text wechselt nur zwischen den Faellen, damit er im Fall "ohne Zeichnen" nichts neu zeichnet.
	_anzeige.text = _kopf() + "\nFall %d/%d: %s\nmax_fps %d, Zeichnen %s, rund %d s" % [
			_index + 1, _plan.size(), _aktuell.name, _aktuell.max_fps, _aktuell.zeichnen, ProzessTaktMessung.DAUER_S + 1]


func _abschliessen() -> void:
	_fertig = true
	_aktuell = null
	Engine.max_fps = _alt_max
	var ergebnis: Dictionary = ergebnis_bauen(_plan, _umgebung, DECKEL)
	print("TAKT_JSON ", JSON.stringify(ergebnis))
	_anzeige.text = _kopf() + "\n" + anzeige_text(ergebnis)
	if OS.has_feature("web"):
		var zeile: Dictionary = GeraeteBericht.protokollzeile(PRAEFIX, _umgebung, ergebnis, int(Time.get_unix_time_from_system()))
		var stand: String = await GeraeteBericht.hochladen(get_tree(), zeile)
		_anzeige.text += "\n\nUpload: %s" % stand
		print("TAKT_UPLOAD ", stand)


## Das Ergebnis-JSON: Faelle, Bezugsrate (rAF), Urteil je Pruefung.
static func ergebnis_bauen(faelle: Array[ProzessTaktMessung], umgebung: String, deckel: int) -> Dictionary:
	var liste: Array = []
	for f: ProzessTaktMessung in faelle:
		liste.append(f.zusammenfassung())
	var urteile: Dictionary = {}
	for i: int in [0, 1]:
		var ohne: ProzessTaktMessung = faelle[i]
		var mit: ProzessTaktMessung = faelle[i + 2]
		var bezug: float = ProzessTaktMessung.median(ohne.bezug_raten)
		var rate_ohne: float = ProzessTaktMessung.median(ohne.raten)
		urteile[ohne.name] = ProzessTaktMessung.urteil_voller_takt(rate_ohne, bezug)
		urteile[mit.name] = ProzessTaktMessung.urteil_deckel(ProzessTaktMessung.median(mit.raten), rate_ohne, deckel)
	return {"umgebung": umgebung, "deckel": deckel, "faelle": liste, "urteile": urteile}


## Lesbare Kurzfassung fuer die Anzeige: je Fall Median, Spanne, Bezug und Urteil.
static func anzeige_text(ergebnis: Dictionary) -> String:
	var zeilen: PackedStringArray = []
	var urteile: Dictionary = ergebnis["urteile"]
	for f: Dictionary in ergebnis["faelle"]:
		var zeile: String = "%s (max_fps %d)\n  Median %s/s, min %s, max %s, rAF %s/s" % [
			f["fall"], f["max_fps"], f["rate_median"], f["rate_min"], f["rate_max"], f["bezug_median"]]
		if urteile.has(f["fall"]):
			zeile += "\n  Urteil: %s" % urteile[f["fall"]]
		zeilen.append(zeile)
	return "\n".join(zeilen)
