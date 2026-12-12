## Prüft die reine Logik von Fall B des Abbruchtests (Spielstand-Story 003, ADR-0002,
## Klausel "WebKit-Rollback-Test"): Startparameter, Bewertung nach dem Neustart,
## Protokollzeilen, Auswertung eines Laufs und das Gesamturteil beider Fälle. Das
## Wegwischen von Safari und die zweite Tab-Messung laufen nur am iPhone und sind
## hier nicht prüfbar (Nachweis: production/qa/evidence/spielstand-webkit-rollback-fall-b.md).
extends GdUnitTestSuite

const Block := preload("res://tests/web/rollback_block.gd")


func _alt() -> PackedByteArray:
	return Block.baue_block(256, 1)


func _neu() -> PackedByteArray:
	return Block.baue_block(512, 2)


func _zeile(nr: int, bestanden: bool, zaehlt: bool = true, lauf: String = "L1", ersatz: bool = false) -> Dictionary:
	return {"art": "fall_b", "lauf": lauf, "nr": nr, "bestanden": bestanden, "zaehlt": zaehlt, "ersatz": ersatz}


# --- Startparameter -------------------------------------------------------

func test_fall_b_parameter_standardmaessig_20_versuche_ohne_ersatz() -> void:
	# Act
	var p: Dictionary = Block.fall_parameter("?szene=rollback&fall=b")

	# Assert
	assert_str(p["fall"]).is_equal("b")
	assert_int(p["versuche"]).is_equal(Block.FALL_B_VERSUCHE_STANDARD)
	assert_int(Block.FALL_B_VERSUCHE_STANDARD).is_equal(20)
	assert_bool(p["ersatz"]).is_false()
	assert_bool(p["neu"]).is_false()
	assert_str(p["tab"]).is_equal("")
	assert_int(p["halten"]).is_equal(Block.HALTEN_STANDARD_MS)


func test_fall_b_parameter_liest_ersatz_neu_tab_und_halten() -> void:
	# Act
	var p: Dictionary = Block.fall_parameter("?fall=b&ersatz=neuladen&neu=1&versuche=3&halten=2500&tab=zwei")

	# Assert
	assert_bool(p["ersatz"]).is_true()
	assert_bool(p["neu"]).is_true()
	assert_int(p["versuche"]).is_equal(3)
	assert_int(p["halten"]).is_equal(2500)
	assert_str(p["tab"]).is_equal("zwei")


func test_fall_b_parameter_versuchszahl_vor_dem_fall_zaehlt_ebenso() -> void:
	assert_int(Block.fall_parameter("?versuche=7&fall=b")["versuche"]).is_equal(7)
	assert_int(Block.fall_parameter("?fall=b&versuche=0")["versuche"]).is_equal(Block.FALL_B_VERSUCHE_STANDARD)


func test_fall_b_parameter_halten_ungueltig_oder_zu_gross_wird_begrenzt() -> void:
	assert_int(Block.fall_parameter("?fall=b&halten=abc")["halten"]).is_equal(Block.HALTEN_STANDARD_MS)
	assert_int(Block.fall_parameter("?fall=b&halten=-5")["halten"]).is_equal(Block.HALTEN_STANDARD_MS)
	assert_int(Block.fall_parameter("?fall=b&halten=99999999")["halten"]).is_equal(Block.HALTEN_MAX_MS)


func test_fall_a_bleibt_bei_50_versuchen_trotz_fall_b() -> void:
	assert_int(Block.fall_parameter("?fall=a")["versuche"]).is_equal(50)


# --- Bewertung nach dem Neustart ---------------------------------------------

func test_alter_block_mit_waechter_1_nach_wegwischen_besteht_und_zaehlt() -> void:
	# Arrange
	var alt: PackedByteArray = _alt()

	# Act
	var e: Dictionary = Block.bewerte_fall_b(alt, _neu(), alt.duplicate(), 1.0, "offen")

	# Assert
	assert_bool(e["bestanden"]).is_true()
	assert_bool(e["zaehlt"]).is_true()
	assert_str(e["ergebnis"]).is_equal("alt")
	assert_str(e["befund"]).is_equal("")


func test_neuer_block_mit_waechter_2_besteht_und_zaehlt() -> void:
	var neu: PackedByteArray = _neu()

	var e: Dictionary = Block.bewerte_fall_b(_alt(), neu, neu.duplicate(), 2, "offen")

	assert_bool(e["bestanden"]).is_true()
	assert_bool(e["zaehlt"]).is_true()
	assert_str(e["ergebnis"]).is_equal("neu")


