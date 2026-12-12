## Ergebnis von Ganzzahl.lesen (ADR-0004 Abschnitt 2).
class_name GanzzahlErgebnis
extends RefCounted

## true, wenn der Text der Grammatik entspricht und in int64 passt.
var ok: bool = false
## Gelesene Ganzzahl; nur bei ok == true gültig, sonst 0.
var wert: int = 0
## &"" bei Erfolg, &"nicht_ganzzahlig" bei Grammatikverstoß, &"bereich" bei int64-Überlauf.
var art: StringName = &""


## Erfolgreiches Ergebnis mit dem Wert w.
static func erfolg(w: int) -> GanzzahlErgebnis:
	var e: GanzzahlErgebnis = GanzzahlErgebnis.new()
	e.ok = true
	e.wert = w
	return e


## Fehlerergebnis der Art a (&"nicht_ganzzahlig" oder &"bereich").
static func fehler(a: StringName) -> GanzzahlErgebnis:
	var e: GanzzahlErgebnis = GanzzahlErgebnis.new()
	e.art = a
	return e
