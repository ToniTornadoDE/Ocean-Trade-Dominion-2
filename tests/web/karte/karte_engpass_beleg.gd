## Beleg der Karte-Stories 025 und 026 im Web-Testbau: echte [Karte] mit Fake-Welt in 390 × 844, Safe Area 47/34,
## `leiste_h` 72. Erreichbar über `?szene=karte_zeichenliste&fall=<fall>`. Die Engpässe der Fälle `r25_stau` bis
## `r25_frachtberg` baut der echte [method EngpassBesitzerSicht.eintrag_bauen] mit den Regeldaten E0 (`stau_dauer_s` 21 600,
## `umstieg_grenze_teu` 600). Hafen 3 ist der Prüfhafen. Fälle:
## [br]- `r25_stau`: Stau seit 21 599 s (Engpass AC-33, erstes Bild). `r25_kai`: seit 21 600 s. `r25_beide`: seit 32 400 s
##   (Kai 1500 ‰) und w 780 TEU (Frachtpunkte 780).
## [br]- `r25_umstieg`: w 600 (5 Punkte). `r25_frachtberg`: 600 TEU Welt-Ladung, w 0 (Engpass AC-34).
## [br]- `r25_drei`: fünf Engpässe des Spielers (Schwere-Folge 4, 2, 3, 1, 6), Stau der fremden Reederei F1 an Hafen 5
##   (Engpass AC-35, AC-38).
## [br]- `r26_zeitraffer`: wie `r25_drei` im Lauf (`lauf(true)`); `r26_einsetzen`: `ende()` ohne reduzierte Bewegung, die
##   Szene meldet je Bild Zeit und Anteil (Engpass AC-36).
## [br]- `r26_knoten`: Hafen 3 mit zwölf Linien (eine eigene, elf fremde), Engpass und Frachtpunkten; `r26_bildrand`: Hafen
##   20 dp vom linken Bildrand mit Engpass (Engpass AC-37). Die Szene meldet die Abstände der Marke.
## Zusatz `_halt<ms>` (nur `r26_einsetzen`) hält das Bild `ms` nach Beginn des Einsetzens an. Zusatz `_lupe<h>` vergrößert dreifach um Hafen `h`. Konsolenzeilen `KARTE_BELEG_025`. Nur Testgerüst.
extends RefCounted

## Referenz-x des Randhafens in `r26_bildrand`: in der Übersicht 20 dp vom Bildrand (Konsole `kern=20`).
const RANDHAFEN_X: float = -25.8
## Eingeblendete Werte aus der Prüfzeile und ihre Beschriftung im Bild.
const ABSTAENDE: Array = [["stufe", "Dichte-Stufe"], ["kern_rand", "Hafen zum Rand"], ["route", "Route"], ["ring", "Ring"],
		["name", "Name"], ["punkte", "Frachtpunkte"], ["bildrand", "Rand"]]
const SPIELER: int = 1
const F1: int = 2
const LUPE: float = 3.0
const E0: String = "res://tests/fixtures/engpass_und_grundsaetze/regeldaten_e0.json"


