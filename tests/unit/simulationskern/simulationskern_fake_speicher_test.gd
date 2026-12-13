## Prüft FakeSpeicher (Story 010, ADR-0008 §3): ein Test je Modus mit Gegenprobe
## ohne Fehler, damit ein Fehler im Fake nicht als Kernfehler gelesen wird.
extends GdUnitTestSuite

const ID_GRENZE: int = 2147483648 # 2^31


## Sammelt die Signale eines FakeSpeicher in der Reihenfolge ihres Eintreffens.
class Aufnahme extends RefCounted:
	var geschrieben: Array[Array] = []
	var geladen: Array[LadeErgebnis] = []
	var angelegt: Array[Array] = []

	func _init(speicher: FakeSpeicher) -> void:
		speicher.geschrieben.connect(_on_geschrieben)
		speicher.geladen.connect(_on_geladen)
		speicher.welt_angelegt.connect(_on_welt_angelegt)

	func _on_geschrieben(auftrag_id: int, ergebnis: StringName) -> void:
		geschrieben.append([auftrag_id, ergebnis])

	func _on_geladen(ergebnis: LadeErgebnis) -> void:
		geladen.append(ergebnis)

	func _on_welt_angelegt(auftrag_id: int, ergebnis: StringName) -> void:
		angelegt.append([auftrag_id, ergebnis])


func _kommando(art: StringName) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = 1
	k.nutzdaten = {&"wert": 7}
	return k


func _kopf(basis: int = 0) -> PlatzKopf:
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = 100
	kopf.schema_version = 1
	kopf.journal_basis = basis
	return kopf


func _abschnitte(stand: int) -> Dictionary:
	return {&"kern": {&"stand": stand}}


func _geladener() -> FakeSpeicher:
	var speicher: FakeSpeicher = FakeSpeicher.new()
	speicher.laden_starten(Regeldaten.new())
	return speicher


# --- Modus normal ---

func test_normal_alle_schreibaufrufe_bestaetigen_sofort_und_wirken() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)

	var id_platz: int = speicher.platz_schreiben(_abschnitte(1), _kopf())
	var id_journal: int = speicher.journal_anhaengen(5, _kommando(&"a"))
	var id_klein: int = speicher.klein_schreiben(&"zuletzt_aktiv", 42)
	var id_kuerzen: int = speicher.journal_kuerzen(5)

	assert_array(auf.geschrieben).is_equal([
		[id_platz, &"ok"], [id_journal, &"ok"], [id_klein, &"ok"], [id_kuerzen, &"ok"]])
	assert_bool(speicher.platz_gueltig(&"A")).is_true()
	assert_int(speicher.klein_wert(&"zuletzt_aktiv")).is_equal(42)
	assert_bool(speicher.schreibt()).is_false()


func test_ids_sind_eindeutig_und_unter_2_hoch_31() -> void:
	var speicher: FakeSpeicher = _geladener()
	var ids: Array[int] = []
	for i: int in 5:
		ids.append(speicher.klein_schreiben(&"x", i))
	for id: int in ids:
		assert_bool(id >= 0 and id < ID_GRENZE).is_true()
	assert_int(ids.size()).is_equal(5)
	var eindeutig: Dictionary = {}
	for id: int in ids:
		eindeutig[id] = true
	assert_int(eindeutig.size()).is_equal(5)


# --- Modus speicher_voll ---

func test_speicher_voll_meldet_ergebnis_ohne_zu_schreiben_und_gegenprobe_ok() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.SPEICHER_VOLL)

	var id_fehler: int = speicher.journal_anhaengen(1, _kommando(&"a"))
	var anzahl_nach_fehler: int = speicher.journal_anzahl()
	var id_gegenprobe: int = speicher.journal_anhaengen(1, _kommando(&"a"))

	assert_array(auf.geschrieben).is_equal([[id_fehler, &"speicher_voll"], [id_gegenprobe, &"ok"]])
	assert_int(anzahl_nach_fehler).is_equal(0)
	assert_int(speicher.journal_anzahl()).is_equal(1)


func test_speicher_voll_bei_welt_anlegen_meldet_gescheitert_weil_das_signal_den_wert_nicht_kennt() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.SPEICHER_VOLL)

	var id: int = speicher.welt_anlegen(_abschnitte(1), _kopf())

	assert_array(auf.angelegt).is_equal([[id, &"gescheitert"]])
	assert_int(speicher.platz_nummer(&"A")).is_equal(0)


