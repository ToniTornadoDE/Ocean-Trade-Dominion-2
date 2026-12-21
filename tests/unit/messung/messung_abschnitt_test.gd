## Test-Messung Story 001: Abschnitt `messung` v1 und [MessungQuelle] (TR-messung-004, TR-messung-011; GDD
## `test-messung.md` Regeln 8 und 13, Formel `messung_groesse`, Edge Case „höhere Version“; ADR-0002 §8, §15;
## ADR-0005 §7).
extends GdUnitTestSuite

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
## Volle Kennung (32 Byte UTF-8) aus AC-13.
const KENNUNG_32: String = "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
## Wanduhr eines Besuchs (Beispiel der Formel `lwme_groesse`).
const T_BESUCH: int = 1_795_000_000


func _grenzen() -> MessungGrenzen:
	return MessungFixture.grenzen_start()


# Stand mit vollen Listen und vollem Kopf nach AC-13.
func _voller_stand(g: MessungGrenzen) -> MessungStand:
	var s: MessungStand = MessungStand.new()
	s.start_utc_s = T_BESUCH
	s.start_offset_min = -720
	s.person = 0xA1B2C3D4
	s.letzte_id = 0xFFFFFFFF
	for i: int in g.builds_max:
		s.builds.append(KENNUNG_32)
	for i: int in g.weltwechsel_max:
		s.weltwechsel.append(MessungStand.Weltwechsel.new(9_999_999_999, g.besuche_max, g.eingriffe_max))
	for i: int in g.besuche_max:
		s.besuch_anhaengen(MessungStand.BesuchsSatz.new(9_999_999_999, -720, g.builds_max - 1, 1000, 12))
	for i: int in g.eingriffe_max:
		s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(0xFFFFFFFF, 5, MessungStand.STATUS_NICHT_ERMITTELT,
				MessungStand.FEHLT, MessungStand.FEHLT, MessungStand.FEHLT, MessungStand.FEHLT, 1, g.builds_max - 1))
	s.besuche_verworfen = 2_147_483_647
	s.eingriffe_verworfen = 2_147_483_647
	s.builds_verworfen = 2_147_483_647
	s.weltwechsel_verworfen = 2_147_483_647
	return s


func _quelle_mit(s: MessungStand) -> MessungQuelle:
	var q: MessungQuelle = MessungQuelle.new(_grenzen())
	q.laden(s.kodieren())
	return q


# Gestarteter Kern in Live, Aufbau wie `logbuch_quelle_test`.
func _kern_bauen() -> Kern:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	aufbau.kern = Kern.new(aufbau.uhr, aufbau.scheibe, aufbau.speicher, aufbau.regeln, null, KernEinstellungen.new())
	aufbau.kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {aufbau.termine.schluessel(): aufbau.termine, aufbau.ki.schluessel(): aufbau.ki,
			SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		aufbau.kern.modul_registrieren(system)
	assert_bool(aufbau.kern.starten()).is_true()
	aufbau.kern.stand_uebernehmen(aufbau.uhr.jetzt_s())
	aufbau.kern.zeit_pruefen()
	return aufbau.kern


func _summe(kern: Kern) -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(kern.abschnitte_schreiben())
	assert_bool(e.ok).is_true()
	return e.als_text()


func _platz(messung_wert: Variant) -> PackedByteArray:
	var abschnitte: Dictionary = {"kern": StFixture.kern_abschnitt()}
	abschnitte["messung"] = PlatzFormat.Abschnitt.new(MessungQuelle.VERSION, messung_wert)
	var e: PlatzFormat.Ergebnis = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr())
	assert_bool(e.ok).is_true()
	return e.bytes


# --- Quelle ------------------------------------------------------------------------------------------------------

func test_quelle_meldet_schluessel_messung_und_version_1() -> void:
	var q: MessungQuelle = MessungQuelle.new(_grenzen())

	assert_str(String(q.schluessel())).is_equal("messung")
	assert_int(q.version()).is_equal(1)


func test_leerer_wert_laesst_sich_kodieren_und_enthaelt_keinen_satz() -> void:
	var q: MessungQuelle = MessungQuelle.new(_grenzen())

	var leer: Variant = q.leer()
	var s: MessungStand = MessungStand.dekodieren(leer as PackedByteArray)

	assert_bool(WertbaumKodierer.kodieren(leer).ok).is_true()
	assert_object(s).is_not_null()
	assert_int(s.besuche_anzahl()).is_equal(0)
	assert_int(s.eingriffe_anzahl()).is_equal(0)
	assert_bool(s.start_gesetzt()).is_false()


