## Lageprüfungen des Bauwerkzeugs (Weltdaten Story 019, GDD Formeln Variablen A, B, K und
## `sehne_min`, Edge Cases „Hafenabstand“ und „Referenzraum“). Läuft nur beim Bauen, nie auf dem
## Gerät.
##
## Reine Ganzzahlrechnung, ohne Zustand und ohne Dateizugriff. Die Funktionen sammeln alle
## Verstöße; der Lauf (Story 022) macht aus einem nichtleeren LageErgebnis den Abbruch.
## Paare sind `Vector2i(min, max)` der Hafenkennungen, Punkte `Vector2i` in dp im
## Referenzraum 390 × 844.
class_name LagePruefung
extends RefCounted

## Art eines Hafenabstand-Verstoßes.
const ART_ABSTAND: String = "hafenabstand"
## Art eines Verstoßes gegen den Referenzraum bei einer Hafenlage.
const ART_HAFEN: String = "hafen_ausserhalb"
## Art eines Verstoßes gegen den Referenzraum bei einem Verbindungspunkt.
const ART_VERBINDUNG: String = "verbindungspunkt_ausserhalb"
## Art eines Verstoßes gegen den Kontrollpunkt-Bereich.
const ART_KONTROLLPUNKT: String = "kontrollpunkt_ausserhalb"

## Größter x-Wert im Referenzraum (kleinster ist 0).
const RAUM_X_MAX: int = 390
## Größter y-Wert im Referenzraum (kleinster ist 0).
const RAUM_Y_MAX: int = 844
## Bereich des Kontrollpunkts: x von bis, y von bis.
const K_X_MIN: int = -250
const K_X_MAX: int = 650
const K_Y_MIN: int = -200
const K_Y_MAX: int = 1100


## Ein einzelner Verstoß mit allen Angaben, die die Meldung braucht.
class LageVerstoss:
	extends RefCounted
	## Eine der Konstanten `ART_*` von `LagePruefung`.
	var art: String = ""
	## Betroffene Häfen: bei Abstand das Paar (min, max), bei einer Hafenlage die Kennung, bei
	## Verbindungs- und Kontrollpunkt das Paar des Bogens.
	var haefen: Array[int] = []
	## Der Punkt außerhalb (nicht bei Abstand).
	var punkt: Vector2i = Vector2i.ZERO
	## Quadrat des gefundenen Abstands in dp² (nur Abstand).
	var abstand_quadrat: int = 0
	## Kleinster erlaubter Abstand in dp (nur Abstand).
	var sehne_min: int = 0

	## Meldetext mit Hafen, Paar oder Punkt.
	func text() -> String:
		match art:
			ART_ABSTAND:
				return "Hafenabstand: Paar %d-%d, Abstand² %d < sehne_min² %d (sehne_min %d)" % [
					haefen[0], haefen[1], abstand_quadrat, sehne_min * sehne_min, sehne_min]
			ART_HAFEN:
				return "Referenzraum: Hafen %d, Punkt (%d, %d) außerhalb x 0 bis %d, y 0 bis %d" % [
					haefen[0], punkt.x, punkt.y, RAUM_X_MAX, RAUM_Y_MAX]
			ART_VERBINDUNG:
				return "Referenzraum: Verbindungspunkt des Paars %d-%d, Punkt (%d, %d) außerhalb x 0 bis %d, y 0 bis %d" % [
					haefen[0], haefen[1], punkt.x, punkt.y, RAUM_X_MAX, RAUM_Y_MAX]
			ART_KONTROLLPUNKT:
				return "Kontrollpunkt des Paars %d-%d, Punkt (%d, %d) außerhalb x %d bis %d, y %d bis %d" % [
					haefen[0], haefen[1], punkt.x, punkt.y, K_X_MIN, K_X_MAX, K_Y_MIN, K_Y_MAX]
		return "Unbekannte Art: %s" % art


## LageErgebnis einer Prüfung.
class LageErgebnis:
	extends RefCounted
	## Alle gefundenen Verstöße, leer = bestanden.
	var verstoesse: Array[LageVerstoss] = []

	## Wahr ohne Verstoß.
	func bestanden() -> bool:
		return verstoesse.is_empty()


