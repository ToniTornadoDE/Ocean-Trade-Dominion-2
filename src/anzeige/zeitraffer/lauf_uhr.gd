## Lauf-Uhr des Zeitraffers: gezeigte Zeit `t_lauf` nach F2, Halt des Läufers und Warte-Hinweis
## (GDD `zeitraffer-rueckkehr-logbuch.md`, Regeln 3 und 5, Formel F2, Zustände Lauf und Warten;
## Zeitraffer-Story 002, TR-zeitraffer-004, TR-zeitraffer-005).
##
## Darstellungszustand, nie Spielzustand. Je Bild liest die Uhr die Wanduhr genau einmal und das Ende der
## letzten fertigen Scheibe `t_fertig` genau einmal. Beide Quellen sind injiziert (`func() -> int`): die
## Wanduhr in ms (ungültig heißt `Time.get_ticks_msec`), `t_fertig` in Spielsekunden (im Spiel aus dem
## Snapshot bzw. `kern_status()`, im Test von einem Fake-Kern). Die Bildzeit ist die ganzzahlige Differenz
## zweier Uhrstände; es gibt kein Fließkomma und keine Summe über `delta`.
##
## F2: `t_lauf = min(t0 + ab_div(abw_s · e_ms, lauf_ms), t_fertig)`. `e_ms` wächst nur, solange der
## ungekappte Wert ≤ `t_fertig` ist; danach ruht die Uhr (Warten), und der Läufer steht auf `t_fertig`.
## Nach `warte_hinweis_ms` Wanduhrzeit im Halt ist der Hinweis „Netz holt auf …“ sichtbar.
class_name LaufUhr
extends RefCounted

var _regeln: ZeitrafferRegeln
var _fehler: Fehlerzaehler
var _uhr: Callable
var _t_fertig_quelle: Callable

var _t0: int = 0
var _abw_s: int = 0
var _lauf_ms: int = 0
var _e_ms: int = 0
var _t_lauf: int = 0
var _ungekappt: int = 0
var _wartet: bool = false
var _hinweis: bool = false
## Wanduhrstand des vorigen Bilds in ms.
var _letzt_ms: int = 0
## Wanduhrstand in ms, an dem der laufende Halt begann; nur gültig, solange [member _wartet] gilt.
var _halt_beginn_ms: int = 0


## [param regeln]: geladene Regeldaten (Story 001), Quelle von `lauf_ms` und `warte_hinweis_ms`.
## [param fehler]: Zähler für [method Festkomma.ab_div].
## [param uhr]: Wanduhr `func() -> int` in ms; ungültig heißt `Time.get_ticks_msec`.
## [param t_fertig_quelle]: `func() -> int`, Ende der letzten fertigen Scheibe in Spielsekunden.
func _init(regeln: ZeitrafferRegeln, fehler: Fehlerzaehler, uhr: Callable,
		t_fertig_quelle: Callable) -> void:
	_regeln = regeln
	_fehler = fehler
	_uhr = uhr
	_t_fertig_quelle = t_fertig_quelle


## Beginnt einen Lauf vom geladenen Stand [param t0] (Spielsekunde) über [param abw_s] Sekunden bis zur
## Zielzeit `t0 + abw_s`. `lauf_ms` kommt aus F1 ([method ZeitrafferRegeln.lauf_ms]). Setzt `e_ms` auf 0,
## `t_lauf` auf `t0` und merkt sich den Uhrstand als Beginn der ersten Bildzeit.
## Voraussetzung: [method ZeitrafferRegeln.hat_lauf] gilt für [param abw_s]. Sonst ist `lauf_ms` 0,
## [method Festkomma.ab_div] zählt je Bild einen Fehler, und `t_lauf` bleibt `t0`.
func starten(t0: int, abw_s: int) -> void:
	_t0 = t0
	_abw_s = abw_s
	_lauf_ms = _regeln.lauf_ms(abw_s, _fehler)
	_e_ms = 0
	_t_lauf = t0
	_ungekappt = t0
	_wartet = false
	_hinweis = false
	_letzt_ms = _jetzt_ms()


## Rechnet ein Bild: liest Uhr und `t_fertig` je einmal, lässt `e_ms` um die Bildzeit wachsen, wenn der
## ungekappte Wert vor dem Schritt ≤ `t_fertig` ist (höchstens bis `lauf_ms`), und setzt danach `t_lauf`
## nach F2, Zustand Warten und Hinweis. Im Halt verfällt die Bildzeit; nach dem Halt geht es im Lauftempo
## weiter, ohne Sprung.
func bild() -> void:
	var jetzt: int = _jetzt_ms()
	var bild_ms: int = maxi(0, jetzt - _letzt_ms)
	_letzt_ms = jetzt
	var t_fertig: int = _t_fertig_quelle.call()
	if _t0 + Festkomma.ab_div(_abw_s * _e_ms, _lauf_ms, _fehler) <= t_fertig:
		_e_ms = mini(_e_ms + bild_ms, _lauf_ms)
	var ungekappt: int = _t0 + Festkomma.ab_div(_abw_s * _e_ms, _lauf_ms, _fehler)
	_ungekappt = ungekappt
	_t_lauf = mini(ungekappt, t_fertig)
	if ungekappt <= t_fertig:
		_wartet = false
		_hinweis = false
		return
	if not _wartet:
		_wartet = true
		_halt_beginn_ms = jetzt
	_hinweis = jetzt - _halt_beginn_ms >= _regeln.warte_hinweis_ms


## Bild im Kern-Zustand Pausiert (Tab versteckt, ADR-0003 §6; Zeitraffer-Story 006): die Lauf-Uhr ruht. `e_ms`,
## `t_lauf`, Warten und Hinweis bleiben; der Uhrstand gilt als Beginn der nächsten Bildzeit, damit die Pause nicht
## nachgezählt wird. Ein laufender Halt verschiebt seinen Beginn um die Pause, der Warte-Hinweis zählt sie nicht mit.
## Liest `t_fertig` nicht.
func ruhen() -> void:
	var jetzt: int = _jetzt_ms()
	if _wartet:
		_halt_beginn_ms += maxi(0, jetzt - _letzt_ms)
	_letzt_ms = jetzt


## Stand der Lauf-Uhr in ms, von 0 bis `lauf_ms`.
func e_ms() -> int:
	return _e_ms


## Gezeigte Zeit in Spielsekunden nach F2, von `t0` bis zur Zielzeit.
func t_lauf() -> int:
	return _t_lauf


## Ungekappter Wert von F2 in Spielsekunden: `t0 + ab_div(abw_s · e_ms, lauf_ms)`, ohne die Kappung auf `t_fertig`.
## Das ist die Rechengrenze, die der Abnehmer dem Kern meldet (Zeitraffer-Story 005): Meldete er das gekappte
## [method t_lauf], stünde der Kern im Halt auf `t_lauf` = `t_fertig` und begänne keine Scheibe mehr, `t_fertig` wüchse
## nie, und der Lauf bliebe für immer in Warten. Im Halt ruht auch dieser Wert, weil `e_ms` ruht.
func t_ungekappt() -> int:
	return _ungekappt


## `true` im Zustand Warten: Der ungekappte Wert liegt über `t_fertig`, der Läufer steht, die Uhr ruht.
func wartet() -> bool:
	return _wartet


## `true`, solange der Halt mindestens `warte_hinweis_ms` Wanduhrzeit dauert („Netz holt auf …“).
func hinweis_sichtbar() -> bool:
	return _hinweis


func _jetzt_ms() -> int:
	return _uhr.call() if _uhr.is_valid() else Time.get_ticks_msec()
