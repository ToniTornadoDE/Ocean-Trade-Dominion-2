## Battery-API-Anbindung des Hosts (ADR-0003 §7, Host-Story 017).
##
## Im Web-Build fragt die Klasse `navigator.getBattery()` über `JavaScriptBridge` ab und hört auf
## `levelchange` und `chargingchange`. Wo es die API nicht gibt (Safari), meldet sie [method nicht_vorhanden]
## ohne Fehler. Den Akkustand rechnet sie an der Grenze von der JavaScript-Zahl (0 bis 1) in Promille als
## `int` um. Alles nach außen geht über Callables; Tests speisen mit [method einspeisen] ein.
## Callbacks liegen in Feldern und haben genau einen [Array]-Parameter, sonst gibt die Engine sie frei.
class_name HostAkku
extends RefCounted

## Logzeile: Die Battery API ist angemeldet.
const LOG_ANGEMELDET: String = "Host: Battery API angemeldet"
## Logzeile: Die Battery API fehlt (Safari, headless); kein Fehler.
const LOG_FEHLT: String = "Host: Battery API nicht vorhanden"

## `func(pm: int, laedt: bool) -> void`, bei jedem eintreffenden Stand gerufen.
var _stand_ziel: Callable
## `func() -> void`, gerufen, wenn die API fehlt.
var _fehlt_ziel: Callable
var _stand_pm: int = -1
var _laedt: bool = false
var _batterie: Variant = null
var _cb_then: Variant = null
var _cb_aenderung: Variant = null


## [param stand_ziel] erhält Promille und Laden; [param fehlt_ziel] die Meldung „nicht vorhanden“.
## Beide dürfen ungültig sein.
func _init(stand_ziel: Callable, fehlt_ziel: Callable) -> void:
	_stand_ziel = stand_ziel
	_fehlt_ziel = fehlt_ziel


## Meldet die Battery API an, wenn [param web] gesetzt ist und `navigator.getBattery` besteht. Sonst
## gilt sie als nicht vorhanden. Liefert, ob die Anmeldung angestoßen wurde.
func anmelden(web: bool) -> bool:
	var ok: bool = web and _im_browser_anmelden()
	if not ok:
		nicht_vorhanden()
	return ok


## `true`, wenn ein gültiger Stand vorliegt.
func ist_vorhanden() -> bool:
	return _stand_pm >= 0


## Zuletzt eingetroffener Stand in Promille; -1 ohne Stand.
func stand_pm() -> int:
	return _stand_pm


## Speist einen Stand ein: [param stand] als Zahl von 0 bis 1 (JavaScript `level`), [param laedt] als `charging`.
## Der Stand wird gerundet und auf 0 bis 1000 begrenzt; `NAN` und `INF` gelten als nicht vorhanden.
func einspeisen(stand: float, laedt: bool) -> void:
	if is_nan(stand) or is_inf(stand):
		nicht_vorhanden()
		return
	_stand_pm = clampi(roundi(stand * 1000.0), 0, 1000)
	_laedt = laedt
	if _stand_ziel.is_valid():
		_stand_ziel.call(_stand_pm, _laedt)


## Die API fehlt oder lieferte nichts Brauchbares.
func nicht_vorhanden() -> void:
	_stand_pm = -1
	_laedt = false
	if _fehlt_ziel.is_valid():
		_fehlt_ziel.call()


func _im_browser_anmelden() -> bool:
	var navigator: Variant = JavaScriptBridge.get_interface("navigator")
	if navigator == null or not JavaScriptBridge.eval("typeof navigator.getBattery === 'function'", true):
		return false
	_cb_then = JavaScriptBridge.create_callback(_bei_batterie)
	_cb_aenderung = JavaScriptBridge.create_callback(_bei_aenderung)
	navigator.getBattery().then(_cb_then)
	return true


## Callback des Promise: [param args] trägt das `BatteryManager`-Objekt.
func _bei_batterie(args: Array) -> void:
	if args.is_empty() or args[0] == null:
		nicht_vorhanden()
		return
	_batterie = args[0]
	_batterie.addEventListener("levelchange", _cb_aenderung)
	_batterie.addEventListener("chargingchange", _cb_aenderung)
	_bei_aenderung([])


func _bei_aenderung(_args: Array) -> void:
	if _batterie == null:
		return
	einspeisen(float(_batterie.level), bool(_batterie.charging))
