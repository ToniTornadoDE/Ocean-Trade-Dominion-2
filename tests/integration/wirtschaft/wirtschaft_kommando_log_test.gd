## Prüfketten wirkungsfrei, Kommando-Log und Journal mit Namen am echten Kern (Wirtschaft Story 013,
## GDD AC-17 und AC-18, ADR-0005 §4, §8, §13, ADR-0002 Journal, Befund K1). Dazu AC-B1: E bei einer
## Ablehnung zählt nur für den Spieler, ein Kontrollverlauf zählt es nie, in Wirtschaft und Liniennetz.
## Liniennetz-Code wird nur getestet, nicht geändert.
extends GdUnitTestSuite

const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const KI: int = 2
const KLASSE: int = 1
## Betrag, den ein Schiff der Klasse 1 als Rahmen trägt (Fixture RegeldatenWa0, WeltdatenW1).
const RAHMEN_EIN_SCHIFF: int = 3_600_000
const T_KONTROLLE: int = 100
const L_UNBEKANNT: int = 8388700
const STUFEN_R1: Array[int] = [86400, 43200, 28800, 21600]


## Ein echter Kern mit Wirtschaft an ihrer Stelle, Journal und Fake-Speicher.
class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var wirtschaft: Wirtschaft
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)


## Vorgang vor und nach einem Aufruf, der nichts ändern darf.
class Stand extends RefCounted:
	var pruefsumme: String = ""
	var fehler: int = 0
	var log_laenge: int = 0
	var naechster_eingriff: int = 0
	var journal: int = 0
	var schlange: int = 0
	var naechster_log_index: int = 0


func _aufbau(schiffe: int = 0) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var text: String = FileAccess.get_file_as_string(SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)
	var block: Dictionary = (JSON.parse_string(text) as Dictionary)["klasse_b"] as Dictionary
	assert_bool(a.kern.klasse_b_uebernehmen(block)).is_true()
	var werte: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	a.kern.rueckstand_max_setzen(werte[&"live_rueckstand_max_s"] as int)
	a.kern.nachhol_sicherung_setzen(werte[&"nachhol_sicherung_s"] as int)
	a.kern.ereignisse_je_sekunde_setzen(7000)
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	if schiffe > 0:
		flotte.flotte_setzen(SPIELER, KLASSE, schiffe)
		flotte.flotte_setzen(KI, KLASSE, schiffe)
	var besitzer: Array[int] = [SPIELER, KI]
	a.wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), WeltdatenW1.new(),
			flotte, besitzer)
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"wirtschaft": a.wirtschaft}):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	a.wirtschaft.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	a.kern.stand_uebernehmen(a.sz.uhr.jetzt_s())
	a.kern.zeit_pruefen()
	assert_str(String(a.kern.zustand())).is_equal("live")
	assert_object(a.kern.kommando_dienst()).is_not_null()
	return a


func _kommando(art: StringName, besitzer: int, betrag: Variant) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = besitzer
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: betrag}
	return k


func _stand(a: Aufbau) -> Stand:
	var s: Stand = Stand.new()
	var summe: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(a.kern.abschnitte_schreiben())
	assert_bool(summe.ok).is_true()
	s.pruefsumme = summe.als_text()
	s.fehler = a.kern.fehler_wert()
	s.log_laenge = a.kern._log.groesse()
	s.naechster_log_index = a.kern._log.naechster_index()
	s.naechster_eingriff = a.kern.besitz().naechster_eingriff()
	s.journal = a.sz.speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)
	s.schlange = a.kern.warteschlange().groesse()
	return s


func _gleich(vorher: Stand, nachher: Stand) -> void:
	assert_str(nachher.pruefsumme).is_equal(vorher.pruefsumme)
	assert_int(nachher.fehler).is_equal(vorher.fehler)
	assert_int(nachher.log_laenge).is_equal(vorher.log_laenge)
	assert_int(nachher.naechster_log_index).is_equal(vorher.naechster_log_index)
	assert_int(nachher.naechster_eingriff).is_equal(vorher.naechster_eingriff)
	assert_int(nachher.journal).is_equal(vorher.journal)
	assert_int(nachher.schlange).is_equal(vorher.schlange)


