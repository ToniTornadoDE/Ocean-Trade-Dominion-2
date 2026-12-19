## Prüft [EinstiegFortschritt] (einstieg/002, AC-1 und AC-2, GDD Einstieg AC-12): Schlüssel, Version, Werte,
## Laden, neue Welt, Prüfsummen und Export mit Import.
extends GdUnitTestSuite

const ErsetzenAufbauKlasse: GDScript = preload("res://tests/support/ersetzen_aufbau.gd")


func _platz(teil1: int, teil2: int) -> PackedByteArray:
	var abschnitte: Dictionary = StFixture.abschnitte_mit_kern()
	abschnitte["einstieg"] = PlatzFormat.Abschnitt.new(1, {"teil1_fertig": teil1, "teil2_fertig": teil2})
	return PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr()).bytes


func test_ac1_schluessel_version_und_vorgabe_false_false() -> void:
	var q: EinstiegFortschritt = EinstiegFortschritt.new()
	assert_str(String(q.schluessel())).is_equal("einstieg")
	assert_int(q.version()).is_equal(1)
	assert_bool(q.teil1_fertig()).is_false()
	assert_bool(q.teil2_fertig()).is_false()
	assert_dict(q.leer() as Dictionary).is_equal({"teil1_fertig": 0, "teil2_fertig": 0})


func test_ac1_wert_ist_wertbaum_ohne_bool() -> void:
	var q: EinstiegFortschritt = EinstiegFortschritt.new()
	q.teil1_setzen(true)
	var wert: Dictionary = q.wert_lesen() as Dictionary
	assert_dict(wert).is_equal({"teil1_fertig": 1, "teil2_fertig": 0})
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.tabelle(wert)
	assert_bool(s.kodieren().ok).is_true()


func test_ac1_neue_welt_liefert_werte_unveraendert_und_aendert_nichts() -> void:
	var q: EinstiegFortschritt = EinstiegFortschritt.new()
	q.teil1_setzen(true)
	q.teil2_setzen(true)
	assert_dict(q.neue_welt_wert() as Dictionary).is_equal({"teil1_fertig": 1, "teil2_fertig": 1})
	assert_bool(q.teil1_fertig()).is_true()


func test_ac1_laden_uebernimmt_und_fehlende_oder_falsche_eintraege_sind_false() -> void:
	var q: EinstiegFortschritt = EinstiegFortschritt.new()
	q.laden({"teil1_fertig": 1, "teil2_fertig": 1})
	assert_bool(q.teil1_fertig() and q.teil2_fertig()).is_true()
	q.laden({"teil1_fertig": 1})
	assert_bool(q.teil1_fertig()).is_true()
	assert_bool(q.teil2_fertig()).is_false()
	q.laden({"teil1_fertig": "ja"})
	assert_bool(q.teil1_fertig()).is_false()
	q.teil1_setzen(true)
	q.teil2_setzen(true)
	q.laden(null)
	assert_bool(q.teil1_fertig()).is_false()
	assert_bool(q.teil2_fertig()).is_false()


func test_ac1_migrieren_scheitert_mit_null() -> void:
	assert_object(EinstiegFortschritt.new().migrieren(1, {})).is_null()


func test_ac1_platz_ohne_abschnitt_laedt_mit_false_false_ueber_die_migration() -> void:
	var q: EinstiegFortschritt = EinstiegFortschritt.new()
	q.teil1_setzen(true)
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	var platz: PackedByteArray = PlatzFormat.bauen(kopf, StFixture.abschnitte_mit_kern(), StFixture.uhr()).bytes
	var gelesen: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(&"A", platz)
	var systeme: Array[AbschnittMigration.Fachabschnitt] = [ErsetzenAufbauKlasse.StubSystem.new(&"alpha", 2),
			ErsetzenAufbauKlasse.StubSystem.new(&"beta", 1)]
	var quellen: Dictionary = {&"einstieg": q, &"messung": ErsetzenAufbauKlasse.StubQuelle.new(&"messung"),
			&"logbuch": ErsetzenAufbauKlasse.StubQuelle.new(&"logbuch")}
	var m: AbschnittMigration.Ergebnis = AbschnittMigration.ausfuehren(gelesen, systeme, quellen)
	assert_int(m.status).is_equal(AbschnittMigration.Status.OK)
	q.laden(m.abschnitte[&"einstieg"])
	assert_bool(q.teil1_fertig()).is_false()
	assert_bool(q.teil2_fertig()).is_false()


