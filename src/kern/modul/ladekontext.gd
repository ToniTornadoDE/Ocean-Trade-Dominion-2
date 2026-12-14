## Eingabe des Hooks [method Fachsystem.nach_laden]; nur lesen (ADR-0005 Key Interfaces).
class_name Ladekontext
extends RefCounted

## Register des Hauptverlaufs nach Schritt 8 der Ladefolge.
var lesesichten: LesesichtRegister
## true, wenn die Regeldaten-Version von der im Platz abweicht (ADR-0002 §9 Schritt 7).
var regeldaten_gewechselt: bool = false

## Die Warteschlange, mit der der Kern nach dem Laden weiterrechnet (bei Regeldatenwechsel die umgerechnete).
## Nur der Kern setzt sie; Fachsysteme lesen sie über [method eingereihte_ereignisse].
var schlange: EreignisWarteschlange = null


## Kopien der eingereihten Ereignisse der genannten [param arten], in der Reihenfolge der Schlange
## (Schlüsselordnung). Reine Leseabfrage: Eine Änderung an den Kopien ändert weder Schlange noch Prüfsumme.
## Gibt es nur beim Laden (Story simulationskern/055 AC-B1, Entscheidung TD 2026-12-14); leer ohne Schlange.
func eingereihte_ereignisse(arten: Array[StringName]) -> Array[Ereignis]:
	var treffer: Array[Ereignis] = []
	if schlange == null:
		return treffer
	for ereignis: Ereignis in schlange.eintraege_kopieren():
		if arten.has(ereignis.art):
			treffer.append(ereignis)
	return treffer
