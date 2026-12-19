## Headless-Vorversuch zur Messung nachgeholter Stichtage (Wirtschaft Story 029, TR-wirtschaft-004; ADR-0001
## Entscheidung 3, ADR-0008 §7). Der echte Kern mit den produktiven Fachsystemen und der Messbau-Sonde "Kosten je
## Ereignisart" (Story simulationskern/047) holt 101 Tage (8 726 400 s) nach; die Sonde erfasst je Art `stichtag`
## Anzahl, Summe und Maximum der Kosten. Beide Konten (Besitzer 1 und 2) tragen eine Flotte.
## Die Abnahme gehört dem Zielgerät (iPhone, Web-Build): Headless-Zeiten sind nur Regressionshinweise, Messwerte
## vom Desktop gelten nicht als Beleg. Der Test prüft darum Zählung, Zustand und Sondenbetrieb, nie eine Zeit.
## Die Messzeile (`print`) füllt `production/qa/evidence/wirtschaft-stichtag-nachholen-evidence.md`.
extends GdUnitTestSuite

const DATEN: String = "res://assets/data/"
const UHR_START_S: int = 1_700_000_000
const WELT_SEED: int = 20261219
const HEIMATHAFEN: int = 1
const KLASSE_K: int = 1
const EREIGNISSE_JE_SEKUNDE: int = 7000
## 101 Tage in Sekunden und Zahl der Stichtage je Konto (zwei je Tag).
const DAUER_S: int = 8_726_400
const STICHTAGE_JE_KONTO: int = 202
const BILDER_MAX: int = 5_000_000
const ART: StringName = Wirtschaft.EREIGNIS_STICHTAG
## Besitzer mit Konto und Flotte; Besitzer 1 ist der Spieler, 2 die KI-Reederei.
const BESITZER: Array[int] = [1, 2]


## Echte Wanduhr als Uhr der Sonde; sie dient nur der Messung.
class WanduhrScheibe extends ScheibenPort:
	func budget_us() -> int:
		return 8667

	func messen_us() -> int:
		return Time.get_ticks_usec()

	func gedrosselt() -> bool:
		return false


## Ergebnis eines Aufbaus: Kern, Uhr und Fehler des Starts.
class Lauf extends RefCounted:
	var kern: Kern = null
	var uhr: FakeUhr = null
	var befund: LadeBefund = null
	var startfehler: Array[StringName] = []
	var wirtschaft: Wirtschaft = null
	var bilder: int = 0
	var wand_us: int = 0


# Baut den echten Kern wie der Spielstart, mit Messbau (mess: true) oder ohne, gründet und legt je Besitzer eine
# Linie mit einem Schiff an (Teilwirkungen der echten Systeme, es gibt noch kein Kommando zum Kauf).
func _bauen(mess: bool) -> Lauf:
	var l: Lauf = Lauf.new()
	l.befund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string(DATEN + "regeldaten/regeldaten.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/vorgaben.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/stellschrauben.json"),
			FileAccess.get_file_as_string(DATEN + "darstellung/weltkarte.json"))
	assert_bool(l.befund.ist_gueltig()).is_true()
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.messbau = mess
	einstellungen.einfrieren()
	l.uhr = FakeUhr.new(UHR_START_S)
	l.kern = Kern.new(l.uhr, WanduhrScheibe.new(), FakeSpeicher.new(), l.befund.regeln, null, einstellungen)
	l.kern.ereignisse_je_sekunde_setzen(EREIGNISSE_JE_SEKUNDE)
	assert_bool(l.kern.klasse_b_uebernehmen(Fracht30Lauf.klasse_b_lesen())).is_true()
	# Die Schwelle der Rückfrage steht in der Klasse-B-Datei des Kerns (wie im Test Nachholen 101 Tage).
	var schwelle: Variant = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN).get(&"uhr_plausibel_s")
	assert_bool(schwelle is int and (schwelle as int) < DAUER_S).is_true()
	l.kern.uhr_plausibel_setzen(schwelle as int)
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = l.kern
	e.befund = l.befund
	var senke: Callable = func(art: StringName) -> void: l.startfehler.append(art)
	HostStart.starten(e, HostSysteme.bauen(l.befund, einstellungen, UnicodeFixture.tabellen()), l.befund.regeln.welt, senke)
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = HEIMATHAFEN
	g.welt_seed = WELT_SEED
	assert_int(l.kern.welt_gruenden(g)).is_greater_equal(0)
	l.wirtschaft = _system(l, &"wirtschaft") as Wirtschaft
	_flotten_anlegen(l)
	return l


func _system(l: Lauf, schluessel: StringName) -> Fachsystem:
	for s: Fachsystem in l.kern.module_in_ordnung():
		if s.schluessel() == schluessel:
			return s
	return null


