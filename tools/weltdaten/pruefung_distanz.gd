## Distanzprüfungen des Bauwerkzeugs (Weltdaten Story 015, GDD Formeln Toleranzband und
## Dreiecksregel, Regeln 9 und 12). Läuft nur beim Bauen, nie auf dem Gerät.
##
## Reine Ganzzahlrechnung, ohne Zustand und ohne Dateizugriff. Die Funktionen sammeln alle
## Verstöße; der Lauf (Story 022) macht aus einem nichtleeren DistanzErgebnis den Abbruch. Beide
## Regeln gelten ohne Vorrang und ohne Ausnahme. Paare sind `Vector2i(min, max)` der
## Hafenkennungen; `distanz` in sm, `kartenlaenge` in 0,01 dp.
class_name PruefungDistanz
extends RefCounted

## Art eines Toleranzband-Verstoßes.
const ART_BAND: String = "toleranzband"
## Art eines Dreiecksregel-Verstoßes.
const ART_DREIECK: String = "dreiecksregel"
## Art einer fehlenden Distanz oder Länge.
const ART_FEHLT: String = "fehlt"


## Ein einzelner Verstoß mit allen Angaben, die die Meldung braucht.
class DistanzVerstoss:
	extends RefCounted
	## Eine der Konstanten `ART_*` von `PruefungDistanz`.
	var art: String = ""
	## Betroffene Häfen: bei Band und Fehlt das Paar (min, max), beim Dreieck a, b, c
	## (a–c ist die zu lange Direktstrecke, b der Zwischenhafen).
	var haefen: Array[int] = []
	## Geprüfte Distanz in sm (Band) oder d(a, c) (Dreieck).
	var distanz: int = 0
	## Kartenlänge in 0,01 dp (nur Band).
	var kartenlaenge: int = 0
	## Kleinste erlaubte Distanz in sm (untere Bandgrenze aufgerundet, nur Band).
	var band_von: int = 0
	## Größte erlaubte Distanz in sm (obere Bandgrenze abgerundet, nur Band).
	var band_bis: int = 0
	## d(a, b) + d(b, c) (nur Dreieck).
	var summe: int = 0

	## Meldetext mit Paar, Länge und Bereich beziehungsweise den drei Häfen und beiden Summen.
	func text() -> String:
		match art:
			ART_BAND:
				return "Toleranzband: Paar %d-%d, Länge %d, distanz %d außerhalb %d bis %d" % [
					haefen[0], haefen[1], kartenlaenge, distanz, band_von, band_bis]
			ART_DREIECK:
				return "Dreiecksregel: Häfen %d, %d, %d: d(%d,%d) = %d > d(%d,%d) + d(%d,%d) = %d" % [
					haefen[0], haefen[1], haefen[2], haefen[0], haefen[2], distanz,
					haefen[0], haefen[1], haefen[1], haefen[2], summe]
		return "Fehlt: %s" % str(haefen)


## DistanzErgebnis einer Prüfung.
class DistanzErgebnis:
	extends RefCounted
	## Alle gefundenen Verstöße, leer = bestanden.
	var verstoesse: Array[DistanzVerstoss] = []
	## Zahl der durchgeführten Prüfungen (Ausgabe `dreiecke_geprueft`, nur Dreiecksregel).
	var dreiecke_geprueft: int = 0

	## Wahr ohne Verstoß.
	func bestanden() -> bool:
		return verstoesse.is_empty()


## Wahr, wenn `distanz` im Band zur `kartenlaenge` liegt:
## (1000 − toleranz_pm) · sm_je_dp · laenge ≤ 100000 · distanz ≤ (1000 + toleranz_pm) · sm_je_dp · laenge.
static func im_band(distanz: int, kartenlaenge: int, toleranz_pm: int, sm_je_dp: int) -> bool:
	var unten: int = (1000 - toleranz_pm) * sm_je_dp * kartenlaenge
	var oben: int = (1000 + toleranz_pm) * sm_je_dp * kartenlaenge
	return unten <= 100000 * distanz and 100000 * distanz <= oben


