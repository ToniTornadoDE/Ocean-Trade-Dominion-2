## Speicher-Sonde des Messbaus: meldet den Höchststand des Speichers und vergleicht ihn mit der
## Obergrenze `memory_ceiling_mb` (ADR-0008 §7, ADR-0003 §1).
##
## Zwei Quellen, gewählt über [enum Plattform]: Desktop und Headless lesen
## `OS.get_static_memory_usage()`, der Web-Build liest den Höchststand des WASM-Heaps, den das
## Head-Include-Skript `tools/web/heap_hook.js` unter [constant WEB_LESEPUNKT] bereitstellt. Im Web
## liefert `OS.get_static_memory_usage()` 0 und wird dort nie genutzt. Der Web-Weg ist am Gerät
## noch nicht bestätigt; liefert er nichts, meldet [method messen] „nicht tragfähig“ und nie eine 0.
##
## Die Sonde gehört der [MessbauSteuerung] und liest `KernEinstellungen.messbau` nicht. Sie ändert
## keinen Spielzustand.
class_name SpeicherSonde
extends RefCounted

## Quelle der Messung.
enum Plattform { DESKTOP, WEB }

## Name der JavaScript-Funktion, die das Head-Include-Skript auf `window` anlegt.
const WEB_LESEPUNKT: String = "__lwHeapPeakBytes"
## Obergrenze, wenn der Aufrufer keine nennt: Annahme aus `project.yaml` (`memory_ceiling_mb`),
## die Laufzeit liest die Datei nicht.
const OBERGRENZE_MB_STANDARD: int = 512
const _BYTE_JE_MB: int = 1_048_576


## Ergebnis einer Messung.
class Messung extends RefCounted:
	## Höchststand in Byte; nur sinnvoll, wenn [member tragfaehig] gilt.
	var byte: int = 0
	## Höchststand in MiB.
	var mb: float = 0.0
	## Obergrenze in MiB, gegen die verglichen wurde.
	var obergrenze_mb: int = 0
	## `true`, wenn der Höchststand die Obergrenze übersteigt (gleich ist keine Überschreitung).
	var ueberschritten: bool = false
	## `false`, wenn die Quelle nichts Brauchbares (0, negativ) lieferte: „Weg nicht tragfähig“.
	var tragfaehig: bool = false
	## Kurzer Text für den Gerätebericht; leer bei einer tragfähigen Messung.
	var befund: String = ""


## Quelle der Sonde.
var plattform: Plattform = Plattform.DESKTOP

var _desktop_quelle: Callable
var _web_quelle: Callable
var _obergrenze_mb: int = OBERGRENZE_MB_STANDARD
var _hoechststand: int = 0


## [param desktop_quelle] und [param web_quelle] sind Callables ohne Parameter, die Byte als `int`
## liefern; die Sonde ruft nur die der gewählten [param plattform_wahl]. [param obergrenze_mb] ist
## `memory_ceiling_mb` in MiB.
func _init(plattform_wahl: Plattform, desktop_quelle: Callable, web_quelle: Callable,
		obergrenze_mb: int = OBERGRENZE_MB_STANDARD) -> void:
	plattform = plattform_wahl
	_desktop_quelle = desktop_quelle
	_web_quelle = web_quelle
	_obergrenze_mb = obergrenze_mb


## Baut die Sonde mit den echten Quellen. [param ist_web] ist das Feature-Tag `web`, das der Host
## liest; die Sonde fragt `OS` nicht selbst.
static func fuer_laufzeit(ist_web: bool, obergrenze_mb: int = OBERGRENZE_MB_STANDARD) -> SpeicherSonde:
	var wahl: Plattform = Plattform.WEB if ist_web else Plattform.DESKTOP
	return SpeicherSonde.new(wahl, desktop_quelle(), web_quelle(), obergrenze_mb)


## Desktop und Headless: statischer Speicher der Engine in Byte.
static func desktop_quelle() -> Callable:
	return func() -> int: return OS.get_static_memory_usage()


## Web: Höchststand des WASM-Heaps in Byte über die Seite. Fehlt das Head-Include-Skript oder die
## Brücke, ist das Ergebnis 0 (die Messung gilt dann als nicht tragfähig).
static func web_quelle() -> Callable:
	return func() -> int:
		if not OS.has_feature("web"):
			return 0
		var roh: Variant = JavaScriptBridge.eval(
				"typeof window.%s === 'function' ? window.%s() : 0" % [WEB_LESEPUNKT, WEB_LESEPUNKT], true)
		if typeof(roh) != TYPE_FLOAT and typeof(roh) != TYPE_INT:
			return 0
		var wert: float = float(roh)
		return int(wert) if is_finite(wert) and wert > 0.0 else 0


## `false`, wenn die Obergrenze nicht größer als 0 ist; dann ist jede Messung nicht tragfähig.
func obergrenze_gueltig() -> bool:
	return _obergrenze_mb > 0


## Liest die Quelle der Plattform und liefert den Höchststand seit Beginn der Sonde. Ein späterer,
## kleinerer Lesewert senkt ihn nicht.
func messen() -> Messung:
	var quelle: Callable = _web_quelle if plattform == Plattform.WEB else _desktop_quelle
	var m: Messung = Messung.new()
	m.obergrenze_mb = _obergrenze_mb
	if not quelle.is_valid():
		m.befund = "keine Quelle für die Plattform"
		return m
	var gelesen: int = quelle.call()
	if gelesen > _hoechststand:
		_hoechststand = gelesen
	m.byte = _hoechststand
	m.mb = float(_hoechststand) / float(_BYTE_JE_MB)
	if _hoechststand <= 0:
		m.befund = "Quelle lieferte %d: Weg nicht tragfähig" % gelesen
		return m
	if not obergrenze_gueltig():
		m.befund = "Obergrenze %d MiB ungültig" % _obergrenze_mb
		return m
	m.tragfaehig = true
	m.ueberschritten = _hoechststand > _obergrenze_mb * _BYTE_JE_MB
	return m
