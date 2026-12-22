## Story 051: Der [Kern] verdrahtet [JournalWeg], [JournalFrist] und [GruendungAblauf] selbst
## (ADR-0001 Entscheidung 7, ADR-0003 §6; GDD Regeln 11, 17 und 26). AC-5 (Spielstand) liegt bei
## `spielstand/story-020`/`031` und ist hier nicht geprüft.
extends GdUnitTestSuite

const ART: StringName = TestSystemKommandos.ART_B
const SEED: int = 20261213
## Klasse-B-Datei mit anderem journal_frist_ms (sonst gleich kern_regeln.json).
const FRIST_ANDERS: String = "kern_regeln_frist_anders.json"

## Schreibt den Startzustand aus Seed und Heimathafen.
class SeedSystem extends TestSystemBasis:
	func startzustand_anlegen(gruendung: Gruendung, _lesesichten: LesesichtRegister) -> void:
		zustandswert = gruendung.welt_seed % 1000003 + gruendung.heimathafen

var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _kommandos: TestSystemKommandos


func before_test() -> void:
	_sz = _bauen(SzFabrik.KERN_REGELN)


# [param bild_max_ms] über 0 setzt den Höchstwert je Bild vor dem Start, also bevor der Kern seine Frist baut.
func _bauen(klasse_b_datei: String, bild_max_ms: int = 0) -> SzFabrik.SzAufbau:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	aufbau.kern = Kern.new(aufbau.uhr, aufbau.scheibe, aufbau.speicher, aufbau.regeln, null,
			KernEinstellungen.new())
	# Der Test reicht den Block der Datei als Text weiter; den Fristwert liest der Kern selbst.
	var block: Dictionary = _json_block(klasse_b_datei)
	assert_bool(aufbau.kern.klasse_b_uebernehmen(block)).is_true()
	if bild_max_ms > 0:
		aufbau.kern.frist_bild_max_setzen(bild_max_ms)
	_kommandos = TestSystemKommandos.new(&"wirtschaft")
	var vorgaben: Dictionary = {&"wirtschaft": _kommandos, &"schiffe": SeedSystem.new(&"schiffe")}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		aufbau.kern.modul_registrieren(system)
	assert_bool(aufbau.kern.starten()).is_true()
	_kern = aufbau.kern
	return aufbau


func _json_block(datei: String) -> Dictionary:
	var text: String = FileAccess.get_file_as_string(SzFabrik.FIXTURE_ORDNER + datei)
	var daten: Dictionary = JSON.parse_string(text) as Dictionary
	return daten["klasse_b"] as Dictionary


func _live() -> void:
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal("live")


func _frist_ms(datei: String) -> int:
	return SzFabrik.klasse_b_lesen(datei)[&"journal_frist_ms"]


func _gruendung(welt_seed: int = SEED) -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 3
	g.welt_seed = welt_seed
	return g


func _spieler_kommando(zeit_s: int = 0) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = zeit_s
	return k


func _summe() -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(_kern.abschnitte_schreiben())
	assert_bool(e.ok).is_true()
	return e.als_text()


# AC-1
func test_ac1_kern_liest_frist_aus_klasse_b_und_verdrahtet_journal() -> void:
	_live()
	var frist: int = _frist_ms(SzFabrik.KERN_REGELN)
	_sz.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NIE_ANTWORTEN)
	_kern.sichtbare_zeit_setzen(0)
	var ergebnis: PruefErgebnis = _kern.kommando_dienst().kommando_senden(_spieler_kommando())
	assert_bool(ergebnis.offen).is_true()
	_kern.sichtbare_zeit_setzen(frist)
	assert_bool(_kern.zustandsmaschine().haengt()).is_false()
	_kern.sichtbare_zeit_setzen(frist + 1)
	assert_bool(_kern.zustandsmaschine().haengt()).is_true()


