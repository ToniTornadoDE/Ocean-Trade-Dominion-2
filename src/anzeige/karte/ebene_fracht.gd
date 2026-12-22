## Frachtpunkte in der Zeichenliste (Karte Ebene 10, Regel 10; Fracht und Nachfrage, Visual „Frachtpunkte am Hafen“;
## Story karte/019).
##
## Rechnet nur Darstellung aus den wartenden TEU der Lesesicht von Fracht und Nachfrage, keine Spielregel:
## `punkte = min(5, ab_div(wartend, teu_je_punkt))`; ab `6 · teu_je_punkt` steht die Zahl `rund_div(wartend, 10) · 10`
## hinter dem fünften Punkt; `umriss = rund_div(punkte · ohne_weg, wartend)` bei `punkte` > 0, mindestens 1 bei
## `ohne_weg ≥ teu_je_punkt`. Gefüllte Punkte (Kreis `fracht_d` in Knochen-Zwei) stehen vor den Umriss-Punkten (Kontur
## `fracht_kontur`, innen Petrol). Die Punkte liegen im Sektor der Platzwahl auf dem Bogen um den Hafen mit Radius
## `max(R_STAPEL + fracht_ring_luft + fracht_d / 2, platz_abstand)` im Abstand `fracht_abstand`, um die Winkelhalbierende
## mittig. Bei Platzmangel (`fracht_form` `eins`) zeigt der Hafen 1 Punkt und die Zahl. Kein Besitz, keine Hausfarbe.
class_name EbeneFracht
extends RefCounted

## Höchstens so viele Punkte je Gruppe (Fracht und Nachfrage, Skala).
const PUNKTE_MAX: int = 5
## Runden der Zahl auf 10 TEU.
const TEU_SCHRITT: int = 10


## `punkte = min(5, ab_div(wartend, teu_je_punkt))`.
static func punkte(wartend: int, teu_je_punkt: int) -> int:
	if wartend <= 0 or teu_je_punkt <= 0:
		return 0
	return mini(PUNKTE_MAX, wartend / teu_je_punkt)


## `umriss = rund_div(punkte · ohne_weg, wartend)` bei `punkte` > 0, sonst 0; mindestens 1 bei `ohne_weg ≥ teu_je_punkt`;
## höchstens [param n].
static func umriss(n: int, wartend: int, ohne_weg: int, teu_je_punkt: int) -> int:
	if n <= 0 or wartend <= 0:
		return 0
	var u: int = _rund_div(n * clampi(ohne_weg, 0, wartend), wartend)
	if ohne_weg >= teu_je_punkt:
		u = maxi(u, 1)
	return mini(u, n)


## Zahl hinter dem fünften Punkt: `rund_div(wartend, 10) · 10`, sobald 5 Punkte nicht reichen (ab `6 · teu_je_punkt`);
## sonst −1.
static func zahl(wartend: int, teu_je_punkt: int) -> int:
	if teu_je_punkt <= 0 or wartend / teu_je_punkt <= PUNKTE_MAX:
		return -1
	return _rund_div(wartend, TEU_SCHRITT) * TEU_SCHRITT


