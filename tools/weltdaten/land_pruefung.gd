## Land-Kollision der Bögen im Bauwerkzeug (Weltdaten Story 017, GDD Edge Case „Wenn ein Bogen
## über Land führt“, AC-06). Läuft nur beim Bauen, nie auf dem Gerät.
##
## Jeder Bogen wird in `segmente` Strecken zerlegt. Jede Strecke wird an den Kreisen mit
## `hafen_freiraum` um die beiden Häfen des Paars abgeschnitten; liegt sie ganz im Kreis, entfällt
## sie. Jeder Rest verstößt, wenn er eine Kante des Umrisses schneidet oder berührt, oder, ohne
## Kantenkontakt, ganz im Umriss liegt. Die Funktionen sammeln alle Verstöße; der Lauf (Story 022)
## macht aus einem nichtleeren LandErgebnis den Abbruch.
##
## Rechnung in IEEE-754-Double, nur + - * / und sqrt, feste Reihenfolge. Kein `Vector2` (Single).
## Der Kreisrand gehört zum Rest: Ein Rest, der den Umriss genau am Kreisrand berührt, verstößt.
## Reste ohne Länge (Punkte) bleiben unbeachtet.
class_name LandPruefung
extends RefCounted

## Art: der Rest schneidet oder berührt eine Kante des Umrisses.
const ART_KANTE: String = "land_kante"
## Art: der Rest liegt ganz im Umriss.
const ART_IM_UMRISS: String = "land_im_umriss"


## Ein einzelner Verstoß mit allen Angaben, die die Meldung braucht.
class LandVerstoss:
	extends RefCounted
	## Eine der Konstanten `ART_*` von `LandPruefung`.
	var art: String = ""
	## Das Paar (min, max) der Hafenkennungen.
	var paar: Vector2i = Vector2i.ZERO
	## Name der Landmasse.
	var landmasse: String = ""
	## Index des Bogens im Pfad des Paars (0 oder 1).
	var bogen_index: int = 0
	## Index der Strecke im zerlegten Bogen.
	var strecke: int = 0

	## Meldetext mit Paar und Landmasse.
	func text() -> String:
		var was: String = "schneidet oder berührt die Küste" if art == ART_KANTE else "liegt im Land"
		return "Land: Paar %d-%d, Bogen %d, Strecke %d %s der Landmasse \"%s\"" % [
			paar.x, paar.y, bogen_index, strecke, was, landmasse]


## Ergebnis einer Prüfung.
class LandErgebnis:
	extends RefCounted
	## Alle gefundenen Verstöße, leer = bestanden.
	var verstoesse: Array[LandVerstoss] = []

	## Wahr ohne Verstoß.
	func bestanden() -> bool:
		return verstoesse.is_empty()


## Prüft alle Bögen aller Paare gegen alle Umrisse. `umrisse` ist ein Array aus Umriss-
## Dictionaries (siehe `Umriss`, schon von `Umriss.umriss_pruefen` angenommen). `haefen` ist
## Kennung -> Vector2i. `boegen` ist Paar (Vector2i(min, max)) -> Array aus einem oder zwei
## Bögen, jeder `Array[Vector2i]` [A, K, B]. `freiraum` ist `hafen_freiraum` in dp. Reihenfolge:
## Paare aufsteigend, je Paar Bogen, Umriss, Strecke.
static func boegen_pruefen(umrisse: Array, haefen: Dictionary, boegen: Dictionary,
		segmente: int, freiraum: int) -> LandErgebnis:
	var erg: LandErgebnis = LandErgebnis.new()
	var paare: Array = boegen.keys()
	paare.sort_custom(_paar_vor)
	for q: Variant in paare:
		var paar: Vector2i = q as Vector2i
		var liste: Array = boegen[paar] as Array
		for n: int in range(liste.size()):
			var bogen: Array[Vector2i] = []
			bogen.assign(liste[n] as Array)
			for u: Variant in umrisse:
				erg.verstoesse.append_array(bogen_pruefen(u as Dictionary, bogen, paar,
						haefen[paar.x] as Vector2i, haefen[paar.y] as Vector2i, segmente, freiraum, n))
	return erg


