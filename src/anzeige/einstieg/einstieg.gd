## Ablaufsteuerung des Einstiegs beim Start (einstieg/004; GDD Einstieg Regel 1 und 2, States „Laden“).
##
## Wartet auf das Ende des [Ladebildschirm] und wechselt genau einmal auf den Bildschirm, den [Verteilung]
## für das Ladeergebnis wählt. Ohne Knoten, damit die Logik headless testbar ist; wer die Bildschirme baut,
## hängt sich an [signal bildschirm_gewaehlt]. Tab oder App setzt der Host über [member ist_app] (aus der Lesesicht
## des Spielstands); der Einstieg ruft die Browser-Brücke nie selbst (ADR-0007 §1). Er gibt keine Kommandos.
class_name Einstieg
extends RefCounted

## Der Einstieg hat den Bildschirm gewählt; je Start genau einmal.
signal bildschirm_gewaehlt(wahl: Verteilung.Wahl)

## `true` in der installierten App, `false` im Tab. Vor dem Ladeergebnis zu setzen.
var ist_app: bool = false
## Bei einem Programmfehler (Code außerhalb von L1 bis L10, L2 im Tab, L3 in der App) bricht der Testbau mit einer Assertion ab (AC-3). Tests des
## Fehlerwegs schalten das aus, um den Zustand prüfen zu können.
var assert_bei_fehler: bool = true

var _wahl: Verteilung.Wahl = null
var _programmfehler: bool = false


## Hängt den Einstieg an [param beendet] (`Ladebildschirm.beendet`, Parameter der Code `StringName`); danach verteilt er.
func ladebildschirm_verdrahten(beendet: Signal) -> void:
	beendet.connect(auf_ladeergebnis)


## Verteilt auf den Bildschirm für [param code]. Nach dem ersten Aufruf ohne Wirkung (genau ein Wechsel je Start).
## Ein Code außerhalb von L1 bis L10 oder L2 im Tab und L3 in der App ist ein Programmfehler: kein Bildschirm, [method ist_programmfehler] wird wahr.
func auf_ladeergebnis(code: StringName) -> void:
	if _wahl != null or _programmfehler:
		return
	var w: Verteilung.Wahl = Verteilung.waehlen(code, ist_app)
	if w == null:
		_programmfehler = true
		push_error("Einstieg: Ladeergebnis %s passt nicht zu L1 bis L10 in %s." % [String(code), "der App" if ist_app else "dem Tab"])
		assert(not assert_bei_fehler, "Einstieg: Ladeergebnis passt nicht zu L1 bis L10 und dem Modus")
		return
	_wahl = w
	bildschirm_gewaehlt.emit(w)


## `true`, sobald der Einstieg einen Bildschirm gewählt hat.
func ist_verteilt() -> bool:
	return _wahl != null


## `true`, wenn das Ladeergebnis keinen bekannten Code trug.
func ist_programmfehler() -> bool:
	return _programmfehler


## Die gewählte Zeile; `null` vor dem Ergebnis und nach einem Programmfehler.
func wahl() -> Verteilung.Wahl:
	return _wahl
