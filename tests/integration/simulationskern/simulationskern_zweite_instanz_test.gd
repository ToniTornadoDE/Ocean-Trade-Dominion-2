## Story 031: Zweite Instanz und Generation (GDD Regel 26, Edge Cases „zweiter Tab“; ADR-0002 §4 und §6).
## Zwei Kern-Instanzen teilen sich einen [FakeSpeicher]; der Fake bildet die Atomarität des Wächters nach.
## Die Atomarität des echten Wächters belegt der Abbruchtest am iPhone im Spielstand-Epic.
extends GdUnitTestSuite

const ART: StringName = TestSystemKommandos.ART_B

var _sz: SzFabrik.SzAufbau
var _speicher_a: FakeSpeicher
var _speicher_b: FakeSpeicher
var _kern_a: Kern
var _kern_b: Kern


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_speicher_a = _sz.speicher
	_speicher_b = _speicher_a.teilen()
	_kern_a = _kern_bauen(_sz, _speicher_a)
	_kern_b = _kern_bauen(_sz, _speicher_b)
	# Jeder Tab beansprucht beim Laden seine Generation; B kommt danach und gewinnt.
	_speicher_a.laden_starten(_sz.regeln)


func _kern_bauen(sz: SzFabrik.SzAufbau, speicher: FakeSpeicher) -> Kern:
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, speicher, sz.regeln, null, KernEinstellungen.new())
	var text: String = FileAccess.get_file_as_string(SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)
	var block: Dictionary = (JSON.parse_string(text) as Dictionary)["klasse_b"] as Dictionary
	assert_bool(kern.klasse_b_uebernehmen(block)).is_true()
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft")}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	assert_bool(kern.starten()).is_true()
	kern.stand_uebernehmen(sz.uhr.jetzt_s())
	kern.zeit_pruefen()
	assert_str(String(kern.zustand())).is_equal("live")
	return kern


func _kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	return k


func _zweiter_laedt() -> void:
	_speicher_b.laden_starten(_sz.regeln)


# Gegenprobe: eine einzelne Instanz schreibt ohne Fehler.
func test_einzelne_instanz_schreibt_ohne_fehler() -> void:
	var ergebnis: PruefErgebnis = _kern_a.kommando_dienst().kommando_senden(_kommando())
	assert_bool(ergebnis.angenommen).is_true()
	assert_int(_speicher_a.journal_anzahl()).is_equal(1)
	assert_str(String(_kern_a.zustand())).is_equal("live")
	assert_str(String(_kern_a.kern_status().grund)).is_equal("")
	assert_bool(_kern_a.woanders_geoeffnet()).is_false()


