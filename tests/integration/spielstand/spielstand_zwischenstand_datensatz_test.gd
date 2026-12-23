## Story spielstand/049: Zwischenstand-Datensätze und Versuchsmarke am [SpeicherPort] (ADR-0015 Lücke 4a, Regeln 1, 3, 4;
## ADR-0002 §4, §7, §9, §10). Echter [Spielstand] mit [SpeicherBruecke] und [FakeAdapter] (eigener Wächter), dazu der
## [FakeSpeicher] für Kern-Tests.
extends GdUnitTestSuite

const T_Z: int = 7200
const SCHLUESSEL: String = "wirtschaft"

var _sz: SzFabrik.SzAufbau
var _adapter: FakeAdapter
var _spielstand: Spielstand
var _bruecke: SpeicherBruecke
var _ergebnisse: Dictionary = {}
var _id: int = 3000


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_ergebnisse = {}
	_id = 3000
	_adapter.beanspruchen(1, false)
	_spielstand.platz_schreiber_bauen(_adapter, _sz.uhr, 5000, 1, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	_bruecke = SpeicherBruecke.new(_spielstand, null, Callable(), 1)
	_bruecke.geschrieben.connect(func(id: int, ergebnis: StringName) -> void: _ergebnisse[id] = ergebnis)


func _marken(saetze: Array) -> Array[PackedInt64Array]:
	var aus: Array[PackedInt64Array] = []
	for satz: Array in saetze:
		aus.append(PackedInt64Array(satz))
	return aus


func _marke_bytes() -> PackedByteArray:
	return _adapter.wert_lesen(AdapterFormat.STORE_KLEIN, ZwischenstandSchreiber.SCHLUESSEL_MARKE.to_utf8_buffer())


# Legt [param bytes] roh als Versuchsmarke ab, wie eine andere Fassung des Spiels sie hinterlassen hat, und lädt.
func _marken_nach_laden(bytes: PackedByteArray) -> Array[PackedInt64Array]:
	_platz_ablegen()
	_id += 1
	_adapter.schreiben(_id, AdapterFormat.STORE_KLEIN, ZwischenstandSchreiber.SCHLUESSEL_MARKE.to_utf8_buffer(), bytes, 1)
	var ergebnis: LadePipeline.Ergebnis = _laden()
	assert_int(ergebnis.status).is_equal(LadePipeline.Status.GEWAEHLT)
	return _spielstand.lade_stand_bauen(ergebnis).kontroll_versuche


func _abschnitte() -> Dictionary:
	return {SCHLUESSEL: [1, 2, 3, "text", [4, 5]]}


func _kopf() -> PlatzKopf:
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = 99
	kopf.schema_version = 1
	kopf.regeldaten_version = _sz.regeln.version()
	return kopf


# Treibt das Kodieren mit Budget 0 (eine Einheit je Aufruf); liefert die Zahl der Aufrufe bis zum Ende.
func _kodieren_fertig() -> int:
	var aufrufe: int = 0
	while _bruecke.kodieren_offen() and aufrufe < 100000:
		aufrufe += 1
		_bruecke.kodieren_scheibe(_sz.scheibe, 0)
	return aufrufe


func _schluessel(t_z: int) -> PackedByteArray:
	return ZwischenstandSchreiber.schluessel_fuer(t_z).to_utf8_buffer()


func _datensatz_ablegen(t_z: int, bytes: PackedByteArray) -> void:
	_id += 1
	_adapter.schreiben(_id, AdapterFormat.STORE_PLAETZE, _schluessel(t_z), bytes, 1)


func _platz_ablegen() -> void:
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = _sz.regeln.version()
	kopf.generation = 1
	kopf.sicherungsnummer = 1
	var bytes: PackedByteArray = PlatzFormat.bauen(kopf, {}, _sz.uhr).bytes
	_id += 1
	_adapter.schreiben(_id, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), bytes, 1)


func _laden() -> LadePipeline.Ergebnis:
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, RegeldatenPruefer.new())
	var liste: Array[AbschnittMigration.Fachabschnitt] = []
	pipeline.abschnitte_setzen(liste, {})
	pipeline.starten()
	return pipeline.ergebnis()


