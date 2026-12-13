## Ganzzahl-Parser der Weltdaten (ADR-0004 Abschnitt 2). Liest einen Zahlen-String
## nach der Grammatik  zahl := ["-"] ziffern ["." nullen]  ohne Fließkomma.
## Keine Engine-Abhängigkeit außer den Grundtypen.
class_name Ganzzahl
extends RefCounted

## Kleinster int64-Wert, −2^63; Startgrenze der negativen Akkumulation.
const INT64_MIN: int = -9223372036854775808
const _ZIFFER_0: int = 48
const _ZIFFER_9: int = 57
const _MINUS: int = 45
const _PUNKT: int = 46


## Liest roh als Ganzzahl. Kein String (rohe JSON-Zahl, Wahrheitswert, null) und jeder
## Grammatikverstoß ergibt art &"nicht_ganzzahlig"; Überlauf aus int64 ergibt &"bereich".
## Der Grammatikverstoß hat Vorrang vor dem Überlauf. Es wird nie gerundet.
static func lesen(roh: Variant) -> GanzzahlErgebnis:
	if typeof(roh) != TYPE_STRING:
		return GanzzahlErgebnis.fehler(&"nicht_ganzzahlig")
	var text: String = roh
	var n: int = text.length()
	var i: int = 0
	var negativ: bool = false
	if n > 0 and text.unicode_at(0) == _MINUS:
		negativ = true
		i = 1
	var start: int = i
	while i < n and _ist_ziffer(text.unicode_at(i)):
		i += 1
	var ende: int = i
	if ende == start:
		return GanzzahlErgebnis.fehler(&"nicht_ganzzahlig")
	if not _grammatik_ok(text, start, ende):
		return GanzzahlErgebnis.fehler(&"nicht_ganzzahlig")
	# Negativ akkumulieren: der Betrag von -2^63 passt sonst nicht in int64.
	var wert: int = 0
	for k: int in range(start, ende):
		var ziffer: int = text.unicode_at(k) - _ZIFFER_0
		# wert * 10 - ziffer >= INT64_MIN  <=>  wert >= (INT64_MIN + ziffer) / 10 (Division schneidet zu 0)
		if wert < (INT64_MIN + ziffer) / 10:
			return GanzzahlErgebnis.fehler(&"bereich")
		wert = wert * 10 - ziffer
	if negativ:
		return GanzzahlErgebnis.erfolg(wert)
	if wert == INT64_MIN:
		return GanzzahlErgebnis.fehler(&"bereich")
	return GanzzahlErgebnis.erfolg(-wert)


# Prüft führende Null und den Rest nach den Ziffern: nichts, oder "." mit mindestens einer 0 und nur Nullen.
static func _grammatik_ok(text: String, start: int, ende: int) -> bool:
	var n: int = text.length()
	if ende - start > 1 and text.unicode_at(start) == _ZIFFER_0:
		return false
	if ende == n:
		return true
	if text.unicode_at(ende) != _PUNKT or ende + 1 == n:
		return false
	for k: int in range(ende + 1, n):
		if text.unicode_at(k) != _ZIFFER_0:
			return false
	return true


static func _ist_ziffer(code: int) -> bool:
	return code >= _ZIFFER_0 and code <= _ZIFFER_9
