## Umriss-Zerlegung und -Prüfung des Bauwerkzeugs (Weltdaten Story 016, GDD Edge Case
## „Ein Umriss ist nicht geschlossen oder schneidet sich selbst“, ADR-0004). Läuft nie auf dem Gerät.
##
## Ein Umriss ist ein Dictionary mit `name` (String, die Landmasse) und `stuecke`
## (Array von Kurvenstücken). Ein Kurvenstück ist ein quadratischer Bézier-Bogen
## `Array[Vector2i]` [A, K, B] in dp. Eine gerade Kante hat K auf der Strecke, etwa in der
## Mitte. Das Ende jedes Stücks ist der Anfang des nächsten, das Ende des letzten der
## Anfang des ersten.
##
## Rechnung in IEEE-754-Double, nur + - * / und sqrt, feste Reihenfolge. Kein `Vector2` (Single).
## Punkte stehen flach in einem `PackedFloat64Array`: [x0, y0, x1, y1, ...].
class_name Umriss
extends RefCounted

## Schlüssel des Namens der Landmasse.
const NAME: String = "name"
## Schlüssel der Kurvenstücke.
const STUECKE: String = "stuecke"
## Strecken je Block der Vorauswahl nach Begrenzungskasten ([method kaesten]).
const BLOCK: int = 64


## Zerlegt ein Kurvenstück [A, K, B] in genau `segmente` Strecken. Liefert die `segmente + 1`
## Punkte (Punkt 0 ist A, der letzte B) flach als [x0, y0, x1, y1, ...]. Dieselben Punkte und
## dieselbe Rechnung wie `Geometrie.roh_laenge`, die Streckenlängen summieren sich also genau
## zu dessen Ergebnis. Bei `segmente` unter 1 oder einem Stück ohne drei Punkte meldet
## `push_error`, und das Ergebnis ist leer.
static func zerlegen(kurve: Array[Vector2i], segmente: int) -> PackedFloat64Array:
	var punkte: PackedFloat64Array = PackedFloat64Array()
	if segmente < 1 or kurve.size() != 3:
		push_error("Umriss.zerlegen: segmente >= 1 und drei Punkte [A, K, B] nötig")
		return punkte
	var ax: float = float(kurve[0].x)
	var ay: float = float(kurve[0].y)
	var kx: float = float(kurve[1].x)
	var ky: float = float(kurve[1].y)
	var bx: float = float(kurve[2].x)
	var by: float = float(kurve[2].y)
	punkte.append(ax)
	punkte.append(ay)
	for i: int in range(1, segmente + 1):
		var t: float = float(i) / float(segmente)
		var u: float = 1.0 - t
		var w0: float = u * u
		var w1: float = 2.0 * u * t
		var w2: float = t * t
		punkte.append(w0 * ax + w1 * kx + w2 * bx)
		punkte.append(w0 * ay + w1 * ky + w2 * by)
	return punkte


## Summe der Streckenlängen eines flachen Punktzugs, von vorn nach hinten addiert.
static func laenge(punkte: PackedFloat64Array) -> float:
	var summe: float = 0.0
	var n: int = punkte.size() / 2
	for i: int in range(1, n):
		var dx: float = punkte[2 * i] - punkte[2 * i - 2]
		var dy: float = punkte[2 * i + 1] - punkte[2 * i - 1]
		summe += sqrt(dx * dx + dy * dy)
	return summe


## Zerlegt den ganzen Umriss in einen geschlossenen Punktzug (flach). Der Anfangspunkt jedes
## Stücks nach dem ersten entfällt, der Endpunkt des letzten ist wieder der erste Punkt.
## Setzt einen Umriss voraus, den `umriss_pruefen` angenommen hat.
static func punktzug(umriss: Dictionary, segmente: int) -> PackedFloat64Array:
	var alle: PackedFloat64Array = PackedFloat64Array()
	var stuecke: Array = umriss.get(STUECKE, []) as Array
	for i: int in stuecke.size():
		var kurve: Array[Vector2i] = []
		kurve.assign(stuecke[i] as Array)
		var teil: PackedFloat64Array = zerlegen(kurve, segmente)
		var ab: int = 0 if i == 0 else 2
		for j: int in range(ab, teil.size()):
			alle.append(teil[j])
	return alle


