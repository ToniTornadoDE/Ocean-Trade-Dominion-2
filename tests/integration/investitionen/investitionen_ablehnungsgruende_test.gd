## Ablehnungsgründe aller Kaufkommandos mit den echten Teilprüfungen und Dispo (Investitionen Story 013; GDD Regel 2,
## Kommandotabelle, Edge Cases "Geld" und "Ziel und Grenzen"; AC-27, AC-13 Dispo-Teil; ADR-0005 §4).
## Hülle, Wirtschaft, Schiffe, Liniennetz, Fracht und Engpass sind die Produktionsklassen aus [HostSysteme]; die APIs gehen
## über das [ApiRegister] wie im Host. Es gibt keinen Kern, keinen Dienst und keine Dateien: jeder Fall ruft die Prüfung der
## Hülle (oder von Liniennetz bei `linie_aufloesen`, der Lesesicht bei `kauf_vorpruefen`) direkt auf. "Log" ist hier das
## Kommando-Log des Dienstes, den es nicht gibt; die Prüfung berührt es nie. Zustand und Zähler belegt die Prüfsumme P
## über alle Abschnitte der Systeme, dazu der Fehlerzähler E, jeweils vor und nach jedem Aufruf.
## Koordinator 2026-12-20: Integration statt Unit, weil echte Systeme und die Regeldaten-Datei `IN-Welt` geladen werden.
## Preise, Grenzen und Kaufpreise kommen aus den Regeldaten des Bündels `IN-Welt`, nicht aus Literalen.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")

const T_W: int = Szenario.T_W
const SPIELER: int = Szenario.SPIELER
const KLASSE_K: int = Szenario.KLASSE_K
const KLASSE_H: int = Szenario.KLASSE_H
const UNBEKANNT: int = Szenario.UNBEKANNT
## Beginn der Laufnummern für Hilfsobjekte der Aufbauten (hinter den Kommando-Quellen der Fälle).
const LAUF_SCHIFFE: int = 1000
const LAUF_LINIEN: int = 5000
## Gründe, die über diese Kommandos unerreichbar sind (AC-27).
const UNERREICHBAR: Array[StringName] = [&"kais_unveraendert", &"betrag_ungueltig", &"kein_konto"]


## Der gebaute Aufbau mit den echten Systemen.
class Aufbau:
	extends RefCounted
	var befund: LadeBefund
	var spielzeit: Spielzeit
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var systeme: Array[Fachsystem] = []
	var wirtschaft: Wirtschaft
	var schiffe: SchiffeSystem
	var netz: Liniennetz
	var huelle: Investitionen
	var register: LesesichtRegister
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var rd: InvestitionenRegeldaten
	## Kasse der Tabelle, wo sie nichts anderes nennt: das Startkapital der Regeldaten.
	var kasse_start: int = 0

	## Setzt die Kasse von [param besitzer] (Kassen-Seam des Testbaus, nur der Ausgangswert eines Falls).
	func kasse_setzen(besitzer: int, wert: int) -> void:
		seams.kasse_setzen(wirtschaft.konto(besitzer), wert)

	## Kaufpreis der Klasse aus den Weltdaten.
	func schiffspreis(klasse: int) -> int:
		return befund.regeln.welt.feld(WeltLeser.ART_KLASSE, klasse, &"kaufpreis")

	## Prüfsumme P über die Abschnitte aller Systeme; -1, wenn die Kodierung scheitert.
	func pruefsumme() -> int:
		var abschnitte: Array[AbschnittSchreiber] = []
		for system: Fachsystem in systeme:
			var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
			schreiber.schluessel = system.schluessel()
			schreiber.version = system.version()
			system.abschnitt_schreiben(schreiber)
			abschnitte.append(schreiber)
		var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(abschnitte)
		return e.wert if e.ok else -1


