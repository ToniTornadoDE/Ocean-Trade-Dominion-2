## Beleg der Karte-Story 018 im Web-Testbau: echte [Karte] mit einer kleinen Fake-Welt in 390 × 844, Safe Area 47/34,
## `leiste_h` 72. Erreichbar über `?szene=karte_zeichenliste&fall=<fall>`. Fälle:
## [br]- `r18_zustaende`: je ein eigenes Schiff je Zustand (Fährt Küstenfrachter, Fährt Hochseefrachter, Überführung,
##   `ausscheidend` in Fahrt, Wartet auf Kai, Am Kai, Wartet auf Abfahrt, Unzugeteilt; die stehenden an je eigenem Hafen),
##   ein fremdes fahrendes und ein fremdes unzugeteiltes Schiff (Schiffe AC-49). Reduzierte Bewegung an.
## [br]- `r18_heckwelle`: eigene Rümpfe in Fährt, Überführung und `ausscheidend` in Fahrt, ein stehender eigener und ein
##   fahrender fremder (AC-51). Bewegung an.
## [br]- `r18_heckwelle_reduziert`: dieselbe Szene bei reduzierter Bewegung (AC-52).
## [br]- `r18_heckwelle_zeitraffer`: dieselbe Szene im Lauf (`lauf(true)`, `t_lauf(0)`) (AC-52).
## Mit dem Zusatz `_lupe<q>` (etwa `r18_zustaende_lupe8`) vergrößert die Szene das Bild dreifach um den Rumpf `q` (nur
## Ansicht: Control-Skalierung, die Zeichenliste bleibt gleich). Nach dem Bild meldet die Szene je Rumpf und Marke eine
## Konsolenzeile `KARTE_BELEG_018`. Nur Testgerüst.
extends RefCounted

const SPIELER: int = 1
const KI: int = 2
const ROUTE: int = 10
const KI_LINIE: int = 20
const LUPE: float = 3.0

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
	var werte: KarteWerte = KarteFakes.werte()
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(ROUTE, SPIELER, [1, 2, 3, 4])
	netz.linie_dazu(KI_LINIE, KI, [5, 6])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	if basis == "r18_zustaende":
		_fahrend(schiffe, 1, SPIELER, 1, 2, &"1", SchiffeLesesicht.ZUSTAND_FAEHRT, ROUTE)
		_fahrend(schiffe, 2, SPIELER, 2, 3, &"2", SchiffeLesesicht.ZUSTAND_FAEHRT, ROUTE)
		_fahrend(schiffe, 3, SPIELER, 4, 7, &"2", SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG, 0)
		_fahrend(schiffe, 4, SPIELER, 3, 4, &"1", SchiffeLesesicht.ZUSTAND_FAEHRT, ROUTE).ausscheidend = true
		_stehend(schiffe, 5, SPIELER, 1, &"1", SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI, ROUTE)
		_stehend(schiffe, 6, SPIELER, 2, &"2", SchiffeLesesicht.ZUSTAND_AM_KAI, ROUTE)
		_stehend(schiffe, 7, SPIELER, 3, &"1", SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT, ROUTE)
		_stehend(schiffe, 8, SPIELER, 4, &"2", SchiffeLesesicht.ZUSTAND_UNZUGETEILT, 0)
		_fahrend(schiffe, 9, KI, 5, 6, &"2", SchiffeLesesicht.ZUSTAND_FAEHRT, KI_LINIE)
		_stehend(schiffe, 11, KI, 6, &"1", SchiffeLesesicht.ZUSTAND_UNZUGETEILT, 0)
	else:
		_fahrend(schiffe, 1, SPIELER, 1, 2, &"1", SchiffeLesesicht.ZUSTAND_FAEHRT, ROUTE)
		_fahrend(schiffe, 3, SPIELER, 4, 7, &"2", SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG, 0)
		_fahrend(schiffe, 4, SPIELER, 3, 4, &"1", SchiffeLesesicht.ZUSTAND_FAEHRT, ROUTE).ausscheidend = true
		_stehend(schiffe, 6, SPIELER, 2, &"2", SchiffeLesesicht.ZUSTAND_AM_KAI, ROUTE)
		_fahrend(schiffe, 9, KI, 5, 6, &"2", SchiffeLesesicht.ZUSTAND_FAEHRT, KI_LINIE)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	var reduziert: bool = basis == "r18_zustaende" or basis == "r18_heckwelle_reduziert"
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0})
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return reduziert, KarteSeams.new(), KarteHostPort.new(), werte)
	karte.leiste_h_setzen(72.0)
	var haefen: PackedInt64Array = PackedInt64Array(LAGEN.keys())
	karte.weltdaten_setzen(KarteWeltdaten.neu(haefen, func(h: int) -> Variant: return LAGEN.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return NAMEN.get(h, ""), SPIELER))
	await wurzel.get_tree().create_timer(0.4).timeout
	if basis == "r18_heckwelle_zeitraffer":
		karte.lauf(true)
		karte.t_lauf(0)
	await wurzel.get_tree().create_timer(0.8).timeout
	if lupe > 0:
		_lupe(karte, lupe)
	for zeile: String in _pruefen(karte):
		print("KARTE_BELEG_018 fall=%s %s" % [fall, zeile])


