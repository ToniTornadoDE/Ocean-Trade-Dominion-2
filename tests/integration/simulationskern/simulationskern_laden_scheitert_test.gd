## Prüft Story 032: Laden scheitert ganz (AC-46) und Klasse-B-Änderung (AC-48).
## Der Fake-Speicher kennt die Ergebnisse L4, L5 und L7 nicht; der Test meldet sie so über
## [signal SpeicherPort.geladen], wie der Spielstand es täte. Die Plätze sind vorher beschrieben,
## und ihre Bytes werden vor und nach dem Laden verglichen.
extends GdUnitTestSuite

var _aufbau: SzFabrik.SzAufbau
var _laden: Laden


func before_test() -> void:
	_aufbau = SzFabrik.sz_bauen()
	_laden = Laden.new(_aufbau.speicher)
	assert_bool(_aufbau.kern.starten()).is_true()
	_laden.platz_sichern({"x": [1]}, _kopf(100), 0)
	_laden.platz_sichern({"x": [2]}, _kopf(200), 0)


func _kopf(spielzeit: int) -> PlatzKopf:
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = spielzeit
	return kopf


func _ergebnis(code: StringName, grund: StringName) -> LadeErgebnis:
	var ergebnis: LadeErgebnis = LadeErgebnis.new()
	ergebnis.code = code
	ergebnis.grund = grund
	return ergebnis


func _summe(aufbau: SzFabrik.SzAufbau) -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(aufbau.kern.abschnitte_schreiben())
	assert_bool(e.ok).is_true()
	return e.als_text()


# Lädt mit der gemeldeten Antwort und prüft, was bei jedem Scheitern gelten muss.
func _scheitern_pruefen(code: StringName, grund: StringName) -> void:
	var a: PackedByteArray = _aufbau.speicher.platz_bytes(&"A")
	var b: PackedByteArray = _aufbau.speicher.platz_bytes(&"B")
	var summe: String = _summe(_aufbau)
	var schreibaufrufe: int = _aufbau.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)
	_laden.starten(_aufbau.regeln)
	_aufbau.speicher.geladen.emit(_ergebnis(code, grund))
	assert_bool(_laden.gescheitert()).is_true()
	assert_bool(_laden.bereit()).is_false()
	assert_str(String(_laden.grund())).is_equal(String(grund))
	assert_str(String(_aufbau.kern.zustand())).is_equal("laden")
	assert_bool(_aufbau.speicher.platz_bytes(&"A") == a).is_true()
	assert_bool(_aufbau.speicher.platz_bytes(&"B") == b).is_true()
	assert_int(_aufbau.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(schreibaufrufe)
	assert_int(_aufbau.speicher.aufrufe(FakeSpeicher.Aufruf.ANLEGEN)).is_equal(0)
	assert_str(_summe(_aufbau)).is_equal(summe)


func test_ac46_gegenprobe_gueltiger_platz_laedt() -> void:
	_laden.starten(_aufbau.regeln)
	assert_bool(_laden.bereit()).is_true()
	assert_bool(_laden.gescheitert()).is_false()


func test_ac46_neuere_schema_version_bleibt_in_laden() -> void:
	_scheitern_pruefen(&"L4", &"bitte_aktualisieren")


func test_ac46_scheiternder_systemschluessel_bleibt_in_laden() -> void:
	_scheitern_pruefen(&"L5", &"migration_gescheitert")


func test_ac46_entfallene_ereignisart_ohne_migration_bleibt_in_laden() -> void:
	_scheitern_pruefen(&"L5", &"ereignisart_entfallen")


func test_ac46_regeldaten_mit_phase_255_bleiben_in_laden() -> void:
	_scheitern_pruefen(&"L7", &"phase_255")


func test_ac46_beide_plaetze_ungueltig_bleibt_in_laden_ohne_zu_schreiben() -> void:
	_scheitern_pruefen(&"L6", &"beide_plaetze_ungueltig")
	assert_bool(_laden.ohne_platz()).is_true()
	assert_bool(_laden.neue_welt_erlaubt()).is_false()


func test_ac46_vor_dem_laden_ist_nichts_gescheitert() -> void:
	assert_bool(_laden.gescheitert()).is_false()
	assert_str(String(_laden.grund())).is_equal("")


func _stand_vorbereiten(aufbau: SzFabrik.SzAufbau) -> void:
	assert_bool(aufbau.kern.starten()).is_true()
	assert_bool(aufbau.kern.stand_uebernehmen(100)).is_true()
	aufbau.kern.zeit_pruefen()


func test_ac48_geaenderte_klasse_b_datei_aendert_nichts_am_stand() -> void:
	var gleich: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var geaendert: SzFabrik.SzAufbau = SzFabrik.sz_bauen(SzFabrik.REGELDATEN_R1, SzFabrik.VORGABEN_GEAENDERT)
	assert_bool(SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN) == SzFabrik.klasse_b_lesen(SzFabrik.VORGABEN_GEAENDERT)).is_false()
	_stand_vorbereiten(gleich)
	_stand_vorbereiten(geaendert)
	assert_str(_summe(geaendert)).is_equal(_summe(gleich))
	assert_int(geaendert.regeln.version()).is_equal(gleich.regeln.version())
	var laden: Laden = Laden.new(geaendert.speicher)
	laden.starten(geaendert.regeln)
	assert_str(_summe(geaendert)).is_equal(_summe(gleich))
	assert_int(geaendert.regeln.version()).is_equal(gleich.regeln.version())


func test_ac48_gegenprobe_geaenderte_klasse_a_aendert_regeldaten_version() -> void:
	var r1: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var r2: SzFabrik.SzAufbau = SzFabrik.sz_bauen(SzFabrik.REGELDATEN_R2)
	assert_int(r2.regeln.version()).is_not_equal(r1.regeln.version())