## Elemente (Ebene 10, Bild-dp, Quelle = [param hafen]) einer Gruppe am Hafenkern [param kern] (Bild-dp) im Sektor
## [param sektor] mit der Form [param form] (`PlatzwahlHafen.FRACHT_FUENF` oder `FRACHT_EINS`). [param reihe] 0 ist der
## innere Bogen, 1 der nächste (Linienfilter: `rueck`). Unter `teu_je_punkt` keine Elemente.
static func bauen(hafen: int, kern: Vector2, sektor: int, form: StringName, wartend: int, ohne_weg: int, reihe: int,
		werte: KarteWerte, bogen_r: float = -1.0) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	var teu: int = int(werte.teu_je_punkt)
	var n: int = punkte(wartend, teu)
	if n == 0 or sektor < 0:
		return aus
	var z: int = zahl(wartend, teu)
	if form == PlatzwahlHafen.FRACHT_EINS:
		n = 1
		z = _rund_div(wartend, TEU_SCHRITT) * TEU_SCHRITT
	var u: int = umriss(n, wartend, ohne_weg, teu)
	var r: float = (bogen_r if bogen_r > 0.0 else radius(werte)) + float(reihe) * (werte.fracht_d + werte.fracht_abstand)
	var schritt: float = (werte.fracht_d + werte.fracht_abstand) / r
	var mitte: float = deg_to_rad(30.0 * sektor + 15.0)
	var plaetze: int = PUNKTE_MAX if form != PlatzwahlHafen.FRACHT_EINS else 1
	var start: float = mitte - schritt * float(plaetze - 1) * 0.5
	for i: int in n:
		var el: Zeichenliste.Element = Zeichenliste.Element.new()
		el.ebene = Zeichenliste.EBENE_FRACHTPUNKTE
		el.quelle = hafen
		el.form = Zeichenliste.FORM_KREIS
		el.bildraum = true
		el.punkte = PackedVector2Array([kern + Vector2.from_angle(start + schritt * float(i)) * r])
		el.groesse = werte.fracht_d
		el.strich = werte.fracht_kontur
		el.umriss = i >= n - u
		el.farbe = werte.knochen_2
		aus.append(el)
	if z >= 0:
		var winkel: float = start + schritt * float(plaetze)
		var p: Vector2 = kern + Vector2.from_angle(winkel) * r
		var text: Zeichenliste.Element = Zeichenliste.Element.new()
		text.ebene = Zeichenliste.EBENE_FRACHTPUNKTE
		text.quelle = hafen
		text.form = Zeichenliste.FORM_TEXT
		text.bildraum = true
		text.text = str(z)
		text.groesse = werte.zeile_h
		text.farbe = werte.knochen_2
		# Mitte der Zahl eine halbe Textbreite weiter auf der Tangente im Uhrzeigersinn, damit sie den letzten Punkt nicht
		# berührt (Breite grob 0,6 · Schriftgröße).
		var breite: float = float(text.text.length()) * werte.zeile_h * 0.6
		var m: Vector2 = p + Vector2.from_angle(winkel + PI * 0.5) * breite * 0.5
		text.punkte = PackedVector2Array([Vector2(m.x - breite * 0.5, m.y + werte.zeile_h * 0.35)])
		aus.append(text)
	return aus


## Platz der Frachtpunkte, den die Platzwahl reserviert (Story 005/026: Bogen statt Rechteck): je Punktplatz ein Quadrat
## `fracht_d` auf dem Bogen mit Radius [param bogen_r] um die Winkelhalbierende von [param sektor] (5 Plätze in der Form
## `fuenf`, 1 in `eins`; bei 5 Plätzen etwa 54° zwischen erstem und letztem Punkt), dazu das Rechteck der Zahl mit
## `fracht_zahl_stellen` Stellen hinter dem letzten Platz. Dieselbe Lage wie [method bauen]; gilt auch bei 0 Punkten.
static func platz(kern: Vector2, sektor: int, form: StringName, bogen_r: float, werte: KarteWerte) -> Array[Rect2]:
	var aus: Array[Rect2] = []
	var schritt: float = (werte.fracht_d + werte.fracht_abstand) / bogen_r
	var mitte: float = deg_to_rad(30.0 * sektor + 15.0)
	var plaetze: int = PUNKTE_MAX if form != PlatzwahlHafen.FRACHT_EINS else 1
	var start: float = mitte - schritt * float(plaetze - 1) * 0.5
	var d: Vector2 = Vector2.ONE * werte.fracht_d
	for i: int in plaetze:
		aus.append(Rect2(kern + Vector2.from_angle(start + schritt * float(i)) * bogen_r - d * 0.5, d))
	var winkel: float = start + schritt * float(plaetze)
	var breite: float = werte.fracht_zahl_stellen * werte.zeile_h * 0.6
	var m: Vector2 = kern + Vector2.from_angle(winkel) * bogen_r + Vector2.from_angle(winkel + PI * 0.5) * breite * 0.5
	aus.append(Rect2(m - Vector2(breite, werte.zeile_h) * 0.5, Vector2(breite, werte.zeile_h)))
	return aus


## Hülle von [method platz] (Element-Rechteck der Frachtpunkte für System 19).
static func platz_huelle(kern: Vector2, sektor: int, form: StringName, bogen_r: float, werte: KarteWerte) -> Rect2:
	var rs: Array[Rect2] = platz(kern, sektor, form, bogen_r, werte)
	var h: Rect2 = rs[0]
	for r: Rect2 in rs:
		h = h.merge(r)
	return h


## Radius des inneren Bogens: `max(R_STAPEL + fracht_ring_luft + fracht_d / 2, platz_abstand)`.
static func radius(werte: KarteWerte) -> float:
	return maxf(KarteFormeln.R_STAPEL + werte.fracht_ring_luft + werte.fracht_d * 0.5, werte.platz_abstand)


static func _rund_div(p: int, d: int) -> int:
	return (p + d / 2) / d
