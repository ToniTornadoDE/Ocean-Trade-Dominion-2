## Prognose Story 010: Wartet außerhalb von Live und Rückfall nach Nachholen (GDD AC-30, AC-28 Teil Rückfall).
## Integrationstest mit echtem Kern ([EchterKernAufbau]); Uhr, Scheibe und Speicher sind Fakes.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const PLANER_DOUBLE: GDScript = preload("res://tests/support/testsysteme/test_prognose_rechner.gd")

var _a: EchterKernAufbau


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	EINSTELLUNGEN.verdrahten(_a.kern.prognose as Prognose)


func _prognose() -> Prognose:
	return _a.kern.prognose as Prognose


func _kandidaten(anzahl: int = 1) -> Array[Kommando]:
	var k: Array[Kommando] = []
	for i: int in anzahl:
		var kommando: Kommando = Kommando.new()
		kommando.art = &"takt_setzen"
		kommando.besitzer = 1
		k.append(kommando)
	return k


# Rückstand in der Größe, bei der der Kern nach Nachholen fällt (über `live_rueckstand_max_s`).
func _nachholen_erzwingen() -> void:
	_a.uhr.vorwaerts(60)
	_a.kern.zeit_pruefen()
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))


# Bilder, bis der Kern in Live ist; verarbeitet in Live höchstens das erste Bild nicht (die Schleife endet davor).
func _bis_live() -> void:
	var n: int = 0
	while _a.kern.zustand() != KernZustand.LIVE and n < 100000:
		_a.kern.bild()
		n += 1
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.LIVE))


# AC-1: Nachholen, Kandidaten geliefert: kein Fork, Zustand Wartet; beim Wechsel auf Live startet der Lauf.
func test_ac1_nachholen_startet_keinen_lauf_und_wartet() -> void:
	var p: Prognose = _prognose()
	_nachholen_erzwingen()
	var nummer: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(2), &"oeffnen")
	for i: int in 3:
		_a.kern.bild()
		if _a.kern.zustand() != KernZustand.NACHHOLEN:
			break
		assert_int(p.forks_angelegt()).is_equal(0)
		assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_WARTET))
	assert_int(p.lesesicht().anforderungsnummer).is_equal(nummer)
	assert_array(p.laeufe()).is_empty()


# AC-1 „Laden“: Der Kern steht nachweislich in Laden (nicht gegründet), bild() startet keinen Lauf; nach dem Gründen und
# dem Wechsel auf Live startet der Lauf mit dessen Startsekunde.
func test_ac1_laden_startet_keinen_lauf_und_wartet() -> void:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	var p: Prognose = a.kern.prognose as Prognose
	EINSTELLUNGEN.verdrahten(p)
	assert_str(String(a.kern.zustand())).is_equal(String(KernZustand.LADEN))
	var nummer: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(2), &"oeffnen")
	a.kern.bild()
	assert_str(String(a.kern.zustand())).is_equal(String(KernZustand.LADEN))
	assert_int(p.forks_angelegt()).is_equal(0)
	assert_array(p.laeufe()).is_empty()
	assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_WARTET))
	assert_int(p.lesesicht().anforderungsnummer).is_equal(nummer)
	assert_bool(a.gruenden()).is_true()
	a.bestuecken()
	var n: int = 0
	while a.kern.zustand() != KernZustand.LIVE and n < 100000:
		a.kern.zeit_pruefen()
		a.kern.bild()
		n += 1
	assert_str(String(a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(p.forks_angelegt()).is_equal(0)
	assert_int(p.laeufe().size()).is_equal(0)
	var start_s: int = a.kern.spielzeit_s()
	a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(1)
	assert_int(p.laeufe()[0].start_s).is_equal(start_s)
	assert_int(p.laeufe()[0].nummer).is_equal(nummer)
	assert_int(p.forks_angelegt()).is_equal(3)


func test_ac1_wechsel_auf_live_startet_mit_dessen_startsekunde() -> void:
	var p: Prognose = _prognose()
	_nachholen_erzwingen()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(2), &"oeffnen")
	_bis_live()
	assert_int(p.forks_angelegt()).is_equal(0)
	var start_s: int = _a.kern.spielzeit_s()
	_a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(1)
	assert_int(p.laeufe()[0].start_s).is_equal(start_s)
	assert_int(p.forks_angelegt()).is_equal(3)


func test_ac1_andere_oberflaeche_ersetzt_die_wartenden_kandidaten() -> void:
	var p: Prognose = _prognose()
	_nachholen_erzwingen()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(2), &"oeffnen")
	var zweite: int = p.lauf_anfordern(&"werft", _kandidaten(1), &"oeffnen")
	assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_WARTET))
	assert_int(p.lesesicht().anforderungsnummer).is_equal(zweite)
	_bis_live()
	_a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(1)
	assert_int(p.laeufe()[0].nummer).is_equal(zweite)
	assert_int(p.laeufe()[0].kandidaten.size()).is_equal(1)
	assert_int(p.forks_angelegt()).is_equal(2)


func test_ac1_pausiert_aendert_in_wartet_nichts() -> void:
	var p: Prognose = _prognose()
	_nachholen_erzwingen()
	var nummer: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(2), &"oeffnen")
	_a.kern.sichtbarkeit_setzen(false)
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.PAUSIERT))
	_a.kern.bild()
	assert_int(p.forks_angelegt()).is_equal(0)
	assert_bool(p.anforderungen_offen()).is_true()
	assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_WARTET))
	assert_int(p.lesesicht().anforderungsnummer).is_equal(nummer)


