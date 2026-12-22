## Beleg der Karte-Stories 021 und 022 im Web-Testbau: echte [Karte] mit Fake-Welt in 390 × 844, Safe Area 47/34,
## `leiste_h` 72. Erreichbar über `?szene=karte_zeichenliste&fall=<fall>`. Häfen: 1 Rotterdam, 2 Dakar, 3 Hamburg
## (Heimathafen), 4 Lissabon, 5 New York; eigene Linie A (10) Rotterdam–Dakar, eigene Linie B (11) Hamburg–Lissabon. Fälle:
## [br]- `r21_bahnen`: auf A die bestätigten Prognosen +1, +2, −2 (Eingriffe 5, 6, 7) und die gewählte +3; am Heimathafen
##   der Grundsatz-Bogen (Eingriff 8, +2) (Prognose AC-44).
## [br]- `r21_offen`, `r21_strich`, `r21_kerbe`: E1 `takt_setzen(A)` mit Abschluss +2: offen ohne Strich (1 800 s), offen
##   mit Strich +2 (7 200 s), Bereit nach der Folge (Nachweis AC-61).
## [br]- `r21_nicht`: E1 „nicht ermittelt“ (Nachweis AC-62).
## [br]- `r22_bogen`: gesehener Nachweis eines `grundsatz_setzen` am Heimathafen und eines `kai_kaufen` (ohne Bahn)
##   (Nachweis AC-65).
## [br]- `r22_grau`: auf A die Strichelung +2, auf B eine gesehene Nachweislinie mit Kerbe (Nachweis AC-70).
## [br]- `r22_drei`: bereites Fenster auf A, `ende()` von 16 ohne reduzierte Bewegung; Bild nach 3 000 ms (Nachweis AC-71,
##   nur Karten-Teil).
## [br]- `r22_treffer`: gesehene Kerbe auf A, ein eigener Rumpf unter der Kerbe; Tipps 21 dp und 23 dp entlang der Bahn
##   (Nachweis AC-72, Karten-Teil); zwei Marken zeigen die Tipp-Orte.
## Zusatz `_lupe<h>` vergrößert dreifach um Hafen `h`, `_lupek` um die erste Kerbe. Nach dem Bild meldet die Szene je
## Bahn eine Konsolenzeile `KARTE_BELEG_021`. Graustufen erzeugt der Beleg-Lauf per CSS-Filter im Browser. Nur Testgerüst.
extends RefCounted

const SPIELER: int = 1
const LINIE_A: int = 10
const LINIE_B: int = 11
const HEIM: int = 3
const T_Z: int = 3600
const LUPE: float = 3.0


