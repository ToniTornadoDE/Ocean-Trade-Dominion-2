## Einstieg Story 006: Die Brennpunkte-Adapter hängen nach dem Produktionsstart am Register des Hauptverlaufs
## (AC-1) und am Register eines Forks (AC-1), und echte wartende Fracht erscheint als Fracht-Brennpunkt (AC-2).
## Der Kern und alle Fachsysteme sind echt ([EchterKernAufbau]); Uhr, Scheibe und Speicher sind Fakes.
## AC-3 (Takt-Teile, B29) ist offen: `LinienSicht` trägt die Teile nicht (siehe Completion Notes der Story).
extends GdUnitTestSuite

const SPIELER: int = 1
## Weit über jeder Frachtberg-Schwelle (Schwelle = Kapazität der Bezugsklasse mal `frachtberg_pm`).
const WARTEND_TEU: int = 100000
## Startlinie der Gründung: je Besitzer legt sie das Startschiff an (GDD investitionen Regel 15, Story investitionen/006,
## Kennung im Bereich "andere"). Sie läuft über die Häfen 1 und 2 (GDD AC-23, `IN-Gleich`).
const START_LINIE: int = SPIELER * 8388608 + 4194304


var _a: EchterKernAufbau


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()


# AC-1: Nach dem Produktionsstart halten Ergebnis und Hauptverlauf beide Adapter, über dem Register des Kerns.
func test_start_haelt_beide_adapter_ueber_dem_register_des_hauptverlaufs() -> void:
	var e: Host.Ergebnis = _a.ergebnis
	assert_object(e.brennpunkte_quellen).is_not_null()
	assert_object(e.brennpunkt_sichten).is_not_null()
	assert_array(e.brennpunkte_quellen.linien_von(SPIELER)).is_equal([EchterKernAufbau.LINIE, START_LINIE])
	assert_array(e.brennpunkte_quellen.haefen_der_linie(EchterKernAufbau.LINIE)).is_equal(EchterKernAufbau.HAEFEN)
	assert_array(e.brennpunkt_sichten.linien_am_hafen(2)).is_equal([EchterKernAufbau.LINIE, START_LINIE])
	assert_array(e.brennpunkt_sichten.takt_stufen_s()).is_equal(_a.befund.liniennetz_regeldaten.takt_stufen_s())


# AC-1: Die Adapter lesen bei jedem Aufruf neu; eine später angelegte Linie ist sofort sichtbar.
func test_adapter_lesen_bei_jedem_aufruf_den_aktuellen_stand() -> void:
	var haefen: Array[int] = [2, 3]
	(_a.system(&"liniennetz") as Liniennetz).zustand().setzen(Linie.new(7, SPIELER, haefen, 1))
	assert_array(_a.ergebnis.brennpunkte_quellen.linien_von(SPIELER)).is_equal([EchterKernAufbau.LINIE, 7, START_LINIE])
	assert_array(_a.ergebnis.brennpunkt_sichten.linien_am_hafen(3)).is_equal([EchterKernAufbau.LINIE, 7])


# AC-1: Ein Fork erhält Adapter über seinem eigenen Register; der Hauptverlauf läuft ihm nicht nach.
func test_fork_erhaelt_adapter_ueber_dem_eigenen_register() -> void:
	var fork: KernFork = _a.kern.fork(&"prognose", 0)
	assert_object(fork).is_not_null()
	var im_fork: HostBrennpunkte.Adapter = HostBrennpunkte.fuer_fork(fork, _a.befund)
	assert_object(im_fork).is_not_null()
	assert_array(im_fork.quellen.linien_von(SPIELER)).is_equal([EchterKernAufbau.LINIE, START_LINIE])
	var haefen: Array[int] = [2, 3]
	(_a.system(&"liniennetz") as Liniennetz).zustand().setzen(Linie.new(7, SPIELER, haefen, 1))
	assert_array(_a.ergebnis.brennpunkte_quellen.linien_von(SPIELER)).is_equal([EchterKernAufbau.LINIE, 7, START_LINIE])
	assert_array(im_fork.quellen.linien_von(SPIELER)).is_equal([EchterKernAufbau.LINIE, START_LINIE])
	assert_array(im_fork.sichten.linien_am_hafen(3)).is_equal([EchterKernAufbau.LINIE])


