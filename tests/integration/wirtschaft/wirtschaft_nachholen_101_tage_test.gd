## Nachholen über 101 Tage im echten Kern (Wirtschaft Story 021; AC-31, TR-wirtschaft-004,
## ADR-0001 Entscheidung 3). Der echte [Kern] trägt die echte [Wirtschaft] und das [FaDouble] an der
## Stelle `fracht`: stündlich eine Ablieferung (1, 1, 2, 20) zu je 140 000. Ein Sprung der Fake-Uhr
## um 8 726 400 s liegt über `uhr_plausibel_s`; der Kern fragt, und erst „Ja“ lässt die 202
## Stichtage laufen. Die Gegenprobe rechnet dieselbe Zeit live in Tagesschritten.
## Die Rechenzeit misst Story 017 auf dem Gerät; hier stehen nur Verhalten und Zahlen, keine Zeit.
extends GdUnitTestSuite

const T_W: int = WirtschaftSzenario.T_W
## 101 Tage in Sekunden.
const DAUER_S: int = 8_726_400
## Tag in Sekunden und Länge einer Periode (zwei Stichtage je Tag).
const TAG_S: int = 86_400
const PERIODE_S: int = 43_200
## Erster Stichtag nach dem Start (+21 600) und Zahl der Stichtage in 101 Tagen.
const ERSTER_STICHTAG_S: int = 21_600
const STICHTAGE: int = 202
## Die Periodennummer des ersten Stichtags (GDD: Periode 41 531 endet bei +21 600), aus T_W abgeleitet.
const ERSTE_PERIODE: int = (T_W + ERSTER_STICHTAG_S) / PERIODE_S + 1
## Erlös je Ablieferung (1, 1, 2, 20) und Betriebskosten je ganzer Periode für 1 K (GDD AC-30).
const ERLOES_JE_ABLIEFERUNG: int = 140_000
const BETRIEB_PERIODE: int = 400_000
const KERN_REGELN_DATEI: String = "res://tests/fixtures/simulationskern/kern_regeln.json"
## Stündliche Ablieferungen bis zum letzten Stichtag (+8 704 800, Ablieferung vor Stichtag derselben
## Sekunde), 2 418 Stück. Der Hauptlauf endet dort, damit die offene Periode 41 733 leer ist: Eine
## Ablieferung bucht sofort eine Erlöszeile in die laufende Periode ([method Konto.buchen] über
## [method Wirtschaft.fracht_abgeliefert]), nicht erst der Stichtag; mit Ablieferungen bis +8 726 400
## hielte das Hauptbuch 15 Nummern (41 719 bis 41 733). Dieser Fall steht in einem eigenen Test.
const ABLIEFERUNGEN: int = 8_704_800 / 3600
## Alle stündlichen Ablieferungen bis zum Ende der 101 Tage (+8 726 400), 2 424 Stück.
const ABLIEFERUNGEN_BIS_ENDE: int = DAUER_S / 3600
const WELT_SEED: int = 20261216
const SCHEIBEN_MAX: int = 1_000_000


## Wirtschaft, die Zeit und Abgleich jedes behandelten Stichtags festhält.
class ZaehlWirtschaft extends Wirtschaft:
	var zeiten: Array[int] = []
	var verstoesse: Array[String] = []

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		super.ereignis_behandeln(ereignis)
		if ereignis.art == Wirtschaft.EREIGNIS_STICHTAG:
			zeiten.append(ereignis.zeit)
			verstoesse.append_array(Buchfuehrung.verstoesse(konto(1),
					RegeldatenWa0.regeldaten().startkapital, 0))


class Aufbau extends RefCounted:
	var uhr: FakeUhr
	var kern: Kern
	var wirtschaft: ZaehlWirtschaft
	var fa: FaDouble
	var schwelle_s: int = 0