## Begrenzungskästen des Punktzugs [param zug], je [constant BLOCK] aufeinanderfolgende Strecken einer, flach als
## [x_min, y_min, x_max, y_max, ...]. Nur Vorauswahl für die Schnittprüfungen: Zwei Strecken, deren Kästen getrennt
## liegen, schneiden und berühren sich nicht.
static func kaesten(zug: PackedFloat64Array) -> PackedFloat64Array:
	var aus: PackedFloat64Array = PackedFloat64Array()
	var n: int = zug.size() / 2 - 1
	for start: int in range(0, n, BLOCK):
		var x0: float = zug[2 * start]
		var y0: float = zug[2 * start + 1]
		var x1: float = x0
		var y1: float = y0
		for i: int in range(start + 1, mini(start + BLOCK, n) + 1):
			x0 = minf(x0, zug[2 * i])
			x1 = maxf(x1, zug[2 * i])
			y0 = minf(y0, zug[2 * i + 1])
			y1 = maxf(y1, zug[2 * i + 1])
		aus.append_array(PackedFloat64Array([x0, y0, x1, y1]))
	return aus


## Prüft einen Umriss: Aufbau, Verbindung der Stücke, Schließung, Selbstschnitt (auch Berührung
## und Rückfaltung auf sich selbst). Liefert alle Fehlermeldungen, jede mit dem Namen der
## Landmasse. Leer = bestanden; bei einem Fehler muss der Aufrufer den Build abbrechen.
## Ein Aufbau- oder Schließungsfehler verhindert die Schnittprüfung.
static func umriss_pruefen(umriss: Dictionary, segmente: int) -> Array[String]:
	var fehler: Array[String] = []
	var name_wert: Variant = umriss.get(NAME)
	var name: String = name_wert as String if typeof(name_wert) == TYPE_STRING else "<ohne Name>"
	var stuecke_wert: Variant = umriss.get(STUECKE)
	if not (stuecke_wert is Array) or (stuecke_wert as Array).is_empty():
		fehler.append("Landmasse \"%s\": keine Kurvenstücke" % name)
		return fehler
	if segmente < 1:
		fehler.append("Landmasse \"%s\": segmente muss mindestens 1 sein" % name)
		return fehler
	var stuecke: Array = stuecke_wert as Array
	fehler.append_array(_pruefe_aufbau(stuecke, name))
	if not fehler.is_empty():
		return fehler
	fehler.append_array(_pruefe_verbindung(stuecke, name))
	if not fehler.is_empty():
		return fehler
	var zug: PackedFloat64Array = punktzug(umriss, segmente)
	var stelle: Vector2i = _selbstschnitt(zug)
	if stelle.x >= 0:
		fehler.append("Landmasse \"%s\": schneidet sich selbst (Strecken %d und %d)" % [name, stelle.x, stelle.y])
	elif _ohne_ausdehnung(zug):
		fehler.append("Landmasse \"%s\": ohne Ausdehnung, alle Punkte fallen zusammen" % name)
	return fehler


## Fehler für jedes Kurvenstück, das kein Array mit genau drei Punkten ist.
static func _pruefe_aufbau(stuecke: Array, name: String) -> Array[String]:
	var fehler: Array[String] = []
	for i: int in stuecke.size():
		var s: Variant = stuecke[i]
		if not (s is Array) or (s as Array).size() != 3:
			fehler.append("Landmasse \"%s\": Kurvenstück %d hat nicht drei Punkte" % [name, i])
	return fehler


## Fehler für jedes Stück, dessen Ende nicht auf dem Anfang des nächsten liegt (das letzte auf dem
## Anfang des ersten: Schließung).
static func _pruefe_verbindung(stuecke: Array, name: String) -> Array[String]:
	var fehler: Array[String] = []
	for i: int in stuecke.size():
		var ende: Vector2i = (stuecke[i] as Array)[2] as Vector2i
		var naechster: int = (i + 1) % stuecke.size()
		var anfang: Vector2i = (stuecke[naechster] as Array)[0] as Vector2i
		if ende == anfang:
			continue
		if naechster == 0:
			fehler.append("Landmasse \"%s\": nicht geschlossen, Ende %s liegt nicht auf dem Anfang %s" % [name, ende, anfang])
		else:
			fehler.append("Landmasse \"%s\": Kurvenstück %d endet in %s, Stück %d beginnt in %s" % [name, i, ende, naechster, anfang])
	return fehler


## Wahr, wenn alle Punkte des Zugs zusammenfallen (keine Strecke mit Länge über 0).
static func _ohne_ausdehnung(zug: PackedFloat64Array) -> bool:
	for i: int in range(2, zug.size(), 2):
		if zug[i] != zug[0] or zug[i + 1] != zug[1]:
			return false
	return true