# AC-1: Ohne Befund oder ohne Fork bauen die Helfer nichts, statt zu scheitern.
func test_fuer_fork_ohne_fork_oder_befund_liefert_null() -> void:
	assert_object(HostBrennpunkte.fuer_fork(null, _a.befund)).is_null()
	assert_object(HostBrennpunkte.fuer_fork(_a.kern.fork(&"prognose", 0), null)).is_null()


# AC-2: Echte wartende Fracht über der Schwelle ergibt einen Fracht-Brennpunkt mit Schwere größer 0.
func test_wartende_fracht_ueber_der_schwelle_ergibt_frachtberg_mit_schwere() -> void:
	var fracht: Fracht = _a.system(&"fracht") as Fracht
	fracht.zustand().ladung_anlegen(1, 2, WARTEND_TEU, 0, 1, _a.uhr.jetzt_s())
	var q: BrennpunkteQuellenRegister = _a.ergebnis.brennpunkte_quellen
	assert_int(q.wartend(1, 2)).is_equal(WARTEND_TEU)
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var liste: BrennpunktListe = BrennpunkteLesesicht.liste_lesen(SPIELER, q, _a.befund.brennpunkte_regeln, fehler)
	var berg: Brennpunkt = null
	for b: Brennpunkt in liste.eintraege:
		if b.art == Brennpunkt.Art.FRACHTBERG:
			berg = b
	assert_object(berg).is_not_null()
	assert_int(berg.schwere).is_greater(0)
	assert_int(berg.linie).is_equal(EchterKernAufbau.LINIE)
	assert_int(fehler.wert).is_equal(0)


# AC-2: Ohne wartende Fracht meldet die Liste keinen Fracht-Brennpunkt.
func test_ohne_wartende_fracht_kein_frachtberg() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var liste: BrennpunktListe = BrennpunkteLesesicht.liste_lesen(SPIELER, _a.ergebnis.brennpunkte_quellen,
			_a.befund.brennpunkte_regeln, fehler)
	for b: Brennpunkt in liste.eintraege:
		assert_int(b.art).is_not_equal(Brennpunkt.Art.FRACHTBERG)


# Review: Das Register, das der Kern herausgibt, ist schreibgeschützt; Schreibaufrufe ändern den Verlauf nicht.
func test_kern_register_ist_schreibgeschuetzt() -> void:
	var r: LesesichtRegister = _a.kern.lesesicht_register()
	assert_bool(r is LesesichtRegisterLesend).is_true()
	var vorher: int = r.besuch_log_beginn()
	r.besuch_log_beginn_setzen(vorher + 5)
	r.log_binden(null)
	assert_int(r.besuch_log_beginn()).is_equal(vorher)
	assert_int(_a.kern.lesesicht_register().besuch_log_beginn()).is_equal(vorher)
	assert_object(r.sicht(&"liniennetz")).is_not_null()


# Review: Fehlende Regeldaten bauen keine Adapter und melden den Startfehler.
func test_bauen_ohne_welt_oder_liniennetz_regeldaten_liefert_null() -> void:
	var r: LesesichtRegister = _a.kern.lesesicht_register()
	var ohne_liniennetz: LadeBefund = LadeBefund.new()
	ohne_liniennetz.regeln = _a.befund.regeln
	assert_object(HostBrennpunkte.bauen(r, ohne_liniennetz)).is_null()
	var ohne_welt: LadeBefund = LadeBefund.new()
	ohne_welt.liniennetz_regeldaten = _a.befund.liniennetz_regeldaten
	assert_object(HostBrennpunkte.bauen(r, ohne_welt)).is_null()
	assert_object(HostBrennpunkte.bauen(null, _a.befund)).is_null()


func test_start_ohne_liniennetz_regeldaten_meldet_fehler_brennpunkte() -> void:
	var gemeldet: Array[StringName] = []
	var senke: Callable = func(art: StringName) -> void: gemeldet.append(art)
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, _a.befund.regeln, null, KernEinstellungen.new())
	e.befund = LadeBefund.new()
	e.befund.regeln = _a.befund.regeln
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.einfrieren()
	var systeme: Array[Fachsystem] = HostSysteme.bauen(_a.befund, einstellungen, UnicodeFixture.tabellen())
	assert_bool(HostStart.starten(e, systeme, _a.befund.regeln.welt, senke)).is_false()
	assert_str(String(e.fehler)).is_equal(String(HostStart.FEHLER_BRENNPUNKTE))
	assert_array(gemeldet).contains([HostStart.FEHLER_BRENNPUNKTE])
	assert_int(e.startweg_nach_aufrufe).is_equal(0)
	assert_object(e.brennpunkte_quellen).is_null()
