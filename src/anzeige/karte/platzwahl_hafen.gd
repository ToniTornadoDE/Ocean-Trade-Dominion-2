## Platzwahl für genau einen Hafen (Karte Regel 10; Formeln `platz_kosten`, `dichte_stufe`; Edge Cases „Platz“;
## ADR-0007 §6; Story karte/005). Reine Funktion: Das Ergebnis hängt nur von der [Eingabe] (Snapshot-Geometrie im
## Ausschnitt, Stufe des letzten Laufs) und den [KarteWerte] ab.
##
## Modell: 12 Sektoren zu 30 Grad um den Hafen, Sektor 0 beginnt rechts, Zählung im Uhrzeigersinn (Bild-y zeigt nach
## unten). Fest belegt sind je Route ihr Sektor, je eigener Route zusätzlich Bahnenband und Korridor der Abfahrtsreihe in
## diesem Sektor; Hafenkern und Ringstapel (immer vier Ringe) liegen innerhalb `platz_abstand` und damit in keinem Sektor.
## Ein Kandidat ist ein Rechteck um den Punkt auf der Winkelhalbierenden im Abstand `platz_abstand`. Kollisionen zählen:
## Routen im Sektor, feste Elemente des Sektors, Hindernisse ([member Eingabe.hindernisse]) und schon gewählte Elemente im
## Abstand `platz_luft`, und der Bildrand mit `platz_rand` 12 dp als ein Element. Wahlfolge: Engpass-Marke, Frachtpunkte,
## Name samt Ereignis-Winkel, zuletzt das Reede-Feld (nie im Sektor der Marke).
class_name PlatzwahlHafen
extends RefCounted

const SEKTOREN: int = 12
## Längster Rumpf in dp (Hochseefrachter, Art Bible; GDD `rumpf_l_max`, constant).
const RUMPF_L_MAX: float = 22.0
## Abstand zwischen Rümpfen in dp (Schiffe und Reisen; GDD `rumpf_luft`, constant).
const RUMPF_LUFT: float = 2.0
## Länge des Korridors der Abfahrtsreihe: `3 · rumpf_l_max + 2 · rumpf_luft` = 70 dp.
const KORRIDOR_L: float = 3.0 * RUMPF_L_MAX + 2.0 * RUMPF_LUFT
## Schritte, die die Marke im Rückfall auf der Winkelhalbierenden nach außen rückt (je `marke_mass`).
const MARKE_SCHRITTE: int = 6
## Ab diesen Kosten hat ein Sektor eine Kollision.
const KOLLISION: float = 1000.0

const RUECKFALL_KEINER: StringName = &""
const RUECKFALL_AUSSEN: StringName = &"aussen"
const RUECKFALL_NAECHSTER: StringName = &"naechster"
const RUECKFALL_WENIGSTE: StringName = &"wenigste"
const NAME_VOLL: StringName = &"voll"
const NAME_UMBRUCH: StringName = &"umbruch"
const NAME_GEKUERZT: StringName = &"gekuerzt"
const FRACHT_FUENF: StringName = &"fuenf"
const FRACHT_EINS: StringName = &"eins"
const SEITE_LAND: StringName = &"land"
const SEITE_SEE: StringName = &"see"


