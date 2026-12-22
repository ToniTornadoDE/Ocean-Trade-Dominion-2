## Prüft die Prüfketten von `takt_setzen` und `linie_aufloesen` am echten Kern (Liniennetz Story 010,
## ADR-0005 §4, TR-liniennetz-004 und 005): Wirkungsfreiheit von `kommando_pruefen`, Phase 255,
## gleicher Weg für KI-Kommandos und die wiederholte Prüfung in `kommando_anwenden`.
## Der Kern hält keinen eigenen Zufallszustand (Story spielstand/030); einen Zufallsindex gibt es
## daher nicht zu vergleichen.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")
const SchiffeFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/schiffe_api_fake.gd")
const STUFEN_R1: Array[int] = [86400, 43200, 28800, 21600]
## Linie des Spielers, aktiv, Stufe 3.
const L_SPIELER: int = 8388608
## Zweite Linie des Spielers, aufgelöst.
const L_AUFGELOEST: int = 8388609
## Linie der KI (Besitzer 2), aktiv, Stufe 3.
const L_KI: int = 20971520
## Nie vergebene Kennung.
const L_UNBEKANNT: int = 8388700


## Stand der Größen, die ein abgelehntes Kommando nicht ändern darf.
class Stand extends RefCounted:
	var pruefsumme: String = ""
	var fehler: int = 0
	var log_laenge: int = 0
	var naechster_eingriff: int = 0
	var journal: int = 0


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _haus: Liniennetz
var _fracht: FrachtFake
var _schiffe: SchiffeFake


func before_test() -> void:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN_R1, 4, 12, 6, 250)
	assert_bool(p.ok()).is_true()
	_haus = Liniennetz.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	_kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	_kern.nachhol_sicherung_setzen(klasse_b[&"nachhol_sicherung_s"] as int)
	_kern.ereignisse_je_sekunde_setzen(7000)
	_fracht = FrachtFake.new()
	_kern.api_anmelden(&"fracht", &"FrachtApi", _fracht)
	_schiffe = SchiffeFake.new()
	_kern.api_anmelden(&"schiffe", &"SchiffeApi", _schiffe)
	var vorgaben: Dictionary = {&"liniennetz": _haus, _sz.termine.schluessel(): _sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	assert_object(_kern.kommando_dienst()).is_not_null()
	_linie(L_SPIELER, SPIELER, Linie.Status.AKTIV)
	_linie(L_AUFGELOEST, SPIELER, Linie.Status.AUFGELOEST)
	_linie(L_KI, KI, Linie.Status.AKTIV)


func _linie(quelle: int, besitzer: int, status: Linie.Status) -> void:
	var l: Linie = Linie.new(quelle, besitzer, [1, 2] as Array[int], 3)
	l.status = status
	_haus.zustand().setzen(l)


func _kommando(art: StringName, besitzer: int, linie: int, stufe: int = -1) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = besitzer
	k.nutzdaten[Liniennetz.NUTZ_LINIE] = linie
	if art == Liniennetz.ART_TAKT_SETZEN:
		k.nutzdaten[Liniennetz.NUTZ_STUFE] = stufe
	return k


func _stand() -> Stand:
	var s: Stand = Stand.new()
	var summe: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(_kern.abschnitte_schreiben())
	assert_bool(summe.ok).is_true()
	s.pruefsumme = summe.als_text()
	s.fehler = _kern.fehler_wert()
	s.log_laenge = _kern._log.groesse()
	s.naechster_eingriff = _kern.besitz().naechster_eingriff()
	s.journal = _sz.speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)
	return s


func _gleich(vorher: Stand, nachher: Stand) -> void:
	assert_str(nachher.pruefsumme).is_equal(vorher.pruefsumme)
	assert_int(nachher.fehler).is_equal(vorher.fehler)
	assert_int(nachher.log_laenge).is_equal(vorher.log_laenge)
	assert_int(nachher.naechster_eingriff).is_equal(vorher.naechster_eingriff)
	assert_int(nachher.journal).is_equal(vorher.journal)