## Baut die Karte in [param wurzel], ruft den Fall [param fall] und meldet nach dem Bild die Prüfwerte.
static func zeigen(wurzel: Control, fall: String) -> Karte:
	var lupe: int = 0
	var halt_ms: int = -1
	var basis: String = fall
	var halt_stelle: int = fall.find("_halt")
	if halt_stelle >= 0:
		halt_ms = int(fall.substr(halt_stelle + 5))
		basis = fall.substr(0, halt_stelle)
	var stelle: int = fall.find("_lupe")
	if stelle >= 0:
		lupe = int(fall.substr(stelle + 5))
		basis = fall.substr(0, stelle)
	var lagen: Dictionary = {1: Vector2(90, 150), 2: Vector2(300, 170), 3: Vector2(190, 360), 4: Vector2(80, 560),
			5: Vector2(300, 560), 6: Vector2(200, 680)}
	var namen: Dictionary = {1: "Hamburg", 2: "Rotterdam", 3: "Lissabon", 4: "Dakar", 5: "Santos", 6: "Kapstadt"}
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 3, 4])
	netz.linie_dazu(11, SPIELER, [2, 3])
	netz.linie_dazu(20, F1, [5, 6])
	var engpass: KarteFakes.FakeEngpass = KarteFakes.FakeEngpass.new()
	var fracht: KarteFakes.FakeFracht = KarteFakes.FakeFracht.new()
	var regeln: EngpassRegeldaten = _regeldaten()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var reduziert: bool = true
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	if basis in ["r25_stau", "r25_kai", "r25_beide"]:
		# Die Kette vor dem Kai (Engpass AC-33): zwei eigene Schiffe „Wartet auf Kai“ in Lissabon.
		for q: int in [71, 72]:
			schiffe.liste.append(_wartend(q))
	match basis:
		"r25_stau", "r25_kai", "r25_beide", "r25_umstieg", "r25_frachtberg":
			var stau: int = {"r25_stau": 21599, "r25_kai": 21600, "r25_beide": 32400}.get(basis, 0)
			var w_b: int = {"r25_beide": 780, "r25_umstieg": 600}.get(basis, 0)
			var e: EngpassBesitzerSicht.Eintrag = EngpassBesitzerSicht.eintrag_bauen(3, stau > 0, stau, w_b, regeln, fehler)
			var liste: Array = [e] if e != null else []
			engpass.eintraege = {SPIELER: liste}
			var menge: int = {"r25_beide": 780, "r25_umstieg": 600, "r25_frachtberg": 600}.get(basis, 0)
			if menge > 0:
				fracht.je_ziel[3] = {4: menge}
				fracht.wege[Vector2i(3, 4)] = true
			print("KARTE_BELEG_025 fall=%s eintrag=%s gruende=%s schwere_pm=%d" % [fall, str(e != null),
					str(e.gruende) if e != null else "[]", e.schwere_pm if e != null else 0])
		"r25_drei", "r26_zeitraffer", "r26_einsetzen":
			engpass.je_besitzer = {SPIELER: [4, 2, 3, 1, 6], F1: [5]}
			reduziert = basis != "r26_einsetzen"
		"r26_knoten":
			engpass.je_besitzer = {SPIELER: [3]}
			fracht.je_ziel[3] = {4: 600}
			fracht.wege[Vector2i(3, 4)] = true
			for i: int in 11:
				var h: int = 20 + i
				var winkel: float = deg_to_rad(30.0 * float(i + 1) + 8.0)
				lagen[h] = (lagen[3] as Vector2) + Vector2.from_angle(winkel) * 150.0
				namen[h] = ""
				netz.linie_dazu(40 + i, F1, [3, h])
			# Reservierte Prognose-Bahn an der eigenen Route Hamburg – Lissabon – Dakar (Engpass AC-37).
			port.log_dazu(5, &"takt_setzen", {"linie": 10})
			var striche: Array[PrognoseLesesicht.Strich] = [PrognoseLesesicht.Strich.neu(5, 2, 2)]
			port.prognose = PrognoseLesesicht.mit_strichen(PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, 0), striche)
		"r26_bildrand":
			# In der Übersicht 20 dp vom Bildrand (Konsole: `kern_rand`).
			lagen[1] = Vector2(RANDHAFEN_X, 300)
			engpass.je_besitzer = {SPIELER: [1]}
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe,
			Karte.SICHT_FRACHT: fracht, Karte.SICHT_ENGPASS: engpass}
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
	await wurzel.get_tree().create_timer(0.8).timeout
	if basis == "r26_zeitraffer":
		karte.lauf(true)
		await wurzel.get_tree().create_timer(0.5).timeout
	if basis == "r26_einsetzen":
		karte.lauf(true)
		await wurzel.get_tree().create_timer(0.5).timeout
		karte.ende()
		var t0: int = Time.get_ticks_msec()
		var einsatz_ms: int = -1
		while Time.get_ticks_msec() - t0 < 600:
			await wurzel.get_tree().process_frame
			var m: Array = _marken(karte)
			if m.is_empty():
				continue
			var e: Zeichenliste.Eintrag = m[0]
			if einsatz_ms < 0 and karte.folgen().phase == KarteFolgen.PHASE_EINSETZEN:
				einsatz_ms = Time.get_ticks_msec() - t0
			# Halt: das Bild `halt_ms` nach Beginn des Einsetzens bleibt stehen (Beleg „100 ms nach dem Einsetzen“).
			if halt_ms >= 0 and einsatz_ms >= 0 and Time.get_ticks_msec() - t0 - einsatz_ms >= halt_ms:
				karte.process_mode = Node.PROCESS_MODE_DISABLED
				print("KARTE_BELEG_025 fall=%s halt nach_einsetzen_ms=%d anteil=%.3f deckkraft=%.3f diagonale=%.2f" % [
						fall, Time.get_ticks_msec() - t0 - einsatz_ms, karte.folgen().marken_anteil(), e.farbe.a,
						e.punkte[1].distance_to(e.punkte[5])])
				break
			print("KARTE_BELEG_025 fall=%s t_ms=%d phase=%d anteil=%.3f deckkraft=%.3f diagonale=%.2f" % [fall,
					Time.get_ticks_msec() - t0, karte.folgen().phase, karte.folgen().marken_anteil(), e.farbe.a,
					e.punkte[1].distance_to(e.punkte[5])])
	else:
		await wurzel.get_tree().create_timer(0.5).timeout
	if lupe > 0:
		var kern: Vector2 = karte.bild().transform.nach_bild(lagen[lupe] as Vector2)
		karte.pivot_offset = kern
		karte.scale = Vector2.ONE * LUPE
		karte.position = karte.size * 0.5 - kern
	for zeile: String in _pruefen(karte):
		print("KARTE_BELEG_025 fall=%s %s" % [fall, zeile])
	if lupe == 0 and basis in ["r26_knoten", "r26_bildrand"]:
		_abstaende_zeigen(wurzel, _pruefen(karte))
	return karte