# Echter Kern mit Wirtschaft und FA-Double; die Gründung zur Weltsekunde "+0". [param ablieferungen]
# ist die Zahl der stündlichen Ablieferungen (ab +3 600).
func _bauen(ablieferungen: int = ABLIEFERUNGEN) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.uhr = FakeUhr.new(T_W)
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	assert_bool(klasse_b.has(&"uhr_plausibel_s")).is_true()
	a.schwelle_s = klasse_b[&"uhr_plausibel_s"] as int
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	var phasen: Dictionary = {
		Wirtschaft.EREIGNIS_STICHTAG: befund.regeln.ereignisphasen()[Wirtschaft.EREIGNIS_STICHTAG],
		FaDouble.ART: FaDouble.PHASE,
	}
	a.kern = Kern.new(a.uhr, FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(1, null, phasen),
			null, KernEinstellungen.new())
	a.kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	a.kern.uhr_plausibel_setzen(a.schwelle_s)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KERN_REGELN_DATEI))
	var je_sekunde: GanzzahlErgebnis = Ganzzahl.lesen(str(daten["klasse_a"]["ereignisse_je_sekunde_max"]))
	assert_bool(je_sekunde.ok).is_true()
	a.kern.ereignisse_je_sekunde_setzen(je_sekunde.wert)
	a.kern.ereignisplan_anmelden(&"fracht")
	a.kern.ereignisplan_anmelden(Wirtschaft.SCHLUESSEL)
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, 1, 1)
	var besitzer: Array[int] = [1]
	a.wirtschaft = ZaehlWirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), flotte, besitzer)
	a.fa = FaDouble.new(FaDouble.stuendlich(T_W + 3600, ablieferungen), 1, 1, 2, 20)
	var w: Wirtschaft = a.wirtschaft
	a.fa.empfaenger = func(b: int, h: int, z: int, m: int) -> void: w.fracht_abgeliefert(b, h, z, m)
	var vorgaben: Dictionary = {&"fracht": a.fa, Wirtschaft.SCHLUESSEL: a.wirtschaft}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 1
	g.welt_seed = WELT_SEED
	assert_int(a.kern.welt_gruenden(g)).is_greater_equal(0)
	assert_int(a.kern.spielzeit_s()).is_equal(T_W)
	return a


# Rechnet im Hauptschleifen-Takt, bis der Kern keine Arbeit mehr hat; gibt die Zahl der Bilder zurück.
func _ausrechnen(a: Aufbau) -> int:
	var n: int = 0
	while a.kern.arbeit_offen() and n < SCHEIBEN_MAX:
		a.kern.bild()
		n += 1
	assert_bool(n < SCHEIBEN_MAX).is_true()
	return n


# Ein Sprung um die Abwesenheit [param sekunden] und die Prüfung der Uhr.
func _sprung(a: Aufbau, sekunden: int) -> void:
	a.uhr.vorwaerts(sekunden)
	a.kern.zeit_pruefen()


# Der Lauf nach Nachholen in einem Sprung mit bestätigter Rückfrage. Gemeinsam je Suite gebaut (der
# Lauf dauert Sekunden); die Tests lesen ihn nur.
var _geteilt_nachgeholt: Aufbau = null
var _geteilt_live: Aufbau = null


func _nachholen_bestaetigt() -> Aufbau:
	if _geteilt_nachgeholt == null:
		_geteilt_nachgeholt = _nachholen_neu()
	return _geteilt_nachgeholt


func _nachholen_neu() -> Aufbau:
	var a: Aufbau = _bauen()
	_sprung(a, DAUER_S)
	assert_bool(a.kern.uhr_rueckfrage_beantworten(true)).is_true()
	_ausrechnen(a)
	return a


# Live in Tagesschritten (je Schritt unter `uhr_plausibel_s`, keine Rückfrage) bis zur selben Uhr.
func _live_in_tagen() -> Aufbau:
	if _geteilt_live == null:
		_geteilt_live = _live_neu()
	return _geteilt_live


func _live_neu() -> Aufbau:
	var a: Aufbau = _bauen()
	var bis: int = T_W + DAUER_S
	while a.uhr.jetzt_s() < bis:
		_sprung(a, mini(TAG_S, bis - a.uhr.jetzt_s()))
		assert_bool(a.kern.uhr_rueckfrage_offen()).is_false()
		_ausrechnen(a)
	return a


# Prüfsumme P des Kerns über alle Abschnitte (Kern, fracht, wirtschaft, Testsysteme); leer ohne Ergebnis.
func _pruefsumme(a: Aufbau) -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(a.kern.abschnitte_schreiben())
	assert_bool(e.ok).is_true()
	return e.als_text()


