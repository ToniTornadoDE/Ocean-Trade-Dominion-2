## Prognose Story 001: Modulhülle, [PrognosePort] und Fork-Leser (AC-1 bis AC-4). Kern und Fachsysteme sind echt
## ([EchterKernAufbau]); Uhr, Scheibe und Speicher sind Fakes.
extends GdUnitTestSuite

const SPIELER: int = 1

var _a: EchterKernAufbau


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()


func _prognose() -> Prognose:
	return _a.kern.prognose as Prognose


func _kandidaten() -> Array[Kommando]:
	var k: Array[Kommando] = []
	var kommando: Kommando = Kommando.new()
	kommando.art = &"takt_setzen"
	kommando.besitzer = 1
	k.append(kommando)
	return k


# Rückt die Uhr vor, damit das nächste Bild Rückstand im Hauptverlauf hat (unter `live_rueckstand_max_s`, sonst fällt der Kern nach Nachholen).
func _rueckstand_schaffen() -> void:
	_a.uhr.vorwaerts(3)
	_a.kern.zeit_pruefen()


# AC-1: Der Host baut die Prognose, meldet sie am Kern an und setzt den Rechner am Planer.
func test_host_meldet_prognose_am_kern_und_rechner_am_planer_an() -> void:
	assert_object(_a.kern.prognose).is_instanceof(Prognose)
	var rechner: RechenPlaner.PrognoseRechner = _a.kern.rechen_planer().prognose()
	assert_object(rechner).is_not_null()
	assert_object(rechner).is_same(_prognose().rechner())


