## Wiedergabe aus dem Log: entfernter Hafen und fehlender Kauf (Liniennetz Story 026, AC-53, AC-54
## Wiedergabeteil und der Namensnachweis; ADR-0002 Befund K1, ADR-0005 §4). Die Story schreibt keine
## Produktionslogik: Das Liniennetz liefert die Prüfkette, Verwerfen und Eingriffsmarkierung gehören
## dem Kern ([RegelWechsel], [Kontrollverlauf]).
##
## Aufbau ist der echte Kern wie in `liniennetz_determinismus_lt_test.gd`. `linie_kaufen` gehört dem Epic
## Investitionen, das es noch nicht gibt: [KaufDouble] besetzt die Stelle `investitionen`, prüft über die
## Prüfkette von `linie_anlegen` des Liniennetzes und legt die Linie über dessen API an. Ein Hafen lässt
## sich so aus den Weltdaten nehmen, ohne dass der Test Kernlogik ändert.
extends GdUnitTestSuite

const R1_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/regeldaten_r1.json"
const WELT_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/welt_haefen_1_bis_6.json"
const SPIELER: int = 1
const ART_KAUFEN: StringName = &"linie_kaufen"
const ENTFERNTER_HAFEN: int = 3
const STUFE_KAUF: int = 3
const STUFE_NEU: int = 1
const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")
const SchiffeFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/schiffe_api_fake.gd")


## Stand der Investitionen für den Test: prüft `linie_kaufen` mit der Prüfkette des Liniennetzes.
class KaufDouble:
	extends TestSystemBasis

	## Quellen der angelegten Linien, das heißt die Kaufzeilen.
	var kaufzeilen: Array[int] = []

	var _haus: Liniennetz


	func _init(haus: Liniennetz) -> void:
		super._init(&"investitionen")
		_haus = haus


	func kommandoarten() -> Array[StringName]:
		return [ART_KAUFEN]


	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		var haefen: Array[int] = []
		for h: Variant in kommando.nutzdaten.get("haefen", []) as Array:
			haefen.append(int(h))
		return _haus.api().linie_anlegen_pruefen(kommando.besitzer, haefen, int(kommando.nutzdaten.get("stufe", 0)))


	func kommando_anwenden(kommando: Kommando) -> Wirkung:
		var wirkung: Wirkung = Wirkung.new()
		if not kommando_pruefen(kommando).angenommen:
			return wirkung
		var haefen: Array[int] = []
		for h: Variant in kommando.nutzdaten["haefen"] as Array:
			haefen.append(int(h))
		var quelle: int = int((kommando.nutzdaten[KommandoDienst.NUTZ_NEUE_QUELLEN] as Array)[0])
		_haus.api().linie_anlegen(quelle, kommando.besitzer, haefen, int(kommando.nutzdaten["stufe"]), kommando.zeitstempel)
		kaufzeilen.append(quelle)
		zustandswert += 1
		return wirkung


	func kopieren() -> Fachsystem:
		var kopie: KaufDouble = KaufDouble.new(_haus)
		kopie.kaufzeilen = kaufzeilen.duplicate()
		kopie.zustandswert = zustandswert
		return kopie


## Ein gebauter Lauf.
class Lauf:
	extends RefCounted

	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Liniennetz
	var kauf: KaufDouble
	var basis_s: int = 0


func _json(pfad: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(pfad)) as Dictionary


# Weltdaten aus der Fixture; `ohne_hafen` > 0 nimmt diesen Hafen heraus (Regeländerung der Weltdaten).
func _welt(ohne_hafen: int) -> WeltLeser:
	var abschnitt: Dictionary = _json(WELT_PFAD)
	if ohne_hafen > 0:
		var rest: Array = []
		for h: Dictionary in abschnitt["haefen"] as Array:
			if h["id"] != str(ohne_hafen):
				rest.append(h)
		abschnitt["haefen"] = rest
	return WeltLeser.aus_abschnitt(abschnitt)