# Die Hauptbuch-Zeilen des Kontos 1 (Periode, Art, Betrag, TEU) in Buchungsreihenfolge.
func _hauptbuch(a: Aufbau) -> Array:
	var zeilen: Array = []
	for z: HauptbuchZeile in a.wirtschaft.konto(1).hauptbuch:
		zeilen.append([z.periodennummer, z.art, z.betrag, z.teu])
	return zeilen


# Die verschiedenen Periodennummern des Hauptbuchs, aufsteigend.
func _perioden(a: Aufbau) -> Array[int]:
	var nummern: Array[int] = []
	for z: HauptbuchZeile in a.wirtschaft.konto(1).hauptbuch:
		if not nummern.has(z.periodennummer):
			nummern.append(z.periodennummer)
	nummern.sort()
	return nummern


# `perioden_max` der Regeldaten WA0: Zahl der gehaltenen Perioden (GDD Start 14).
func _hauptbuch_perioden_max() -> int:
	return RegeldatenWa0.regeldaten().perioden_max


# Summe seit Spielbeginn und Hauptbuch zusammen: der Gesamtbetrag der Art [param art] über alle Perioden.
func _gesamt(a: Aufbau, art: int) -> int:
	var k: Konto = a.wirtschaft.konto(1)
	var summe: int = k.summe.betraege[art]
	for z: HauptbuchZeile in k.hauptbuch:
		if z.art == art:
			summe += z.betrag
	return summe


# Die Sekunden aller 202 Stichtage: +21 600, +64 800, ... in Schritten zu einer Periode.
func _stichtage_erwartet() -> Array[int]:
	var zeiten: Array[int] = []
	for i: int in STICHTAGE:
		zeiten.append(T_W + ERSTER_STICHTAG_S + i * PERIODE_S)
	return zeiten


# AC-31: Die Uhr liegt über der Schwelle; der Kern fragt und rechnet bis zur Antwort nichts.
func test_ac31_sprung_ueber_schwelle_fragt_und_rechnet_nichts() -> void:
	var a: Aufbau = _bauen()

	_sprung(a, DAUER_S)

	assert_int(DAUER_S).is_greater(a.schwelle_s)
	assert_bool(a.kern.uhr_rueckfrage_offen()).is_true()
	assert_str(String(a.kern.zustand())).is_equal("laden")
	assert_int(a.kern.spielzeit_s()).is_equal(T_W)
	assert_int(a.wirtschaft.zeiten.size()).is_equal(0)


# AC-31: Nach „Ja“ laufen genau 202 Stichtage, jeder zu seiner Sekunde, der letzte bei +8 704 800.
func test_ac31_ja_laesst_genau_202_stichtage_laufen() -> void:
	var a: Aufbau = _nachholen_bestaetigt()

	assert_str(String(a.kern.zustand())).is_equal("live")
	assert_int(a.kern.spielzeit_s()).is_equal(T_W + DAUER_S)
	assert_int(a.wirtschaft.zeiten.size()).is_equal(STICHTAGE)
	assert_array(a.wirtschaft.zeiten).is_equal(_stichtage_erwartet())
	assert_int(a.wirtschaft.zeiten[STICHTAGE - 1]).is_equal(T_W + 8_704_800)
	assert_int(a.wirtschaft.naechster_stichtag_s()).is_equal(T_W + 8_704_800 + PERIODE_S)
	assert_array(a.wirtschaft.verstoesse).is_empty()
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_int(a.wirtschaft.fehlerzaehler()).is_equal(0)


