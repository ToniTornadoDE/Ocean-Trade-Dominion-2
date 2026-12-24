## Naht zwischen dem Ablauf der Eröffnung ([Eroeffnung]) und der übrigen Darstellung (einstieg/023; GDD Einstieg Regel 7,
## „Karte“; Karte und Netzdarstellung Regel 21). Der Host baut den echten Anschluss an Karte und
## Entscheidungs-Oberfläche, Tests nutzen einen Fake. Die Standardantworten sind leer: Ohne Verdrahtung gibt es keine
## fertige erste Fahrt und damit keine Eröffnung.
class_name EroeffnungAnschluss
extends RefCounted

## Richtung des Umschlags: vom Kai an Bord.
const LADEN: StringName = &"laden"
## Richtung des Umschlags: von Bord an Land.
const LOESCHEN: StringName = &"loeschen"


## Werte der ersten Fahrt, einmal gelesen aus den Lesesichten im ersten Snapshot nach Live.
class Werte extends RefCounted:
	## Name der Reederei.
	var reederei: String = ""
	## Kennung des Startschiffs.
	var schiff: int = 0
	## Kennung des Heimathafens.
	var hafen_a: int = 0
	## Kennung des zweiten Hafens der Startlinie.
	var hafen_b: int = 0
	## Name von [member hafen_a].
	var hafen_a_name: String = ""
	## Name von [member hafen_b].
	var hafen_b_name: String = ""
	## Abfahrt der ersten Fahrt (Spielzeit `t_g`).
	var t_start: int = 0
	## Ankunft der ersten Fahrt.
	var t_ankunft: int = 0
	## Abgelieferte TEU des Spielers, nie `ladung_teu` des Schiffs: Dort steht schon die Rückladung.
	var menge_teu: int = 0
	## Kasse als Rohbetrag.
	var kasse_roh: int = 0
	## Summe der Hauptbuch-Zeilen der Art Erlös als Rohbetrag.
	var erloes_roh: int = 0
	## Erlöse der laufenden Periode als Rohbetrag; 0 heißt, der Erlös steckt schon in der Kasse.
	var erloes_periode_roh: int = 0

	## `true`, wenn die Werte eine abgeschlossene erste Fahrt beschreiben (GDD Edge Cases).
	func fahrt_fertig() -> bool:
		return schiff > 0 and t_start >= 0 and t_ankunft > t_start and menge_teu > 0


## Die Werte der ersten Fahrt. Der Ablauf ruft das genau einmal.
func werte() -> Werte:
	return Werte.new()


## Szene „Bereit“: Übersicht, das Schiff [param schiff] steht am Ort zur Zeit [param t_s]. Noch keine Kamerafahrt.
func bereit_zeigen(_schiff: int, _t_s: int) -> void:
	pass


## Beginn der Eröffnungsfahrt: Die Karte fährt auf [param hafen_a] und [param hafen_b].
func beginnen(_schiff: int, _hafen_a: int, _hafen_b: int) -> void:
	pass


## Die gezeigte Zeit [param t_s]; sie läuft nie rückwärts.
func zeit_zeigen(_t_s: int) -> void:
	pass


## Umschlag am Hafen [param hafen] in [param richtung] ([constant LADEN] oder [constant LOESCHEN]): Von
## [param menge_teu] ist der Anteil [param anteil_pm] in Promille geschafft.
func umschlag_zeigen(_hafen: int, _richtung: StringName, _anteil_pm: int, _menge_teu: int) -> void:
	pass


## Der fertige Betrag [param betrag] (etwa „6 300“, ohne „+“) steht am Hafen [param hafen].
func erloes_zeigen(_hafen: int, _betrag: String) -> void:
	pass


## Ende der Eröffnungsfahrt: Die Karte fährt zurück in die Übersicht.
func fahrt_beenden() -> void:
	pass


## `true`, wenn das Band „Probe im Browser“ steht, also nur im Tab mit Speicher.
func band_vorhanden() -> bool:
	return false


## Hebt das Band hervor und legt die Abdeckung über die Karte (Szene E5, GDD Regel 5).
func band_zeigen() -> void:
	pass


## Beendet Hervorhebung und Sperre am Ende von Teil 1.
func beenden() -> void:
	pass