## Prüft jedes Paar aus `distanzen` (Vector2i -> sm) gegen seine Länge in `laengen`
## (Vector2i -> 0,01 dp). Paare in aufsteigender Reihenfolge. Fehlt die Länge, ist das ein
## Verstoß der Art `fehlt`. Der Bereich der Meldung nennt die kleinste und größte erlaubte ganze Distanz.
static func toleranzband_pruefen(distanzen: Dictionary, laengen: Dictionary, toleranz_pm: int, sm_je_dp: int) -> DistanzErgebnis:
	var erg: DistanzErgebnis = DistanzErgebnis.new()
	var paare: Array = distanzen.keys()
	paare.sort_custom(_paar_vor)
	for p: Variant in paare:
		var paar: Vector2i = p as Vector2i
		var v: DistanzVerstoss = DistanzVerstoss.new()
		v.haefen = [paar.x, paar.y]
		v.distanz = distanzen[paar] as int
		if not laengen.has(paar):
			v.art = ART_FEHLT
			erg.verstoesse.append(v)
			continue
		var laenge: int = laengen[paar] as int
		if im_band(v.distanz, laenge, toleranz_pm, sm_je_dp):
			continue
		v.art = ART_BAND
		v.kartenlaenge = laenge
		v.band_von = _div_auf(sm_je_dp * laenge * (1000 - toleranz_pm), 100000)
		v.band_bis = (sm_je_dp * laenge * (1000 + toleranz_pm)) / 100000
		erg.verstoesse.append(v)
	_laengen_ohne_distanz(erg, distanzen, laengen)
	return erg


## Meldet jedes Paar mit Länge, aber ohne Distanz als Verstoß der Art `fehlt`.
static func _laengen_ohne_distanz(erg: DistanzErgebnis, distanzen: Dictionary, laengen: Dictionary) -> void:
	var paare: Array = laengen.keys()
	paare.sort_custom(_paar_vor)
	for p: Variant in paare:
		var paar: Vector2i = p as Vector2i
		if distanzen.has(paar):
			continue
		var v: DistanzVerstoss = DistanzVerstoss.new()
		v.art = ART_FEHLT
		v.haefen = [paar.x, paar.y]
		erg.verstoesse.append(v)


## Prüft d(a, c) ≤ d(a, b) + d(b, c) für alle paarweise verschiedenen Häfen. `haefen` sind die
## Kennungen, `distanzen` Vector2i(min, max) -> sm. Je ungeordnetem Paar (a, c) und jedem
## Zwischenhafen b zählt eine Prüfung: 660 bei 12 Häfen, 6900 bei 25. Fehlt ein Paar, entsteht
## ein Verstoß der Art `fehlt` je fehlendem Paar (einmal), und die betroffenen Dreiecke
## werden nicht gezählt.
static func dreiecksregel_pruefen(haefen: Array[int], distanzen: Dictionary) -> DistanzErgebnis:
	var erg: DistanzErgebnis = DistanzErgebnis.new()
	var ids: Array[int] = haefen.duplicate()
	ids.sort()
	var gemeldet: Dictionary = {}
	for i: int in range(ids.size()):
		for j: int in range(i + 1, ids.size()):
			var ac: Vector2i = Vector2i(ids[i], ids[j])
			if not distanzen.has(ac):
				_fehlt_melden(erg, gemeldet, ac)
				continue
			for k: int in range(ids.size()):
				if k != i and k != j:
					_dreieck_pruefen(erg, gemeldet, distanzen, ids[i], ids[k], ids[j])
	return erg


## Prüft ein Dreieck: direkte Strecke a–c gegen den Umweg über b. Fehlt ein Paar, meldet es
## `_fehlt_melden` und zählt das Dreieck nicht.
static func _dreieck_pruefen(erg: DistanzErgebnis, gemeldet: Dictionary, distanzen: Dictionary, a: int, b: int, c: int) -> void:
	var ab: Vector2i = Vector2i(mini(a, b), maxi(a, b))
	var bc: Vector2i = Vector2i(mini(b, c), maxi(b, c))
	var vollstaendig: bool = true
	for paar: Vector2i in [ab, bc]:
		if not distanzen.has(paar):
			_fehlt_melden(erg, gemeldet, paar)
			vollstaendig = false
	if not vollstaendig:
		return
	erg.dreiecke_geprueft += 1
	var summe: int = (distanzen[ab] as int) + (distanzen[bc] as int)
	var direkt: int = distanzen[Vector2i(a, c)] as int
	if direkt > summe:
		var v: DistanzVerstoss = DistanzVerstoss.new()
		v.art = ART_DREIECK
		v.haefen = [a, b, c]
		v.distanz = direkt
		v.summe = summe
		erg.verstoesse.append(v)


static func _fehlt_melden(erg: DistanzErgebnis, gemeldet: Dictionary, paar: Vector2i) -> void:
	if gemeldet.has(paar):
		return
	gemeldet[paar] = true
	var v: DistanzVerstoss = DistanzVerstoss.new()
	v.art = ART_FEHLT
	v.haefen = [paar.x, paar.y]
	erg.verstoesse.append(v)


static func _paar_vor(a: Vector2i, b: Vector2i) -> bool:
	return a.x < b.x or (a.x == b.x and a.y < b.y)


## Ganzzahl-Division, aufgerundet (für positive Werte).
static func _div_auf(zaehler: int, nenner: int) -> int:
	return (zaehler + nenner - 1) / nenner
