## Taktringe, Ring plus Ziffer und Stundenmarken (Karte Ebene 5 und 11, Regel 11, Formel `ringe_ueberlappen`; Liniennetz
## und Takt Visual/Audio, AC-84, AC-85; Art Bible „Taktring“, „Stundenmarke“; Story karte/017).
##
## Reine Darstellung aus der Lesesicht von Liniennetz und Takt. Taktringe stehen nur an Wendehäfen eigener Linien
## ([method EbeneLinien.zeichen_erlaubt]): so viele Ringe wie die höchste Abfahrtenzahl der dort wendenden eigenen Linien,
## höchstens vier, konzentrisch in Hausfarbe mit `taktring_strich`. Überlappen die Ringstapel zweier Häfen (Platzwahl,
## [member PlatzwahlHafen.Ergebnis.ring_einzeln]), zeigt der Hafen einen Ring und die Ziffer der Abfahrten in Knochen-Zwei
## (Ebene 11). Stundenmarken teilen eine eigene Route in `max(1, rund_div(schiffe_bedarf, 2))` gleiche Stücke, je Teilung
## ein Querstrich in Hausfarbe auf der Seite gegenüber den Bahnen; unter `stundenmarke_min` dp Abstand entfallen alle.
class_name EbeneHafen
extends RefCounted

## Höchstens so viele Taktringe je Hafen (Liniennetz Visual: Abfahrten je Tag 1 bis 4).
const RINGE_MAX: int = 4
## Tage in Sekunden (Formel `abfahrten_je_tag = 86400 / takt_s`).
const TAG_S: int = 86400
## Anteil der Schriftgröße, den eine Ziffer hoch ist (Platz der Ziffer im Ringstapel).
const ZIFFER_HOEHE: float = 0.7
## Anteil der Schriftgröße, den eine Ziffer breit ist (ohne Schrift).
const ZIFFER_BREITE: float = 0.6


## Radius der Mittellinie von Ring [param k] (1 innen bis 4 außen) in dp:
## `hafen_d / 2 + kern_ring_luft + taktring_strich / 2 + (k − 1) · (taktring_strich + taktring_luft)`.
static func ring_radius(k: int, w: KarteWerte) -> float:
	return w.hafen_d * 0.5 + w.kern_ring_luft + w.taktring_strich * 0.5 \
			+ float(k - 1) * (w.taktring_strich + w.taktring_luft)


## Abfahrten je Tag einer Linie für die Ringe: `abfahrten_je_tag` der Lesesicht; fehlt es (`KEINE`), `86400 / takt_s`;
## fehlt auch der Takt, 1. Immer 1 bis 4.
static func abfahrten(abfahrten_je_tag: int, takt_s: int) -> int:
	var n: int = abfahrten_je_tag
	if n <= 0:
		n = TAG_S / takt_s if takt_s > 0 else 1
	return clampi(n, 1, RINGE_MAX)


## Taktringe (Ebene 5, Referenzraum, Quelle = [param hafen]) um den Hafenkern [param kern]: [param anzahl] Ringe, bei
## [param einzeln] nur der innerste.
static func ringe(hafen: int, kern: Vector2, anzahl: int, einzeln: bool, hausfarbe: Color,
		w: KarteWerte) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	var n: int = 1 if einzeln else clampi(anzahl, 1, RINGE_MAX)
	for k: int in range(1, n + 1):
		var el: Zeichenliste.Element = Zeichenliste.Element.new()
		el.ebene = Zeichenliste.EBENE_HAFEN
		el.quelle = hafen
		el.form = Zeichenliste.FORM_RING
		el.punkte = PackedVector2Array([kern])
		el.groesse = 2.0 * ring_radius(k, w)
		el.strich = w.taktring_strich
		el.farbe = hausfarbe
		aus.append(el)
	return aus