# AC-1 Gegenprobe: andere Klasse-B-Datei, andere Frist, gleiche Prüfsumme und Regeldaten-Version.
func test_ac1_andere_klasse_b_datei_aendert_die_frist() -> void:
	var b: SzFabrik.SzAufbau = _bauen(FRIST_ANDERS)
	var andere: int = _frist_ms(FRIST_ANDERS)
	var standard: int = _frist_ms(SzFabrik.KERN_REGELN)
	assert_int(andere).is_not_equal(standard)
	b.kern.stand_uebernehmen(b.uhr.jetzt_s())
	b.kern.zeit_pruefen()
	b.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NIE_ANTWORTEN)
	b.kern.sichtbare_zeit_setzen(0)
	assert_bool(b.kern.kommando_dienst().kommando_senden(_spieler_kommando()).offen).is_true()
	# Die Standardfrist reicht nicht: die andere Datei hat die längere.
	b.kern.sichtbare_zeit_setzen(standard + 1)
	assert_bool(b.kern.zustandsmaschine().haengt()).is_false()
	b.kern.sichtbare_zeit_setzen(andere + 1)
	assert_bool(b.kern.zustandsmaschine().haengt()).is_true()
	assert_str(_summe_von(b.kern)).is_equal(_summe_von(_bauen(SzFabrik.KERN_REGELN).kern))
	assert_int(b.regeln.version()).is_equal(_sz.regeln.version())


# GDD AC-73, ADR-0003 §6 Nachtrag „Lange Bilder“ (2026-12-22): Der Kern gibt den Höchstwert je Bild an seine Frist, ob er
# vor oder nach ihrem Bau gesetzt wird. Bilder von 700 ms zählen mit 100 ms.
func test_frist_bild_max_kuerzt_lange_bilder_vor_und_nach_dem_bau_der_frist() -> void:
	var bild_max_ms: int = 100
	var bilder: int = _frist_ms(SzFabrik.KERN_REGELN) / bild_max_ms
	for vor_dem_bau: bool in [true, false]:
		# Arrange
		_sz = _bauen(SzFabrik.KERN_REGELN, bild_max_ms if vor_dem_bau else 0)
		if not vor_dem_bau:
			_kern.frist_bild_max_setzen(bild_max_ms)
		_live()
		_sz.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NIE_ANTWORTEN)
		_kern.sichtbare_zeit_setzen(0)
		assert_bool(_kern.kommando_dienst().kommando_senden(_spieler_kommando()).offen).is_true()

		# Act / Assert
		for i: int in range(1, bilder + 1):
			_kern.sichtbare_zeit_setzen(i * 700)
		assert_bool(_kern.zustandsmaschine().haengt()).is_false()
		_kern.sichtbare_zeit_setzen((bilder + 1) * 700)
		assert_bool(_kern.zustandsmaschine().haengt()).is_true()


func _summe_von(kern: Kern) -> String:
	return Pruefsumme.ueber_abschnitte(kern.abschnitte_schreiben()).als_text()


func test_ac1_klasse_b_ohne_frist_ist_startfehler() -> void:
	var kern: Kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	assert_bool(kern.klasse_b_uebernehmen({"live_rueckstand_max_s": "5"})).is_false()
	assert_bool(kern.klasse_b_uebernehmen({"journal_frist_ms": "2.5"})).is_false()
	assert_str(kern.startfehler()).is_not_empty()


# AC-2
func test_ac2_nie_beantworteter_eintrag_fuehrt_nach_frist_in_sichern_haengt() -> void:
	_live()
	_sz.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NIE_ANTWORTEN)
	_kern.sichtbare_zeit_setzen(100)
	_kern.kommando_dienst().kommando_senden(_spieler_kommando())
	_kern.sichtbare_zeit_setzen(100 + _frist_ms(SzFabrik.KERN_REGELN) + 1)
	assert_str(String(_kern.zustand())).is_equal("pausiert")
	assert_str(String(_kern.kern_status().grund)).is_equal("sichern_haengt")


# AC-3
func test_ac3_gruenden_setzt_teile_zurueck() -> void:
	_live()
	_kern.fehler_melden(&"test", 1)
	assert_int(_kern.fehler_wert()).is_equal(1)
	assert_bool(_kern.kommando_dienst().kommando_senden(_spieler_kommando()).angenommen).is_true()
	assert_int(_sz.speicher.journal_log_indizes()[-1]).is_equal(0)
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	assert_int(_kern.fehler_wert()).is_equal(0)
	assert_str(String(_kern.zustand())).is_equal("live")
	assert_int(_kern.spielzeit_s()).is_equal(_sz.uhr.jetzt_s())
	# Die neue Welt hat ein leeres Log: der erste Eintrag trägt wieder den Index 0.
	assert_bool(_kern.kommando_dienst().kommando_senden(_spieler_kommando()).angenommen).is_true()
	assert_int(_sz.speicher.journal_log_indizes()[-1]).is_equal(0)
	# Der alte Eintrag bleibt liegen, trägt aber eine kleinere Generation und wird nie wiedergegeben.
	var generationen: Array[int] = _sz.speicher.journal_generationen()
	assert_int(generationen.max()).is_greater(generationen.min())