func _summe(a: Aufbau) -> String:
	return Pruefsumme.ueber_abschnitte(a.kern.abschnitte_schreiben()).als_text()


# Je Fall: art, besitzer, betrag, schiffe, schuld, kasse, erwarteter Grund.
func _faelle() -> Array[Array]:
	var auf: StringName = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
	var til: StringName = Wirtschaft.KOMMANDO_KREDIT_TILGEN
	var kasse: int = 10_000_000
	return [
		# kredit_aufnehmen: je Grund ein Fall, dazu zwei Verstöße (Betrag 0 ohne Schiffe)
		[auf, SPIELER, RAHMEN_EIN_SCHIFF, 1, 0, kasse, &"ok"],
		[auf, SPIELER, 0, 1, 0, kasse, &"betrag_ungueltig"],
		[auf, SPIELER, "x", 1, 0, kasse, &"betrag_ungueltig"],
		[auf, 3, 1_000, 1, 0, kasse, &"kein_konto"],
		[auf, SPIELER, RAHMEN_EIN_SCHIFF + 1, 1, 0, kasse, &"rahmen_ueberschritten"],
		[auf, SPIELER, 0, 0, 0, kasse, &"betrag_ungueltig"],
		[auf, 3, 0, 0, 0, kasse, &"betrag_ungueltig"],
		# kredit_tilgen: je Grund ein Fall, dazu zwei Verstöße (Betrag 0 ohne Schuld)
		[til, SPIELER, 500_000, 0, 1_000_000, kasse, &"ok"],
		[til, SPIELER, 0, 0, 1_000_000, kasse, &"betrag_ungueltig"],
		[til, 3, 1_000, 0, 0, kasse, &"kein_konto"],
		[til, SPIELER, 1_000, 0, 0, kasse, &"keine_schuld"],
		[til, SPIELER, 1_000_001, 0, 1_000_000, kasse, &"schuld_kleiner"],
		[til, SPIELER, 500_000, 0, 1_000_000, 400_000, &"kasse_reicht_nicht"],
		[til, SPIELER, 0, 0, 0, kasse, &"betrag_ungueltig"],
		[til, 3, 0, 0, 0, kasse, &"betrag_ungueltig"],
		[til, SPIELER, 1_000, 0, 0, 0, &"keine_schuld"],
	]


# AC-17, AC-18, Manifest: P (mit E und Zählern) bleibt vor und nach jeder Prüfung gleich, nichts wird
# geplant; der zuerst genannte Grund gewinnt.
func test_pruefen_aendert_nichts_je_grund_und_bei_zwei_verstoessen() -> void:
	for f: Array in _faelle():
		var a: Aufbau = _aufbau(f[3] as int)
		var konto: Konto = a.wirtschaft.konto(SPIELER)
		assert_bool(a.seams.schuld_setzen(konto, f[4] as int)).is_true()
		assert_bool(a.seams.kasse_setzen(konto, f[5] as int)).is_true()
		var kommando: Kommando = _kommando(f[0] as StringName, f[1] as int, f[2])
		var vorher: Stand = _stand(a)
		var ueber_dienst: PruefErgebnis = a.kern.kommando_dienst().kommando_pruefen(kommando)
		_gleich(vorher, _stand(a))
		var direkt: PruefErgebnis = a.wirtschaft.kommando_pruefen(kommando)
		_gleich(vorher, _stand(a))
		var meldung: String = "Fall %s" % [f]
		assert_str(String(direkt.grund)).override_failure_message(meldung).is_equal(String(f[6]))
		assert_bool(direkt.angenommen).is_equal(f[6] == &"ok")
		assert_bool(ueber_dienst.angenommen).is_equal(f[6] == &"ok")
		if f[6] != &"ok":
			assert_str(String(ueber_dienst.grund)).override_failure_message(meldung).is_equal(String(f[6]))


