## Fracht Story 026 AC-B2 (S17-01b): `fracht_entsteht` und `nachfrage_wandel` im echten Kern.
## Der Kern bindet die Zufallsquellen, reiht bei der Gründung ein und schreibt das Folgeereignis fort.
## Regionen setzt der Test aus `FN-Welt12` (der Kern kennt Fracht nicht; die Weltdaten der Fixture `M` haben nur 4 Häfen).
extends GdUnitTestSuite

const WELT_SEED: int = 20261214
const TAG_S: int = 86400
const PHASEN: Dictionary = {&"nachfrage_wandel": 5, &"fracht_entsteht": 10, &"fracht_start": 20,
		&"nachfrage_phase": 30}


## Fracht, die die Zeiten ihrer Ereignisse mitschreibt.
class ZaehlFracht extends Fracht:
	var wandel_zeiten: Array[int] = []
	var entsteht_zeiten: Array[int] = []

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		if ereignis.art == Fracht.EREIGNIS_NACHFRAGE_WANDEL:
			wandel_zeiten.append(ereignis.zeit)
		else:
			entsteht_zeiten.append(ereignis.zeit)
		super.ereignis_behandeln(ereignis)


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: ZaehlFracht
	var start_s: int = 0


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = ZaehlFracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	var regionen: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		regionen[h] = FnWelt12.region(h)
	a.haus.regionen_setzen(regionen)
	var regeln: Regeldaten = Regeldaten.new(1, null, PHASEN)
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, regeln, null, KernEinstellungen.new())
	a.kern.ereignisplan_anmelden(&"fracht")
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"fracht": a.haus}):
		a.kern.modul_registrieren(system)
	a.kern.api_anmelden(&"fracht", &"FrachtApi", a.haus.api())
	a.kern.api_anmelden(&"engpass", &"EngpassApi", EngpassDouble.new())
	a.kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	assert_bool(a.kern.starten()).is_true()
	a.start_s = a.sz.uhr.jetzt_s()
	return a


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 1
	g.welt_seed = WELT_SEED
	return g


# Rechnet die Uhr um [param sekunden] vor, in Schritten zu einer Stunde.
func _vorrechnen(a: Aufbau, sekunden: int) -> void:
	for i: int in sekunden / 3600:
		a.sz.uhr.vorwaerts(3600)
		a.kern.zeit_pruefen()
		var n: int = 0
		while a.kern.arbeit_offen() and n < 10000:
			a.kern.bild()
			n += 1


func _anzahl_art(a: Aufbau, art: StringName) -> int:
	var n: int = 0
	for e: Ereignis in a.kern.warteschlange().eintraege_kopieren():
		if e.art == art:
			n += 1
	return n


