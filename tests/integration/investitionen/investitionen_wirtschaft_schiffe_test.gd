## Investitionen mit dem echten Wirtschaft und Abrechnung und dem echten Schiffe und Reisen (Investitionen Story 014;
## GDD AC-28, AC-30; ersetzt in Wirtschaft AC-45 das `IN-Double`). Die Hülle, Wirtschaft, Schiffe, Liniennetz, Fracht und
## Engpass sind die Produktionsklassen aus [HostSysteme], die APIs gehen wie im Host über das [ApiRegister]. Kommandos laufen
## durch den echten [KommandoDienst] und den echten [EreignisLauf]; nur Identität, KI und Ereignisse fehlen, und es
## laufen nur die Stichtage von Wirtschaft: Fracht entsteht nicht, `aufkommen` ist 0, kein Schiff fährt von selbst.
## Teile, die `linie_kaufen` brauchen, gibt es hier nicht (Story 015).
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")

const T_W: int = Szenario.T_W
const KLASSE_K: int = Szenario.KLASSE_K
const KLASSE_H: int = Szenario.KLASSE_H
## Kennung der Startlinie von Besitzer 1 (Hafen 1 bis 2).
const START_LINIE: int = 12_582_912
const START_SCHIFF: int = 12_582_913
## Stichtage in Sekunden nach +0.
const STICHTAG_1: int = 21_600
const STICHTAG_2: int = 64_800
const KAUF_T: int = 32_400
## Periode des Stichtags +64 800: `periode_nr(t) = ab_div(t, 43 200) + 1`; T_W ist 41 530 · 43 200, also ab_div(T_W + 64 800, 43 200)
## = 41 531 und die Periode 41 532 (der Stichtag +21 600 schließt Periode 41 531).
const PERIODE_1: int = 41_531
const PERIODE_2: int = 41_532


## Der gebaute Aufbau mit den echten Systemen.
class Aufbau:
	extends RefCounted
	var spielzeit: Spielzeit
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var wirtschaft: Wirtschaft
	var schiffe: SchiffeSystem
	var netz: Liniennetz
	var huelle: Investitionen
	var register: LesesichtRegister
	var lauf: EreignisLauf
	var log: KommandoLog = KommandoLog.new()
	var dienst: KommandoDienst
	var entschieden: Array[PruefErgebnis] = []

	func entschieden_merken(e: PruefErgebnis) -> void:
		entschieden.append(e)

	## Löst die Verbindung des Dienstes, damit Aufbau und Dienst sich nicht gegenseitig halten.
	func trennen() -> void:
		if dienst.kommando_entschieden.is_connected(entschieden_merken):
			dienst.kommando_entschieden.disconnect(entschieden_merken)


