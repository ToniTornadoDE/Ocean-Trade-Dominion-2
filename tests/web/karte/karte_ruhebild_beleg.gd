## Beleg der Karte-Story 016 im Web-Testbau: echte [Karte] mit einer kleinen Fake-Welt in 390 × 844, Safe Area 47/34,
## `leiste_h` 72, reduzierte Bewegung an (Schlussbild sofort). Erreichbar über `?szene=karte_zeichenliste&fall=<fall>`.
## Fälle:
## [br]- `r16_ruhe`: Ruhebild (AC-28, KI-Reederei AC-46, Brennpunkte AC-35 Ruhe): eigene Route A (Hamburg–Rotterdam–Lissabon)
##   und Rotterdam–Dakar in Minze, KI-Linien [5, 6] und [5, 7] von Besitzer 2 in Fremd 1, ein fahrender eigener und ein
##   fahrender KI-Rumpf, ein gesehener Nachweis auf Rotterdam–Dakar (Nachweislinie Knochenweiß).
## [br]- `r16_fokus`: Fokus auf Rotterdam (AC-29), weicher Rand 16 dp.
## [br]- `r16_bm_fokus`: Fokus FB(1, A) auf Hafen 1 (Hamburg) und Route A (Brennpunkte AC-35 Fokus).
## [br]- `r17_nah`: dasselbe Ruhebild in der Nahsicht (Story 017, AC-30), Mitte Rotterdam. Dazu eine Zeile `KARTE_MASSE` mit
##   Strich und Größe je Ebene und Form (zum Vergleich mit `r16_ruhe`).
## Nach dem Schlussbild meldet die Szene eine Konsolenzeile `KARTE_BELEG_016` mit den Prüfwerten der Freihaltezone und eine
## Zeile `KARTE_MESSPUNKTE` mit Mitte und Normale je Linie in Bild-dp (für `karte_bild_messung.gd`). Nur Testgerüst.
extends RefCounted

const HAMBURG: int = 1
const ROTTERDAM: int = 2
const LISSABON: int = 3
const DAKAR: int = 4
const SANTOS: int = 5
const NEW_YORK: int = 6
const KAPSTADT: int = 7
const ROUTE_A: int = 10
const ROUTE_RD: int = 11
const KI_56: int = 20
const KI_57: int = 21
const SPIELER: int = 1
const KI: int = 2
const NACHWEIS_T_Z: int = 3600

const LAGEN: Dictionary = {HAMBURG: Vector2(205, 110), ROTTERDAM: Vector2(170, 160), LISSABON: Vector2(120, 320),
		DAKAR: Vector2(105, 520), SANTOS: Vector2(250, 700), NEW_YORK: Vector2(40, 170), KAPSTADT: Vector2(330, 560)}
const NAMEN: Dictionary = {HAMBURG: "Hamburg", ROTTERDAM: "Rotterdam", LISSABON: "Lissabon", DAKAR: "Dakar",
		SANTOS: "Santos", NEW_YORK: "New York", KAPSTADT: "Kapstadt"}


## Baut die Karte in [param wurzel], ruft den Fall [param fall] und meldet nach dem Schlussbild die Prüfwerte.
static func zeigen(wurzel: Control, fall: String) -> void:
	var werte: KarteWerte = KarteFakes.werte()
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(ROUTE_A, SPIELER, [HAMBURG, ROTTERDAM, LISSABON])
	netz.linie_dazu(ROUTE_RD, SPIELER, [ROTTERDAM, DAKAR])
	netz.linie_dazu(KI_56, KI, [SANTOS, NEW_YORK])
	netz.linie_dazu(KI_57, KI, [SANTOS, KAPSTADT])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(5, SPIELER, ROTTERDAM, LISSABON)
	schiffe.liste[0].linie = ROUTE_A
	schiffe.fahrend_dazu(6, KI, SANTOS, KAPSTADT)
	schiffe.liste[1].linie = KI_57
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	port.nachweis = _nachweis()
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0})
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return true, KarteSeams.new(), KarteHostPort.new(), werte)
	karte.leiste_h_setzen(72.0)
	var haefen: PackedInt64Array = PackedInt64Array(LAGEN.keys())
	karte.weltdaten_setzen(KarteWeltdaten.neu(haefen, func(h: int) -> Variant: return LAGEN.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return NAMEN.get(h, ""), SPIELER))
	await wurzel.get_tree().create_timer(0.4).timeout
	match fall:
		"r16_fokus":
			karte.fokus([[ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]])
		"r16_bm_fokus":
			karte.fokus([[HAMBURG, Karte.BRENNPUNKT_ORT_HAFEN], [ROUTE_A, Karte.BRENNPUNKT_ORT_LINIE]])
		"r17_nah":
			karte._tipp(karte.bild().transform.nach_bild(LAGEN[ROTTERDAM]))
			karte.nah()
	await wurzel.get_tree().create_timer(0.6).timeout
	print("KARTE_MASSE fall=%s %s" % [fall, JSON.stringify(_masse(karte))])
	print("KARTE_BELEG_016 fall=%s art=%s %s" % [fall, karte.abdeckung().art, _pruefen(karte)])
	print("KARTE_MESSPUNKTE ", JSON.stringify(_messpunkte(karte)))


# Ein gesehenes Fenster mit einer Zeile mit Bahn auf Rotterdam–Dakar.
static func _nachweis() -> NachweisLesesicht:
	var s: NachweisLesesicht = NachweisLesesicht.new()
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.beginn_s = NACHWEIS_T_Z
	f.zustand = NachweisZustand.Wert.GESEHEN
	f.ergebnisse_da = true
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.art = &"takt"
	z.ziel = ROUTE_RD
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
	return "kartenflaeche=%s freihaltezone_eintraege=%d haefen_im_rand=%d" % [kf, in_zone, im_rand]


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
