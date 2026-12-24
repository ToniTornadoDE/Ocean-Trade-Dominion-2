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
## So weit rücken die fünf Frachtpunkte nach außen (dp), bevor 1 Punkt plus Zahl gilt (Regel 10).
const FRACHT_AUSSEN: float = 10.0
## Ab diesen Kosten hat ein Sektor eine Kollision.
const KOLLISION: float = 1000.0
## Kosten je dp Abstand der nächsten Namenskante zum eigenen Kern.
const NAME_NAEHE: float = 0.1
## Kosten des Umbruchs am Leerzeichen gegenüber der vollen Zeile.
const NAME_UMBRUCH_KOSTEN: float = 0.5
## Halbe Seite des Quadrats um den Hafen für die Vorauswahl nach Abstand in dp; Kandidaten außerhalb prüfen alle Elemente.
const NAH_R: float = 120.0
## Rand in dp, in dem die schnellen Vorprüfungen der Geometrie nicht selbst entscheiden (Rundung: `segment_intersects_segment`
## trifft an 2000 dp langen Strahlen noch bei bis zu 0,02 dp Abstand).
const HUELLE_RAND: float = 0.05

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


## Gedrehtes Rechteck (Korridor oder Bahnenband einer eigenen Route) samt achsparalleler Hülle, in Bild-dp.
class Flaeche extends RefCounted:
	var mitte: Vector2 = Vector2.ZERO
	## Längsachse (normiert).
	var achse: Vector2 = Vector2.RIGHT
	## Halbe Maße längs und quer.
	var halb: Vector2 = Vector2.ZERO
	var huelle: Rect2 = Rect2()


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
	## Je eigener Route: Abstand der beiden Hafenkerne im Bild in dp (Regel 10, „Kurze Strecke“); fehlt der Eintrag, gilt
	## die Strecke als lang.
	var eigene_strecken: PackedFloat32Array = PackedFloat32Array()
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
	## Der Name hat ein Leerzeichen und bricht ohne Trennstrich um.
	var name_leerzeichen: bool = false
	## Engpass am Hafen (für den Besitzer des Spielers): Die Marke wählt zuerst.
	var engpass: bool = false
	## Stehende und gewählte Bahnen der Prognose. Ohne Wirkung: Das Bahnenband ist immer belegt (Regel 10, AC-16).
	var bahnen: int = 0
	## Feste Elemente anderer Häfen (Kerne, Ringe, Beschriftung) als Rechtecke.
	var hindernisse: Array[Rect2] = []
	## Kerne aller anderen Häfen: Die Mitte des Namens liegt immer näher an [member ort] als an jedem davon (Regel 10).
	var andere_kerne: PackedVector2Array = PackedVector2Array()
	## Routenstücke, die diesen Hafen nicht berühren, als Polylinien in Bild-dp (Story 017, AC-32): Ein Kandidat, der eines
	## mit `platz_luft` plus halber Routenstärke berührt, hat je Stück eine Kollision. Die Routen ab dem Hafen zählt das
	## Sektormodell.
	var strecken: Array[PackedVector2Array] = []
	## Engpass-Marken anderer Häfen (Rechtecke in Bild-dp, Story 017 AC-32): harte Sperre für Name und Frachtpunkte mit
	## `marke_luft_platz`. Die Marke dieses Hafens hängt nicht davon ab (sie wählt zuerst und nur aus der eigenen Lage).
	var fremde_marken: Array[Rect2] = []
	## Plätze von Name und Frachtpunkten der Häfen, die der Lauf vorher gerechnet hat (Bild-dp; setzt der Lauf, Story 017
	## AC-32): weich wie Hindernisse, damit Namen benachbarter Häfen einander nicht überdecken.
	var belegt_vorher: Array[Rect2] = []
	# Feld innerhalb von `platz_rand` ([method innen]) samt den Werten, für die es gilt.
	var _feld: Rect2 = Rect2()
	var _feld_rand: Rect2 = Rect2()
	var _feld_abzug: float = -1.0
	var _huellen: Array[Rect2] = []
	var _huellen_n: int = -1
	# Korridore und Bänder der eigenen Routen, je Route zwei Einträge ([method PlatzwahlHafen._reihe_flaechen]).
	var _flaechen: Array[Flaeche] = []
	var _flaechen_n: int = -1
	# Fernpunkte der Routen ab dem Hafen, zuerst die eigenen, dann die fremden ([method PlatzwahlHafen._strahl_enden]).
	var _enden: PackedVector2Array = PackedVector2Array()
	var _enden_n: int = -1
	# Hüllen dieser Strahlen, um [constant PlatzwahlHafen.HUELLE_RAND] vergrößert.
	var _enden_huellen: Array[Rect2] = []

	## [method PlatzwahlHafen.innenfeld] von [member rand] mit [param abzug] dp; gerechnet nur, wenn sich eins davon ändert.
	func innen(abzug: float) -> Rect2:
		if abzug != _feld_abzug or rand != _feld_rand:
			_feld = PlatzwahlHafen.innenfeld(rand, abzug)
			_feld_rand = rand
			_feld_abzug = abzug
		return _feld

	## Hüllen der Routenstücke in [member strecken] (einmal je Eingabe gerechnet; für den schnellen Ausschluss).
	func strecken_huellen() -> Array[Rect2]:
		if _huellen_n != strecken.size():
			_huellen = []
			for st: PackedVector2Array in strecken:
				var h: Rect2 = Rect2(st[0], Vector2.ZERO) if st.size() > 0 else Rect2()
				for p: Vector2 in st:
					h = h.expand(p)
				_huellen.append(h)
			_huellen_n = strecken.size()
		return _huellen

	# Vorauswahl nach Abstand: Hindernisse, frühere Plätze und Routenstücke, deren Hülle das Quadrat [member _nah] um den
	# Hafen berührt. Sie gilt für jeden Kandidaten, der samt Luft in diesem Quadrat liegt; einmal je Lauf gerechnet.
	var _nah: Rect2 = Rect2()
	var _nah_rects: Array[Rect2] = []
	var _nah_strecken: PackedInt32Array = PackedInt32Array()
	# Die Kerne aus [member andere_kerne] als (Abstandsquadrat zum eigenen Kern, x, y), aufsteigend.
	var _kerne_nach_abstand: PackedVector3Array = PackedVector3Array()
	# Zweite Stufe der Namenswahl: ohne die Kosten je dp Abstand ([constant NAME_NAEHE]).
	var _ohne_naehe: bool = false
	# Letzte Stufe der Namenswahl: Nur die Mitte des Namens muss näher am eigenen Hafen liegen, nicht auch die Kante.
	var _nur_mitte: bool = false
	# Probe der Frachtwahl: ohne die Prüfung gegen Linien im Nachbarsektor.
	var _fracht_auf_linie: bool = false

	## Rechnet die Vorauswahl nach Abstand neu; am Beginn jedes [method PlatzwahlHafen.rechnen].
	func nah_setzen() -> void:
		_nah = Rect2(ort - Vector2.ONE * NAH_R, Vector2.ONE * 2.0 * NAH_R)
		_nah_rects = []
		_nah_strecken = PackedInt32Array()
		_kerne_nach_abstand = PackedVector3Array()
		for k: Vector2 in andere_kerne:
			_kerne_nach_abstand.append(Vector3(k.distance_squared_to(ort), k.x, k.y))
		_kerne_nach_abstand.sort()
		for liste: Array[Rect2] in [hindernisse, belegt_vorher]:
			for h: Rect2 in liste:
				if _nah.intersects(h, true):
					_nah_rects.append(h)
		var huellen: Array[Rect2] = strecken_huellen()
		for n: int in strecken.size():
			if _nah.intersects(huellen[n], true):
				_nah_strecken.append(n)

	## Breite der breiteren Zeile des umgebrochenen Namens ([method name_zeilen]); ≤ 0: halbe `name_breite`.
	var name_umbruch_breite: float = 0.0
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
	## Radius des Bogens der Frachtpunkte in dp (`EbeneFracht.radius`, größer nach dem Ausweichen nach außen; Story 026).
	var fracht_radius: float = 0.0
	## `fuenf` (5 Punkte plus Zahl) oder `eins` (1 Punkt plus Zahl, Platzmangel).
	var fracht_form: StringName = FRACHT_FUENF
	var name_sektor: int = -1
	## Abstand des Namens vom Hafenkern in dp (im Sektor der Frachtpunkte außen hinter ihnen).
	var name_abstand: float = 0.0
	## Mitte des Namens ab dem Hafenkern in dp. Auf einem Direktplatz neben dem Hafen liegt sie nicht auf der
	## Winkelhalbierenden von [member name_sektor].
	var name_versatz: Vector2 = Vector2.ZERO
	## `voll`, `umbruch` (zweizeilig) oder `gekuerzt`.
	var name_form: StringName = NAME_VOLL
	## Sektor des Reede-Felds; −1, wenn kein Sektor ohne Kollision frei ist.
	var reede_sektor: int = -1
	## Dichte-Stufe 1, 2 oder 3.
	var stufe: int = 1
	## Ringstapel überlappen mit einem Nachbarn: ein Ring und die Ziffer (gesetzt von [Platzwahl]).
	var ring_einzeln: bool = false
	## Plätze von Name, Frachtpunkten und Marke ab dem Hafenkern in dp; die Zahl einer kurzen Strecke weicht ihnen beim
	## Zeichnen aus ([method EbeneStehend.bauen]).
	var plaetze: Array[Rect2] = []


