## Beleg der Karte-Story 016 im Web-Testbau: echte [Karte] auf der echten Weltkarte (`KN_M`: 12 Häfen, Lagen, Bögen und
## Namensseiten aus `assets/data/darstellung/weltkarte.json`, Land und Küste aus `kuesten.json` über
## `Darstellung.kuesten()`, Nachtrag 2026-12-22 zu ADR-0004 Abschnitt 1) in 390 × 844, Safe Area 47/34, `leiste_h` 72,
## reduzierte Bewegung an (Schlussbild sofort). Fake-Lesesichten: eigene Route A (10) Hamburg–Rotterdam–Dakar und Route B (11)
## Rotterdam–New York in Minze, KI-Linien [5, 6] Santos–Buenos Aires und [5, 7] Santos–Dakar von Besitzer 2 in Fremd 1, ein
## fahrender eigener und ein fahrender KI-Rumpf, Engpass des Spielers an Hafen 3 (New York, Engpass(3)), ein gesehener
## Nachweis auf Route B. Erreichbar über `?szene=karte_zeichenliste&fall=<fall>`. Fälle:
## [br]- `r16_ruhe`: Ruhebild (AC-28, KI-Reederei AC-46) mit einer bestätigten Prognose (Messing-Strichelung) auf Route A.
## [br]- `r16_fokus`: dasselbe Bild, Fokus auf Rotterdam (AC-29), weicher Rand 16 dp.
## [br]- `r16_bm_ruhe`: Lage aus Brennpunkte AC-12 in Ruhe, ohne Prognose (Brennpunkte AC-35 Ruhe).
## [br]- `r16_bm_fokus`: Fokus FB(1, A) auf Hafen 1 (Hamburg) und Route A, ohne Wahl (Brennpunkte AC-35 Fokus).
## [br]- `r16_bm_wahl`: wie `r16_bm_fokus`, nach der Wahl einer Prognose-Stufe +2 auf Route A (Messing-Strichelung).
## [br]- `r17_nah`: das Ruhebild in der Nahsicht (Story 017, AC-30), Mitte Rotterdam. Dazu eine Zeile `KARTE_MASSE` mit
##   Strich und Größe je Ebene und Form (zum Vergleich mit `r16_ruhe`).
## Nach dem Schlussbild meldet die Szene eine Konsolenzeile `KARTE_BELEG_016` mit den Prüfwerten der Freihaltezone und des
## Landes und eine Zeile `KARTE_MESSPUNKTE` mit Mitte und Normale je Linie in Bild-dp (für `karte_bild_messung.gd`). Nur
## Testgerüst.
extends RefCounted

const HAMBURG: int = 1
const ROTTERDAM: int = 2
const NEW_YORK: int = 3
const SANTOS: int = 5
const BUENOS_AIRES: int = 6
const DAKAR: int = 7
const ROUTE_A: int = 10
const ROUTE_B: int = 11
const KI_56: int = 20
const KI_57: int = 21
const SPIELER: int = 1
const KI: int = 2
const NACHWEIS_T_Z: int = 3600
const EINGRIFF_PROGNOSE: int = 5

const REGELDATEN: String = "res://assets/data/regeldaten/regeldaten.json"
const WELTKARTE: String = "res://assets/data/darstellung/weltkarte.json"
const KUESTEN: String = "res://assets/data/darstellung/kuesten.json"
const NAMEN: Dictionary = {1: "Hamburg", 2: "Rotterdam", 3: "New York", 4: "Savannah", 5: "Santos", 6: "Buenos Aires",
		7: "Dakar", 8: "Durban", 9: "Singapur", 10: "Schanghai", 11: "Sydney", 12: "Perth"}


## Baut die Karte in [param wurzel], ruft den Fall [param fall] und meldet nach dem Schlussbild die Prüfwerte.
static func zeigen(wurzel: Control, fall: String) -> void:
	var werte: KarteWerte = KarteFakes.werte()
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(ROUTE_A, SPIELER, [HAMBURG, ROTTERDAM, DAKAR])
	netz.linie_dazu(ROUTE_B, SPIELER, [ROTTERDAM, NEW_YORK])
	netz.linie_dazu(KI_56, KI, [SANTOS, BUENOS_AIRES])
	netz.linie_dazu(KI_57, KI, [SANTOS, DAKAR])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(5, SPIELER, ROTTERDAM, DAKAR)
	schiffe.liste[0].linie = ROUTE_A
	schiffe.fahrend_dazu(6, KI, SANTOS, DAKAR)
	schiffe.liste[1].linie = KI_57
	var engpass: KarteFakes.FakeEngpass = KarteFakes.FakeEngpass.new()
	engpass.je_besitzer = {SPIELER: [NEW_YORK]}
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe, Karte.SICHT_ENGPASS: engpass}
	port.nachweis = _nachweis()
	port.log_dazu(EINGRIFF_PROGNOSE, &"takt_setzen", {"linie": ROUTE_A})
	var striche: Array = [[EINGRIFF_PROGNOSE, 1]] if fall in ["r16_ruhe", "r16_fokus", "r17_nah"] else []
	port.prognose = _prognose(striche)
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0})
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return true, KarteSeams.new(), KarteHostPort.new(), werte)
	karte.leiste_h_setzen(72.0)
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN), "", "", "")
	var welt: WeltLeser = befund.regeln.welt
	var d: Darstellung = Darstellung.aus_text(FileAccess.get_file_as_string(WELTKARTE), welt, "",
			FileAccess.get_file_as_string(KUESTEN))
	# Wie der Host (`Host._karte_weltdaten`): Lage, Bögen, Namensseite und Küsten nur aus `Darstellung`.
	karte.weltdaten_setzen(KarteWeltdaten.neu(welt.haefen(),
			func(h: int) -> Variant: return Vector2(d.lage(h)) if d.hat_lage(h) else null, d.boegen, d.namen_seite,
			func(h: int) -> String: return NAMEN.get(h, ""), SPIELER, d.kuesten))
	await wurzel.get_tree().create_timer(0.4).timeout
	match fall:
		"r16_fokus":
			karte.fokus([[ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]])
		"r16_bm_fokus":
			karte.fokus([[HAMBURG, Karte.BRENNPUNKT_ORT_HAFEN], [ROUTE_A, Karte.BRENNPUNKT_ORT_LINIE]])
		"r16_bm_wahl":
			karte.fokus([[HAMBURG, Karte.BRENNPUNKT_ORT_HAFEN], [ROUTE_A, Karte.BRENNPUNKT_ORT_LINIE]])
			karte.prognose_wahl(Karte.WAHL_LINIE, ROUTE_A, 2)
		"r17_nah":
			karte._tipp(karte.bild().transform.nach_bild(Vector2(d.lage(ROTTERDAM))))
			karte.nah()
	await wurzel.get_tree().create_timer(0.6).timeout
	print("KARTE_MASSE fall=%s %s" % [fall, JSON.stringify(_masse(karte))])
	print("KARTE_BELEG_016 fall=%s art=%s %s kuesten=%d kuesten_protokoll=%d" % [fall, karte.abdeckung().art,
			_pruefen(karte), d.kuesten().size(), d.kuesten_protokoll().size()])
	print("KARTE_MESSPUNKTE ", JSON.stringify(_messpunkte(karte)))