## Baut die Karte in [param wurzel], ruft den Fall [param fall] und meldet nach dem Bild die Prüfwerte.
static func zeigen(wurzel: Control, fall: String) -> void:
	var lupe: String = ""
	var basis: String = fall
	var stelle: int = fall.find("_lupe")
	if stelle >= 0:
		lupe = fall.substr(stelle + 5)
		basis = fall.substr(0, stelle)
	var lagen: Dictionary = {1: Vector2(110, 260), 2: Vector2(230, 520), 3: Vector2(90, 140), 4: Vector2(300, 330),
			5: Vector2(300, 620)}
	var namen: Dictionary = {1: "Rotterdam", 2: "Dakar", 3: "Hamburg", 4: "Lissabon", 5: "New York"}
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(LINIE_A, SPIELER, [1, 2])
	netz.linie_dazu(LINIE_B, SPIELER, [3, 4])
	netz.linie_dazu(20, 2, [4, 5])
	var ident: IdentitaetLesesicht = KarteFakes.identitaet("#40D0B0")
	ident.heimathafen = HEIM
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.log_dazu(5, &"takt_setzen", {"linie": LINIE_A})
	port.log_dazu(6, &"schiffszahl_setzen", {"linie": LINIE_A})
	port.log_dazu(7, &"takt_setzen", {"linie": LINIE_A})
	port.log_dazu(8, &"grundsatz_setzen", {"fach": "am_kai"})
	port.log_dazu(9, &"kai_kaufen", {"hafen": 4})
	port.log_dazu(12, &"takt_setzen", {"linie": LINIE_B})
	var reduziert: bool = true
	var wahl: int = 0
	match basis:
		"r21_bahnen":
			port.prognose = _prognose([[5, 1], [6, 2], [7, -2], [8, 2]])
			wahl = 3
		"r21_offen":
			port.prognose = _prognose([])
			port.nachweis = _sicht([[5, &"takt_setzen", LINIE_A, true]], NachweisZustand.Wert.OFFEN)
		"r21_strich":
			port.prognose = _prognose([[5, 2]])
			port.nachweis = _sicht([[5, &"takt_setzen", LINIE_A, true]], NachweisZustand.Wert.OFFEN)
		"r21_kerbe":
			port.prognose = _prognose([[5, 2]])
			port.nachweis = _sicht([[5, &"takt_setzen", LINIE_A, true]], NachweisZustand.Wert.BEREIT)
		"r21_nicht":
			port.prognose = _prognose([[5, 2]])
			port.nachweis = _sicht([[5, &"takt_setzen", LINIE_A, false]], NachweisZustand.Wert.GESEHEN)
		"r22_bogen":
			port.nachweis = _sicht([[8, &"grundsatz_setzen", 0, true], [9, &"kai_kaufen", 4, true]],
					NachweisZustand.Wert.GESEHEN)
		"r22_grau":
			port.prognose = _prognose([[5, 2]])
			port.nachweis = _sicht([[12, &"takt_setzen", LINIE_B, true]], NachweisZustand.Wert.GESEHEN)
		"r22_drei":
			port.prognose = _prognose([[5, 2]])
			port.nachweis = _sicht([[5, &"takt_setzen", LINIE_A, true]], NachweisZustand.Wert.BEREIT)
			reduziert = false
		"r22_treffer":
			port.nachweis = _sicht([[5, &"takt_setzen", LINIE_A, true]], NachweisZustand.Wert.GESEHEN)
			var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
			s.quelle = 70
			s.besitzer = SPIELER
			s.klasse = &"2"
			s.linie = LINIE_A
			s.zustand = SchiffeLesesicht.ZUSTAND_FAEHRT
			s.hafen = 1
			s.ziel_hafen = 2
			s.t_start = -100
			s.t_ankunft = 100
			schiffe.liste.append(s)
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe, Karte.SICHT_IDENTITAET: ident}
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0})
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return reduziert, KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.leiste_h_setzen(72.0)
	var haefen: PackedInt64Array = PackedInt64Array(lagen.keys())
	karte.weltdaten_setzen(KarteWeltdaten.neu(haefen, func(h: int) -> Variant: return lagen.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return namen.get(h, ""), SPIELER))
	if wahl != 0:
		karte.prognose_wahl(Karte.WAHL_LINIE, LINIE_A, wahl)
	await wurzel.get_tree().create_timer(0.5).timeout
	if basis in ["r21_kerbe", "r22_drei"]:
		karte.ende()
	var t0: int = Time.get_ticks_msec()
	await wurzel.get_tree().create_timer(3.0 if basis == "r22_drei" else 1.0).timeout
	if basis == "r22_drei":
		print("KARTE_BELEG_021 fall=%s ende_bis_bild_ms=%d phase=%d" % [fall, Time.get_ticks_msec() - t0,
				karte.folgen().phase])
	if basis == "r22_treffer" and not karte.kerben().is_empty():
		_treffer_zeigen(wurzel, karte, fall)
	if not lupe.is_empty():
		var kern: Vector2
		if lupe == "k" and not karte.kerben().is_empty():
			kern = karte.kerben()[0].mitte
		else:
			kern = karte.bild().transform.nach_bild(lagen[int(lupe)] as Vector2)
		karte.pivot_offset = kern
		karte.scale = Vector2.ONE * LUPE
		karte.position = karte.size * 0.5 - kern
	for zeile: String in _pruefen(karte):
		print("KARTE_BELEG_021 fall=%s %s" % [fall, zeile])


