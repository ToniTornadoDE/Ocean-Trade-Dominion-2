## Bogenprüfungen des Bauwerkzeugs (Weltdaten Story 018, GDD Regel 11, Edge Cases „Knick“ und
## „Überlauf“, AC-07, AC-30, AC-09). Läuft nur beim Bauen, nie auf dem Gerät.
##
## Geprüft werden nur die gesetzten Bögen. Die Arbeitsregel „zwei Bögen nur, wo einer nicht
## reicht“ prüft das Werkzeug nicht. Ob zwei Bögen über Land führen, prüft `LandPruefung`; hier
## geht es um Anzahl, Knick und Überlauf. Die Funktionen sammeln alle Befunde; der Lauf
## (Story 022) macht aus Verstößen den Abbruch und gibt Warnungen aus.
##
## `boegen` ist Paar (`Vector2i(min, max)`) -> Array aus Bögen, jeder `Array[Vector2i]`
## [A, K, B]; bei zwei Bögen ist B des ersten der Verbindungspunkt. Winkel in Grad, Rechnung in
## IEEE-754-Double.
class_name BogenPruefung
extends RefCounted

## Art: mehr als zwei Bögen.
const ART_ZU_VIELE: String = "zu_viele_boegen"
## Art: Knick am Verbindungspunkt größer als `knick_max`.
const ART_KNICK: String = "knick"
## Art: ein Kontrollpunkt liegt auf dem Verbindungspunkt, die Richtung ist nicht definiert.
const ART_KONTROLLPUNKT_AUF_VERBINDUNG: String = "kontrollpunkt_auf_verbindungspunkt"
## Art: Ende des ersten und Anfang des zweiten Bogens fallen nicht zusammen.
const ART_VERBINDUNG_UNGLEICH: String = "verbindungspunkt_ungleich"
## Art (Warnung): Kontrollpunkt in Verlängerung der Strecke hinter einem Hafen.
const ART_UEBERLAUF: String = "ueberlauf"


## Ein Befund (Verstoß oder Warnung) mit allen Angaben, die die Meldung braucht.
class BogenBefund:
	extends RefCounted
	## Eine der Konstanten `ART_*` von `BogenPruefung`.
	var art: String = ""
	## Das Paar (min, max) der Hafenkennungen.
	var paar: Vector2i = Vector2i.ZERO
	## Anzahl der Bögen (nur `ART_ZU_VIELE`).
	var anzahl: int = 0
	## Abweichung in Grad (nur `ART_KNICK`).
	var winkel: float = 0.0
	## Erlaubte Abweichung in Grad (nur `ART_KNICK`).
	var knick_max: int = 0
	## Index des betroffenen Bogens im Pfad des Paars (nur Überlauf).
	var bogen_index: int = 0

	## Meldetext mit Paar und, wo es zählt, Winkel.
	func text() -> String:
		match art:
			ART_ZU_VIELE:
				return "Bögen: Paar %d-%d hat %d Bögen, erlaubt sind höchstens 2" % [paar.x, paar.y, anzahl]
			ART_KNICK:
				return "Knick: Paar %d-%d, Winkel %.2f Grad am Verbindungspunkt, knick_max %d" % [
					paar.x, paar.y, winkel, knick_max]
			ART_KONTROLLPUNKT_AUF_VERBINDUNG:
				return "Knick: Paar %d-%d, ein Kontrollpunkt liegt auf dem Verbindungspunkt, Winkel nicht definiert" % [
					paar.x, paar.y]
			ART_VERBINDUNG_UNGLEICH:
				return "Verbindungspunkt: Paar %d-%d, Ende des ersten und Anfang des zweiten Bogens sind verschieden" % [
					paar.x, paar.y]
			ART_UEBERLAUF:
				return "Überlauf: Paar %d-%d, Bogen %d, Kontrollpunkt in Verlängerung der Strecke hinter einem Hafen" % [
					paar.x, paar.y, bogen_index]
		return "Unbekannte Art: %s" % art


## Ergebnis einer Prüfung.
class BogenErgebnis:
	extends RefCounted
	## Alle Verstöße; nichtleer bricht den Build ab.
	var verstoesse: Array[BogenBefund] = []
	## Alle Warnungen; der Build läuft weiter.
	var warnungen: Array[BogenBefund] = []

	## Wahr ohne Verstoß (Warnungen zählen nicht).
	func bestanden() -> bool:
		return verstoesse.is_empty()