## Geometrie eines Hafens im aktuellen Ausschnitt, alle Lagen in Bild-dp.
class Eingabe extends RefCounted:
	var kennung: int = 0
	## Lage des Hafenkerns.
	var ort: Vector2 = Vector2.ZERO
	## Bildrand (Übersicht) bzw. Rand der Welt (Nahsicht) für die 12-dp-Regel.
	var rand: Rect2 = Rect2()
	## Richtungen der eigenen Routen ab dem Hafen.
	var eigene_routen: PackedVector2Array = PackedVector2Array()
	## Je eigener Route: läuft sie ab dem Hafen in Hin-Richtung (Seite des Korridors, [method korridor_normale]); fehlt der
	## Eintrag, gilt `false` (Story 018).
	var eigene_hin: Array[bool] = []
	## Richtungen der fremden Routen ab dem Hafen.
	var fremde_routen: PackedVector2Array = PackedVector2Array()
	## Fremde Routen in der Nähe als Polylinien (für den Korridor, Formel `dichte_stufe`).
	var fremde_strecken: Array[PackedVector2Array] = []
	## Land-Umrisse (für den Vorzug des Namens).
	var land: Array[PackedVector2Array] = []
	## `namen_seite` aus Weltdaten: `land` oder `see`.
	var namen_seite: StringName = SEITE_LAND
	## Breite des Namens einzeilig und gekürzt in dp.
	var name_breite: float = 40.0
	var name_kurz_breite: float = 20.0
	## Engpass am Hafen (für den Besitzer des Spielers): Die Marke wählt zuerst.
	var engpass: bool = false
	## Stehende und gewählte Bahnen der Prognose. Ohne Wirkung: Das Bahnenband ist immer belegt (Regel 10, AC-16).
	var bahnen: int = 0
	## Feste Elemente anderer Häfen (Kerne, Ringe, Beschriftung) als Rechtecke.
	var hindernisse: Array[Rect2] = []
	## Routenstücke, die diesen Hafen nicht berühren, als Polylinien in Bild-dp (Story 017, AC-32): Ein Kandidat, der eines
	## mit `platz_luft` plus halber Routenstärke berührt, hat je Stück eine Kollision. Die Routen ab dem Hafen zählt das
	## Sektormodell.
	var strecken: Array[PackedVector2Array] = []
	## Dichte-Stufe des letzten Laufs; 0 ohne Lauf (Hysterese).
	var stufe_vorher: int = 0
	## Mindestens eine eigene Linie wendet hier (Formel `ringe_ueberlappen`).
	var wendet_eigene_linie: bool = false


## Ergebnis je Hafen.
class Ergebnis extends RefCounted:
	var kennung: int = 0
	## Sektor der Engpass-Marke; −1 ohne Engpass.
	var marke_sektor: int = -1
	## Abstand der Marke vom Hafenkern in dp (größer als `platz_abstand` nach dem Rückfall „außen“).
	var marke_abstand: float = 0.0
	var marke_rueckfall: StringName = RUECKFALL_KEINER
	## Richtung der Marke vom Hafenkern (Einheitsvektor): die Winkelhalbierende des Sektors, im Rückfall „wenigste“ die der
	## größten Lücke zwischen den Routen (Story 026). `ZERO` ohne Engpass.
	var marke_richtung: Vector2 = Vector2.ZERO
	var fracht_sektor: int = -1
	## `fuenf` (5 Punkte plus Zahl) oder `eins` (1 Punkt plus Zahl, Platzmangel).
	var fracht_form: StringName = FRACHT_FUENF
	var name_sektor: int = -1
	## Abstand des Namens vom Hafenkern in dp (im Sektor der Frachtpunkte außen hinter ihnen).
	var name_abstand: float = 0.0
	## `voll`, `umbruch` (zweizeilig) oder `gekuerzt`.
	var name_form: StringName = NAME_VOLL
	## Sektor des Reede-Felds; −1, wenn kein Sektor ohne Kollision frei ist.
	var reede_sektor: int = -1
	## Dichte-Stufe 1, 2 oder 3.
	var stufe: int = 1
	## Ringstapel überlappen mit einem Nachbarn: ein Ring und die Ziffer (gesetzt von [Platzwahl]).
	var ring_einzeln: bool = false


## Normale der Seite, auf der Korridor und Abfahrtsreihe neben der Route [param d] (Richtung ab dem Hafen) liegen: gegenüber
## den Stundenmarken, die rechts in Hin-Richtung stehen ([method EbeneHafen.stundenmarken]). [param hin] `true`, wenn die
## Route ab dem Hafen in Hin-Richtung läuft: dann links von [param d], sonst rechts (Story 018; eine Quelle für Platzwahl und
## Zeichnung).
static func korridor_normale(d: Vector2, hin: bool) -> Vector2:
	var n: Vector2 = d.normalized().orthogonal()
	return n if hin else -n


## Sektor der Richtung [param richtung] (0 rechts, im Uhrzeigersinn bei nach unten zeigendem Bild-y).
static func sektor(richtung: Vector2) -> int:
	var grad: float = fposmod(rad_to_deg(richtung.angle()), 360.0)
	return mini(int(floor(grad / 30.0)), SEKTOREN - 1)


