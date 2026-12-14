## Gesamttest zum Determinismus des Liniennetzes mit dem Szenario `LT` (Liniennetz Story 025, AC-55 bis
## AC-57, AC-62 Rest und AC-B1; ADR-0001, ADR-0005 §2). Die Story schreibt keine Produktionslogik.
##
## Der Aufbau ist der echte Kern (wie `liniennetz_kommandos_am_kern_test.gd`); Schiffe sitzt als
## [LiniennetzSrDouble] am Liniennetz. Die Läufe werden mit `EreignisLauf.bis` in Scheiben gerechnet, wie
## das Testgerüst des Kerns es tut: Scheibenende nach 1 s (sekundenweise live), nach 7 s und nach jedem
## Ereignis (nächster Eintrag der Warteschlange oder nächste Aktion). `linie_anlegen` ist kein Kommando
## des Liniennetzes (es ist Teil von `linie_kaufen`); das Szenario legt die Linien daher über den Zustand
## an, mit den Kennungen, die der Kern vergeben würde.
extends GdUnitTestSuite

const SZENARIO_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/szenario_lt.json"
const R1_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/regeldaten_r1.json"
const WELT_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/welt_haefen_1_bis_6.json"
const SPIELER: int = 1
const STUFE_ZWEI: int = 3
const TAG_S: int = 86400
const ENDE_TAG: int = 5
const SCHEIBE_EINS: int = 1
const SCHEIBE_SIEBEN: int = 7
## Scheibenende nach jedem Ereignis.
const SCHEIBE_EREIGNIS: int = 0
const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")


## Eine Aktion des Szenarios zu einer Sekunde.
class Aktion:
	extends RefCounted

	var zeit_s: int = 0
	var daten: Dictionary = {}


## Ein gebauter Lauf: Kern, Haus, Double und Protokoll der Prüfsummen an den Aktionssekunden.
class Lauf:
	extends RefCounted

	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Liniennetz
	var double: LiniennetzSrDouble
	var basis_s: int = 0
	var laufnummern: Dictionary[int, int] = {}
	var stand_je_aktion: Array[String] = []
	var linien_quellen: Array[int] = []
	var takt_zeiten: Array[int] = []


func _json(pfad: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(pfad)) as Dictionary


func _zahl(roh: Variant) -> int:
	var e: GanzzahlErgebnis = Ganzzahl.lesen(roh)
	assert_bool(e.ok).is_true()
	return e.wert


func _haefen(roh: Variant) -> Array[int]:
	var ergebnis: Array[int] = []
	for h: Variant in roh as Array:
		ergebnis.append(_zahl(h))
	return ergebnis