func test_jeder_grund_der_ketten_hat_einen_fall() -> void:
	var gedeckt: Array[StringName] = []
	for f: Array in _faelle():
		gedeckt.append(f[6] as StringName)
	var alle: Array[StringName] = [Wirtschaft.GRUND_BETRAG_UNGUELTIG, Wirtschaft.GRUND_KEIN_KONTO,
			Wirtschaft.GRUND_RAHMEN_UEBERSCHRITTEN, Wirtschaft.GRUND_KEINE_SCHULD,
			Wirtschaft.GRUND_SCHULD_KLEINER, Wirtschaft.GRUND_KASSE_REICHT_NICHT]
	for grund: StringName in alle:
		assert_bool(gedeckt.has(grund)).override_failure_message("Grund ohne Fall: %s" % grund).is_true()


# AC-17, AC-18: ein abgelehntes Senden hinterlässt weder Log-Eintrag noch Journal-Zeile und
# verbraucht keinen Log-Index.
func test_abgelehntes_senden_laesst_log_journal_und_index_unveraendert() -> void:
	var a: Aufbau = _aufbau(1)
	for f: Array in _faelle():
		if f[1] != SPIELER or f[6] == &"ok" or f[4] != 0:
			continue
		var vorher: Stand = _stand(a)
		var ergebnis: PruefErgebnis = a.kern.kommando_dienst().kommando_senden(
				_kommando(f[0] as StringName, f[1] as int, f[2]))
		assert_bool(ergebnis.angenommen).is_false()
		assert_str(String(ergebnis.grund)).is_equal(String(f[6]))
		_gleich(vorher, _stand(a))
	assert_int(a.sz.speicher.journal_anzahl()).is_equal(0)
	var angenommen: PruefErgebnis = a.kern.kommando_dienst().kommando_senden(
			_kommando(Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN, SPIELER, RAHMEN_EIN_SCHIFF))
	assert_bool(angenommen.angenommen).is_true()
	assert_int(angenommen.log_index).is_equal(0)


# Befund K1: Log und Journal tragen die Art als Text, nie als Zahl. Die Namen kommen aus kommandoarten().
func test_kommando_log_und_journal_tragen_die_art_als_namen() -> void:
	var a: Aufbau = _aufbau(1)
	var namen: Array[StringName] = a.wirtschaft.kommandoarten()
	assert_array(namen).contains_exactly([&"kredit_aufnehmen", &"kredit_tilgen"])
	var ergebnis: PruefErgebnis = a.kern.kommando_dienst().kommando_senden(
			_kommando(namen[0], SPIELER, RAHMEN_EIN_SCHIFF))
	assert_bool(ergebnis.angenommen).is_true()
	a.kern._lauf.bis(a.kern.spielzeit_s())
	assert_bool(a.kern.kommando_dienst().kommando_senden(
			_kommando(namen[1], SPIELER, 600_000)).angenommen).is_true()
	assert_int(a.sz.speicher.journal_anzahl()).is_equal(2)
	var wertbaum: Array = a.kern._log.als_wertbaum()
	assert_int(wertbaum.size()).is_equal(2)
	for i: int in 2:
		var eintrag: Dictionary = wertbaum[i] as Dictionary
		assert_int(typeof(eintrag["art"])).is_equal(TYPE_STRING)
		assert_str(eintrag["art"] as String).is_equal(String(namen[i]))
		var im_journal: Kommando = a.sz.speicher.journal_kommando(i)
		assert_int(typeof(im_journal.art)).is_equal(TYPE_STRING_NAME)
		assert_str(String(im_journal.art)).is_equal(String(namen[i]))
		var baum: Dictionary = JournalWiedergabe.Eintrag.aus_kommando(i, 0, im_journal).baum as Dictionary
		assert_int(typeof(baum["art"])).is_equal(TYPE_STRING)
		assert_str(baum["art"] as String).is_equal(String(namen[i]))
		assert_int(im_journal.nutzdaten[Wirtschaft.NUTZ_BETRAG] as int).is_greater(0)


