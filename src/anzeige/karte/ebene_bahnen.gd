## Bahnen in der Zeichenliste (Karte Ebene 6 „Bahnen“, Edge Case „Bahnen gestapelt“; Prognose Visual/Audio, Nachweis
## Visual/Audio; Stories karte/021 und 022).
##
## Rechnet nur Darstellung, keine Spielregel: Muster und Stärke der Prognose-Strichelung je Stufe (Plus 6/4 dp, Minus
## Strich-Punkt 6/2/2/2 dp, Stärke 2/3/4 dp), die Teilung einer Polylinie in Striche entlang der Bogenlänge (eigene
## Segmentierung, Godot 4.7 zeichnet Linien ohne Antialiasing-Saum und ohne Strichmuster), die Lage der Bahnen im Bahnenband
## (die erste `bahn_abstand` neben dem Rand der Route, jede weitere `bahn_abstand` weiter außen), den Grundsatz-Bogen um den
## Hafen und die V-Kerbe der Nachweislinie. Kerbe im Bild und Treffer-Mitte kommen aus derselben Funktion
## ([method kerbe_spitze]), damit Bild und Treffer nicht auseinanderlaufen.
##
## Seite: Bahnen liegen links in Laufrichtung der Route ([method Karte.versetzt] mit positivem Abstand). Die Stundenmarken
## (Ebene 5, noch nicht gebaut) gehören auf die rechte Seite, gegenüber dem Bahnenband (Prognose Visual/Audio).
class_name EbeneBahnen
extends RefCounted

## Höchstzahl bestätigter Bahnen an einer Route (Prognose Visual/Audio); die gewählte liegt außen auf dem vierten Platz.
const BESTAETIGT_MAX: int = 3
## Länge des Grundsatz-Bogens: 2 × längster Rumpf (Prognose Visual/Audio; Nachweis „Kerbe gegen Rumpf“).
const BOGEN_L: float = 2.0 * PlatzwahlHafen.RUMPF_L_MAX
## Seite der Kerbe: von der Route weg (links in Laufrichtung, wie das Bahnenband).
const SEITE_AUSSEN: float = 1.0


## Strichstärke der Prognose zur Stufe [param stufe_idx] (−3 bis +3): 1 klein, 2 mittel, 3 groß; 0 („kaum Wirkung“) hat
## keinen Strich.
static func staerke(stufe_idx: int, w: KarteWerte) -> float:
	match absi(stufe_idx):
		1:
			return w.staerke_klein
		2:
			return w.staerke_mittel
		3:
			return w.staerke_gross
	return 0.0


## Muster der Prognose zur Stufe [param stufe_idx] als Längen in dp, abwechselnd an und aus, beginnend mit an: Plus
## `[strich, luecke]`, Minus `[strich, punkt_luft, punkt, punkt_luft]`; leer bei 0.
static func muster(stufe_idx: int, w: KarteWerte) -> PackedFloat32Array:
	if stufe_idx > 0:
		return PackedFloat32Array([w.bahn_strich, w.bahn_luecke])
	if stufe_idx < 0:
		return PackedFloat32Array([w.bahn_strich, w.bahn_punkt_luft, w.bahn_punkt, w.bahn_punkt_luft])
	return PackedFloat32Array()


## Mittenabstand der Bahn auf Platz [param platz] (0 innen) zur Mitte der eigenen Route in dp:
## `eigene_strich / 2 + bahn_abstand · (platz + 1)`.
static func abstand(platz: int, w: KarteWerte) -> float:
	return w.eigene_strich * 0.5 + w.bahn_abstand * float(platz + 1)


## Bogenlänge der Polylinie [param punkte] in dp.
static func laenge(punkte: PackedVector2Array) -> float:
	var l: float = 0.0
	for i: int in range(1, punkte.size()):
		l += punkte[i - 1].distance_to(punkte[i])
	return l


