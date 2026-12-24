## Kielwasser neben fahrenden eigenen Rümpfen (Karte Regel 20, AC-54; Story karte/028).
##
## Reine Rechnung auf dem gezeichneten Bild: Je Seite laufen `kiel_striche` kurze helle Striche vom Bug schräg nach hinten
## und blenden aus, mit Dauer und Phase der Heckwelle ([method EbeneRumpf.heckwelle_phase]). Sie bleiben samt Strichbreite
## innerhalb von `kiel_neben` neben der Rumpfkante und `kiel_hinten` hinter dem Heck. Zier: nie in der [Zeichenliste], ohne
## Treffer, gezeichnet unter allen Zeichen der Karte.
class_name KarteKielwasser
extends RefCounted


## Ein Strich in Bild-dp: vorderes Ende [member a], hinteres Ende [member b].
class Strich extends RefCounted:
	var a: Vector2 = Vector2.ZERO
	var b: Vector2 = Vector2.ZERO
	## Deckkraft ohne Abdeckung.
	var deckkraft: float = 0.0


## Ein Zeichen, zu dem das Kielwasser `zier_luft` Abstand hält: Kreis um die Mitte von [member rechteck] oder Rechteck.
class Sperre extends RefCounted:
	var rechteck: Rect2 = Rect2()
	var kreis: bool = false

	## Kreis um [param mitte] mit Halbmesser [param r].
	static func rund(mitte: Vector2, r: float) -> Sperre:
		var s: Sperre = Sperre.new()
		s.rechteck = Rect2(mitte - Vector2.ONE * r, Vector2.ONE * 2.0 * r)
		s.kreis = true
		return s

	## Achsparalleles Rechteck [param r].
	static func eckig(r: Rect2) -> Sperre:
		var s: Sperre = Sperre.new()
		s.rechteck = r
		return s

	## Kleinster Abstand der Strecke [param a]–[param b] zum Rand des Zeichens; innen 0.
	func abstand(a: Vector2, b: Vector2) -> float:
		if kreis:
			var m: Vector2 = rechteck.get_center()
			return maxf(0.0, m.distance_to(Geometry2D.get_closest_point_to_segment(m, a, b)) - rechteck.size.x * 0.5)
		if rechteck.has_point(a) or rechteck.has_point(b):
			return 0.0
		var ecken: PackedVector2Array = PackedVector2Array([rechteck.position, Vector2(rechteck.end.x, rechteck.position.y),
				rechteck.end, Vector2(rechteck.position.x, rechteck.end.y)])
		var best: float = INF
		for i: int in 4:
			var paar: PackedVector2Array = Geometry2D.get_closest_points_between_segments(a, b, ecken[i], ecken[(i + 1) % 4])
			best = minf(best, paar[0].distance_to(paar[1]))
		return best


## Striche eines Rumpfs mit Mitte [param p], Bugrichtung [param richtung], Länge [param laenge] und Breite [param breite] zur
## Phase [param phase] (0 bis 1). [param weg] ist die Fahrtstrecke ab dem Kern des Starthafens in dp: Striche, deren hinteres
## Ende noch auf oder hinter dem Hafenpunkt läge, fehlen (wie die Heckwelle, AC-47). Striche näher als `zier_luft` an einer
## der [param sperren] fehlen.
static func striche(p: Vector2, richtung: Vector2, laenge: float, breite: float, phase: float, weg: float,
		sperren: Array[Sperre], w: KarteWerte) -> Array[Strich]:
	var aus: Array[Strich] = []
	var r: Vector2 = richtung.normalized() if richtung != Vector2.ZERO else Vector2.RIGHT
	var halb: float = w.kiel_strich_b * 0.5
	var n: int = int(w.kiel_striche)
	for seite: float in [-1.0, 1.0]:
		var quer: Vector2 = r.orthogonal() * seite
		# Bahn im Rumpfsystem (längs, quer): vom Bug bis an die Grenzen neben und hinter dem Rumpf.
		var von: Vector2 = Vector2(laenge * 0.5, breite * 0.5 + w.kiel_luft + halb)
		var bis: Vector2 = Vector2(-laenge * 0.5 - w.kiel_hinten + halb, breite * 0.5 + w.kiel_neben - halb)
		var bahn: float = von.distance_to(bis)
		var d: Vector2 = (bis - von) / bahn
		for i: int in n:
			var q: float = (float(i) + phase) / float(n)
			var vorn: Vector2 = von + d * (bahn - w.kiel_strich_l) * q
			var hinten: Vector2 = vorn + d * w.kiel_strich_l
			if weg + hinten.x - halb < w.hafen_d * 0.5:
				continue
			var s: Strich = Strich.new()
			s.a = p + r * vorn.x + quer * vorn.y
			s.b = p + r * hinten.x + quer * hinten.y
			s.deckkraft = w.kiel_deckkraft * (1.0 - q)
			if not _zu_nah(s, sperren, w.zier_luft + halb):
				aus.append(s)
	return aus


## Geometrie aller [param alle] Striche in Knochen-Zwei; [param deckkraft] ist der Anteil unter einer Abdeckung.
static func netz(alle: Array[Strich], deckkraft: float, w: KarteWerte) -> KarteZierNetz:
	var g: KarteZierNetz = KarteZierNetz.new()
	for s: Strich in alle:
		g.strich(s.a, s.b, w.kiel_strich_b, Color(w.knochen_2, s.deckkraft * deckkraft))
	return g


static func _zu_nah(s: Strich, sperren: Array[Sperre], luft: float) -> bool:
	for sp: Sperre in sperren:
		if sp.abstand(s.a, s.b) < luft:
			return true
	return false