static func _fahrend(schiffe: KarteFakes.FakeSchiffe, quelle: int, besitzer: int, von: int, nach: int, klasse: StringName,
		zustand: int, linie: int) -> SchiffeLesesicht.SchiffSicht:
	schiffe.fahrend_dazu(quelle, besitzer, von, nach)
	var s: SchiffeLesesicht.SchiffSicht = schiffe.liste.back()
	s.klasse = klasse
	s.zustand = zustand as SchiffZustand.Wert
	s.linie = linie
	return s


static func _stehend(schiffe: KarteFakes.FakeSchiffe, quelle: int, besitzer: int, hafen: int, klasse: StringName,
		zustand: int, linie: int) -> SchiffeLesesicht.SchiffSicht:
	var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
	s.quelle = quelle
	s.besitzer = besitzer
	s.hafen = hafen
	s.ziel_hafen = hafen
	s.klasse = klasse
	s.zustand = zustand as SchiffZustand.Wert
	s.linie = linie
	schiffe.liste.append(s)
	return s


# Vergrößert die Karte um den Rumpf [param quelle] (Mitte des Bilds).
static func _lupe(karte: Karte, quelle: int) -> void:
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.form == Zeichenliste.FORM_RUMPF and (e.quelle & (EbeneRumpf.EIGENE_OBEN - 1)) == quelle:
			karte.pivot_offset = e.punkte[0]
			karte.scale = Vector2.ONE * LUPE
			karte.position = karte.size * 0.5 - e.punkte[0]
			return


# Je Rumpf: Quelle, Ebene, Form (gefüllt/Umriss), Farbe, Länge × Breite, Segmente; je Rumpf mit Heckwelle: Zahl, Form,
# Farbe und Abstände der Marken.
static func _pruefen(karte: Karte) -> Array[String]:
	var aus: Array[String] = []
	var marken: Dictionary = {}
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.form == Zeichenliste.FORM_RUMPF:
			aus.append("rumpf quelle=%d ebene=%d %s farbe=%s mass=%dx%d segmente=%d" % [
					e.quelle & (EbeneRumpf.EIGENE_OBEN - 1), e.ebene, "umriss" if e.umriss else "gefuellt",
					e.farbe.to_html(false), e.groesse, e.breite, e.segmente])
		elif e.form == Zeichenliste.FORM_WELLE_STRICH or e.form == Zeichenliste.FORM_WELLE_PUNKT:
			if not marken.has(e.quelle):
				marken[e.quelle] = []
			marken[e.quelle].append(e)
	for q: int in marken:
		var m: Array = marken[q]
		var e0: Zeichenliste.Eintrag = m[0]
		var abstaende: PackedStringArray = []
		for e: Zeichenliste.Eintrag in m:
			abstaende.append("%.1f" % e.punkte[1].length())
		aus.append("welle quelle=%d marken=%d form=%s farbe=%s groesse=%.0f strich=%.0f abstand_hinter_mitte=%s" % [
				q, m.size(), e0.form, e0.farbe.to_html(false), e0.groesse, e0.strich, ",".join(abstaende)])
	if marken.is_empty():
		aus.append("welle keine")
	return aus
