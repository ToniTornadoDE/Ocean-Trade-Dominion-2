## Prüft das Journal vor der Wirkung (Story 027, GDD Regeln 11 und 26): AC-18, AC-60 und AC-74.
## Die Prüfsumme steht hier stellvertretend im Zustandsvergleich (Besitz-Abschnitt, Warteschlange,
## Log, Fehlerzähler, Log-Index), wie in der Annahme-Suite der Story 018.
extends GdUnitTestSuite

const T: int = 100
const ART_SETZE: StringName = &"t_setze"
const ART_ABLEHNEN: StringName = &"t_ablehnen"
const ART_ANLEGEN: StringName = &"t_anlegen"
const GRUND_ABLEHNEN: StringName = &"stub_lehnt_ab"

var _schlange: EreignisWarteschlange
var _zeit: Spielzeit
var _fehler: Fehlerzaehler
var _besitz: Besitz
var _log: KommandoLog
var _lauf: EreignisLauf
var _dienst: KommandoDienst
var _speicher: FakeSpeicher
var _weg: JournalWeg
var _entschieden: Array[PruefErgebnis] = []


## Stub-System: lehnt [constant ART_ABLEHNEN] ab, nimmt alles andere an.
class Stub extends TestSystemBasis:
	func kommandoarten() -> Array[StringName]:
		return [ART_SETZE, ART_ABLEHNEN, ART_ANLEGEN]

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		if kommando.art == ART_ABLEHNEN:
			ergebnis.grund = GRUND_ABLEHNEN
		else:
			ergebnis.angenommen = true
		return ergebnis

	func kommando_anwenden(_kommando: Kommando) -> Wirkung:
		return Wirkung.new()


func before_test() -> void:
	_schlange = EreignisWarteschlange.new()
	_zeit = Spielzeit.new(T)
	_fehler = Fehlerzaehler.new()
	_besitz = Besitz.new()
	_log = KommandoLog.new()
	_speicher = FakeSpeicher.new()
	_weg = JournalWeg.new(_speicher)
	var systeme: Array[Fachsystem] = [Stub.new(&"wirtschaft")]
	_lauf = EreignisLauf.new(_schlange, _zeit, _fehler, systeme, 10)
	_dienst = KommandoDienst.new(systeme, _lauf, _zeit, _besitz, _log, _fehler, null, null, 0, _weg)
	_entschieden.clear()
	_dienst.kommando_entschieden.connect(func(ergebnis: PruefErgebnis) -> void: _entschieden.append(ergebnis))


func _kommando(art: StringName, besitzer: int = 1, nutzdaten: Dictionary = {}) -> Kommando:
	var kommando: Kommando = Kommando.new()
	kommando.art = art
	kommando.besitzer = besitzer
	kommando.nutzdaten = nutzdaten
	return kommando


func _zustand() -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	_besitz.abschnitt_schreiben(schreiber)
	return [schreiber.werte().duplicate(true), _schlange.groesse(), _log.groesse(), _fehler.wert,
			_log.naechster_index()]


# --- AC-18 ---

func test_abgelehntes_aendert_nichts_angenommenes_liegt_beim_ruecksprung_im_speicher() -> void:
	# AC-18
	var vorher: Array = _zustand()

	var a: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_ABLEHNEN))

	assert_bool(a.angenommen).is_false()
	assert_str(String(a.grund)).is_equal(String(GRUND_ABLEHNEN))
	assert_array(_zustand()).is_equal(vorher)
	assert_int(_speicher.journal_anzahl()).is_equal(0)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)).is_equal(0)

	var b: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE, 1, {"wert": 7}))

	assert_bool(b.angenommen).is_true()
	assert_int(b.log_index).is_equal(0)
	assert_int(_log.groesse()).is_equal(1)
	assert_int(_speicher.journal_anzahl()).is_equal(1)
	assert_array(_speicher.journal_log_indizes()).is_equal([0])
	assert_bool(_weg.wartet()).is_false()


func test_journal_eintrag_traegt_die_kommandoart_als_text() -> void:
	# AC-18 (Befund K1)
	_dienst.kommando_senden(_kommando(ART_SETZE, 1, {"wert": 7}))

	var eintrag: Kommando = _speicher.journal_kommando(0)

	assert_int(typeof(eintrag.art)).is_equal(TYPE_STRING_NAME)
	assert_str(String(eintrag.art)).is_equal("t_setze")
	assert_int(eintrag.besitzer).is_equal(1)
	assert_int(eintrag.zeitstempel).is_equal(T)


func test_eintrag_liegt_vor_der_annahme_im_speicher() -> void:
	# AC-18 (Reihenfolge: erst Journal, dann Zähler und Log)
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)

	var ergebnis: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_ANLEGEN, 1,
			{KommandoDienst.NUTZ_STAMM_NEU: 1, KommandoDienst.NUTZ_EINGRIFF: true}))

	assert_bool(ergebnis.offen).is_true()
	assert_bool(ergebnis.angenommen).is_false()
	assert_int(_log.groesse()).is_equal(0)
	assert_int(_schlange.groesse()).is_equal(0)
	assert_int(_besitz.naechster_eingriff()).is_equal(1)

	_speicher.ausliefern()

	assert_int(_entschieden.size()).is_equal(1)
	assert_bool(_entschieden[0].angenommen).is_true()
	assert_int(_entschieden[0].log_index).is_equal(0)
	assert_int(_entschieden[0].eingriff_id).is_equal(1)
	assert_int(_log.groesse()).is_equal(1)
	assert_int(_schlange.groesse()).is_equal(1)
	assert_int(_besitz.naechster_eingriff()).is_equal(2)
	assert_bool(_weg.wartet()).is_false()


