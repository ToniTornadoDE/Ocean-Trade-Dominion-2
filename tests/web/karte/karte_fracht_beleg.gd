## Beleg der Karte-Story 019 im Web-Testbau: echte [Karte] mit Fake-Welt in 390 × 844, Safe Area 47/34, `leiste_h` 72,
## reduzierte Bewegung an. Erreichbar über `?szene=karte_zeichenliste&fall=<fall>`. Fälle:
## [br]- `r19_stufen`: acht Häfen mit 0, 119, 120, 240, 360, 600, 720 und 1304 TEU, alle mit Weg (Fracht AC-57).
## [br]- `r19_umriss`: Mengen mit und ohne Weg im eigenen Netz: 600/0, 600/300, 1300/120, 360/360, 720/240 (AC-58).
## [br]- `r19_besitz`: ein Hafen mit Welt-Ladung, eigener und fremder Ladung zu je 120 TEU aus der echten
##   [FrachtLesesicht] (ohne Wegplan, daher Umriss) (AC-59).
## [br]- `r19_platzmangel`: ein Hafen mit 720 TEU, von zwölf fremden Linien in allen Sektoren umgeben (je 3° hinter dem
##   Sektoranfang) und auf der Engpassliste des Spielers (Engpass-Marke) (AC-60).
## Zusatz `_lupe<h>` vergrößert dreifach um Hafen `h`. Nach dem Bild meldet die Szene je Hafen eine Konsolenzeile
## `KARTE_BELEG_019`. Nur Testgerüst.
extends RefCounted

const SPIELER: int = 1
const KI: int = 2
const LUPE: float = 3.0


## Baut die Karte in [param wurzel], ruft den Fall [param fall] und meldet nach dem Bild die Prüfwerte.
static func zeigen(wurzel: Control, fall: String) -> void:
	var lupe: int = 0
	var basis: String = fall
	var stelle: int = fall.find("_lupe")
	if stelle >= 0:
		lupe = int(fall.substr(stelle + 5))
		basis = fall.substr(0, stelle)
	var lagen: Dictionary = {}
	var namen: Dictionary = {}
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	var fracht: FrachtLesesicht = null
	var engpass: KarteFakes.FakeEngpass = KarteFakes.FakeEngpass.new()
	match basis:
		"r19_stufen", "r19_umriss":
			var mengen: Array = [[0, 0], [119, 0], [120, 0], [240, 0], [360, 0], [600, 0], [720, 0], [1304, 0]]
			if basis == "r19_umriss":
				mengen = [[600, 0], [600, 300], [1300, 120], [360, 360], [720, 240]]
			var fake: KarteFakes.FakeFracht = KarteFakes.FakeFracht.new()
			for i: int in mengen.size():
				var h: int = i + 1
				lagen[h] = Vector2(90 + 210 * (i % 2), 130 + 150 * (i / 2))
				namen[h] = "%d TEU" % int(mengen[i][0]) if basis == "r19_stufen" \
						else "%d/%d" % [int(mengen[i][0]), int(mengen[i][1])]
				# Ziel 90: Ladung mit Weg, Ziel 91: ohne Weg.
				fake.je_ziel[h] = {90: int(mengen[i][0]) - int(mengen[i][1]), 91: int(mengen[i][1])}
				fake.wege[Vector2i(h, 90)] = true
			fracht = fake
		"r19_besitz":
			lagen = {1: Vector2(195, 380), 2: Vector2(80, 200), 3: Vector2(310, 600)}
			namen = {1: "Rotterdam", 2: "Hamburg", 3: "Lissabon"}
			netz.linie_dazu(10, SPIELER, [1, 2])
			netz.linie_dazu(20, KI, [1, 3])
			var zustand: FrachtZustand = FrachtZustand.new()
			zustand.ladung_anlegen(1, 2, 120, 0, 1, 0)
			zustand.ladung_anlegen(1, 2, 120, SPIELER, 1, 0)
			zustand.ladung_anlegen(1, 3, 120, KI, 1, 0)
			fracht = FrachtLesesicht.aufbauen(zustand, 0)
		"r19_platzmangel":
			lagen[1] = Vector2(195, 400)
			namen[1] = "Rotterdam"
			for s: int in 12:
				var h: int = s + 2
				lagen[h] = Vector2(195, 400) + Vector2.from_angle(deg_to_rad(30.0 * s + 3.0)) * Vector2(150, 150)
				namen[h] = ""
				netz.linie_dazu(20 + s, KI, [1, h])
			var fake: KarteFakes.FakeFracht = KarteFakes.FakeFracht.new()
			fake.je_ziel[1] = {2: 720}
			fake.wege[Vector2i(1, 2)] = true
			fracht = fake
			engpass.je_besitzer = {SPIELER: [1]}
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new(),
			Karte.SICHT_FRACHT: fracht, Karte.SICHT_ENGPASS: engpass}
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0})
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return true, KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.leiste_h_setzen(72.0)
	var haefen: PackedInt64Array = PackedInt64Array(lagen.keys())
	karte.weltdaten_setzen(KarteWeltdaten.neu(haefen, func(h: int) -> Variant: return lagen.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return namen.get(h, ""), SPIELER))
	await wurzel.get_tree().create_timer(1.0).timeout
	if lupe > 0:
		var kern: Vector2 = karte.bild().transform.nach_bild(lagen[lupe] as Vector2)
		karte.pivot_offset = kern
		karte.scale = Vector2.ONE * LUPE
		karte.position = karte.size * 0.5 - kern
	for zeile: String in _pruefen(karte):
		print("KARTE_BELEG_019 fall=%s %s" % [fall, zeile])