## Prüft, dass jedes Paar höchstens zwei Bögen hat. Ein oder zwei Bögen bestehen hier immer;
## Land prüft `LandPruefung`. Reihenfolge: Paare aufsteigend.
static func bogenzahl_pruefen(boegen: Dictionary) -> BogenErgebnis:
	var erg: BogenErgebnis = BogenErgebnis.new()
	for paar: Vector2i in _paare(boegen):
		var anzahl: int = (boegen[paar] as Array).size()
		if anzahl > 2:
			var b: BogenBefund = _befund(ART_ZU_VIELE, paar)
			b.anzahl = anzahl
			erg.verstoesse.append(b)
	return erg


## Prüft bei Paaren mit genau zwei Bögen den Knick am Verbindungspunkt: Die Richtung erster
## Kontrollpunkt -> Verbindungspunkt weicht von Verbindungspunkt -> zweiter Kontrollpunkt um
## höchstens `knick_max` Grad ab (genau `knick_max` besteht). Liegt ein Kontrollpunkt auf dem
## Verbindungspunkt, verstößt das Paar. Paare mit anderer Bogenzahl bleiben unbeachtet.
static func knick_pruefen(boegen: Dictionary, knick_max: int) -> BogenErgebnis:
	var erg: BogenErgebnis = BogenErgebnis.new()
	for paar: Vector2i in _paare(boegen):
		var liste: Array = boegen[paar] as Array
		if liste.size() != 2:
			continue
		var erster: Array = liste[0] as Array
		var zweiter: Array = liste[1] as Array
		var v: Vector2i = erster[2] as Vector2i
		if v != (zweiter[0] as Vector2i):
			erg.verstoesse.append(_befund(ART_VERBINDUNG_UNGLEICH, paar))
			continue
		var k1: Vector2i = erster[1] as Vector2i
		var k2: Vector2i = zweiter[1] as Vector2i
		if k1 == v or k2 == v:
			erg.verstoesse.append(_befund(ART_KONTROLLPUNKT_AUF_VERBINDUNG, paar))
			continue
		var d1: Vector2i = v - k1
		var d2: Vector2i = k2 - v
		var kreuz: float = float(d1.x) * float(d2.y) - float(d1.y) * float(d2.x)
		var punkt: float = float(d1.x) * float(d2.x) + float(d1.y) * float(d2.y)
		var winkel: float = rad_to_deg(absf(atan2(kreuz, punkt)))
		if winkel > float(knick_max):
			var b: BogenBefund = _befund(ART_KNICK, paar)
			b.winkel = winkel
			b.knick_max = knick_max
			erg.verstoesse.append(b)
	return erg


## Warnt bei einem Kontrollpunkt in Verlängerung der Strecke hinter einem Hafen: K liegt auf der
## Geraden durch A und B, aber jenseits von A (nur erster Bogen) oder jenseits von B (nur letzter
## Bogen). Der Verbindungspunkt zweier Bögen ist kein Hafen. Ganzzahlrechnung, exakt. K auf dem
## Endpunkt oder zwischen A und B ist gerade und warnt nicht. Kein Verstoß, nur Warnungen.
static func ueberlauf_pruefen(boegen: Dictionary) -> BogenErgebnis:
	var erg: BogenErgebnis = BogenErgebnis.new()
	for paar: Vector2i in _paare(boegen):
		var liste: Array = boegen[paar] as Array
		for n: int in range(liste.size()):
			var bogen: Array = liste[n] as Array
			var a: Vector2i = bogen[0] as Vector2i
			var k: Vector2i = bogen[1] as Vector2i
			var b: Vector2i = bogen[2] as Vector2i
			var s: Vector2i = b - a
			var ka: Vector2i = k - a
			if s == Vector2i.ZERO or s.x * ka.y - s.y * ka.x != 0:
				continue
			var hinter_a: bool = n == 0 and ka.x * s.x + ka.y * s.y < 0
			var kb: Vector2i = k - b
			var hinter_b: bool = n == liste.size() - 1 and kb.x * s.x + kb.y * s.y > 0
			if hinter_a or hinter_b:
				var w: BogenBefund = _befund(ART_UEBERLAUF, paar)
				w.bogen_index = n
				erg.warnungen.append(w)
	return erg


static func _befund(art: String, paar: Vector2i) -> BogenBefund:
	var b: BogenBefund = BogenBefund.new()
	b.art = art
	b.paar = paar
	return b


static func _paare(boegen: Dictionary) -> Array[Vector2i]:
	var paare: Array[Vector2i] = []
	paare.assign(boegen.keys())
	paare.sort_custom(_paar_vor)
	return paare


static func _paar_vor(a: Vector2i, b: Vector2i) -> bool:
	return a.x < b.x or (a.x == b.x and a.y < b.y)
