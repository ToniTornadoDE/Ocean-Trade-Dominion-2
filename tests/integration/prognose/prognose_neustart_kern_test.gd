## Prognose Story 011: Ersetzen, Neustart und Verwerfen mit echtem Kern (GDD AC-5, AC-27, AC-28; ADR-0006 §2).
## Kern und Fachsysteme sind echt ([EchterKernAufbau]); Uhr, Scheibe und Speicher sind Fakes. Die Meldung des Kerns an die
## Prognose bindet der Kern selbst ([method ZwischenstandAblauf.prognose_anbinden]).
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const SPIELER: int = 1
const STUFEN: Array[int] = [0, 2, 3]
const MESSPUNKTE_S: Array[int] = [60, 120, 180, 240, 300]

var _a: EchterKernAufbau
var _uhr_us: int = 0


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_uhr_us = 0
	EINSTELLUNGEN.verdrahten(_p(), MESSPUNKTE_S.duplicate(), Callable(), _messen_us)


# Zählende Uhr der Prognose: Jeder Aufruf kostet 3 000 µs, sodass ein Bild nur wenige Schritte rechnet und der Lauf über
# mehrere Bilder in Reift steht (ohne Uhr rechnete der Rechner in einem Aufruf zu Ende).
func _messen_us() -> int:
	_uhr_us += 3000
	return _uhr_us


func _p() -> Prognose:
	return _a.kern.prognose as Prognose


# `anzahl` Takt-Kandidaten auf der Linie des Aufbaus, ab Index [param ab] von [constant STUFEN].
func _kandidaten(anzahl: int = 3, ab: int = 0) -> Array[Kommando]:
	var k: Array[Kommando] = []
	for i: int in anzahl:
		var kommando: Kommando = Kommando.new()
		kommando.art = Liniennetz.ART_TAKT_SETZEN
		kommando.besitzer = SPIELER
		kommando.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
		kommando.nutzdaten[Liniennetz.NUTZ_STUFE] = STUFEN[ab + i]
		k.append(kommando)
	return k


# Bilder, bis der jüngste Lauf mindestens einen Messpunkt erreicht hat (Zustand Reift).
func _bis_reift() -> Prognose.Lauf:
	var n: int = 0
	var lauf: Prognose.Lauf = _p().juengster_lauf()
	while (lauf == null or lauf.erreicht < 1) and n < 5000:
		_a.kern.bild()
		lauf = _p().juengster_lauf()
		n += 1
	assert_object(lauf).is_not_null()
	assert_str(String(_p().lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_REIFT))
	return lauf


func _lauf_in_reift(anzahl: int = 3) -> Prognose.Lauf:
	_p().lauf_anfordern(&"brennpunkt", _kandidaten(anzahl), &"oeffnen")
	_a.kern.bild()
	return _bis_reift()


# AC-1 (GDD AC-5): Eine andere Oberfläche ersetzt den Lauf in Reift; genau 1 laufender Lauf.
func test_ac1_andere_oberflaeche_ersetzt_den_lauf_in_reift() -> void:
	var alt: Prognose.Lauf = _lauf_in_reift()
	var p: Prognose = _p()
	var neu: int = p.lauf_anfordern(&"linie", _kandidaten(1, 1), &"oeffnen")
	assert_array(p.laeufe()).is_empty()
	assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_WARTET))
	_a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(1)
	var lauf: Prognose.Lauf = p.laeufe()[0]
	assert_object(lauf).is_not_same(alt)
	assert_int(lauf.nummer).is_equal(neu)
	assert_str(String(lauf.quelle)).is_equal("linie")
	assert_int(lauf.kandidaten.size()).is_equal(1)
	assert_bool(p.rechner().hat_arbeit()).is_true()


# AC-1: Die Forks des alten Laufs sind freigegeben, auch wenn der neue Lauf wartet.
func test_ac1_alte_forks_sind_nach_der_anforderung_freigegeben() -> void:
	var alt: Prognose.Lauf = _lauf_in_reift()
	var p: Prognose = _p()
	p.lauf_anfordern(&"linie", _kandidaten(1, 1), &"oeffnen")
	assert_array(p.laeufe()).is_empty()
	assert_bool(p.rechner().hat_arbeit()).is_false()
	assert_int(alt.aktive_forks().size()).is_equal(4)