## Normale der Seite, auf der Korridor und Abfahrtsreihe neben der Route [param d] (Richtung ab dem Hafen) liegen: auf der
## Seite der Stundenmarken, die rechts in Hin-Richtung stehen ([method EbeneHafen.stundenmarken]), gegenüber dem Bahnenband
## der eigenen Route, das [method Karte.versetzt] links in Hin-Richtung legt (Entscheidung des Nutzers 2026-12-22, Frage 8b
## Variante A; GDD `korridor_l`). [param hin] `true`, wenn die Route ab dem Hafen in Hin-Richtung läuft: dann rechts von
## [param d], sonst links (Story 018; eine Quelle für Platzwahl und Zeichnung).
static func korridor_normale(d: Vector2, hin: bool) -> Vector2:
	var n: Vector2 = d.normalized().orthogonal()
	return -n if hin else n


## Kurze Strecke (GDD Regel 10, Formel `dichte_stufe`): Liegen die Kerne im Bild weniger als `2 · (korridor_start +
## rumpf_l_max)` = 106 dp auseinander, steht die Abfahrtsreihe als ein Rumpf in der Hälfte des eigenen Hafens.
static func kurze_strecke(strecke: float, w: KarteWerte) -> bool:
	return strecke < 2.0 * (w.korridor_start + RUMPF_L_MAX)


## Beginn der Abfahrtsreihe ab dem Hafenkern für einen Rumpf der Länge [param laenge]: Er endet auf kurzer Strecke
## spätestens in ihrer Mitte, beginnt aber nie im Hafenkern (GDD `reihe_start`).
static func reihe_start(strecke: float, laenge: float, w: KarteWerte) -> float:
	if not kurze_strecke(strecke, w):
		return w.korridor_start
	return clampf(strecke * 0.5 - laenge, w.hafen_d * 0.5 + RUMPF_LUFT, w.korridor_start)


# Korridor der Abfahrtsreihe neben einer Route mit dem Kernabstand [param strecke]: x Beginn ab dem Kern, y Länge. Auf kurzer
# Strecke bis zu ihrer Mitte, mindestens ein Rumpf; die Zahl daneben hält er nicht frei, sie weicht beim Zeichnen aus
# ([method EbeneStehend.bauen]).
static func _korridor_mass(strecke: float, w: KarteWerte) -> Vector2:
	if not kurze_strecke(strecke, w):
		return Vector2(w.korridor_start, KORRIDOR_L)
	var beginn: float = reihe_start(strecke, RUMPF_L_MAX, w)
	return Vector2(beginn, maxf(strecke * 0.5 - beginn, RUMPF_L_MAX))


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


## [param rand] auf jeder Seite um [param abzug] dp verkleinert. Ist er in einer Richtung zu schmal, hat das Feld dort die
## Größe 0 in der Mitte und nie eine negative (`Rect2.encloses` meldet sonst bei jedem Aufruf einen Fehler).
static func innenfeld(rand: Rect2, abzug: float) -> Rect2:
	var feld: Rect2 = rand.grow(-abzug)
	for achse: int in 2:
		if feld.size[achse] < 0.0:
			feld.position[achse] = rand.position[achse] + rand.size[achse] * 0.5
			feld.size[achse] = 0.0
	return feld


## Rechnet die Platzwahl für [param e] mit den Werten [param w].
static func rechnen(e: Eingabe, w: KarteWerte) -> Ergebnis:
	return _rechnen(e, w, false)


## Nur die Engpass-Marke von [param e] (Sektor, Richtung, Abstand), ohne Name, Frachtpunkte und Reede: Die Marke wählt
## zuerst und nur aus der eigenen Lage, also gleich wie in [method rechnen] (Story 017 AC-32: Sperre für andere Häfen).
static func nur_marke(e: Eingabe, w: KarteWerte) -> Ergebnis:
	return _rechnen(e, w, true)


