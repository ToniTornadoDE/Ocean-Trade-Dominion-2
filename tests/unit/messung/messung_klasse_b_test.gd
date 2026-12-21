## Test-Messung Story 002: Klasse-B-Schalter und Zustand Aus (TR-messung-005; GDD `test-messung.md` Regel 2, Tuning
## Knobs, States and Transitions; ADR-0004 §1, §5). Liest die echten Klasse-B-Dateien als Text.
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const VORGABEN_PFAD: String = "res://assets/data/stellschrauben/vorgaben.json"
const AKTIV_PFAD: String = "res://assets/data/stellschrauben/stellschrauben.json"
## Startwerte der Tuning Knobs als Text (die Dateien schreiben Zahlen als Text; `messung_aktiv` als 0/1).
const SOLL: Dictionary = {"messung_aktiv": "1", "besuche_max": "512", "eingriffe_max": "512", "builds_max": "16",
		"weltwechsel_max": "16", "test_tage": "14"}
## Sichere Spannen der Tuning Knobs: [Feld, kleinster, größter].
const SPANNEN: Array = [["messung_aktiv", 0, 1], ["besuche_max", 128, 2048], ["eingriffe_max", 128, 2048],
		["builds_max", 4, 64], ["weltwechsel_max", 4, 64], ["test_tage", 2, 60]]


