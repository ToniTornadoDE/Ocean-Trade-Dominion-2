## Zentraler Knoten für den Vorrang der Eingabesperren der Entscheidungs-Oberfläche (EO Story 001; ADR-0007 §7;
## GDD Entscheidungs-Oberfläche, States and Transitions).
##
## Vorrang von oben nach unten: Querformat > Sperre des Spielstands > Einstieg > Warten auf das Journal > Lauf des
## Zeitraffers. Die Sperre des Spielstands („Woanders geöffnet“, „Sichern hängt“) deckt die Karte selbst ab
## ([SpielstandSperre]) und lässt nur das Sheet „Exportieren“ darüber bedienbar, auch im Lauf. Querformat, ein
## stehender Einstieg-Schritt und der Lauf schließen jede Eingabe an die EO aus; dann setzt die Sperre an jedem angemeldeten
## Bereich `mouse_behavior_recursive` und `focus_behavior_recursive` auf DISABLED, sodass die ganze Teilhierarchie weder Tipps
## noch Fokus annimmt. Das Warten auf das Journal sperrt nur die Primärknöpfe (Regel 11); deren Bereiche meldet die Story
## des Sendens an. Rufe anderer Systeme (etwa „Hervorheben“ des Einstiegs) laufen nicht über Eingaben und bleiben wirksam.
class_name EingabeSperre
extends Node

## Grund der wirksamen Sperre; die Reihenfolge der Werte ist der Vorrang (größer gewinnt).
enum Grund { KEINE, LAUF, JOURNAL, EINSTIEG, SPIELSTAND, QUERFORMAT }

## Die wirksame Sperre hat gewechselt.
signal sperre_gewechselt(grund: Grund)

var _aktiv: Dictionary[Grund, bool] = {}
var _bereiche: Array[Control] = []
var _wirksam: Grund = Grund.KEINE


## Meldet [param bereich] an: Er folgt ab jetzt jeder Sperre, die alle Eingaben ausschließt.
func bereich_anmelden(bereich: Control) -> void:
	_bereiche.append(bereich)
	_bereich_setzen(bereich, alles_gesperrt())


## Schaltet die Sperre [param grund] ein oder aus. [constant Grund.KEINE] ist kein Schalter.
func setzen(grund: Grund, an: bool) -> void:
	_aktiv[grund] = an
	var neu: Grund = Grund.KEINE
	for g: Grund in _aktiv:
		if _aktiv[g] and g > neu:
			neu = g
	if neu == _wirksam:
		return
	_wirksam = neu
	for b: Control in _bereiche:
		_bereich_setzen(b, alles_gesperrt())
	sperre_gewechselt.emit(_wirksam)


## Die wirksame Sperre nach Vorrang; [constant Grund.KEINE] ohne Sperre.
func wirksam() -> Grund:
	return _wirksam


## Wahr, wenn die wirksame Sperre jede Eingabe an die EO ausschließt (Querformat, Einstieg, Lauf).
func alles_gesperrt() -> bool:
	return _wirksam == Grund.QUERFORMAT or _wirksam == Grund.EINSTIEG or _wirksam == Grund.LAUF


## Wahr, wenn irgendeine Sperre wirkt; dann sind alle Primärknöpfe gesperrt.
func primaerknoepfe_gesperrt() -> bool:
	return _wirksam != Grund.KEINE


func _bereich_setzen(bereich: Control, gesperrt: bool) -> void:
	bereich.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED if gesperrt else Control.MOUSE_BEHAVIOR_INHERITED
	bereich.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED if gesperrt else Control.FOCUS_BEHAVIOR_INHERITED