func test_ac2_schreiben_legt_datensatz_im_platzformat_in_scheiben_an() -> void:
	var id: int = _bruecke.zwischenstand_schreiben_in_scheiben(T_Z, _abschnitte(), _kopf(), 2000)
	assert_int(id).is_greater(0)
	assert_bool(_ergebnisse.has(id)).is_false()
	var aufrufe: int = _kodieren_fertig()
	assert_int(aufrufe).is_greater(1)
	assert_that(_ergebnisse.get(id)).is_equal(&"ok")
	var bytes: PackedByteArray = _adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, _schluessel(T_Z))
	var gelesen: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(&"zwischenstand", bytes)
	assert_object(gelesen).is_not_null()
	assert_int(gelesen.spielzeit).is_equal(99)
	assert_int(gelesen.generation).is_equal(1)
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer())).is_false()
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer())).is_false()


# `c_max_us` 0 heißt „in einem Zug“ (Kern ohne Wert oder versteckter Tab), wie beim Platz: Der Datensatz geht im Aufruf an
# den Speicher und wartet nicht auf Bilder (Story spielstand/052).
func test_ohne_scheibengrenze_steht_der_datensatz_sofort_im_speicher() -> void:
	var id: int = _bruecke.zwischenstand_schreiben_in_scheiben(T_Z, _abschnitte(), _kopf(), 0)
	assert_bool(_bruecke.kodieren_offen()).is_false()
	assert_that(_ergebnisse.get(id)).is_equal(&"ok")
	var in_einem_zug: PackedByteArray = _adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, _schluessel(T_Z))
	_bruecke.zwischenstand_schreiben_in_scheiben(T_Z + 600, _abschnitte(), _kopf(), 2000)
	_kodieren_fertig()
	assert_array(in_einem_zug).is_not_empty()
	assert_array(_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, _schluessel(T_Z + 600))).is_equal(in_einem_zug)


# Ein wartendes Schreiben desselben Fensters darf den neueren Datensatz nicht überschreiben.
func test_schreiben_in_einem_zug_ersetzt_ein_wartendes_schreiben() -> void:
	var alt: int = _bruecke.zwischenstand_schreiben_in_scheiben(T_Z, {SCHLUESSEL: [9]}, _kopf(), 2000)
	var neu: int = _bruecke.zwischenstand_schreiben_in_scheiben(T_Z, _abschnitte(), _kopf(), 0)
	assert_that(_ergebnisse.get(alt)).is_equal(&"gescheitert")
	assert_that(_ergebnisse.get(neu)).is_equal(&"ok")
	assert_bool(_bruecke.kodieren_offen()).is_false()


# Beim Verstecken schreibt der Kern den Platz in einem Zug. Der Platz nennt den Zwischenstand; dessen Datensatz liegt
# deshalb vorher im Speicher, auch wenn sein Kodieren noch lief.
func test_platz_in_einem_zug_schliesst_wartende_datensaetze_vorher_ab() -> void:
	var id: int = _bruecke.zwischenstand_schreiben_in_scheiben(T_Z, _abschnitte(), _kopf(), 2000)
	var zweiter: int = _bruecke.zwischenstand_schreiben_in_scheiben(T_Z + 600, _abschnitte(), _kopf(), 2000)
	_bruecke.kodieren_scheibe(_sz.scheibe, 0)
	assert_bool(_bruecke.kodieren_offen()).is_true()
	var platz: int = _bruecke.platz_schreiben(_abschnitte(), _kopf())
	assert_int(platz).is_greater(0)
	assert_bool(_bruecke.kodieren_offen()).is_false()
	assert_that(_ergebnisse.get(id)).is_equal(&"ok")
	assert_that(_ergebnisse.get(zweiter)).is_equal(&"ok")
	var folge: Array[int] = []
	for eintrag: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		if eintrag.store == AdapterFormat.STORE_PLAETZE and eintrag.art == FakeAdapter.ART_SCHREIBEN:
			folge.append(eintrag.auftrag_id)
	assert_array(folge).is_equal([id, zweiter, platz])


func test_ac2_platz_a_und_b_bleiben_unveraendert() -> void:
	_platz_ablegen()
	var vorher: PackedByteArray = _adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer())
	_bruecke.zwischenstand_schreiben_in_scheiben(T_Z, _abschnitte(), _kopf(), 2000)
	_kodieren_fertig()
	assert_array(_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer())).is_equal(vorher)
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer())).is_false()


func test_ac3_fremder_waechter_scheitert_ohne_datensatz() -> void:
	_adapter.beanspruchen(900, false) # ein anderer Tab beansprucht Generation 2
	var id: int = _bruecke.zwischenstand_schreiben_in_scheiben(T_Z, _abschnitte(), _kopf(), 2000)
	_kodieren_fertig()
	assert_that(_ergebnisse.get(id)).is_equal(&"woanders_geoeffnet")
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, _schluessel(T_Z))).is_false()