# --- Modus scheitern ---

func test_scheitern_journal_meldet_gescheitert_und_schreibt_nichts() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.SCHEITERN)

	var id_fehler: int = speicher.journal_anhaengen(1, _kommando(&"a"))
	var id_gegenprobe: int = speicher.journal_anhaengen(1, _kommando(&"a"))

	assert_array(auf.geschrieben).is_equal([[id_fehler, &"gescheitert"], [id_gegenprobe, &"ok"]])
	assert_int(speicher.journal_anzahl()).is_equal(1)


func test_scheitern_platz_laesst_beide_plaetze_bytegleich() -> void:
	var speicher: FakeSpeicher = _geladener()
	speicher.platz_schreiben(_abschnitte(1), _kopf())
	speicher.platz_schreiben(_abschnitte(2), _kopf())
	var a_vorher: PackedByteArray = speicher.platz_bytes(&"A")
	var b_vorher: PackedByteArray = speicher.platz_bytes(&"B")
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.SCHEITERN)

	var id_fehler: int = speicher.platz_schreiben(_abschnitte(3), _kopf())

	assert_array(auf.geschrieben).is_equal([[id_fehler, &"gescheitert"]])
	assert_array(speicher.platz_bytes(&"A")).is_equal(a_vorher)
	assert_array(speicher.platz_bytes(&"B")).is_equal(b_vorher)
	# Gegenprobe: ohne Fehler ändert sich genau ein Platz.
	speicher.platz_schreiben(_abschnitte(3), _kopf())
	var geaendert: int = 0
	if speicher.platz_bytes(&"A") != a_vorher:
		geaendert += 1
	if speicher.platz_bytes(&"B") != b_vorher:
		geaendert += 1
	assert_int(geaendert).is_equal(1)


# --- Modus nie antworten ---

func test_nie_antworten_liefert_kein_signal_und_haelt_schreibt_offen() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.NIE_ANTWORTEN)

	speicher.platz_schreiben(_abschnitte(1), _kopf())

	assert_array(auf.geschrieben).is_empty()
	assert_bool(speicher.schreibt()).is_true()
	assert_int(speicher.ausliefern()).is_equal(0)
	assert_bool(speicher.platz_gueltig(&"A")).is_false()
	# Gegenprobe: ein normaler Journal-Aufruf antwortet.
	var id: int = speicher.journal_anhaengen(1, _kommando(&"a"))
	assert_array(auf.geschrieben).is_equal([[id, &"ok"]])


# --- Modus verspätet bestätigen ---

func test_verspaetet_wirkt_und_meldet_erst_beim_ausliefern() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.VERSPAETET)

	var id: int = speicher.platz_schreiben(_abschnitte(1), _kopf())

	assert_array(auf.geschrieben).is_empty()
	assert_bool(speicher.schreibt()).is_true()
	assert_int(speicher.offene_auftraege()).is_equal(1)
	assert_bool(speicher.platz_gueltig(&"A")).is_false()
	assert_int(speicher.ausliefern()).is_equal(1)
	assert_array(auf.geschrieben).is_equal([[id, &"ok"]])
	assert_bool(speicher.platz_gueltig(&"A")).is_true()
	assert_bool(speicher.schreibt()).is_false()


func test_verspaetet_liefert_in_der_reihenfolge_der_aufrufe_aus() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	var id1: int = speicher.journal_anhaengen(1, _kommando(&"a"))
	var id2: int = speicher.journal_anhaengen(2, _kommando(&"b"))

	assert_int(speicher.ausliefern(1)).is_equal(1)
	assert_array(auf.geschrieben).is_equal([[id1, &"ok"]])
	assert_int(speicher.journal_anzahl()).is_equal(1)
	assert_int(speicher.ausliefern()).is_equal(1)
	assert_array(auf.geschrieben).is_equal([[id1, &"ok"], [id2, &"ok"]])
	# Gegenprobe: ohne den Modus bestätigt derselbe Aufruf sofort.
	speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NORMAL)
	var id3: int = speicher.journal_anhaengen(3, _kommando(&"c"))
	assert_array(auf.geschrieben.back()).is_equal([id3, &"ok"])


