## Beleg der Karte-Story 020 im Web-Testbau: echte [Karte] mit Fake-Welt in 390 × 844, Safe Area 47/34, `leiste_h` 72.
## Erreichbar über `?szene=karte_zeichenliste&fall=<fall>`. Netz `WP`-artig: Linie A (10) Hamburg–Lissabon–Dakar und Linie B
## (11) Rotterdam–Lissabon des Spielers. Prüfhafen 3 (Lissabon) mit 600 TEU. Fälle:
## [br]- `r20_filter`: Linienfilter auf A; an Lissabon `hin` 360 und `rueck` 240 TEU auf A, 600 TEU auf B (Fracht AC-61).
##   `r20_filteraus`: dieselbe Ladung im Ruhebetrieb.
## [br]- `r20_schwinden_halt<ms>`: ein eigenes Schiff am Kai in Lissabon lädt 240 TEU (600 → 360); das Bild bleibt `ms` nach
##   dem ersten Bild mit der Änderung (Ladebeginn) stehen (Fracht AC-62). `r20_fremd`: dasselbe mit einem fremden Schiff. `r20_steigen`: 360 → 600.
## [br]- `r20_reduziert`: wie `r20_schwinden` bei reduzierter Bewegung (AC-63).
## [br]- `r20_zeitraffer`: im Lauf (`lauf(true)`); `r20_rueckkehr`: Ladung im Lauf auf 360, dann `ende()` (AC-63).
## Zusatz `_lupe<h>` vergrößert dreifach um Hafen `h`. Konsolenzeilen `KARTE_BELEG_020`. Nur Testgerüst.
extends RefCounted

const SPIELER: int = 1
const FREMD: int = 2
const HAFEN: int = 3
const LUPE: float = 3.0


