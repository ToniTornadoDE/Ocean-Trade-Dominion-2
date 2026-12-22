## Naht zwischen dem Ablauf von Teil 2 ([EinstiegTeil2]) und der übrigen Darstellung (einstieg/018 und 019; GDD Einstieg
## Regeln 10 und 11). Der Host baut den echten Anschluss, Tests nutzen einen Fake. Kein Ruf wählt oder bestätigt eine
## Maßnahme.
class_name Teil2Anschluss
extends RefCounted


## Art und Ort des gezeigten Brennpunkts.
class Ort extends RefCounted:
	## `engpass`, `frachtberg`, `hinkt`, `unterbesetzt` oder `leer` (UX-Spec, „T2-1 je Art“).
	var art: StringName = &""
	## Name des Hafens; leer bei einer Linie.
	var hafen: String = ""
	## Name der Linie; leer ohne Linie.
	var linie: String = ""


## Merkt sich den Brennpunkt an [param index] der Liste und liefert Art und Ort; `null`, wenn es ihn nicht gibt.
func waehlen(_index: int) -> Ort:
	return null


## `true`, solange der gemerkte Brennpunkt in der Liste steht.
func steht_noch() -> bool:
	return false


## Bringt die Karte in die Übersicht. Steht sie schon dort, ohne Wirkung.
func welt_zeigen() -> void:
	pass


## Hebt den Brennpunkt auf der Karte hervor und sperrt die Eingaben darunter.
func marke_zeigen() -> void:
	pass


## Öffnet das Brennpunkt-Sheet des gemerkten Brennpunkts und hebt die Prognose-Zeile hervor.
func sheet_oeffnen() -> void:
	pass


## Beendet Hervorhebung und Sperre; ein offenes Sheet bleibt offen.
func beenden() -> void:
	pass