func test_durchgelaufenes_schreiben_besteht_aber_zaehlt_nicht() -> void:
	# Arrange: das Schreiben wurde in der Seite bestätigt, nichts wurde unterbrochen
	var neu: PackedByteArray = _neu()

	# Act
	var e: Dictionary = Block.bewerte_fall_b(_alt(), neu, neu.duplicate(), 2, "fertig")

	# Assert
	assert_bool(e["bestanden"]).is_true()
	assert_bool(e["zaehlt"]).is_false()


func test_mischblock_mit_gueltiger_pruefsumme_ist_befund() -> void:
	# Arrange: Kopf des alten, Nutzlast des neuen Blocks, Prüfsumme neu gerechnet
	var alt: PackedByteArray = _alt()
	var neu: PackedByteArray = Block.baue_block(256, 2)
	var misch: PackedByteArray = neu.duplicate()
	for i: int in range(Block.KOPF_BYTES, Block.KOPF_BYTES + 128):
		misch[i] = alt[i]
	misch.encode_s64(Block.PRUEFSUMME_OFFSET, 0)
	misch.encode_s64(Block.PRUEFSUMME_OFFSET, Block.daten_pruefsumme(misch))

	# Act
	var e: Dictionary = Block.bewerte_fall_b(alt, neu, misch, 1, "offen")

	# Assert
	assert_bool(e["bestanden"]).is_false()
	assert_str(e["ergebnis"]).is_equal("mischung")
	assert_bool(e["platz_a_gueltig"]).is_true()
	assert_str(e["befund"]).contains("Mischung")


func test_mischblock_ohne_gueltige_pruefsumme_ist_befund() -> void:
	var alt: PackedByteArray = _alt()
	var kaputt: PackedByteArray = _neu()
	for i: int in range(Block.KOPF_BYTES, Block.KOPF_BYTES + 64):
		kaputt[i] = alt[i]

	var e: Dictionary = Block.bewerte_fall_b(alt, _neu(), kaputt, 2, "offen")

	assert_bool(e["bestanden"]).is_false()
	assert_str(e["ergebnis"]).is_equal("mischung")
	assert_bool(e["platz_a_gueltig"]).is_false()


func test_leerer_platz_a_ist_befund() -> void:
	var e: Dictionary = Block.bewerte_fall_b(_alt(), _neu(), PackedByteArray(), 1, "offen")

	assert_bool(e["bestanden"]).is_false()
	assert_str(e["ergebnis"]).is_equal("leer")


func test_waechter_passt_nicht_zum_block_ist_befund() -> void:
	# Arrange: alter Block, aber Wächter 2 -- die Transaktion wurde nur halb zurückgerollt
	var alt: PackedByteArray = _alt()

	# Act
	var e: Dictionary = Block.bewerte_fall_b(alt, _neu(), alt.duplicate(), 2, "offen")

	# Assert
	assert_bool(e["bestanden"]).is_false()
	assert_str(e["befund"]).contains("Wächter")


func test_fehlender_waechter_ist_befund() -> void:
	var alt: PackedByteArray = _alt()

	var e: Dictionary = Block.bewerte_fall_b(alt, _neu(), alt.duplicate(), null, "offen")

	assert_bool(e["bestanden"]).is_false()


# --- Protokollzeilen ------------------------------------------------------

func test_versuchskennungen_von_fall_b_sind_je_art_verschieden_und_serverfest() -> void:
	var start: String = Block.versuchskennung_fall_b("17", 3, "start")
	var ergebnis: String = Block.versuchskennung_fall_b("17", 3, "ergebnis")

	assert_str(start).is_equal("fallb-17-03-start")
	assert_str(ergebnis).is_not_equal(start)
	var regex: RegEx = RegEx.create_from_string("^[A-Za-z0-9_-]{1,80}$")
	assert_object(regex.search(ergebnis)).is_not_null()


func test_ergebniszeile_fall_b_traegt_art_nummer_zaehler_ersatz_und_bewertung() -> void:
	# Arrange
	var alt: PackedByteArray = _alt()
	var e: Dictionary = Block.bewerte_fall_b(alt, _neu(), alt.duplicate(), 1, "offen")

	# Act
	var z: Dictionary = Block.protokollzeile_fall_b("17", 3, 9, 1234567, e, "UA", true)

	# Assert
	assert_str(z["art"]).is_equal("fall_b")
	assert_str(z["versuch"]).is_equal("fallb-17-03-ergebnis")
	assert_int(z["nr"]).is_equal(3)
	assert_int(z["zaehler"]).is_equal(9)
	assert_int(z["start_ms"]).is_equal(1234567)
	assert_bool(z["ersatz"]).is_true()
	assert_bool(z["bestanden"]).is_true()
	assert_bool(z["zaehlt"]).is_true()
	assert_str(z["ergebnis"]).is_equal("alt")