# AC-2: Lauf mit 2 offenen Kandidaten, Rückfall nach Nachholen: Forks verworfen, Wartet, Neustart mit neuer Startsekunde.
func test_ac2_rueckfall_verwirft_forks_und_wartet_mit_den_kandidaten() -> void:
	var p: Prognose = _prognose()
	var nummer: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(2), &"oeffnen")
	_a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(1)
	var start_alt_s: int = p.laeufe()[0].start_s
	_a.uhr.vorwaerts(3600)
	_a.kern.zeit_pruefen()
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	_a.kern.bild()
	assert_array(p.laeufe()).is_empty()
	assert_bool(p.rechner().hat_arbeit()).is_false()
	assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_WARTET))
	assert_int(p.lesesicht().anforderungsnummer).is_equal(nummer)
	var forks_vorher: int = p.forks_angelegt()
	_bis_live()
	assert_int(p.forks_angelegt()).is_equal(forks_vorher)
	_a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(1)
	var lauf: Prognose.Lauf = p.laeufe()[0]
	assert_int(lauf.nummer).is_equal(nummer)
	assert_int(lauf.kandidaten.size()).is_equal(2)
	assert_int(lauf.start_s).is_greater(start_alt_s)
	assert_int(lauf.start_s).is_equal(_a.kern.spielzeit_s())
	assert_int(p.forks_angelegt()).is_equal(forks_vorher + 3)
	assert_int(p.lesesicht().anforderungsnummer).is_equal(nummer)


# `kommando_senden` arbeitet auf einer Kopie ([KommandoDienst]); die wieder eingereihten Kandidaten bleiben unverändert,
# rueckfall() braucht also keine Kopien.
func test_rueckfall_reiht_unveraenderte_kandidaten_ein() -> void:
	var p: Prognose = _prognose()
	var k: Array[Kommando] = _kandidaten(2)
	p.lauf_anfordern(&"brennpunkt", k, &"oeffnen")
	_a.kern.bild()
	for kommando: Kommando in k:
		assert_int(kommando.eingriff_id).is_equal(0)
		assert_int(kommando.zeitstempel).is_equal(0)
		assert_dict(kommando.nutzdaten).is_empty()
	p.rechner().verwerfen()
	assert_bool(p.anforderungen_offen()).is_true()
	_a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(1)
	assert_int(p.laeufe()[0].kandidaten.size()).is_equal(2)
	assert_int(p.forks_angelegt()).is_equal(6)


# Mehrere Nachholen-Durchläufe nach dem Rückfall reihen die Anforderung nicht doppelt ein.
func test_rueckfall_mehrere_nachholen_bilder_stellen_eine_anforderung_ein() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(2), &"oeffnen")
	_a.kern.bild()
	_a.uhr.vorwaerts(3600)
	_a.kern.zeit_pruefen()
	var n: int = 0
	while _a.kern.zustand() == KernZustand.NACHHOLEN and n < 100000:
		_a.kern.bild()
		n += 1
		assert_int(p.laeufe().size()).is_equal(0)
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	# Genau eine wartende Anforderung: Ein Bild in Live startet einen Lauf, danach wartet nichts mehr.
	_a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(1)
	assert_bool(p.anforderungen_offen()).is_false()


# Eine neuere, unterdrückte Anforderung (kein Kandidat übrig) heißt: Oberfläche ohne Kandidaten, nichts wartet nach dem Rückfall.
func test_rueckfall_ohne_aktuelle_kandidaten_stellt_nichts_ein() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(2), &"oeffnen")
	_a.kern.bild()
	p.lauf_anfordern(&"brennpunkt", [] as Array[Kommando], &"wahl")
	p.rechner().verwerfen()
	assert_bool(p.anforderungen_offen()).is_false()


# Geschlossene Oberfläche (lauf_verwerfen) und danach Rückfall: nichts wartet.
func test_geschlossene_oberflaeche_bleibt_nach_rueckfall_ruht() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(2), &"oeffnen")
	_a.kern.bild()
	p.lauf_verwerfen(&"schliessen")
	p.rechner().verwerfen()
	assert_bool(p.anforderungen_offen()).is_false()
	assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_RUHT))


# Eine wartende neuere Anforderung hat Vorrang vor der Wiedereinstellung des verworfenen Laufs.
func test_rueckfall_ueberschreibt_keine_neuere_wartende_anforderung() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(2), &"oeffnen")
	_a.kern.bild()
	var neu: int = p.lauf_anfordern(&"werft", _kandidaten(1), &"oeffnen")
	p.rechner().verwerfen()
	assert_int(p.lesesicht().anforderungsnummer).is_equal(neu)
	_a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(1)
	assert_int(p.laeufe()[0].kandidaten.size()).is_equal(1)


# AC-3: Der Planer verwirft außerhalb von Live die Forks, gibt der Prognose kein Budget und behält den Rechner.
func test_ac3_planer_behaelt_den_rechner_und_gibt_kein_budget() -> void:
	var rechner: TestPrognoseRechner = PLANER_DOUBLE.new()
	var planer: RechenPlaner = _a.kern.rechen_planer()
	planer.prognose_setzen(rechner)
	_nachholen_erzwingen()
	_a.kern.bild()
	assert_bool(rechner.verworfen).is_true()
	assert_int(rechner.aufrufe).is_equal(0)
	assert_object(planer.prognose()).is_same(rechner)