func test_ac3_loeschen_und_marke_pruefen_den_waechter() -> void:
	_datensatz_ablegen(T_Z, PackedByteArray([1]))
	_adapter.beanspruchen(900, false)
	var loeschen_id: int = _bruecke.zwischenstand_loeschen(T_Z)
	var marke_id: int = _bruecke.kontroll_versuche_schreiben(_marken([[T_Z, 5, 1]]))
	assert_that(_ergebnisse.get(loeschen_id)).is_equal(&"woanders_geoeffnet")
	assert_that(_ergebnisse.get(marke_id)).is_equal(&"woanders_geoeffnet")
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, _schluessel(T_Z))).is_true()
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_KLEIN,
			ZwischenstandSchreiber.SCHLUESSEL_MARKE.to_utf8_buffer())).is_false()


func test_ac4_laden_traegt_datensaetze_und_marke_im_lade_stand() -> void:
	_platz_ablegen()
	_bruecke.zwischenstand_schreiben_in_scheiben(T_Z, _abschnitte(), _kopf(), 2000)
	_bruecke.zwischenstand_schreiben_in_scheiben(T_Z + 600, _abschnitte(), _kopf(), 2000)
	_kodieren_fertig()
	_bruecke.kontroll_versuche_schreiben(_marken([[T_Z, 11, 2]]))
	var ergebnis: LadePipeline.Ergebnis = _laden()
	assert_int(ergebnis.status).is_equal(LadePipeline.Status.GEWAEHLT)
	var stand: LadeStand = _spielstand.lade_stand_bauen(ergebnis)
	assert_array(stand.zwischenstaende.keys()).contains_exactly_in_any_order([T_Z, T_Z + 600])
	assert_array(stand.zwischenstaende[T_Z] as PackedByteArray).is_equal(
			_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, _schluessel(T_Z)))
	assert_array(stand.kontroll_versuche).is_equal(_marken([[T_Z, 11, 2]]))


func test_ac4_falsche_pruefsumme_fehlt_und_ohne_marke_ist_leer() -> void:
	_platz_ablegen()
	_bruecke.zwischenstand_schreiben_in_scheiben(T_Z, _abschnitte(), _kopf(), 2000)
	_kodieren_fertig()
	var kaputt: PackedByteArray = _adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, _schluessel(T_Z))
	kaputt[kaputt.size() - 1] = kaputt[kaputt.size() - 1] ^ 0xFF
	_datensatz_ablegen(T_Z + 600, kaputt)
	_datensatz_ablegen(T_Z + 1200, PackedByteArray([1, 2, 3]))
	var stand: LadeStand = _spielstand.lade_stand_bauen(_laden())
	assert_array(stand.zwischenstaende.keys()).contains_exactly([T_Z])
	assert_array(stand.kontroll_versuche).is_empty()


func test_ac4_datensaetze_aendern_die_platzwahl_nicht() -> void:
	_platz_ablegen()
	_bruecke.zwischenstand_schreiben_in_scheiben(T_Z, _abschnitte(), _kopf(), 2000)
	_kodieren_fertig()
	var ergebnis: LadePipeline.Ergebnis = _laden()
	assert_int(ergebnis.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_str(String(ergebnis.platz.name)).is_equal("A")


func test_ac5_marke_ist_ein_satz_mit_drei_werten_und_wird_ersetzt() -> void:
	var erste: int = _bruecke.kontroll_versuche_schreiben(_marken([[T_Z, 11, 1]]))
	assert_that(_ergebnisse.get(erste)).is_equal(&"ok")
	var zweite: int = _bruecke.kontroll_versuche_schreiben(_marken([[T_Z + 600, 12, 2]]))
	assert_that(_ergebnisse.get(zweite)).is_equal(&"ok")
	var bytes: PackedByteArray = _adapter.wert_lesen(AdapterFormat.STORE_KLEIN,
			ZwischenstandSchreiber.SCHLUESSEL_MARKE.to_utf8_buffer())
	assert_int(bytes.size()).is_equal(24)
	assert_array(ZwischenstandSchreiber.marken_lesen(bytes, 12)).is_equal(_marken([[T_Z + 600, 12, 2]]))
	var schreibvorgaenge: int = 0
	for eintrag: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		if eintrag.store == AdapterFormat.STORE_KLEIN and eintrag.art == FakeAdapter.ART_SCHREIBEN:
			schreibvorgaenge += 1
	assert_int(schreibvorgaenge).is_equal(2) # je Marke genau eine Transaktion


func test_ac6_loeschen_entfernt_den_datensatz() -> void:
	_bruecke.zwischenstand_schreiben_in_scheiben(T_Z, _abschnitte(), _kopf(), 2000)
	_kodieren_fertig()
	var id: int = _bruecke.zwischenstand_loeschen(T_Z)
	assert_that(_ergebnisse.get(id)).is_equal(&"ok")
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, _schluessel(T_Z))).is_false()


