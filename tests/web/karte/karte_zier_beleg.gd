## Belege der Zier der Karte im Web-Testbau: echte [Karte] mit einer kleinen Fake-Welt in 390 × 844, Safe Area 47/34,
## `leiste_h` 72, feste Zeit der Anzeige (`t` ms, Vorgabe 400). Erreichbar über `?szene=karte_zeichenliste&fall=<fall>`. Fälle:
## [br]- `r28_kielwasser`: fahrende eigene Rümpfe (1 Küstenfrachter, 2 Hochseefrachter, 3 Überführung), ein eigener kurz nach
##   dem Ablegen (4), ein stehender eigener (5), ein fahrender fremder (6) und ein eigener vor dem Zielhafen (7) (AC-54).
## [br]- `r28_kielwasser_reduziert`: dieselbe Szene bei reduzierter Bewegung; `r28_kielwasser_fokus`: mit Hafenauswahl.
## Zusatz `_lupe<q>`: fünffach um den Rumpf `q` (Control-Skalierung, die Zeichenliste bleibt gleich).
## Nach dem Bild meldet die Szene Konsolenzeilen `KARTE_BELEG_ZIER`. Nur Testgerüst.
extends RefCounted

const SPIELER: int = 1
const KI: int = 2
const LUPE: float = 5.0
const LAGEN: Dictionary = {1: Vector2(80, 150), 2: Vector2(300, 150), 3: Vector2(300, 420), 4: Vector2(80, 420),
		5: Vector2(190, 640), 6: Vector2(330, 640), 7: Vector2(60, 640)}
const NAMEN: Dictionary = {1: "Hamburg", 2: "Rotterdam", 3: "Lissabon", 4: "Dakar", 5: "Santos", 6: "New York",
		7: "Kapstadt"}


## Baut die Karte in [param wurzel], ruft den Fall [param fall] und meldet nach dem Bild die Prüfwerte.
static func zeigen(wurzel: Control, fall: String) -> void:
	var lupe: int = 0
	var basis: String = fall
	var stelle: int = fall.find("_lupe")
	if stelle >= 0:
		lupe = int(fall.substr(stelle + 5))
		basis = fall.substr(0, stelle)
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	_kielwasser_welt(netz, schiffe)
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0})
	var reduziert: bool = basis.ends_with("_reduziert")
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return reduziert, KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.leiste_h_setzen(72.0)
	karte.weltdaten_setzen(KarteWeltdaten.neu(PackedInt64Array(LAGEN.keys()), func(h: int) -> Variant: return LAGEN.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return NAMEN.get(h, ""), SPIELER))
	karte.zeit_quelle_setzen(func() -> int: return 400)
	await wurzel.get_tree().create_timer(0.5).timeout
	if basis.ends_with("_fokus"):
		karte.hafenauswahl(1)
	await wurzel.get_tree().create_timer(0.8).timeout
	if lupe > 0:
		_lupe(karte, lupe)
	for zeile: String in _pruefen(karte):
		print("KARTE_BELEG_ZIER fall=%s %s" % [fall, zeile])


static func _kielwasser_welt(netz: KarteFakes.FakeLinien, schiffe: KarteFakes.FakeSchiffe) -> void:
	netz.linie_dazu(10, SPIELER, [1, 2, 3, 4])
	netz.linie_dazu(20, KI, [5, 6])
	_schiff(schiffe, 1, SPIELER, 1, 2, &"1", 50)
	_schiff(schiffe, 2, SPIELER, 2, 3, &"2", 45)
	_schiff(schiffe, 3, SPIELER, 4, 7, &"2", 50).zustand = SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG
	_schiff(schiffe, 4, SPIELER, 3, 4, &"1", 7)
	var steht: SchiffeLesesicht.SchiffSicht = _schiff(schiffe, 5, SPIELER, 2, 2, &"1", 0)
	steht.zustand = SchiffeLesesicht.ZUSTAND_AM_KAI
	_schiff(schiffe, 6, KI, 5, 6, &"1", 50)
	_schiff(schiffe, 7, SPIELER, 4, 1, &"1", 88)


# Schiff von [param von] nach [param nach] nach [param prozent] seiner Fahrt.
static func _schiff(schiffe: KarteFakes.FakeSchiffe, quelle: int, besitzer: int, von: int, nach: int, klasse: StringName,
		prozent: int) -> SchiffeLesesicht.SchiffSicht:
	schiffe.fahrend_dazu(quelle, besitzer, von, nach)
	var s: SchiffeLesesicht.SchiffSicht = schiffe.liste.back()
	s.klasse = klasse
	s.linie = 10 if besitzer == SPIELER else 20
	s.t_start = -prozent
	s.t_ankunft = 100 - prozent
	return s


# Vergrößert die Karte um den Rumpf [param quelle] (Mitte des Bilds).
static func _lupe(karte: Karte, quelle: int) -> void:
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.form == Zeichenliste.FORM_RUMPF and (e.quelle & (EbeneRumpf.EIGENE_OBEN - 1)) == quelle:
			karte.pivot_offset = e.punkte[0]
			karte.scale = Vector2.ONE * LUPE
			karte.position = karte.size * 0.5 - e.punkte[0]
			return


# Je Rumpf die Zahl seiner Striche (nächster Rumpf) und ihre größte Ausdehnung neben der Kante und hinter dem Heck.
static func _pruefen(karte: Karte) -> Array[String]:
	var aus: Array[String] = []
	var halb: float = KarteFakes.werte().kiel_strich_b * 0.5
	aus.append("bildrate_milli=%d deckkraft=%.2f striche=%d" % [karte.bildrate_milli(), karte.zier_deckkraft(),
			karte.kielwasser().size()])
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.form != Zeichenliste.FORM_RUMPF:
			continue
		var r: Vector2 = e.punkte[1].normalized()
		var n: int = 0
		var neben: float = 0.0
		var hinten: float = 0.0
		for s: KarteKielwasser.Strich in karte.kielwasser():
			if s.a.distance_to(e.punkte[0]) > 26.0:
				continue
			n += 1
			neben = maxf(neben, absf((s.b - e.punkte[0]).dot(r.orthogonal())) + halb - e.breite * 0.5)
			hinten = maxf(hinten, -(s.b - e.punkte[0]).dot(r) + halb - e.groesse * 0.5)
		aus.append("rumpf=%d ebene=%d striche=%d neben_dp=%.1f hinter_heck_dp=%.1f" % [
				e.quelle & (EbeneRumpf.EIGENE_OBEN - 1), e.ebene, n, neben, hinten])
	return aus
