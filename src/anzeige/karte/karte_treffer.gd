## Treffer eines Tipps auf der Karte (Karte Regel 15, Formel `treffer`; Edge Cases „Daten“, „zwei Häfen im Trefferradius“,
## Kerbe über Rumpf, zwei Kerben; ADR-0007 §1 und §7; Story karte/008).
##
## Reine Rechnung auf dem gezeichneten Bild: Häfen, Linien und Rümpfe kommen aus der Zeichenliste des Bildes, in dem der Tipp
## endet; Brennpunkte und Kerben aus den Quellen zu dessen Snapshot. Vorrang: Kerbe (0) > Brennpunkt (1) > Hafen (2) >
## eigene Linie (3) > fremde Linie (4) > leer. Der Kreis `r_hafen` um einen Hafenkern gehört dem Hafen: Liegt der Tipp darin,
## zählen nur Brennpunkt am Hafen und Hafen (der nähere Hafen, bei Gleichstand die kleinere Kennung). Außerhalb aller
## Hafenkreise zählen Kerben (alle im Radius in einer Meldung), dann Linien über ihre Punktfolge und ihre Rümpfe. Ein Rumpf
## ohne Linie zählt als Punkt am nächsten Hafen. Ein Hafen ohne Lage steht nicht in der Zeichenliste und wird nie getroffen.
class_name KarteTreffer
extends RefCounted

const RANG_KERBE: int = 0
const RANG_BRENNPUNKT: int = 1
const RANG_HAFEN: int = 2
const RANG_EIGENE_LINIE: int = 3
const RANG_FREMDE_LINIE: int = 4


## Eine Kerbe: Mitte des V-Knicks im Referenzraum und Kennung (Log-Position des Eintrags).
class Kerbe extends RefCounted:
	var mitte: Vector2 = Vector2.ZERO
	var kennung: int = 0

	## Kerbe mit Mitte [param m] und Kennung [param k].
	static func neu(m: Vector2, k: int) -> Kerbe:
		var e: Kerbe = Kerbe.new()
		e.mitte = m
		e.kennung = k
		return e


## Eingaben der Bewertung, alle Lagen in Bild-dp außer den Kerben.
class Ziele extends RefCounted:
	## Hafen → Lage des Kerns.
	var haefen: Dictionary[int, Vector2] = {}
	## Linie → Punktfolgen (je Abschnitt eine Polylinie), wie gezeichnet.
	var linien: Dictionary[int, Array] = {}
	## Linien des Spielers.
	var eigene: Dictionary[int, bool] = {}
	## Rümpfe: Lage und Linie (0 ohne Linie).
	var ruempfe: Array[Vector2] = []
	var rumpf_linien: PackedInt64Array = PackedInt64Array()
	## Häfen und Linien mit Brennpunkt.
	var brennpunkt_haefen: Dictionary[int, bool] = {}
	var brennpunkt_linien: Dictionary[int, bool] = {}
	## Kerben mit Mitte in Bild-dp.
	var kerben: Array[Kerbe] = []


## Ergebnis: Art (Konstante `Karte.TREFFER_*`) und Kennungen (bei `leer` leer, bei `kerbe` alle getroffenen, bei
## `brennpunkt` `[kennung, ort]` mit `ort` [constant Karte.BRENNPUNKT_ORT_HAFEN] oder [constant Karte.BRENNPUNKT_ORT_LINIE]).
class Ergebnis extends RefCounted:
	var art: StringName = &"leer"
	var kennungen: PackedInt64Array = PackedInt64Array()


## Baut die Ziele aus der Zeichenliste [param liste]: Hafenkerne (Ebene 5), Linien (Ebenen 3 und 4) und Rümpfe (Ebenen 7 bis
## 9, ohne Heckwellen). [param schiff_linie] ist `func(schiff: int) -> int` (0 ohne Linie). Kerben im Referenzraum gehen
## über [param transform] ins Bild.
static func ziele_aus(liste: Zeichenliste, schiff_linie: Callable, brennpunkt_haefen: PackedInt64Array,
		brennpunkt_linien: PackedInt64Array, kerben: Array[Kerbe], transform: KarteTransform) -> Ziele:
	var z: Ziele = Ziele.new()
	var gesehen: Dictionary[int, bool] = {}
	for e: Zeichenliste.Eintrag in liste.eintraege():
		match e.ebene:
			Zeichenliste.EBENE_HAFEN:
				if e.form == Zeichenliste.FORM_KREIS and not e.punkte.is_empty():
					z.haefen[e.quelle] = e.punkte[0]
			Zeichenliste.EBENE_EIGENE_ROUTEN, Zeichenliste.EBENE_FREMDE_LINIEN:
				if e.form != Zeichenliste.FORM_LINIE:
					continue
				if not z.linien.has(e.quelle):
					z.linien[e.quelle] = []
				z.linien[e.quelle].append(e.punkte)
				z.eigene[e.quelle] = e.ebene == Zeichenliste.EBENE_EIGENE_ROUTEN
			Zeichenliste.EBENE_STEHENDE_RUEMPFE, Zeichenliste.EBENE_FAHRENDE_FREMDE, Zeichenliste.EBENE_FAHRENDE_EIGENE:
				# Die Heckwelle liegt vor ihrem Rumpf in der Liste und trägt dieselbe Quelle: der letzte Eintrag zählt.
				if e.form != Zeichenliste.FORM_RUMPF or e.punkte.is_empty():
					continue
				var schiff: int = e.quelle & (EbeneRumpf.EIGENE_OBEN - 1)
				var linie: int = schiff_linie.call(schiff) as int if schiff_linie.is_valid() else 0
				if gesehen.has(schiff):
					z.ruempfe[z.ruempfe.size() - 1] = e.punkte[0]
					continue
				gesehen[schiff] = true
				z.ruempfe.append(e.punkte[0])
				z.rumpf_linien.append(linie)
	for h: int in brennpunkt_haefen:
		z.brennpunkt_haefen[h] = true
	for l: int in brennpunkt_linien:
		z.brennpunkt_linien[l] = true
	for k: Kerbe in kerben:
		z.kerben.append(Kerbe.neu(transform.nach_bild(k.mitte) if transform != null else k.mitte, k.kennung))
	return z