# --- Modus Platz beschädigen ---

func test_beschaedigen_bestaetigt_ok_aber_platz_ist_ungueltig() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.BESCHAEDIGEN)

	var id: int = speicher.platz_schreiben(_abschnitte(1), _kopf())

	assert_array(auf.geschrieben).is_equal([[id, &"ok"]])
	assert_bool(speicher.platz_gueltig(&"A")).is_false()
	# Gegenprobe: der ungültige Platz wird zuerst überschrieben und ist dann unbeschädigt.
	speicher.platz_schreiben(_abschnitte(2), _kopf())
	assert_bool(speicher.platz_gueltig(&"A")).is_true()


func test_beschaedigter_platz_verliert_bei_der_platzwahl_gegen_den_gueltigen() -> void:
	var speicher: FakeSpeicher = _geladener()
	speicher.platz_schreiben(_abschnitte(1), _kopf())
	speicher.modus_einmal(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.BESCHAEDIGEN)
	speicher.platz_schreiben(_abschnitte(2), _kopf())
	var auf: Aufnahme = Aufnahme.new(speicher)

	speicher.laden_starten(Regeldaten.new())

	assert_int(auf.geladen.size()).is_equal(1)
	assert_str(auf.geladen[0].code).is_equal("L1")
	assert_str(speicher.gewaehlter_platz()).is_equal("A")


func test_beide_plaetze_beschaedigt_ergibt_l6() -> void:
	var speicher: FakeSpeicher = _geladener()
	speicher.modus_setzen(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.BESCHAEDIGEN)
	speicher.platz_schreiben(_abschnitte(1), _kopf())
	speicher.platz_schreiben(_abschnitte(2), _kopf())
	var auf: Aufnahme = Aufnahme.new(speicher)

	speicher.laden_starten(Regeldaten.new())

	assert_str(auf.geladen[0].code).is_equal("L6")


# --- Modus woanders geöffnet / nicht verfügbar / Laden ---

func test_modus_woanders_geoeffnet_meldet_ergebnis_ohne_zu_schreiben() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.KLEIN, FakeSpeicher.Modus.WOANDERS_GEOEFFNET)

	var id: int = speicher.klein_schreiben(&"zielzeit", 9)
	var id2: int = speicher.klein_schreiben(&"zielzeit", 10)

	assert_array(auf.geschrieben).is_equal([[id, &"woanders_geoeffnet"], [id2, &"ok"]])
	assert_int(speicher.klein_wert(&"zielzeit")).is_equal(10)


func test_laden_nicht_verfuegbar_liefert_l10_ohne_generation_zu_beanspruchen() -> void:
	var speicher: FakeSpeicher = FakeSpeicher.new()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.LADEN, FakeSpeicher.Modus.NICHT_VERFUEGBAR)

	speicher.laden_starten(Regeldaten.new())

	assert_str(auf.geladen[0].code).is_equal("L10")
	assert_str(auf.geladen[0].grund).is_equal("nicht_verfuegbar")
	assert_str(auf.geladen[0].ursache).is_equal("keine_datenbank")
	assert_int(speicher.gespeicherte_generation()).is_equal(0)
	# Gegenprobe: der nächste Ladeversuch beansprucht Generation 1.
	speicher.laden_starten(Regeldaten.new())
	assert_int(speicher.generation()).is_equal(1)


func test_laden_scheitern_liefert_l10_mit_ursache_beanspruchen_gescheitert() -> void:
	var speicher: FakeSpeicher = FakeSpeicher.new()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.LADEN, FakeSpeicher.Modus.SCHEITERN)

	speicher.laden_starten(Regeldaten.new())

	assert_str(auf.geladen[0].code).is_equal("L10")
	assert_str(auf.geladen[0].ursache).is_equal("beanspruchen_gescheitert")
	assert_int(speicher.gespeicherte_generation()).is_equal(0)


func test_laden_nie_antworten_meldet_nichts_und_verlaengt_nicht_die_generation() -> void:
	var speicher: FakeSpeicher = FakeSpeicher.new()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.LADEN, FakeSpeicher.Modus.NIE_ANTWORTEN)

	speicher.laden_starten(Regeldaten.new())

	assert_array(auf.geladen).is_empty()
	speicher.laden_starten(Regeldaten.new())
	assert_int(auf.geladen.size()).is_equal(1)


