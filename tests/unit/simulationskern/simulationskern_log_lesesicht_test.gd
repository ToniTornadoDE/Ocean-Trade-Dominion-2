## Story simulationskern/062: Log-Lesesicht mit Nutzdaten und Besuchsgrenze (ADR-0005 §7, Nachtrag 2026-12-15).
## Echter Kern über [SzFabrik]; AC-4 zusätzlich an [KommandoLog] mit den Zahlen der Story.
extends GdUnitTestSuite

const SCHLUESSEL: StringName = &"wirtschaft"
const ART: StringName = TestSystemKommandos.ART_B


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var pause_s: int = 0


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	assert_bool(a.kern.klasse_b_uebernehmen(daten["klasse_b"] as Dictionary)).is_true()
	a.pause_s = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)[&"besuch_pause_s"] as int
	a.kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {SCHLUESSEL: TestSystemKommandos.new(SCHLUESSEL)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	return a


func _live(a: Aufbau) -> void:
	a.kern.stand_uebernehmen(a.sz.uhr.jetzt_s())
	a.kern.zeit_pruefen()
	assert_str(String(a.kern.zustand())).is_equal("live")


# Öffnen nach Pause: Kern holt nach, bis er wieder live ist.
func _oeffnen(a: Aufbau) -> void:
	a.kern.sichtbarkeit_setzen(false)
	a.sz.speicher.ausliefern()
	a.sz.uhr.vorwaerts(a.pause_s + 10)
	a.kern.sichtbarkeit_setzen(true)
	a.sz.speicher.ausliefern()
	a.kern.zeit_pruefen()
	var n: int = 0
	while a.kern.arbeit_offen() and n < 10000:
		a.kern.bild()
		n += 1
	a.sz.speicher.ausliefern()


func _senden(a: Aufbau, nutzdaten: Dictionary = {}, besitzer: int = KommandoDienst.BESITZER_SPIELER) -> int:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = besitzer
	k.nutzdaten = nutzdaten
	var e: PruefErgebnis = a.kern.kommando_dienst().kommando_senden(k)
	a.sz.speicher.ausliefern()
	assert_bool(e.angenommen or e.offen).is_true()
	return e.log_index


func test_ac1_nutzdaten_tief_kopiert_ohne_neue_quellen() -> void:
	var a: Aufbau = _bauen()
	_live(a)
	var nutz: Dictionary = {"linie": 7, "hafenfolge": [1, 2], KommandoDienst.NUTZ_STAMM_NEU: 1}
	var index: int = _senden(a, nutz)
	var port: LesesichtPort = a.kern.lesesicht_port()
	var erster: Array[LogEintrag] = port.log_lesen(index, 1)
	assert_int(erster.size()).is_equal(1)
	assert_int(erster[0].nutzdaten["linie"] as int).is_equal(7)
	assert_array(erster[0].nutzdaten["hafenfolge"] as Array).is_equal([1, 2])
	assert_bool(erster[0].nutzdaten.has(KommandoDienst.NUTZ_NEUE_QUELLEN)).is_false()
	erster[0].nutzdaten["linie"] = 99
	(erster[0].nutzdaten["hafenfolge"] as Array).append(3)
	var zweiter: Array[LogEintrag] = port.log_lesen(index, 1)
	assert_int(zweiter[0].nutzdaten["linie"] as int).is_equal(7)
	assert_array(zweiter[0].nutzdaten["hafenfolge"] as Array).is_equal([1, 2])


func test_ac1_aenderung_der_kopie_erreicht_das_log_nicht() -> void:
	var a: Aufbau = _bauen()
	_live(a)
	var index: int = _senden(a, {KommandoDienst.NUTZ_STAMM_NEU: 1})
	var port: LesesichtPort = a.kern.lesesicht_port()
	port.log_lesen(index, 1)[0].nutzdaten[KommandoDienst.NUTZ_STAMM_NEU] = 5
	var wertbaum: Array = a.kern.fork(&"prognose", KernFork.KEIN_ERSATZ) \
			.register.log_lesen(index, 1).map(func(e: LogEintrag) -> Variant: return e.nutzdaten)
	assert_int((wertbaum[0] as Dictionary)[KommandoDienst.NUTZ_STAMM_NEU] as int).is_equal(1)


func test_ac2_oeffnen_setzt_grenze_auf_logsize() -> void:
	var a: Aufbau = _bauen()
	_live(a)
	_senden(a)
	_senden(a)
	_oeffnen(a)
	var port: LesesichtPort = a.kern.lesesicht_port()
	assert_int(port.besuch_log_beginn()).is_equal(2)
	var danach: int = _senden(a)
	assert_int(danach).is_greater_equal(port.besuch_log_beginn())
	assert_int(port.log_lesen(0, 10).size()).is_equal(3)
	assert_int(port.log_lesen(0, 10)[1].log_index).is_less(port.besuch_log_beginn())


func test_ac3_ohne_oeffnen_und_leeres_log_ist_null() -> void:
	var a: Aufbau = _bauen()
	assert_int(a.kern.lesesicht_port().besuch_log_beginn()).is_equal(0)
	_live(a)
	assert_int(a.kern.lesesicht_port().besuch_log_beginn()).is_equal(0)


func test_ac4_ableitung_mit_den_zahlen_der_story() -> void:
	var log: KommandoLog = KommandoLog.new()
	for t: int in [100, 5000, 5100]:
		var k: Kommando = Kommando.new()
		k.besitzer = KommandoDienst.BESITZER_SPIELER
		k.zeitstempel = t
		log.anhaengen(k)
	assert_int(log.besuch_beginn_ableiten(5200, 1800, KommandoDienst.BESITZER_SPIELER)).is_equal(1)
	assert_int(log.besuch_beginn_ableiten(9000, 1800, KommandoDienst.BESITZER_SPIELER)).is_equal(3)
	assert_int(KommandoLog.new().besuch_beginn_ableiten(5200, 1800, KommandoDienst.BESITZER_SPIELER)).is_equal(0)


func _geladen(zuletzt_aktiv_s: int, uhr_s: int) -> Aufbau:
	var b: Aufbau = _bauen()
	b.sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	b.sz.speicher.klein_schreiben(&"zuletzt_aktiv", zuletzt_aktiv_s)
	b.sz.speicher.ausliefern()
	var stand: LadeStand = LadeStand.new()
	for schreiber: AbschnittSchreiber in b.kern.abschnitte_schreiben(true):
		if schreiber.schluessel == KernAbschnitt.SCHLUESSEL:
			var teil: KernAbschnitt = KernAbschnitt.lesen(schreiber.werte())
			stand.fehler_wert = teil.fehler_wert
			stand.besitz = teil.besitz
			stand.schlange = teil.schlange
			stand.welt_seed = teil.welt_seed
			stand.zufall = teil.zufall
		else:
			stand.abschnitte[String(schreiber.schluessel)] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	for t: int in [100, 5000, 5100]:
		var k: Kommando = Kommando.new()
		k.art = ART
		k.besitzer = KommandoDienst.BESITZER_SPIELER
		k.zeitstempel = t
		stand.log.append(k)
	stand.log_ende = 3
	stand.kopf.spielzeit_s = 5200
	stand.kopf.regeldaten_version = b.sz.regeln.version()
	b.sz.uhr.setzen(uhr_s)
	assert_bool(b.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	b.sz.speicher.ausliefern()
	assert_str(String(b.kern.lade_grund())).is_equal("")
	return b


func test_ac4_laden_mit_fortgesetztem_besuch_leitet_aus_dem_log_ab() -> void:
	var b: Aufbau = _geladen(5200, 5200 + 10)
	assert_int(b.kern.lesesicht_port().besuch_log_beginn()).is_equal(1)


func test_ac4_laden_mit_oeffnen_setzt_grenze_auf_logsize() -> void:
	var b: Aufbau = _geladen(5200, 5200 + 400)
	assert_int(b.kern.lesesicht_port().besuch_log_beginn()).is_equal(3)


func test_ac5_fork_liest_eigenes_log_und_grenze_des_hauptverlaufs() -> void:
	var a: Aufbau = _bauen()
	_live(a)
	_senden(a)
	_oeffnen(a)
	var haupt: LesesichtPort = a.kern.lesesicht_port()
	var fork: KernFork = a.kern.fork(&"prognose", KernFork.KEIN_ERSATZ)
	assert_int(fork.register.besuch_log_beginn()).is_equal(haupt.besuch_log_beginn())
	assert_int(fork.lesesichten.besuch_log_beginn()).is_equal(haupt.besuch_log_beginn())
	assert_int(fork.register.log_lesen(0, 10).size()).is_equal(haupt.log_lesen(0, 10).size())
	_senden(a)
	assert_int(fork.register.besuch_log_beginn()).is_equal(1)
	var im_fork: PruefErgebnis = fork.kommandos.kommando_senden(_kommando())
	assert_bool(im_fork.angenommen).is_true()
	assert_int(fork.register.log_lesen(0, 10).size()).is_equal(2)
	assert_int(haupt.log_lesen(0, 10).size()).is_equal(2)
	assert_int(fork.lesesichten.log_lesen(0, 10).size()).is_equal(2)
	assert_int(a.kern.lesesicht_port().log_lesen(0, 10).size()).is_equal(2)


func _kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	return k


func test_ac6_max_n_und_index_ausserhalb() -> void:
	var a: Aufbau = _bauen()
	_live(a)
	for i: int in 3:
		_senden(a)
	var port: LesesichtPort = a.kern.lesesicht_port()
	assert_int(port.log_lesen(1, 1).size()).is_equal(1)
	assert_int(port.log_lesen(1, 10).size()).is_equal(2)
	assert_int(port.log_lesen(3, 5).size()).is_equal(0)
	assert_int(port.log_lesen(-4, 2).size()).is_equal(2)
	assert_int(port.log_lesen(99, 5).size()).is_equal(0)
	assert_int(port.log_lesen(0, 0).size()).is_equal(0)