# Gestarteter Kern in Live mit Liniennetz und KaufDouble.
func _bauen(ohne_hafen: int = 0) -> Lauf:
	var l: Lauf = Lauf.new()
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.aus_abschnitt(_json(R1_PFAD)["liniennetz"])
	assert_bool(p.ok()).is_true()
	l.haus = Liniennetz.new(KernEinstellungen.new(), p.regeldaten, _welt(ohne_hafen))
	l.kauf = KaufDouble.new(l.haus)
	l.sz = SzFabrik.sz_bauen()
	l.kern = Kern.new(l.sz.uhr, l.sz.scheibe, l.sz.speicher, l.sz.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	l.kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	l.kern.nachhol_sicherung_setzen(klasse_b[&"nachhol_sicherung_s"] as int)
	l.kern.ereignisse_je_sekunde_setzen(7000)
	l.kern.api_anmelden(&"fracht", &"FrachtApi", FrachtFake.new())
	l.kern.api_anmelden(&"schiffe", &"SchiffeApi", SchiffeFake.new())
	var vorgaben: Dictionary = {&"liniennetz": l.haus, &"investitionen": l.kauf, l.sz.termine.schluessel(): l.sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		l.kern.modul_registrieren(system)
	assert_bool(l.kern.starten()).is_true()
	l.kern.stand_uebernehmen(l.sz.uhr.jetzt_s())
	l.kern.zeit_pruefen()
	assert_object(l.kern.kommando_dienst()).is_not_null()
	l.basis_s = l.kern.spielzeit_s()
	return l


func _kaufen(haefen: Array[int], zeit_s: int = 0) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART_KAUFEN
	k.besitzer = SPIELER
	k.zeitstempel = zeit_s
	k.nutzdaten["haefen"] = haefen
	k.nutzdaten["stufe"] = STUFE_KAUF
	k.nutzdaten[KommandoDienst.NUTZ_STAMM_NEU] = 1
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return k


func _takt(linie: int, stufe: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten[Liniennetz.NUTZ_LINIE] = linie
	k.nutzdaten[Liniennetz.NUTZ_STUFE] = stufe
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return k


func _bytes_von(system: Fachsystem) -> PackedByteArray:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = system.schluessel()
	s.version = system.version()
	system.abschnitt_schreiben(s)
	var e: WertbaumKodierer.Ergebnis = s.kodieren()
	assert_bool(e.ok).is_true()
	return e.bytes


# Journal-Eintrag eines geloggten Kaufs mit Eingriff 1 und der Quelle, die der Kern vergeben hätte.
func _kauf_eintrag(l: Lauf, haefen: Array[int], log_index: int) -> JournalWiedergabe.Eintrag:
	var k: Kommando = _kaufen(haefen, l.basis_s + 1)
	k.eingriff_id = 1
	k.nutzdaten[KommandoDienst.NUTZ_NEUE_QUELLEN] = [Kennungen.quelle_bilden(SPIELER, 0)]
	return JournalWiedergabe.Eintrag.aus_kommando(log_index, 1, k)


func _wiedergeben(l: Lauf, nachweis: TestNachweis) -> JournalWiedergabe.Ergebnis:
	var eintraege: Array[JournalWiedergabe.Eintrag] = [_kauf_eintrag(l, [1, ENTFERNTER_HAFEN] as Array[int], 0)]
	return RegelWechsel.journal_anwenden(eintraege, 0, 1, l.kern.kommando_dienst(), l.kern._lauf,
			l.kern._log, l.kern._geordnet, nachweis)


# AC-53
func test_ac53_kauf_mit_entferntem_hafen_wird_verworfen_e_und_zustand_bleiben_laden_scheitert_nicht() -> void:
	var l: Lauf = _bauen(ENTFERNTER_HAFEN)
	var nachweis: TestNachweis = TestNachweis.new()
	var liniennetz_vorher: PackedByteArray = _bytes_von(l.haus)
	var e_vorher: int = l.kern.fehler_wert()
	var kauf: Kommando = _kaufen([1, ENTFERNTER_HAFEN] as Array[int])
	assert_str(String(l.kauf.kommando_pruefen(kauf).grund)).is_equal("hafen_unbekannt")
	var ergebnis: JournalWiedergabe.Ergebnis = _wiedergeben(l, nachweis)
	assert_str(String(ergebnis.stopp)).is_equal(String(JournalWiedergabe.KEIN_STOPP))
	assert_int(ergebnis.angewendet).is_equal(1)
	l.kern._lauf.bis(l.basis_s + 2)
	# Kein Eintrag im Log bleibt wirksam: Das Kommando trägt die Marke "verworfen".
	assert_bool(l.kern._log.eintrag(0).verworfen).is_true()
	assert_int(l.kauf.kaufzeilen.size()).is_equal(0)
	assert_int(l.haus.zustand().anzahl()).is_equal(0)
	assert_bool(_bytes_von(l.haus) == liniennetz_vorher).is_true()
	assert_int(l.kern.fehler_wert()).is_equal(e_vorher)
	assert_int(nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)
	var meldung: Dictionary = nachweis.nicht_ermittelt_aufrufe[0]
	assert_int(meldung["ohne_eingriff"] as int).is_equal(1)
	assert_int(meldung["t_z"] as int).is_equal(l.basis_s + 1)
	assert_str(String(meldung["grund"])).is_equal(String(RegelWechsel.GRUND))


# AC-53, Gegenprobe: Mit allen Häfen in den Weltdaten wirkt derselbe Eintrag; der Test sieht also eine Kaufzeile.
func test_ac53_gegenprobe_derselbe_kauf_mit_vorhandenem_hafen_legt_die_linie_an() -> void:
	var l: Lauf = _bauen()
	var nachweis: TestNachweis = TestNachweis.new()
	var ergebnis: JournalWiedergabe.Ergebnis = _wiedergeben(l, nachweis)
	assert_int(ergebnis.angewendet).is_equal(1)
	l.kern._lauf.bis(l.basis_s + 2)
	assert_bool(l.kern._log.eintrag(0).verworfen).is_false()
	assert_int(l.kauf.kaufzeilen.size()).is_equal(1)
	assert_int(l.haus.zustand().anzahl()).is_equal(1)
	assert_int(nachweis.nicht_ermittelt_aufrufe.size()).is_equal(0)
	assert_int(l.kern.fehler_wert()).is_equal(0)


# AC-54 (Wiedergabeteil)
func test_ac54_kontrollverlauf_ohne_kauf_lehnt_takt_setzen_mit_linie_unbekannt_ab_e_bleibt() -> void:
	var l: Lauf = _bauen()
	var fork: KernFork = l.kern.fork(&"kontrolle", KernFork.KEIN_ERSATZ)
	assert_object(fork).is_not_null()
	var kauf: PruefErgebnis = l.kern.kommando_dienst().kommando_senden(_kaufen([1, 2] as Array[int]))
	assert_bool(kauf.angenommen).is_true()
	l.kern._lauf.bis(l.basis_s + 1)
	var quelle: int = int((l.kern._log.eintrag(kauf.log_index).nutzdaten[KommandoDienst.NUTZ_NEUE_QUELLEN] as Array)[0])
	var takt: Kommando = _takt(quelle, STUFE_NEU)
	var takt_ergebnis: PruefErgebnis = l.kern.kommando_dienst().kommando_senden(takt)
	assert_bool(takt_ergebnis.angenommen).is_true()
	l.kern._lauf.bis(l.basis_s + 2)
	# Im Hauptverlauf wirkt der Takt.
	assert_int(l.haus.zustand().linie(quelle).takt_stufe).is_equal(STUFE_NEU)
	var e_vorher: int = fork.fehler_wert()
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, l.kern._log, kauf.eingriff_id, null)
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = l.basis_s + 2
	assert_bool(kontrolle.rechnen(halt)).is_true()
	# Der Kauf ist weggelassen, nur der Takt kommt an und wird abgelehnt.
	assert_int(kontrolle.angenommen_anzahl()).is_equal(0)
	assert_array(kontrolle.abgelehnte_indizes()).is_equal([takt_ergebnis.log_index] as Array[int])
	var haus_im_fork: Liniennetz = null
	for system: Fachsystem in fork.systeme():
		if system.schluessel() == &"liniennetz":
			haus_im_fork = system as Liniennetz
	assert_object(haus_im_fork).is_not_null()
	assert_int(haus_im_fork.zustand().anzahl()).is_equal(0)
	assert_str(String(haus_im_fork.kommando_pruefen(takt).grund)).is_equal("linie_unbekannt")
	assert_int(fork.fehler_wert()).is_equal(e_vorher)
	assert_int(fork.fehler_wert()).is_equal(0)


# Namensnachweis, geloggte Art als Name
func test_log_traegt_takt_setzen_und_linie_aufloesen_als_name_und_wiedergabe_gleicht_dem_live_lauf() -> void:
	var live: Lauf = _bauen()
	var a: int = Kennungen.quelle_bilden(SPIELER, 0)
	var b: int = Kennungen.quelle_bilden(SPIELER, 1)
	live.haus.zustand().setzen(Linie.new(a, SPIELER, [1, 2] as Array[int], STUFE_KAUF))
	live.haus.zustand().setzen(Linie.new(b, SPIELER, [2, 3] as Array[int], STUFE_KAUF))
	var vorher: PackedByteArray = _bytes_von(live.haus)
	assert_bool(live.kern.kommando_dienst().kommando_senden(_takt(a, STUFE_NEU)).angenommen).is_true()
	live.kern._lauf.bis(live.basis_s + 1)
	var auf: Kommando = Kommando.new()
	auf.art = Liniennetz.ART_LINIE_AUFLOESEN
	auf.besitzer = SPIELER
	auf.nutzdaten[Liniennetz.NUTZ_LINIE] = b
	assert_bool(live.kern.kommando_dienst().kommando_senden(auf).angenommen).is_true()
	live.kern._lauf.bis(live.basis_s + 2)
	assert_bool(_bytes_von(live.haus) == vorher).is_false()
	# Journal aus dem Log: die Art steht als Text, nie als Nummer.
	var eintraege: Array[JournalWiedergabe.Eintrag] = []
	for i: int in live.kern._log.groesse():
		var e: JournalWiedergabe.Eintrag = JournalWiedergabe.Eintrag.aus_kommando(i, 1, live.kern._log.eintrag(i))
		assert_int(typeof((e.baum as Dictionary)["art"])).is_equal(TYPE_STRING)
		eintraege.append(e)
	assert_str((eintraege[0].baum as Dictionary)["art"] as String).is_equal("takt_setzen")
	assert_str((eintraege[1].baum as Dictionary)["art"] as String).is_equal("linie_aufloesen")
	# Wiedergabe in einem frischen Kern; die Wirkung gleicht dem Live-Lauf.
	var neu: Lauf = _bauen()
	neu.haus.zustand().setzen(Linie.new(a, SPIELER, [1, 2] as Array[int], STUFE_KAUF))
	neu.haus.zustand().setzen(Linie.new(b, SPIELER, [2, 3] as Array[int], STUFE_KAUF))
	var ergebnis: JournalWiedergabe.Ergebnis = JournalWiedergabe.anwenden(eintraege, 0, 1,
			neu.kern.kommando_dienst(), neu.kern._lauf)
	assert_int(ergebnis.angewendet).is_equal(2)
	neu.kern._lauf.bis(neu.basis_s + 2)
	assert_bool(_bytes_von(neu.haus) == _bytes_von(live.haus)).is_true()
	assert_int(neu.kern.fehler_wert()).is_equal(0)


# Namensnachweis, Gegenprobe: Eine Nummer als Art ist kein lesbares Kommando (Befund K1); nichts wirkt.
func test_eintrag_mit_nummer_als_art_wird_nicht_wiedergegeben() -> void:
	var l: Lauf = _bauen()
	var a: int = Kennungen.quelle_bilden(SPIELER, 0)
	l.haus.zustand().setzen(Linie.new(a, SPIELER, [1, 2] as Array[int], STUFE_KAUF))
	var vorher: PackedByteArray = _bytes_von(l.haus)
	var k: Kommando = _takt(a, STUFE_NEU)
	k.zeitstempel = l.basis_s + 1
	var e: JournalWiedergabe.Eintrag = JournalWiedergabe.Eintrag.aus_kommando(0, 1, k)
	(e.baum as Dictionary)["art"] = 7
	assert_object(JournalWiedergabe.kommando_lesen(e.baum)).is_null()
	var eintraege: Array[JournalWiedergabe.Eintrag] = [e]
	var ergebnis: JournalWiedergabe.Ergebnis = JournalWiedergabe.anwenden(eintraege, 0, 1,
			l.kern.kommando_dienst(), l.kern._lauf)
	assert_int(ergebnis.angewendet).is_equal(0)
	assert_str(String(ergebnis.stopp)).is_equal(String(JournalWiedergabe.STOPP_BESCHAEDIGT))
	l.kern._lauf.bis(l.basis_s + 2)
	assert_bool(_bytes_von(l.haus) == vorher).is_true()