# Die Wiedergabe aus Journal und Log ergibt dieselbe Prüfsumme wie das Original.
func test_wiedergabe_aus_dem_journal_reproduziert_p() -> void:
	var original: Aufbau = _aufbau(1)
	original.kern._lauf.bis(original.kern.spielzeit_s())
	var namen: Array[StringName] = original.wirtschaft.kommandoarten()
	var dienst: KommandoDienst = original.kern.kommando_dienst()
	assert_bool(dienst.kommando_senden(_kommando(namen[0], SPIELER, RAHMEN_EIN_SCHIFF)).angenommen).is_true()
	original.kern._lauf.bis(original.kern.spielzeit_s())
	assert_bool(dienst.kommando_senden(_kommando(namen[1], SPIELER, 1_000_000)).angenommen).is_true()
	original.kern._lauf.bis(original.kern.spielzeit_s())
	assert_int(original.wirtschaft.konto(SPIELER).schuld).is_equal(RAHMEN_EIN_SCHIFF - 1_000_000)
	var kopie: Aufbau = _aufbau(1)
	assert_str(_summe(kopie)).is_not_equal(_summe(original))
	var eintraege: Array[JournalWiedergabe.Eintrag] = []
	var generationen: Array[int] = original.sz.speicher.journal_generationen()
	for i: int in original.sz.speicher.journal_anzahl():
		eintraege.append(JournalWiedergabe.Eintrag.aus_kommando(i, generationen[i],
				original.sz.speicher.journal_kommando(i)))
	assert_int(eintraege.size()).is_equal(2)
	var ergebnis: JournalWiedergabe.Ergebnis = JournalWiedergabe.anwenden(eintraege, 0, 0,
			kopie.kern.kommando_dienst(), kopie.kern._lauf)
	assert_int(ergebnis.angewendet).is_equal(2)
	kopie.kern._lauf.bis(kopie.kern.spielzeit_s())
	assert_int(kopie.wirtschaft.konto(SPIELER).schuld).is_equal(original.wirtschaft.konto(SPIELER).schuld)
	assert_int(kopie.wirtschaft.konto(SPIELER).kasse).is_equal(original.wirtschaft.konto(SPIELER).kasse)
	assert_str(_summe(kopie)).is_equal(_summe(original))


func _wirtschaft_von(fork: KernFork) -> Wirtschaft:
	for system: Fachsystem in fork.systeme():
		if system is Wirtschaft:
			return system as Wirtschaft
	return null


# Sendet zweimal dasselbe Kommando in einer Sekunde am Hauptverlauf und rechnet sie zu Ende. Spieler: Das erste wirkt,
# bevor der Dienst das zweite prüft (GDD Kern Regel 13, AC-21, Story simulationskern/077); das zweite wird mit [param grund]
# abgelehnt. KI: Beide sind angenommen, das zweite scheitert in Phase 255. In beiden Fällen bleibt E gleich.
func _zweimal_live(a: Aufbau, art: StringName, besitzer: int, betrag: int, grund: StringName) -> void:
	var dienst: KommandoDienst = a.kern.kommando_dienst()
	var e: int = a.kern.fehler_wert()
	var sekunde: int = a.kern.spielzeit_s()
	assert_bool(dienst.kommando_senden(_kommando(art, besitzer, betrag)).angenommen).is_true()
	var zweites: PruefErgebnis = dienst.kommando_senden(_kommando(art, besitzer, betrag))
	assert_bool(zweites.angenommen).is_equal(besitzer != SPIELER)
	if besitzer == SPIELER:
		assert_str(String(zweites.grund)).is_equal(String(grund))
	a.kern._lauf.bis(a.kern.spielzeit_s())
	assert_int(a.kern.spielzeit_s()).is_equal(sekunde)
	assert_int(a.kern.fehler_wert()).is_equal(e)