## Einheitsvektor der Winkelhalbierenden von Sektor [param s].
static func mitte(s: int) -> Vector2:
	return Vector2.from_angle(deg_to_rad(30.0 * s + 15.0))


## `platz_kosten = 1000 · kollisionen + 10 · schritte_vorzug + 0,01 · sektor_nr`.
static func platz_kosten(kollisionen: int, schritte_vorzug: int, sektor_nr: int) -> float:
	return KOLLISION * kollisionen + 10.0 * schritte_vorzug + 0.01 * sektor_nr


## Sektorschritte zwischen [param a] und [param b] auf dem Kreis (0 bis 6).
static func schritte(a: int, b: int) -> int:
	var d: int = absi(a - b) % SEKTOREN
	return mini(d, SEKTOREN - d)


## Mitte der größten zusammenhängenden Folge routenfreier Sektoren (bei gerader Länge die kleinere Mitte; bei gleich langen
## Folgen die mit dem kleineren Anfang). [param belegt] markiert Routensektoren. −1, wenn alle belegt sind.
## [param ausser] schließt Folgen mit diesen Mitten aus (Rückfall „nächstgrößerer Sektor“).
static func groesste_freie_mitte(belegt: Array[bool], ausser: Array[int] = []) -> int:
	var folgen: Array[Array] = _freie_folgen(belegt)
	var beste: Array = []
	for f: Array in folgen:
		var m: int = f[(f.size() - 1) / 2]
		if ausser.has(m):
			continue
		if beste.is_empty() or f.size() > beste.size():
			beste = f
	return -1 if beste.is_empty() else int(beste[(beste.size() - 1) / 2])


