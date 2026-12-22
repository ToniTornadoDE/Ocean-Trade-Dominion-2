## Story simulationskern/067: Laden baut das Nachweis-Fenster wieder auf (Abschnitt `fenster` Version 2), die
## Wiedergabe in Schritt 11 wertet die Journal-Marke aus (B11-F), und ein Öffnen beendet das Fenster an der Zielzeit.
## Echter Kern über [SzFabrik] mit den Testsystemen; der Fork des Zwischenstands kopiert die Testsysteme.
extends GdUnitTestSuite

const ART: StringName = TestSystemKommandos.ART_B
const MAX_MARKE_S: int = 54321


## Speicher, der den zuletzt geschriebenen Platz festhält und beim Laden das vorbereitete Ergebnis meldet.
class PlatzSpeicher extends FakeSpeicher:
	var platz_abschnitte: Dictionary = {}
	var ergebnis: LadeErgebnis = null
	var klein_spur: Array[Array] = []

	func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
		platz_abschnitte = abschnitte.duplicate(true)
		return super.platz_schreiben(abschnitte, kopf)

	func klein_schreiben(schluessel: StringName, wert: int) -> int:
		klein_spur.append([schluessel, wert])
		return super.klein_schreiben(schluessel, wert)

	func laden_starten(_regeln: Regeldaten) -> void:
		geladen.emit(ergebnis)


## Nachweis-Spion: Reihenfolge der Aufrufe, Zielzeiten und das feste Ende bei der ersten Frage nach der Grenze.
class Spion extends TestNachweis:
	var ereignisse: Array[StringName] = []
	var zielzeiten: Array[int] = []
	var angelegt: Array[int] = []
	var fensterenden: Array[Array] = []
	var grenze_fragen: int = 0
	var t_ende_bei_erster_frage: int = -2
	var kern: Kern = null
	var oeffnen_bei_besuch: int = -1

	func besuch_begonnen(spielzeit_s: int) -> void:
		oeffnen_bei_besuch = kern.fenster().oeffnen_aufrufe()
		super.besuch_begonnen(spielzeit_s)

	func naechste_grenze_s() -> int:
		grenze_fragen += 1
		if grenze_fragen == 1:
			t_ende_bei_erster_frage = kern.fenster().t_ende()
		ereignisse.append(&"grenze")
		return -1

	func zielzeit_bestaetigt(t_ziel: int) -> void:
		zielzeiten.append(t_ziel)
		ereignisse.append(&"zielzeit")
		reihenfolge.append(&"zielzeit_bestaetigt")

	func zwischenstand_angelegt(t_z: int, _index: int, _sichten: LesesichtRegister) -> void:
		angelegt.append(t_z)
		ereignisse.append(&"angelegt")

	func fensterende_erreicht(t_ende: int, vor_log_index: int, _sichten: LesesichtRegister) -> void:
		fensterenden.append([t_ende, vor_log_index])

	func fensterdaten_lesen() -> Variant:
		return {"auftraege": []}


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var speicher: PlatzSpeicher
	var spion: Spion


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.speicher = PlatzSpeicher.new()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.speicher, a.sz.regeln, null, KernEinstellungen.new())
	a.spion = Spion.new()
	a.spion.kern = a.kern
	a.kern.nachweis_anmelden(a.spion)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	assert_bool(a.kern.klasse_b_uebernehmen(daten["klasse_b"] as Dictionary)).is_true()
	var klasse_a: Dictionary = daten["klasse_a"] as Dictionary
	a.kern.kontroll_grenzen_setzen(Ganzzahl.lesen(klasse_a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(klasse_a["kontroll_versuche_max"]).wert)
	a.kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", 77)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	return a


func _b(name: StringName) -> int:
	return SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)[name]


func _eingriff(zeit_s: int = 0) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = zeit_s
	k.eingriff_id = 1
	# Ganzzahl wie im Produkt: Der Wertbaum des Platzes kennt keinen Wahrheitswert.
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = 1
	return k