# GDD AC-12: gleiche Prüfsumme des Simulationszustands, verschiedene Datenprüfsumme.
func test_ac2_zustandspruefsumme_gleich_datenpruefsumme_verschieden() -> void:
	assert_bool(Pruefsumme.ZAEHLENDE_ABSCHNITTE.has(&"einstieg")).is_false()
	var summen: Array[String] = []
	for wert: int in [0, 1]:
		var kern: AbschnittSchreiber = AbschnittSchreiber.new()
		KernAbschnitt.schreiben(kern, 0, Besitz.new(), EreignisWarteschlange.new())
		var einstieg: AbschnittSchreiber = AbschnittSchreiber.new()
		einstieg.schluessel = &"einstieg"
		einstieg.tabelle({"teil1_fertig": wert, "teil2_fertig": wert})
		var liste: Array[AbschnittSchreiber] = [einstieg, kern]
		var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(liste)
		assert_bool(e.ok).is_true()
		summen.append(e.als_text())
	assert_str(summen[0]).is_equal(summen[1])
	assert_int(DatenPruefsumme.fuer_platz(_platz(0, 0))).is_not_equal(DatenPruefsumme.fuer_platz(_platz(1, 1)))


func test_ac2_export_mit_true_true_bringt_beim_import_true_true() -> void:
	var lokal: SpielstandExport = SpielstandExport.new()
	lokal.platz_merken(&"A", _platz(1, 1), 0)
	var block: PackedByteArray = lokal.exportieren()
	var q: EinstiegFortschritt = EinstiegFortschritt.new()
	var systeme: Array[AbschnittMigration.Fachabschnitt] = [ErsetzenAufbauKlasse.StubSystem.new(&"alpha", 2),
			ErsetzenAufbauKlasse.StubSystem.new(&"beta", 1)]
	var quellen: Dictionary = {&"einstieg": q, &"messung": ErsetzenAufbauKlasse.StubQuelle.new(&"messung"),
			&"logbuch": ErsetzenAufbauKlasse.StubQuelle.new(&"logbuch")}
	var p: ImportPruefung = SpielstandExport.new().importieren_pruefen(block, systeme, quellen)
	assert_int(p.grund).is_equal(ImportPruefung.Grund.OK)
	q.laden(p.abschnitte[&"einstieg"])
	assert_bool(q.teil1_fertig() and q.teil2_fertig()).is_true()


# Roundtrip über einen echten Platz: kodieren, dekodieren, laden mit true, true (Ganzzahlen kommen als int zurück).
func test_ac2_roundtrip_ueber_echten_platz_mit_true_true() -> void:
	var sender: EinstiegFortschritt = EinstiegFortschritt.new()
	sender.teil1_setzen(true)
	sender.teil2_setzen(true)
	var abschnitte: Dictionary = StFixture.abschnitte_mit_kern()
	abschnitte["einstieg"] = PlatzFormat.Abschnitt.new(sender.version(), sender.wert_lesen())
	var platz: PackedByteArray = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr()).bytes
	var gelesen: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(&"A", platz)
	var empfaenger: EinstiegFortschritt = EinstiegFortschritt.new()
	var systeme: Array[AbschnittMigration.Fachabschnitt] = [ErsetzenAufbauKlasse.StubSystem.new(&"alpha", 2),
			ErsetzenAufbauKlasse.StubSystem.new(&"beta", 1)]
	var quellen: Dictionary = {&"einstieg": empfaenger, &"messung": ErsetzenAufbauKlasse.StubQuelle.new(&"messung"),
			&"logbuch": ErsetzenAufbauKlasse.StubQuelle.new(&"logbuch")}
	var m: AbschnittMigration.Ergebnis = AbschnittMigration.ausfuehren(gelesen, systeme, quellen)
	assert_int(m.status).is_equal(AbschnittMigration.Status.OK)
	empfaenger.laden(m.abschnitte[&"einstieg"])
	assert_bool(empfaenger.teil1_fertig()).is_true()
	assert_bool(empfaenger.teil2_fertig()).is_true()


# GDD AC-12: Eine neue Welt übernimmt die Werte (Spielstand zieht `neue_welt_wert()` mit der Version der Quelle).
func test_ac2_neue_welt_abschnitte_tragen_die_werte_und_die_version() -> void:
	var spielstand: Spielstand = Spielstand.new()
	var q: EinstiegFortschritt = EinstiegFortschritt.new()
	q.teil1_setzen(true)
	q.teil2_setzen(true)
	spielstand.eigenabschnitt_anmelden(q)
	var abschnitte: Dictionary = spielstand.neue_welt_abschnitte()
	var a: PlatzFormat.Abschnitt = abschnitte[&"einstieg"] as PlatzFormat.Abschnitt
	assert_int(a.version).is_equal(1)
	assert_dict(a.inhalt as Dictionary).is_equal({"teil1_fertig": 1, "teil2_fertig": 1})