func test_rundreise_ueber_den_wertbaum_ergibt_denselben_block() -> void:
	# Arrange
	var g: MessungGrenzen = _grenzen()
	var q: MessungQuelle = _quelle_mit(_voller_stand(g))
	var neu: MessungQuelle = MessungQuelle.new(g)

	# Act
	var kodiert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(q.wert_lesen())
	var dekodiert: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(kodiert.bytes)
	neu.laden(dekodiert.wert)

	# Assert
	assert_bool(kodiert.ok).is_true()
	assert_array(neu.wert_lesen() as PackedByteArray).is_equal(q.wert_lesen() as PackedByteArray)
	var s: MessungStand = neu.stand()
	assert_int(s.besuch(0).hub_pm).is_equal(1000)
	assert_int(s.besuch(0).offset_min).is_equal(-720)
	assert_int(s.eingriff(0).eingriffs_id).is_equal(0xFFFFFFFF)
	assert_int(s.eingriff(0).sp).is_equal(MessungStand.FEHLT)
	assert_str(s.builds[0]).is_equal(KENNUNG_32)
	assert_int(s.weltwechsel[0].position_eingriffe).is_equal(g.eingriffe_max)


func test_vorzeichenbehaftete_werte_eines_eingriffs_bleiben_erhalten() -> void:
	var s: MessungStand = MessungStand.new()
	s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(123, 1, MessungStand.STATUS_BEWERTET, -2, 3, -1, 1, 1, 0))

	var neu: MessungStand = MessungStand.dekodieren(s.kodieren())

	var e: MessungStand.EingriffsSatz = neu.eingriff(0)
	assert_array([e.eingriffs_id, e.art, e.status, e.sp, e.se, e.vergleich, e.abstand, e.vollstaendig, e.build]) \
			.is_equal([123, 1, 0, -2, 3, -1, 1, 1, 0])


func test_wert_enthaelt_kein_bool_und_kein_float() -> void:
	var q: MessungQuelle = _quelle_mit(_voller_stand(_grenzen()))

	var wert: Variant = q.wert_lesen()

	assert_int(typeof(wert)).is_equal(TYPE_PACKED_BYTE_ARRAY)


func test_ungueltiger_wert_beim_laden_ergibt_den_leeren_wert() -> void:
	var q: MessungQuelle = _quelle_mit(_voller_stand(_grenzen()))

	q.laden(PackedByteArray([1, 2, 3]))

	assert_array(q.wert_lesen() as PackedByteArray).is_equal(q.leer() as PackedByteArray)


func test_neue_welt_wert_traegt_die_saetze_weiter_und_aendert_die_quelle_nicht() -> void:
	# Arrange
	var s: MessungStand = MessungStand.new()
	s.besuch_anhaengen(MessungStand.BesuchsSatz.new(T_BESUCH, 60, 0, 500, 3))
	s.start_utc_s = T_BESUCH
	var q: MessungQuelle = _quelle_mit(s)
	var vorher: PackedByteArray = q.wert_lesen() as PackedByteArray

	# Act
	var neu: Variant = q.neue_welt_wert()

	# Assert
	assert_int(MessungStand.dekodieren(neu as PackedByteArray).besuche_anzahl()).is_equal(1)
	assert_array(q.wert_lesen() as PackedByteArray).is_equal(vorher)


func test_wert_lesen_ist_eine_kopie() -> void:
	var q: MessungQuelle = _quelle_mit(_voller_stand(_grenzen()))
	var vorher: PackedByteArray = q.wert_lesen() as PackedByteArray

	var w: PackedByteArray = q.wert_lesen() as PackedByteArray
	w[0] = w[0] ^ 0xFF

	assert_array(q.wert_lesen() as PackedByteArray).is_equal(vorher)


# --- AC-9 --------------------------------------------------------------------------------------------------------