# Live-Kern mit offenem Fenster (erster Eingriff gesendet), Platz gesichert.
func _live_mit_fenster() -> Aufbau:
	var a: Aufbau = _bauen()
	a.sz.uhr.vorwaerts(10000)
	a.kern.stand_uebernehmen(a.sz.uhr.jetzt_s())
	a.kern.zeit_pruefen()
	assert_bool(a.kern.zwischenstand_ablauf().senden(_eingriff(), a.sz.uhr.jetzt_s()).angenommen).is_true()
	assert_bool(a.kern.fenster().ist_offen()).is_true()
	return a


func _sichern(a: Aufbau) -> Dictionary:
	a.kern.sichtbarkeit_setzen(false)
	return a.speicher.platz_abschnitte


func _fenster_kern(platz: Dictionary) -> Array:
	return ((platz[String(Kern.FENSTER_SCHLUESSEL)] as Dictionary)["kern"] as Array).duplicate()


# Stand mit den Abschnitten von [param quelle]; [param fenster_kern] ist der Eintrag `kern` des Abschnitts `fenster`.
func _stand(quelle: Aufbau, fenster_kern: Array, eintraege: Array[JournalWiedergabe.Eintrag] = []) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for schreiber: AbschnittSchreiber in quelle.kern.abschnitte_schreiben():
		stand.abschnitte[String(schreiber.schluessel)] = LadeStand.Abschnitt.new(
				schreiber.version, schreiber.werte().duplicate(true))
	stand.kopf.spielzeit_s = quelle.kern.spielzeit_s()
	stand.kopf.regeldaten_version = quelle.sz.regeln.version()
	stand.fenster_kern = fenster_kern
	stand.eintraege = eintraege
	return stand


