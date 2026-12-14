## Review Sprint 16, F5 (Story simulationskern/025): [SpeicherBruecke] schreibt Platz und Journal, leitet die Signale
## mit den Auftrags-IDs der Schreiber weiter, meldet bestätigte Gründungen an den Spielstand und lässt den
## übergebenen [PlatzKopf] unverändert. Die Brücke hat keinen FehlerPort: Die -1 ohne Schreiber, Journal oder
## Gründung bleiben stumm (Befund, siehe Story-Notizen).
extends GdUnitTestSuite

const FRIST_MS: int = 5000
const GENERATION: int = 1

var _adapter: FakeAdapter
var _spielstand: Spielstand
var _gruendung: SpielstandGruendung
var _bruecke: SpeicherBruecke
var _antworten: Array[Array] = []
var _gruendungen: Array[Array] = []


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_spielstand.platz_schreiber_bauen(_adapter, StFixture.uhr(), FRIST_MS, GENERATION,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	_spielstand.journal_bauen(_adapter, GENERATION, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	_gruendung = SpielstandGruendung.new(_spielstand, _adapter, StFixture.uhr(), FRIST_MS,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	_bruecke = SpeicherBruecke.new(_spielstand, _gruendung, func() -> Array[Fachsystem]:
		return [] as Array[Fachsystem])
	_antworten = []
	_gruendungen = []
	_bruecke.geschrieben.connect(func(id: int, ergebnis: StringName) -> void: _antworten.append([id, ergebnis]))
	_bruecke.welt_angelegt.connect(func(id: int, ergebnis: StringName) -> void: _gruendungen.append([id, ergebnis]))


func test_platz_schreiben_liefert_die_id_des_schreibers_und_meldet_sie_zurueck() -> void:
	var id: int = _bruecke.platz_schreiben({}, PlatzKopf.new())
	assert_int(id).is_greater(0)
	_adapter.vorruecken(10000)
	assert_array(_antworten).contains_exactly([[id, &"ok"]])
	assert_bool(_bruecke.schreibt()).is_false()
	assert_int(_bruecke.generation()).is_equal(GENERATION)


func test_journal_anhaengen_liefert_die_id_des_journals_und_meldet_sie_zurueck() -> void:
	var id: int = _bruecke.journal_anhaengen(0, JournalFixture.kommando(0))
	assert_int(id).is_greater(0)
	_adapter.vorruecken(10000)
	assert_array(_antworten).contains_exactly([[id, &"ok"]])


func test_gekuerzt_des_journals_geht_mit_derselben_auftrags_id_an_den_kern() -> void:
	var journal: Journal = _spielstand.journal()
	journal.gekuerzt.emit(77, 5, &"ok")
	journal.gekuerzt.emit(78, 6, &"gescheitert")
	assert_array(_antworten).contains_exactly([[77, &"ok"], [78, &"gescheitert"]])


func test_schreiber_und_journal_teilen_den_zaehler_die_ids_kollidieren_nicht() -> void:
	var platz: int = _bruecke.platz_schreiben({}, PlatzKopf.new())
	var eintrag: int = _bruecke.journal_anhaengen(0, JournalFixture.kommando(0))
	assert_int(platz).is_not_equal(eintrag)


func test_welt_angelegt_ok_meldet_dem_spielstand_die_bestaetigung() -> void:
	var ergebnis: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	ergebnis.status = LadePipeline.Status.LESEN_GESCHEITERT
	_spielstand.laden_auswerten(ergebnis)
	assert_bool(_spielstand.schreiben_gesperrt()).is_true()
	_gruendung.welt_angelegt.emit(9, &"gescheitert")
	assert_bool(_spielstand.schreiben_gesperrt()).is_true()
	_gruendung.welt_angelegt.emit(10, &"ok")
	assert_bool(_spielstand.schreiben_gesperrt()).is_false()
	assert_array(_gruendungen).contains_exactly([[9, &"gescheitert"], [10, &"ok"]])


func test_welt_anlegen_laesst_den_uebergebenen_kopf_unveraendert() -> void:
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = 12
	kopf.regeldaten_version = 2
	var id: int = _bruecke.welt_anlegen({}, kopf)
	assert_int(id).is_greater(0)
	assert_int(kopf.schema_version).is_equal(0)
	assert_int(kopf.spielzeit_s).is_equal(12)
	assert_int(kopf.regeldaten_version).is_equal(2)


func test_ohne_schreiber_journal_und_gruendung_liefern_alle_wege_minus_eins() -> void:
	var leer: SpeicherBruecke = SpeicherBruecke.new(Spielstand.new(), null, Callable())
	assert_int(leer.journal_anhaengen(0, JournalFixture.kommando(0))).is_equal(-1)
	assert_int(leer.journal_kuerzen(3)).is_equal(-1)
	assert_int(leer.klein_schreiben(&"x", 1)).is_equal(-1)