## Baut die Karte in [param wurzel], ruft den Fall [param fall] und meldet nach dem Bild die Prüfwerte.
static func zeigen(wurzel: Control, fall: String) -> void:
	var lupe: int = 0
	var halt_ms: int = -1
	var basis: String = fall
	var stelle: int = basis.find("_lupe")
	if stelle >= 0:
		lupe = int(basis.substr(stelle + 5))
		basis = basis.substr(0, stelle)
	stelle = basis.find("_halt")
	if stelle >= 0:
		halt_ms = int(basis.substr(stelle + 5))
		basis = basis.substr(0, stelle)
	var lagen: Dictionary = {1: Vector2(90, 150), 2: Vector2(300, 170), 3: Vector2(190, 400), 4: Vector2(110, 640),
			5: Vector2(300, 620)}
	var namen: Dictionary = {1: "Hamburg", 2: "Rotterdam", 3: "Lissabon", 4: "Dakar", 5: "Santos"}
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 3, 4])
	netz.linie_dazu(11, SPIELER, [2, 3])
	netz.linie_dazu(20, FREMD, [3, 5])
	var fracht: KarteFakes.FakeFracht = KarteFakes.FakeFracht.new()
	fracht.je_ziel = {1: {3: 240}, 2: {3: 360}, 3: {4: 600}, 4: {1: 120}}
	for v: Vector2i in [Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 4), Vector2i(4, 1)]:
		fracht.wege[v] = true
	if basis.begins_with("r20_filter"):
		fracht.je_ziel[3] = {4: 360, 1: 240, 2: 600}
		fracht.wege[Vector2i(3, 1)] = true
		fracht.wege[Vector2i(3, 2)] = true
		fracht.linie_teu = {Vector3i(10, Linie.Richtung.HIN, 3): 360, Vector3i(10, Linie.Richtung.ZURUECK, 3): 240,
				Vector3i(11, Linie.Richtung.ZURUECK, 3): 600, Vector3i(10, Linie.Richtung.HIN, 1): 240}
	if basis == "r20_steigen":
		fracht.je_ziel[3] = {4: 360}
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
	s.quelle = 1
	s.besitzer = FREMD if basis == "r20_fremd" else SPIELER
	s.zustand = SchiffeLesesicht.ZUSTAND_AM_KAI
	s.hafen = HAFEN
	s.ladung_teu = 240
	schiffe.liste.append(s)
	var reduziert: bool = basis == "r20_reduziert"
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe, Karte.SICHT_FRACHT: fracht}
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
	match basis:
		"r20_filter":
			karte.linienfilter(10)
			await wurzel.get_tree().create_timer(0.6).timeout
		"r20_schwinden", "r20_fremd", "r20_reduziert", "r20_steigen":
			var vor: String = _hafen_zeile(karte)
			fracht.je_ziel[3] = {4: 600 if basis == "r20_steigen" else 360}
			# Zeit ab dem ersten Bild, das die Änderung zeigt (Ladebeginn im Bild; der Snapshot folgt ein bis zwei Bilder später).
			var t_aenderung: int = Time.get_ticks_msec()
			var t0: int = -1
			var halt: int = halt_ms if halt_ms >= 0 else 400
			while true:
				await wurzel.get_tree().process_frame
				var zeile: String = _hafen_zeile(karte)
				if t0 < 0 and zeile != vor:
					t0 = Time.get_ticks_msec()
					print("KARTE_BELEG_020 fall=%s ladebeginn_im_bild_nach_ms=%d" % [fall, t0 - t_aenderung])
				if t0 < 0:
					continue
				var dt: int = Time.get_ticks_msec() - t0
				print("KARTE_BELEG_020 fall=%s t_ms=%d %s" % [fall, dt, zeile])
				if dt >= halt:
					karte.process_mode = Node.PROCESS_MODE_DISABLED
					print("KARTE_BELEG_020 fall=%s halt t_ms=%d" % [fall, dt])
					break
		"r20_zeitraffer":
			karte.lauf(true)
			await wurzel.get_tree().create_timer(0.5).timeout
		"r20_rueckkehr":
			karte.lauf(true)
			await wurzel.get_tree().create_timer(0.4).timeout
			fracht.je_ziel[3] = {4: 360}
			await wurzel.get_tree().create_timer(0.2).timeout
			karte.ende()
			await wurzel.get_tree().create_timer(0.8).timeout
		_:
			await wurzel.get_tree().create_timer(0.3).timeout
	if lupe > 0:
		var kern: Vector2 = karte.bild().transform.nach_bild(lagen[lupe] as Vector2)
		karte.pivot_offset = kern
		karte.scale = Vector2.ONE * LUPE
		karte.position = karte.size * 0.5 - kern
	for h: int in [1, 2, 3, 4]:
		print("KARTE_BELEG_020 fall=%s hafen=%d %s" % [fall, h, _punkte(karte, h)])
	print("KARTE_BELEG_020 fall=%s fertig" % fall)


static func _hafen_zeile(karte: Karte) -> String:
	return _punkte(karte, HAFEN)


# Punkte (Kreise) des Hafens [param h] mit Deckkraft und gefüllt/Umriss, Zahlen und Reihen (Linienfilter: Reihe 1 = rueck).
static func _punkte(karte: Karte, h: int) -> String:
	var deck: Array[String] = []
	var texte: Array[String] = []
	var radien: Array[String] = []
	var kern: Vector2 = karte.bild().transform.nach_bild(karte.weltdaten().hafen_lage(h) as Vector2)
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene != Zeichenliste.EBENE_FRACHTPUNKTE or e.quelle != h:
			continue
		if e.form == Zeichenliste.FORM_KREIS:
			deck.append("%.2f%s" % [e.farbe.a, "u" if e.umriss else ""])
			var r: String = "%.0f" % e.punkte[0].distance_to(kern)
			if not radien.has(r):
				radien.append(r)
		elif e.form == Zeichenliste.FORM_TEXT:
			texte.append(e.text)
	return "punkte=%d deckkraft=%s zahl=%s radien=%s" % [deck.size(), str(deck), str(texte), str(radien)]