# Alle Gründe der Ketten mit je einem Kommando, das ihn auslöst; ein neuer Grund in `GRUENDE`
# ohne Eintrag hier lässt den Vollständigkeitstest scheitern. Dazu je ein gültiges Kommando.
func _faelle() -> Array[Dictionary]:
	var t: StringName = Liniennetz.ART_TAKT_SETZEN
	var a: StringName = Liniennetz.ART_LINIE_AUFLOESEN
	return [
		{&"grund": &"linie_unbekannt", &"k": _kommando(t, SPIELER, L_UNBEKANNT, 1)},
		{&"grund": &"linie_unbekannt", &"k": _kommando(a, SPIELER, L_UNBEKANNT)},
		{&"grund": &"nicht_besitzer", &"k": _kommando(t, SPIELER, L_KI, 1)},
		{&"grund": &"nicht_besitzer", &"k": _kommando(a, SPIELER, L_KI)},
		{&"grund": &"linie_aufgeloest", &"k": _kommando(t, SPIELER, L_AUFGELOEST, 1)},
		{&"grund": &"linie_aufgeloest", &"k": _kommando(a, SPIELER, L_AUFGELOEST)},
		{&"grund": &"takt_ungueltig", &"k": _kommando(t, SPIELER, L_SPIELER, 9)},
		{&"grund": &"takt_unveraendert", &"k": _kommando(t, SPIELER, L_SPIELER, 3)},
		{&"grund": &"", &"k": _kommando(t, SPIELER, L_SPIELER, 1)},
		{&"grund": &"", &"k": _kommando(a, SPIELER, L_SPIELER)},
		{&"grund": &"", &"k": _kommando(t, KI, L_KI, 1)},
		{&"grund": &"", &"k": _kommando(a, KI, L_KI)},
	]


func test_alle_gruende_der_ketten_haben_einen_fall() -> void:
	var gedeckt: Array[StringName] = []
	for fall: Dictionary in _faelle():
		gedeckt.append(fall[&"grund"] as StringName)
	var alle: Array[StringName] = []
	alle.append_array(TaktSetzenPruefung.GRUENDE)
	alle.append_array(LinieAufloesenPruefung.GRUENDE)
	for grund: StringName in alle:
		assert_bool(gedeckt.has(grund)).override_failure_message("Grund ohne Fall: %s" % grund).is_true()


# AC-1: Prüfsumme (mit E), E, Log-Länge, Zähler und Journal bleiben bei jedem Prüfaufruf gleich.
func test_ac1_kommando_pruefen_aendert_nichts() -> void:
	for fall: Dictionary in _faelle():
		var vorher: Stand = _stand()
		var kommando: Kommando = fall[&"k"] as Kommando
		var ergebnis: PruefErgebnis = _kern.kommando_dienst().kommando_pruefen(kommando)
		assert_str(String(ergebnis.grund)).is_equal(String(fall[&"grund"]))
		assert_bool(ergebnis.angenommen).is_equal(fall[&"grund"] == &"")
		_gleich(vorher, _stand())
		var direkt: PruefErgebnis = _haus.kommando_pruefen(kommando)
		assert_str(String(direkt.grund)).is_equal(String(fall[&"grund"]))
		_gleich(vorher, _stand())


# AC-1: ein abgelehntes Senden lässt dieselben Größen unverändert.
func test_ac1_abgelehntes_senden_aendert_nichts() -> void:
	for fall: Dictionary in _faelle():
		if fall[&"grund"] != &"":
			var vorher: Stand = _stand()
			var ergebnis: PruefErgebnis = _kern.kommando_dienst().kommando_senden(fall[&"k"] as Kommando)
			assert_bool(ergebnis.angenommen).is_false()
			_gleich(vorher, _stand())


func test_kommandos_tragen_namen_nicht_nummern() -> void:
	var k: Kommando = _kommando(Liniennetz.ART_TAKT_SETZEN, SPIELER, L_SPIELER, 1)
	assert_bool(_kern.kommando_dienst().kommando_senden(k).angenommen).is_true()
	var eintrag: Kommando = _kern._log.eintrag(_kern._log.groesse() - 1)
	assert_int(typeof(eintrag.art)).is_equal(TYPE_STRING_NAME)
	assert_str(String(eintrag.art)).is_equal("takt_setzen")
	assert_int(eintrag.nutzdaten[Liniennetz.NUTZ_LINIE] as int).is_equal(L_SPIELER)


