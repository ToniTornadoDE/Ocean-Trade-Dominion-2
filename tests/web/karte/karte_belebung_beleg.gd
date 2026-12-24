## Belege der belebten Karte im Web-Testbau (Stories 029 bis 033 und 038 bis 042): echte [Karte] auf der echten Weltkarte
## (Lagen, Bögen, Namensseiten und Küsten wie `karte_ruhebild_beleg.gd`) in 390 × 844, Safe Area 47/34, `leiste_h` 72. Eigene
## Linie Hamburg–Rotterdam–Dakar (10) und Rotterdam–New York (11), KI-Linien Santos–Buenos Aires (20) und Santos–Dakar (21),
## Engpass in New York, wartende Fracht in Hamburg und Rotterdam, drei Schiffe am Kai in Rotterdam. Erreichbar über
## `?szene=karte_zeichenliste&fall=<fall>` mit `r<story>_<name>` und beliebigen Zusätzen:
## [br]- `_nah`: Nahsicht um Rotterdam; `_reduziert`: reduzierte Bewegung; `_fokus`: Hafenauswahl Rotterdam.
## [br]- `_lupe<h>`: fünffach um den Hafen `h` (Control-Skalierung, die Zeichenliste bleibt gleich).
## [br]- `_phase<ms>`: Zier-Uhr steht fest auf dieser Phase; `_sheet`: offenes Sheet ab 560 dp; `_ohneschiffe`: keine Rümpfe;
##   `_rate`: misst nach dem Aufbau 4 s lang die gezeichneten Bilder (`Engine.get_frames_drawn`).
## [br]- `_ohnekontur`: Texte ohne Kontur; `_hell`: die ganze Karte 12 % aufgehellt (hellster Grund nach Regel 18, Story 038).
## Nach dem Bild meldet die Szene `KARTE_BELEG_BELEBUNG`. Nur Testgerüst.
extends RefCounted

const RUHE: GDScript = preload("res://tests/web/karte/karte_ruhebild_beleg.gd")
const SPIELER: int = 1
const KI: int = 2
const ROTTERDAM: int = 2
const LUPE: float = 5.0