# AC-2 (GDD AC-27): Die Spielzeit läuft um 3 600 s weiter; der Lauf startet nicht neu, seine Startsekunde bleibt.
func test_ac2_spielzeit_startet_den_lauf_nicht_neu() -> void:
	# Weit auseinanderliegende Messpunkte: Der Lauf bleibt über die ganze Stunde in Reift.
	var lang: Array[int] = [60, 100000, 200000, 300000, 400000]
	EINSTELLUNGEN.verdrahten(_p(), lang, Callable(), _messen_us)
	var lauf: Prognose.Lauf = _lauf_in_reift()
	var start_s: int = lauf.start_s
	var nummer: int = lauf.nummer
	var forks: int = _p().forks_angelegt()
	# Schritte unter `live_rueckstand_max_s`, sonst fiele der Kern nach Nachholen zurück (das wäre Story 010).
	for i: int in 1200:
		_a.uhr.vorwaerts(3)
		_a.kern.zeit_pruefen()
		_a.kern.bild()
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(_a.kern.spielzeit_s()).is_greater(start_s + 3500)
	assert_str(String(_p().lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_REIFT))
	assert_int(_p().laeufe().size()).is_equal(1)
	assert_object(_p().laeufe()[0]).is_same(lauf)
	assert_int(lauf.start_s).is_equal(start_s)
	assert_int(lauf.nummer).is_equal(nummer)
	assert_int(_p().forks_angelegt()).is_equal(forks)
	assert_bool(_p().anforderungen_offen()).is_false()


# AC-3 (GDD AC-28), Bestätigen: Der Kern meldet die Annahme; im nächsten Bild startet der Lauf mit den 2 offenen Kandidaten
# vom neuen Stand, mit der nächsten Nummer.
func test_ac3_bestaetigen_startet_neuen_lauf_mit_den_offenen_kandidaten() -> void:
	var alt: Prognose.Lauf = _lauf_in_reift()
	var p: Prognose = _p()
	var befehl: Kommando = _kandidaten()[0]
	var ergebnis: PruefErgebnis = _a.kern.zwischenstand_ablauf().senden(befehl, _a.kern.spielzeit_s())
	assert_bool(ergebnis.angenommen).is_true()
	assert_int(p.lesesicht().anforderungsnummer).is_equal(alt.nummer + 1)
	assert_array(p.laeufe()).is_empty()
	_a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(1)
	var neu: Prognose.Lauf = p.laeufe()[0]
	assert_int(neu.nummer).is_equal(alt.nummer + 1)
	assert_int(neu.kandidaten.size()).is_equal(2)
	assert_int(neu.start_s).is_equal(_a.kern.spielzeit_s())
	assert_int(neu.start_s).is_greater_equal(alt.start_s)
	assert_bool(neu.selbst_gestartet).is_true()


# AC-3, Schließen: `lauf_verwerfen(&"schliessen")` verwirft den Lauf und vergibt keine Nummer.
func test_ac3_schliessen_verwirft_den_lauf() -> void:
	var lauf: Prognose.Lauf = _lauf_in_reift()
	var p: Prognose = _p()
	p.lauf_verwerfen(&"schliessen")
	assert_array(p.laeufe()).is_empty()
	assert_bool(p.rechner().hat_arbeit()).is_false()
	assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_RUHT))
	assert_int(p.lesesicht().anforderungsnummer).is_equal(lauf.nummer)


# AC-3, Überdecken: wie Schließen.
func test_ac3_ueberdecken_verwirft_den_lauf() -> void:
	_lauf_in_reift()
	_p().lauf_verwerfen(&"ueberdeckt")
	assert_array(_p().laeufe()).is_empty()


# AC-3, Pausiert: Der Kern geht über `sichtbarkeit_setzen(false)` nach Pausiert; alle Forks des Laufs sind verworfen.
func test_ac3_pausiert_verwirft_alle_forks() -> void:
	_lauf_in_reift()
	var p: Prognose = _p()
	_a.kern.sichtbarkeit_setzen(false)
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.PAUSIERT))
	assert_array(p.laeufe()).is_empty()
	assert_bool(p.rechner().hat_arbeit()).is_false()
	assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_RUHT))