func test_ac9_plaetze_nur_mit_anderer_messung_haben_gleiche_zustandssumme_und_andere_datensumme() -> void:
	# Arrange: zwei Messungen, die sich in einem Besuchssatz unterscheiden
	var kern: Kern = _kern_bauen()
	var a: MessungStand = MessungStand.new()
	a.besuch_anhaengen(MessungStand.BesuchsSatz.new(T_BESUCH, 60, 0, 500, 3))
	var b: MessungStand = MessungStand.new()
	b.besuch_anhaengen(MessungStand.BesuchsSatz.new(T_BESUCH + 1, 60, 0, 500, 3))
	var spielstand_a: Spielstand = Spielstand.new()
	spielstand_a.eigenabschnitt_anmelden(_quelle_mit(a))
	var spielstand_b: Spielstand = Spielstand.new()
	spielstand_b.eigenabschnitt_anmelden(_quelle_mit(b))
	var summe_vorher: String = _summe(kern)

	# Act: beide Plätze aus dem gezogenen Abschnitt bauen
	var platz_a: PackedByteArray = _platz(spielstand_a.eigenabschnitte_ziehen()[MessungQuelle.SCHLUESSEL])
	var platz_b: PackedByteArray = _platz(spielstand_b.eigenabschnitte_ziehen()[MessungQuelle.SCHLUESSEL])

	# Assert: der Kern schreibt `messung` nie, seine Summe bleibt; die Datenprüfsummen der Plätze unterscheiden sich
	assert_str(_summe(kern)).is_equal(summe_vorher)
	for schreiber: AbschnittSchreiber in kern.abschnitte_schreiben():
		assert_str(String(schreiber.schluessel)).is_not_equal("messung")
	assert_int(DatenPruefsumme.fuer_platz(platz_a)).is_not_equal(DatenPruefsumme.fuer_platz(platz_b))


# --- AC-13 -------------------------------------------------------------------------------------------------------

func test_ac13_volle_messung_ist_hoechstens_14072_byte() -> void:
	# Arrange
	var g: MessungGrenzen = _grenzen()
	var q: MessungQuelle = _quelle_mit(_voller_stand(g))
	var grenze: int = MessungStand.groesse_max(g)

	# Act
	var wert: PackedByteArray = q.wert_lesen() as PackedByteArray

	# Assert: Formel `messung_groesse` mit den Startwerten der Klasse B; die genaue Zahl ist der Punkt
	assert_int(grenze).is_equal(14_072)
	assert_int(wert.size()).is_less_equal(grenze)
	assert_int(wert.size()).is_equal(14_072)


func test_ac13_kopf_ist_hoechstens_760_byte() -> void:
	assert_int(MessungStand.kopf_max(_grenzen())).is_equal(760)


# --- TR-messung-011 ----------------------------------------------------------------------------------------------

func _laden_ueber_pipeline(messung: PlatzFormat.Abschnitt) -> LadePipeline.Ergebnis:
	var adapter: FakeAdapter = FakeAdapter.new()
	var abschnitte: Dictionary = {"kern": StFixture.kern_abschnitt()}
	abschnitte["messung"] = messung
	var bytes: PackedByteArray = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr()).bytes
	adapter.schreiben(1001, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), bytes, 0)
	var pipeline: LadePipeline = LadePipeline.new(adapter, MessungFixture.StubPruefer.new())
	var quellen: Dictionary = {MessungQuelle.SCHLUESSEL: MessungQuelle.new(_grenzen())}
	var keine: Array[AbschnittMigration.Fachabschnitt] = []
	pipeline.abschnitte_setzen(keine, quellen)
	pipeline.starten()
	return pipeline.ergebnis()


func test_tr011_hoehere_version_ergibt_bitte_aktualisieren() -> void:
	var leer: Variant = MessungQuelle.new(_grenzen()).leer()

	var e: LadePipeline.Ergebnis = _laden_ueber_pipeline(PlatzFormat.Abschnitt.new(MessungQuelle.VERSION + 1, leer))

	assert_int(e.status).is_equal(LadePipeline.Status.BITTE_AKTUALISIEREN)


func test_tr011_gleiche_version_laedt_den_wert_unveraendert() -> void:
	var s: MessungStand = MessungStand.new()
	s.besuch_anhaengen(MessungStand.BesuchsSatz.new(T_BESUCH, 60, 0, 500, 3))
	var wert: PackedByteArray = s.kodieren()

	var e: LadePipeline.Ergebnis = _laden_ueber_pipeline(PlatzFormat.Abschnitt.new(MessungQuelle.VERSION, wert))

	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_array(e.migration.abschnitte[MessungQuelle.SCHLUESSEL] as PackedByteArray).is_equal(wert)


func test_tr011_version_0_scheitert_weil_es_keine_migration_davor_gibt() -> void:
	var leer: Variant = MessungQuelle.new(_grenzen()).leer()

	var e: LadePipeline.Ergebnis = _laden_ueber_pipeline(PlatzFormat.Abschnitt.new(0, leer))

	assert_int(e.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)