## Rechnet die Platzwahl für [param e] mit den Werten [param w].
static func rechnen(e: Eingabe, w: KarteWerte) -> Ergebnis:
	var erg: Ergebnis = Ergebnis.new()
	erg.kennung = e.kennung
	var routen: Array[int] = []
	routen.resize(SEKTOREN)
	var fest: Array[int] = []
	fest.resize(SEKTOREN)
	for r: Vector2 in e.fremde_routen:
		routen[sektor(r)] += 1
	for r: Vector2 in e.eigene_routen:
		var s: int = sektor(r)
		routen[s] += 1
		# Bahnenband (immer belegt, auch ohne Prognose) und Korridor der Abfahrtsreihe.
		fest[s] += 2
	var belegt: Array[bool] = []
	for s: int in SEKTOREN:
		belegt.append(routen[s] > 0)
	var gewaehlt: Array[Rect2] = []
	var marke_rect: Rect2 = Rect2()
	var marke_mass: Vector2 = Vector2(w.marke_mass, w.marke_mass)

	if e.engpass:
		var vorzug: int = groesste_freie_mitte(belegt)
		var kosten: Callable = func(s: int) -> float:
			return platz_kosten(_kollisionen(e, w, routen, fest, gewaehlt, s, w.platz_abstand, marke_mass), \
					0 if vorzug < 0 else schritte(s, vorzug), s)
		var s_m: int = _beste(kosten)
		erg.marke_sektor = s_m
		erg.marke_abstand = w.platz_abstand
		if kosten.call(s_m) >= KOLLISION:
			_marke_rueckfall(e, w, routen, fest, gewaehlt, belegt, erg)
		_marke_abstaende(e, w, erg, not belegt.has(false))
		marke_rect = Rect2(e.ort + erg.marke_richtung * erg.marke_abstand - marke_mass * 0.5, marke_mass)
		# Name und Frachtpunkte halten `marke_luft_platz` statt `platz_luft` zur Marke (AC-37).
		gewaehlt.append(marke_rect.grow(maxf(0.0, w.marke_luft_platz - w.platz_luft)))

	# Frachtpunkte wählen immer, auch bei 0 Punkten, mit der Ausdehnung von 5 Punkten plus Zahl.
	var fracht_mass: Vector2 = Vector2(w.fracht_b, w.zeile_h)
	var s_f: int = _beste(_ohne_vorzug(e, w, routen, fest, gewaehlt, fracht_mass))
	if _ohne_vorzug(e, w, routen, fest, gewaehlt, fracht_mass).call(s_f) >= KOLLISION:
		fracht_mass = Vector2(w.fracht_klein_b, w.zeile_h)
		erg.fracht_form = FRACHT_EINS
		s_f = _beste(_ohne_vorzug(e, w, routen, fest, gewaehlt, fracht_mass))
	erg.fracht_sektor = s_f
	var fracht_rect: Rect2 = _rect(e.ort, s_f, w.platz_abstand, fracht_mass)
	gewaehlt.append(fracht_rect)

	# Name: wandern (Sektorwahl), umbrechen, zuletzt kürzen. Im Sektor der Frachtpunkte steht er außen hinter ihnen
	# (Art Bible: Kern, Ringe, Frachtpunkte, dann der Name mit 4 dp Abstand).
	var vorzug_name: Array[int] = _vorzug_name(e, w)
	var name_r: Callable = func(s: int, mass: Vector2) -> float:
		if s != s_f:
			return w.platz_abstand
		var r: float = w.platz_abstand
		while _rect(e.ort, s, r, mass).grow(w.platz_luft).intersects(fracht_rect) and r < w.platz_abstand + 200.0:
			r += 2.0
		return r
	var formen: Array[Array] = [[NAME_VOLL, Vector2(e.name_breite, w.zeile_h)],
			[NAME_UMBRUCH, Vector2(ceilf(e.name_breite * 0.5), 2.0 * w.zeile_h)],
			[NAME_GEKUERZT, Vector2(e.name_kurz_breite, w.zeile_h)]]
	var name_mass: Vector2 = Vector2.ZERO
	for form: Array in formen:
		name_mass = form[1] as Vector2
		var k_name: Callable = func(s: int) -> float:
			return platz_kosten(_kollisionen(e, w, routen, fest, gewaehlt, s, name_r.call(s, name_mass), name_mass), \
					_schritte_zu(s, vorzug_name), s)
		erg.name_sektor = _beste(k_name)
		erg.name_form = form[0] as StringName
		if k_name.call(erg.name_sektor) < KOLLISION:
			break
	erg.name_abstand = name_r.call(erg.name_sektor, name_mass)
	gewaehlt.append(_rect(e.ort, erg.name_sektor, erg.name_abstand, name_mass))

	# Reede-Feld mit 1 Rumpf plus Ziffer, nie im Sektor der Marke.
	var reede_mass: Vector2 = Vector2(RUMPF_L_MAX + w.zeile_h, w.zeile_h)
	var k_reede: Callable = _ohne_vorzug(e, w, routen, fest, gewaehlt, reede_mass)
	var s_r: int = -1
	var bester: float = INF
	for s: int in SEKTOREN:
		if s == erg.marke_sektor:
			continue
		var k: float = k_reede.call(s)
		if k < bester:
			bester = k
			s_r = s
	erg.reede_sektor = s_r if bester < KOLLISION else -1

	erg.stufe = dichte_stufe(e, w, marke_rect if e.engpass else Rect2(), erg.reede_sektor >= 0)
	return erg


## `dichte_stufe` mit Hysterese: 3, wenn weder Abfahrtsreihe (1 Rumpf plus Ziffer) noch Reede Platz finden; 2, wenn ein
## Korridor eine fremde Route, die Engpass-Marke [param marke] oder eine Bahn berührt; sonst 1. Eine niedrigere Stufe als
## [member Eingabe.stufe_vorher] gilt erst, wenn ihr Platz auch mit `dichte_puffer` frei ist.
static func dichte_stufe(e: Eingabe, w: KarteWerte, marke: Rect2, reede_platz: bool) -> int:
	var roh: int = _stufe(e, w, marke, reede_platz, 0.0)
	if e.stufe_vorher <= 0 or roh >= e.stufe_vorher:
		return roh
	return mini(e.stufe_vorher, _stufe(e, w, marke, reede_platz, w.dichte_puffer))


static func _stufe(e: Eingabe, w: KarteWerte, marke: Rect2, reede_platz: bool, puffer: float) -> int:
	var reihe_kurz: bool = false
	for i: int in e.eigene_routen.size():
		var r: Vector2 = e.eigene_routen[i]
		if _korridor_frei(e, w, r, RUMPF_L_MAX + w.zeile_h, marke, puffer, true, _hin(e, i)):
			reihe_kurz = true
			break
	if not reihe_kurz and not reede_platz:
		return 3
	for i: int in e.eigene_routen.size():
		if not _korridor_frei(e, w, e.eigene_routen[i], KORRIDOR_L, marke, puffer, false, _hin(e, i)):
			return 2
	return 1