func test_ac6_loeschen_ohne_datensatz_aendert_nichts_und_meldet_ok() -> void:
	_datensatz_ablegen(T_Z, PackedByteArray([1]))
	var vorher: int = _adapter.schreibvorgaenge()
	var id: int = _bruecke.zwischenstand_loeschen(T_Z + 600)
	assert_that(_ergebnisse.get(id)).is_equal(&"ok")
	assert_int(_adapter.schreibvorgaenge()).is_equal(vorher)
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, _schluessel(T_Z))).is_true()


func test_gesperrter_spielstand_beginnt_nichts() -> void:
	_spielstand.platz_schreiber().gesperrt = true
	_bruecke.senke_setzen(func(_weg: StringName) -> void: pass)
	assert_int(_bruecke.zwischenstand_schreiben_in_scheiben(T_Z, _abschnitte(), _kopf(), 2000)).is_equal(-1)
	assert_int(_bruecke.zwischenstand_loeschen(T_Z)).is_equal(-1)
	assert_int(_bruecke.kontroll_versuche_schreiben(_marken([[T_Z, 1, 1]]))).is_equal(-1)


func test_fake_speicher_schreibt_loescht_und_ersetzt_die_marke() -> void:
	var fake: FakeSpeicher = FakeSpeicher.new()
	var ergebnisse: Dictionary = {}
	fake.geschrieben.connect(func(id: int, ergebnis: StringName) -> void: ergebnisse[id] = ergebnis)
	var id: int = fake.zwischenstand_schreiben_in_scheiben(T_Z, {SCHLUESSEL: [1]}, _kopf(), 2000)
	assert_that(ergebnisse.get(id)).is_equal(&"ok")
	assert_bool(fake.hat_zwischenstand(T_Z)).is_true()
	fake.kontroll_versuche_schreiben(_marken([[T_Z, 1, 1]]))
	fake.kontroll_versuche_schreiben(_marken([[T_Z, 1, 2]]))
	assert_array(fake.kontroll_marke()).is_equal([T_Z, 1, 2])
	assert_that(ergebnisse.get(fake.zwischenstand_loeschen(T_Z))).is_equal(&"ok")
	assert_that(ergebnisse.get(fake.zwischenstand_loeschen(T_Z))).is_equal(&"ok")
	assert_int(fake.zwischenstand_anzahl()).is_equal(0)


func test_obergrenze_behaelt_die_juengsten_zwischenstaende() -> void:
	_platz_ablegen()
	for i: int in 4:
		_bruecke.zwischenstand_schreiben_in_scheiben(T_Z + 600 * i, _abschnitte(), _kopf(), 2000)
	_kodieren_fertig()
	var stand: LadeStand = _spielstand.lade_stand_bauen(_laden())
	assert_array(stand.zwischenstaende.keys()).contains_exactly_in_any_order([T_Z + 1800, T_Z + 1200])


func test_negatives_t_z_beginnt_nichts() -> void:
	_bruecke.senke_setzen(func(_weg: StringName) -> void: pass)
	assert_int(_bruecke.zwischenstand_schreiben_in_scheiben(-1, _abschnitte(), _kopf(), 2000)).is_equal(-1)
	assert_int(_bruecke.kontroll_versuche_schreiben(_marken([[-1, 1, 1]]))).is_equal(-1)


