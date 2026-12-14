## Liest den Platz-Abschnitt `log` (Schlüssel [code]Kern.LOG_SCHLUESSEL[/code]) in die Felder
## `log`, `log_beginn` und `log_ende` des [LadeStand] (Story spielstand/046, GDD Regel 14).
##
## `log_beginn` ist der Log-Index des ersten geschriebenen Eintrags (VORLÄUFIG: Die GDD-Formel braucht die
## Startindizes der Zwischenstände und Aufträge; die kennt der Spielstand nicht, siehe Story 047). Die
## Kommandoart steht als Text im Abschnitt (K1); eine Nummer macht den Eintrag unlesbar.
class_name LogAbschnittLeser
extends RefCounted


## Füllt [param stand] aus [param wert], dem gelesenen Wertbaum des Abschnitts `log`.
## Ein leerer oder fehlender Abschnitt lässt den Stand unberührt. Ist ein Eintrag unlesbar oder die
## Indexfolge nicht lückenlos, bleibt `log` leer, aber `log_ende` zählt alle Einträge: Der Kern lehnt den
## Stand dann mit `log_ende_unstimmig` ab, statt ihn halb zu laden.
static func uebernehmen(wert: Variant, stand: LadeStand) -> void:
	if not wert is Array or (wert as Array).is_empty():
		return
	var liste: Array = wert
	var beginn: int = _index(liste[0])
	if beginn < 0:
		beginn = 0
	stand.log_beginn = beginn
	stand.log_ende = beginn + liste.size()
	var gelesen: Array[Kommando] = []
	for i: int in liste.size():
		if _index(liste[i]) != beginn + i:
			return
		var kommando: Kommando = _kommando_lesen(liste[i])
		if kommando == null:
			return
		gelesen.append(kommando)
	stand.log = gelesen


static func _index(eintrag: Variant) -> int:
	if not eintrag is Dictionary:
		return -1
	var index: Variant = (eintrag as Dictionary).get("index", null)
	return index as int if typeof(index) == TYPE_INT else -1


# Der Kern schreibt die Zeit unter "zeit" (KommandoLog.als_wertbaum); das Journal nutzt "zeitstempel".
static func _kommando_lesen(eintrag: Dictionary) -> Kommando:
	var baum: Dictionary = eintrag.duplicate(true)
	if not baum.has("zeitstempel") and baum.has("zeit"):
		baum["zeitstempel"] = baum["zeit"]
	return JournalWiedergabe.kommando_lesen(baum)