func test_laden_verspaetet_wartet_auf_ausliefern() -> void:
	var speicher: FakeSpeicher = FakeSpeicher.new()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.LADEN, FakeSpeicher.Modus.VERSPAETET)

	speicher.laden_starten(Regeldaten.new())
	assert_array(auf.geladen).is_empty()
	assert_int(speicher.ausliefern()).is_equal(1)

	assert_str(auf.geladen[0].code).is_equal("L2")


func test_laden_fuellt_zuletzt_aktiv_und_zielzeit_oder_minus_eins() -> void:
	var speicher: FakeSpeicher = _geladener()
	var leer: Aufnahme = Aufnahme.new(speicher)
	speicher.laden_starten(Regeldaten.new())
	assert_int(leer.geladen[0].zuletzt_aktiv).is_equal(-1)
	assert_int(leer.geladen[0].zielzeit).is_equal(-1)

	speicher.klein_schreiben(&"zuletzt_aktiv", 500)
	speicher.klein_schreiben(&"zielzeit", 900)
	speicher.laden_starten(Regeldaten.new())

	assert_int(leer.geladen[1].zuletzt_aktiv).is_equal(500)
	assert_int(leer.geladen[1].zielzeit).is_equal(900)


# --- Generation und geteilter Fake ---

func test_laden_beansprucht_die_naechsthoehere_generation() -> void:
	var speicher: FakeSpeicher = FakeSpeicher.new()
	assert_int(speicher.generation()).is_equal(0)

	speicher.laden_starten(Regeldaten.new())
	assert_int(speicher.generation()).is_equal(1)
	speicher.laden_starten(Regeldaten.new())

	assert_int(speicher.generation()).is_equal(2)
	assert_int(speicher.gespeicherte_generation()).is_equal(2)


func test_geteilter_fake_hoehere_generation_macht_die_andere_sicht_woanders_geoeffnet() -> void:
	var erste: FakeSpeicher = _geladener()
	var zweite: FakeSpeicher = erste.teilen()
	var auf_erste: Aufnahme = Aufnahme.new(erste)
	var auf_zweite: Aufnahme = Aufnahme.new(zweite)
	# Gegenprobe: vor dem zweiten Laden schreibt die erste Sicht normal.
	var id_vorher: int = erste.journal_anhaengen(1, _kommando(&"a"))

	zweite.laden_starten(Regeldaten.new())
	var id_nachher: int = erste.journal_anhaengen(2, _kommando(&"b"))
	var id_platz: int = erste.platz_schreiben(_abschnitte(1), _kopf())
	var id_zweite: int = zweite.journal_anhaengen(3, _kommando(&"c"))

	assert_int(zweite.generation()).is_equal(2)
	assert_int(erste.generation()).is_equal(1)
	assert_array(auf_erste.geschrieben).is_equal([
		[id_vorher, &"ok"], [id_nachher, &"woanders_geoeffnet"], [id_platz, &"woanders_geoeffnet"]])
	assert_array(auf_zweite.geschrieben).is_equal([[id_zweite, &"ok"]])
	assert_array(erste.journal_log_indizes()).is_equal([1, 3])
	assert_bool(erste.platz_gueltig(&"A")).is_false()


func test_geteilter_fake_signale_gehen_nur_an_die_aufrufende_sicht() -> void:
	var erste: FakeSpeicher = _geladener()
	var zweite: FakeSpeicher = erste.teilen()
	var auf_erste: Aufnahme = Aufnahme.new(erste)
	var auf_zweite: Aufnahme = Aufnahme.new(zweite)

	zweite.laden_starten(Regeldaten.new())

	assert_int(auf_zweite.geladen.size()).is_equal(1)
	assert_array(auf_erste.geladen).is_empty()


# --- Journal ---

func test_journal_haelt_log_index_und_generation_je_eintrag() -> void:
	var speicher: FakeSpeicher = _geladener()
	speicher.journal_anhaengen(4, _kommando(&"a"))
	speicher.laden_starten(Regeldaten.new())
	speicher.journal_anhaengen(5, _kommando(&"b"))

	assert_array(speicher.journal_log_indizes()).is_equal([4, 5])
	assert_array(speicher.journal_generationen()).is_equal([1, 2])
	assert_str(speicher.journal_kommando(1).art).is_equal("b")