# Je Hafen: Punkte gefüllt/Umriss, Zahl, Sektor und Form der Platzwahl, Farbe; Radius der Punkte zum Kern.
static func _pruefen(karte: Karte) -> Array[String]:
	var aus: Array[String] = []
	var je: Dictionary = {}
	var marken: Dictionary = {}
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.form == Zeichenliste.FORM_MARKE:
			marken[e.quelle] = int(marken.get(e.quelle, 0)) + 1
		if e.ebene != Zeichenliste.EBENE_FRACHTPUNKTE:
			continue
		if not je.has(e.quelle):
			je[e.quelle] = {"gefuellt": 0, "umriss": 0, "zahl": "", "farbe": "", "r": 0.0}
		var d: Dictionary = je[e.quelle]
		if e.form == Zeichenliste.FORM_KREIS:
			d["umriss" if e.umriss else "gefuellt"] += 1
			d["farbe"] = e.farbe.to_html(false)
			var kern: Vector2 = karte.bild().transform.nach_bild(karte.weltdaten().hafen_lage(e.quelle) as Vector2)
			d["r"] = e.punkte[0].distance_to(kern)
		else:
			d["zahl"] = e.text
	for h: int in karte.weltdaten().haefen:
		var erg: PlatzwahlHafen.Ergebnis = karte.platzwahl().ergebnisse.get(h) if karte.platzwahl() != null else null
		var d: Dictionary = je.get(h, {"gefuellt": 0, "umriss": 0, "zahl": "", "farbe": "-", "r": 0.0})
		aus.append(("hafen=%d gefuellt=%d umriss=%d zahl=%s farbe=%s r=%.1f sektor=%d form=%s name_sektor=%d "
				+ "name_form=%s marke=%d marke_sektor=%d marke_rueckfall=%s") % [h,
				d["gefuellt"], d["umriss"], d["zahl"], d["farbe"], d["r"], erg.fracht_sektor if erg else -1,
				erg.fracht_form if erg else "", erg.name_sektor if erg else -1, erg.name_form if erg else "",
				int(marken.get(h, 0)), erg.marke_sektor if erg else -1, erg.marke_rueckfall if erg else ""])
	return aus
