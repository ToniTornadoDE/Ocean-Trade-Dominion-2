## Headless-Teil der Messung "Ereignisbudget je System und `flotte_max`" (Schiffe Story 034, TR-schiffe-009,
## ADR-0005 §11 und §12, ADR-0008 §7). Der echte Kern mit den produktiven Fachsystemen und der Messbau-Sonde
## "Kosten je Ereignisart" (Story simulationskern/047) rechnet 7 Spieltage mit zwei Reedereien zu je
## [constant FLOTTE] Schiffen auf einer Linie; die Sonde erfasst je Art `liegezeit_ende`, `abfahrt` und `ankunft`
## Anzahl, Summe und Maximum der Kosten. Ein Warmlauf und 5 Läufe folgen dem Ablauf der Story.
## Die Abnahme gehört dem Zielgerät (iPhone, Web-Build): Headless-Zeiten sind nur Regressionshinweise,
## Desktop-Werte gelten nicht als Beleg (ADR-0008 §7). Der Test prüft darum Zählung, Zustand und Sondenbetrieb,
## nie eine Zeit. Die Messzeilen (`print`, Präfix `MESSUNG`) stehen im Evidenzbericht als Hinweis.
## Der Test schreibt keine Aufteilung der 38 µs und keinen Wert für `flotte_max` fest.
extends GdUnitTestSuite

const DATEN: String = "res://assets/data/"
const UHR_START_S: int = 1_700_000_000
const WELT_SEED: int = 20261219
const HEIMATHAFEN: int = 1
const KLASSE_K: int = 1
const EREIGNISSE_JE_SEKUNDE: int = 7000
const TAGE: int = 7
const DAUER_S: int = TAGE * 86400
const SCHRITT_S: int = 3600
## Schiffe je Reederei (Besitzer 1 Spieler, 2 KI), je auf einer eigenen Linie.
const FLOTTE: int = 60
const BESITZER: Array[int] = [1, 2]
const LAEUFE: int = 5
const BILDER_MAX: int = 5_000_000
const ARTEN: Array[StringName] = [SchiffeSystem.EREIGNIS_LIEGEZEIT_ENDE, SchiffeSystem.EREIGNIS_ABFAHRT,
		SchiffeSystem.EREIGNIS_ANKUNFT]
## Planungswerte des GDD (Formulas Ereignislast und Flottengrenze); sie sind Platzhalter und stehen nur zum Vergleich hier.
const EREIGNISSE_PRO_TAG_PLATZHALTER: int = 26_000
const E_SCHIFF_MAX_UNGUENSTIGST: int = 34


## Echte Wanduhr als Uhr der Sonde; sie dient nur der Messung.
class WanduhrScheibe extends ScheibenPort:
	func budget_us() -> int:
		return 8667

	func messen_us() -> int:
		return Time.get_ticks_usec()

	func gedrosselt() -> bool:
		return false


## Ergebnis eines Laufs.
class Lauf extends RefCounted:
	var kern: Kern = null
	var uhr: FakeUhr = null
	var befund: LadeBefund = null
	var startfehler: Array[StringName] = []
	var schiffe: SchiffeSystem = null


func _system(l: Lauf, schluessel: StringName) -> Fachsystem:
	for s: Fachsystem in l.kern.module_in_ordnung():
		if s.schluessel() == schluessel:
			return s
	return null


func _abarbeiten(l: Lauf) -> void:
	var n: int = 0
	while l.kern.arbeit_offen() and n < BILDER_MAX:
		l.kern.bild()
		n += 1
	assert_bool(n < BILDER_MAX).is_true()


# Baut den echten Kern wie der Spielstart (mit oder ohne Messbau), gründet die Welt und legt je Besitzer eine Linie
# mit FLOTTE Schiffen an (Teilwirkungen der echten Systeme; es gibt noch kein Kommando zum Kauf).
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
	l.schiffe = _system(l, &"schiffe") as SchiffeSystem
	_flotten_anlegen(l)
	return l


func _flotten_anlegen(l: Lauf) -> void:
	_abarbeiten(l)
	var haefen: Array[int] = [1, 2, 3]
	for besitzer: int in BESITZER:
		(_system(l, &"liniennetz") as Liniennetz).zustand().setzen(Linie.new(besitzer, besitzer, haefen, 1))
		(_system(l, &"fracht") as Fracht).api().linie_angelegt(besitzer)
		for n: int in range(1, FLOTTE + 1):
			l.schiffe.api().schiff_anlegen(besitzer * 8388608 + n, besitzer, HEIMATHAFEN, KLASSE_K)
		l.schiffe.schiffszahl_teilwirkung(besitzer, besitzer, FLOTTE)


# Live in Schritten zu einer Stunde (jeder Schritt bleibt unter der Plausibilitätsschwelle der Uhr), 7 Spieltage.
func _nachholen(l: Lauf) -> void:
	for i: int in range(DAUER_S / SCHRITT_S):
		l.uhr.vorwaerts(SCHRITT_S)
		l.kern.zeit_pruefen()
		_abarbeiten(l)


# Ein gemessener Lauf (Warmlauf oder Messlauf).
func _messlauf() -> Lauf:
	var l: Lauf = _bauen(true)
	assert_array(l.startfehler).is_empty()
	_nachholen(l)
	return l