# AC-B2: Gründung reiht je Hafen mit Aufkommen genau ein `fracht_entsteht` und ein `nachfrage_wandel` ein.
func test_acb2_gruendung_reiht_ein_je_hafen_ein_entsteht_und_ein_wandel() -> void:
	var a: Aufbau = _bauen()
	assert_int(a.kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	assert_int(_anzahl_art(a, &"nachfrage_wandel")).is_equal(1)
	assert_int(_anzahl_art(a, &"fracht_entsteht")).is_equal(FnWelt12.ANZAHL)
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-B2: Im Lauf entsteht Fracht, das Folgeereignis ist eingereiht und `nachfrage_wandel` wirkt an zwei Folgetagen.
func test_acb2_ladung_entsteht_folgeereignis_eingereiht_und_wandel_an_zwei_tagen() -> void:
	var a: Aufbau = _bauen()
	a.kern.welt_gruenden(_gruendung())
	_vorrechnen(a, 2 * TAG_S + 7200)
	assert_str(String(a.kern.zustand())).is_equal("live")
	assert_int(a.haus.zustand().ladungen_anzahl()).is_greater(0)
	assert_int(a.haus.entsteht_zeiten.size()).is_greater(FnWelt12.ANZAHL)
	assert_int(_anzahl_art(a, &"fracht_entsteht")).is_equal(FnWelt12.ANZAHL)
	var tag0: int = a.start_s - (a.start_s % TAG_S)
	assert_array(a.haus.wandel_zeiten).is_equal([tag0 + TAG_S, tag0 + 2 * TAG_S] as Array[int])
	assert_int(_anzahl_art(a, &"nachfrage_wandel")).is_equal(1)
	assert_int(a.kern.fehler_wert()).is_equal(0)


func _fracht_werte(system: Fachsystem) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = system.schluessel()
	s.version = system.version()
	system.abschnitt_schreiben(s)
	return s.werte()


func _fracht_im_fork(fork: KernFork) -> Fachsystem:
	for system: Fachsystem in fork.systeme():
		if system.schluessel() == &"fracht":
			return system
	return null


# AC-48 über den echten Kern: Der Fork rechnet 24 h voraus und wird verworfen; der Hauptverlauf bleibt unverändert,
# und der Stand `fracht` des Forks gleicht dem des Hauptverlaufs 24 h später (der Zufall ist je Fork neu gebunden).
func test_ac48_fork_im_echten_kern_aendert_hauptverlauf_nicht_und_gleicht_ihm_nach_24_stunden() -> void:
	var a: Aufbau = _bauen()
	a.kern.welt_gruenden(_gruendung())
	_vorrechnen(a, TAG_S + 43200)
	var vorher: Array = _fracht_werte(a.haus)
	var ladungen: int = a.haus.zustand().ladungen_anzahl()
	assert_int(ladungen).is_greater(0)
	var fehler_vorher: int = a.kern.fehler_wert()
	var ziel: int = a.kern.spielzeit_s() + TAG_S
	var fork: KernFork = a.kern.fork(&"prognose", 0)
	assert_object(fork).is_not_null()
	fork.bis(ziel)
	var im_fork: Array = _fracht_werte(_fracht_im_fork(fork))
	assert_int(fork.spielzeit_s()).is_equal(ziel)
	assert_array(_fracht_werte(a.haus)).is_equal(vorher)
	assert_int(a.haus.zustand().ladungen_anzahl()).is_equal(ladungen)
	assert_int(a.kern.fehler_wert()).is_equal(fehler_vorher)
	assert_int(fork.fehler_wert()).is_equal(0)
	_vorrechnen(a, TAG_S)
	assert_int(a.kern.spielzeit_s()).is_equal(ziel)
	assert_array(im_fork).is_equal(_fracht_werte(a.haus))


# Stand eines laufenden Kerns als Ladestand (Platz-Sicht mit `kern`, Seed und Zufall).
func _stand_von(a: Aufbau) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for schreiber: AbschnittSchreiber in a.kern.abschnitte_schreiben(true):
		if schreiber.schluessel == KernAbschnitt.SCHLUESSEL:
			var kern_teil: KernAbschnitt = KernAbschnitt.lesen(schreiber.werte())
			stand.fehler_wert = kern_teil.fehler_wert
			stand.besitz = kern_teil.besitz
			stand.schlange = kern_teil.schlange
			stand.welt_seed = kern_teil.welt_seed
			stand.zufall = kern_teil.zufall
			stand.log_ende = kern_teil.log_ende
			stand.log_beginn = kern_teil.log_beginn
		else:
			stand.abschnitte[String(schreiber.schluessel)] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.kopf.spielzeit_s = a.kern.spielzeit_s()
	stand.kopf.regeldaten_version = 1
	return stand


# AC-45 über den echten Kern: gespeichert bei 12 h mit wartenden und fahrenden Ladungen und aktivem Faktor an
# Hamburg, in einem frischen Kern geladen und gleich lang weitergerechnet gleicht dem Lauf ohne Speichern.
func test_ac45_geladener_kern_rechnet_wie_lauf_ohne_speichern_weiter() -> void:
	var a: Aufbau = _bauen()
	a.kern.welt_gruenden(_gruendung())
	a.haus.api().linie_angelegt(8388608)
	a.haus.api().linie_bedient(8388608, true)
	assert_bool(a.haus.api().nachfrage_faktor(1, 1500, 172800)).is_true()
	_vorrechnen(a, 43200)
	assert_int(a.haus.zustand().ladungen_anzahl()).is_greater(0)
	var stand: LadeStand = _stand_von(a)
	var b: Aufbau = _bauen()
	b.sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	b.sz.uhr.setzen(a.sz.uhr.jetzt_s())
	assert_bool(b.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	b.kern.zeit_pruefen()
	assert_str(String(b.kern.zustand())).is_equal("live")
	assert_int(b.kern.fehler_wert()).is_equal(0)
	assert_array(_fracht_werte(b.haus)).is_equal(_fracht_werte(a.haus))
	_vorrechnen(a, 172800)
	_vorrechnen(b, 172800)
	assert_int(b.kern.spielzeit_s()).is_equal(a.kern.spielzeit_s())
	assert_int(b.kern.fehler_wert()).is_equal(0)
	assert_array(_fracht_werte(b.haus)).is_equal(_fracht_werte(a.haus))