# AC-45
func test_ac45_zweite_instanz_schreibt_nichts_geht_nach_pausiert_und_meldet_woanders() -> void:
	_zweiter_laedt()
	assert_int(_speicher_b.generation()).is_greater(_speicher_a.generation())
	var platz_vorher: int = _speicher_a.platz_nummer(&"A") + _speicher_a.platz_nummer(&"B")
	var ergebnis: PruefErgebnis = _kern_a.kommando_dienst().kommando_senden(_kommando())
	assert_bool(ergebnis.angenommen).is_false()
	assert_str(String(_kern_a.zustand())).is_equal("pausiert")
	assert_str(String(_kern_a.kern_status().grund)).is_equal("woanders_geoeffnet")
	assert_bool(_kern_a.woanders_geoeffnet()).is_true()
	assert_int(_speicher_a.journal_anzahl()).is_equal(0)
	# Weitere Versuche schreiben nichts mehr: kein Journal-, Platz- oder Klein-Aufruf.
	var journal_aufrufe: int = _speicher_a.aufrufe(FakeSpeicher.Aufruf.JOURNAL)
	var klein_aufrufe: int = _speicher_a.aufrufe(FakeSpeicher.Aufruf.KLEIN)
	var platz_aufrufe: int = _speicher_a.aufrufe(FakeSpeicher.Aufruf.PLATZ)
	_kern_a.kommando_dienst().kommando_senden(_kommando())
	_kern_a.sichtbarkeit_setzen(false)
	_kern_a.sichtbarkeit_setzen(true)
	assert_int(_speicher_a.aufrufe(FakeSpeicher.Aufruf.JOURNAL)).is_equal(journal_aufrufe)
	assert_int(_speicher_a.aufrufe(FakeSpeicher.Aufruf.KLEIN)).is_equal(klein_aufrufe)
	assert_int(_speicher_a.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(platz_aufrufe)
	assert_int(_speicher_a.platz_nummer(&"A") + _speicher_a.platz_nummer(&"B")).is_equal(platz_vorher)
	# Nur Neuladen verlässt Pausiert: Sichtbarkeit und Uhr ändern nichts.
	assert_str(String(_kern_a.zustand())).is_equal("pausiert")
	assert_str(String(_kern_a.kern_status().grund)).is_equal("woanders_geoeffnet")


# AC-45: das Verstecken schreibt Platz und Klein-Eintrag; auch diese Schreibwege melden „woanders“.
func test_ac45_sicherung_beim_verstecken_meldet_woanders() -> void:
	_zweiter_laedt()
	_kern_a.sichtbarkeit_setzen(false)
	assert_bool(_kern_a.woanders_geoeffnet()).is_true()
	assert_str(String(_kern_a.zustand())).is_equal("pausiert")
	assert_str(String(_kern_a.kern_status().grund)).is_equal("woanders_geoeffnet")
	_kern_a.sichtbarkeit_setzen(true)
	assert_str(String(_kern_a.zustand())).is_equal("pausiert")


# AC-66
func test_ac66_hoehere_generation_steht_vor_dem_lesen_fest_und_erste_lehnt_ab() -> void:
	var erstes: PruefErgebnis = _kern_a.kommando_dienst().kommando_senden(_kommando())
	assert_bool(erstes.angenommen).is_true()
	var gen_a: int = _speicher_a.generation()
	# Der zweite Tab beansprucht seine Generation, bevor er etwas liest (Fake: im selben Aufruf).
	_zweiter_laedt()
	assert_int(_speicher_a.gespeicherte_generation()).is_equal(_speicher_b.generation())
	assert_int(_speicher_b.generation()).is_greater(gen_a)
	var zweites: PruefErgebnis = _kern_a.kommando_dienst().kommando_senden(_kommando())
	assert_bool(zweites.angenommen).is_false()
	assert_str(String(zweites.grund)).is_equal(String(KommandoDienst.GRUND_NICHT_GESICHERT))
	# Kein doppelter Log-Index: nur der Eintrag der ersten Generation steht im Journal.
	var indizes: Array[int] = _speicher_a.journal_log_indizes()
	assert_array(indizes).is_equal([0])
	assert_array(_speicher_a.journal_generationen()).is_equal([gen_a])


# AC-66: ein Eintrag unter der journal_basis des Platzes wird nicht wiedergegeben.
func test_ac66_eintrag_unter_journal_basis_wird_nicht_wiedergegeben() -> void:
	assert_bool(_kern_a.kommando_dienst().kommando_senden(_kommando()).angenommen).is_true()
	_zweiter_laedt()
	var gen_a: int = _speicher_a.journal_generationen()[0]
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		JournalWiedergabe.Eintrag.aus_kommando(0, gen_a, _speicher_a.journal_kommando(0))]
	var basis: int = JournalWiedergabe.basis_berechnen(_speicher_b.generation(), [])
	assert_int(basis).is_greater(gen_a)
	assert_int(JournalWiedergabe.auswaehlen(eintraege, 0, basis).size()).is_equal(0)
	# Gegenprobe: mit journal_basis der Eintragsgeneration gilt er.
	assert_int(JournalWiedergabe.auswaehlen(eintraege, 0, gen_a).size()).is_equal(1)