# AC-3
func test_ac3_zwei_gruendungen_mit_gleichem_seed_gleiche_summe() -> void:
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	var erste: String = _summe()
	var b: SzFabrik.SzAufbau = _bauen(SzFabrik.KERN_REGELN)
	_kern = b.kern
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	assert_str(_summe()).is_equal(erste)
	var c: SzFabrik.SzAufbau = _bauen(SzFabrik.KERN_REGELN)
	assert_int(c.kern.welt_gruenden(_gruendung(7))).is_greater_equal(0)
	assert_str(_summe_von(c.kern)).is_not_equal(erste)


# AC-3: höchstens eine Gründung ist offen.
func test_ac3_zweite_gruendung_bei_offener_liefert_minus_eins() -> void:
	_sz.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	var vorher: String = _summe()
	assert_int(_kern.welt_gruenden(_gruendung(7))).is_equal(-1)
	assert_str(_summe()).is_equal(vorher)


# AC-4
func test_ac4_kommando_vor_der_gruendung_wirkt_nie() -> void:
	_live()
	var vorher: int = _kommandos.zustandswert
	var dienst: KommandoDienst = _kern.kommando_dienst()
	assert_bool(dienst.kommando_senden(_spieler_kommando(10)).angenommen).is_true()
	_kern.welt_gruenden(_gruendung())
	_sz.speicher.ausliefern()
	assert_str(String(_kern.zustand())).is_equal("live")
	var danach: int = _kommandos.zustandswert
	_kern.spielzeit_zustand().uebernehmen(_kern.spielzeit_s() + 100)
	_kern.auf_zielzeit_vorruecken()
	assert_int(_kommandos.zustandswert).is_equal(danach)
	assert_int(vorher).is_not_equal(-1)


# AC-4: Auch bei stehen gebliebener Warteschlange wirkt ein Kommando der alten Welt nie.
func test_ac4_kommandos_leeren_verhindert_wirkung() -> void:
	var system: TestSystemKommandos = TestSystemKommandos.new(&"wirtschaft")
	var systeme: Array[Fachsystem] = [system]
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), Spielzeit.new(0), fehler, systeme, 100)
	var kommando: Kommando = _spieler_kommando(10)
	assert_bool(lauf.kommando_einreihen(kommando, 0)).is_true()
	lauf.kommandos_leeren()
	var wert: int = system.zustandswert
	lauf.bis(20)
	assert_int(system.zustandswert).is_equal(wert)


# AC-6
func test_ac6_gruendung_aus_sichern_haengt_ist_ein_neuer_kern() -> void:
	_live()
	_sz.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	_kern.sichtbare_zeit_setzen(0)
	_kern.kommando_dienst().kommando_senden(_spieler_kommando())
	_kern.sichtbare_zeit_setzen(_frist_ms(SzFabrik.KERN_REGELN) + 1)
	assert_bool(_kern.zustandsmaschine().haengt()).is_true()
	# Ohne Gründung verlässt nichts den Zustand.
	_kern.sichtbarkeit_setzen(true)
	assert_bool(_kern.zustandsmaschine().haengt()).is_true()
	_sz.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	var id: int = _kern.welt_gruenden(_gruendung())
	assert_int(id).is_greater_equal(0)
	assert_bool(_kern.zustandsmaschine().haengt()).is_false()
	assert_str(String(_kern.kern_status().grund)).is_equal("gruendung")
	assert_str(String(_kern.zustand())).is_equal("laden")
	# Bestätigtes welt_anlegen und die späte Antwort auf den alten Eintrag kommen zusammen.
	_sz.speicher.ausliefern()
	assert_str(String(_kern.zustand())).is_equal("live")
	assert_str(String(_kern.kern_status().grund)).is_equal("")
	# Späte Antwort auf den alten Eintrag zählt nicht.
	_kern.sichtbare_zeit_setzen(1000000)
	assert_bool(_kern.zustandsmaschine().haengt()).is_false()
	assert_str(String(_kern.zustand())).is_equal("live")