## Bewertet einen Tipp an [param p] (Bild-dp) gegen [param z] mit den Radien `r_hafen` und `r_linie` aus [param w].
static func bewerten(p: Vector2, z: Ziele, w: KarteWerte) -> Ergebnis:
	var erg: Ergebnis = Ergebnis.new()
	# 1. Hafenkreis: nur die Ziele des näheren Hafens.
	var hafen: int = _naechster_hafen(p, z, w.r_hafen)
	if hafen != 0:
		return _hafen_ergebnis(hafen, z)
	# 2. Kerben im Radius: alle in einer Meldung, aufsteigend nach Log-Position.
	var kerben: Array[int] = []
	for k: Kerbe in z.kerben:
		if p.distance_to(k.mitte) <= w.r_hafen:
			kerben.append(k.kennung)
	if not kerben.is_empty():
		kerben.sort()
		erg.art = Karte.TREFFER_KERBE
		erg.kennungen = PackedInt64Array(kerben)
		return erg
	# 3. Linien über ihre Punktfolge und ihre Rümpfe; Rümpfe ohne Linie treffen den nächsten Hafen.
	var bester: Array = []
	for linie: int in z.linien:
		var d: float = INF
		for punkte: PackedVector2Array in z.linien[linie]:
			d = minf(d, abstand_zur_polylinie(p, punkte))
		bester = _besser(bester, [_linien_rang(linie, z), d, linie, Karte.BRENNPUNKT_ORT_LINIE], d <= w.r_linie)
	for i: int in z.ruempfe.size():
		var d: float = p.distance_to(z.ruempfe[i])
		if d > w.r_linie:
			continue
		var linie: int = z.rumpf_linien[i]
		if linie != 0:
			bester = _besser(bester, [_linien_rang(linie, z), d, linie, Karte.BRENNPUNKT_ORT_LINIE], true)
		else:
			var h: int = _naechster_hafen(z.ruempfe[i], z, INF)
			if h != 0:
				var rang: int = RANG_BRENNPUNKT if z.brennpunkt_haefen.has(h) else RANG_HAFEN
				bester = _besser(bester, [rang, d, h, Karte.BRENNPUNKT_ORT_HAFEN], true)
	if bester.is_empty():
		return erg
	var r: int = bester[0]
	var kennung: int = bester[2]
	match r:
		RANG_BRENNPUNKT:
			erg.art = Karte.TREFFER_BRENNPUNKT
		RANG_HAFEN:
			erg.art = Karte.TREFFER_HAFEN
		RANG_EIGENE_LINIE:
			erg.art = Karte.TREFFER_EIGENE_LINIE
		_:
			erg.art = Karte.TREFFER_FREMDE_LINIE
	erg.kennungen = PackedInt64Array([kennung, bester[3]]) if r == RANG_BRENNPUNKT else PackedInt64Array([kennung])
	return erg


## Kleinster Abstand von [param p] zur Polylinie [param punkte]; bei einem Punkt der Abstand zu ihm, leer `INF`.
static func abstand_zur_polylinie(p: Vector2, punkte: PackedVector2Array) -> float:
	if punkte.is_empty():
		return INF
	if punkte.size() == 1:
		return p.distance_to(punkte[0])
	var d: float = INF
	for i: int in range(1, punkte.size()):
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, punkte[i - 1], punkte[i])))
	return d


static func _linien_rang(linie: int, z: Ziele) -> int:
	if z.brennpunkt_linien.has(linie):
		return RANG_BRENNPUNKT
	return RANG_EIGENE_LINIE if z.eigene.get(linie, false) else RANG_FREMDE_LINIE


# Kleinster Kandidat nach (rang, d, kennung); [param neu] ist [rang, d, kennung, ort] (Ort des Brennpunkts, sonst ohne
# Bedeutung).
static func _besser(bisher: Array, neu: Array, gilt: bool) -> Array:
	if not gilt:
		return bisher
	if bisher.is_empty():
		return neu
	if neu[0] != bisher[0]:
		return neu if neu[0] < bisher[0] else bisher
	if not is_equal_approx(neu[1], bisher[1]):
		return neu if neu[1] < bisher[1] else bisher
	return neu if neu[2] < bisher[2] else bisher


static func _naechster_hafen(p: Vector2, z: Ziele, radius: float) -> int:
	var bester: int = 0
	var bester_d: float = INF
	for h: int in z.haefen:
		var d: float = p.distance_to(z.haefen[h])
		if d > radius:
			continue
		if bester == 0 or d < bester_d - 0.0001 or (absf(d - bester_d) <= 0.0001 and h < bester):
			bester = h
			bester_d = d
	return bester


static func _hafen_ergebnis(hafen: int, z: Ziele) -> Ergebnis:
	var erg: Ergebnis = Ergebnis.new()
	if z.brennpunkt_haefen.has(hafen):
		erg.art = Karte.TREFFER_BRENNPUNKT
		erg.kennungen = PackedInt64Array([hafen, Karte.BRENNPUNKT_ORT_HAFEN])
	else:
		erg.art = Karte.TREFFER_HAFEN
		erg.kennungen = PackedInt64Array([hafen])
	return erg