# AC-4: Auch über `welt_gruenden` hinweg steigt jede neue Nummer: Anforderung in Laden, danach Gründung und neue Anforderung.
func test_ac4_nummern_steigen_ueber_welt_gruenden() -> void:
	var b: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(b.startfehler).is_empty()
	var p: Prognose = b.kern.prognose as Prognose
	EINSTELLUNGEN.verdrahten(p, MESSPUNKTE_S.duplicate(), Callable(), _messen_us)
	assert_str(String(b.kern.zustand())).is_equal(String(KernZustand.LADEN))
	var vor: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	assert_bool(b.gruenden()).is_true()
	var nach: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"wahl")
	assert_int(nach).is_greater(vor)


# AC-4: Doppelter Neustart mit laufendem selbst gestartetem Lauf: katalog_neu mit gleicher Liste gibt dessen Nummer zurück.
func test_ac4_katalog_neu_nach_dem_selbststart_startet_keinen_weiteren_lauf() -> void:
	_lauf_in_reift()
	var p: Prognose = _p()
	_a.kern.zwischenstand_ablauf().senden(_kandidaten()[0], _a.kern.spielzeit_s())
	_a.kern.bild()
	var selbst: Prognose.Lauf = p.laeufe()[0]
	var forks: int = p.forks_angelegt()
	var nummer: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(2, 1), &"katalog_neu")
	assert_int(nummer).is_equal(selbst.nummer)
	assert_bool(p.anforderungen_offen()).is_false()
	_a.kern.bild()
	assert_object(p.laeufe()[0]).is_same(selbst)
	assert_int(p.forks_angelegt()).is_equal(forks)
	# Mit Anlass oeffnen ersetzt dieselbe Liste den Lauf mit neuer Nummer.
	assert_int(p.lauf_anfordern(&"brennpunkt", _kandidaten(2, 1), &"oeffnen")).is_equal(selbst.nummer + 1)


# Auffangnetz: „Sichern hängt“ führt über die Journal-Frist nach Pausiert, ohne `sichtbarkeit_setzen`; `bild()` verwirft die Läufe.
func test_pausiert_ueber_sichern_haengt_verwirft_die_laeufe_im_naechsten_bild() -> void:
	_lauf_in_reift()
	var p: Prognose = _p()
	_a.kern.sichtbare_zeit_setzen(0)
	_a.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	var ergebnis: PruefErgebnis = _a.kern.kommando_dienst().kommando_senden(_kandidaten()[0])
	assert_bool(ergebnis.offen).is_true()
	_a.kern.sichtbare_zeit_setzen(10_000_000)
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.PAUSIERT))
	assert_str(String(_a.kern.kern_status().grund)).is_equal("sichern_haengt")
	assert_int(p.laeufe().size()).is_equal(1)
	_a.kern.bild()
	assert_array(p.laeufe()).is_empty()
	assert_bool(p.rechner().hat_arbeit()).is_false()


# Ein Lauf ohne verdrahtete Messung ersetzt trotzdem den alten Lauf (GDD Regel 2).
func test_anforderung_ohne_verdrahtete_messung_raeumt_den_alten_lauf() -> void:
	_lauf_in_reift()
	var p: Prognose = _p()
	# Messung entziehen: Die nächste Anforderung kann keinen Lauf starten, ersetzt den alten aber trotzdem.
	p.messung_verdrahten(Callable(), Callable())
	assert_bool(p.messung_bereit()).is_false()
	p.lauf_anfordern(&"linie", _kandidaten(1, 1), &"oeffnen")
	assert_array(p.laeufe()).is_empty()
	assert_bool(p.anforderungen_offen()).is_false()


# Der Kern bleibt nicht über den Zwischenstand-Ablauf am Leben: Nach dem Freigeben ist der Verweis leer.
func test_freigegebener_kern_bleibt_nicht_ueber_den_zwischenstand_am_leben() -> void:
	var b: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(b.startfehler).is_empty()
	assert_bool(b.gruenden()).is_true()
	assert_object(b.kern.zwischenstand_ablauf()).is_not_null()
	var schwach: WeakRef = weakref(b.kern)
	b.kern = null
	b.ergebnis = null
	b = null
	assert_object(schwach.get_ref()).is_null()
