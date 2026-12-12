## Plattform-Eingänge des Hosts: Zeitzonen-Versatz und Build-Kennung (ADR-0003 §2, TR-messung-002).
##
## Der Kern sieht keine Wanduhr und keine Plattform; der Host liest diese Werte hier und gibt sie
## weiter (Weitergabe: Host-Story 009). Beide Quellen sind injizierbar, damit Tests ohne Browser
## und ohne Projekteinstellung laufen. Die Wanduhr selbst liefert HostUhr.
##
## Zeitzonenquelle: im Web `Date.getTimezoneOffset` (TR-messung-002, ADR-0002 §6), sonst 0.
## ADR-0003 §3 nennt `Time.get_time_zone_from_system()`; diese Klasse folgt dem TR.
class_name HostEingaenge
extends RefCounted

## Einstellungsschlüssel der Kennung (gesetzt von tools/build/build_kennung.sh, Story 003).
const KENNUNG_SCHLUESSEL: String = "linienwerk/build_kennung"
## Obergrenze der Kennung in Byte (UTF-8).
const KENNUNG_MAX_BYTE: int = 32
## Plausibilitätsgrenze des JS-Werts in Minuten (24 Stunden); mehr gilt als Unsinn.
const VERSATZ_MAX_MIN: float = 1440.0
## JS-Ausdruck der Webquelle.
const JS_AUSDRUCK: String = "new Date().getTimezoneOffset()"

## Quelle für `Date.getTimezoneOffset()` in Minuten (Callable ohne Argumente, liefert Variant).
var _versatz_quelle: Callable
## Quelle für die Kennung (Callable ohne Argumente, liefert Variant, erwartet String).
var _kennung_quelle: Callable


## [param versatz_quelle] ersetzt die JS-Quelle, [param kennung_quelle] die Projekteinstellung
## (Tests). Ungültige oder weggelassene Callables wählen die Standardquelle.
func _init(versatz_quelle: Callable = Callable(), kennung_quelle: Callable = Callable()) -> void:
	_versatz_quelle = versatz_quelle if versatz_quelle.is_valid() else _js_versatz
	_kennung_quelle = kennung_quelle if kennung_quelle.is_valid() else _einstellung_kennung


## Zeitzonen-Versatz der Ortszeit gegenüber UTC in Sekunden (Osten positiv), also
## `-getTimezoneOffset() * 60`. Fehlt der Wert oder ist er Unsinn (kein Zahlenwert, NaN, Inf,
## mehr als 24 Stunden), gilt 0.
func zeitzone_versatz_s() -> int:
	var roh: Variant = _versatz_quelle.call()
	if typeof(roh) != TYPE_INT and typeof(roh) != TYPE_FLOAT:
		return 0
	var minuten: float = roh
	if is_nan(minuten) or is_inf(minuten) or absf(minuten) > VERSATZ_MAX_MIN:
		return 0
	return -int(roundf(minuten)) * 60


## Build-Kennung (`<hash7>-<JJJJMMTT>`) als Text, höchstens 32 Byte. Fehlt sie, ist sie kein
## Text oder zu lang, liefert die Methode den leeren Text (Rückfallkennung).
func build_kennung() -> String:
	var roh: Variant = _kennung_quelle.call()
	if typeof(roh) != TYPE_STRING:
		return ""
	var text: String = roh
	if text.to_utf8_buffer().size() > KENNUNG_MAX_BYTE:
		return ""
	return text


## Standardquelle des Versatzes: nur im Web; sonst null (-> 0).
func _js_versatz() -> Variant:
	if not OS.has_feature("web"):
		return null
	return JavaScriptBridge.eval(JS_AUSDRUCK, true)


## Standardquelle der Kennung: Projekteinstellung, im Repo nicht gesetzt (-> leer).
func _einstellung_kennung() -> Variant:
	return ProjectSettings.get_setting(KENNUNG_SCHLUESSEL, "")
