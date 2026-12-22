## Naht zwischen dem Ablauf von Teil 1 ([EinstiegTeil1]) und der übrigen Darstellung (einstieg/012; GDD Einstieg Regeln 5
## bis 8). Der Host baut den echten Anschluss an Karte und Entscheidungs-Oberfläche, Tests nutzen einen Fake. Die
## Standardantworten sind leer: Ohne Verdrahtung gibt es kein Element und damit keinen Schritt.
class_name Teil1Anschluss
extends RefCounted


## Werte für die Texte der Schritte, gelesen aus den Lesesichten.
class Werte extends RefCounted:
	## Name des Heimathafens.
	var hafen: String = ""
	## Name der Reederei.
	var reederei: String = ""
	## Erster Hafen der Startlinie.
	var hafen_a: String = ""
	## Letzter Hafen der Startlinie.
	var hafen_b: String = ""
	## TEU je Frachtpunkt der Karte.
	var teu_je_punkt: int = 0
	## Am Heimathafen wartende TEU.
	var wartend: int = 0
	## Kasse als Rohbetrag.
	var kasse_roh: int = 0


## Bringt die Karte in die Übersicht (GDD Regel 5, „Element im Bild“). Steht sie schon dort, ohne Wirkung.
func welt_zeigen() -> void:
	pass


## `true`, wenn das Element [param art] (`EinstiegTeil1.ART_*`) im Bild ist, also ein Rechteck hat.
func vorhanden(_art: StringName) -> bool:
	return false


## Hebt das Element [param art] hervor und sperrt die Eingaben darunter. Der letzte Ruf gilt.
func zeigen(_art: StringName) -> void:
	pass


## Beendet Hervorhebung und Sperre.
func beenden() -> void:
	pass


## Die Werte für die Texte, bei jedem Schritt frisch gelesen.
func werte() -> Werte:
	return Werte.new()