# AC-31: Das Hauptbuch hält die letzten 14 Perioden, 41 719 bis 41 732, und der letzte Stichtag liegt in 41 732.
func test_ac31_hauptbuch_haelt_die_letzten_14_perioden() -> void:
	var a: Aufbau = _nachholen_bestaetigt()

	var erwartet: Array[int] = []
	for nummer: int in range(ERSTE_PERIODE + STICHTAGE - _hauptbuch_perioden_max(), ERSTE_PERIODE + STICHTAGE):
		erwartet.append(nummer)
	assert_int(_hauptbuch_perioden_max()).is_equal(14)
	assert_int(erwartet[0]).is_equal(41_719)
	assert_int(erwartet[_hauptbuch_perioden_max() - 1]).is_equal(41_732)
	# periode_nr des letzten Stichtags (+8 704 800), unabhängig vom Hauptbuch gerechnet.
	assert_int(WirtschaftFormeln.periode_nr(T_W + 8_704_800, Fehlerzaehler.new())).is_equal(41_732)
	assert_array(_perioden(a)).is_equal(erwartet)
	# Die offene Periode nach dem letzten Stichtag ist die nächste und hat noch keine Zeile.
	assert_int(a.wirtschaft.konto(1).periode.nummer).is_equal(41_733)
	assert_int(a.wirtschaft.konto(1).periode.beginn_s).is_equal(T_W + 8_704_800)


# AC-31: P und Hauptbuch des Sprungs gleichen dem Live-Lauf in Tagesschritten.
func test_ac31_pruefsumme_gleicht_dem_live_lauf() -> void:
	var nachgeholt: Aufbau = _nachholen_bestaetigt()
	var live: Aufbau = _live_in_tagen()

	assert_int(live.wirtschaft.zeiten.size()).is_equal(STICHTAGE)
	assert_array(live.wirtschaft.zeiten).is_equal(_stichtage_erwartet())
	assert_array(live.wirtschaft.verstoesse).is_empty()
	assert_int(live.kern.fehler_wert()).is_equal(0)
	assert_int(live.wirtschaft.fehlerzaehler()).is_equal(0)
	assert_array(_hauptbuch(live)).is_equal(_hauptbuch(nachgeholt))
	assert_array(_hauptbuch(live)).is_not_empty()
	assert_str(_pruefsumme(live)).is_not_empty()
	assert_str(_pruefsumme(nachgeholt)).is_equal(_pruefsumme(live))
	assert_int(live.wirtschaft.konto(1).kasse).is_equal(nachgeholt.wirtschaft.konto(1).kasse)


# Gegenprobe: P hängt am Zustand. Fehlt eine Ablieferung, ändert sich P (sonst belegte der Vergleich nichts).
func test_gegenprobe_pruefsumme_unterscheidet_abweichende_laeufe() -> void:
	var voll: Aufbau = _nachholen_bestaetigt()
	var kurz: Aufbau = _bauen(ABLIEFERUNGEN - 1)
	_sprung(kurz, DAUER_S)
	assert_bool(kurz.kern.uhr_rueckfrage_beantworten(true)).is_true()
	_ausrechnen(kurz)

	assert_int(kurz.wirtschaft.zeiten.size()).is_equal(STICHTAGE)
	assert_str(_pruefsumme(kurz)).is_not_equal(_pruefsumme(voll))
	assert_array(_hauptbuch(kurz)).is_not_equal(_hauptbuch(voll))


# Zweites AC: Ohne Bestätigung läuft kein Stichtag, und Wirtschaft bleibt unverändert.
func test_ohne_bestaetigung_laeuft_kein_stichtag_und_wirtschaft_bleibt() -> void:
	var a: Aufbau = _bauen()
	var p_vorher: String = _pruefsumme(a)
	var buch_vorher: Array = _hauptbuch(a)
	var kasse_vorher: int = a.wirtschaft.konto(1).kasse
	var stichtag_vorher: int = a.wirtschaft.naechster_stichtag_s()

	_sprung(a, DAUER_S)
	assert_bool(a.kern.uhr_rueckfrage_offen()).is_true()
	# Der Host schleift weiter, auch nach „Nein“, ohne dass etwas rechnet.
	for i: int in 50:
		a.kern.bild()
		assert_bool(a.kern.nachholen_scheibe() == 0).is_true()
	assert_bool(a.kern.auf_zielzeit_vorruecken()).is_false()
	# „Nein“ lässt die Frage offen und rechnet nichts (Kern Story 020, AC-25).
	assert_bool(a.kern.uhr_rueckfrage_beantworten(false)).is_true()
	for i: int in 50:
		a.kern.bild()
	assert_bool(a.kern.auf_zielzeit_vorruecken()).is_false()

	assert_bool(a.kern.uhr_rueckfrage_offen()).is_true()
	assert_str(String(a.kern.zustand())).is_equal("laden")
	assert_int(a.kern.spielzeit_s()).is_equal(T_W)
	assert_int(a.wirtschaft.zeiten.size()).is_equal(0)
	assert_int(a.wirtschaft.konto(1).kasse).is_equal(kasse_vorher)
	assert_int(a.wirtschaft.naechster_stichtag_s()).is_equal(stichtag_vorher)
	assert_array(_hauptbuch(a)).is_equal(buch_vorher)
	assert_array(a.fa.protokoll).is_empty()
	assert_str(_pruefsumme(a)).is_equal(p_vorher)


