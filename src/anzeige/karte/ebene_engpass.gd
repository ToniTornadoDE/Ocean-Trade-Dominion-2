## Engpass-Marke in der Zeichenliste (Karte Ebene 12; Engpass und Grundsätze, Visual/Audio „Form“; Story karte/025).
##
## Rechnet nur Darstellung: ein gefüllter Rhombus in Zinnober mit `marke_mass` (16 dp) Diagonale, `marke_rand` (2 dp) Rand in
## Knochenweiß und einem Einschnitt der Tiefe `marke_kerbe` an der vom Hafen abgewandten Spitze. Die Marke steht in der Richtung
## `marke_richtung` der Platzwahl im Abstand `marke_abstand` vom Hafenkern. Keine Variante je Grund, keine Glyphe,
## kein Pulsieren. Welche Häfen eine Marke tragen, entscheidet Engpass und Grundsätze (höchstens `engpass_max` 3, nur für
## den Besitzer des Spielers); die Karte zeichnet die übernommene Liste.
class_name EbeneEngpass
extends RefCounted

## Anteil der Spitzenkante, um den der Einschnitt an der abgewandten Spitze die Kanten entlang beginnt.
const KERBE_KANTE: float = 0.3


## Umriss der Marke (geschlossen, erster Punkt am Ende wiederholt) mit Mitte [param mitte], Spitze in Richtung
## [param weg] (Einheitsvektor vom Hafen weg), Diagonale [param mass] und Einschnitttiefe [param kerbe] in dp.
static func umriss(mitte: Vector2, weg: Vector2, mass: float, kerbe: float) -> PackedVector2Array:
	var h: float = mass * 0.5
	var quer: Vector2 = weg.orthogonal()
	var fern: Vector2 = mitte + weg * h
	var nah: Vector2 = mitte - weg * h
	var links: Vector2 = mitte + quer * h
	var rechts: Vector2 = mitte - quer * h
	var aus: PackedVector2Array = PackedVector2Array([nah, links, fern.lerp(links, KERBE_KANTE), fern - weg * kerbe,
			fern.lerp(rechts, KERBE_KANTE), rechts, nah])
	return aus


## Element der Marke am Hafen [param hafen] (Ebene 12, Bild-dp, Form [constant Zeichenliste.FORM_MARKE]) mit Kern
## [param kern] in Richtung [param richtung] (Einheitsvektor, [member PlatzwahlHafen.Ergebnis.marke_richtung]) und Abstand
## [param abstand]. Füllung Zinnober, Rand `marke_rand`; den Rand zeichnet
## die Karte in Knochenweiß.
static func bauen(hafen: int, kern: Vector2, richtung: Vector2, abstand: float, w: KarteWerte) -> Zeichenliste.Element:
	var weg: Vector2 = richtung
	var el: Zeichenliste.Element = Zeichenliste.Element.new()
	el.ebene = Zeichenliste.EBENE_ENGPASS
	el.quelle = hafen
	el.form = Zeichenliste.FORM_MARKE
	el.bildraum = true
	el.punkte = umriss(kern + weg * abstand, weg, w.marke_mass, w.marke_kerbe)
	el.groesse = w.marke_mass
	el.strich = w.marke_rand
	el.farbe = w.zinnober
	return el


## [param punkte] um ihren Mittelpunkt auf den Anteil [param faktor] skaliert (Einsetzen 70 → 100 %, Story 026).
static func skaliert(punkte: PackedVector2Array, faktor: float) -> PackedVector2Array:
	if punkte.size() < 2 or faktor == 1.0:
		return punkte
	var m: Vector2 = Vector2.ZERO
	for i: int in punkte.size() - 1:
		m += punkte[i]
	m /= float(punkte.size() - 1)
	var aus: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in punkte:
		aus.append(m + (p - m) * faktor)
	return aus