static func _hin(e: Eingabe, i: int) -> bool:
	return i < e.eigene_hin.size() and e.eigene_hin[i]


# Korridor der Abfahrtsreihe an der eigenen Route [param r]: ab `korridor_start`, Länge [param laenge], Mittelachse
# `korridor_achse` neben der Route. Frei, wenn keine fremde Route, keine Marke und kein Bahnenband einer anderen eigenen
# Route näher als halbe Korridorbreite plus [param puffer] liegt; [param mit_rand] prüft auch den Bildrand.
static func _korridor_frei(e: Eingabe, w: KarteWerte, r: Vector2, laenge: float, marke: Rect2, puffer: float,
		mit_rand: bool, hin: bool = false) -> bool:
	var d: Vector2 = r.normalized()
	var n: Vector2 = korridor_normale(d, hin)
	var a: Vector2 = e.ort + d * w.korridor_start + n * w.korridor_achse
	var b: Vector2 = a + d * laenge
	var halb: float = w.korridor_b * 0.5 + puffer
	if mit_rand and not (_innen(e.rand.grow(-w.platz_rand), a) and _innen(e.rand.grow(-w.platz_rand), b)):
		return false
	for strecke: PackedVector2Array in e.fremde_strecken:
		for i: int in range(1, strecke.size()):
			if _abstand_strecken(a, b, strecke[i - 1], strecke[i]) < halb:
				return false
	if marke.has_area() and _strecke_trifft_rect(a, b, marke.grow(halb)):
		return false
	for andere: Vector2 in e.eigene_routen:
		if andere == r:
			continue
		var d2: Vector2 = andere.normalized()
		var n2: Vector2 = Vector2(-d2.y, d2.x)
		var ba: Vector2 = e.ort + d2 * w.korridor_start - n2 * w.bahnenband * 0.5
		var bb: Vector2 = ba + d2 * KORRIDOR_L
		if _abstand_strecken(a, b, ba, bb) < halb + w.bahnenband * 0.5:
			return false
	return true


## Kleinster Abstand der Markenmitte vom Hafenkern, bei dem die Marke (halbe Diagonale plus halber Rand) `marke_luft` zum
## Ringstapel (immer vier Ringe, `R_STAPEL`) hält: 19 + 4 + 8 + 1 = 32 dp mit den Startwerten.
static func marke_r_min(w: KarteWerte) -> float:
	return KarteFormeln.R_STAPEL + w.marke_luft + w.marke_mass * 0.5 + w.marke_rand * 0.5


## Kleinster Abstand (Kante zu Kante) einer Marke mit Mitte [param mitte] zu den Routen ab [param ort] in den Richtungen
## [param routen] (als Strahlen; Marke als Kreis um die halbe Diagonale plus halben Rand, Route mit halbem Strich); INF ohne
## Route.
static func marke_routen_luft(ort: Vector2, mitte: Vector2, routen: PackedVector2Array, w: KarteWerte) -> float:
	var aus: float = INF
	var h: float = w.marke_mass * 0.5 + w.marke_rand * 0.5 + w.eigene_strich * 0.5
	for r: Vector2 in routen:
		if r == Vector2.ZERO:
			continue
		var d: Vector2 = r.normalized()
		var t: float = maxf(0.0, (mitte - ort).dot(d))
		aus = minf(aus, mitte.distance_to(ort + d * t) - h)
	return aus


## Winkelhalbierende der größten Lücke zwischen den Richtungen [param routen]; `Vector2.RIGHT` ohne Route.
static func groesste_luecke(routen: PackedVector2Array) -> Vector2:
	var winkel: Array[float] = []
	for r: Vector2 in routen:
		if r != Vector2.ZERO:
			winkel.append(fposmod(r.angle(), TAU))
	if winkel.is_empty():
		return Vector2.RIGHT
	winkel.sort()
	var beste: float = -1.0
	var mitte: float = 0.0
	for i: int in winkel.size():
		var a: float = winkel[i]
		var b: float = winkel[(i + 1) % winkel.size()] + (TAU if i == winkel.size() - 1 else 0.0)
		if b - a > beste + 0.000001:
			beste = b - a
			mitte = (a + b) * 0.5
	return Vector2.from_angle(mitte)


