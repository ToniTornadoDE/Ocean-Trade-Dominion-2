## Eingabe des Hooks [method Fachsystem.nach_laden]; nur lesen (ADR-0005 Key Interfaces).
class_name Ladekontext
extends RefCounted

## Register des Hauptverlaufs nach Schritt 8 der Ladefolge.
var lesesichten: LesesichtRegister
## true, wenn die Regeldaten-Version von der im Platz abweicht (ADR-0002 §9 Schritt 7).
var regeldaten_gewechselt: bool = false
