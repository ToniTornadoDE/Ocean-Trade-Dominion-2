## Anbindung des Hosts an die Sichtbarkeit des Tabs (ADR-0003 §6, Host-Story 013).
##
## Im Web-Build meldet sich die Klasse an `document.visibilitychange` und `window.pagehide` an. Die
## Callbacks liegen in Feldern und haben genau einen [Array]-Parameter; sonst gibt die Engine sie frei
## und sie werden nie gerufen. Alles, was nach außen geht, kommt als Callable herein: Tests speisen das
## Signal mit [method einspeisen] ein, ohne `JavaScriptBridge`. Die Klasse ruft den Speicher nie; der
## Kern sichert beim Wechsel selbst.
##
## `visibilitychange` und `pagehide` können kurz hintereinander kommen. Die Klasse reicht nur
## Zustandswechsel weiter; der Zustand ist bis zur ersten Meldung sichtbar.
class_name HostSichtbarkeit
extends RefCounted

## Logzeile: Die Anmeldung gelang.
const LOG_ANGEMELDET: String = "Host: Sichtbarkeits-Callbacks angemeldet"
## Logzeile: Die Anmeldung gelang nicht (headless der Normalfall); kein Startfehler.
const LOG_NICHT_ANGEMELDET: String = "Host: Sichtbarkeits-Callbacks nicht angemeldet"

## `func(sichtbar: bool) -> void`, bei jedem Wechsel gerufen.
var _ziel: Callable
## `func(zeile: String) -> void` für die Logzeile; ungültig heißt `print`.
var _log: Callable
var _sichtbar: bool = true
var _angemeldet: bool = false
## Callbacks als Felder (JavaScriptObject); `null` außerhalb des Webs.
var _cb_sichtbarkeit: Variant = null
var _cb_pagehide: Variant = null


## [param ziel] erhält jeden Wechsel; [param log] nimmt die Logzeile der Anmeldung entgegen.
func _init(ziel: Callable, log: Callable = Callable()) -> void:
	_ziel = ziel
	_log = log


## Meldet die Callbacks an, wenn [param web] gesetzt ist und die Bridge `window` und `document` liefert.
## Schreibt genau eine Logzeile und liefert, ob die Anmeldung gelang. Fehlt sie, ist das kein Fehler.
func anmelden(web: bool) -> bool:
	_angemeldet = web and _im_browser_anmelden()
	_zeile_schreiben(LOG_ANGEMELDET if _angemeldet else LOG_NICHT_ANGEMELDET)
	return _angemeldet


## `true`, wenn die Callbacks angemeldet sind.
func ist_angemeldet() -> bool:
	return _angemeldet


## Speist einen Sichtbarkeitswechsel ein (Test, ADR-0003 §6). Gleicher Zustand wie zuvor: keine Meldung.
func einspeisen(sichtbar: bool) -> void:
	if sichtbar == _sichtbar:
		return
	_sichtbar = sichtbar
	_ziel.call(sichtbar)


## Callback für `visibilitychange`; liest `document.hidden`.
func _bei_sichtbarkeit(_args: Array) -> void:
	var dokument: Variant = JavaScriptBridge.get_interface("document")
	if dokument != null:
		einspeisen(not bool(dokument.hidden))


## Callback für `pagehide`: Die Seite verschwindet.
func _bei_pagehide(_args: Array) -> void:
	einspeisen(false)


func _im_browser_anmelden() -> bool:
	var fenster: Variant = JavaScriptBridge.get_interface("window")
	var dokument: Variant = JavaScriptBridge.get_interface("document")
	if fenster == null or dokument == null:
		return false
	_cb_sichtbarkeit = JavaScriptBridge.create_callback(_bei_sichtbarkeit)
	_cb_pagehide = JavaScriptBridge.create_callback(_bei_pagehide)
	dokument.addEventListener("visibilitychange", _cb_sichtbarkeit)
	fenster.addEventListener("pagehide", _cb_pagehide)
	return true


func _zeile_schreiben(zeile: String) -> void:
	if _log.is_valid():
		_log.call(zeile)
	else:
		print(zeile)