# Kaltstart: frischer Kern (leere Verwaltung), Uhr auf der des Quell-Kerns; zuletzt_aktiv liegt [param abstand_s] vor
# der Uhr.
func _kaltstart(quelle: Aufbau, stand: LadeStand, abstand_s: int, zielzeit: int = -1) -> Aufbau:
	var b: Aufbau = _bauen()
	b.sz.uhr.vorwaerts(quelle.sz.uhr.jetzt_s() - b.sz.uhr.jetzt_s())
	var e: LadeErgebnis = LadeErgebnis.new()
	e.code = &"L1"
	e.zuletzt_aktiv = b.sz.uhr.jetzt_s() - abstand_s
	e.zielzeit = zielzeit
	b.speicher.ergebnis = e
	assert_bool(b.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	assert_str(b.kern.lade_grund()).is_equal(&"")
	return b


func _summe(a: Aufbau) -> int:
	return Pruefsumme.ueber_abschnitte(a.kern.abschnitte_schreiben()).wert


# AC-1: offenes Fenster im Platz, Aufbau nach Kaltstart, letzter Eingriff beobachtbar.
func test_ac1_platz_traegt_fensterzustand_und_der_kaltstart_baut_das_fenster_wieder_auf() -> void:
	var live: Aufbau = _live_mit_fenster()
	var f: Fenster = live.kern.fenster()
	var platz: Dictionary = _sichern(live)
	assert_int(((platz[String(Kern.FENSTER_SCHLUESSEL)] as Dictionary)["kern"] as Array).size()).is_equal(4)
	assert_array(_fenster_kern(platz)).is_equal([f.t_z(), f.max_s(), f.t_z(), -1])

	var b: Aufbau = _kaltstart(live, _stand(live, _fenster_kern(platz)), 10)

	assert_bool(b.kern.fenster().ist_offen()).is_true()
	assert_int(b.kern.fenster().t_z()).is_equal(f.t_z())
	assert_int(b.kern.fenster().max_s()).is_equal(f.max_s())
	assert_int(b.kern.fenster().grenze_s()).is_equal(f.grenze_s())
	var min_s: int = _b(&"fenster_min_s")
	assert_bool(b.kern.fenster().oeffnen(f.t_z() + min_s - 1)).is_false()
	assert_bool(b.kern.fenster().oeffnen(f.t_z() + min_s)).is_true()


func test_ac1_geschlossenes_fenster_traegt_leeren_eintrag_und_laedt_geschlossen() -> void:
	var live: Aufbau = _bauen()
	live.sz.uhr.vorwaerts(10000)
	live.kern.stand_uebernehmen(live.sz.uhr.jetzt_s())
	live.kern.zeit_pruefen()
	var platz: Dictionary = _sichern(live)
	assert_array(_fenster_kern(platz)).is_empty()

	var b: Aufbau = _kaltstart(live, _stand(live, []), 10)

	assert_bool(b.kern.fenster().ist_offen()).is_false()


# AC-2: Der erste Eingriff steht nur im Journal; die Marke gilt, nicht der Klasse-B-Wert.
func test_ac2_journal_marke_legt_zwischenstand_und_fenster_an_mit_dem_wert_der_marke() -> void:
	var live: Aufbau = _bauen()
	live.sz.uhr.vorwaerts(10000)
	live.kern.stand_uebernehmen(live.sz.uhr.jetzt_s())
	live.kern.zeit_pruefen()
	var k: Kommando = _eingriff(live.kern.spielzeit_s())
	k.nutzdaten[ZwischenstandAblauf.NUTZ_MARKE] = MAX_MARKE_S
	var eintraege: Array[JournalWiedergabe.Eintrag] = [JournalWiedergabe.Eintrag.aus_kommando(0, 1, k)]
	assert_int(MAX_MARKE_S).is_not_equal(_b(&"fenster_max_s"))

	var b: Aufbau = _kaltstart(live, _stand(live, [], eintraege), 10)

	assert_bool(b.kern.fenster().ist_offen()).is_true()
	assert_int(b.kern.fenster().t_z()).is_equal(k.zeitstempel)
	assert_int(b.kern.fenster().max_s()).is_equal(MAX_MARKE_S)
	assert_array(b.spion.angelegt).is_equal([k.zeitstempel])


# AC-2: Ein Journal-Eingriff eines späteren Besuchs schließt das Fenster aus dem Platz (Form b).
func test_ac2_journal_eingriff_eines_spaeteren_besuchs_schliesst_das_fenster_aus_dem_platz() -> void:
	var live: Aufbau = _live_mit_fenster()
	var t_z: int = live.kern.fenster().t_z()
	var platz_kern: Array = _fenster_kern(_sichern(live))
	var k: Kommando = _eingriff(live.kern.spielzeit_s())
	k.nutzdaten[ZwischenstandAblauf.NUTZ_MARKE] = MAX_MARKE_S
	var eintraege: Array[JournalWiedergabe.Eintrag] = [JournalWiedergabe.Eintrag.aus_kommando(0, 1, k)]

	var b: Aufbau = _kaltstart(live, _stand(live, platz_kern, eintraege), 10)

	assert_int(b.spion.fensterenden.size()).is_equal(1)
	assert_int((b.spion.fensterenden[0] as Array)[1] as int).is_equal(0)
	assert_int(b.kern.fenster().max_s()).is_equal(MAX_MARKE_S)
	assert_int(b.kern.fenster().t_z()).is_equal(k.zeitstempel)
	assert_int(b.spion.angelegt.size()).is_equal(1)
	assert_int(t_z).is_less_equal(k.zeitstempel)


# AC-3: Folge Wiedergabe, Zielzeit, Öffnen, erste Frage nach der Grenze; das Fenster endet an der Zielzeit.
func test_ac3_oeffnen_beendet_das_fenster_an_der_zielzeit_vor_der_ersten_grenzfrage() -> void:
	var live: Aufbau = _live_mit_fenster()
	var f: Fenster = live.kern.fenster()
	var platz_kern: Array = _fenster_kern(_sichern(live))
	var pause_s: int = _b(&"besuch_pause_s")
	var b: Aufbau = _bauen()
	b.sz.uhr.vorwaerts(live.sz.uhr.jetzt_s() - b.sz.uhr.jetzt_s() + _b(&"fenster_min_s") + 100)
	var stand: LadeStand = _stand(live, platz_kern)
	var e: LadeErgebnis = LadeErgebnis.new()
	e.code = &"L1"
	e.zuletzt_aktiv = b.sz.uhr.jetzt_s() - pause_s
	b.speicher.ergebnis = e
	assert_bool(b.kern.laden_starten(func() -> LadeStand: return stand)).is_true()

	var ende: int = mini(b.kern.zielzeit_s(), f.grenze_s())
	assert_bool(b.kern.fenster().ist_offen()).is_true()
	assert_int(b.kern.fenster().t_ende()).is_equal(ende)
	assert_array(b.spion.zielzeiten).is_equal([ende])
	assert_int(b.speicher.klein_spur.filter(
			func(s: Array) -> bool: return s[0] == Fenster.SCHLUESSEL_ZIELZEIT).size()).is_equal(1)
	# Folge am Spion: erst die bestätigte Zielzeit; eine Frage nach der Grenze kommt nie davor.
	assert_array(b.spion.ereignisse).is_equal([&"zielzeit"])
	assert_int(b.spion.grenze_fragen).is_equal(0)
	# Story 069 AC-4: genau ein besuch_begonnen mit der Spielzeit beim Feststellen, vor der Zielzeit-Meldung.
	assert_array(b.spion.besuch_aufrufe).is_equal([b.kern.spielzeit_s()])
	assert_array(b.spion.reihenfolge).is_equal([&"besuch_begonnen", &"zielzeit_bestaetigt"])
	assert_int(b.spion.oeffnen_bei_besuch).is_equal(0)
	assert_int(b.kern.fenster().oeffnen_aufrufe()).is_equal(1)


func test_ac3_setzt_derselbe_besuch_fort_geschieht_nichts() -> void:
	var live: Aufbau = _live_mit_fenster()
	var platz_kern: Array = _fenster_kern(_sichern(live))

	var b: Aufbau = _kaltstart(live, _stand(live, platz_kern), 10, 12345)

	assert_int(b.kern.fenster().oeffnen_aufrufe()).is_equal(0)
	# Story 069 AC-4: Ein Neuladen im selben Besuch meldet keinen neuen Besuch.
	assert_array(b.spion.besuch_aufrufe).is_empty()
	# Die bestätigte Zielzeit aus dem kleinen Eintrag gilt, ein neues Öffnen schreibt aber nichts.
	assert_array(b.spion.zielzeiten).is_equal([12345])
	assert_int(b.kern.fenster().t_ende()).is_equal(12345)
	assert_int(b.speicher.klein_spur.filter(
			func(s: Array) -> bool: return s[0] == Fenster.SCHLUESSEL_ZIELZEIT).size()).is_equal(0)


# AC-4: Zwei Kaltstarts im selben offenen Fenster tragen dieselben vier Werte.
func test_ac4_zweiter_kaltstart_traegt_dieselben_werte() -> void:
	var live: Aufbau = _live_mit_fenster()
	var erster: Array = _fenster_kern(_sichern(live))
	var b: Aufbau = _kaltstart(live, _stand(live, erster), 10)

	var zweiter: Array = _fenster_kern(_sichern(b))

	assert_array(zweiter).is_equal(erster)
	var c: Aufbau = _kaltstart(b, _stand(b, zweiter), 10)
	assert_int(c.kern.fenster().t_z()).is_equal(live.kern.fenster().t_z())
	assert_int(c.kern.fenster().max_s()).is_equal(live.kern.fenster().max_s())
	assert_bool(c.kern.fenster().ist_offen()).is_true()


# AC-5: Die Prüfsumme ändert sich durch den Fensteraufbau nicht.
func test_ac5_pruefsumme_ist_mit_und_ohne_fensteraufbau_gleich() -> void:
	var live: Aufbau = _live_mit_fenster()
	var platz_kern: Array = _fenster_kern(_sichern(live))

	var mit: Aufbau = _kaltstart(live, _stand(live, platz_kern), 10)
	var ohne: Aufbau = _kaltstart(live, _stand(live, []), 10)

	assert_bool(mit.kern.fenster().ist_offen()).is_true()
	assert_bool(ohne.kern.fenster().ist_offen()).is_false()
	assert_int(_summe(mit)).is_equal(_summe(ohne))


# Review 067 B1: Liegt die Grenze des Fensters aus dem Platz vor der Marke eines späteren Journal-Eintrags, endet es
# wie live an der Grenze (Form a, Log-Index -1), nicht an der Marke.
func test_ac2_fenster_aus_dem_platz_endet_an_der_grenze_vor_einer_spaeteren_marke() -> void:
	var live: Aufbau = _live_mit_fenster()
	var grenze: int = live.kern.fenster().grenze_s()
	var platz_kern: Array = _fenster_kern(_sichern(live))
	var k: Kommando = _eingriff(grenze + 100)
	k.nutzdaten[ZwischenstandAblauf.NUTZ_MARKE] = MAX_MARKE_S
	var eintraege: Array[JournalWiedergabe.Eintrag] = [JournalWiedergabe.Eintrag.aus_kommando(0, 1, k)]

	var b: Aufbau = _kaltstart(live, _stand(live, platz_kern, eintraege), 10)

	assert_array(b.spion.fensterenden).is_equal([[grenze, -1]])
	assert_array(b.spion.angelegt).is_equal([k.zeitstempel])
	assert_int(b.kern.fenster().t_z()).is_equal(k.zeitstempel)


# Review 067 B3: Ein unlesbarer Eintrag `kern` ist ein Ladegrund; der Kern ändert nichts.
func test_unlesbarer_fensterzustand_ist_ein_ladegrund_und_aendert_nichts() -> void:
	var live: Aufbau = _live_mit_fenster()
	for kaputt: Array in [[1, 2], [1, 2, 3, "x"], [-1, 5, 5, -1], [1.5, 2, 3, -1]]:
		var b: Aufbau = _bauen()
		b.sz.uhr.vorwaerts(live.sz.uhr.jetzt_s() - b.sz.uhr.jetzt_s())
		var e: LadeErgebnis = LadeErgebnis.new()
		e.code = &"L1"
		b.speicher.ergebnis = e
		var stand: LadeStand = _stand(live, kaputt)
		b.kern.laden_starten(func() -> LadeStand: return stand)
		assert_str(String(b.kern.lade_grund())).is_equal("fenster_unlesbar")
		assert_bool(b.kern.fenster().ist_offen()).is_false()


# Review 067 B4: Platz-Roundtrip (schreiben, kodieren, lesen, migrieren, Stand bauen, laden) belegt AC-1.
func test_ac1_platz_roundtrip_liefert_ganze_zahlen_und_baut_das_fenster_auf() -> void:
	var live: Aufbau = _live_mit_fenster()
	var f: Fenster = live.kern.fenster()
	var platz: Dictionary = PlatzVersionen.platz_bauen(_sichern(live), live.kern.module_in_ordnung())
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = live.sz.regeln.version()
	kopf.spielzeit = live.kern.spielzeit_s()
	var adapter: FakeAdapter = FakeAdapter.new()
	adapter.schreiben(1001, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(),
			PlatzFormat.bauen(kopf, platz, live.sz.uhr).bytes, 0)
	var fach: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in live.kern.module_in_ordnung():
		fach.append(_ModulAbschnitt.new(modul))
	var spielstand: Spielstand = Spielstand.new()
	var pipeline: LadePipeline = spielstand.lade_pipeline_bauen(adapter, RegeldatenPruefer.new())
	pipeline.abschnitte_setzen(fach, {})
	pipeline.starten()
	assert_int(pipeline.ergebnis().status).is_equal(LadePipeline.Status.GEWAEHLT)
	var stand: LadeStand = spielstand.lade_stand_bauen(pipeline.ergebnis())

	assert_array(stand.fenster_kern).is_equal([f.t_z(), f.max_s(), f.t_z(), -1])
	for wert: Variant in stand.fenster_kern:
		assert_int(typeof(wert)).is_equal(TYPE_INT)
	var b: Aufbau = _kaltstart(live, stand, 10)
	assert_bool(b.kern.fenster().ist_offen()).is_true()
	assert_int(b.kern.fenster().grenze_s()).is_equal(f.grenze_s())


class _ModulAbschnitt extends AbschnittMigration.Fachabschnitt:
	var _modul: Fachsystem

	func _init(modul: Fachsystem) -> void:
		_modul = modul

	func schluessel() -> StringName:
		return _modul.schluessel()

	func version() -> int:
		return _modul.version()

	func migrieren(_von: int, wert: Variant) -> Variant:
		return wert