# Blendet die gemessenen Abstände der Marke unten links ein (Engpass AC-37, „mit eingeblendeten Abständen“).
static func _abstaende_zeigen(wurzel: Control, zeilen: Array[String]) -> void:
	var text: String = ""
	for zeile: String in zeilen:
		for teil: String in zeile.split(" "):
			for paar: Array in ABSTAENDE:
				if teil.begins_with(String(paar[0]) + "="):
					text += "%s %s\n" % [paar[1], teil.get_slice("=", 1)]
	var l: Label = Label.new()
	l.text = "Marke, Abstand in dp\n" + text.strip_edges()
	l.add_theme_font_size_override(&"font_size", 13)
	l.add_theme_color_override(&"font_color", Color("#ECE4D4"))
	l.position = Vector2(12, float(wurzel.size.y) - 200.0)
	wurzel.add_child(l)


# Ein eigenes Schiff der Linie 11, das in Lissabon auf den Kai wartet.
static func _wartend(quelle: int) -> SchiffeLesesicht.SchiffSicht:
	var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
	s.quelle = quelle
	s.besitzer = SPIELER
	s.klasse = &"1"
	s.linie = 11
	s.zustand = SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI
	s.richtung = Linie.Richtung.HIN
	s.hafen = 3
	return s


static func _regeldaten() -> EngpassRegeldaten:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(E0))
	var b: Dictionary = d["bezug"]
	return EngpassRegeldaten.aus_abschnitt(d["engpass"] as Dictionary, int(b["grund_s"]), int(b["je_teu_s"]),
			int(b["kapazitaet_max"]), int(b["kapazitaet_min"])).regeldaten


static func _marken(karte: Karte) -> Array:
	var aus: Array = []
	if karte.bild() == null:
		return aus
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_ENGPASS:
			aus.append(e)
	return aus