func _aufbau() -> Aufbau:
	var befund: LadeBefund = RegeldatenLader.new().laden(Szenario.buendel_text(Szenario.PFAD_IN_WELT), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var a: Aufbau = Aufbau.new()
	a.befund = befund
	var angebot: Dictionary = {}
	for s: Fachsystem in HostSysteme.bauen(befund, KernEinstellungen.new()):
		if [&"identitaet", &"ki", &"ereignisse"].has(s.schluessel()):
			continue
		a.systeme.append(s)
		s.fehler_port_setzen(FehlerPort.new(a.fehler))
		if s is Wirtschaft:
			a.wirtschaft = s as Wirtschaft
			angebot[ApiRegister.angebot_schluessel(&"wirtschaft", &"WirtschaftApi")] = a.wirtschaft.api()
		elif s is SchiffeSystem:
			a.schiffe = s as SchiffeSystem
			angebot[ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi")] = a.schiffe.api()
			angebot[ApiRegister.angebot_schluessel(&"schiffe", &"UmlaufQuelle")] = a.schiffe.umlauf_quelle()
		elif s is Liniennetz:
			a.netz = s as Liniennetz
			angebot[ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi")] = a.netz.api()
		elif s is Engpass:
			angebot[ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi")] = (s as Engpass).api()
		elif s is Fracht:
			angebot[ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi")] = (s as Fracht).api()
		elif s is Investitionen:
			a.huelle = s as Investitionen
	assert_object(a.huelle).is_not_null()
	for s: Fachsystem in a.systeme:
		s.apis_verdrahten(ApiRegister.new(s.schluessel(), angebot))
	a.spielzeit = Spielzeit.new(T_W)
	a.register = LesesichtRegister.new(a.spielzeit, a.systeme)
	var gruendung: Gruendung = Gruendung.new()
	gruendung.binden(Besitz.new(), FehlerPort.new(a.fehler))
	for s: Fachsystem in a.systeme:
		s.startzustand_anlegen(gruendung, a.register)
	a.rd = a.huelle.regeldaten()
	a.kasse_start = befund.wirtschaft_regeldaten.startkapital
	assert_int(a.kasse_start).is_equal(10_000_000)
	assert_int(a.fehler.wert).is_equal(0)
	return a


## Schließt Region 2 für Besitzer 1 über das echte Kommando auf und stellt danach die Kasse auf das Startkapital.
func _region_2_erschliessen(a: Aufbau) -> void:
	a.kasse_setzen(SPIELER, a.kasse_start)
	var k: Kommando = Szenario.kommando(T_W, SPIELER, &"region_erschliessen", {Investitionen.NUTZ_REGION: 2})
	assert_bool(a.huelle.kommando_pruefen(k).angenommen).is_true()
	a.huelle.kommando_anwenden(k)
	assert_bool(a.huelle.erschlossen(SPIELER, 3)).is_true()
	a.kasse_setzen(SPIELER, a.kasse_start)
	assert_int(a.fehler.wert).is_equal(0)


## Füllt die Flotte von Besitzer 1 bis `flotte_max` über die Teilwirkung von Schiffe.
func _flotte_fuellen(a: Aufbau) -> void:
	var grenze: int = a.befund.schiffe_regeldaten.flotte_max
	var n: int = 0
	while n <= grenze:
		var pr: PruefErgebnis = a.schiffe.api().schiff_anlegen_pruefen(SPIELER, 1, KLASSE_K)
		if not pr.angenommen:
			assert_str(String(pr.grund)).is_equal("flotte_max")
			return
		a.schiffe.api().schiff_anlegen(Kennungen.quelle_bilden(SPIELER, LAUF_SCHIFFE + n), SPIELER, 1, KLASSE_K)
		n += 1
	fail("Flotte erreicht flotte_max nicht")


## Füllt die aktiven Linien von Besitzer 1 bis `linien_max` mit Folgen [1, k] und [2, k]; [3, 4] bleibt frei.
func _linien_fuellen(a: Aufbau) -> void:
	var folgen: Array[Array] = []
	for k: int in range(3, 13):
		folgen.append([1, k])
		folgen.append([2, k])
	var n: int = 0
	for folge: Array in folgen:
		var haefen: Array[int] = []
		haefen.assign(folge)
		var pr: PruefErgebnis = a.netz.api().linie_anlegen_pruefen(SPIELER, haefen, 0)
		if not pr.angenommen:
			assert_str(String(pr.grund)).is_equal("linien_max")
			return
		a.netz.api().linie_anlegen(Kennungen.quelle_bilden(SPIELER, LAUF_LINIEN + n), SPIELER, haefen, 0, T_W)
		n += 1
	fail("Linien erreichen linien_max nicht")


## Prüft [param k] mit [param system] (Standard: die Hülle): abgelehnt mit [param grund], P und E unverändert, Kasse gleich.
func _ablehnung(a: Aufbau, k: Kommando, grund: String, system: Fachsystem = null) -> void:
	var pruefer: Fachsystem = system if system != null else a.huelle
	var p_vorher: int = a.pruefsumme()
	var e_vorher: int = a.fehler.wert
	var kasse_vorher: int = a.wirtschaft.konto(k.besitzer).kasse if a.wirtschaft.konto(k.besitzer) != null else 0
	var e: PruefErgebnis = pruefer.kommando_pruefen(k)
	assert_bool(e.angenommen).override_failure_message("%s %s: angenommen, erwartet %s" % [k.art, k.nutzdaten, grund]).is_false()
	assert_str(String(e.grund)).override_failure_message("%s %s" % [k.art, k.nutzdaten]).is_equal(grund)
	assert_bool(UNERREICHBAR.has(e.grund)).is_false()
	assert_int(a.pruefsumme()).is_not_equal(-1)
	assert_int(a.pruefsumme()).is_equal(p_vorher)
	assert_int(a.fehler.wert).is_equal(e_vorher)
	if a.wirtschaft.konto(k.besitzer) != null:
		assert_int(a.wirtschaft.konto(k.besitzer).kasse).is_equal(kasse_vorher)


func _schiff(hafen: int, klasse: int, besitzer: int = SPIELER) -> Kommando:
	return Szenario.kommando(T_W, besitzer, &"schiff_kaufen", InvestitionenKauf.schiff_nutzdaten(hafen, klasse))


func _linie(a: Aufbau, haefen: Array, stufe: int = 0, preis: int = -1, besitzer: int = SPIELER) -> Kommando:
	var p: int = a.rd.linie_preis() if preis < 0 else preis
	return Szenario.kommando(T_W, besitzer, &"linie_kaufen", Investitionen.linie_nutzdaten(haefen, stufe, p))


## `kai_kaufen(hafen, zahl)` mit dem aktuellen Preis `kai_preis · (zahl − 1)` (Startzustand: 1 Kai je Hafen), außer [param preis].
func _kai(a: Aufbau, hafen: int, zahl: int, preis: int = -1, besitzer: int = SPIELER) -> Kommando:
	var p: int = a.rd.kai_preis() * (zahl - 1) if preis < 0 else preis
	return Szenario.kommando(T_W, besitzer, &"kai_kaufen", Investitionen.kai_nutzdaten(hafen, zahl, p))


func _region(region: int, besitzer: int = SPIELER) -> Kommando:
	return Szenario.kommando(T_W, besitzer, &"region_erschliessen", {Investitionen.NUTZ_REGION: region})


# --- AC-27: schiff_kaufen ---

func test_ac27_schiff_kaufen_je_grund_ein_fall() -> void:
	var a: Aufbau = _aufbau()
	a.kasse_setzen(SPIELER, 0)
	_ablehnung(a, _schiff(99, KLASSE_K), "hafen_unbekannt")
	a.kasse_setzen(SPIELER, a.kasse_start)
	_ablehnung(a, _schiff(1, UNBEKANNT), "klasse_unbekannt")
	a.kasse_setzen(SPIELER, a.schiffspreis(KLASSE_H) - 1)
	_ablehnung(a, _schiff(1, KLASSE_H), "kasse_reicht_nicht")


func test_ac27_schiff_kaufen_flotte_max_mit_kasse_0() -> void:
	var a: Aufbau = _aufbau()
	_flotte_fuellen(a)
	a.kasse_setzen(SPIELER, 0)
	_ablehnung(a, _schiff(1, KLASSE_K), "flotte_max")


func test_ac27_schiff_kaufen_zwei_verstoesse_der_erste_gewinnt() -> void:
	var a: Aufbau = _aufbau()
	a.kasse_setzen(SPIELER, 0)
	# Unbekannter Hafen, unbekannte Klasse und Kasse 0: hafen_unbekannt.
	_ablehnung(a, _schiff(99, UNBEKANNT), "hafen_unbekannt")
	# Unbekannte Klasse und Kasse 0: klasse_unbekannt vor der Kasse.
	_ablehnung(a, _schiff(1, UNBEKANNT), "klasse_unbekannt")
	# Voller Fuhrpark, unbekannte Klasse: klasse_unbekannt vor flotte_max.
	_flotte_fuellen(a)
	_ablehnung(a, _schiff(1, UNBEKANNT), "klasse_unbekannt")
	# Voller Fuhrpark, unbekannter Hafen: hafen_unbekannt vor flotte_max.
	_ablehnung(a, _schiff(99, KLASSE_K), "hafen_unbekannt")


# --- AC-27: linie_kaufen ---

func test_ac27_linie_kaufen_je_grund_ein_fall_ohne_zustand() -> void:
	var a: Aufbau = _aufbau()
	var max_haefen: int = a.befund.liniennetz_regeldaten.haefen_je_linie_max()
	var zu_viele: Array[int] = []
	for i: int in range(1, max_haefen + 2):
		zu_viele.append(i)
	a.kasse_setzen(SPIELER, a.kasse_start)
	_ablehnung(a, _linie(a, [1]), "haefen_zahl")
	_ablehnung(a, _linie(a, zu_viele), "haefen_zahl")
	_ablehnung(a, _linie(a, [1, 99]), "hafen_unbekannt")
	a.kasse_setzen(SPIELER, 0)
	_ablehnung(a, _linie(a, [2, 1]), "linie_doppelt")
	a.kasse_setzen(SPIELER, a.kasse_start)
	var stufen: int = a.befund.liniennetz_regeldaten.takt_stufen_s().size()
	_ablehnung(a, _linie(a, [1, 2, 3], stufen), "takt_ungueltig")


func test_ac27_linie_kaufen_kasse_und_preis_bei_erschlossener_region_2() -> void:
	var a: Aufbau = _aufbau()
	_region_2_erschliessen(a)
	var preis: int = a.rd.linie_preis()
	a.kasse_setzen(SPIELER, preis - 1)
	_ablehnung(a, _linie(a, [1, 3]), "kasse_reicht_nicht")
	a.kasse_setzen(SPIELER, 0)
	_ablehnung(a, _linie(a, [1, 3], 0, preis - 1), "preis_abweichend")
	# Gegenprobe: mit gedeckter Kasse und aktuellem Preis geht dieselbe Linie durch.
	a.kasse_setzen(SPIELER, preis)
	assert_bool(a.huelle.kommando_pruefen(_linie(a, [1, 3])).angenommen).is_true()


func test_ac27_linie_kaufen_linien_max_mit_kasse_0() -> void:
	var a: Aufbau = _aufbau()
	_region_2_erschliessen(a)
	_linien_fuellen(a)
	a.kasse_setzen(SPIELER, 0)
	_ablehnung(a, _linie(a, [3, 4]), "linien_max")


func test_ac27_linie_kaufen_zwei_verstoesse_der_erste_gewinnt() -> void:
	var a: Aufbau = _aufbau()
	_region_2_erschliessen(a)
	var preis: int = a.rd.linie_preis()
	a.kasse_setzen(SPIELER, 0)
	# Zu wenige Häfen, falscher Preis, Kasse 0, ungültiger Takt: haefen_zahl.
	_ablehnung(a, _linie(a, [1], 4, preis - 1), "haefen_zahl")
	# Unbekannter Hafen, falscher Preis, Kasse 0: hafen_unbekannt.
	_ablehnung(a, _linie(a, [1, 99], 0, preis - 1), "hafen_unbekannt")
	# Doppelte Folge, falscher Preis, Kasse 0: linie_doppelt.
	_ablehnung(a, _linie(a, [2, 1], 0, preis - 1), "linie_doppelt")
	# Ungültiger Takt, falscher Preis, Kasse 0: takt_ungueltig vor preis_abweichend.
	_ablehnung(a, _linie(a, [1, 3], 4, preis - 1), "takt_ungueltig")
	# Falscher Preis und Kasse 0: preis_abweichend vor kasse_reicht_nicht.
	_ablehnung(a, _linie(a, [1, 3], 0, preis - 1), "preis_abweichend")
	# Volle Linienzahl, falscher Preis, Kasse 0: linien_max vor preis_abweichend.
	_linien_fuellen(a)
	a.kasse_setzen(SPIELER, 0)
	_ablehnung(a, _linie(a, [3, 4], 0, preis - 1), "linien_max")


# --- AC-27: kai_kaufen ---

func test_ac27_kai_kaufen_je_grund_ein_fall() -> void:
	var a: Aufbau = _aufbau()
	var kais_max: int = a.rd.kais_max()
	a.kasse_setzen(SPIELER, 0)
	_ablehnung(a, _kai(a, 99, 2), "hafen_unbekannt")
	# Ein Kai im Hafen 1: (1, 1) ist kein Zuwachs. `kais_unveraendert` bleibt dahinter verdeckt.
	_ablehnung(a, _kai(a, 1, 1, a.rd.kai_preis()), "kein_rueckbau")
	a.kasse_setzen(SPIELER, a.kasse_start)
	_ablehnung(a, _kai(a, 1, kais_max + 1), "kais_ungueltig")
	a.kasse_setzen(SPIELER, a.rd.kai_preis() - 1)
	_ablehnung(a, _kai(a, 1, 2), "kasse_reicht_nicht")
	a.kasse_setzen(SPIELER, 0)
	_ablehnung(a, _kai(a, 1, 2, a.rd.kai_preis() - 1), "preis_abweichend")


func test_ac27_kai_kaufen_zwei_verstoesse_der_erste_gewinnt() -> void:
	var a: Aufbau = _aufbau()
	var kais_max: int = a.rd.kais_max()
	a.kasse_setzen(SPIELER, 0)
	# Unbekannter Hafen und zu viele Kais: hafen_unbekannt.
	_ablehnung(a, _kai(a, 99, kais_max + 1), "hafen_unbekannt")
	# Kein Zuwachs und falscher Preis: kein_rueckbau.
	_ablehnung(a, _kai(a, 1, 1, 7), "kein_rueckbau")
	# Zu viele Kais und falscher Preis, Kasse 0: kais_ungueltig vor preis_abweichend.
	_ablehnung(a, _kai(a, 1, kais_max + 1, 7), "kais_ungueltig")


# --- AC-27: region_erschliessen ---

func test_ac27_region_erschliessen_je_grund_ein_fall() -> void:
	var a: Aufbau = _aufbau()
	a.kasse_setzen(SPIELER, 0)
	_ablehnung(a, _region(99), "region_unbekannt")
	_ablehnung(a, _region(1), "region_erschlossen")
	var preis: int = a.huelle.naechster_regionspreis(SPIELER)
	assert_int(preis).is_equal(a.rd.region_basis())
	a.kasse_setzen(SPIELER, preis - 1)
	_ablehnung(a, _region(2), "kasse_reicht_nicht")


func test_ac27_region_erschliessen_zwei_verstoesse_der_erste_gewinnt() -> void:
	var a: Aufbau = _aufbau()
	a.kasse_setzen(SPIELER, 0)
	# Unbekannte Region und Kasse 0: region_unbekannt vor der Kasse (die Tabellenzeile trägt beide Verstöße).
	_ablehnung(a, _region(99), "region_unbekannt")
	# Erschlossene Region und Kasse 0: region_erschlossen vor der Kasse.
	_ablehnung(a, _region(1), "region_erschlossen")
	# Dispo statt Kasse 0: dieselbe Reihenfolge.
	a.kasse_setzen(SPIELER, -1)
	_ablehnung(a, _region(99), "region_unbekannt")


# --- AC-27: linie_aufloesen (Liniennetz) ---

func _aufloesen(besitzer: int, linie: int) -> Kommando:
	return Szenario.kommando(T_W, besitzer, &"linie_aufloesen", {Liniennetz.NUTZ_LINIE: linie})


func test_ac27_linie_aufloesen_unbekannte_linie() -> void:
	var a: Aufbau = _aufbau()
	var unbekannt: int = Kennungen.quelle_bilden(SPIELER, LAUF_LINIEN + 999)
	_ablehnung(a, _aufloesen(SPIELER, unbekannt), LinieAufloesenPruefung.GRUND_LINIE_UNBEKANNT, a.netz)


func test_ac27_linie_aufloesen_weitere_gruende_der_kette_und_zwei_verstoesse() -> void:
	# Die Tabelle von AC-27 nennt nur `linie_unbekannt`; die Kette von Liniennetz hat dahinter `nicht_besitzer` und
	# `linie_aufgeloest`, hier mit der echten Teilprüfung belegt.
	var a: Aufbau = _aufbau()
	var linie: int = Kennungen.quelle_bilden(SPIELER, LAUF_LINIEN)
	var haefen: Array[int] = [1, 3]
	a.netz.api().linie_anlegen(linie, SPIELER, haefen, 0, T_W)
	assert_bool(a.netz.kommando_pruefen(_aufloesen(SPIELER, linie)).angenommen).is_true()
	# Linie eines anderen Besitzers: nicht_besitzer.
	_ablehnung(a, _aufloesen(2, linie), LinieAufloesenPruefung.GRUND_NICHT_BESITZER, a.netz)
	# Zwei Verstöße: unbekannte Linie und fremder Besitzer: linie_unbekannt gewinnt.
	var unbekannt: int = Kennungen.quelle_bilden(SPIELER, LAUF_LINIEN + 999)
	_ablehnung(a, _aufloesen(2, unbekannt), LinieAufloesenPruefung.GRUND_LINIE_UNBEKANNT, a.netz)
	# Aufgelöste Linie: linie_aufgeloest; mit fremdem Besitzer gewinnt nicht_besitzer.
	a.netz.kommando_anwenden(_aufloesen(SPIELER, linie))
	_ablehnung(a, _aufloesen(SPIELER, linie), LinieAufloesenPruefung.GRUND_LINIE_AUFGELOEST, a.netz)
	_ablehnung(a, _aufloesen(2, linie), LinieAufloesenPruefung.GRUND_NICHT_BESITZER, a.netz)


# --- AC-27: kauf_vorpruefen ---

func test_ac27_kauf_vorpruefen_hafen_nicht_erschlossen() -> void:
	var a: Aufbau = _aufbau()
	var sicht: InvestitionenLesesicht = a.register.sicht(&"investitionen") as InvestitionenLesesicht
	var kasse: int = a.kasse_start
	a.kasse_setzen(SPIELER, kasse)
	var faelle: Array[Kommando] = [_linie(a, [1, 3]), _schiff(3, KLASSE_K), _kai(a, 3, 2)]
	var p_vorher: int = a.pruefsumme()
	for k: Kommando in faelle:
		assert_str(String(sicht.kauf_vorpruefen(SPIELER, k))).override_failure_message(String(k.art)).is_equal("hafen_nicht_erschlossen")
		assert_int(a.pruefsumme()).is_equal(p_vorher)
		assert_int(a.fehler.wert).is_equal(0)
		assert_int(a.wirtschaft.konto(SPIELER).kasse).is_equal(kasse)
	# Zwei Verstöße: der unbekannte Hafen 99 bleibt dem Kommando; der nicht erschlossene Hafen 3 gilt.
	assert_str(String(sicht.kauf_vorpruefen(SPIELER, _linie(a, [99, 3])))).is_equal("hafen_nicht_erschlossen")
	# Nach der Erschließung von Region 2 läuft keine der drei Vorprüfungen mehr in diesen Grund.
	_region_2_erschliessen(a)
	sicht = a.register.sicht(&"investitionen") as InvestitionenLesesicht
	for k: Kommando in faelle:
		assert_str(String(sicht.kauf_vorpruefen(SPIELER, k))).is_equal("ok")


# --- AC-27: unerreichbare Gründe ---

func test_ac27_kais_unveraendert_betrag_ungueltig_und_kein_konto_sind_unerreichbar() -> void:
	var a: Aufbau = _aufbau()
	_region_2_erschliessen(a)
	var preis_linie: int = a.rd.linie_preis()
	var faelle: Array[Kommando] = [
		_kai(a, 1, 1, a.rd.kai_preis()), _kai(a, 1, 1, 0), _kai(a, 1, 2, 0), _kai(a, 1, 2, -1),
		_linie(a, [1, 3], 0, 0), _linie(a, [1, 3], 0, -preis_linie),
		_schiff(1, UNBEKANNT), _region(99),
	]
	var kassen: Array[int] = [a.kasse_start, 0, -1]
	var besitzer_liste: Array[int] = [SPIELER, 2]
	for besitzer: int in besitzer_liste:
		for kasse: int in kassen:
			a.kasse_setzen(besitzer, kasse)
			for k: Kommando in faelle:
				var kopie: Kommando = Szenario.kommando(k.zeitstempel, besitzer, k.art, k.nutzdaten)
				var e: PruefErgebnis = a.huelle.kommando_pruefen(kopie)
				assert_bool(UNERREICHBAR.has(e.grund)).override_failure_message(
						"%s %s Besitzer %d Kasse %d: %s" % [k.art, k.nutzdaten, besitzer, kasse, e.grund]).is_false()
	assert_int(a.fehler.wert).is_equal(0)


# --- AC-13 (Dispo-Teil) ---

func test_ac13_dispo_jedes_der_vier_kaufkommandos_scheitert_an_kasse_reicht_nicht() -> void:
	var a: Aufbau = _aufbau()
	_region_2_erschliessen(a)
	a.kasse_setzen(SPIELER, -1)
	assert_int(a.wirtschaft.konto(SPIELER).kasse).is_equal(-1)
	var kaeufe: Array[Kommando] = [
		_schiff(1, KLASSE_K), _linie(a, [1, 3]), _kai(a, 1, 2), _region(3),
	]
	for k: Kommando in kaeufe:
		_ablehnung(a, k, "kasse_reicht_nicht")
		assert_int(a.wirtschaft.konto(SPIELER).kasse).is_equal(-1)


func test_ac13_dispo_schiffe_linien_und_kais_bleiben_unveraendert_auch_nach_der_wirkung() -> void:
	var a: Aufbau = _aufbau()
	_region_2_erschliessen(a)
	a.kasse_setzen(SPIELER, -1)
	var p_vorher: int = a.pruefsumme()
	var kaeufe: Array[Kommando] = [_schiff(1, KLASSE_K), _linie(a, [1, 3]), _kai(a, 1, 2), _region(3)]
	for k: Kommando in kaeufe:
		assert_bool(a.huelle.kommando_pruefen(k).angenommen).is_false()
	# Die Wirkung wiederholt die Prüfung, lehnt ab und ändert den Zustand nicht (der Fehlerzähler zählt den Spieler).
	for k: Kommando in kaeufe:
		var zahl_vorher: int = a.fehler.wert
		a.huelle.kommando_anwenden(k)
		assert_int(a.fehler.wert).is_equal(zahl_vorher + 1)
	assert_int(a.pruefsumme()).is_equal(p_vorher)
	assert_int(a.wirtschaft.konto(SPIELER).kasse).is_equal(-1)