# Lesesicht der Prognose mit bestätigten Strichen `[eingriff, stufe]` (wie `karte_bahnen_beleg.gd`).
static func _prognose(striche: Array) -> PrognoseLesesicht:
	var liste: Array[PrognoseLesesicht.Strich] = []
	for s: Array in striche:
		liste.append(PrognoseLesesicht.Strich.neu(int(s[0]), int(s[1]), 2))
	return PrognoseLesesicht.mit_strichen(PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, 0), liste)


# Ein gesehenes Fenster mit einer Zeile mit Bahn auf Route B (Rotterdam–New York).
static func _nachweis() -> NachweisLesesicht:
	var s: NachweisLesesicht = NachweisLesesicht.new()
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.beginn_s = NACHWEIS_T_Z
	f.zustand = NachweisZustand.Wert.GESEHEN
	f.ergebnisse_da = true
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.art = &"takt"
	z.ziel = ROUTE_B
	z.hat_bahn = true
	z.ermittelt = true
	f.zeilen.append(z)
	s.fenster.append(f)
	return s


# AC-28: kein Eintrag der Ebenen 3 bis 12 in der Freihaltezone (unter der Kartenfläche), kein Hafenkern in den Rändern.
static func _pruefen(karte: Karte) -> String:
	var kf: Rect2 = karte.kartenflaeche()
	var in_zone: int = 0
	var im_rand: int = 0
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene < Zeichenliste.EBENE_FREMDE_LINIEN or e.ebene > Zeichenliste.EBENE_ENGPASS:
			continue
		for p: Vector2 in e.punkte:
			if p.y > kf.end.y + 0.5:
				in_zone += 1
				break
		if e.ebene == Zeichenliste.EBENE_HAFEN and not kf.grow(0.5).has_point(e.punkte[0]):
			im_rand += 1
	var land: int = 0
	var land_abgedeckt: int = 0
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_LAND:
			land += 1
			if e.abdeckung > 0.0 or not e.abdeckung_punkte.is_empty():
				land_abgedeckt += 1
	return "kartenflaeche=%s freihaltezone_eintraege=%d haefen_im_rand=%d land_eintraege=%d land_abgedeckt=%d" % [kf,
			in_zone, im_rand, land, land_abgedeckt]


# Mitte des mittleren Abschnitts und Normale je Linie (Ebenen 3, 4, 6) und Mitte je Rumpf, in Bild-dp.
static func _messpunkte(karte: Karte) -> Array:
	var aus: Array = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.form == Zeichenliste.FORM_LINIE and e.punkte.size() >= 2 and e.ebene in [Zeichenliste.EBENE_FREMDE_LINIEN,
				Zeichenliste.EBENE_EIGENE_ROUTEN, Zeichenliste.EBENE_BAHNEN]:
			var i: int = e.punkte.size() / 2
			var a: Vector2 = e.punkte[i - 1]
			var b: Vector2 = e.punkte[i]
			var m: Vector2 = (a + b) * 0.5
			var n: Vector2 = (b - a).orthogonal().normalized()
			aus.append({"ebene": e.ebene, "quelle": e.quelle, "x": m.x, "y": m.y, "nx": n.x, "ny": n.y, "strich": e.strich,
					"farbe": e.farbe.to_html(false)})
		elif e.form == Zeichenliste.FORM_RUMPF:
			aus.append({"ebene": e.ebene, "quelle": e.quelle, "x": e.punkte[0].x, "y": e.punkte[0].y, "strich": e.strich,
					"farbe": e.farbe.to_html(false)})
	return aus


# Strich und Größe je Ebene und Form in Bild-dp (Story 017, AC-30: in Übersicht und Nahsicht gleich), sortiert.
static func _masse(karte: Karte) -> Array:
	var menge: Dictionary = {}
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_MEER:
			continue
		menge["%02d %s strich=%.1f groesse=%.1f" % [e.ebene, e.form, e.strich, e.groesse]] = true
	var aus: Array = menge.keys()
	aus.sort()
	return aus