## Sucht das erste Paar sich schneidender, berührender oder überlappender Strecken in einem
## geschlossenen Punktzug (letzter Punkt = erster). Liefert die Indizes (i, j) mit i < j oder
## (-1, -1). Strecken der Länge 0 zählen nicht. Benachbarte Strecken teilen den Endpunkt und
## fallen nur auf, wenn sie auf sich zurücklaufen.
static func _selbstschnitt(zug: PackedFloat64Array) -> Vector2i:
	var n: int = zug.size() / 2 - 1
	var kasten: PackedFloat64Array = kaesten(zug)
	var strecken: Array[int] = []
	for i: int in n:
		if zug[2 * i] != zug[2 * i + 2] or zug[2 * i + 1] != zug[2 * i + 3]:
			strecken.append(i)
	var m: int = strecken.size()
	# Erste Position in `strecken` je Block; der Eintrag hinter dem letzten Block ist `m`.
	var block_ab: Array[int] = []
	for a: int in m:
		while block_ab.size() <= strecken[a] / BLOCK:
			block_ab.append(a)
	while block_ab.size() <= kasten.size() / 4:
		block_ab.append(m)
	for a: int in m:
		var i: int = strecken[a]
		var x0: float = minf(zug[2 * i], zug[2 * i + 2])
		var x1: float = maxf(zug[2 * i], zug[2 * i + 2])
		var y0: float = minf(zug[2 * i + 1], zug[2 * i + 3])
		var y1: float = maxf(zug[2 * i + 1], zug[2 * i + 3])
		for k: int in range(i / BLOCK, kasten.size() / 4):
			if kasten[4 * k] > x1 or kasten[4 * k + 2] < x0 or kasten[4 * k + 1] > y1 or kasten[4 * k + 3] < y0:
				continue
			for b: int in range(maxi(a + 1, block_ab[k]), block_ab[k + 1]):
				var j: int = strecken[b]
				var benachbart: bool = b == a + 1 or (a == 0 and b == m - 1)
				if benachbart:
					if _rueckfaltung(zug, i, j, b == a + 1):
						return Vector2i(i, j)
				elif _beruehrt(zug, i, j):
					return Vector2i(i, j)
	return Vector2i(-1, -1)


## Benachbart: wahr, wenn die zweite Strecke auf der ersten zurückläuft (kollinear, Gegenrichtung).
## `i` vor `j` im Zug; ist `vorwaerts` falsch, ist `j` die Strecke vor `i` (Schließung).
static func _rueckfaltung(zug: PackedFloat64Array, i: int, j: int, vorwaerts: bool) -> bool:
	var erste: int = i if vorwaerts else j
	var zweite: int = j if vorwaerts else i
	var d1x: float = zug[2 * erste + 2] - zug[2 * erste]
	var d1y: float = zug[2 * erste + 3] - zug[2 * erste + 1]
	var d2x: float = zug[2 * zweite + 2] - zug[2 * zweite]
	var d2y: float = zug[2 * zweite + 3] - zug[2 * zweite + 1]
	return d1x * d2y - d1y * d2x == 0.0 and d1x * d2x + d1y * d2y < 0.0


## Wahr, wenn sich Strecke i und Strecke j schneiden oder berühren (geschlossene Strecken).
static func _beruehrt(zug: PackedFloat64Array, i: int, j: int) -> bool:
	var p1x: float = zug[2 * i]
	var p1y: float = zug[2 * i + 1]
	var p2x: float = zug[2 * i + 2]
	var p2y: float = zug[2 * i + 3]
	var p3x: float = zug[2 * j]
	var p3y: float = zug[2 * j + 1]
	var p4x: float = zug[2 * j + 2]
	var p4y: float = zug[2 * j + 3]
	var o1: float = _kreuz(p1x, p1y, p2x, p2y, p3x, p3y)
	var o2: float = _kreuz(p1x, p1y, p2x, p2y, p4x, p4y)
	var o3: float = _kreuz(p3x, p3y, p4x, p4y, p1x, p1y)
	var o4: float = _kreuz(p3x, p3y, p4x, p4y, p2x, p2y)
	if _vorzeichen(o1) * _vorzeichen(o2) < 0 and _vorzeichen(o3) * _vorzeichen(o4) < 0:
		return true
	if o1 == 0.0 and _im_kasten(p1x, p1y, p2x, p2y, p3x, p3y):
		return true
	if o2 == 0.0 and _im_kasten(p1x, p1y, p2x, p2y, p4x, p4y):
		return true
	if o3 == 0.0 and _im_kasten(p3x, p3y, p4x, p4y, p1x, p1y):
		return true
	if o4 == 0.0 and _im_kasten(p3x, p3y, p4x, p4y, p2x, p2y):
		return true
	return false


static func _kreuz(ax: float, ay: float, bx: float, by: float, cx: float, cy: float) -> float:
	return (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)


static func _vorzeichen(x: float) -> int:
	if x > 0.0:
		return 1
	if x < 0.0:
		return -1
	return 0


## Liegt (px, py) im Begrenzungskasten der Strecke a-b? Für kollineare Punkte heißt das: auf der Strecke.
static func _im_kasten(ax: float, ay: float, bx: float, by: float, px: float, py: float) -> bool:
	return px >= minf(ax, bx) and px <= maxf(ax, bx) and py >= minf(ay, by) and py <= maxf(ay, by)