func test_ki_kommando_geht_ohne_journal_ins_log() -> void:
	# AC-18 (KI-Kommandos ohne Journal)
	var ergebnis: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE, 2))

	assert_bool(ergebnis.angenommen).is_true()
	assert_int(_log.groesse()).is_equal(1)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)).is_equal(0)
	assert_int(_speicher.journal_anzahl()).is_equal(0)


# --- AC-60 ---

func test_scheiterndes_journal_lehnt_mit_nicht_gesichert_ab() -> void:
	# AC-60
	var vorher: Array = _zustand()
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.SCHEITERN)

	var ergebnis: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_ANLEGEN, 1,
			{KommandoDienst.NUTZ_STAMM_NEU: 1, KommandoDienst.NUTZ_EINGRIFF: true}))

	assert_bool(ergebnis.angenommen).is_false()
	assert_bool(ergebnis.offen).is_false()
	assert_str(String(ergebnis.grund)).is_equal("nicht_gesichert")
	assert_array(_zustand()).is_equal(vorher)
	assert_int(_speicher.journal_anzahl()).is_equal(0)
	assert_bool(_weg.wartet()).is_false()


func test_gegenprobe_ohne_fehler_nimmt_dasselbe_kommando_an() -> void:
	# AC-60 (Gegenprobe)
	var ergebnis: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_ANLEGEN, 1,
			{KommandoDienst.NUTZ_STAMM_NEU: 1, KommandoDienst.NUTZ_EINGRIFF: true}))

	assert_bool(ergebnis.angenommen).is_true()
	assert_str(String(ergebnis.grund)).is_equal("")
	assert_int(_log.groesse()).is_equal(1)
	assert_int(_besitz.naechster_eingriff()).is_equal(2)


func test_spaetes_scheitern_laesst_alle_vormerkungen_verfallen() -> void:
	# AC-60 (Antwort später)
	var vorher: Array = _zustand()
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NIE_ANTWORTEN)
	var id: int = _speicher.naechste_id()

	var erstes: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_ANLEGEN, 1,
			{KommandoDienst.NUTZ_STAMM_NEU: 1, KommandoDienst.NUTZ_EINGRIFF: true}))
	assert_bool(erstes.offen).is_true()
	_speicher.geschrieben.emit(id, &"gescheitert")

	assert_int(_entschieden.size()).is_equal(1)
	assert_bool(_entschieden[0].angenommen).is_false()
	assert_str(String(_entschieden[0].grund)).is_equal("nicht_gesichert")
	assert_array(_zustand()).is_equal(vorher)
	assert_bool(_weg.wartet()).is_false()
	_speicher.modus_zuruecksetzen()
	assert_bool(_dienst.kommando_senden(_kommando(ART_SETZE, 1)).angenommen).is_true()


func test_fremde_antwort_beendet_das_warten_nicht() -> void:
	# AC-74 (Antwort eines anderen Auftrags)
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NIE_ANTWORTEN)
	var id: int = _speicher.naechste_id()
	_dienst.kommando_senden(_kommando(ART_SETZE, 1))

	_speicher.geschrieben.emit(id + 1000, &"ok")

	assert_bool(_weg.wartet()).is_true()
	assert_int(_entschieden.size()).is_equal(0)


# --- AC-74 ---

func test_zweites_spielerkommando_wartet_auf_sicherung_ohne_spur() -> void:
	# AC-74
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NIE_ANTWORTEN)
	var erstes: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE, 1, {"wert": 1}))
	assert_bool(erstes.offen).is_true()
	assert_bool(_weg.wartet()).is_true()
	var vorher: Array = _zustand()
	var aufrufe: int = _speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)

	var zweites: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_ANLEGEN, 1,
			{KommandoDienst.NUTZ_STAMM_NEU: 1, KommandoDienst.NUTZ_EINGRIFF: true}))

	assert_bool(zweites.angenommen).is_false()
	assert_bool(zweites.offen).is_false()
	assert_str(String(zweites.grund)).is_equal("wartet_auf_sicherung")
	assert_int(zweites.log_index).is_equal(-1)
	assert_array(_zustand()).is_equal(vorher)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)).is_equal(aufrufe)
	assert_str(String(_dienst.kommando_pruefen(_kommando(ART_SETZE)).grund)).is_equal("wartet_auf_sicherung")


func test_ki_kommando_wartet_beim_offenen_eintrag_und_stiehlt_den_log_index_nicht() -> void:
	# AC-74 (Regel 11: kein weiteres Kommando; der vorgemerkte Log-Index gehört dem Spielerkommando)
	_speicher.modus_einmal(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	var erstes: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE, 1))
	assert_bool(erstes.offen).is_true()

	var ki: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE, 2))
	_speicher.ausliefern()

	assert_bool(ki.angenommen).is_false()
	assert_str(String(ki.grund)).is_equal("wartet_auf_sicherung")
	assert_int(_entschieden.size()).is_equal(1)
	assert_bool(_entschieden[0].angenommen).is_true()
	assert_int(_entschieden[0].log_index).is_equal(0)
	assert_int(_log.groesse()).is_equal(1)
	assert_int(_fehler.wert).is_equal(0)


func test_gegenprobe_nach_bestaetigung_nimmt_das_naechste_kommando_an() -> void:
	# AC-74 (Gegenprobe)
	_speicher.modus_einmal(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	_dienst.kommando_senden(_kommando(ART_SETZE, 1))
	assert_str(String(_dienst.kommando_senden(_kommando(ART_SETZE, 1)).grund)).is_equal("wartet_auf_sicherung")

	_speicher.ausliefern()
	var danach: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE, 1))

	assert_bool(danach.angenommen).is_true()
	assert_int(danach.log_index).is_equal(1)
	assert_int(_speicher.journal_anzahl()).is_equal(2)