## Prüft einen Bogen [A, K, B] des Paars gegen einen Umriss. `hafen_a` und `hafen_b` sind die
## Lagen der beiden Häfen des Paars. `bogen_index` dient nur der Meldung.
static func bogen_pruefen(umriss: Dictionary, bogen: Array[Vector2i], paar: Vector2i,
		hafen_a: Vector2i, hafen_b: Vector2i, segmente: int, freiraum: int,
		bogen_index: int = 0) -> Array[LandVerstoss]:
	var verstoesse: Array[LandVerstoss] = []
	var zug: PackedFloat64Array = Umriss.punktzug(umriss, segmente)
	var kasten: PackedFloat64Array = Umriss.kaesten(zug)
	var weg: PackedFloat64Array = Umriss.zerlegen(bogen, segmente)
	var name_wert: Variant = umriss.get(Umriss.NAME)
	var name: String = name_wert as String if typeof(name_wert) == TYPE_STRING else ""
	var r2: float = float(freiraum) * float(freiraum)
	for i: int in range(weg.size() / 2 - 1):
		var px: float = weg[2 * i]
		var py: float = weg[2 * i + 1]
		var dx: float = weg[2 * i + 2] - px
		var dy: float = weg[2 * i + 3] - py
		var reste: PackedFloat64Array = PackedFloat64Array([0.0, 1.0])
		reste = _kreis_abziehen(reste, px, py, dx, dy, float(hafen_a.x), float(hafen_a.y), r2)
		reste = _kreis_abziehen(reste, px, py, dx, dy, float(hafen_b.x), float(hafen_b.y), r2)
		var art: String = ""
		for k: int in range(reste.size() / 2):
			var ta: float = reste[2 * k]
			var tb: float = reste[2 * k + 1]
			if tb <= ta:
				continue
			var ax: float = px + ta * dx
			var ay: float = py + ta * dy
			var bx: float = px + tb * dx
			var by: float = py + tb * dy
			if _kontakt(zug, kasten, ax, ay, bx, by):
				art = ART_KANTE
			elif _im_umriss(zug, kasten, ax, ay):
				art = ART_IM_UMRISS
			if art != "":
				break
		if art == "":
			continue
		var v: LandVerstoss = LandVerstoss.new()
		v.art = art
		v.paar = paar
		v.landmasse = name
		v.bogen_index = bogen_index
		v.strecke = i
		verstoesse.append(v)
	return verstoesse


## Zieht das offene Innere eines Kreises (Mittelpunkt cx, cy, Radius² r2) von einer Liste
## geordneter, abgeschlossener Parameterintervalle [ta0, tb0, ta1, tb1, ...] der Strecke
## (px, py) + t * (dx, dy) ab. Der Kreisrand bleibt im Rest.
static func _kreis_abziehen(intervalle: PackedFloat64Array, px: float, py: float, dx: float,
		dy: float, cx: float, cy: float, r2: float) -> PackedFloat64Array:
	var fx: float = px - cx
	var fy: float = py - cy
	var a: float = dx * dx + dy * dy
	var c: float = fx * fx + fy * fy - r2
	var t1: float = 0.0
	var t2: float = 0.0
	if a == 0.0:
		if c >= 0.0:
			return intervalle
		t1 = -1.0
		t2 = 2.0
	else:
		var b: float = 2.0 * (fx * dx + fy * dy)
		var disc: float = b * b - 4.0 * a * c
		if disc <= 0.0:
			return intervalle
		var w: float = sqrt(disc)
		t1 = (-b - w) / (2.0 * a)
		t2 = (-b + w) / (2.0 * a)
	var neu: PackedFloat64Array = PackedFloat64Array()
	for k: int in range(intervalle.size() / 2):
		var lo: float = intervalle[2 * k]
		var hi: float = intervalle[2 * k + 1]
		if t2 <= lo or t1 >= hi:
			neu.append(lo)
			neu.append(hi)
			continue
		if t1 > lo:
			neu.append(lo)
			neu.append(t1)
		if t2 < hi:
			neu.append(t2)
			neu.append(hi)
	return neu