func _flotten_anlegen(l: Lauf) -> void:
	_abarbeiten(l)
	var haefen: Array[int] = [1, 2, 3]
	for besitzer: int in BESITZER:
		(_system(l, &"liniennetz") as Liniennetz).zustand().setzen(Linie.new(besitzer, besitzer, haefen, 1))
		(_system(l, &"fracht") as Fracht).api().linie_angelegt(besitzer)
		var schiffe: SchiffeSystem = _system(l, &"schiffe") as SchiffeSystem
		schiffe.api().schiff_anlegen(besitzer * 8388608 + 1, besitzer, HEIMATHAFEN, KLASSE_K)
		schiffe.schiffszahl_teilwirkung(besitzer, besitzer, 1)


func _abarbeiten(l: Lauf) -> void:
	var n: int = 0
	while l.kern.arbeit_offen() and n < BILDER_MAX:
		l.kern.bild()
		n += 1
	l.bilder += n
	assert_bool(n < BILDER_MAX).is_true()


# Sprung um 101 Tage; der Kern fragt (über uhr_plausibel_s), „Ja“ lässt rechnen. Misst die Wanduhr des Nachholens.
func _nachholen(l: Lauf) -> void:
	l.uhr.vorwaerts(DAUER_S)
	l.kern.zeit_pruefen()
	assert_bool(l.kern.uhr_rueckfrage_offen()).is_true()
	assert_bool(l.kern.uhr_rueckfrage_beantworten(true)).is_true()
	var t0: int = Time.get_ticks_usec()
	_abarbeiten(l)
	l.wand_us = Time.get_ticks_usec() - t0


# Der Messbau-Lauf wird einmal gerechnet (er dauert rund 40 s) und von beiden Tests gelesen.
var _gemessen: Lauf = null


func _gemessen_lauf() -> Lauf:
	if _gemessen == null:
		_gemessen = _bauen(true)
		_nachholen(_gemessen)
	return _gemessen


# Messbau: Die Sonde zählt 202 Stichtage je Konto, hat Summe und Maximum, und beide Konten haben gebucht.
func test_messbau_sonde_erfasst_202_stichtage_je_konto() -> void:
	var l: Lauf = _bauen(true)
	assert_array(l.startfehler).is_empty()
	var sonde: EreignisKostenSonde = l.kern.kosten_sonde()
	assert_object(sonde).is_not_null()
	assert_bool(sonde.aktiv()).is_true()
	var start_stichtag_s: int = l.wirtschaft.naechster_stichtag_s()
	assert_int(sonde.anzahl(ART)).is_equal(0)

	l = _gemessen_lauf()
	sonde = l.kern.kosten_sonde()

	print("MESSUNG stichtag 101 Tage: stichtage=%d summe_us=%d max_us=%d wand_us=%d bilder=%d arten=%s durchgefallen=%s" % [
			sonde.anzahl(ART), sonde.summe_us(ART), sonde.maximum_us(ART), l.wand_us, l.bilder,
			sonde.arten(), sonde.durchgefallen()])
	# Guards: Es wurde gerechnet und gemessen (sonst wäre jede Zeit „unter Grenze“).
	assert_str(String(l.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(l.kern.fehler_wert()).is_equal(0)
	assert_int(l.wirtschaft.fehlerzaehler()).is_equal(0)
	assert_int(l.wand_us).is_greater(0)
	assert_int(l.wirtschaft.naechster_stichtag_s()).is_greater(start_stichtag_s)
	# Ein Ereignis `stichtag` je Konto und Periode: 202 je Konto, bei zwei Konten 404.
	assert_int(sonde.anzahl(ART)).is_equal(STICHTAGE_JE_KONTO * BESITZER.size())
	assert_int(sonde.summe_us(ART)).is_greater(0)
	assert_int(sonde.maximum_us(ART)).is_greater(0)
	assert_int(sonde.maximum_us(ART)).is_less_equal(sonde.summe_us(ART))
	for besitzer: int in BESITZER:
		var k: Konto = l.wirtschaft.konto(besitzer)
		assert_object(k).is_not_null()
		assert_int(k.hauptbuch.size()).is_greater(0)


# Gegenprobe: Ohne Messbau liefert die Sonde keine Werte (sonst belegte die Zählung oben nichts über den Messbau).
func test_ohne_messbau_liefert_die_sonde_nichts_und_der_lauf_rechnet_gleich() -> void:
	var gemessen: Lauf = _gemessen_lauf()
	var ohne: Lauf = _bauen(false)
	assert_array(ohne.startfehler).is_empty()
	_nachholen(ohne)

	var sonde: EreignisKostenSonde = ohne.kern.kosten_sonde()
	assert_object(sonde).is_not_null()
	assert_bool(sonde.aktiv()).is_false()
	assert_int(sonde.anzahl(ART)).is_equal(0)
	assert_int(sonde.summe_us(ART)).is_equal(0)
	assert_array(sonde.arten()).is_empty()
	# Die Sonde ändert den Zustand nicht: gleiche Prüfsumme mit und ohne Messbau.
	var p_ohne: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(ohne.kern.abschnitte_schreiben())
	var p_mit: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(gemessen.kern.abschnitte_schreiben())
	assert_bool(p_ohne.ok and p_mit.ok).is_true()
	assert_str(p_ohne.als_text()).is_not_empty()
	assert_str(p_ohne.als_text()).is_equal(p_mit.als_text())