## Teilt [param punkte] entlang der Bogenlänge nach dem Muster [param m] (an, aus, an, …) in Striche. [param schluss] in
## [code][0, 1][/code] verkürzt jede Lücke auf `(1 − schluss)` ihrer Länge (Schließen zur Nachweislinie); ab 1 oder ohne
## Muster ist das Ergebnis die ganze Linie als ein Strich.
static func striche(punkte: PackedVector2Array, m: PackedFloat32Array, schluss: float = 0.0) -> Array[PackedVector2Array]:
	var aus: Array[PackedVector2Array] = []
	if punkte.size() < 2:
		return aus
	if m.size() < 2 or schluss >= 1.0:
		aus.append(punkte)
		return aus
	var faktor: float = clampf(1.0 - schluss, 0.0, 1.0)
	var periode: float = 0.0
	for i: int in m.size():
		periode += m[i] * (1.0 if i % 2 == 0 else faktor)
	if periode <= 0.0:
		aus.append(punkte)
		return aus
	var stueck: int = 0
	var rest: float = m[0]
	var an: bool = true
	var aktuell: PackedVector2Array = PackedVector2Array([punkte[0]])
	for k: int in range(1, punkte.size()):
		var a: Vector2 = punkte[k - 1]
		var b: Vector2 = punkte[k]
		var seg: float = a.distance_to(b)
		if seg <= 0.0:
			continue
		var pos: float = 0.0
		while seg - pos > rest:
			pos += rest
			var p: Vector2 = a.lerp(b, pos / seg)
			if an:
				aktuell.append(p)
				aus.append(aktuell)
			else:
				aktuell = PackedVector2Array([p])
			an = not an
			stueck = (stueck + 1) % m.size()
			rest = m[stueck] * (1.0 if stueck % 2 == 0 else faktor)
		rest -= seg - pos
		if an:
			aktuell.append(b)
	if an and aktuell.size() >= 2:
		aus.append(aktuell)
	return aus


## Lage auf [param punkte] bei der Bogenlänge [param s] (geklemmt): `[punkt: Vector2, tangente: Vector2]`, Tangente als
## Einheitsvektor in Laufrichtung.
static func lage_bei(punkte: PackedVector2Array, s: float) -> Array:
	if punkte.size() < 2:
		return [punkte[0] if punkte.size() == 1 else Vector2.ZERO, Vector2.RIGHT]
	var bisher: float = 0.0
	for i: int in range(1, punkte.size()):
		var seg: float = punkte[i - 1].distance_to(punkte[i])
		if seg <= 0.0:
			continue
		if bisher + seg >= s or i == punkte.size() - 1:
			var t: float = clampf((s - bisher) / seg, 0.0, 1.0)
			return [punkte[i - 1].lerp(punkte[i], t), (punkte[i] - punkte[i - 1]) / seg]
		bisher += seg
	return [punkte[punkte.size() - 1], Vector2.RIGHT]


## Bogenlängen der Mitten von [param n] Kerben auf [param punkte]: gemeinsam um die Bahnmitte zentriert, `kerbe_luft`
## auseinander (Nachweis Visual/Audio „Mehrere Nachweise auf derselben Linie“).
static func kerben_s(punkte: PackedVector2Array, n: int, w: KarteWerte) -> PackedFloat32Array:
	var aus: PackedFloat32Array = PackedFloat32Array()
	var mitte: float = laenge(punkte) * 0.5
	for i: int in n:
		aus.append(mitte + (float(i) - float(n - 1) * 0.5) * w.kerbe_luft)
	return aus


## Spitze der V-Kerbe bei der Bogenlänge [param s] auf [param punkte]: `kerbe_h` von der Linie weg zur Seite
## [param seite] (+1: links in Laufrichtung, von der Route weg). Das ist die Mitte der Kerbe für den Treffer (Formel
## `treffer`, `d(z)` zur Mitte des V-Knicks).
static func kerbe_spitze(punkte: PackedVector2Array, s: float, seite: float, w: KarteWerte) -> Vector2:
	var l: Array = lage_bei(punkte, s)
	return (l[0] as Vector2) + (l[1] as Vector2).orthogonal() * seite * w.kerbe_h


## [param punkte] mit einem offenen V-Knick je Bogenlänge aus [param ks]: Die Linie läuft bis `kerbe_b / 2` vor die Mitte,
## dann zur Spitze ([method kerbe_spitze]) und `kerbe_b / 2` hinter der Mitte zurück auf die Linie. Kein Rand, keine Fläche.
static func mit_kerben(punkte: PackedVector2Array, ks: PackedFloat32Array, seite: float, w: KarteWerte) -> PackedVector2Array:
	if punkte.size() < 2 or ks.is_empty():
		return punkte
	var halb: float = w.kerbe_b * 0.5
	var folge: Array[Array] = []
	var bisher: float = 0.0
	for i: int in punkte.size():
		if i > 0:
			bisher += punkte[i - 1].distance_to(punkte[i])
		var drin: bool = false
		for s: float in ks:
			if bisher > s - halb and bisher < s + halb:
				drin = true
		if not drin:
			folge.append([bisher, 0, punkte[i]])
	for s: float in ks:
		folge.append([s - halb, 1, lage_bei(punkte, s - halb)[0]])
		folge.append([s, 2, kerbe_spitze(punkte, s, seite, w)])
		folge.append([s + halb, 3, lage_bei(punkte, s + halb)[0]])
	folge.sort_custom(func(a: Array, b: Array) -> bool:
		if a[0] != b[0]:
			return a[0] < b[0]
		return a[1] < b[1])
	var aus: PackedVector2Array = PackedVector2Array()
	for f: Array in folge:
		aus.append(f[2] as Vector2)
	return aus