# AC-2: Drei Aufrufe liefern 1, 2, 3, forken nicht und ändern den Hauptverlauf nicht.
func test_lauf_anfordern_vergibt_nummern_ohne_fork_und_ohne_aenderung() -> void:
	var summe: String = _a.summe()
	var log_n: int = _a.kern.lesesicht_register().log_lesen(0, 1000).size()
	var p: Prognose = _prognose()
	assert_int(p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")).is_equal(1)
	assert_int(p.lauf_anfordern(&"linie", _kandidaten(), &"wahl")).is_equal(2)
	assert_int(p.lauf_anfordern(&"grundsaetze", _kandidaten(), &"zurueck")).is_equal(3)
	assert_int(p.forks_erzeugt()).is_equal(0)
	assert_array(p.laeufe()).is_empty()
	assert_str(_a.summe()).is_equal(summe)
	assert_int(_a.kern.lesesicht_register().log_lesen(0, 1000).size()).is_equal(log_n)


# AC-2: Jedes Bild verarbeitet eine Anforderung, in Aufrufreihenfolge und vor der Scheibe des Hauptverlaufs; Log und
# Prüfsumme des Hauptverlaufs ändern sich durch die Prognose nicht (die Spielzeit rückt allein durch den Hauptverlauf).
func test_drei_anforderungen_ergeben_drei_forks_ueber_drei_bilder_vor_der_hauptscheibe() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	p.lauf_anfordern(&"linie", _kandidaten(), &"wahl")
	p.lauf_anfordern(&"grundsaetze", _kandidaten(), &"zurueck")
	_rueckstand_schaffen()
	var vorher_s: int = _a.kern.spielzeit_s()
	_a.kern.bild()
	assert_int(_a.kern.spielzeit_s()).is_greater(vorher_s)
	assert_int(p.forks_erzeugt()).is_equal(1)
	assert_int(p.laeufe()[0].start_s).is_equal(vorher_s)
	_a.kern.bild()
	assert_int(p.forks_erzeugt()).is_equal(2)
	_a.kern.bild()
	assert_int(p.forks_erzeugt()).is_equal(3)
	var nummern: Array[int] = []
	var quellen: Array[StringName] = []
	for lauf: Prognose.Lauf in p.laeufe():
		nummern.append(lauf.nummer)
		quellen.append(lauf.quelle)
	assert_array(nummern).is_equal([1, 2, 3] as Array[int])
	assert_array(quellen).is_equal([&"brennpunkt", &"linie", &"grundsaetze"] as Array[StringName])
	assert_bool(p.anforderungen_offen()).is_false()


# AC-2: Mit und ohne Anforderungen rechnet der Hauptverlauf zum selben Stand (gleiche Prüfsumme und gleiches Log).
func test_hauptverlauf_gleicht_dem_ohne_anforderungen() -> void:
	var b: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_bool(b.gruenden()).is_true()
	b.bestuecken()
	_prognose().lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	_prognose().lauf_anfordern(&"linie", _kandidaten(), &"wahl")
	_a.live(30, 3)
	b.live(30, 3)
	assert_int(_prognose().forks_erzeugt()).is_equal(2)
	assert_str(_a.summe()).is_equal(b.summe())
	assert_int(_a.kern.lesesicht_register().log_lesen(0, 1000).size()).is_equal(
			b.kern.lesesicht_register().log_lesen(0, 1000).size())


# Nachholen: Die Anforderung bleibt in der Warteschlange, die Arbeit hängt nicht offen, und nach der Rückkehr nach
# Live entsteht der Fork.
func test_anforderung_im_nachholen_bleibt_und_wird_in_live_verarbeitet() -> void:
	var p: Prognose = _prognose()
	_a.uhr.vorwaerts(60)
	_a.kern.zeit_pruefen()
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	var n: int = 0
	while _a.kern.zustand() == KernZustand.NACHHOLEN and n < 100000:
		_a.kern.bild()
		n += 1
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(p.forks_erzeugt()).is_equal(0)
	assert_bool(p.anforderungen_offen()).is_true()
	assert_int(_a.abarbeiten()).is_less(1000000)
	assert_int(p.forks_erzeugt()).is_equal(1)
	assert_bool(_a.kern.arbeit_offen()).is_false()
	assert_object(_a.kern.rechen_planer().prognose()).is_same(p.rechner())


# AC-2: Ein zweites Bild verarbeitet nichts mehr.
func test_zweites_bild_erzeugt_keine_weiteren_forks() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	_rueckstand_schaffen()
	_a.kern.bild()
	_a.kern.bild()
	assert_int(p.forks_erzeugt()).is_equal(1)


# AC-3: Der Fork liest seine eigenen Werte; das Register des Hauptverlaufs behält seine.
func test_fork_leser_liest_im_fork_und_haupt_bleibt() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	_rueckstand_schaffen()
	_a.kern.bild()
	var lauf: Prognose.Lauf = p.laeufe()[0]
	var start_s: int = lauf.start_s
	var am_start: Lesesicht = p.wirtschaft_lesen(lauf)
	assert_object(am_start).is_not_null()
	assert_int(am_start.gueltig_ab_s).is_equal(start_s)
	lauf.fork.bis(start_s + 86400)
	var im_fork: WirtschaftLesesicht = p.wirtschaft_lesen(lauf) as WirtschaftLesesicht
	assert_object(im_fork).is_not_null()
	assert_int(im_fork.besitzer).is_equal(SPIELER)
	assert_int(im_fork.gueltig_ab_s).is_equal(start_s + 86400)
	var haupt: WirtschaftLesesicht = (_a.system(&"wirtschaft") as Wirtschaft).lesesicht_aufbauen(SPIELER)
	assert_int(haupt.gueltig_ab_s).is_equal(_a.kern.spielzeit_s())
	assert_int(haupt.gueltig_ab_s).is_less(start_s + 86400)


# AC-4 (reiner Verdrahtungsnachweis, die Prognose liest die Adapter heute nicht): Der Fork trägt Adapter über seinem eigenen Register; ein Eingriff nur im Fork bleibt im Fork.
func test_fork_adapter_sind_ueber_dem_fork_register_verdrahtet() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	_rueckstand_schaffen()
	_a.kern.bild()
	var lauf: Prognose.Lauf = p.laeufe()[0]
	var im_fork: HostBrennpunkte.Adapter = lauf.brennpunkte as HostBrennpunkte.Adapter
	assert_object(im_fork).is_not_null()
	assert_array(im_fork.quellen.linien_von(SPIELER)).is_equal([EchterKernAufbau.LINIE])
	var netz_fork: Liniennetz = null
	for s: Fachsystem in lauf.fork.systeme():
		if s is Liniennetz:
			netz_fork = s as Liniennetz
	var haefen: Array[int] = [2, 3]
	netz_fork.zustand().setzen(Linie.new(7, SPIELER, haefen, 1))
	assert_array(im_fork.quellen.linien_von(SPIELER)).is_equal([EchterKernAufbau.LINIE, 7])
	assert_array(_a.ergebnis.brennpunkte_quellen.linien_von(SPIELER)).is_equal([EchterKernAufbau.LINIE])


# Guardrail ADR-0006 §4: höchstens 4 Lauf-Forks zugleich; der älteste weicht.
func test_hoechstens_vier_lauf_forks() -> void:
	var p: Prognose = _prognose()
	for i: int in 6:
		p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"wahl")
	_rueckstand_schaffen()
	for i: int in 6:
		_a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(Prognose.LAUF_FORKS_MAX)
	assert_int(p.laeufe()[0].nummer).is_equal(3)


# lauf_verwerfen leert die Läufe und die Warteschlange und vergibt keine Nummer.
func test_lauf_verwerfen_leert_laeufe_ohne_neue_nummer() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	_rueckstand_schaffen()
	_a.kern.bild()
	p.lauf_anfordern(&"linie", _kandidaten(), &"wahl")
	p.lauf_verwerfen(&"schliessen")
	assert_array(p.laeufe()).is_empty()
	assert_bool(p.anforderungen_offen()).is_false()
	assert_int(p.lauf_anfordern(&"linie", _kandidaten(), &"oeffnen")).is_equal(3)


# Kosten eines Forks (nur Messwert, keine Behauptung: die Zeit hängt vom Rechner ab). Der Wert steht im Testlauf.
func test_fork_kosten_messen() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	_rueckstand_schaffen()
	var t0: int = Time.get_ticks_usec()
	p.anforderungen_verarbeiten(_a.kern)
	var us: int = Time.get_ticks_usec() - t0
	print("FORK_KOSTEN_US ", us)
	assert_int(p.forks_erzeugt()).is_equal(1)