# Zwei angenommene Kommandos gegen denselben Zustand: die wiederholte Prüfung in Phase 255 scheitert beim zweiten.
# Spieler: E+1. KI: kein E. Ein Fork rechnet beim Senden nichts voraus, dort sind auch beim Spieler zwei Annahmen möglich.
func _zweimal_im_fork(a: Aufbau, art: StringName, besitzer: int, betrag: int) -> Wirtschaft:
	var fork: KernFork = a.kern.fork(&"probe", KernFork.KEIN_ERSATZ)
	assert_bool(fork.kommandos.kommando_senden(_kommando(art, besitzer, betrag)).angenommen).is_true()
	assert_bool(fork.kommandos.kommando_senden(_kommando(art, besitzer, betrag)).angenommen).is_true()
	var e: int = fork.fehler_wert()
	fork.bis(fork.spielzeit_s())
	assert_int(fork.fehler_wert()).is_equal(e + (1 if besitzer == SPIELER else 0))
	return _wirtschaft_von(fork)


func test_zweites_tilgen_wird_live_nur_beim_spieler_abgelehnt() -> void:
	for besitzer: int in [SPIELER, KI]:
		var a: Aufbau = _aufbau(0)
		assert_bool(a.seams.schuld_setzen(a.wirtschaft.konto(besitzer), 1_000_000)).is_true()
		_zweimal_live(a, Wirtschaft.KOMMANDO_KREDIT_TILGEN, besitzer, 1_000_000, &"keine_schuld")
		assert_int(a.wirtschaft.konto(besitzer).schuld).is_equal(0)
		assert_int(a.wirtschaft.fehlerzaehler()).is_equal(0)


func test_anwenden_scheitert_spieler_zaehlt_e_ki_nicht() -> void:
	for besitzer: int in [SPIELER, KI]:
		var a: Aufbau = _aufbau(0)
		assert_bool(a.seams.schuld_setzen(a.wirtschaft.konto(besitzer), 1_000_000)).is_true()
		var wirtschaft: Wirtschaft = _zweimal_im_fork(a, Wirtschaft.KOMMANDO_KREDIT_TILGEN, besitzer, 1_000_000)
		assert_int(wirtschaft.konto(besitzer).schuld).is_equal(0)
		assert_int(wirtschaft.fehlerzaehler()).is_equal(0)


func test_zweites_aufnehmen_wird_live_nur_beim_spieler_abgelehnt() -> void:
	for besitzer: int in [SPIELER, KI]:
		var a: Aufbau = _aufbau(1)
		_zweimal_live(a, Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN, besitzer, RAHMEN_EIN_SCHIFF, &"rahmen_ueberschritten")
		assert_int(a.wirtschaft.konto(besitzer).schuld).is_equal(RAHMEN_EIN_SCHIFF)


# AC-B1: `kredit_aufnehmen` scheitert bei der Anwendung (Rahmen), Spieler E+1, KI nichts.
func test_anwenden_kredit_aufnehmen_scheitert_spieler_zaehlt_e_ki_nicht() -> void:
	for besitzer: int in [SPIELER, KI]:
		var a: Aufbau = _aufbau(1)
		var wirtschaft: Wirtschaft = _zweimal_im_fork(a, Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN, besitzer, RAHMEN_EIN_SCHIFF)
		assert_int(wirtschaft.konto(besitzer).schuld).is_equal(RAHMEN_EIN_SCHIFF)