## Prüft jedes Hafenpaar auf einen Abstand von mindestens `sehne_min` dp. `haefen` ist
## Kennung -> Vector2i. Gerechnet wird im Quadrat ohne Wurzel (dx² + dy² gegen sehne_min²), damit
## die Grenze exakt ist: 39 dp fällt durch, 40 dp besteht. Paare in aufsteigender Reihenfolge.
static func hafenabstand_pruefen(haefen: Dictionary, sehne_min: int) -> LageErgebnis:
	var erg: LageErgebnis = LageErgebnis.new()
	var ids: Array[int] = []
	ids.assign(haefen.keys())
	ids.sort()
	var grenze: int = sehne_min * sehne_min
	for i: int in range(ids.size()):
		for j: int in range(i + 1, ids.size()):
			var d: Vector2i = (haefen[ids[j]] as Vector2i) - (haefen[ids[i]] as Vector2i)
			var quadrat: int = d.x * d.x + d.y * d.y
			if quadrat >= grenze:
				continue
			var v: LageVerstoss = LageVerstoss.new()
			v.art = ART_ABSTAND
			v.haefen = [ids[i], ids[j]]
			v.abstand_quadrat = quadrat
			v.sehne_min = sehne_min
			erg.verstoesse.append(v)
	return erg


## Prüft Hafenlagen und Verbindungspunkte gegen den Referenzraum (x 0 bis 390, y 0 bis 844) und
## Kontrollpunkte gegen ihren Bereich (x −250 bis 650, y −200 bis 1100); die Grenzen gehören
## dazu. `haefen` ist Kennung -> Vector2i. `boegen` ist Paar (Vector2i) -> Array aus einem oder
## zwei Bögen, jeder `Array[Vector2i]` [A, K, B]. Bei zwei Bögen ist B des ersten der
## Verbindungspunkt. Reihenfolge: Häfen nach Kennung, dann Paare aufsteigend.
static func referenzraum_pruefen(haefen: Dictionary, boegen: Dictionary) -> LageErgebnis:
	var erg: LageErgebnis = LageErgebnis.new()
	var ids: Array[int] = []
	ids.assign(haefen.keys())
	ids.sort()
	for id: int in ids:
		var p: Vector2i = haefen[id] as Vector2i
		if not _im_raum(p):
			erg.verstoesse.append(_verstoss(ART_HAFEN, [id], p))
	var paare: Array = boegen.keys()
	paare.sort_custom(_paar_vor)
	for q: Variant in paare:
		var paar: Vector2i = q as Vector2i
		var liste: Array = boegen[paar] as Array
		for n: int in range(liste.size()):
			var bogen: Array = liste[n] as Array
			var k: Vector2i = bogen[1] as Vector2i
			if not _im_k_bereich(k):
				erg.verstoesse.append(_verstoss(ART_KONTROLLPUNKT, [paar.x, paar.y], k))
			if n < liste.size() - 1:
				var v: Vector2i = bogen[2] as Vector2i
				if not _im_raum(v):
					erg.verstoesse.append(_verstoss(ART_VERBINDUNG, [paar.x, paar.y], v))
	return erg


static func _im_k_bereich(p: Vector2i) -> bool:
	return p.x >= K_X_MIN and p.x <= K_X_MAX and p.y >= K_Y_MIN and p.y <= K_Y_MAX


static func _im_raum(p: Vector2i) -> bool:
	return p.x >= 0 and p.x <= RAUM_X_MAX and p.y >= 0 and p.y <= RAUM_Y_MAX


static func _verstoss(art: String, haefen: Array[int], punkt: Vector2i) -> LageVerstoss:
	var v: LageVerstoss = LageVerstoss.new()
	v.art = art
	v.haefen = haefen
	v.punkt = punkt
	return v


static func _paar_vor(a: Vector2i, b: Vector2i) -> bool:
	return a.x < b.x or (a.x == b.x and a.y < b.y)