# Abstände der Marke (Engpass Visual/Audio „Platzwahl“, AC-37; Story 026): Mitte mindestens [method marke_r_min] vom Kern,
# `marke_luft` zu jeder Route, `platz_rand` zum Bildrand, `platz_luft` zu Hindernissen. Hat jeder Sektor eine Route
# ([param alle_belegt]), steht die Marke auf der Winkelhalbierenden der größten Lücke zwischen den Routen. Sie rückt in 2-dp-Schritten
# nach außen, bis alles gilt, höchstens `MARKE_SCHRITTE · marke_mass` über `platz_abstand`; sonst bleibt der kleinste Abstand
# mit der größten Routen-Luft (die Marke entfällt nie).
static func _marke_abstaende(e: Eingabe, w: KarteWerte, erg: Ergebnis, alle_belegt: bool) -> void:
	var routen: PackedVector2Array = e.eigene_routen.duplicate()
	routen.append_array(e.fremde_routen)
	var richtung: Vector2 = mitte(erg.marke_sektor)
	if alle_belegt and not routen.is_empty():
		richtung = groesste_luecke(routen)
		erg.marke_sektor = sektor(richtung)
	erg.marke_richtung = richtung
	var mass: Vector2 = Vector2(w.marke_mass, w.marke_mass)
	var r: float = maxf(erg.marke_abstand, marke_r_min(w))
	var grenze: float = w.platz_abstand + MARKE_SCHRITTE * w.marke_mass
	var beste_r: float = r
	var beste_luft: float = -INF
	while r <= grenze:
		var m: Vector2 = e.ort + richtung * r
		var luft: float = marke_routen_luft(e.ort, m, routen, w)
		var rect: Rect2 = Rect2(m - mass * 0.5, mass)
		var frei: bool = luft >= w.marke_luft and (not e.rand.has_area() or e.rand.grow(-w.platz_rand).encloses(rect))
		if frei:
			for h: Rect2 in e.hindernisse:
				if rect.grow(w.platz_luft).intersects(h):
					frei = false
					break
		if frei:
			erg.marke_abstand = r
			return
		if luft > beste_luft + 0.5:
			beste_luft = luft
			beste_r = r
		r += 2.0
	erg.marke_abstand = beste_r


static func _marke_rueckfall(e: Eingabe, w: KarteWerte, routen: Array[int], fest: Array[int], gewaehlt: Array[Rect2],
		belegt: Array[bool], erg: Ergebnis) -> void:
	var mass: Vector2 = Vector2(w.marke_mass, w.marke_mass)
	var versucht: Array[int] = []
	while true:
		var s: int = groesste_freie_mitte(belegt, versucht)
		if s < 0:
			break
		versucht.append(s)
		for k: int in range(1, MARKE_SCHRITTE + 1):
			var r: float = w.platz_abstand + k * w.marke_mass
			if _kollisionen(e, w, routen, fest, gewaehlt, s, r, mass) == 0:
				erg.marke_sektor = s
				erg.marke_abstand = r
				erg.marke_rueckfall = RUECKFALL_AUSSEN if versucht.size() == 1 else RUECKFALL_NAECHSTER
				return
	# Wenigste Kollisionen; die Marke entfällt nie.
	var beste: int = 0
	var wenigste: int = 1 << 30
	for s: int in SEKTOREN:
		var k: int = _kollisionen(e, w, routen, fest, gewaehlt, s, w.platz_abstand, mass)
		if k < wenigste:
			wenigste = k
			beste = s
	erg.marke_sektor = beste
	erg.marke_abstand = w.platz_abstand
	erg.marke_rueckfall = RUECKFALL_WENIGSTE


static func _kollisionen(e: Eingabe, w: KarteWerte, routen: Array[int], fest: Array[int], gewaehlt: Array[Rect2],
		s: int, abstand: float, mass: Vector2) -> int:
	var k: int = routen[s] + fest[s]
	var rect: Rect2 = _rect(e.ort, s, abstand, mass)
	if not e.rand.grow(-w.platz_rand).encloses(rect):
		k += 1
	var mit_luft: Rect2 = rect.grow(w.platz_luft)
	for h: Rect2 in e.hindernisse:
		if mit_luft.intersects(h):
			k += 1
	for g: Rect2 in gewaehlt:
		if mit_luft.intersects(g):
			k += 1
	k += _strecken_kollisionen(e, w, rect)
	return k