# AC-2: angenommen wirkt `takt_setzen` erst in Phase 255 am Ende der Sekunde.
func test_ac2_takt_setzen_wirkt_erst_in_phase_255() -> void:
	var k: Kommando = _kommando(Liniennetz.ART_TAKT_SETZEN, SPIELER, L_SPIELER, 1)
	var ergebnis: PruefErgebnis = _kern.kommando_dienst().kommando_senden(k)
	assert_bool(ergebnis.angenommen).is_true()
	assert_int(_haus.zustand().linie(L_SPIELER).takt_stufe).is_equal(3)
	_kern._lauf.bis(_kern.spielzeit_s())
	assert_int(_haus.zustand().linie(L_SPIELER).takt_stufe).is_equal(1)
	assert_int(_kern.fehler_wert()).is_equal(0)


func test_ac2_linie_aufloesen_wirkt_in_phase_255() -> void:
	var k: Kommando = _kommando(Liniennetz.ART_LINIE_AUFLOESEN, SPIELER, L_SPIELER)
	assert_bool(_kern.kommando_dienst().kommando_senden(k).angenommen).is_true()
	assert_int(_haus.zustand().linie(L_SPIELER).status).is_equal(Linie.Status.AKTIV)
	_kern._lauf.bis(_kern.spielzeit_s())
	assert_int(_haus.zustand().linie(L_SPIELER).status).is_equal(Linie.Status.AUFGELOEST)


# AC-3: KI-Kommando, gleiche Kette, ohne Eingriffs-ID und ohne Journal-Eintrag.
func test_ac3_ki_kommando_gleiche_kette_ohne_journal() -> void:
	var journal: int = _sz.speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)
	var abgelehnt: PruefErgebnis = _kern.kommando_dienst().kommando_senden(
			_kommando(Liniennetz.ART_TAKT_SETZEN, KI, L_KI, 3))
	assert_str(String(abgelehnt.grund)).is_equal("takt_unveraendert")
	var k: Kommando = _kommando(Liniennetz.ART_TAKT_SETZEN, KI, L_KI, 1)
	var ergebnis: PruefErgebnis = _kern.kommando_dienst().kommando_senden(k)
	assert_bool(ergebnis.angenommen).is_true()
	assert_int(ergebnis.eingriff_id).is_equal(0)
	assert_int(_kern._log.eintrag(ergebnis.log_index).eingriff_id).is_equal(0)
	assert_int(_sz.speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)).is_equal(journal)
	_kern._lauf.bis(_kern.spielzeit_s())
	assert_int(_haus.zustand().linie(L_KI).takt_stufe).is_equal(1)


func _liniennetz_von(fork: KernFork) -> Liniennetz:
	for system: Fachsystem in fork.systeme():
		if system is Liniennetz:
			return system as Liniennetz
	return null


# GDD Kern Regel 13, AC-21: Live wirkt das erste Kommando, bevor der Dienst das zweite derselben Sekunde prüft
# (Story simulationskern/077). Das zweite wird deshalb schon beim Senden mit seinem Grund abgelehnt.
func test_ac4_zweites_kommando_des_spielers_wird_live_abgelehnt() -> void:
	var s: StringName = Liniennetz.ART_TAKT_SETZEN
	var sekunde: int = _kern.spielzeit_s()
	var e: int = _kern.fehler_wert()
	assert_bool(_kern.kommando_dienst().kommando_senden(_kommando(s, SPIELER, L_SPIELER, 1)).angenommen).is_true()
	var zweites: PruefErgebnis = _kern.kommando_dienst().kommando_senden(_kommando(s, SPIELER, L_SPIELER, 1))
	assert_bool(zweites.angenommen).is_false()
	assert_str(String(zweites.grund)).is_equal("takt_unveraendert")
	_kern._lauf.bis(_kern.spielzeit_s())
	assert_int(_kern.spielzeit_s()).is_equal(sekunde)
	assert_int(_haus.zustand().linie(L_SPIELER).takt_stufe).is_equal(1)
	assert_int(_kern.fehler_wert()).is_equal(e)