# AC-31: Erlöse, Betriebskosten und Kasse stimmen zahlengenau, im Sprung wie live. Je Periode laufen 12
# Ablieferungen zu 140 000 (die erste Periode 6) und 400 000 Betrieb (die erste Periode 200 000).
func test_ac31_erloes_betrieb_und_kasse_stimmen_zahlengenau() -> void:
	var erloes_erwartet: int = ERLOES_JE_ABLIEFERUNG * 6 + (STICHTAGE - 1) * ERLOES_JE_ABLIEFERUNG * 12
	var betrieb_erwartet: int = BETRIEB_PERIODE / 2 + (STICHTAGE - 1) * BETRIEB_PERIODE
	assert_int(erloes_erwartet).is_equal(338_520_000)
	assert_int(erloes_erwartet).is_equal(ABLIEFERUNGEN * ERLOES_JE_ABLIEFERUNG)
	assert_int(betrieb_erwartet).is_equal(80_600_000)
	var kasse_erwartet: int = RegeldatenWa0.regeldaten().startkapital + erloes_erwartet - betrieb_erwartet
	assert_int(kasse_erwartet).is_equal(267_920_000)

	for a: Aufbau in [_nachholen_bestaetigt(), _live_in_tagen()] as Array[Aufbau]:
		var k: Konto = a.wirtschaft.konto(1)
		assert_int(_gesamt(a, HauptbuchZeile.Art.ERLOES)).is_equal(erloes_erwartet)
		assert_int(_gesamt(a, HauptbuchZeile.Art.BETRIEB)).is_equal(betrieb_erwartet)
		assert_int(k.kasse).is_equal(kasse_erwartet)
		assert_int(k.schuld).is_equal(0)
		# Die offene Periode 41 733 hat noch nichts gebucht.
		assert_int(k.periode.nummer).is_equal(ERSTE_PERIODE + STICHTAGE)
		assert_int(k.periode.erloese).is_equal(0)


# AC-31 mit Ablieferungen bis zum Ende der 101 Tage (+8 726 400): Die sechs Ablieferungen nach dem letzten
# Stichtag stehen als Erlöszeile in der offenen Periode 41 733; Kasse und Stichtage bleiben gleich.
func test_ac31_ablieferungen_bis_zum_ende_stehen_in_der_offenen_periode() -> void:
	var a: Aufbau = _bauen(ABLIEFERUNGEN_BIS_ENDE)
	_sprung(a, DAUER_S)
	assert_bool(a.kern.uhr_rueckfrage_beantworten(true)).is_true()
	_ausrechnen(a)

	var k: Konto = a.wirtschaft.konto(1)
	assert_int(a.wirtschaft.zeiten.size()).is_equal(STICHTAGE)
	assert_int(a.kern.spielzeit_s()).is_equal(T_W + DAUER_S)
	assert_int(k.periode.nummer).is_equal(41_733)
	assert_int(k.periode.erloese).is_equal(6 * ERLOES_JE_ABLIEFERUNG)
	assert_int(k.zeile_suchen(41_733, HauptbuchZeile.Art.ERLOES).betrag).is_equal(6 * ERLOES_JE_ABLIEFERUNG)
	assert_int(k.kasse).is_equal(267_920_000)
	var erwartet: Array[int] = []
	for nummer: int in range(41_719, 41_734):
		erwartet.append(nummer)
	assert_array(_perioden(a)).is_equal(erwartet)
