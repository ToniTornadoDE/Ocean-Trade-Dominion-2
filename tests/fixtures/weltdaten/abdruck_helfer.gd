## Fixture-Helfer der Weltdaten: versieht einen Abschnitt mit seinem Abdruck, ohne dass der Build
## beteiligt ist (ADR-0004 Abschnitt 3). Auch ungültiger Inhalt wie `"65.5"` bekommt einen gültigen Abdruck,
## so bleiben die Fehlerfälle von Weltdaten AC-14 bis AC-18 prüfbar.
class_name AbdruckHelfer
extends RefCounted


## Tiefe Kopie von `roh` mit gesetztem Eintrag `abdruck` (Abdruck des Inhalts ohne `abdruck` und
## `regeldaten_version`). Die Eingabe bleibt unverändert.
static func mit_abdruck(roh: Dictionary) -> Dictionary:
	var kopie: Dictionary = roh.duplicate(true)
	kopie["abdruck"] = Abdruck.rechnen(roh)
	return kopie


## Wie `mit_abdruck`, aber für den JSON-Text eines Abschnitts; liefert JSON-Text. Bei Text, der
## kein JSON-Objekt ist, kommt "" zurück.
static func mit_abdruck_text(roh_text: String) -> String:
	var parsed: Variant = JSON.parse_string(roh_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return ""
	return JSON.stringify(mit_abdruck(parsed as Dictionary))
