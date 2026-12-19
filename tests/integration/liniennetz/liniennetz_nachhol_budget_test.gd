## Headless-Teil der Messung "Nachhol-Budget: 48 Stunden mit echten Systemen" (Liniennetz Story 028, AC-66,
## TR-liniennetz-011; ADR-0008 §7). Der echte Kern mit den produktiven Fachsystemen ([HostSysteme], [HostStart])
## holt 48 Stunden Spielzeit nach; zwei Reedereien fahren je eine Linie mit [constant FLOTTE] Schiffen (Aufbau wie
## `tests/integration/schiffe/schiffe_ereignisbudget_test.gd`). Eine messende [LiniennetzApi] zählt jeden Aufruf von
## `abfahrt_reservieren` und misst Summe und Maximum der Kosten je Aufruf mit der Wanduhr des Rechners.
##
## Verdrahtung: Nach dem Start bekommt Schiffe über den öffentlichen Hook [method Fachsystem.apis_verdrahten] ein
## eigenes [ApiRegister], in dem die messende Api an die Stelle der echten tritt (Fracht und Engpass bleiben echt).
## Es gibt keine neue Produktionslogik und keinen Grenzwert je Aufruf (Story Out of Scope).
##
## Die Abnahme gehört dem Zielgerät (iPhone 18 Pro, Safari, Messbau): Headless-Zeiten sind nur Regressionshinweise
## (ADR-0008 §7). Der Test prüft darum Zählung und Zustand, nie eine Zeit. Die Zeile `MESSUNG` (print) füllt den
## Messbericht `production/qa/evidence/liniennetz-nachhol-budget-evidence.md`. Die Last ist nicht die `SZ`-Dichte.
extends GdUnitTestSuite

const DATEN: String = "res://assets/data/"
const UHR_START_S: int = 1_700_000_000
const WELT_SEED: int = 20261219
const HEIMATHAFEN: int = 1
const KLASSE_K: int = 1
const EREIGNISSE_JE_SEKUNDE: int = 7000
const ABWESENHEIT_S: int = 48 * 3600
## Schiffe je Reederei (Besitzer 1 Spieler, 2 KI), je auf einer eigenen Linie.
const FLOTTE: int = 60
const BESITZER: Array[int] = [1, 2]
const HAEFEN: Array[int] = [1, 2, 3]
const BILDER_MAX: int = 5_000_000


## Wanduhr als Scheibenuhr (nur Messung; Budget wie im Schiffe-Budgettest).
class WanduhrScheibe extends ScheibenPort:
	func budget_us() -> int:
		return 8667

	func messen_us() -> int:
		return Time.get_ticks_usec()

	func gedrosselt() -> bool:
		return false


## Delegiert an die echte [LiniennetzApi] und misst `abfahrt_reservieren` (Anzahl, Summe, Maximum in µs).
class MessendeLiniennetzApi extends LiniennetzApi:
	var echt: LiniennetzApi
	var anzahl: int = 0
	var summe_us: int = 0
	var maximum_us: int = 0
	## Aufrufe, die keine Abfahrt erzeugten (Kennung null).
	var ohne_abfahrt: int = 0

	func _init(api: LiniennetzApi) -> void:
		echt = api

	func abfahrt_reservieren(linie: int, richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
		var t0: int = Time.get_ticks_usec()
		var r: Reservierung = echt.abfahrt_reservieren(linie, richtung, t_bereit)
		var dauer: int = Time.get_ticks_usec() - t0
		anzahl += 1
		summe_us += dauer
		maximum_us = maxi(maximum_us, dauer)
		if r == null or r.abfahrt == null:
			ohne_abfahrt += 1
		return r

	func abfahrt_erfolgt(linie: int, richtung: Linie.Richtung, t_jetzt: int) -> void:
		echt.abfahrt_erfolgt(linie, richtung, t_jetzt)

	func abfahrten_neu(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]:
		return echt.abfahrten_neu(linie, richtung, n, t_jetzt)

	func abfahrt_storniert(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]:
		return echt.abfahrt_storniert(linie, richtung, n, t_jetzt)

	func linie_anlegen_pruefen(besitzer: int, haefen: Array[int], stufe: int) -> PruefErgebnis:
		return echt.linie_anlegen_pruefen(besitzer, haefen, stufe)

	func linie_anlegen(quelle: int, besitzer: int, haefen: Array[int], stufe: int, t_jetzt: int) -> void:
		echt.linie_anlegen(quelle, besitzer, haefen, stufe, t_jetzt)

	func linie_aufloesen_pruefen(linie: int, besitzer: int) -> PruefErgebnis:
		return echt.linie_aufloesen_pruefen(linie, besitzer)

	func linie_aufloesen(linie: int) -> void:
		echt.linie_aufloesen(linie)


## Ein Aufbau mit Kern, Uhr und messender Api.
class Lauf extends RefCounted:
	var kern: Kern = null
	var uhr: FakeUhr = null
	var startfehler: Array[StringName] = []
	var mess_api: MessendeLiniennetzApi = null


func _system(l: Lauf, schluessel: StringName) -> Fachsystem:
	for s: Fachsystem in l.kern.module_in_ordnung():
		if s.schluessel() == schluessel:
			return s
	return null


func _abarbeiten(l: Lauf) -> int:
	var n: int = 0
	while l.kern.arbeit_offen() and n < BILDER_MAX:
		l.kern.bild()
		n += 1
	return n


func _bauen() -> Lauf:
	var l: Lauf = Lauf.new()
	var befund: LadeBefund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string(DATEN + "regeldaten/regeldaten.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/vorgaben.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/stellschrauben.json"),
			FileAccess.get_file_as_string(DATEN + "darstellung/weltkarte.json"))
	assert_bool(befund.ist_gueltig()).is_true()
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.einfrieren()
	l.uhr = FakeUhr.new(UHR_START_S)
	l.kern = Kern.new(l.uhr, WanduhrScheibe.new(), FakeSpeicher.new(), befund.regeln, null, einstellungen)
	l.kern.ereignisse_je_sekunde_setzen(EREIGNISSE_JE_SEKUNDE)
	assert_bool(l.kern.klasse_b_uebernehmen(Fracht30Lauf.klasse_b_lesen())).is_true()
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = l.kern
	e.befund = befund
	var senke: Callable = func(art: StringName) -> void: l.startfehler.append(art)
	HostStart.starten(e, HostSysteme.bauen(befund, einstellungen, UnicodeFixture.tabellen()), befund.regeln.welt, senke)
	assert_array(l.startfehler).is_empty()
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = HEIMATHAFEN
	g.welt_seed = WELT_SEED
	assert_int(l.kern.welt_gruenden(g)).is_greater_equal(0)
	_abarbeiten(l)
	_messende_api_verdrahten(l)
	_flotten_anlegen(l)
	return l


