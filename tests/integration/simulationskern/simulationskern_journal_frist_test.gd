## Prüft die Journal-Frist und „Sichern hängt“ (Story 028, GDD Regeln 11 und 17): AC-73, AC-77, AC-78.
## Die Frist misst der Host; der Test setzt die sichtbare Zeit mit festen Werten (Fake-Fristgeber).
## Der Kern und der [KommandoDienst] teilen Zustandsmaschine und Spielzeit; der Speicher ist der Fake des Aufbaus.
extends GdUnitTestSuite

const ART: StringName = &"t_setze"
const RUECKSTAND_MAX_S: int = 5

# journal_frist_ms aus der Klasse-B-Datei der Fixture (kein Wert im Code).
var FRIST_MS: int = 0
var _sz: SzFabrik.SzAufbau
var _speicher: FakeSpeicher
var _kern: Kern
var _log: KommandoLog
var _weg: JournalWeg
var _dienst: KommandoDienst
var _frist: JournalFrist
var _entschieden: Array[PruefErgebnis] = []
var _haengt_meldungen: int = 0


## Stub-System: nimmt jede Kommandoart an.
class Stub extends TestSystemBasis:
	func kommandoarten() -> Array[StringName]:
		return [ART]

	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.angenommen = true
		return ergebnis

	func kommando_anwenden(_kommando: Kommando) -> Wirkung:
		return Wirkung.new()


## Speicher, dessen Journal-Aufruf keinen Auftrag anlegt und -1 liefert.
class OhneAuftrag extends FakeSpeicher:
	func journal_anhaengen(_log_index: int, _kommando: Kommando) -> int:
		return -1


func before_test() -> void:
	FRIST_MS = _frist_lesen()
	_sz = SzFabrik.sz_bauen()
	_speicher = _sz.speicher
	_aufbauen(_speicher)


func _frist_lesen() -> int:
	var werte: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	assert_bool(werte.has(&"journal_frist_ms")).is_true()
	return werte[&"journal_frist_ms"]


func _aufbauen(speicher: SpeicherPort) -> void:
	_kern = _sz.kern
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal("live")
	var systeme: Array[Fachsystem] = [Stub.new(&"wirtschaft")]
	var zeit: Spielzeit = _kern.spielzeit_zustand()
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), zeit, Fehlerzaehler.new(), systeme, 10)
	_log = KommandoLog.new()
	_weg = JournalWeg.new(speicher)
	_dienst = KommandoDienst.new(systeme, lauf, zeit, Besitz.new(), _log, Fehlerzaehler.new(),
			_kern.zustandsmaschine(), _sz.uhr, RUECKSTAND_MAX_S, _weg)
	_frist = JournalFrist.new(FRIST_MS, _kern.zustandsmaschine(), _weg, speicher, _kern.zeit_pruefen)
	_kern.journal_frist_anbinden(_frist)
	_entschieden.clear()
	_haengt_meldungen = 0
	_dienst.kommando_entschieden.connect(func(e: PruefErgebnis) -> void: _entschieden.append(e))
	_frist.haengt_gemeldet.connect(func() -> void: _haengt_meldungen += 1)


func _kommando() -> Kommando:
	var kommando: Kommando = Kommando.new()
	kommando.art = ART
	kommando.besitzer = KommandoDienst.BESITZER_SPIELER
	return kommando


## Neuladen: frischer Dienst, das Journal des Speichers wird wiedergegeben; liefert die Zahl wirksamer Einträge.
func _neu_laden() -> int:
	var systeme: Array[Fachsystem] = [Stub.new(&"wirtschaft")]
	var zeit: Spielzeit = Spielzeit.new(0)
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), zeit, Fehlerzaehler.new(), systeme, 10)
	var log: KommandoLog = KommandoLog.new()
	var dienst: KommandoDienst = KommandoDienst.new(systeme, lauf, zeit, Besitz.new(), log, Fehlerzaehler.new())
	var indizes: Array[int] = _speicher.journal_log_indizes()
	for i: int in indizes.size():
		assert_bool(dienst.kommando_wiedergeben(_speicher.journal_kommando(i), indizes[i])).is_true()
	return log.groesse()


# --- AC-73 ---

func test_ausbleibende_antwort_nach_frist_pausiert_und_meldet_sichern_haengt() -> void:
	# AC-73
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NIE_ANTWORTEN)
	_frist.zeit_setzen(0)
	var ergebnis: PruefErgebnis = _dienst.kommando_senden(_kommando())
	assert_bool(ergebnis.offen).is_true()
	_frist.zeit_setzen(FRIST_MS)
	assert_str(String(_kern.zustand())).is_equal("live")
	_frist.zeit_setzen(FRIST_MS + 1)
	assert_str(String(_kern.zustand())).is_equal("pausiert")
	assert_str(String(_kern.kern_status().grund)).is_equal("sichern_haengt")
	assert_int(_haengt_meldungen).is_equal(1)
	assert_int(_entschieden.size()).is_equal(1)
	assert_str(String(_entschieden[0].grund)).is_equal("sichern_haengt")
	assert_bool(_entschieden[0].angenommen).is_false()
	assert_int(_log.groesse()).is_equal(0)
	# Kern schreibt nicht mehr: kein weiteres Kommando, kein Platz beim Verstecken.
	assert_bool(_dienst.kommando_senden(_kommando()).angenommen).is_false()
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)).is_equal(1)
	_kern.sichtbarkeit_setzen(false)
	_kern.sichtbarkeit_setzen(true)
	assert_str(String(_kern.zustand())).is_equal("pausiert")
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)
	# Neuladen: Eintrag nie geschrieben, das Kommando wirkt nicht.
	assert_int(_neu_laden()).is_equal(0)