## Offener Bogen um [param kern] mit [param radius], mittig auf [param mitte_winkel] (Bogenmaß, Bild-y nach unten), Länge
## [param l] dp. Die Punkte laufen mit steigendem Winkel, damit „links in Laufrichtung“ nach außen zeigt (Kerbe vom Hafen weg).
static func bogen(kern: Vector2, radius: float, mitte_winkel: float, l: float) -> PackedVector2Array:
	var aus: PackedVector2Array = PackedVector2Array()
	if radius <= 0.0:
		return aus
	var winkel: float = l / radius
	var n: int = maxi(8, ceili(winkel / deg_to_rad(5.0)))
	for i: int in n + 1:
		var a: float = mitte_winkel - winkel * 0.5 + winkel * float(i) / float(n)
		aus.append(kern + Vector2.from_angle(a) * radius)
	return aus


## Radius des Grundsatz-Bogens auf Platz [param platz]: `bogen_luft` außerhalb des äußersten Taktrings (`R_STAPEL`), jeder
## weitere Platz `bahn_abstand` weiter außen.
static func bogen_radius(platz: int, w: KarteWerte) -> float:
	return KarteFormeln.R_STAPEL + w.bogen_luft + w.bahn_abstand * float(platz)


## Winkel der Mitte des Grundsatz-Bogens (Bogenmaß): gegenüber der Engpass-Marke ([param marke_sektor] ≥ 0), sonst in der
## Mitte der größten Lücke zwischen den Routen [param routen] (Richtungen ab dem Hafen); ohne Route oben.
static func bogen_winkel(routen: PackedVector2Array, marke_sektor: int) -> float:
	if marke_sektor >= 0:
		return deg_to_rad(30.0 * marke_sektor + 15.0) + PI
	if routen.is_empty():
		return -PI * 0.5
	var winkel: Array[float] = []
	for r: Vector2 in routen:
		winkel.append(fposmod(r.angle(), TAU))
	winkel.sort()
	var beste: float = -1.0
	var mitte: float = -PI * 0.5
	for i: int in winkel.size():
		var a: float = winkel[i]
		var b: float = winkel[(i + 1) % winkel.size()] + (TAU if i == winkel.size() - 1 else 0.0)
		if b - a > beste:
			beste = b - a
			mitte = (a + b) * 0.5
	return mitte


## Elemente (Ebene 6, Bild-dp, Quelle [param quelle]) der Prognose-Strichelung auf [param punkte] zur Stufe
## [param stufe_idx] in [param farbe]. [param schluss] schließt die Lücken (Nachweis-Folge); [param strich] ersetzt die
## Stärke der Stufe, wenn ≥ 0. Stufe 0 ohne Schluss zeichnet nichts.
static func strichelung(quelle: int, punkte: PackedVector2Array, stufe_idx: int, farbe: Color, w: KarteWerte,
		schluss: float = 0.0, strich: float = -1.0) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	if stufe_idx == 0 and schluss < 1.0:
		return aus
	var st: float = strich if strich >= 0.0 else staerke(stufe_idx, w)
	for teil: PackedVector2Array in striche(punkte, muster(stufe_idx, w), schluss):
		aus.append(linie(quelle, teil, st, farbe))
	return aus


## Ein Element der Ebene 6 (Bild-dp) als Polylinie.
static func linie(quelle: int, punkte: PackedVector2Array, strich: float, farbe: Color) -> Zeichenliste.Element:
	var el: Zeichenliste.Element = Zeichenliste.Element.new()
	el.ebene = Zeichenliste.EBENE_BAHNEN
	el.quelle = quelle
	el.form = Zeichenliste.FORM_LINIE
	el.bildraum = true
	el.punkte = punkte
	el.strich = strich
	el.farbe = farbe
	return el