## Wahr, wenn die Strecke a-b eine Kante des geschlossenen Punktzugs schneidet oder berührt. [param kasten] sind die
## [method Umriss.kaesten] des Zugs; Blöcke, deren Kasten die Strecke nicht erreicht, fallen vorab weg.
static func _kontakt(zug: PackedFloat64Array, kasten: PackedFloat64Array, ax: float, ay: float, bx: float,
		by: float) -> bool:
	var n: int = zug.size() / 2 - 1
	for k: int in range(kasten.size() / 4):
		if kasten[4 * k] > maxf(ax, bx) or kasten[4 * k + 2] < minf(ax, bx) or kasten[4 * k + 1] > maxf(ay, by) \
				or kasten[4 * k + 3] < minf(ay, by):
			continue
		for j: int in range(k * Umriss.BLOCK, mini((k + 1) * Umriss.BLOCK, n)):
			var cx: float = zug[2 * j]
			var cy: float = zug[2 * j + 1]
			var ex: float = zug[2 * j + 2]
			var ey: float = zug[2 * j + 3]
			if cx == ex and cy == ey:
				continue
			var o1: float = _kreuz(ax, ay, bx, by, cx, cy)
			var o2: float = _kreuz(ax, ay, bx, by, ex, ey)
			var o3: float = _kreuz(cx, cy, ex, ey, ax, ay)
			var o4: float = _kreuz(cx, cy, ex, ey, bx, by)
			if _vz(o1) * _vz(o2) < 0 and _vz(o3) * _vz(o4) < 0:
				return true
			if o1 == 0.0 and _im_kasten(ax, ay, bx, by, cx, cy):
				return true
			if o2 == 0.0 and _im_kasten(ax, ay, bx, by, ex, ey):
				return true
			if o3 == 0.0 and _im_kasten(cx, cy, ex, ey, ax, ay):
				return true
			if o4 == 0.0 and _im_kasten(cx, cy, ex, ey, bx, by):
				return true
	return false


## Punkt im Umriss (Strahlverfahren, gerade Zahl Kreuzungen = außen). Setzt voraus, dass der
## Punkt auf keiner Kante liegt (vorher durch `_kontakt` ausgeschlossen). Blöcke aus [param kasten] ganz über oder unter
## dem Punkt kreuzen den Strahl nicht.
static func _im_umriss(zug: PackedFloat64Array, kasten: PackedFloat64Array, x: float, y: float) -> bool:
	var innen: bool = false
	var n: int = zug.size() / 2 - 1
	for k: int in range(kasten.size() / 4):
		if kasten[4 * k + 1] > y or kasten[4 * k + 3] < y:
			continue
		for j: int in range(k * Umriss.BLOCK, mini((k + 1) * Umriss.BLOCK, n)):
			var x1: float = zug[2 * j]
			var y1: float = zug[2 * j + 1]
			var x2: float = zug[2 * j + 2]
			var y2: float = zug[2 * j + 3]
			if (y1 > y) != (y2 > y):
				var sx: float = x1 + (y - y1) * (x2 - x1) / (y2 - y1)
				if x < sx:
					innen = not innen
	return innen


static func _kreuz(ax: float, ay: float, bx: float, by: float, cx: float, cy: float) -> float:
	return (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)


static func _vz(x: float) -> int:
	if x > 0.0:
		return 1
	if x < 0.0:
		return -1
	return 0


static func _im_kasten(ax: float, ay: float, bx: float, by: float, px: float, py: float) -> bool:
	return px >= minf(ax, bx) and px <= maxf(ax, bx) and py >= minf(ay, by) and py <= maxf(ay, by)


static func _paar_vor(a: Vector2i, b: Vector2i) -> bool:
	return a.x < b.x or (a.x == b.x and a.y < b.y)