func test_eintrag_nach_der_frist_geschrieben_wirkt_erst_beim_neuladen() -> void:
	# AC-73: Der Eintrag steht beim Laden im Journal, obwohl die Antwort zu spät kam.
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	_frist.zeit_setzen(0)
	_dienst.kommando_senden(_kommando())
	_frist.zeit_setzen(FRIST_MS + 1)
	assert_str(String(_kern.zustand())).is_equal("pausiert")
	assert_int(_speicher.journal_anzahl()).is_equal(0)
	_speicher.ausliefern()
	assert_int(_speicher.journal_anzahl()).is_equal(1)
	assert_int(_log.groesse()).is_equal(0)
	assert_int(_entschieden.size()).is_equal(1)
	assert_str(String(_kern.zustand())).is_equal("pausiert")
	assert_int(_neu_laden()).is_equal(1)


func test_gegenprobe_antwortet_der_speicher_bleibt_der_kern_live() -> void:
	# AC-73 Gegenprobe
	_frist.zeit_setzen(0)
	var ergebnis: PruefErgebnis = _dienst.kommando_senden(_kommando())
	assert_bool(ergebnis.angenommen).is_true()
	_frist.zeit_setzen(FRIST_MS * 10)
	assert_str(String(_kern.zustand())).is_equal("live")
	assert_int(_haengt_meldungen).is_equal(0)
	assert_int(_neu_laden()).is_equal(1)


func test_auftrags_id_minus_eins_wird_von_der_frist_abgefangen() -> void:
	# Review-Punkt: Rückgabe -1 kollidierte mit dem Sentinel; jetzt endet das Warten nur durch Frist.
	var speicher: OhneAuftrag = OhneAuftrag.new()
	_weg = JournalWeg.new(speicher)
	assert_bool(_weg.wartet()).is_false()
	_weg.anhaengen(0, _kommando())
	assert_bool(_weg.wartet()).is_true()
	speicher.geschrieben.emit(-1, &"ok")
	assert_bool(_weg.wartet()).is_true()
	var frist: JournalFrist = JournalFrist.new(FRIST_MS, _kern.zustandsmaschine(), _weg)
	assert_bool(frist.offen()).is_false()
	_weg.haengt_setzen()
	assert_bool(_weg.haengt()).is_true()
	speicher.geschrieben.emit(1, &"ok")
	assert_bool(_weg.wartet()).is_true()


func test_minus_eins_laeuft_ueber_die_frist_in_sichern_haengt() -> void:
	var speicher: OhneAuftrag = OhneAuftrag.new()
	var systeme: Array[Fachsystem] = [Stub.new(&"wirtschaft")]
	var zeit: Spielzeit = _kern.spielzeit_zustand()
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), zeit, Fehlerzaehler.new(), systeme, 10)
	var weg: JournalWeg = JournalWeg.new(speicher)
	var dienst: KommandoDienst = KommandoDienst.new(systeme, lauf, zeit, Besitz.new(), KommandoLog.new(),
			Fehlerzaehler.new(), _kern.zustandsmaschine(), _sz.uhr, RUECKSTAND_MAX_S, weg)
	var frist: JournalFrist = JournalFrist.new(FRIST_MS, _kern.zustandsmaschine(), weg)
	frist.zeit_setzen(0)
	assert_bool(dienst.kommando_senden(_kommando()).offen).is_true()
	assert_bool(frist.offen()).is_true()
	frist.zeit_setzen(FRIST_MS + 1)
	assert_str(String(_kern.zustand())).is_equal("pausiert")
	assert_bool(weg.haengt()).is_true()


# --- AC-77 ---

func test_zielzeit_ohne_antwort_rechnet_nicht_und_pausiert_nach_der_frist() -> void:
	# AC-77 erster Fall
	_speicher.modus_setzen(FakeSpeicher.Aufruf.KLEIN, FakeSpeicher.Modus.NIE_ANTWORTEN)
	var spielzeit_vorher: int = _kern.spielzeit_s()
	_frist.zeit_setzen(0)
	_frist.klein_schreiben(&"zielzeit", 777)
	assert_bool(_frist.offen()).is_true()
	assert_int(_kern.spielzeit_s()).is_equal(spielzeit_vorher)
	_frist.zeit_setzen(FRIST_MS)
	assert_str(String(_kern.zustand())).is_equal("live")
	_frist.zeit_setzen(FRIST_MS + 1)
	assert_str(String(_kern.zustand())).is_equal("pausiert")
	assert_str(String(_kern.kern_status().grund)).is_equal("sichern_haengt")
	assert_bool(_frist.offen()).is_false()
	assert_int(_kern.spielzeit_s()).is_equal(spielzeit_vorher)
	assert_int(_speicher.klein_wert(&"zielzeit")).is_equal(-1)