# Baut einen gestarteten Kern in Live mit Liniennetz an `liniennetz` und dem SR-Double am Haus.
func _bauen() -> Lauf:
	var l: Lauf = Lauf.new()
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.aus_abschnitt(_json(R1_PFAD)["liniennetz"])
	assert_bool(p.ok()).is_true()
	l.haus = Liniennetz.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(_json(WELT_PFAD)))
	l.sz = SzFabrik.sz_bauen()
	l.kern = Kern.new(l.sz.uhr, l.sz.scheibe, l.sz.speicher, l.sz.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	l.kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	l.kern.nachhol_sicherung_setzen(klasse_b[&"nachhol_sicherung_s"] as int)
	l.kern.ereignisse_je_sekunde_setzen(7000)
	l.kern.api_anmelden(&"fracht", &"FrachtApi", FrachtFake.new())
	l.kern.api_anmelden(&"schiffe", &"SchiffeApi", LiniennetzSrDouble.new(l.haus.api()))
	var vorgaben: Dictionary = {&"liniennetz": l.haus, l.sz.termine.schluessel(): l.sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		l.kern.modul_registrieren(system)
	assert_bool(l.kern.starten()).is_true()
	l.kern.stand_uebernehmen(l.sz.uhr.jetzt_s())
	l.kern.zeit_pruefen()
	assert_object(l.kern.kommando_dienst()).is_not_null()
	l.basis_s = l.kern.spielzeit_s()
	l.double = LiniennetzSrDouble.new(l.haus.api())
	l.haus._schiffe = l.double
	return l


# Die Aktionen des Szenarios in Dateireihenfolge, mit absoluter Sekunde. `ohne` nennt Arten, die ausfallen.
func _aktionen(basis_s: int, ohne: Array[String] = []) -> Array[Aktion]:
	var szenario: Dictionary = _json(SZENARIO_PFAD)
	var ergebnis: Array[Aktion] = []
	for roh: Dictionary in szenario["kommandos"] as Array:
		if ohne.has(roh["art"] as String):
			continue
		var a: Aktion = Aktion.new()
		a.zeit_s = basis_s + _zahl(roh["tag"]) * TAG_S + _zahl(roh["sekunde"])
		a.daten = roh
		ergebnis.append(a)
	# Bereit-Zeiten vor dem Taktwechsel: ein Tag vor ihm, damit der Zwischenstand sie schon trägt.
	var bereit: Aktion = Aktion.new()
	bereit.zeit_s = basis_s + TAG_S
	bereit.daten = {"art": "bereit", "besitzer": "1", "haefen": ["1", "2"]}
	ergebnis.insert(3, bereit)
	return ergebnis


func _linie_quelle(l: Lauf, besitzer: int) -> int:
	var nummer: int = l.laufnummern.get(besitzer, 0)
	l.laufnummern[besitzer] = nummer + 1
	return Kennungen.quelle_bilden(besitzer, nummer)


# Die Linie des Besitzers mit genau diesen Häfen im Zustand; sonst 0.
func _finde(l: Lauf, besitzer: int, haefen: Array[int]) -> int:
	for q: int in l.haus.zustand().quellen():
		var linie: Linie = l.haus.zustand().linie(q)
		if linie.besitzer == besitzer and linie.haefen == haefen:
			return q
	return 0


func _kommando(art: StringName, besitzer: int, linie: int, stufe: int = -1, eingriff: bool = false) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = besitzer
	k.nutzdaten[Liniennetz.NUTZ_LINIE] = linie
	if art == Liniennetz.ART_TAKT_SETZEN:
		k.nutzdaten[Liniennetz.NUTZ_STUFE] = stufe
	if eingriff:
		k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return k


# Führt eine Aktion in der Sekunde aus, in der die Spielzeit des Kerns steht.
func _ausfuehren(l: Lauf, a: Aktion) -> void:
	var besitzer: int = _zahl(a.daten["besitzer"])
	var haefen: Array[int] = _haefen(a.daten["haefen"])
	match a.daten["art"] as String:
		"linie_anlegen":
			var quelle: int = _linie_quelle(l, besitzer)
			l.haus.zustand().setzen(Linie.new(quelle, besitzer, haefen, _zahl(a.daten["stufe"])))
			l.linien_quellen.append(quelle)
		"bereit":
			var bl: int = _finde(l, besitzer, haefen)
			var vor: Dictionary = _json(SZENARIO_PFAD)["bereit_vor_taktwechsel"]
			var t_takt: int = l.basis_s + _zahl(vor["tag"]) * TAG_S + _zahl(vor["sekunde"])
			for sek: Variant in vor["hin_s_vorher"] as Array:
				l.double.reservieren(bl, Linie.Richtung.HIN, t_takt - _zahl(sek))
			for sek: Variant in vor["zurueck_s_vorher"] as Array:
				l.double.reservieren(bl, Linie.Richtung.ZURUECK, t_takt - _zahl(sek))
		"takt_setzen":
			var linie: int = _finde(l, besitzer, haefen)
			var k: Kommando = _kommando(Liniennetz.ART_TAKT_SETZEN, besitzer, linie, _zahl(a.daten["stufe"]), true)
			assert_bool(l.kern.kommando_dienst().kommando_senden(k).angenommen).is_true()
			l.takt_zeiten.append(a.zeit_s)
		"linie_aufloesen":
			var k2: Kommando = _kommando(Liniennetz.ART_LINIE_AUFLOESEN, besitzer, _finde(l, besitzer, haefen))
			assert_bool(l.kern.kommando_dienst().kommando_senden(k2).angenommen).is_true()


# Nächstes Scheibenende: je Modus 1 s, 7 s oder nächster Eintrag der Warteschlange; nie über `grenze_s`.
func _naechstes_ende(l: Lauf, modus: int, jetzt_s: int, grenze_s: int) -> int:
	var ziel: int = grenze_s
	if modus == SCHEIBE_EREIGNIS:
		var vorschau: Ereignis = l.kern.warteschlange().vorschau()
		if vorschau != null:
			ziel = mini(ziel, maxi(vorschau.zeit, jetzt_s + 1))
	else:
		ziel = mini(ziel, jetzt_s + modus)
	return ziel


# Rechnet von der Spielzeit bis `ende_s` in Scheiben des Modus und führt die Aktionen zu ihrer Sekunde aus.
# Nach jeder Aktionssekunde (nach Phase 255) wird die Prüfsumme in `stand_je_aktion` festgehalten.
func _laufen(l: Lauf, aktionen: Array[Aktion], ende_s: int, modus: int) -> void:
	var naechste: int = 0
	var jetzt: int = l.kern.spielzeit_s()
	while jetzt < ende_s:
		var grenze: int = ende_s
		if naechste < aktionen.size():
			grenze = mini(grenze, aktionen[naechste].zeit_s)
		var ziel: int = _naechstes_ende(l, modus, jetzt, grenze)
		l.kern._lauf.bis(ziel)
		jetzt = l.kern.spielzeit_s()
		if naechste < aktionen.size() and jetzt == aktionen[naechste].zeit_s:
			var zeit: int = jetzt
			while naechste < aktionen.size() and aktionen[naechste].zeit_s == zeit:
				_ausfuehren(l, aktionen[naechste])
				naechste += 1
			l.kern._lauf.bis(zeit)
			l.stand_je_aktion.append(_summe(l) + "|" + str(l.kern.fehler_wert()))
	l.kern._lauf.bis(ende_s)


func _summe(l: Lauf) -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(l.kern.abschnitte_schreiben())
	assert_bool(e.ok).is_true()
	return e.als_text()


func _bytes_von(system: Fachsystem) -> PackedByteArray:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = system.schluessel()
	s.version = system.version()
	system.abschnitt_schreiben(s)
	var e: WertbaumKodierer.Ergebnis = s.kodieren()
	assert_bool(e.ok).is_true()
	return e.bytes


func _protokoll(l: Lauf) -> Array[String]:
	var ergebnis: Array[String] = []
	for e: LiniennetzSrDouble.Eintrag in l.double.protokoll:
		ergebnis.append("%s %s %s %s" % [e.richtung, e.name, str(e.argumente), str(e.rueckgabe)])
	return ergebnis


func _komplett(modus: int) -> Lauf:
	var l: Lauf = _bauen()
	_laufen(l, _aktionen(l.basis_s), l.basis_s + ENDE_TAG * TAG_S, modus)
	return l


func _gleich(a: Lauf, b: Lauf) -> void:
	assert_array(b.stand_je_aktion).is_equal(a.stand_je_aktion)
	assert_str(_summe(b)).is_equal(_summe(a))
	assert_bool(_bytes_von(b.haus) == _bytes_von(a.haus)).is_true()
	assert_int(b.kern.fehler_wert()).is_equal(a.kern.fehler_wert())
	assert_array(_protokoll(b)).is_equal(_protokoll(a))


# AC-55
func test_ac55_live_und_nachholen_in_scheiben_sind_bitgleich_und_e_ist_null() -> void:
	var live: Lauf = _komplett(SCHEIBE_EINS)
	assert_int(live.kern.fehler_wert()).is_equal(0)
	assert_int(live.stand_je_aktion.size()).is_equal(5)
	assert_int(live.haus.zustand().anzahl()).is_equal(4)
	for modus: int in [SCHEIBE_SIEBEN, SCHEIBE_EREIGNIS]:
		_gleich(live, _komplett(modus))


# AC-55: Liniennetz plant keine eigenen Ereignisse, die Warteschlange hält nur fremde Ereignisse.
func test_ac55_liniennetz_plant_keine_eigenen_ereignisse() -> void:
	var l: Lauf = _bauen()
	var vorher: int = l.kern.warteschlange().groesse()
	_laufen(l, _aktionen(l.basis_s), l.basis_s + 3 * TAG_S, SCHEIBE_EREIGNIS)
	assert_int(l.haus.ereignisarten().size()).is_equal(0)
	assert_int(l.kern.warteschlange().groesse()).is_less_equal(vorher)
	assert_int(l.kern.fehler_wert()).is_equal(0)


# AC-56
func test_ac56_kontrollverlauf_ohne_takt_setzen_gleicht_dem_referenzlauf() -> void:
	var haupt: Lauf = _bauen()
	var aktionen: Array[Aktion] = _aktionen(haupt.basis_s)
	var halt_s: int = haupt.basis_s + 4 * TAG_S
	# Zwischenstand kurz vor dem Eingriff (Tag 2, Sekunde 0).
	_laufen(haupt, aktionen.slice(0, 4), haupt.basis_s + 2 * TAG_S - 1, SCHEIBE_EREIGNIS)
	var fork: KernFork = haupt.kern.fork(&"kontrolle", KernFork.KEIN_ERSATZ)
	assert_object(fork).is_not_null()
	var rest: Array[Aktion] = aktionen.slice(4, 7)
	_laufen(haupt, rest, halt_s + 1, SCHEIBE_EREIGNIS)
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, haupt.kern._log, 1, null)
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = halt_s
	assert_bool(kontrolle.rechnen(halt)).is_true()
	# Referenz: derselbe Lauf ohne das Kommando.
	var referenz: Lauf = _bauen()
	_laufen(referenz, _aktionen(referenz.basis_s, ["takt_setzen"] as Array[String]), halt_s - 1, SCHEIBE_EREIGNIS)
	assert_bool(_bytes_von(_liniennetz_im_fork(fork)) == _bytes_von(referenz.haus)).is_true()
	# Die spätere Linie (Tag 4) behält ihre geloggte quelle, im Kontrollverlauf wie im Referenzlauf.
	var spaet: int = haupt.linien_quellen[3]
	var fork_haus: Liniennetz = _liniennetz_im_fork(fork) as Liniennetz
	fork_haus.zustand().setzen(Linie.new(spaet, SPIELER, [1, 3] as Array[int], STUFE_ZWEI))
	referenz.haus.zustand().setzen(Linie.new(spaet, SPIELER, [1, 3] as Array[int], STUFE_ZWEI))
	assert_bool(fork_haus.zustand().hat(spaet)).is_true()
	assert_bool(_bytes_von(fork_haus) == _bytes_von(referenz.haus)).is_true()
	assert_int(fork_haus.zustand().linie(spaet).quelle).is_equal(haupt.haus.zustand().linie(spaet).quelle)


func _liniennetz_im_fork(fork: KernFork) -> Fachsystem:
	for system: Fachsystem in fork.systeme():
		if system.schluessel() == &"liniennetz":
			return system
	fail("Liniennetz im Fork fehlt")
	return null


# Stand des Hauptverlaufs, der ein Fork nicht ändern darf.
func _haupt_stand(l: Lauf) -> Array:
	return [_summe(l), _bytes_von(l.haus), l.kern._log.groesse(), l.kern.fehler_wert()]


func _fork_rechnen(l: Lauf) -> KernFork:
	var fork: KernFork = l.kern.fork(&"versuch", KernFork.KEIN_ERSATZ)
	assert_object(fork).is_not_null()
	var linie: int = l.linien_quellen[0]
	var aufzuloesen: int = l.linien_quellen[1]
	assert_bool(fork.kommandos.kommando_senden(
			_kommando(Liniennetz.ART_TAKT_SETZEN, SPIELER, linie, 1)).angenommen).is_true()
	assert_bool(fork.kommandos.kommando_senden(
			_kommando(Liniennetz.ART_LINIE_AUFLOESEN, SPIELER, aufzuloesen)).angenommen).is_true()
	fork.bis(fork.spielzeit_s() + 60)
	return fork


# AC-57
func test_ac57_verworfener_fork_laesst_den_hauptverlauf_unveraendert_und_zwei_forks_gleichen_sich() -> void:
	var l: Lauf = _bauen()
	_laufen(l, _aktionen(l.basis_s).slice(0, 4), l.basis_s + TAG_S + 1, SCHEIBE_EREIGNIS)
	var vorher: Array = _haupt_stand(l)
	var eins: KernFork = _fork_rechnen(l)
	var zwei: KernFork = _fork_rechnen(l)
	assert_int((_liniennetz_im_fork(eins) as Liniennetz).zustand().linie(l.linien_quellen[0]).takt_stufe).is_equal(1)
	assert_int((_liniennetz_im_fork(eins) as Liniennetz).zustand().linie(l.linien_quellen[1]).status) \
			.is_equal(Linie.Status.AUFGELOEST)
	assert_bool(_bytes_von(_liniennetz_im_fork(eins)) == _bytes_von(_liniennetz_im_fork(zwei))).is_true()
	assert_int(eins.zustand_pruefsumme()).is_equal(zwei.zustand_pruefsumme())
	assert_int(eins.fehler_wert()).is_equal(0)
	var nachher: Array = _haupt_stand(l)
	assert_str(nachher[0] as String).is_equal(vorher[0] as String)
	assert_bool((nachher[1] as PackedByteArray) == (vorher[1] as PackedByteArray)).is_true()
	assert_int(nachher[2] as int).is_equal(vorher[2] as int)
	assert_int(nachher[3] as int).is_equal(vorher[3] as int)
	# Der Hauptverlauf rechnet danach ungestört weiter.
	assert_int(l.haus.zustand().linie(l.linien_quellen[0]).takt_stufe).is_equal(STUFE_ZWEI)


# AC-62 (Rest)
func test_ac62_nach_takt_setzen_liefert_abfahrten_neu_die_wartenden_und_plant_nichts() -> void:
	var l: Lauf = _bauen()
	var aktionen: Array[Aktion] = _aktionen(l.basis_s)
	_laufen(l, aktionen.slice(0, 5), l.basis_s + 2 * TAG_S + 1, SCHEIBE_EREIGNIS)
	var linie: int = l.linien_quellen[0]
	assert_int(l.haus.zustand().linie(linie).takt_stufe).is_equal(1)
	var schlange: int = l.kern.warteschlange().groesse()
	var t: int = l.kern.spielzeit_s()
	assert_int(l.double.neu(linie, Linie.Richtung.HIN, 2, t).size()).is_equal(2)
	assert_int(l.double.neu(linie, Linie.Richtung.ZURUECK, 1, t).size()).is_equal(1)
	assert_int(l.kern.warteschlange().groesse()).is_equal(schlange)
	assert_int(l.kern.fehler_wert()).is_equal(0)
	assert_bool(l.double.namen().has(&"takt_geaendert")).is_true()


# AC-B1
func test_ac_b1_zugriffszaehler_aendert_pruefsumme_abschnitt_und_kopie_in_live_nachholen_und_fork_nicht() -> void:
	for modus: int in [SCHEIBE_EINS, SCHEIBE_SIEBEN, SCHEIBE_EREIGNIS]:
		var ohne: Lauf = _bauen()
		var mit: Lauf = _bauen()
		var zaehler: LiniennetzZustand.ZaehlenderZugriff = LiniennetzZustand.ZaehlenderZugriff.new()
		mit.haus.zustand().zaehler_setzen(zaehler)
		var ende: int = ohne.basis_s + ENDE_TAG * TAG_S
		_laufen(ohne, _aktionen(ohne.basis_s), ende, modus)
		_laufen(mit, _aktionen(mit.basis_s), ende, modus)
		assert_int(zaehler.summe()).is_greater(0)
		_gleich(ohne, mit)
		assert_bool(_bytes_von(mit.haus.kopieren()) == _bytes_von(ohne.haus.kopieren())).is_true()
	# Fork: dieselben Kommandos auf Läufen mit und ohne Zähler, Zwischenstand nach Tag 0.
	var f_ohne: Lauf = _bauen()
	var f_mit: Lauf = _bauen()
	f_mit.haus.zustand().zaehler_setzen(LiniennetzZustand.ZaehlenderZugriff.new())
	for l: Lauf in [f_ohne, f_mit]:
		_laufen(l, _aktionen(l.basis_s).slice(0, 4), l.basis_s + TAG_S + 1, SCHEIBE_EREIGNIS)
	var fork_ohne: KernFork = _fork_rechnen(f_ohne)
	var fork_mit: KernFork = _fork_rechnen(f_mit)
	assert_int(fork_mit.zustand_pruefsumme()).is_equal(fork_ohne.zustand_pruefsumme())
	assert_bool(_bytes_von(_liniennetz_im_fork(fork_mit)) == _bytes_von(_liniennetz_im_fork(fork_ohne))).is_true()