# Gibt Schiffe ein Register, in dem die messende Api an die Stelle der echten LiniennetzApi tritt.
func _messende_api_verdrahten(l: Lauf) -> void:
	var liniennetz: Liniennetz = _system(l, &"liniennetz") as Liniennetz
	l.mess_api = MessendeLiniennetzApi.new(liniennetz.api())
	var angebot: Dictionary = {}
	angebot[ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi")] = l.mess_api
	angebot[ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi")] = (_system(l, &"fracht") as Fracht).api()
	angebot[ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi")] = (_system(l, &"engpass") as Engpass).api()
	(_system(l, &"schiffe") as SchiffeSystem).apis_verdrahten(ApiRegister.new(&"schiffe", angebot))


func _flotten_anlegen(l: Lauf) -> void:
	var schiffe: SchiffeSystem = _system(l, &"schiffe") as SchiffeSystem
	for besitzer: int in BESITZER:
		(_system(l, &"liniennetz") as Liniennetz).zustand().setzen(Linie.new(besitzer, besitzer, HAEFEN, 1))
		(_system(l, &"fracht") as Fracht).api().linie_angelegt(besitzer)
		for n: int in range(1, FLOTTE + 1):
			schiffe.api().schiff_anlegen(besitzer * 8388608 + n, besitzer, HEIMATHAFEN, KLASSE_K)
		schiffe.schiffszahl_teilwirkung(besitzer, besitzer, FLOTTE)
	# Die ersten Termine der Schiffe laufen vor der Abwesenheit an (live, Zeitpunkt unverändert).
	_abarbeiten(l)


# AC-66 (headless): 48 h nachholen mit den echten Systemen; die Reservierungen laufen durch die echte LiniennetzApi
# und werden gezählt. Geprüft wird Zählung und Zustand, keine Zeit (ADR-0008 §7).
func test_ac66_nachholen_48h_echte_systeme_berichtet_kosten_je_reservierung() -> void:
	var l: Lauf = _bauen()
	var start_s: int = l.kern.spielzeit_s()
	var vorher: int = l.mess_api.anzahl
	l.uhr.vorwaerts(ABWESENHEIT_S)
	l.kern.zeit_pruefen()
	var t0: int = Time.get_ticks_usec()
	var bilder: int = _abarbeiten(l)
	var wand_us: int = Time.get_ticks_usec() - t0
	var reservierungen: int = l.mess_api.anzahl - vorher
	print("MESSUNG liniennetz nachholen 48h: wand_us=%d bilder=%d reservierungen=%d ohne_abfahrt=%d summe_us=%d max_us=%d" % [
			wand_us, bilder, reservierungen, l.mess_api.ohne_abfahrt, l.mess_api.summe_us, l.mess_api.maximum_us])
	assert_int(bilder).is_greater(0)
	assert_int(bilder).is_less(BILDER_MAX)
	assert_int(reservierungen).is_greater(0)
	assert_int(l.mess_api.ohne_abfahrt).is_equal(0)
	assert_int(l.mess_api.maximum_us).is_less_equal(l.mess_api.summe_us)
	assert_str(String(l.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(l.kern.fehler_wert()).is_equal(0)
	assert_int(l.kern.spielzeit_s()).is_equal(start_s + ABWESENHEIT_S)


# Gegenprobe: Ohne Abwesenheit reserviert niemand; die Zählung trennt echte Arbeit vom leeren Lauf.
func test_ohne_abwesenheit_keine_reservierung() -> void:
	var l: Lauf = _bauen()
	var vorher: int = l.mess_api.anzahl
	l.kern.zeit_pruefen()
	_abarbeiten(l)
	assert_int(l.mess_api.anzahl - vorher).is_equal(0)