func test_gescheiterter_kleiner_eintrag_geht_nach_sichern_haengt() -> void:
	# AC-77 / GDD Regel 17: scheitert das Schreiben, gilt dasselbe.
	_speicher.modus_setzen(FakeSpeicher.Aufruf.KLEIN, FakeSpeicher.Modus.SCHEITERN)
	_frist.klein_schreiben(&"zielzeit", 777)
	assert_str(String(_kern.zustand())).is_equal("pausiert")
	assert_str(String(_kern.kern_status().grund)).is_equal("sichern_haengt")


func test_bestaetigte_zielzeit_bleibt_nach_neuladen_ohne_neuen_platz() -> void:
	# AC-77 zweiter Fall (nur der Teil dieser Story: Bestätigung, Neuladen an derselben Zielzeit, kein Platz;
	# das Schließen des Fensters und der Hauptwert gehören den Stories 037 und 038).
	var bestaetigt: Array[StringName] = []
	_frist.klein_bestaetigt.connect(func(schluessel: StringName) -> void: bestaetigt.append(schluessel))
	_frist.klein_schreiben(&"zielzeit", 777)
	assert_int(bestaetigt.size()).is_equal(1)
	assert_bool(_frist.offen()).is_false()
	_frist.zeit_setzen(0)
	_frist.zeit_setzen(FRIST_MS * 10)
	assert_str(String(_kern.zustand())).is_equal("live")
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)
	var geladen: Array[LadeErgebnis] = []
	_speicher.geladen.connect(func(e: LadeErgebnis) -> void: geladen.append(e))
	_speicher.laden_starten(null)
	assert_int(geladen.size()).is_equal(1)
	assert_int(geladen[0].zielzeit).is_equal(777)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)


# --- AC-78 ---

func test_versteckter_tab_verbraucht_keine_frist() -> void:
	# AC-78: Die Frist zählt nur sichtbare Zeit.
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NIE_ANTWORTEN)
	_frist.zeit_setzen(0)
	_dienst.kommando_senden(_kommando())
	_kern.sichtbarkeit_setzen(false)
	_frist.zeit_setzen(60000)
	_frist.zeit_setzen(120000)
	assert_str(String(_kern.zustand())).is_equal("live")
	_kern.sichtbarkeit_setzen(true)
	_frist.zeit_setzen(121000)
	_frist.zeit_setzen(122000)
	assert_str(String(_kern.zustand())).is_equal("live")
	_frist.zeit_setzen(123000)
	assert_str(String(_kern.zustand())).is_equal("live")
	_frist.zeit_setzen(123001)
	assert_str(String(_kern.zustand())).is_equal("pausiert")


func test_bestaetigung_nach_wiedersichtbarwerden_wirkt_zuerst_dann_nachholen() -> void:
	# AC-78 erster Fall
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	var spielzeit_vorher: int = _kern.spielzeit_s()
	_frist.zeit_setzen(0)
	_dienst.kommando_senden(_kommando())
	_kern.sichtbarkeit_setzen(false)
	assert_str(String(_kern.zustand())).is_equal("live")
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)
	_sz.uhr.vorwaerts(RUECKSTAND_MAX_S + 100)
	_frist.zeit_setzen(50000)
	_kern.sichtbarkeit_setzen(true)
	assert_str(String(_kern.zustand())).is_equal("live")
	assert_int(_kern.spielzeit_s()).is_equal(spielzeit_vorher)
	assert_int(_log.groesse()).is_equal(0)
	_speicher.ausliefern()
	assert_int(_log.groesse()).is_equal(1)
	assert_int(_entschieden.size()).is_equal(1)
	assert_bool(_entschieden[0].angenommen).is_true()
	assert_int(_kern.spielzeit_s()).is_equal(spielzeit_vorher)
	assert_str(String(_kern.zustand())).is_equal("nachholen")


func test_bestaetigung_im_versteckten_tab_wirkt_und_pausiert_danach() -> void:
	# AC-78 zweiter Fall
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	_frist.zeit_setzen(0)
	_dienst.kommando_senden(_kommando())
	_kern.sichtbarkeit_setzen(false)
	assert_str(String(_kern.zustand())).is_equal("live")
	_speicher.ausliefern()
	assert_int(_log.groesse()).is_equal(1)
	assert_bool(_entschieden[0].angenommen).is_true()
	assert_str(String(_kern.zustand())).is_equal("pausiert")
	assert_str(String(_kern.kern_status().grund)).is_equal("")
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(1)
	assert_bool(_kern.zustandsmaschine().haengt()).is_false()


func test_gegenprobe_ohne_offenen_eintrag_pausiert_das_verstecken_sofort() -> void:
	_kern.sichtbarkeit_setzen(false)
	assert_str(String(_kern.zustand())).is_equal("pausiert")
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(1)