## Baut die Karte in [param wurzel] und zeigt den Fall [param fall].
static func zeigen(wurzel: Control, fall: String) -> void:
	var teile: PackedStringArray = fall.split("_")
	var werte: KarteWerte = KarteFakes.werte()
	if teile.has("ohnekontur"):
		werte.text_kontur = 0.0
	var reduziert: bool = teile.has("reduziert")
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0})
	karte.einrichten(_port(not teile.has("ohneschiffe")), func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return reduziert, KarteSeams.new(), KarteHostPort.new(), werte)
	karte.leiste_h_setzen(72.0)
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(RUHE.REGELDATEN), "", "", "")
	var welt: WeltLeser = befund.regeln.welt
	var d: Darstellung = Darstellung.aus_text(FileAccess.get_file_as_string(RUHE.WELTKARTE), welt, "",
			FileAccess.get_file_as_string(RUHE.KUESTEN))
	karte.weltdaten_setzen(KarteWeltdaten.neu(welt.haefen(),
			func(h: int) -> Variant: return Vector2(d.lage(h)) if d.hat_lage(h) else null, d.boegen, d.namen_seite,
			func(h: int) -> String: return RUHE.NAMEN.get(h, ""), SPIELER, d.kuesten))
	karte.zeit_quelle_setzen(func() -> int: return 400)
	if teile.has("hell"):
		var hell: ColorRect = ColorRect.new()
		hell.color = Color(1.0, 1.0, 1.0, 0.12)
		hell.size = Vector2(390.0, 844.0)
		karte.zier_ueber_land().add_child(hell)
	await wurzel.get_tree().create_timer(0.8).timeout
	if teile.has("nah"):
		karte._tipp(karte.bild().transform.nach_bild(Vector2(d.lage(ROTTERDAM))))
		karte.nah()
		await wurzel.get_tree().create_timer(1.0).timeout
	if teile.has("fokus"):
		karte.hafenauswahl(ROTTERDAM)
		await wurzel.get_tree().create_timer(0.5).timeout
	# Wellen und Brandung brauchen nach der Platzwahl einige Bilder; erst danach zählt eine Messung.
	while karte.meer_zier().wellen_bahnen().is_empty():
		await wurzel.get_tree().create_timer(0.1).timeout
	if teile.has("sheet"):
		karte.sheet_oberkante(560.0)
	for t: String in teile:
		if t.begins_with("phase"):
			karte.zier_uhr().phase_ms = float(t.substr(5))
			karte.zier_uhr().fest = true
			await wurzel.get_tree().create_timer(0.3).timeout
		if t.begins_with("lupe"):
			var p: Vector2 = karte.bild().transform.nach_bild(Vector2(d.lage(int(t.substr(4)))))
			karte.pivot_offset = p
			karte.scale = Vector2.ONE * LUPE
			karte.position = karte.size * 0.5 - p
	if teile.has("rate"):
		await wurzel.get_tree().create_timer(1.0).timeout
		var bilder: int = Engine.get_frames_drawn()
		var karte_vorher: int = karte.zeichen_anforderungen()
		var zier_vorher: int = karte.zier_bilder()
		var beginn: int = Time.get_ticks_msec()
		await wurzel.get_tree().create_timer(4.0).timeout
		var dauer: float = float(Time.get_ticks_msec() - beginn) / 1000.0
		print("KARTE_BELEG_RATE fall=%s bilder_je_s=%.1f karte_je_s=%.1f zier_je_s=%.1f" % [fall,
				float(Engine.get_frames_drawn() - bilder) / dauer, float(karte.zeichen_anforderungen() - karte_vorher) / dauer,
				float(karte.zier_bilder() - zier_vorher) / dauer])
	var texte: int = 0
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		texte += int(e.form == Zeichenliste.FORM_TEXT)
	print("KARTE_BELEG_BELEBUNG fall=%s bildrate_milli=%d deckkraft=%.2f texte=%d wellen=%d zellen=%d zier=%s phase=%.0f" % [fall,
			karte.bildrate_milli(), karte.zier_deckkraft(), texte, karte.meer_zier().wellen_bahnen().size(),
			karte.meer_zier().brandung_felder().size(), karte.zier_stand(), karte.meer_zier().phase_ms()])


static func _port(mit_schiffen: bool) -> KarteFakes.FakePort:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, ROTTERDAM, 7])
	netz.linie_dazu(11, SPIELER, [ROTTERDAM, 3])
	netz.linie_dazu(20, KI, [5, 6])
	netz.linie_dazu(21, KI, [5, 7])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(5, SPIELER, ROTTERDAM, 7)
	schiffe.liste.back().linie = 10
	schiffe.fahrend_dazu(6, KI, 5, 7)
	schiffe.liste.back().linie = 21
	for q: int in [7, 8, 9]:
		schiffe.fahrend_dazu(q, SPIELER, ROTTERDAM, 3)
		schiffe.liste.back().linie = 11
		schiffe.liste.back().zustand = SchiffeLesesicht.ZUSTAND_AM_KAI
	if not mit_schiffen:
		schiffe.liste.clear()
	var engpass: KarteFakes.FakeEngpass = KarteFakes.FakeEngpass.new()
	engpass.je_besitzer = {SPIELER: [3]}
	var fracht: KarteFakes.FakeFracht = KarteFakes.FakeFracht.new()
	fracht.je_ziel = {1: {2: 240}, ROTTERDAM: {7: 900}}
	fracht.wege = {Vector2i(1, 2): true, Vector2i(2, 7): true}
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe, Karte.SICHT_ENGPASS: engpass,
			Karte.SICHT_FRACHT: fracht}
	return port