func _regeldaten_zahl(schluessel: String) -> int:
	var text: String = FileAccess.get_file_as_string(DATEN + "regeldaten/regeldaten.json")
	var re: RegEx = RegEx.create_from_string("\"%s\"\\s*:\\s*\"?(\\d+)\"?" % schluessel)
	var m: RegExMatch = re.search(text)
	assert_object(m).is_not_null()
	return m.get_string(1).to_int()


# AC-1: Warmlauf und 5 Läufe; je Art liegen Anzahl, Summe, Maximum und Mittelwert (oder "nicht gemessen") vor.
func test_ac1_warmlauf_und_fuenf_laeufe_erfassen_je_art_anzahl_summe_maximum() -> void:
	_messlauf()
	var anzahl_erster: Dictionary = {}
	for lauf_nr: int in range(1, LAEUFE + 1):
		var l: Lauf = _messlauf()
		var sonde: EreignisKostenSonde = l.kern.kosten_sonde()
		assert_bool(sonde.aktiv()).is_true()
		assert_str(String(l.kern.zustand())).is_equal(String(KernZustand.LIVE))
		assert_int(l.kern.fehler_wert()).is_equal(0)
		for art: StringName in ARTEN:
			assert_int(sonde.anzahl(art)).is_greater(0)
			assert_int(sonde.summe_us(art)).is_greater_equal(0)
			assert_int(sonde.maximum_us(art)).is_less_equal(sonde.summe_us(art))
			var mittel: String = "nicht gemessen" if sonde.mittel_us(art) == EreignisKostenSonde.NICHT_GEMESSEN \
					else str(sonde.mittel_us(art))
			print("MESSUNG schiffe-ereigniskosten lauf=%d art=%s anzahl=%d summe_us=%d maximum_us=%d mittel_us=%s" % [
					lauf_nr, art, sonde.anzahl(art), sonde.summe_us(art), sonde.maximum_us(art), mittel])
			if lauf_nr == 1:
				anzahl_erster[art] = sonde.anzahl(art)
			else:
				# Die Zählung ist deterministisch; nur die Zeiten schwanken.
				assert_int(sonde.anzahl(art)).is_equal(anzahl_erster[art] as int)
		print("MESSUNG schiffe-ereigniskosten lauf=%d durchgefallen=%s arten=%s" % [
				lauf_nr, sonde.durchgefallen(), sonde.arten()])


# AC-1, Gegenprobe: Ohne Messbau liefert die Sonde keine Werte, und die Prüfsumme bleibt gleich.
func test_ohne_messbau_keine_werte_und_gleiche_pruefsumme() -> void:
	var gemessen: Lauf = _messlauf()
	var ohne: Lauf = _bauen(false)
	_nachholen(ohne)
	var sonde: EreignisKostenSonde = ohne.kern.kosten_sonde()
	assert_object(sonde).is_not_null()
	assert_bool(sonde.aktiv()).is_false()
	assert_array(sonde.arten()).is_empty()
	for art: StringName in ARTEN:
		assert_int(sonde.anzahl(art)).is_equal(0)
	var p_ohne: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(ohne.kern.abschnitte_schreiben())
	var p_mit: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(gemessen.kern.abschnitte_schreiben())
	assert_bool(p_ohne.ok and p_mit.ok).is_true()
	assert_str(p_ohne.als_text()).is_equal(p_mit.als_text())


# AC-3: `flotte_grenze` (Platzhalter 26 000, ungünstigster MVP-Fall) neben `flotte_max` aus den ausgelieferten Regeldaten.
# Der Test nennt beide Zahlen; ob `flotte_max` angepasst wird, entscheidet der technical-director.
func test_ac3_flotte_grenze_neben_flotte_max_aus_den_regeldaten() -> void:
	var flotte_max: int = _regeldaten_zahl("flotte_max")
	var anteil_pm: int = _regeldaten_zahl("anteil_schiffe_pm")
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var grenze: int = SchiffeFormeln.flotte_grenze(EREIGNISSE_PRO_TAG_PLATZHALTER, anteil_pm, BESITZER.size(),
			E_SCHIFF_MAX_UNGUENSTIGST, f)
	assert_int(f.wert).is_equal(0)
	assert_int(flotte_max).is_equal(150)
	assert_int(grenze).is_equal(267)
	assert_int(flotte_max).is_less_equal(grenze)
	print("MESSUNG schiffe-flottengrenze flotte_grenze=%d flotte_max=%d anteil_schiffe_pm=%d" % [grenze, flotte_max, anteil_pm])


# AC-4: Ein Maximum über `c_max_us` fällt im Messbau durch; die Sonde meldet die Art (Befund, kein Abbruch des Kerns).
func test_ac4_maximum_ueber_c_max_us_wird_als_durchgefallen_gemeldet() -> void:
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.messbau = true
	var sonde: EreignisKostenSonde = EreignisKostenSonde.new(einstellungen, FakeScheibe.new(), 10000, 2000)
	sonde.erfassen(SchiffeSystem.EREIGNIS_ABFAHRT, 2001)
	sonde.erfassen(SchiffeSystem.EREIGNIS_ANKUNFT, 2000)
	assert_array(sonde.durchgefallen()).contains_exactly([SchiffeSystem.EREIGNIS_ABFAHRT])