func test_journal_gleicher_index_hoehere_generation_steht_dahinter() -> void:
	var speicher: FakeSpeicher = _geladener()
	speicher.journal_anhaengen(4, _kommando(&"a"))
	speicher.laden_starten(Regeldaten.new())
	speicher.journal_anhaengen(4, _kommando(&"b"))

	assert_array(speicher.journal_log_indizes()).is_equal([4, 4])
	assert_array(speicher.journal_generationen()).is_equal([1, 2])


func test_journal_beschaedigter_eintrag_wird_beim_laden_samt_allen_dahinter_geloescht() -> void:
	var speicher: FakeSpeicher = _geladener()
	for i: int in 5:
		speicher.journal_anhaengen(i + 1, _kommando(&"a"))
	speicher.eintrag_beschaedigen(2)

	speicher.laden_starten(Regeldaten.new())

	assert_array(speicher.journal_log_indizes()).is_equal([1, 2])


func test_journal_ohne_beschaedigung_bleibt_beim_laden_vollstaendig() -> void:
	var speicher: FakeSpeicher = _geladener()
	for i: int in 5:
		speicher.journal_anhaengen(i + 1, _kommando(&"a"))

	speicher.laden_starten(Regeldaten.new())

	assert_array(speicher.journal_log_indizes()).is_equal([1, 2, 3, 4, 5])


func test_journal_modus_beschaedigen_trifft_den_eintrag() -> void:
	var speicher: FakeSpeicher = _geladener()
	speicher.journal_anhaengen(1, _kommando(&"a"))
	speicher.modus_einmal(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.BESCHAEDIGEN)
	speicher.journal_anhaengen(2, _kommando(&"b"))
	speicher.journal_anhaengen(3, _kommando(&"c"))

	speicher.laden_starten(Regeldaten.new())

	assert_array(speicher.journal_log_indizes()).is_equal([1])


func test_journal_kuerzen_entfernt_eintraege_unter_log_ende() -> void:
	var speicher: FakeSpeicher = _geladener()
	for i: int in 4:
		speicher.journal_anhaengen(i + 1, _kommando(&"a"))

	speicher.journal_kuerzen(3)

	assert_array(speicher.journal_log_indizes()).is_equal([3, 4])


func test_journal_kuerzen_scheitern_laesst_journal_unveraendert() -> void:
	var speicher: FakeSpeicher = _geladener()
	for i: int in 4:
		speicher.journal_anhaengen(i + 1, _kommando(&"a"))
	speicher.modus_einmal(FakeSpeicher.Aufruf.KUERZEN, FakeSpeicher.Modus.SCHEITERN)

	speicher.journal_kuerzen(3)
	assert_int(speicher.journal_anzahl()).is_equal(4)
	speicher.journal_kuerzen(3)

	assert_int(speicher.journal_anzahl()).is_equal(2)


# --- Plätze ---

func test_plaetze_wechseln_und_der_aeltere_wird_ueberschrieben() -> void:
	var speicher: FakeSpeicher = _geladener()

	speicher.platz_schreiben(_abschnitte(1), _kopf())
	assert_int(speicher.platz_nummer(&"A")).is_equal(1)
	assert_int(speicher.platz_nummer(&"B")).is_equal(0)
	speicher.platz_schreiben(_abschnitte(2), _kopf())
	speicher.platz_schreiben(_abschnitte(3), _kopf())

	assert_int(speicher.platz_nummer(&"A")).is_equal(3)
	assert_int(speicher.platz_nummer(&"B")).is_equal(2)


func test_platz_schreiben_kopiert_die_abschnitte_vom_aufrufer() -> void:
	var speicher: FakeSpeicher = _geladener()
	var abschnitte: Dictionary = _abschnitte(1)
	speicher.platz_schreiben(abschnitte, _kopf())
	var vorher: PackedByteArray = speicher.platz_bytes(&"A")

	abschnitte[&"kern"][&"stand"] = 99

	assert_array(speicher.platz_bytes(&"A")).is_equal(vorher)
	assert_bool(speicher.platz_gueltig(&"A")).is_true()


# --- Gründung ---

