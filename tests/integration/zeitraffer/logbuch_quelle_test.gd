## Zeitraffer-Story 007: Spielstand-Abschnitt `logbuch` als [EigenabschnittQuelle] (TR-zeitraffer-007; GDD
## `zeitraffer-rueckkehr-logbuch.md` Regeln 18 und 18a, F7; ADR-0002 §15, §16 Schritt 4).
## L-1 Rundreise, Größe und Prüfsumme; L-2 Gründung einer neuen Welt gegen Spielstand, Gründung und FakeAdapter.
## L-3 (Host-Anmeldung) folgt mit der Änderung in `src/host/host.gd`.
extends GdUnitTestSuite

## Zeilenzahl aus L-1 (F7 Startwert `logbuch_zeilen_max`; hier ist die genaue Zahl der Punkt).
const ZEILEN_L1: int = 128
const FRIST_MS: int = 5000
const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
## Erste Weltzeit der Testzeilen (Unix-Sekunden, wie die Fake-Uhr des Spielstands).
const T_ERSTE_ZEILE: int = StFixture.UHR_SEKUNDE
const GESEHEN_BIS: int = StFixture.UHR_SEKUNDE + 7200
const NEU_AB: int = StFixture.UHR_SEKUNDE + 3600
const KASSE_GESEHEN: int = -1_250_000
const KASSE_NEU_AB: int = 0


# Quelle mit [param anzahl] Zeilen, gesetzter Besuchsgrenze, „verworfen“ an; Kassenstände negativ und 0.
func _gefuellte_quelle(anzahl: int) -> LogbuchQuelle:
	var q: LogbuchQuelle = LogbuchQuelle.new()
	var liste: Array[LogbuchQuelle.Zeile] = []
	for i: int in anzahl:
		liste.append(LogbuchQuelle.Zeile.new(T_ERSTE_ZEILE + i * 60, i % 3, i, -i * 1_000_003))
	assert_bool(q.zeilen_setzen(liste)).is_true()
	q.zeiten_setzen(GESEHEN_BIS, NEU_AB)
	q.kasse_gesehen_setzen(KASSE_GESEHEN)
	q.kasse_neu_ab_setzen(KASSE_NEU_AB)
	q.verworfen_setzen(true)
	return q


func _zeilen_als_liste(q: LogbuchQuelle) -> Array:
	var aus: Array = []
	for z: LogbuchQuelle.Zeile in q.zeilen():
		aus.append([z.zeit, z.art, z.a, z.b])
	return aus


func _ist_leer(q: LogbuchQuelle) -> void:
	assert_int(q.zeilen_anzahl()).is_equal(0)
	assert_bool(q.zeiten_fehlen()).is_true()
	assert_bool(q.kasse_gesehen_fehlt()).is_true()
	assert_bool(q.kasse_neu_ab_fehlt()).is_true()
	assert_bool(q.verworfen()).is_false()


# Gestarteter Kern in Live, Aufbau wie `spielstand_abschnitt_kern_test`.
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


# --- L-1 ---------------------------------------------------------------------------------------------------------

func test_l1_rundreise_mit_128_zeilen_ergibt_gleiche_zeilen_grenzen_und_kennzeichen() -> void:
	# Arrange
	var alt: LogbuchQuelle = _gefuellte_quelle(ZEILEN_L1)
	var neu: LogbuchQuelle = LogbuchQuelle.new()

	# Act: über den Spielstand gezogen (tiefe Kopie), durch den Wertbaum kodiert und dekodiert, dann geladen
	var spielstand: Spielstand = Spielstand.new()
	spielstand.eigenabschnitt_anmelden(alt)
	var gezogen: Variant = spielstand.eigenabschnitte_ziehen()[LogbuchQuelle.SCHLUESSEL]
	var kodiert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(gezogen)
	assert_bool(kodiert.ok).is_true()
	var dekodiert: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(kodiert.bytes)
	assert_bool(dekodiert.ok).is_true()
	neu.laden(dekodiert.wert)

	# Assert
	assert_int(neu.zeilen_anzahl()).is_equal(ZEILEN_L1)
	assert_array(_zeilen_als_liste(neu)).is_equal(_zeilen_als_liste(alt))
	assert_bool(neu.zeiten_fehlen()).is_false()
	assert_int(neu.gesehen_bis_s()).is_equal(GESEHEN_BIS)
	assert_int(neu.neu_ab_s()).is_equal(NEU_AB)
	assert_bool(neu.kasse_gesehen_fehlt()).is_false()
	assert_int(neu.kasse_gesehen()).is_equal(KASSE_GESEHEN)
	assert_bool(neu.kasse_neu_ab_fehlt()).is_false()
	assert_int(neu.kasse_neu_ab()).is_equal(KASSE_NEU_AB)
	assert_bool(neu.verworfen()).is_true()
	assert_array(neu.wert_lesen() as PackedByteArray).is_equal(alt.wert_lesen() as PackedByteArray)


func test_l1_fehlende_kassenstaende_bleiben_nach_der_rundreise_fehlend() -> void:
	# Arrange: Zeiten gesetzt, Kassenstände fehlen, nicht verworfen
	var alt: LogbuchQuelle = LogbuchQuelle.new()
	alt.zeiten_setzen(GESEHEN_BIS, NEU_AB)
	var neu: LogbuchQuelle = LogbuchQuelle.new()

	# Act
	neu.laden(alt.wert_lesen())

	# Assert
	assert_bool(neu.zeiten_fehlen()).is_false()
	assert_bool(neu.kasse_gesehen_fehlt()).is_true()
	assert_bool(neu.kasse_neu_ab_fehlt()).is_true()
	assert_bool(neu.verworfen()).is_false()