func test_startzeile_fall_b_haelt_den_startzeitpunkt_fest() -> void:
	var z: Dictionary = Block.protokollzeile_fall_b_start("17", 3, 9, 1234567, false, "UA")

	assert_str(z["art"]).is_equal("fall_b_start")
	assert_str(z["versuch"]).is_equal("fallb-17-03-start")
	assert_int(z["start_ms"]).is_equal(1234567)
	assert_bool(z["ersatz"]).is_false()


func test_tab_zwei_zeile_haelt_die_wartezeit_fest() -> void:
	var z: Dictionary = Block.protokollzeile_tab_zwei(1700000000, 4200, true, "UA")

	assert_str(z["art"]).is_equal("fall_b_tab2")
	assert_str(z["versuch"]).is_equal("fallb-tab2-1700000000")
	assert_int(z["dauer_ms"]).is_equal(4200)
	assert_bool(z["abgeschlossen"]).is_true()


# --- Auswertung eines Laufs --------------------------------------------------

func test_lauf_mit_20_zaehlenden_bestandenen_versuchen_besteht() -> void:
	var zeilen: Array = []
	for nr: int in range(1, 21):
		zeilen.append(_zeile(nr, true))

	var a: Dictionary = Block.werte_fall_b_aus(zeilen, "L1", 20, false)

	assert_str(a["urteil"]).is_equal("BESTANDEN")
	assert_int(a["gezaehlt"]).is_equal(20)


func test_nicht_unterbrochene_versuche_zaehlen_nicht_mit() -> void:
	var zeilen: Array = []
	for nr: int in range(1, 21):
		zeilen.append(_zeile(nr, true, nr != 5))

	var a: Dictionary = Block.werte_fall_b_aus(zeilen, "L1", 20, false)

	assert_str(a["urteil"]).is_equal("UNVOLLSTAENDIG")
	assert_int(a["gezaehlt"]).is_equal(19)
	assert_int(a["nicht_unterbrochen"]).is_equal(1)


func test_ein_befund_macht_den_lauf_zum_befund_auch_wenn_er_nicht_zaehlt() -> void:
	var zeilen: Array = [_zeile(1, true), _zeile(2, false, false)]

	var a: Dictionary = Block.werte_fall_b_aus(zeilen, "L1", 20, false)

	assert_str(a["urteil"]).is_equal("BEFUND")
	assert_int(a["befunde"]).is_equal(1)


func test_auswertung_zaehlt_doppelte_nummern_einmal_und_filtert_lauf_und_ersatz() -> void:
	var zeilen: Array = [_zeile(1, true), _zeile(1, true), _zeile(2, true, true, "ANDERER"), _zeile(3, true, true, "L1", true)]

	var echt: Dictionary = Block.werte_fall_b_aus(zeilen, "L1", 3, false)
	var ersatz: Dictionary = Block.werte_fall_b_aus(zeilen, "L1", 3, true)

	assert_int(echt["gezaehlt"]).is_equal(1)
	assert_int(ersatz["gezaehlt"]).is_equal(1)
	assert_str(echt["urteil"]).is_equal("UNVOLLSTAENDIG")


func test_auswertung_ignoriert_zeilen_anderer_art() -> void:
	var zeilen: Array = [{"art": "fall_a", "lauf": "L1", "nr": 1, "bestanden": false}, {"art": "fall_b_start", "lauf": "L1", "nr": 1}]

	var a: Dictionary = Block.werte_fall_b_aus(zeilen, "L1", 20, false)

	assert_int(a["befunde"]).is_equal(0)
	assert_int(a["gezaehlt"]).is_equal(0)


# --- Gesamturteil beider Fälle ---------------------------------------------

func test_gesamturteil_bestanden_nur_wenn_beide_faelle_bestanden() -> void:
	assert_str(Block.gesamturteil("BESTANDEN", "BESTANDEN")).is_equal("bestanden")


func test_gesamturteil_befund_wenn_ein_fall_befund_hat() -> void:
	assert_str(Block.gesamturteil("BESTANDEN", "BEFUND")).is_equal("Befund")
	assert_str(Block.gesamturteil("BEFUND", "UNVOLLSTAENDIG")).is_equal("Befund")


func test_gesamturteil_offen_wenn_ein_fall_unvollstaendig_oder_nicht_gemessen() -> void:
	assert_str(Block.gesamturteil("BESTANDEN", "UNVOLLSTAENDIG")).is_equal("offen")
	assert_str(Block.gesamturteil("", "BESTANDEN")).is_equal("offen")
