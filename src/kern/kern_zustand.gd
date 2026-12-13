## Zustandsmaschine des Kerns (GDD „States and Transitions“, Regel 13, ADR-0001 Key Interfaces).
##
## Reine Regeln ohne Ports: Der Zustand ist ein [StringName] ([constant LADEN], [constant NACHHOLEN],
## [constant LIVE], [constant PAUSIERT]) und liegt in [member KernStatus.zustand], damit
## [method Kern.kern_status] ihn ohne Abgleich zeigt. Jeder Übergang gibt true zurück, wenn er den
## Zustand geändert hat; aus jedem anderen Zustand ist er ohne Wirkung.
##
## Die Rückfrage bei unplausibler Uhr (Story 020) führt über [method zur_rueckfrage] nach Laden.
## „Sichern hängt“ (Story 028): [method sichern_haengt] führt nach Pausiert und sperrt jeden Weg zurück;
## nur Neuladen (neuer Kern) verlässt den Zustand.
class_name KernZustand
extends RefCounted

## Spielstand lesen, Uhr prüfen; der Kern rechnet nicht.
const LADEN: StringName = &"laden"
## Spielzeit läuft in Scheiben zur Uhr.
const NACHHOLEN: StringName = &"nachholen"
## Spielzeit folgt der Uhr.
const LIVE: StringName = &"live"
## Tab versteckt; es wird nicht gerechnet.
const PAUSIERT: StringName = &"pausiert"
## Ablehnungsgrund eines Kommandos außerhalb des erlaubten Zustands.
const GRUND_NICHT_LIVE: StringName = &"nicht_live"
## Grund in [member KernStatus.grund], wenn die Bestätigung eines Schreibens ausblieb (Story 028).
const GRUND_SICHERN_HAENGT: StringName = &"sichern_haengt"

var _status: KernStatus
var _haengt: bool = false


## [param status] hält den Zustand; er steht dort zunächst auf [constant LADEN].
func _init(status: KernStatus) -> void:
	_status = status


## Aktueller Zustand.
func zustand() -> StringName:
	return _status.zustand


## Spielerkommandos nimmt der Kern nur in Live an.
func spieler_erlaubt() -> bool:
	return _status.zustand == LIVE


## KI-Kommandos nimmt der Kern in Nachholen und Live an.
func ki_erlaubt() -> bool:
	return _status.zustand == NACHHOLEN or _status.zustand == LIVE


## Laden → Nachholen: Spielstand gültig, Uhr plausibel oder bestätigt.
func geladen() -> bool:
	return _wechseln(LADEN, NACHHOLEN)


## Nachholen → Live: Spielzeit hat die Uhr erreicht, auch sofort bei 0 Scheiben.
func uhr_erreicht() -> bool:
	return _wechseln(NACHHOLEN, LIVE)


## Live → Nachholen: der Rückstand ist größer als [code]live_rueckstand_max_s[/code].
func rueckstand_ueberschritten() -> bool:
	return _wechseln(LIVE, NACHHOLEN)


## Nachholen oder Live → Pausiert: Tab versteckt. In Laden und Pausiert ohne Wirkung.
func verstecken() -> bool:
	if _status.zustand != NACHHOLEN and _status.zustand != LIVE:
		return false
	_status.zustand = PAUSIERT
	return true


## Pausiert → Nachholen: Tab wieder sichtbar; die neue Zielzeit setzt der Kern.
func zeigen() -> bool:
	if _haengt:
		return false
	return _wechseln(PAUSIERT, NACHHOLEN)


## Nachholen, Live oder Pausiert → Laden: die Uhr liegt über `uhr_plausibel_s` nach der Spielzeit
## und der Kern fragt zurück. In Laden ohne Wirkung (er bleibt dort).
func zur_rueckfrage() -> bool:
	if _status.zustand == LADEN or _haengt:
		return false
	_status.zustand = LADEN
	return true


## Gründung einer neuen Welt (Story 051, AC-6): Aus jedem Zustand nach Laden, auch aus „Sichern hängt“.
## Die Gründung gilt als neuer Kern: Sie hebt „Sichern hängt“ auf. Ohne Gründung verlässt weiter nur
## Neuladen Pausiert. Gibt true zurück, wenn der Zustand oder „Sichern hängt“ sich geändert hat.
func zur_gruendung() -> bool:
	var geaendert: bool = _haengt or _status.zustand != LADEN
	_haengt = false
	_status.zustand = LADEN
	return geaendert


## Nachholen, Live oder Pausiert → Pausiert mit Grund „Sichern hängt“: eine Bestätigung blieb aus
## oder das Schreiben scheiterte (Story 028). Danach wirkt kein Übergang mehr; in Laden ohne Wirkung.
func sichern_haengt() -> bool:
	if _status.zustand == LADEN or _haengt:
		return false
	_haengt = true
	_status.zustand = PAUSIERT
	_status.grund = GRUND_SICHERN_HAENGT
	return true


## true, nachdem [method sichern_haengt] gewirkt hat.
func haengt() -> bool:
	return _haengt


func _wechseln(von: StringName, nach: StringName) -> bool:
	if _status.zustand != von:
		return false
	_status.zustand = nach
	return true