func test_l1_wert_mit_128_zeilen_ist_hoechstens_2048_plus_32_byte_plus_kennzeichen() -> void:
	# Arrange
	var q: LogbuchQuelle = _gefuellte_quelle(ZEILEN_L1)

	# Act
	var wert: PackedByteArray = q.wert_lesen() as PackedByteArray

	# Assert: 128 · 16 + 32 + 1 (die genaue Zahl ist der Punkt)
	assert_int(wert.size()).is_less_equal(128 * 16 + 32 + LogbuchQuelle.KENNZEICHEN_BYTES)
	assert_int(wert.size()).is_equal(2081)


func test_l1_abschnitt_aendert_die_pruefsumme_des_simulationszustands_nicht() -> void:
	# Arrange: zwei gleiche Kerne; neben dem einen ein Spielstand mit gefüllter Logbuch-Quelle
	var ohne: Kern = _kern_bauen()
	var mit: Kern = _kern_bauen()
	var spielstand: Spielstand = Spielstand.new()
	var q: LogbuchQuelle = _gefuellte_quelle(ZEILEN_L1)
	spielstand.eigenabschnitt_anmelden(q)

	# Act: Abschnitt ziehen und in eine neue Quelle laden (Sichern und Laden des Eigenabschnitts)
	var werte: Dictionary = spielstand.eigenabschnitte_ziehen()
	LogbuchQuelle.new().laden(werte[LogbuchQuelle.SCHLUESSEL])

	# Assert
	assert_str(_summe(mit)).is_equal(_summe(ohne))
	for schreiber: AbschnittSchreiber in mit.abschnitte_schreiben():
		assert_str(String(schreiber.schluessel)).is_not_equal(String(LogbuchQuelle.SCHLUESSEL))


func test_l1_ungueltiger_wert_beim_laden_ersetzt_den_speicher_durch_leer() -> void:
	# Arrange
	var q: LogbuchQuelle = _gefuellte_quelle(4)

	# Act: Zeilenteil kein Vielfaches von 16
	q.laden(PackedByteArray([0, 1, 2]))

	# Assert
	_ist_leer(q)


func test_l1_fehlender_abschnitt_laedt_leer_mit_zeiten_als_t0_und_fehlenden_kassen() -> void:
	# Arrange: ein Platz ohne `logbuch` liefert über die Migration `leer()`
	var q: LogbuchQuelle = _gefuellte_quelle(4)

	# Act
	q.laden(q.leer())

	# Assert
	_ist_leer(q)


# --- L-2 ---------------------------------------------------------------------------------------------------------

func _kopf() -> PlatzKopf:
	var k: PlatzKopf = PlatzKopf.new()
	k.schema_version = 2
	k.regeldaten_version = 1
	k.spielzeit_s = 0
	return k


func _abschnitte() -> Dictionary:
	return {"identitaet": PlatzFormat.Abschnitt.new(1, {"name": "Reederei"})}


func test_l2_neue_welt_wert_ist_leer_und_aendert_die_quelle_nicht() -> void:
	# Arrange
	var q: LogbuchQuelle = _gefuellte_quelle(10)
	var vorher: PackedByteArray = q.wert_lesen() as PackedByteArray

	# Act
	var neu: Variant = q.neue_welt_wert()

	# Assert
	assert_array(neu as PackedByteArray).is_equal(q.leer() as PackedByteArray)
	assert_array(q.wert_lesen() as PackedByteArray).is_equal(vorher)
	assert_int(q.zeilen_anzahl()).is_equal(10)


func test_l2_gruendung_laedt_den_leeren_wert_vor_welt_angelegt_und_kein_platz_haelt_alte_zeilen() -> void:
	# Arrange: Quelle mit Zeilen der alten Welt, beim Spielstand angemeldet
	var q: LogbuchQuelle = _gefuellte_quelle(10)
	var spielstand: Spielstand = Spielstand.new()
	spielstand.eigenabschnitt_anmelden(q)
	var adapter: FakeAdapter = FakeAdapter.new()
	var gruendung: SpielstandGruendung = SpielstandGruendung.new(spielstand, adapter, StFixture.uhr(), FRIST_MS,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG, false)
	var beim_signal: Array = []
	gruendung.welt_angelegt.connect(func(_id: int, ergebnis: StringName) -> void:
		beim_signal.append([ergebnis, q.wert_lesen()]))
	var erwartet: Dictionary = _abschnitte()
	erwartet[String(LogbuchQuelle.SCHLUESSEL)] = PlatzFormat.Abschnitt.new(LogbuchQuelle.VERSION, q.leer())

	# Act
	gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert: beim Signal ist die Quelle schon leer
	assert_int(beim_signal.size()).is_equal(1)
	assert_str(String(beim_signal[0][0])).is_equal("ok")
	assert_array(beim_signal[0][1] as PackedByteArray).is_equal(q.leer() as PackedByteArray)
	_ist_leer(q)
	# Beide Plätze tragen den leeren Abschnitt (byte-gleich zum Bau mit dem erwarteten Inhalt)
	var k: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	k.schema_version = 2
	k.regeldaten_version = 1
	k.generation = 1
	k.journal_basis = 1
	k.sicherungsnummer = 1
	assert_array(adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer())) \
			.is_equal(PlatzFormat.bauen(k, erwartet, StFixture.uhr()).bytes)
	k.sicherungsnummer = 2
	assert_array(adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer())) \
			.is_equal(PlatzFormat.bauen(k, erwartet, StFixture.uhr()).bytes)
	# Jeder spätere Platz zieht den leeren Wert
	assert_array(spielstand.eigenabschnitte_ziehen()[LogbuchQuelle.SCHLUESSEL] as PackedByteArray) \
			.is_equal(q.leer() as PackedByteArray)