## Mitte der Ziffer von „Ring plus Ziffer“ in Bild-dp: im freien Raum des Viererstapels zwischen dem einzelnen Ring und
## `R_STAPEL`, in Richtung [param richtung] (Einheitsvektor), so nah am Ring, dass die Ziffer ihn nicht berührt.
static func ziffer_mitte(kern: Vector2, richtung: Vector2, text: String, w: KarteWerte) -> Vector2:
	var d: Vector2 = richtung.normalized() if richtung != Vector2.ZERO else Vector2.RIGHT
	var halb: Vector2 = Vector2(float(text.length()) * w.zeile_h * ZIFFER_BREITE, w.zeile_h * ZIFFER_HOEHE) * 0.5
	var innen: float = ring_radius(1, w) + w.taktring_strich * 0.5 + w.taktring_luft * 0.5
	return kern + d * (innen + absf(d.x) * halb.x + absf(d.y) * halb.y)


## Ziffer der Abfahrten (Ebene 11, Bild-dp, Knochen-Zwei, Quelle = [param hafen]) am Kern [param kern] in Richtung
## [param richtung] (Entscheidung Story 017: größte Lücke zwischen Routen und überlappendem Nachbarn).
static func ziffer(hafen: int, kern: Vector2, n: int, richtung: Vector2, w: KarteWerte) -> Zeichenliste.Element:
	var text: String = str(n)
	var m: Vector2 = ziffer_mitte(kern, richtung, text, w)
	var breite: float = float(text.length()) * w.zeile_h * ZIFFER_BREITE
	var el: Zeichenliste.Element = Zeichenliste.Element.new()
	el.ebene = Zeichenliste.EBENE_BESCHRIFTUNG
	el.quelle = hafen
	el.form = Zeichenliste.FORM_TEXT
	el.bildraum = true
	el.text = text
	el.groesse = w.zeile_h
	el.farbe = w.knochen_2
	el.punkte = PackedVector2Array([Vector2(m.x - breite * 0.5, m.y + w.zeile_h * 0.35)])
	return el


## Zahl der Stücke einer Route: `max(1, rund_div(schiffe_bedarf, 2))` (`KEINE` zählt als 0).
static func stuecke(schiffe_bedarf: int) -> int:
	return maxi(1, (maxi(0, schiffe_bedarf) + 1) / 2)


## Stundenmarken (Ebene 5, Bild-dp, Quelle = [param linie]) der eigenen Route [param route] (Polylinie in Bild-dp, in
## Richtung Hin): je Teilung ein Querstrich von der Mittellinie bis `stundenmarke_l` dp über die Routenkante, rechts in
## Laufrichtung (gegenüber den Bahnen, die [method Karte.versetzt] links legt). Keine Marke bei einem Stück oder unter
## `stundenmarke_min` dp Stücklänge.
static func stundenmarken(linie: int, route: PackedVector2Array, schiffe_bedarf: int, hausfarbe: Color,
		w: KarteWerte) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	var n: int = stuecke(schiffe_bedarf)
	if n <= 1 or route.size() < 2:
		return aus
	var laenge: float = KarteBogen.laenge(route)
	var stueck: float = laenge / float(n)
	if stueck < w.stundenmarke_min:
		return aus
	var aussen: float = w.eigene_strich * 0.5 + w.stundenmarke_l
	for k: int in range(1, n):
		var p: Vector2 = KarteBogen.punkt_bei(route, stueck * float(k))
		var r: Vector2 = KarteBogen.richtung_bei(route, stueck * float(k))
		var seite: Vector2 = -r.orthogonal().normalized()
		var el: Zeichenliste.Element = Zeichenliste.Element.new()
		el.ebene = Zeichenliste.EBENE_HAFEN
		el.quelle = linie
		el.form = Zeichenliste.FORM_LINIE
		el.bildraum = true
		el.punkte = PackedVector2Array([p, p + seite * aussen])
		el.strich = w.stundenmarke_strich
		el.farbe = hausfarbe
		aus.append(el)
	return aus