func _text(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _daten(pfad: String) -> Dictionary:
	return JSON.parse_string(_text(pfad)) as Dictionary


func _laden(aktiv_roh: String, vorgaben_roh: String = "") -> LadeBefund:
	if vorgaben_roh == "":
		vorgaben_roh = _text(VORGABEN_PFAD)
	return RegeldatenLader.new().laden(_text(REGELDATEN_PFAD), vorgaben_roh, aktiv_roh, "")


func _hat_eintrag(b: LadeBefund, feld: String) -> bool:
	for v: Verstoss in b.protokoll:
		if String(v.feld) == feld:
			return true
	return false


# --- Regel 2 / TR-messung-005 ------------------------------------------------------------------------------------

func test_echte_dateien_tragen_die_startwerte() -> void:
	for pfad: String in [VORGABEN_PFAD, AKTIV_PFAD]:
		var d: Dictionary = _daten(pfad)
		for feld: String in SOLL:
			assert_str(str(d.get(feld, ""))).override_failure_message("%s %s" % [pfad, feld]) \
					.is_equal(SOLL[feld] as String)


func test_lader_liefert_die_einstellungen_der_messung() -> void:
	var b: LadeBefund = _laden(_text(AKTIV_PFAD))

	assert_bool(b.ist_gueltig()).is_true()
	assert_array(b.protokoll).is_empty()
	var m: MessungEinstellungen = b.messung_einstellungen
	assert_bool(m.aktiv).is_true()
	assert_int(m.test_tage).is_equal(14)
	var g: MessungGrenzen = m.grenzen()
	assert_array([g.besuche_max, g.eingriffe_max, g.builds_max, g.weltwechsel_max]).is_equal([512, 512, 16, 16])


func test_messung_aktiv_0_schaltet_die_messung_aus() -> void:
	var d: Dictionary = _daten(AKTIV_PFAD)
	d["messung_aktiv"] = "0"

	var b: LadeBefund = _laden(JSON.stringify(d))

	assert_array(b.protokoll).is_empty()
	assert_bool(b.messung_einstellungen.aktiv).is_false()


func test_grenzen_der_spannen_werden_angenommen() -> void:
	for s: Array in SPANNEN:
		for wert: int in [s[1], s[2]]:
			var d: Dictionary = _daten(AKTIV_PFAD)
			d[s[0]] = str(wert)

			var b: LadeBefund = _laden(JSON.stringify(d))

			assert_array(b.protokoll).override_failure_message("%s=%d" % [s[0], wert]).is_empty()


func test_wert_ausserhalb_der_spanne_in_der_aktiven_datei_lehnt_nur_die_gruppe_ab() -> void:
	for s: Array in SPANNEN:
		for wert: int in [s[1] - 1, s[2] + 1]:
			# Arrange: andere Gruppe geändert, damit sichtbar ist, dass sie aktiv bleibt
			var d: Dictionary = _daten(AKTIV_PFAD)
			d[s[0]] = str(wert)
			d["nachweis_fenster_max"] = "60"
			d["builds_max" if s[0] != "builds_max" else "besuche_max"] = "8" if s[0] != "builds_max" else "256"

			# Act
			var b: LadeBefund = _laden(JSON.stringify(d))

			# Assert: Vorgaben für die ganze Gruppe Messung, Nachweis bleibt aktiv
			var name: String = "%s=%d" % [s[0], wert]
			assert_bool(b.ist_gueltig()).override_failure_message(name).is_true()
			assert_bool(_hat_eintrag(b, s[0])).override_failure_message(name).is_true()
			var g: MessungGrenzen = b.messung_einstellungen.grenzen()
			assert_array([g.besuche_max, g.builds_max]).override_failure_message(name).is_equal([512, 16])
			assert_int(b.nachweis_stellschrauben.fenster_max()).override_failure_message(name).is_equal(60)


func test_fehlendes_feld_in_der_aktiven_datei_lehnt_nur_die_gruppe_ab() -> void:
	var d: Dictionary = _daten(AKTIV_PFAD)
	d.erase("test_tage")

	var b: LadeBefund = _laden(JSON.stringify(d))

	assert_bool(b.ist_gueltig()).is_true()
	assert_bool(_hat_eintrag(b, "test_tage")).is_true()
	assert_int(b.messung_einstellungen.test_tage).is_equal(14)


func test_wert_ausserhalb_der_spanne_in_den_vorgaben_ist_ein_verstoss_der_stufe_4() -> void:
	var v: Dictionary = _daten(VORGABEN_PFAD)
	v["besuche_max"] = "4096"

	var b: LadeBefund = _laden(_text(AKTIV_PFAD), JSON.stringify(v))

	assert_bool(b.ist_gueltig()).is_false()
	assert_int(b.verstoss_a.stufe).is_equal(4)
	assert_str(String(b.verstoss_a.feld)).is_equal("besuche_max")


func test_werte_stehen_nicht_in_den_regeldaten() -> void:
	var text: String = _text(REGELDATEN_PFAD)
	for feld: String in SOLL:
		assert_bool(text.contains("\"%s\"" % feld)).override_failure_message(feld).is_false()


func test_umschalten_aendert_die_regeldaten_version_nicht() -> void:
	var d: Dictionary = _daten(AKTIV_PFAD)
	d["messung_aktiv"] = "0"

	var a: LadeBefund = _laden(_text(AKTIV_PFAD))
	var b: LadeBefund = _laden(JSON.stringify(d))

	assert_int(b.regeln.version()).is_equal(a.regeln.version())


func test_grenzen_der_testhilfe_gleichen_den_startwerten_der_dateien() -> void:
	var g: MessungGrenzen = _laden(_text(AKTIV_PFAD)).messung_einstellungen.grenzen()

	var f: MessungGrenzen = MessungFixture.grenzen_start()

	assert_array([f.besuche_max, f.eingriffe_max, f.builds_max, f.weltwechsel_max]) \
			.is_equal([g.besuche_max, g.eingriffe_max, g.builds_max, g.weltwechsel_max])


# --- AC-3 --------------------------------------------------------------------------------------------------------

func test_ac3_aus_mit_vorhandenem_abschnitt_bleibt_nach_3_besuchen_und_bereit_bytegleich() -> void:
	# Arrange: vorhandener Abschnitt mit einem Satz, geladen in eine Quelle mit `messung_aktiv` = false
	var alt: MessungStand = MessungStand.new()
	alt.start_utc_s = 1_795_000_000
	alt.besuch_anhaengen(MessungStand.BesuchsSatz.new(1_795_000_000, 60, 0, 500, 3))
	alt.builds.append("0.3.1")
	var einstellungen: MessungEinstellungen = _laden(_aus_text()).messung_einstellungen
	assert_bool(einstellungen.aktiv).is_false()
	var q: MessungQuelle = MessungQuelle.new(einstellungen.grenzen(), einstellungen.aktiv)
	q.laden(alt.kodieren())
	var vorher: PackedByteArray = q.wert_lesen() as PackedByteArray
	var besuche: MessungBesuche = MessungBesuche.new(q, Callable(), func() -> int: return 1)
	var pg: PgDouble = PgDouble.new()
	var eingriffe: MessungEingriffe = MessungEingriffe.new(q, func() -> String: return "0.4.0", pg.vollstaendig)
	var nw: NwDouble = NwDouble.new()
	NwDouble.bewertet(nw.fenster(36_000), 1, &"takt_setzen", 1, 1, 0, 0)

	# Act
	for i: int in 3:
		besuche.besuch_beginnen(1_795_100_000 + i * 86_400, 60, "0.4.0", 500, 3)
	eingriffe.lesesicht_pruefen(nw.sicht())

	# Assert
	assert_array(q.wert_lesen() as PackedByteArray).is_equal(vorher)
	assert_array(q.neue_welt_wert() as PackedByteArray).is_equal(vorher)


func _aus_text() -> String:
	var d: Dictionary = _daten(AKTIV_PFAD)
	d["messung_aktiv"] = "0"
	return JSON.stringify(d)