static func _rechnen(e: Eingabe, w: KarteWerte, nur_marke_rechnen: bool) -> Ergebnis:
	var erg: Ergebnis = Ergebnis.new()
	erg.kennung = e.kennung
	e.nah_setzen()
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
		# Bewertet dort, wo die Marke steht: Sie beginnt erst bei `marke_r_min`, sonst läuft sie am Bildrand hinaus (AC-37).
		var r_marke: float = maxf(w.platz_abstand, marke_r_min(w))
		var kosten: Callable = func(s: int) -> float:
			return platz_kosten(_kollisionen(e, w, routen, fest, gewaehlt, s, r_marke, marke_mass), \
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
	if nur_marke_rechnen:
		return erg

	# Frachtpunkte wählen immer, auch bei 0 Punkten, mit dem Platz von 5 Punkten plus Zahl auf dem Bogen um den Hafen
	# ([method EbeneFracht.platz], Story 026: Bogen statt Rechteck). Name und Frachtpunkte weichen nach ihren Stufen aus
	# (Engpass Visual „Platzwahl“): Form für Form über die Sektoren, danach in der kleinsten Form nach außen; die Marke ist
	# dabei eine harte Sperre, nie ein Rückfallplatz (AC-37).
	var hart: Array[Rect2] = []
	if e.engpass:
		hart.append(marke_rect.grow(w.marke_luft_platz))
	for m: Rect2 in e.fremde_marken:
		hart.append(m.grow(w.marke_luft_platz))
	# Die Frachtpunkte stehen von der Namensseite abgewandt, damit der Name nah am Hafen bleibt.
	var vorzug_name: Array[int] = _vorzug_name(e, w)
	var r0_f: float = EbeneFracht.radius(w)
	# Weiter als `reich_f` liegt kein Teil eines Frachtbogens vom Kern: Marken dahinter fallen vorab weg.
	var reich_f: float = r0_f + MARKE_SCHRITTE * w.marke_mass + w.fracht_zahl_stellen * w.zeile_h + w.zeile_h + w.fracht_d
	var bereich_f: Rect2 = Rect2(e.ort - Vector2.ONE * reich_f, Vector2.ONE * 2.0 * reich_f)
	var hart_f: Array[Rect2] = []
	for h: Rect2 in hart:
		if bereich_f.intersects(h):
			hart_f.append(h)
	var massen: Dictionary[StringName, Vector2] = {NAME_VOLL: Vector2(e.name_breite, w.zeile_h),
			NAME_UMBRUCH: Vector2(e.name_umbruch_breite if e.name_umbruch_breite > 0.0 else ceilf(e.name_breite * 0.5),
					2.0 * w.zeile_h),
			NAME_GEKUERZT: Vector2(e.name_kurz_breite, w.zeile_h)}
	# Der Direktplatz neben dem Hafen geht den Frachtpunkten vor, solange sie und das Reede-Feld noch Platz finden.
	var direkt: Array = _name_direkt(e, w, gewaehlt, hart, massen, vorzug_name)
	var wahl_f: Array = []
	# Sucht den Platz einer Stufe: 0 neben dem Direktplatz, 1 nur vom Namen abgewandt, 2 ohne Vorzug. Liefert die Wahl und ob
	# sie ohne Kollision steht und dem Reede-Feld einen Platz lässt.
	var suche_f: Callable = func(stufe: int, formen: Array, aussen: float) -> Array:
		var belegt_f: Array[Rect2] = gewaehlt.duplicate()
		if stufe == 0:
			var mass_d: Vector2 = massen[direkt[0] as StringName]
			belegt_f.append(Rect2(e.ort + (direkt[1] as Vector2) - mass_d * 0.5, mass_d))
		var ohne_vorzug: bool = stufe == 2 or vorzug_name.is_empty()
		var wahl: Array = _platz_suchen(e, w, routen, fest, belegt_f, hart_f, formen,
				func(form: StringName, s: int, r: float) -> Array[Rect2]: return EbeneFracht.platz(e.ort, s, form, r, w),
				func(_form: StringName, _s: int) -> float: return r0_f,
				func(s: int) -> int: return 0 if ohne_vorzug else SEKTOREN / 2 - _schritte_zu(s, vorzug_name), false,
				aussen)
		if int(wahl[3]) > 0:
			return [wahl, false]
		belegt_f.append_array(EbeneFracht.platz(e.ort, int(wahl[1]), wahl[0] as StringName, float(wahl[2]), w))
		return [wahl, _reede_bleibt(e, w, routen, fest, belegt_f, erg.marke_sektor)]
	var stufen_f: Array = range(1 if direkt.is_empty() else 0, 3)
	var reede_frei: bool = false
	var stufe_f: int = 0
	for stufe: int in stufen_f:
		var fund: Array = suche_f.call(stufe, [FRACHT_FUENF, FRACHT_EINS], 0.0)
		stufe_f = stufe
		wahl_f = fund[0]
		reede_frei = fund[1]
		if reede_frei:
			break
	if not reede_frei and wahl_f[0] == FRACHT_FUENF:
		# Kostet erst der Abstand zu den Linien das Reede-Feld seinen Platz, gilt 1 Punkt plus Zahl (Platzmangel).
		e._fracht_auf_linie = true
		var vorher: bool = stufen_f.any(func(stufe: int) -> bool: return suche_f.call(stufe, [FRACHT_FUENF, FRACHT_EINS], 0.0)[1])
		e._fracht_auf_linie = false
		if vorher:
			var fund: Array = suche_f.call(1, [FRACHT_EINS], 0.0)
			if fund[1]:
				stufe_f = 1
				wahl_f = fund[0]
				reede_frei = true
	if wahl_f[0] == FRACHT_EINS:
		# Bevor 1 Punkt gilt, rücken die fünf Punkte nach außen, wenn das weder den Direktplatz noch das Reede-Feld kostet.
		var weiter: Array = suche_f.call(stufe_f, [FRACHT_FUENF, FRACHT_EINS], FRACHT_AUSSEN)
		if weiter[0][0] == FRACHT_FUENF and int(weiter[0][3]) == 0 and (weiter[1] or not reede_frei):
			wahl_f = weiter[0]
	erg.fracht_form = wahl_f[0] as StringName
	erg.fracht_sektor = int(wahl_f[1])
	erg.fracht_radius = float(wahl_f[2])
	var fracht_rects: Array[Rect2] = EbeneFracht.platz(e.ort, erg.fracht_sektor, erg.fracht_form, erg.fracht_radius, w)
	gewaehlt.append_array(fracht_rects)

	# Name: wandern (Sektorwahl), umbrechen, zuletzt kürzen. Er steht außerhalb des Viererstapels und hinter dem Platz der
	# Frachtpunkte (Art Bible: Kern, Ringe, Frachtpunkte, dann der Name mit 4 dp Abstand).
	var enden: PackedVector2Array = _strahl_enden(e)
	# Abstand im Sektor: außerhalb des Stapels, hinter dem Frachtbogen und so weit außen, dass der Name `platz_luft` zu
	# den Routen ab dem Hafen hält, wenn das innerhalb von `NAME_RUECKEN_MAX` dp geht (zwei Routen 60° auseinander lassen
	# erst weiter außen Platz für einen breiten Namen).
	var name_r: Callable = func(form: StringName, s: int) -> float:
		var mass: Vector2 = massen[form]
		var r: float = r_aussen(s, mass, w)
		var r_start: float = r
		var achse: Vector2 = mitte(s)
		while r < w.platz_abstand + 200.0:
			var frei: bool = true
			var platz: Rect2 = Rect2(e.ort + achse * r - mass * 0.5, mass)
			var platz_luft: Rect2 = platz.grow(w.platz_luft)
			for f: Rect2 in fracht_rects:
				if platz_luft.intersects(f):
					frei = false
					break
			if frei and r < r_start + NAME_RUECKEN_MAX:
				var g: Rect2 = platz.grow(w.platz_luft + w.eigene_strich * 0.5)
				for i: int in enden.size():
					if e._enden_huellen[i].intersects(g) and _strecke_trifft_rect(e.ort, enden[i], g):
						frei = false
						break
				# Korridor und Bahnenband der eigenen Routen (Regel 10) wie die Routen: lieber rücken als wandern.
				if frei and _korridor_treffer(e, w, [platz], platz, true, 0) > 0:
					frei = false
			# Weiter außen bleibt die Mitte im Gebiet des Nachbarn; die Lage scheidet ohnehin aus.
			if frei or not _mitte_im_gebiet(e, e.ort + achse * r):
				break
			r += 2.0
		return r
	if not direkt.is_empty():
		# Fanden die Frachtpunkte neben ihm keinen Platz, gilt der Direktplatz nur, wenn er auch zu ihnen frei ist.
		direkt = _name_direkt(e, w, gewaehlt, hart, massen, vorzug_name)
	if not direkt.is_empty():
		var mass_n: Vector2 = massen[direkt[0] as StringName]
		var mit_name: Array[Rect2] = gewaehlt.duplicate()
		mit_name.append(Rect2(e.ort + (direkt[1] as Vector2) - mass_n * 0.5, mass_n))
		if not _reede_bleibt(e, w, routen, fest, mit_name, erg.marke_sektor):
			direkt = []
	if not direkt.is_empty():
		erg.name_form = direkt[0] as StringName
		erg.name_versatz = direkt[1] as Vector2
		erg.name_sektor = sektor(erg.name_versatz)
		erg.name_abstand = erg.name_versatz.length()
	var wahl_n: Array = []
	# Mitte und Kante näher am eigenen Hafen; gibt es dafür im dichten Netz keine Lage, gilt nur die Mitte (Regel 10).
	# Nimmt der nähere Platz dem Reede-Feld den letzten Sektor, gilt die Wahl ohne den Nähe-Term.
	for versuch: int in (3 if direkt.is_empty() else 0):
		e._nur_mitte = versuch == 2
		e._ohne_naehe = versuch == 1
		wahl_n = _platz_suchen(e, w, routen, fest, gewaehlt, hart, [NAME_VOLL, NAME_UMBRUCH, NAME_GEKUERZT],
				func(form: StringName, s: int, r: float) -> Array[Rect2]: return [_rect(e.ort, s, r, massen[form])],
				name_r,
				func(s: int) -> int: return _schritte_zu(s, vorzug_name), true)
		if int(wahl_n[3]) > 0:
			var auf_band: Array = _name_auf_band(e, w, gewaehlt, hart, massen[NAME_GEKUERZT], vorzug_name)
			if not auf_band.is_empty():
				wahl_n = auf_band
		var platz_n: Rect2 = _rect(e.ort, int(wahl_n[1]), float(wahl_n[2]), massen[wahl_n[0] as StringName])
		var im_gebiet: bool = _mitte_im_gebiet(e, platz_n.get_center()) and _kante_im_gebiet(e, platz_n)
		if versuch == 0 and im_gebiet:
			var mit_platz: Array[Rect2] = gewaehlt.duplicate()
			mit_platz.append(platz_n)
			im_gebiet = _reede_bleibt(e, w, routen, fest, mit_platz, erg.marke_sektor) \
					or _reede_sektor(e, w, routen, fest, gewaehlt, erg.marke_sektor) < 0
		if im_gebiet:
			break
	if direkt.is_empty():
		erg.name_form = wahl_n[0] as StringName
		erg.name_sektor = int(wahl_n[1])
		erg.name_abstand = float(wahl_n[2])
		erg.name_versatz = mitte(erg.name_sektor) * erg.name_abstand
	gewaehlt.append(Rect2(e.ort + erg.name_versatz - massen[erg.name_form] * 0.5, massen[erg.name_form]))

	erg.reede_sektor = _reede_sektor(e, w, routen, fest, gewaehlt, erg.marke_sektor)

	erg.stufe = dichte_stufe(e, w, marke_rect if e.engpass else Rect2(), erg.reede_sektor >= 0)
	for r: Rect2 in belegte_plaetze(erg, e, w) + ([marke_rect] if e.engpass else []):
		erg.plaetze.append(Rect2(r.position - e.ort, r.size))
	return erg


# Sektor des Reede-Felds mit 1 Rumpf plus Ziffer, nie im Sektor der Marke; −1 ohne freien Sektor. Ohne Vorzug gewinnt der
# kleinste Sektor ohne Kollision.
static func _reede_sektor(e: Eingabe, w: KarteWerte, routen: Array[int], fest: Array[int], gewaehlt: Array[Rect2],
		marke_sektor: int) -> int:
	var mass: Vector2 = Vector2(RUMPF_L_MAX + w.zeile_h, w.zeile_h)
	for s: int in SEKTOREN:
		if s != marke_sektor and _kollisionen(e, w, routen, fest, gewaehlt, s, w.platz_abstand, mass, 0) == 0:
			return s
	return -1


## Reede-Feld im Sektor [param s] des Hafens [param ort] in Bild-dp; mit [param zeilen] über 1 samt den weiteren Rümpfen, die
## [method EbeneStehend.reede_mitte] vom Hafen weg untereinander stellt.
static func reede_feld(ort: Vector2, s: int, w: KarteWerte, zeilen: int = 1) -> Rect2:
	var mass: Vector2 = Vector2(RUMPF_L_MAX + w.zeile_h, w.zeile_h)
	var feld: Rect2 = _rect(ort, s, w.platz_abstand, mass)
	var letzte: Vector2 = EbeneStehend.reede_mitte(ort, s, zeilen - 1, w) - EbeneStehend.reede_mitte(ort, s, 0, w)
	return feld.merge(Rect2(feld.position + letzte, mass))


## `true`, wenn [param feld] (Bild-dp) am Hafen [param e] nach allen Zeichen noch frei ist: im Feld der Karte, mit
## `platz_luft` zu [param belegt], anderen Häfen, jeder Route und zu Korridor und Bahnenband der eigenen Routen. Für Zier, die
## zuletzt wählt (Story 027); ändert [param e] nicht. Gilt nach [method rechnen].
static func feld_frei(e: Eingabe, w: KarteWerte, feld: Rect2, belegt: Array[Rect2]) -> bool:
	var rects: Array[Rect2] = [feld]
	var leer: Array[int] = []
	return _korridor_treffer(e, w, rects, feld, true, 0) == 0 \
			and _kollisionen_rects(e, w, leer, leer, belegt, rects, -1, false, 0, w.platz_luft) == 0


# Bleibt neben [param gewaehlt] Platz für das Reede-Feld? An einem Hafen ohne eigene Route verkehrt kein eigenes Schiff;
# dort hält der Name das Feld nicht frei.
static func _reede_bleibt(e: Eingabe, w: KarteWerte, routen: Array[int], fest: Array[int], gewaehlt: Array[Rect2],
		marke_sektor: int) -> bool:
	return e.eigene_routen.is_empty() or _reede_sektor(e, w, routen, fest, gewaehlt, marke_sektor) >= 0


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
		if _korridor_frei(e, w, r, RUMPF_L_MAX + w.zeile_h, marke, puffer, true, _hin(e, i), _strecke(e, i)):
			reihe_kurz = true
			break
	if not reihe_kurz and not reede_platz:
		return 3
	for i: int in e.eigene_routen.size():
		if not _korridor_frei(e, w, e.eigene_routen[i], KORRIDOR_L, marke, puffer, false, _hin(e, i), _strecke(e, i)):
			return 2
	return 1


static func _hin(e: Eingabe, i: int) -> bool:
	return i < e.eigene_hin.size() and e.eigene_hin[i]


static func _strecke(e: Eingabe, i: int) -> float:
	return e.eigene_strecken[i] if i < e.eigene_strecken.size() else INF


# Korridor der Abfahrtsreihe an der eigenen Route [param r]: ab `korridor_start`, Länge [param laenge], Mittelachse
# `korridor_achse` neben der Route. Frei, wenn keine fremde Route, keine Marke und kein Bahnenband einer anderen eigenen
# Route näher als halbe Korridorbreite plus [param puffer] liegt; [param mit_rand] prüft auch den Bildrand. Auf kurzer
# Strecke gelten Beginn und Länge aus [method _korridor_mass] statt [param laenge].
static func _korridor_frei(e: Eingabe, w: KarteWerte, r: Vector2, laenge: float, marke: Rect2, puffer: float,
		mit_rand: bool, hin: bool = false, strecke_l: float = INF) -> bool:
	var d: Vector2 = r.normalized()
	var n: Vector2 = korridor_normale(d, hin)
	var mass: Vector2 = _korridor_mass(strecke_l, w)
	var a: Vector2 = e.ort + d * mass.x + n * w.korridor_achse
	var b: Vector2 = a + d * (mass.y if kurze_strecke(strecke_l, w) else laenge)
	var halb: float = w.korridor_b * 0.5 + puffer
	if mit_rand and not (_innen(e.innen(w.platz_rand), a) and _innen(e.innen(w.platz_rand), b)):
		return false
	for strecke: PackedVector2Array in e.fremde_strecken:
		for i: int in range(1, strecke.size()):
			if _abstand_strecken(a, b, strecke[i - 1], strecke[i]) < halb:
				return false
	if marke.has_area() and _strecke_trifft_rect(a, b, marke.grow(halb)):
		return false
	for j: int in e.eigene_routen.size():
		var andere: Vector2 = e.eigene_routen[j]
		if andere == r:
			continue
		# Bahnenband der anderen eigenen Route: auf der Gegenseite ihres Korridors (Frage 8b).
		var d2: Vector2 = andere.normalized()
		var n2: Vector2 = korridor_normale(d2, _hin(e, j))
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
		var frei: bool = luft >= w.marke_luft and (not e.rand.has_area() or e.innen(w.platz_rand).encloses(rect))
		if frei:
			for h: Rect2 in e.hindernisse:
				if rect.grow(w.platz_luft).intersects(h):
					frei = false
					break
		if frei:
			erg.marke_abstand = r
			return
		# Auch ohne freien Platz rückt sie nie über den Bildrand hinaus.
		var im_bild: bool = not e.rand.has_area() or e.innen(w.platz_rand).encloses(rect)
		if im_bild and luft > beste_luft + 0.5:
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


## Rechteck der Engpass-Marke aus [param erg] am Hafenkern [param ort] in Bild-dp; leer ohne Marke.
static func marke_rechteck(erg: Ergebnis, ort: Vector2, w: KarteWerte) -> Rect2:
	if erg.marke_sektor < 0:
		return Rect2()
	var m: Vector2 = Vector2(w.marke_mass, w.marke_mass)
	return Rect2(ort + erg.marke_richtung * erg.marke_abstand - m * 0.5, m)


## Schritte zu 2 dp, um die ein Name auf dem Direktplatz rücken darf: nach außen, zuletzt näher an den Kern (nur ohne
## Ringe; `platz_luft` zum Kern bleibt).
const NAME_DIREKT_SCHRITTE: Array[int] = [0, 1, 2, 3]
const NAME_DIREKT_NAEHER: Array[int] = [-1, -2]
## So viel weiter als vom eigenen Hafen liegt der Name auf dem Direktplatz mindestens von jedem anderen, damit er sich
## nicht wie dessen Name liest.
const NAME_DIREKT_FERN: float = 2.0


# Direktplatz des Namens: auf Höhe des Hafens rechts oder links, sonst mittig darüber oder darunter, auf der Namensseite
# ([param vorzug]). Der Abstand zum Kern ist `2 · platz_luft`, an einem Wendehafen einer eigenen Linie `platz_luft` zum
# Viererstapel. Nur ganz freie Plätze im eigenen Gebiet zählen; rechts und links gehen vor. Liefert `[form, versatz]`,
# leer ohne freien Platz.
static func _name_direkt(e: Eingabe, w: KarteWerte, gewaehlt: Array[Rect2], hart: Array[Rect2],
		massen: Dictionary[StringName, Vector2], vorzug: Array[int]) -> Array:
	var luft: float = KarteFormeln.R_STAPEL + w.platz_luft if e.wendet_eigene_linie else w.hafen_d * 0.5 + 2.0 * w.platz_luft
	var schritte_r: Array[int] = NAME_DIREKT_SCHRITTE if e.wendet_eigene_linie else NAME_DIREKT_SCHRITTE + NAME_DIREKT_NAEHER
	var formen: Array[StringName] = [NAME_VOLL]
	if e.name_leerzeichen:
		formen.append(NAME_UMBRUCH)
	# Zuerst die Seiten auf der Namensseite, dann rechts und links höchstens einen Sektor daneben (schmale Landzungen).
	for daneben: int in 2:
		for form: StringName in formen:
			var mass: Vector2 = massen[form]
			for seite: Vector2 in ([Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN] if daneben == 0
					else [Vector2.RIGHT, Vector2.LEFT]):
				# Die Seite liegt auf der Grenze zweier Sektoren. Rechts und links zählt der nähere am Vorzug; darüber und
				# darunter müssen beide passen, sonst läge der halbe Name jenseits der Küste.
				var s_a: int = int(roundf(fposmod(seite.angle(), TAU) / TAU * SEKTOREN)) % SEKTOREN
				var a: int = _schritte_zu(s_a, vorzug)
				var b: int = _schritte_zu((s_a + SEKTOREN - 1) % SEKTOREN, vorzug)
				if (mini(a, b) if seite.y == 0.0 else maxi(a, b)) > daneben:
					continue
				for schritt: int in schritte_r:
					var versatz: Vector2 = seite * (luft + 2.0 * schritt + (mass.x if seite.y == 0.0 else mass.y) * 0.5)
					var rects: Array[Rect2] = [Rect2(e.ort + versatz - mass * 0.5, mass)]
					if _mitte_im_gebiet(e, rects[0].get_center()) and _kante_im_gebiet(e, rects[0], NAME_DIREKT_FERN) \
							and not _trifft(rects, hart) \
							and _kollisionen_rects(e, w, [], [], gewaehlt, rects, -1, false, 0) == 0:
						return [form, versatz]
	return []


## Größtes Rücken des Namens nach außen in seinem Sektor, um `platz_luft` zu den Routen zu halten (dp, Story 026).
const NAME_RUECKEN_MAX: float = 24.0


## Plätze, die [param erg] am Hafen [param e] belegt (Name in seiner Form und der Bogen der Frachtpunkte), für die
## folgenden Häfen eines Laufs (`Eingabe.belegt_vorher`).
static func belegte_plaetze(erg: Ergebnis, e: Eingabe, w: KarteWerte) -> Array[Rect2]:
	var aus: Array[Rect2] = []
	if erg.fracht_sektor >= 0:
		aus.append_array(EbeneFracht.platz(e.ort, erg.fracht_sektor, erg.fracht_form, erg.fracht_radius, w))
	if erg.name_sektor >= 0:
		var mass: Vector2 = Vector2(e.name_breite, w.zeile_h)
		if erg.name_form == NAME_UMBRUCH:
			mass = Vector2(e.name_umbruch_breite if e.name_umbruch_breite > 0.0 else ceilf(e.name_breite * 0.5),
					2.0 * w.zeile_h)
		elif erg.name_form == NAME_GEKUERZT:
			mass = Vector2(e.name_kurz_breite, w.zeile_h)
		aus.append(Rect2(e.ort + erg.name_versatz - mass * 0.5, mass))
	return aus


## Zeilen des Namens [param text] in der Form [param form] (Story 026): `voll` eine Zeile; `umbruch` zwei Zeilen, getrennt
## am Leerzeichen nächst der Mitte, ohne Leerzeichen in der Mitte des Worts mit Trennstrich; `gekuerzt` die ersten 3
## Zeichen und ein Punkt. Platzwahl (Maß) und Zeichnung der Namen nutzen diese Funktion.
static func name_zeilen(text: String, form: StringName) -> PackedStringArray:
	if form == NAME_GEKUERZT:
		return PackedStringArray([text.substr(0, 3) + "."])
	if form != NAME_UMBRUCH or text.length() < 4:
		return PackedStringArray([text])
	var mitte: int = text.length() / 2
	var bester: int = -1
	for i: int in text.length():
		if text[i] == " " and (bester < 0 or absi(i - mitte) < absi(bester - mitte)):
			bester = i
	if bester > 0:
		return PackedStringArray([text.substr(0, bester), text.substr(bester + 1)])
	return PackedStringArray([text.substr(0, mitte) + "-", text.substr(mitte)])


## Kleinster Abstand der Mitte eines Rechtecks der Größe [param mass] auf der Winkelhalbierenden von Sektor [param s], bei
## dem es `platz_luft` außerhalb des Viererstapels (`R_STAPEL`) bleibt; mindestens `platz_abstand` (Story 017/026).
static func r_aussen(s: int, mass: Vector2, w: KarteWerte) -> float:
	var m: Vector2 = mitte(s)
	return maxf(w.platz_abstand, KarteFormeln.R_STAPEL + w.platz_luft + absf(m.x) * mass.x * 0.5 + absf(m.y) * mass.y * 0.5)


# Ausweichen nach Stufen (Story 026, AC-37): [param formen] in ihrer Folge; je Form der beste Sektor nach `platz_kosten`
# im Abstand `basis_r.call(form, s)` ([param strahlen]: zusätzlich jede Route ab dem Hafen, die der Kandidat mit
# `platz_luft` berührt; nur der Name). Hat kein Sektor null Kollisionen, gilt die Geometrie (Routen als Strahlen ab dem
# Hafen, weil die Sektorzählung am vollen Knoten und beim Rücken nie sinkt): jede Form am Grundradius, dann die letzte Form
# in 2-dp-Schritten nach außen bis `MARKE_SCHRITTE · marke_mass`. Ohne freien Platz gewinnt der Kandidat mit den wenigsten
# Kollisionen. Ein Kandidat, der [param hart] (Marken mit `marke_luft_platz`) berührt, wird nie gewählt, solange es einen
# anderen gibt. Beim Namen ([param strahlen]) scheiden Lagen außerhalb des eigenen Gebiets aus ([method _mitte_im_gebiet],
# [method _kante_im_gebiet]); der erste Frachtpunkt rückt nur im eigenen Gebiet nach außen.
# Mit [param erste_aussen] rückt schon die erste Form in freien Sektoren bis zu diesem Weg nach außen, bevor die nächste gilt.
# Liefert `[form, sektor, abstand, kollisionen]`.
static func _platz_suchen(e: Eingabe, w: KarteWerte, routen: Array[int], fest: Array[int], gewaehlt: Array[Rect2],
		hart: Array[Rect2], formen: Array, kandidat: Callable, basis_r: Callable, vorzug: Callable,
		strahlen: bool = false, erste_aussen: float = 0.0) -> Array:
	# Grundradius je Form und Sektor nur einmal rechnen (der des Namens sucht selbst nach außen).
	var r_cache: Dictionary[StringName, PackedFloat64Array] = {}
	for form: StringName in formen:
		var leer: PackedFloat64Array = PackedFloat64Array()
		leer.resize(SEKTOREN)
		leer.fill(-1.0)
		r_cache[form] = leer
	var basis: Callable = func(form: StringName, s: int) -> float:
		var r: float = r_cache[form][s]
		if r < 0.0:
			r = basis_r.call(form, s)
			r_cache[form][s] = r
		return r
	# Sektorschritte zum Vorzug, einmal je Sektor.
	var weg: PackedInt32Array = PackedInt32Array()
	for s: int in SEKTOREN:
		weg.append(vorzug.call(s))
	# Ein Name mit Leerzeichen bricht um, wenn er damit näher an der Namensseite steht; sonst gilt die volle Form.
	var zurueck: Array = []
	var zurueck_wert: float = INF
	# Nur ein Sektor ohne Kollision kann hier gewinnen; belegte Sektoren scheiden vor jeder Geometrie aus.
	for form: StringName in formen:
		var wahl: int = -1
		var wert: float = INF
		for s: int in SEKTOREN:
			if routen[s] + fest[s] > 0:
				continue
			var r: float = basis.call(form, s)
			if strahlen and not _mitte_im_gebiet(e, e.ort + mitte(s) * r):
				continue
			var rects: Array[Rect2] = kandidat.call(form, s, r)
			if strahlen and not _kante_im_gebiet(e, rects[0]):
				continue
			if _trifft(rects, hart):
				continue
			var k: float = platz_kosten(0, weg[s], s)
			if strahlen:
				# Bei gleichen Schritten zum Vorzug gewinnt der nähere Platz.
				k += (0.0 if e._ohne_naehe else NAME_NAEHE) * e.ort.distance_to(e.ort.clamp(rects[0].position, rects[0].end))
			if k < wert and _kollisionen_rects(e, w, routen, fest, gewaehlt, rects, s, strahlen, 0) == 0:
				wert = k
				wahl = s
		if wahl >= 0:
			if strahlen and form == NAME_VOLL and e.name_leerzeichen:
				zurueck = [form, wahl, basis.call(form, wahl), 0]
				zurueck_wert = wert
				continue
			if not zurueck.is_empty() and (form != NAME_UMBRUCH or wert + NAME_UMBRUCH_KOSTEN >= zurueck_wert):
				return zurueck
			return [form, wahl, basis.call(form, wahl), 0]
		if form == formen[0] and erste_aussen > 0.0:
			var weiter: Array = _weiter_aussen(e, w, routen, fest, gewaehlt, hart, form, kandidat, basis, weg, erste_aussen)
			if not weiter.is_empty():
				return weiter
	if not zurueck.is_empty():
		return zurueck
	# Kein Sektor frei (am vollen Knoten zählt jeder Sektor eine Route): geometrisch prüfen, zuerst jede Form am Grundradius,
	# dann die kleinste Form in 2-dp-Schritten nach außen.
	var folge: Array[int] = []
	for s: int in SEKTOREN:
		folge.append(s)
	folge.sort_custom(func(a: int, b: int) -> bool:
		return weg[a] < weg[b] or (weg[a] == weg[b] and a < b))
	var letzte: StringName = formen[formen.size() - 1]
	var formen_n: int = formen.size()
	var geo_bester: Array = []
	var geo_wert: float = INF
	for stufe: int in formen_n + int(MARKE_SCHRITTE * w.marke_mass / 2.0):
		var form: StringName = formen[stufe] if stufe < formen_n else letzte
		var aussen: float = 2.0 * float(maxi(0, stufe - formen_n + 1))
		for s: int in folge:
			var r: float = r_cache[form][s]
			if r < 0.0:
				r = basis.call(form, s)
			r += aussen
			if strahlen and not _mitte_im_gebiet(e, e.ort + mitte(s) * r):
				continue
			var rects: Array[Rect2] = kandidat.call(form, s, r)
			if strahlen and not _kante_im_gebiet(e, rects[0]):
				continue
			# Der Frachtpunkt rückt nie näher an einen Nachbarhafen als an den eigenen (Fracht AC-60).
			if not strahlen and aussen > 0.0 and not _mitte_im_gebiet(e, rects[0].get_center()):
				continue
			if _trifft(rects, hart):
				continue
			# Höchstens so viele Kollisionen darf der Kandidat haben, um den bisher besten zu schlagen.
			var rest: float = 10.0 * weg[s] + 0.01 * r
			var grenze_n: int = int((geo_wert - rest) / KOLLISION + 0.000001) if geo_wert < INF else 1 << 30
			var n: int = _kollisionen_rects(e, w, routen, fest, gewaehlt, rects, -1, false, grenze_n)
			if n == 0:
				return [form, s, r, 0]
			var v: float = KOLLISION * n + rest
			if v < geo_wert:
				geo_wert = v
				geo_bester = [form, s, r, n]
	if not geo_bester.is_empty():
		return geo_bester
	# Jeder Kandidat berührt die Marke: dann der beste Sektor der letzten Form ohne Sperre (kommt praktisch nicht vor).
	var s_n: int = _beste(func(s: int) -> float: return platz_kosten(_kollisionen_rects(e, w, routen, fest, gewaehlt,
			kandidat.call(letzte, s, basis.call(letzte, s)), s), weg[s], s))
	return [letzte, s_n, basis.call(letzte, s_n), 1]


# Freie Sektoren in 2-dp-Schritten nach außen, höchstens [param grenze] über dem Grundradius; der innerste freie Platz
# gewinnt, bei Gleichstand `platz_kosten`. Wie beim Direktplatz des Namens liegt jeder andere Hafen mindestens doppelt so weit
# entfernt wie der eigene, damit die Punkte keinem Nachbarn den Namensplatz nehmen. Leer ohne Platz.
static func _weiter_aussen(e: Eingabe, w: KarteWerte, routen: Array[int], fest: Array[int], gewaehlt: Array[Rect2],
		hart: Array[Rect2], form: StringName, kandidat: Callable, basis: Callable, weg: PackedInt32Array,
		grenze: float) -> Array:
	for i: int in range(1, int(grenze / 2.0) + 1):
		var wahl: int = -1
		var wert: float = INF
		for s: int in SEKTOREN:
			var k: float = platz_kosten(0, weg[s], s)
			if routen[s] + fest[s] > 0 or k >= wert:
				continue
			var rects: Array[Rect2] = kandidat.call(form, s, float(basis.call(form, s)) + 2.0 * i)
			if _trifft(rects, hart) or not rects.all(
					func(r: Rect2) -> bool: return _kante_im_gebiet(e, r, NAME_DIREKT_FERN)):
				continue
			if _kollisionen_rects(e, w, routen, fest, gewaehlt, rects, s, false, 0) == 0:
				wert = k
				wahl = s
		if wahl >= 0:
			return [form, wahl, float(basis.call(form, wahl)) + 2.0 * i, 0]
	return []


# Letzter Ausweg des Namens (Regel 10, Entscheidung des Nutzers 2026-12-22): gekürzt auf dem Bahnenband, wenn keine Form
# frei steht. Er bleibt im eigenen Gebiet und berührt nie eine Marke ([param hart]). Drei Stufen: frei mit `platz_luft`;
# sonst ohne diesen Abstand mit den wenigsten echten Überdeckungen, neben dem Korridor der Abfahrtsreihe; erst wenn der
# Korridor im ganzen Gebiet im Weg ist, auch auf ihm. Bei Gleichstand gewinnt die Lage am Vorzug, dann die innerste.
# Liefert `[form, sektor, abstand, kollisionen]`; leer, wenn es keine solche Lage gibt.
static func _name_auf_band(e: Eingabe, w: KarteWerte, gewaehlt: Array[Rect2], hart: Array[Rect2], mass: Vector2,
		vorzug: Array[int]) -> Array:
	var weg: PackedInt32Array = PackedInt32Array()
	for s: int in SEKTOREN:
		weg.append(_schritte_zu(s, vorzug))
	for stufe: int in 3:
		var luft: float = w.platz_luft if stufe == 0 else 0.0
		var korridore: Array[Flaeche] = _korridore(e, w, luft)
		var bester: Array = []
		var wert: float = KOLLISION if stufe == 0 else INF
		for s: int in SEKTOREN:
			var achse: Vector2 = mitte(s)
			var r0: float = r_aussen(s, mass, w)
			for k: int in int(MARKE_SCHRITTE * w.marke_mass / 2.0) + 1:
				var r: float = r0 + 2.0 * k
				var rest: float = 10.0 * weg[s] + 0.01 * s + 0.001 * r
				if rest >= wert or not _mitte_im_gebiet(e, e.ort + achse * r):
					break
				var rects: Array[Rect2] = [Rect2(e.ort + achse * r - mass * 0.5, mass)]
				if not _kante_im_gebiet(e, rects[0]) or _trifft(rects, hart):
					continue
				var im_korridor: int = _reihe_treffer(korridore, rects)
				if im_korridor > 0 and stufe < 2:
					continue
				var grenze: int = int((wert - rest) / KOLLISION + 0.000001) if wert < INF else 1 << 30
				var n: int = im_korridor + _kollisionen_rects(e, w, [], [], gewaehlt, rects, -1, false, grenze, luft)
				var v: float = KOLLISION * n + rest
				if v < wert:
					wert = v
					bester = [NAME_GEKUERZT, s, r, n]
		if not bester.is_empty():
			return bester
	return []


# Korridore der Abfahrtsreihe aller eigenen Routen, um [param luft] vergrößert (ohne Bahnenband).
static func _korridore(e: Eingabe, w: KarteWerte, luft: float) -> Array[Flaeche]:
	var aus: Array[Flaeche] = []
	var flaechen: Array[Flaeche] = _reihe_flaechen(e, w)
	for i: int in range(0, flaechen.size(), 2):
		var f: Flaeche = flaechen[i]
		aus.append(_flaeche(f.mitte, f.achse, f.halb - Vector2.ONE * (w.platz_luft - luft)))
	return aus


# Zahl der Korridore aus [param korridore], die eines von [param rects] berühren.
static func _reihe_treffer(korridore: Array[Flaeche], rects: Array[Rect2]) -> int:
	var k: int = 0
	for f: Flaeche in korridore:
		if _trifft_flaeche(rects, f):
			k += 1
	return k


# Liegt die nächste Kante des Namens [param r] näher am eigenen Hafenkern als an jedem anderen (Regel 10, AC-4)? Ein breiter
# Name kann mit der Mitte beim eigenen Hafen liegen und mit dem Schriftende am Punkt des Nachbarn stehen. Setzt
# [method _mitte_im_gebiet] voraus; mit `_nur_mitte` immer wahr. [param faktor]: so viel weiter muss jeder andere Kern liegen.
static func _kante_im_gebiet(e: Eingabe, r: Rect2, faktor: float = 1.0) -> bool:
	if e._nur_mitte:
		return true
	var d: float = e.ort.distance_squared_to(e.ort.clamp(r.position, r.end))
	# Ein Kern weiter weg als das Doppelte der Mitte plus die halbe Diagonale liegt nie näher an einer Kante.
	var weit: float = (1.0 + faktor) * r.get_center().distance_to(e.ort) + r.size.length() * 0.5
	for k: Vector3 in e._kerne_nach_abstand:
		if k.x > weit * weit:
			break
		var p: Vector2 = Vector2(k.y, k.z)
		if p.distance_squared_to(p.clamp(r.position, r.end)) <= d * faktor * faktor:
			return false
	return true


# Liegt die Mitte [param p] näher am eigenen Hafenkern als an jedem anderen? Auf einem Strahl ab dem eigenen Kern gilt: einmal
# außerhalb, immer außerhalb (für die Kante gilt das nicht).
static func _mitte_im_gebiet(e: Eingabe, p: Vector2) -> bool:
	var d: float = p.distance_squared_to(e.ort)
	for k: Vector3 in e._kerne_nach_abstand:
		# Ein Kern, der mehr als doppelt so weit vom eigenen liegt wie der Punkt, ist nie näher.
		if k.x > 4.1 * d:
			break
		if p.distance_squared_to(Vector2(k.y, k.z)) <= d:
			return false
	return true


static func _trifft(rects: Array[Rect2], hart: Array[Rect2]) -> bool:
	for h: Rect2 in hart:
		for r: Rect2 in rects:
			if r.intersects(h):
				return true
	return false


# Kollisionen eines Kandidaten aus mehreren Rechtecken (Frachtbogen, Name). [param s] ≥ 0: Routen, Bahnenband und
# Korridor zählen wie im Sektormodell des GDD für den Sektor [param s] des Kandidaten; −1: als Strahlen ab dem Hafen (eigene im Bereich des Korridors
# so breit wie Korridor oder Bahnenband). Rand, Hindernisse, gewählte Elemente und fremde Routenstücke zählen je Element
# einmal. Über [param grenze] bricht die Zählung ab; das Ergebnis ist dann nur eine untere Schranke.
# [param luft_ohne_band] ≥ 0 (nur geometrisch): Abstand statt `platz_luft`; Korridor und Bahnenband zählen nicht, eigene
# Routen nur mit ihrem Strich ([method _name_auf_band]).
static func _kollisionen_rects(e: Eingabe, w: KarteWerte, routen: Array[int], fest: Array[int], gewaehlt: Array[Rect2],
		rects: Array[Rect2], s: int, strahlen: bool = false, grenze: int = 1 << 30,
		luft_ohne_band: float = -1.0) -> int:
	var geometrisch: bool = s < 0
	var ohne_band: bool = luft_ohne_band >= 0.0
	var luft: float = luft_ohne_band if ohne_band else w.platz_luft
	var k: int = 0 if geometrisch else routen[s] + fest[s]
	var innen: Rect2 = e.innen(w.platz_rand)
	var huelle: Rect2 = rects[0]
	for i: int in range(1, rects.size()):
		huelle = huelle.merge(rects[i])
	if not innen.encloses(huelle):
		k += 1
	if k > grenze:
		return k
	if not ohne_band:
		k += _korridor_treffer(e, w, rects, huelle, strahlen, grenze - k)
	if k > grenze:
		return k
	if not geometrisch and (strahlen or not e._fracht_auf_linie):
		# Der Name hält auch im Sektormodell `platz_luft` zu jeder Route ab dem Hafen (Art Bible: Name 4 dp zu jeder Route).
		# Der Frachtbogen liegt nur nicht auf ihrem Strich, auch nicht mit der Zahl im Nachbarsektor: Mit `platz_luft` hätte er
		# in einer Lücke von 60° zwischen zwei Routen keinen Platz, denn er füllt 54°.
		var luft_route: float = (luft if strahlen else 0.0) + w.eigene_strich * 0.5
		var strahlen_enden: PackedVector2Array = _strahl_enden(e)
		var huelle_strahl: Rect2 = huelle.grow(luft_route)
		for i: int in strahlen_enden.size():
			if e._enden_huellen[i].intersects(huelle_strahl) and _strecke_trifft_rects(e.ort, strahlen_enden[i], rects, huelle,
					luft_route):
				k += 1
	if geometrisch:
		var nah: float = w.korridor_start + KORRIDOR_L
		var breit: float = w.eigene_strich * 0.5
		if not ohne_band:
			breit += maxf(w.korridor_achse + w.korridor_b * 0.5, w.bahnenband)
		var enden: PackedVector2Array = _strahl_enden(e)
		var eigene: int = e.eigene_routen.size()
		var huelle_strahl: Rect2 = huelle.grow(luft + maxf(breit, w.fremd_strich * 0.5))
		for i: int in enden.size():
			if not e._enden_huellen[i].intersects(huelle_strahl):
				continue
			if i >= eigene:
				if _strecke_trifft_rects(e.ort, enden[i], rects, huelle, luft + w.fremd_strich * 0.5):
					k += 1
				continue
			var knick: Vector2 = e.ort + e.eigene_routen[i].normalized() * nah
			if _strecke_trifft_rects(e.ort, knick, rects, huelle, luft + breit) \
					or _strecke_trifft_rects(knick, enden[i], rects, huelle, luft + w.eigene_strich * 0.5):
				k += 1
	if k > grenze:
		return k
	# Hindernisse, gewählte Elemente und Plätze früherer Häfen: zuerst gegen die Hülle des Kandidaten (Story 023: Dauer).
	var huelle_luft: Rect2 = huelle.grow(luft)
	var huelle_strich: Rect2 = huelle.grow(luft + w.eigene_strich * 0.5)
	var nah_dran: bool = e._nah.encloses(huelle_strich)
	k += _rects_treffer(gewaehlt, rects, huelle_luft, luft)
	if k > grenze:
		return k
	if nah_dran:
		k += _rects_treffer(e._nah_rects, rects, huelle_luft, luft)
	else:
		k += _rects_treffer(e.hindernisse, rects, huelle_luft, luft)
		k += _rects_treffer(e.belegt_vorher, rects, huelle_luft, luft)
	if k > grenze:
		return k
	var huellen: Array[Rect2] = e.strecken_huellen()
	for j: int in (e._nah_strecken.size() if nah_dran else e.strecken.size()):
		var n: int = e._nah_strecken[j] if nah_dran else j
		if not huellen[n].intersects(huelle_strich):
			continue
		var strecke: PackedVector2Array = e.strecken[n]
		var hit: bool = false
		for r: Rect2 in rects:
			var g: Rect2 = r.grow(luft + w.eigene_strich * 0.5)
			for i: int in range(1, strecke.size()):
				if _strecke_trifft_rect(strecke[i - 1], strecke[i], g):
					hit = true
					break
			if hit:
				break
		if hit:
			k += 1
			if k > grenze:
				return k
	return k


# Zahl der Rechtecke aus [param liste], die eines von [param rects] mit [param luft] berühren.
static func _rects_treffer(liste: Array[Rect2], rects: Array[Rect2], huelle_luft: Rect2, luft: float) -> int:
	var k: int = 0
	for h: Rect2 in liste:
		if not huelle_luft.intersects(h):
			continue
		for r: Rect2 in rects:
			if r.grow(luft).intersects(h):
				k += 1
				break
	return k


# Kollisionen eines Kandidaten aus einem Rechteck im Sektormodell (Marke, Reede). Über [param grenze] bricht die Zählung ab.
static func _kollisionen(e: Eingabe, w: KarteWerte, routen: Array[int], fest: Array[int], gewaehlt: Array[Rect2],
		s: int, abstand: float, mass: Vector2, grenze: int = 1 << 30) -> int:
	var k: int = routen[s] + fest[s]
	if k > grenze:
		return k
	var rect: Rect2 = _rect(e.ort, s, abstand, mass)
	if not e.innen(w.platz_rand).encloses(rect):
		k += 1
	k += _korridor_treffer(e, w, [rect], rect, true)
	if k > grenze:
		return k
	var mit_luft: Rect2 = rect.grow(w.platz_luft)
	for h: Rect2 in e.hindernisse:
		if mit_luft.intersects(h):
			k += 1
	for g: Rect2 in gewaehlt:
		if mit_luft.intersects(g):
			k += 1
	if k > grenze:
		return k
	k += _strecken_kollisionen(e, w, rect)
	return k


# Zahl der eigenen Routen, deren Korridor der Abfahrtsreihe (Seite [method korridor_normale]) oder, mit [param mit_band]
# (Name und Marke), Bahnenband (Gegenseite) eines der Rechtecke [param rects] mit `platz_luft` berührt (GDD Regel 10: Korridor und Band sind fest belegt, nicht nur im
# Sektor der Route; sonst lief ein Name aus dem Nachbarsektor in die Rümpfe der Reihe oder auf die Bahnen). Korridor: Breite
# `korridor_b`, Länge `KORRIDOR_L` ab `korridor_start`. Band: `bahnenband` breit ab dem Rand der Route, vom Ringstapel bis
# zum Ende des Korridors. [param huelle] umschließt alle Rechtecke; über [param grenze] bricht die Zählung ab.
static func _korridor_treffer(e: Eingabe, w: KarteWerte, rects: Array[Rect2], huelle: Rect2, mit_band: bool,
		grenze: int = 1 << 30) -> int:
	var k: int = 0
	var flaechen: Array[Flaeche] = _reihe_flaechen(e, w)
	for i: int in range(0, flaechen.size(), 2):
		if (flaechen[i].huelle.intersects(huelle) and _trifft_flaeche(rects, flaechen[i])) \
				or (mit_band and flaechen[i + 1].huelle.intersects(huelle) and _trifft_flaeche(rects, flaechen[i + 1])):
			k += 1
			if k > grenze:
				return k
	return k


# Je eigene Route der Korridor und das Band, einmal je Eingabe gerechnet (die
# Platzwahl prüft sie für jeden Kandidaten; Laufzeit `kl_platzwahl`).
static func _reihe_flaechen(e: Eingabe, w: KarteWerte) -> Array[Flaeche]:
	if e._flaechen_n == e.eigene_routen.size():
		return e._flaechen
	e._flaechen = []
	e._flaechen_n = e.eigene_routen.size()
	for i: int in e.eigene_routen.size():
		var d: Vector2 = e.eigene_routen[i].normalized()
		var n: Vector2 = korridor_normale(d, _hin(e, i))
		# Korridor: Mitte `korridor_achse` neben der Route, ab `korridor_start` über `KORRIDOR_L`; kurze Strecke eigens.
		var mass: Vector2 = _korridor_mass(_strecke(e, i), w)
		var k_mitte: Vector2 = e.ort + d * (mass.x + mass.y * 0.5) + n * w.korridor_achse
		var k_halb: Vector2 = Vector2(mass.y, w.korridor_b) * 0.5 + Vector2.ONE * w.platz_luft
		# Band: ab dem Rand der Route `bahnenband` breit, vom Ringstapel bis zum Ende des Korridors.
		var b_von: float = KarteFormeln.R_STAPEL
		var b_bis: float = w.korridor_start + KORRIDOR_L
		var b_mitte: Vector2 = e.ort + d * (b_von + b_bis) * 0.5 - n * (w.eigene_strich * 0.5 + w.bahnenband * 0.5)
		var b_halb: Vector2 = Vector2((b_bis - b_von) * 0.5, w.bahnenband * 0.5) + Vector2.ONE * w.platz_luft
		e._flaechen.append(_flaeche(k_mitte, d, k_halb))
		e._flaechen.append(_flaeche(b_mitte, d, b_halb))
	return e._flaechen


static func _flaeche(m: Vector2, achse: Vector2, halb: Vector2) -> Flaeche:
	var f: Flaeche = Flaeche.new()
	f.mitte = m
	f.achse = achse
	f.halb = halb
	var a: Vector2 = achse.abs()
	var aus: Vector2 = Vector2(a.x * halb.x + a.y * halb.y, a.y * halb.x + a.x * halb.y)
	f.huelle = Rect2(m - aus, aus * 2.0)
	return f


# Fernpunkte der Routen ab dem Hafen (Strahlen von 2000 dp): zuerst die eigenen, dann die fremden; einmal je Eingabe.
static func _strahl_enden(e: Eingabe) -> PackedVector2Array:
	var n: int = e.eigene_routen.size() + e.fremde_routen.size()
	if e._enden_n != n:
		e._enden = PackedVector2Array()
		for d: Vector2 in e.eigene_routen:
			e._enden.append(e.ort + d.normalized() * 2000.0)
		for d: Vector2 in e.fremde_routen:
			e._enden.append(e.ort + d.normalized() * 2000.0)
		e._enden_huellen = []
		for z: Vector2 in e._enden:
			e._enden_huellen.append(Rect2(e.ort, Vector2.ZERO).expand(z).grow(HUELLE_RAND))
		e._enden_n = n
	return e._enden


# Schneidet eines der Rechtecke [param rects] die Fläche [param f]? Trennende Achsen; Bildachsen über die Hüllen.
static func _trifft_flaeche(rects: Array[Rect2], f: Flaeche) -> bool:
	var u: Vector2 = f.achse
	var v: Vector2 = u.orthogonal()
	var ua: Vector2 = u.abs()
	var va: Vector2 = v.abs()
	for r: Rect2 in rects:
		if not f.huelle.intersects(r):
			continue
		var rh: Vector2 = r.size * 0.5
		var abst: Vector2 = r.position + rh - f.mitte
		if absf(abst.dot(u)) < f.halb.x + ua.dot(rh) and absf(abst.dot(v)) < f.halb.y + va.dot(rh):
			return true
	return false


# Trifft die Strecke eines der um [param luft] vergrößerten Rechtecke? Zuerst gegen ihre gemeinsame Hülle.
static func _strecke_trifft_rects(a: Vector2, b: Vector2, rects: Array[Rect2], huelle: Rect2, luft: float) -> bool:
	if rects.size() > 1 and not _strecke_trifft_rect(a, b, huelle.grow(luft)):
		return false
	for r: Rect2 in rects:
		if _strecke_trifft_rect(a, b, r.grow(luft)):
			return true
	return false


# Zahl der Routenstücke aus [member Eingabe.strecken], die [param rect] mit `platz_luft` plus halber Routenstärke berühren.
static func _strecken_kollisionen(e: Eingabe, w: KarteWerte, rect: Rect2) -> int:
	var k: int = 0
	var g: Rect2 = rect.grow(w.platz_luft + w.eigene_strich * 0.5)
	var huellen: Array[Rect2] = e.strecken_huellen()
	for n: int in e.strecken.size():
		if not huellen[n].grow(HUELLE_RAND).intersects(g):
			continue
		var strecke: PackedVector2Array = e.strecken[n]
		for i: int in range(1, strecke.size()):
			if _strecke_trifft_rect(strecke[i - 1], strecke[i], g):
				k += 1
				break
	return k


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
	# Schneller Ausschluss über die Hülle der Strecke (Story 023: Dauer eines Laufs).
	if maxf(a.x, b.x) < r.position.x or minf(a.x, b.x) > r.end.x or maxf(a.y, b.y) < r.position.y \
			or minf(a.y, b.y) > r.end.y:
		return false
	if _innen(r, a) or _innen(r, b):
		return true
	# Lage des Rechtecks zur Geraden durch die Strecke: klar daneben oder klar geschnitten (die Hüllen überlappen schon).
	# Nur im Grenzbereich von `HUELLE_RAND` entscheiden die vier Kanten.
	var d: Vector2 = b - a
	var rh: Vector2 = r.size * 0.5
	var quer: float = absf(d.cross(r.position + rh - a))
	var reich: float = absf(d.y) * rh.x + absf(d.x) * rh.y
	var rand: float = HUELLE_RAND * (absf(d.x) + absf(d.y))
	if quer > reich + rand:
		return false
	if quer < reich - rand and maxf(a.x, b.x) > r.position.x + HUELLE_RAND and minf(a.x, b.x) < r.end.x - HUELLE_RAND \
			and maxf(a.y, b.y) > r.position.y + HUELLE_RAND and minf(a.y, b.y) < r.end.y - HUELLE_RAND:
		return true
	var ecken: Array[Vector2] = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i: int in 4:
		if Geometry2D.segment_intersects_segment(a, b, ecken[i], ecken[(i + 1) % 4]) != null:
			return true
	return false