# Zahl der Routenstücke aus [member Eingabe.strecken], die [param rect] mit `platz_luft` plus halber Routenstärke berühren.
static func _strecken_kollisionen(e: Eingabe, w: KarteWerte, rect: Rect2) -> int:
	var k: int = 0
	var g: Rect2 = rect.grow(w.platz_luft + w.eigene_strich * 0.5)
	for strecke: PackedVector2Array in e.strecken:
		for i: int in range(1, strecke.size()):
			if _strecke_trifft_rect(strecke[i - 1], strecke[i], g):
				k += 1
				break
	return k


static func _ohne_vorzug(e: Eingabe, w: KarteWerte, routen: Array[int], fest: Array[int], gewaehlt: Array[Rect2],
		mass: Vector2) -> Callable:
	return func(s: int) -> float:
		return platz_kosten(_kollisionen(e, w, routen, fest, gewaehlt, s, w.platz_abstand, mass), 0, s)


static func _beste(kosten: Callable) -> int:
	var beste: int = 0
	var wert: float = INF
	for s: int in SEKTOREN:
		var k: float = kosten.call(s)
		if k < wert:
			wert = k
			beste = s
	return beste


# Vorzugssektoren des Namens: Mittelpunkt im Abstand `vorzug_r` auf Land (`land`) bzw. im Meer (`see`).
static func _vorzug_name(e: Eingabe, w: KarteWerte) -> Array[int]:
	var aus: Array[int] = []
	for s: int in SEKTOREN:
		var p: Vector2 = e.ort + mitte(s) * w.vorzug_r
		var auf_land: bool = false
		for umriss: PackedVector2Array in e.land:
			if Geometry2D.is_point_in_polygon(p, umriss):
				auf_land = true
				break
		if auf_land == (e.namen_seite == SEITE_LAND):
			aus.append(s)
	return aus


static func _schritte_zu(s: int, vorzug: Array[int]) -> int:
	if vorzug.is_empty():
		return 0
	var m: int = SEKTOREN
	for v: int in vorzug:
		m = mini(m, schritte(s, v))
	return m


static func _rect(ort: Vector2, s: int, abstand: float, mass: Vector2) -> Rect2:
	return Rect2(ort + mitte(s) * abstand - mass * 0.5, mass)


static func _freie_folgen(belegt: Array[bool]) -> Array[Array]:
	var folgen: Array[Array] = []
	var start: int = belegt.find(true)
	if start < 0:
		var alle: Array = []
		for s: int in SEKTOREN:
			alle.append(s)
		folgen.append(alle)
		return folgen
	var aktuell: Array = []
	for i: int in range(1, SEKTOREN + 1):
		var s: int = (start + i) % SEKTOREN
		if belegt[s]:
			if not aktuell.is_empty():
				folgen.append(aktuell)
			aktuell = []
		else:
			aktuell.append(s)
	# Gleich lange Folgen: die mit dem kleineren Anfang zuerst.
	folgen.sort_custom(func(x: Array, y: Array) -> bool: return int(x[0]) < int(y[0]))
	return folgen


static func _innen(r: Rect2, p: Vector2) -> bool:
	return p.x >= r.position.x and p.y >= r.position.y and p.x <= r.end.x and p.y <= r.end.y


static func _abstand_strecken(a1: Vector2, b1: Vector2, a2: Vector2, b2: Vector2) -> float:
	var p: PackedVector2Array = Geometry2D.get_closest_points_between_segments(a1, b1, a2, b2)
	return p[0].distance_to(p[1])


static func _strecke_trifft_rect(a: Vector2, b: Vector2, r: Rect2) -> bool:
	if _innen(r, a) or _innen(r, b):
		return true
	var ecken: Array[Vector2] = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i: int in 4:
		if Geometry2D.segment_intersects_segment(a, b, ecken[i], ecken[(i + 1) % 4]) != null:
			return true
	return false