# Tipps 21 und 23 dp entlang der Bahn neben die Mitte der ersten Kerbe: meldet das Ergebnis und setzt zwei kleine Marken
# (Knochen-Zwei-Kreis 21 dp, Fremd-Kreis 23 dp) als eigenes Overlay über der Karte.
static func _treffer_zeigen(wurzel: Control, karte: Karte, fall: String) -> void:
	var k: KarteTreffer.Kerbe = karte.kerben()[0]
	var bahn_richtung: Vector2 = Vector2(230 - 110, 520 - 260).normalized()
	for d: float in [21.0, 23.0]:
		var p: Vector2 = k.mitte + bahn_richtung * d
		var erg: KarteTreffer.Ergebnis = karte.treffer_bewerten(p)
		print("KARTE_BELEG_021 fall=%s tipp_dp=%.0f art=%s kennungen=%s" % [fall, d, erg.art, str(Array(erg.kennungen))])
		var marke: ColorRect = ColorRect.new()
		marke.color = Color("#C8C0B0") if d < 22.0 else Color("#9C9888")
		marke.size = Vector2(3, 3)
		marke.position = p - Vector2(1.5, 1.5)
		marke.mouse_filter = Control.MOUSE_FILTER_IGNORE
		karte.add_child(marke)
	print("KARTE_BELEG_021 fall=%s kerbe=%s kennung=%d" % [fall, str(k.mitte), k.kennung])


static func _prognose(striche: Array) -> PrognoseLesesicht:
	var liste: Array[PrognoseLesesicht.Strich] = []
	for s: Array in striche:
		liste.append(PrognoseLesesicht.Strich.neu(int(s[0]), int(s[1]), 2))
	return PrognoseLesesicht.mit_strichen(PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, 0), liste)


# Ein Fenster im Zustand [param zustand] mit Zeilen `[eingriff, art, ziel, ermittelt]`; offen ohne Zeilen.
static func _sicht(zeilen: Array, zustand: int) -> NachweisLesesicht:
	var s: NachweisLesesicht = NachweisLesesicht.new()
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.beginn_s = T_Z
	f.zustand = zustand
	s.fenster.append(f)
	if zustand == NachweisZustand.Wert.OFFEN:
		return s
	f.ergebnisse_da = true
	for d: Array in zeilen:
		var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
		z.eingriff_id = int(d[0])
		z.art = d[1] as StringName
		z.ziel = int(d[2])
		z.zustand = zustand
		z.hat_bahn = z.art != &"kai_kaufen"
		z.ermittelt = bool(d[3])
		z.abstand_da = z.ermittelt
		z.sp = 2 if z.ermittelt else 0
		z.einmalig_gezahlt = z.art == &"kai_kaufen"
		f.zeilen.append(z)
	return s


# Je Quelle der Ebene 6: Zahl der Striche, Stärke, Farbe, Abstand der ersten Lage zur Route; dazu die Kerben.
static func _pruefen(karte: Karte) -> Array[String]:
	var aus: Array[String] = []
	var je: Dictionary = {}
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene != Zeichenliste.EBENE_BAHNEN:
			continue
		if not je.has(e.quelle):
			je[e.quelle] = {"striche": 0, "strich": e.strich, "farbe": e.farbe.to_html(false), "laengen": {}}
		je[e.quelle]["striche"] += 1
		je[e.quelle]["laengen"][snappedf(EbeneBahnen.laenge(e.punkte), 1.0)] = true
	for q: int in je:
		var d: Dictionary = je[q]
		aus.append("bahn=%d striche=%d strich=%.1f farbe=%s laengen=%s" % [q, d["striche"], d["strich"], d["farbe"],
				str(d["laengen"].keys())])
	if je.is_empty():
		aus.append("bahnen=0")
	for k: KarteTreffer.Kerbe in karte.kerben():
		aus.append("kerbe mitte=%s kennung=%d" % [str(k.mitte), k.kennung])
	return aus