func _aufbau() -> Aufbau:
	var befund: LadeBefund = RegeldatenLader.new().laden(Szenario.buendel_text(Szenario.PFAD_IN_WELT), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var a: Aufbau = Aufbau.new()
	var systeme: Array[Fachsystem] = []
	for s: Fachsystem in HostSysteme.bauen(befund, KernEinstellungen.new()):
		if not [&"identitaet", &"ki", &"ereignisse"].has(s.schluessel()):
			systeme.append(s)
	var angebot: Dictionary = {}
	for s: Fachsystem in systeme:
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
	for s: Fachsystem in systeme:
		s.apis_verdrahten(ApiRegister.new(s.schluessel(), angebot))
	a.spielzeit = Spielzeit.new(T_W)
	a.register = LesesichtRegister.new(a.spielzeit, systeme)
	var besitz: Besitz = Besitz.new()
	var gruendung: Gruendung = Gruendung.new()
	gruendung.binden(besitz, FehlerPort.new(a.fehler))
	for s: Fachsystem in systeme:
		s.startzustand_anlegen(gruendung, a.register)
	var befund_ereignisse: LadeBefund = EreignisseAufbau.regeln_befund()
	var phase: int = befund_ereignisse.regeln.ereignisphasen()[Wirtschaft.EREIGNIS_STICHTAG]
	var lauf_systeme: Array[Fachsystem] = [a.wirtschaft, a.huelle, a.schiffe]
	a.lauf = EreignisLauf.new(EreignisWarteschlange.new(), a.spielzeit, a.fehler, lauf_systeme, 100)
	a.lauf.phasen_setzen({Wirtschaft.EREIGNIS_STICHTAG: phase})
	a.lauf.folgeplan_setzen([Wirtschaft.SCHLUESSEL])
	for ereignis: Ereignis in a.wirtschaft.geplante_ereignisse():
		a.lauf.ereignis_planen(ereignis, phase)
	a.dienst = KommandoDienst.new(lauf_systeme, a.lauf, a.spielzeit, besitz, a.log, a.fehler, null, null, 0,
			JournalWeg.new(FakeSpeicher.new()))
	a.dienst.kommando_entschieden.connect(a.entschieden_merken)
	return a


## Schickt ein Kommando von Besitzer 1 zur laufenden Sekunde und lässt es wirken (Phase 255 der nächsten Sekunde).
func _senden(a: Aufbau, art: StringName, nutzdaten: Dictionary) -> PruefErgebnis:
	var e: PruefErgebnis = a.dienst.kommando_senden(Szenario.kommando(a.spielzeit.sekunden(), 1, art, nutzdaten))
	a.lauf.bis(a.spielzeit.sekunden() + 1)
	return e


func _kasse(a: Aufbau, besitzer: int = 1) -> int:
	return a.wirtschaft.konto(besitzer).kasse


func _betrieb(a: Aufbau, periode: int) -> int:
	var zeile: HauptbuchZeile = a.wirtschaft.konto(1).zeile_suchen(periode, HauptbuchZeile.Art.BETRIEB)
	return zeile.betrag if zeile != null else -1


func _schiff_von(a: Aufbau, quelle: int) -> Schiff:
	return a.schiffe.zustand().schiff(quelle)


# AC-28
func test_ac28_kauf_senkt_die_kasse_sofort_und_betriebskosten_laufen_ab_dem_kaufmoment() -> void:
	# Herleitung (Startkapital 10 000 000; K: Kaufpreis 7 200 000, Betrieb 800 000 je Tag = 400 000 je 43 200 s):
	#   +21 600: Betrieb 1 K · 21 600 s = 200 000          -> 9 800 000
	#   +32 400: Kauf K 7 200 000                          -> 2 600 000
	#   +64 800: 1 K · 43 200 s (400 000) + neues K · 32 400 s (300 000) = 700 000 -> 1 900 000
	var a: Aufbau = _aufbau()
	assert_int(_kasse(a)).is_equal(10_000_000)
	assert_int(a.schiffe.zustand().schiffe_anzahl()).is_equal(2)
	a.lauf.bis(T_W + STICHTAG_1)
	assert_int(_kasse(a)).is_equal(9_800_000)
	# `aufkommen` 0: Fracht läuft nicht im Lauf, also gibt es keine Erlöszeile.
	assert_object(a.wirtschaft.konto(1).zeile_suchen(PERIODE_1, HauptbuchZeile.Art.ERLOES)).is_null()
	a.lauf.bis(T_W + KAUF_T)
	assert_int(_kasse(a)).is_equal(9_800_000)

	var e: PruefErgebnis = _senden(a, &"schiff_kaufen", InvestitionenKauf.schiff_nutzdaten(1, KLASSE_K))

	assert_bool(e.angenommen).is_true()
	assert_int(_kasse(a)).is_equal(2_600_000)
	var marken: Array[Kaufmarke] = a.wirtschaft.konto(1).kaufmarken
	assert_int(marken.size()).is_equal(1)
	assert_str(String(marken[0].klasse)).is_equal("1")
	assert_int(marken[0].kaufsekunde).is_equal(T_W + KAUF_T)
	assert_array(a.wirtschaft.kaufmarken_verstoesse(a.register)).is_empty()
	a.lauf.bis(T_W + STICHTAG_2)
	assert_int(_betrieb(a, PERIODE_2)).is_equal(700_000)
	assert_int(_kasse(a)).is_equal(1_900_000)
	assert_object(a.wirtschaft.konto(1).zeile_suchen(PERIODE_2, HauptbuchZeile.Art.ERLOES)).is_null()
	assert_int(a.fehler.wert).is_equal(0)
	a.trennen()


# AC-30
func test_ac30_gekauftes_schiff_liegt_unzugeteilt_bis_ein_schiffszahl_setzen_es_zuteilt() -> void:
	var a: Aufbau = _aufbau()
	# Kassen-Seam: Region (6 000 000) plus H (24 000 000) übersteigen die Startkasse; AC-30 prüft die Zuteilung, nicht die Kasse.
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	assert_bool(seams.kasse_setzen(a.wirtschaft.konto(1), 60_000_000)).is_true()
	a.lauf.bis(T_W + KAUF_T)
	assert_bool(_senden(a, &"region_erschliessen", {Investitionen.NUTZ_REGION: 2}).angenommen).is_true()
	assert_bool(a.huelle.erschlossen(1, 3)).is_true()
	var vorher: int = a.schiffe.zustand().schiffe_anzahl()

	var e: PruefErgebnis = _senden(a, &"schiff_kaufen", InvestitionenKauf.schiff_nutzdaten(3, KLASSE_H))

	assert_bool(e.angenommen).is_true()
	assert_int(a.schiffe.zustand().schiffe_anzahl()).is_equal(vorher + 1)
	var neu: Schiff = null
	for s: Schiff in a.schiffe.zustand().schiffe():
		if s.besitzer == 1 and s.klasse == &"2":
			neu = s
	assert_object(neu).is_not_null()
	assert_int(neu.hafen).is_equal(3)
	assert_int(neu.linie).is_equal(0)
	# "Fährt nicht": über den Stichtag +64 800 hinaus bleibt es in Hafen 3 ohne Linie.
	a.lauf.bis(T_W + STICHTAG_2 + 1)
	assert_int(_schiff_von(a, neu.quelle).hafen).is_equal(3)
	assert_int(_schiff_von(a, neu.quelle).linie).is_equal(0)
	assert_int(neu.t_abfahrt).is_equal(Linie.KEINE)
	assert_int(a.schiffe.geplante_ereignisse().filter(func(x: Ereignis) -> bool: return x.quelle == neu.quelle).size()) \
			.is_equal(0)
	assert_int(_log_kommandos(a).size()).is_equal(2)
	for eintrag: Kommando in _log_kommandos(a):
		assert_str(String(eintrag.art)).is_not_equal("schiffszahl_setzen")

	# Erst das Kommando von Schiffe und Reisen teilt zu (Brennpunkte und Maßnahmen senden es im Spiel).
	var z: PruefErgebnis = _senden(a, &"schiffszahl_setzen", {"linie": START_LINIE, "soll": 2})
	assert_bool(z.angenommen).is_true()
	assert_int(_schiff_von(a, neu.quelle).linie).is_equal(START_LINIE)
	assert_int(a.fehler.wert).is_equal(0)
	a.trennen()


func _log_kommandos(a: Aufbau) -> Array[Kommando]:
	var liste: Array[Kommando] = []
	for i: int in a.log.groesse():
		liste.append(a.log.eintrag(i))
	return liste