func test_neuer_schreiber_loest_den_alten_vom_adapter() -> void:
	var alt: ZwischenstandSchreiber = _spielstand.zwischenstand_schreiber()
	_spielstand.platz_schreiber_bauen(_adapter, _sz.uhr, 5000, 1, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	assert_bool(alt == _spielstand.zwischenstand_schreiber()).is_false()
	var meldungen: Array[int] = []
	_bruecke.geschrieben.connect(func(id: int, _e: StringName) -> void: meldungen.append(id))
	var id: int = _bruecke.kontroll_versuche_schreiben(_marken([[T_Z, 1, 1]]))
	assert_array(meldungen).is_equal([id]) # genau eine Meldung


# --- Liste der Versuchsmarken (ADR-0015 Regeln 3 und 4, Nachtrag 2026-12-23) ---

func test_marken_mehrerer_auftraege_gehen_in_einer_transaktion_und_kommen_gleich_zurueck() -> void:
	_platz_ablegen()
	var marken: Array[PackedInt64Array] = _marken([[T_Z, 11, 3], [T_Z, 12, 1], [T_Z, 0, 2]])
	var vorher: int = _adapter.schreibvorgaenge()
	assert_that(_ergebnisse.get(_bruecke.kontroll_versuche_schreiben(marken))).is_equal(&"ok")
	assert_int(_adapter.schreibvorgaenge()).is_equal(vorher + 1)
	assert_int(_marke_bytes().size()).is_equal(3 * 24)
	assert_array(_spielstand.lade_stand_bauen(_laden()).kontroll_versuche).is_equal(marken)


# Die Marke eines Spielstands von vor dem Nachtrag: genau 24 Byte, von Hand hingeschrieben (7200, 11, 2).
func test_alte_marke_mit_24_byte_ist_eine_liste_mit_einem_satz() -> void:
	var alt: PackedByteArray = "0000000000001c20000000000000000b0000000000000002".hex_decode()
	# Umgekehrt liest ein altes Spiel die Liste mit einem Satz: Das Format ist Byte für Byte dasselbe.
	_bruecke.kontroll_versuche_schreiben(_marken([[T_Z, 11, 2]]))
	assert_array(_marke_bytes()).is_equal(alt)
	assert_array(_marken_nach_laden(alt)).is_equal(_marken([[T_Z, 11, 2]]))


# Eine beschädigte Marke gilt als leer; der Platz lädt trotzdem.
func test_ungueltige_marke_gilt_als_leer(fall: String, _test_parameters := [["leer"], ["kurz"], ["krumm"], ["doppelt"],
		["zu_lang"]]) -> void:
	var satz: PackedByteArray = "0000000000001c20000000000000000b0000000000000002".hex_decode()
	var bytes: PackedByteArray = satz.duplicate()
	match fall:
		"leer":
			bytes = PackedByteArray()
		"kurz":
			bytes.resize(23)
		"krumm":
			bytes.append(0)
		"doppelt":
			bytes.append_array(satz)
		"zu_lang":
			bytes = PackedByteArray()
			for i: int in 13:
				bytes.append_array(AdapterFormat.int_zu_bytes(T_Z))
				bytes.append_array(AdapterFormat.int_zu_bytes(i))
				bytes.append_array(AdapterFormat.int_zu_bytes(1))
	assert_array(_marken_nach_laden(bytes)).is_empty()


# Die Höchstzahl folgt den Regeldaten: `zwischenstand_max` Fenster mal Verläufe je Fenster, hier 1 mal 2.
func test_hoechstzahl_folgt_den_regeldaten(saetze: int, gelesen: int, _test_parameters := [[2, 2], [3, 0]]) -> void:
	_spielstand.zwischenstand_max_setzen(1)
	_spielstand.verlaeufe_je_fenster_setzen(2)
	_platz_ablegen()
	var marken: Array[PackedInt64Array] = _marken([[T_Z, 11, 1], [T_Z, 12, 1], [T_Z, 0, 1]].slice(0, saetze))
	assert_that(_ergebnisse.get(_bruecke.kontroll_versuche_schreiben(marken))).is_equal(&"ok")
	assert_int(_spielstand.lade_stand_bauen(_laden()).kontroll_versuche.size()).is_equal(gelesen)


# Der letzte Auftrag ist fertig (Regel 3): Der Eintrag verschwindet, und das Laden liefert keine Marke.
func test_leere_liste_loescht_den_eintrag() -> void:
	_platz_ablegen()
	_bruecke.kontroll_versuche_schreiben(_marken([[T_Z, 11, 1]]))
	assert_int(_marke_bytes().size()).is_equal(24)
	assert_that(_ergebnisse.get(_bruecke.kontroll_versuche_schreiben(_marken([])))).is_equal(&"ok")
	assert_int(_marke_bytes().size()).is_equal(0)
	assert_array(_spielstand.lade_stand_bauen(_laden()).kontroll_versuche).is_empty()