# AC-B1: `kauf_buchen` zählt bei Ablehnung E nur für den Spieler.
func test_kauf_buchen_ablehnung_zaehlt_e_nur_fuer_den_spieler() -> void:
	var a: Aufbau = _aufbau(0)
	var art: int = Wirtschaft.KAUF_ART_SCHIFF
	assert_bool(a.wirtschaft.kauf_buchen(KI, 0, art, KLASSE)).is_false()
	assert_bool(a.wirtschaft.kauf_buchen(3, 1_000, art, KLASSE)).is_false()
	assert_bool(a.wirtschaft.kauf_buchen(KI, 1_000, art, 99)).is_false()
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_bool(a.wirtschaft.kauf_buchen(SPIELER, 0, art, KLASSE)).is_false()
	assert_int(a.kern.fehler_wert()).is_equal(1)
	assert_bool(a.wirtschaft.kauf_buchen(SPIELER, 1_000, art, 99)).is_false()
	assert_int(a.kern.fehler_wert()).is_equal(2)
	assert_int(a.wirtschaft.konto(SPIELER).hauptbuch.size()).is_equal(0)
	assert_int(a.wirtschaft.konto(KI).hauptbuch.size()).is_equal(0)


# Baut einen Verlauf aus [param systeme] mit [param log] (geteilt oder leer).
func _verlauf(systeme: Array[Fachsystem], log: KommandoLog) -> KernFork.Verlauf:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = systeme
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(T_KONTROLLE)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = log
	v.zufall = ZufallZustand.new()
	v.welt_seed = 4711
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	return v


func _liniennetz() -> Liniennetz:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN_R1, 4, 12, 6, 250)
	assert_bool(p.ok()).is_true()
	return Liniennetz.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))


func _wirtschaft_mit_flotte(schiffe: int) -> Wirtschaft:
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	if schiffe > 0:
		flotte.flotte_setzen(SPIELER, KLASSE, schiffe)
	var besitzer: Array[int] = [SPIELER, KI]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), WeltdatenW1.new(),
			flotte, besitzer)
	w.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	return w


func _spieler_log(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = SPIELER
	k.zeitstempel = T_KONTROLLE
	k.nutzdaten = nutzdaten
	return k


# AC-B1: Ein Kontrollverlauf lehnt ab, was im Fork ungültig ist, ohne E; in Wirtschaft und Liniennetz.
# Das Log des Hauptverlaufs trägt drei Spielerkommandos, die der Fork des Zwischenstands (ohne Schuld,
# ohne Schiff, ohne Linie) alle ablehnt.
func test_kontrollverlauf_lehnt_ohne_e_ab_in_wirtschaft_und_liniennetz() -> void:
	var haupt_log: KommandoLog = KommandoLog.new()
	haupt_log.anhaengen(_spieler_log(Wirtschaft.KOMMANDO_KREDIT_TILGEN, {Wirtschaft.NUTZ_BETRAG: 500_000}))
	haupt_log.anhaengen(_spieler_log(Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN,
			{Wirtschaft.NUTZ_BETRAG: RAHMEN_EIN_SCHIFF}))
	haupt_log.anhaengen(_spieler_log(Liniennetz.ART_TAKT_SETZEN,
			{Liniennetz.NUTZ_LINIE: L_UNBEKANNT, Liniennetz.NUTZ_STUFE: 1}))
	var zwischenstand: Array[Fachsystem] = [_wirtschaft_mit_flotte(0), _liniennetz()]
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ,
			_verlauf(zwischenstand, KommandoLog.new()))
	var e_vorher: int = fork.fehler_wert()
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, haupt_log, 0, null)
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = T_KONTROLLE
	halt.vor_log_index = -1
	assert_bool(kontrolle.rechnen(halt)).is_true()
	assert_array(kontrolle.abgelehnte_indizes()).is_equal([0, 1, 2])
	assert_int(kontrolle.angenommen_anzahl()).is_equal(0)
	assert_int(fork.fehler_wert()).is_equal(e_vorher)
	assert_int(fork.log_groesse()).is_equal(0)