# Je Marke: Hafen, Farbe, Diagonale, Sektor und Abstände (Formel `platz_kosten`, Engpass AC-37): zur nächsten Route, zum
# Ringstapel (`R_STAPEL`), zum Namen, zu den Frachtpunkten und zum Rand der Kartenfläche; jeweils Kante zu Kante.
static func _pruefen(karte: Karte) -> Array[String]:
	var aus: Array[String] = []
	var liste: Array[Zeichenliste.Eintrag] = karte.bild().zeichenliste.eintraege()
	var schrift: Font = karte.get_theme_default_font()
	for m: Zeichenliste.Eintrag in _marken(karte):
		var poly: PackedVector2Array = m.punkte
		var halb_rand: float = m.strich * 0.5
		var kern: Vector2 = karte.bild().transform.nach_bild(karte.weltdaten().hafen_lage(m.quelle) as Vector2)
		var route: float = INF
		var name: float = INF
		var punkte: float = INF
		for e: Zeichenliste.Eintrag in liste:
			if e.form == Zeichenliste.FORM_LINIE and (e.ebene == Zeichenliste.EBENE_EIGENE_ROUTEN
					or e.ebene == Zeichenliste.EBENE_FREMDE_LINIEN):
				for p: Vector2 in poly:
					route = minf(route, KarteTreffer.abstand_zur_polylinie(p, e.punkte) - e.strich * 0.5 - halb_rand)
			elif e.ebene == Zeichenliste.EBENE_BESCHRIFTUNG and e.form == Zeichenliste.FORM_TEXT and e.quelle == m.quelle:
				var breite: float = schrift.get_string_size(e.text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(e.groesse)).x
				var r: Rect2 = Rect2(e.punkte[0] - Vector2(0, e.groesse), Vector2(breite, e.groesse * 1.2))
				for p: Vector2 in poly:
					name = minf(name, _abstand_rect(p, r) - halb_rand)
			elif e.ebene == Zeichenliste.EBENE_FRACHTPUNKTE and e.form == Zeichenliste.FORM_KREIS and e.quelle == m.quelle:
				for p: Vector2 in poly:
					punkte = minf(punkte, p.distance_to(e.punkte[0]) - e.groesse * 0.5 - halb_rand)
		var ring: float = INF
		var rand: float = INF
		# Bildrand wie in der Platzwahl: seitlich der Bildschirm, oben und unten die Kartenfläche.
		var kf: Rect2 = karte.bild().kartenflaeche
		var flaeche: Rect2 = Rect2(0.0, kf.position.y, karte.size.x, kf.size.y)
		for p: Vector2 in poly:
			ring = minf(ring, p.distance_to(kern) - KarteFormeln.R_STAPEL - halb_rand)
			rand = minf(rand, minf(minf(p.x - flaeche.position.x, flaeche.end.x - p.x),
					minf(p.y - flaeche.position.y, flaeche.end.y - p.y)) - halb_rand)
		var erg: PlatzwahlHafen.Ergebnis = karte.platzwahl().ergebnisse.get(m.quelle)
		var kern_rand: float = minf(minf(kern.x - flaeche.position.x, flaeche.end.x - kern.x),
				minf(kern.y - flaeche.position.y, flaeche.end.y - kern.y))
		aus.append("stufe=%d kern_rand=%.1f kern=%d,%d name_form=%s fracht_form=%s fracht_r=%.1f" % [erg.stufe if erg else 0, kern_rand, kern.x, kern.y,
				erg.name_form if erg else "", erg.fracht_form if erg else "", erg.fracht_radius if erg else 0.0])
		aus.append("marke=%d farbe=%s deckkraft=%.2f diagonale=%.1f rand_strich=%.1f sektor=%d rueckfall=%s route=%.1f ring=%.1f name=%s punkte=%s bildrand=%.1f" % [
				m.quelle, m.farbe.to_html(false), m.farbe.a, poly[1].distance_to(poly[5]), m.strich,
				erg.marke_sektor if erg else -1, erg.marke_rueckfall if erg else "", route, ring,
				"-" if name == INF else "%.1f" % name, "-" if punkte == INF else "%.1f" % punkte, rand])
	aus.append("marken=%s" % str(Array(karte.marken())))
	return aus


static func _abstand_rect(p: Vector2, r: Rect2) -> float:
	var dx: float = maxf(maxf(r.position.x - p.x, 0.0), p.x - r.end.x)
	var dy: float = maxf(maxf(r.position.y - p.y, 0.0), p.y - r.end.y)
	return sqrt(dx * dx + dy * dy)