# AC-4: zwei angenommene Kommandos gegen denselben Zustand; die wiederholte Prüfung in Phase 255 lehnt das zweite ab.
# Ein Fork rechnet beim Senden nichts voraus, dort sind zwei solche Annahmen möglich.
func test_ac4_zweites_kommando_des_spielers_zaehlt_e() -> void:
	var s: StringName = Liniennetz.ART_TAKT_SETZEN
	var fork: KernFork = _kern.fork(&"probe", KernFork.KEIN_ERSATZ)
	assert_bool(fork.kommandos.kommando_senden(_kommando(s, SPIELER, L_SPIELER, 1)).angenommen).is_true()
	assert_bool(fork.kommandos.kommando_senden(_kommando(s, SPIELER, L_SPIELER, 1)).angenommen).is_true()
	var e: int = fork.fehler_wert()
	fork.bis(fork.spielzeit_s())
	assert_int(_liniennetz_von(fork).zustand().linie(L_SPIELER).takt_stufe).is_equal(1)
	assert_int(fork.fehler_wert()).is_equal(e + 1)


func test_ac4_zweites_kommando_der_ki_zaehlt_kein_e() -> void:
	var s: StringName = Liniennetz.ART_TAKT_SETZEN
	assert_bool(_kern.kommando_dienst().kommando_senden(_kommando(s, KI, L_KI, 1)).angenommen).is_true()
	assert_bool(_kern.kommando_dienst().kommando_senden(_kommando(s, KI, L_KI, 1)).angenommen).is_true()
	var e: int = _kern.fehler_wert()
	_kern._lauf.bis(_kern.spielzeit_s())
	assert_int(_haus.zustand().linie(L_KI).takt_stufe).is_equal(1)
	assert_int(_kern.fehler_wert()).is_equal(e)


func test_ac4_zweites_aufloesen_wird_live_abgelehnt() -> void:
	var a: StringName = Liniennetz.ART_LINIE_AUFLOESEN
	var e: int = _kern.fehler_wert()
	assert_bool(_kern.kommando_dienst().kommando_senden(_kommando(a, SPIELER, L_SPIELER)).angenommen).is_true()
	var zweites: PruefErgebnis = _kern.kommando_dienst().kommando_senden(_kommando(a, SPIELER, L_SPIELER))
	assert_bool(zweites.angenommen).is_false()
	assert_str(String(zweites.grund)).is_equal("linie_aufgeloest")
	_kern._lauf.bis(_kern.spielzeit_s())
	assert_int(_haus.zustand().linie(L_SPIELER).status).is_equal(Linie.Status.AUFGELOEST)
	assert_int(_kern.fehler_wert()).is_equal(e)
	assert_array(_schiffe.aufgeloest).is_equal([L_SPIELER])
	assert_array(_fracht.aufgeloest).is_equal([L_SPIELER])


func test_ac4_zweimal_aufloesen_je_art_belegt() -> void:
	var a: StringName = Liniennetz.ART_LINIE_AUFLOESEN
	var fork: KernFork = _kern.fork(&"probe", KernFork.KEIN_ERSATZ)
	assert_bool(fork.kommandos.kommando_senden(_kommando(a, SPIELER, L_SPIELER)).angenommen).is_true()
	assert_bool(fork.kommandos.kommando_senden(_kommando(a, SPIELER, L_SPIELER)).angenommen).is_true()
	var e: int = fork.fehler_wert()
	fork.bis(fork.spielzeit_s())
	assert_int(_liniennetz_von(fork).zustand().linie(L_SPIELER).status).is_equal(Linie.Status.AUFGELOEST)
	assert_int(fork.fehler_wert()).is_equal(e + 1)
	# Die Wirkung meldet je genau einmal, Schiffe zuerst (Story 012, AC-B1); das zweite Kommando
	# scheitert an der wiederholten Prüfkette und meldet nichts.
	assert_array(_schiffe.aufgeloest).is_equal([L_SPIELER])
	assert_array(_fracht.aufgeloest).is_equal([L_SPIELER])