func test_welt_anlegen_normal_schreibt_beide_plaetze_mit_hoeherer_generation() -> void:
	var speicher: FakeSpeicher = _geladener()
	speicher.platz_schreiben(_abschnitte(1), _kopf())
	speicher.platz_schreiben(_abschnitte(2), _kopf())
	var auf: Aufnahme = Aufnahme.new(speicher)

	var id: int = speicher.welt_anlegen(_abschnitte(9), _kopf(2))

	assert_array(auf.angelegt).is_equal([[id, &"ok"]])
	assert_int(speicher.gespeicherte_generation()).is_equal(2)
	assert_int(speicher.generation()).is_equal(2)
	assert_int(speicher.platz_nummer(&"A")).is_greater(2)
	assert_int(speicher.platz_nummer(&"B")).is_greater(2)
	assert_bool(speicher.platz_gueltig(&"A")).is_true()
	assert_bool(speicher.platz_gueltig(&"B")).is_true()


func test_welt_anlegen_zweiter_aufruf_waehrend_offen_liefert_minus_eins() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)

	var id: int = speicher.welt_anlegen(_abschnitte(1), _kopf())
	var zweiter: int = speicher.welt_anlegen(_abschnitte(2), _kopf())

	assert_int(zweiter).is_equal(-1)
	assert_bool(speicher.schreibt()).is_true()
	speicher.ausliefern()
	assert_array(auf.angelegt).is_equal([[id, &"ok"]])
	# Gegenprobe: nach der Bestätigung ist die Sperre aufgehoben.
	assert_int(speicher.welt_anlegen(_abschnitte(3), _kopf())).is_not_equal(-1)


func test_welt_anlegen_gescheitert_sperrt_bis_zum_neuladen() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.SCHEITERN)

	var id: int = speicher.welt_anlegen(_abschnitte(1), _kopf())
	var danach: int = speicher.welt_anlegen(_abschnitte(2), _kopf())

	assert_array(auf.angelegt).is_equal([[id, &"gescheitert"]])
	assert_int(danach).is_equal(-1)
	assert_bool(speicher.platz_gueltig(&"A")).is_false()
	# Neuladen hebt die Sperre auf.
	speicher.laden_starten(Regeldaten.new())
	assert_int(speicher.welt_anlegen(_abschnitte(3), _kopf())).is_not_equal(-1)


func test_welt_anlegen_nicht_verfuegbar_schreibt_nichts() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.NICHT_VERFUEGBAR)

	var id: int = speicher.welt_anlegen(_abschnitte(1), _kopf())

	assert_array(auf.angelegt).is_equal([[id, &"nicht_verfuegbar"]])
	assert_int(speicher.gespeicherte_generation()).is_equal(1)
	assert_bool(speicher.platz_gueltig(&"A")).is_false()


func test_welt_anlegen_nie_antworten_haelt_die_gruendung_offen() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_einmal(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.NIE_ANTWORTEN)

	speicher.welt_anlegen(_abschnitte(1), _kopf())

	assert_array(auf.angelegt).is_empty()
	assert_int(speicher.welt_anlegen(_abschnitte(2), _kopf())).is_equal(-1)


# --- Einstellbarkeit ---

func test_modus_einmal_gilt_nur_fuer_den_naechsten_aufruf_dauerhaft_fuer_alle() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)

	speicher.modus_setzen(FakeSpeicher.Aufruf.KLEIN, FakeSpeicher.Modus.SCHEITERN)
	speicher.klein_schreiben(&"a", 1)
	speicher.klein_schreiben(&"a", 2)
	speicher.modus_zuruecksetzen()
	speicher.klein_schreiben(&"a", 3)

	assert_array(auf.geschrieben.map(func(e: Array) -> StringName: return e[1])).is_equal([
		&"gescheitert", &"gescheitert", &"ok"])
	assert_int(speicher.klein_wert(&"a")).is_equal(3)


func test_modus_gilt_nur_fuer_den_gewaehlten_aufruf() -> void:
	var speicher: FakeSpeicher = _geladener()
	var auf: Aufnahme = Aufnahme.new(speicher)
	speicher.modus_setzen(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.SCHEITERN)

	var id: int = speicher.journal_anhaengen(1, _kommando(&"a"))

	assert_array(auf.geschrieben).is_equal([[id, &"ok"]])
	assert_int(speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)).is_equal(1)
	assert_int(speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)
