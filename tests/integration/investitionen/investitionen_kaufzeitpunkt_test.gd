## KI-Käufe am Sekundenende und Kaufzeitpunkt ohne Kaufenster (Investitionen Story 012; GDD Regel 1, 3, 5, Edge Cases
## "Geld"; AC-10 erster Teil, AC-12; Kern-Regeln 11 und 13). Die Hülle, Wirtschaft, Schiffe, Liniennetz, Fracht und Engpass
## sind die Produktionsklassen aus [HostSysteme]; Kommandos laufen durch den echten [KommandoDienst] mit seiner
## [KernZustand]-Maschine und den echten [EreignisLauf] (Phase 255 am Ende der Sekunde, Stichtag in Phase 50, `ki_zug` des
## `KI-Doubles` in Phase 60). Es gibt keinen vollen [Kern]: der Dienst prüft den Zustand und die Uhr selbst.
## "Sekunde t": der Lauf steht nach `bis(t)` in t; ein dann gesendetes Kommando trägt t und wirkt in Phase 255 von t,
## also nach dem Stichtag derselben Sekunde (Stichtag Phase 50).
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")

const T_W: int = Szenario.T_W
const KLASSE_K: int = Szenario.KLASSE_K
const SPIELER: int = Szenario.SPIELER
const KI: int = Szenario.KI
## Kaufpreis K, Betrieb von 1 K bis zum ersten Stichtag (400 000 je 43 200 s mal 21 600 s) und Kaipreis.
const PREIS_K: int = 7_200_000
const BETRIEB_ERSTER_STICHTAG: int = 200_000
const PREIS_KAI: int = 3_000_000
const STICHTAG_1: int = 21_600
## Phase des `ki_zug` (ADR-0005 §5).
const PHASE_KI_ZUG: int = 60
## Start der Perioden wie in Investitionen Story 014: der Stichtag +21 600 schließt Periode 41 531.
const PERIODE_1: int = 41_531


## Der gebaute Aufbau mit den echten Systemen, dem Dienst und der Zustandsmaschine.
class Lauf:
	extends RefCounted
	var spielzeit: Spielzeit
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var wirtschaft: Wirtschaft
	var schiffe: SchiffeSystem
	var huelle: Investitionen
	var lauf: EreignisLauf
	var log: KommandoLog = KommandoLog.new()
	var dienst: KommandoDienst
	var status: KernStatus = KernStatus.new()
	var zustand: KernZustand
	var ki: Szenario.KiDoubleKlasse = null


func _aufbau(ki_kommandos: Array[Kommando] = []) -> Lauf:
	var befund: LadeBefund = RegeldatenLader.new().laden(Szenario.buendel_text(Szenario.PFAD_IN_WELT), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var a: Lauf = Lauf.new()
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
			angebot[ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi")] = (s as Liniennetz).api()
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
	var register: LesesichtRegister = LesesichtRegister.new(a.spielzeit, systeme)
	var besitz: Besitz = Besitz.new()
	var gruendung: Gruendung = Gruendung.new()
	gruendung.binden(besitz, FehlerPort.new(a.fehler))
	for s: Fachsystem in systeme:
		s.startzustand_anlegen(gruendung, register)
	var befund_ereignisse: LadeBefund = EreignisseAufbau.regeln_befund()
	var stichtag_phase: int = befund_ereignisse.regeln.ereignisphasen()[Wirtschaft.EREIGNIS_STICHTAG]
	var lauf_systeme: Array[Fachsystem] = [a.wirtschaft, a.huelle, a.schiffe]
	if not ki_kommandos.is_empty():
		a.ki = Szenario.KiDoubleKlasse.new(null, ki_kommandos)
		lauf_systeme.append(a.ki)
	a.lauf = EreignisLauf.new(EreignisWarteschlange.new(), a.spielzeit, a.fehler, lauf_systeme, 100)
	a.lauf.phasen_setzen({Wirtschaft.EREIGNIS_STICHTAG: stichtag_phase, Szenario.KiDoubleKlasse.ART: PHASE_KI_ZUG})
	a.lauf.folgeplan_setzen([Wirtschaft.SCHLUESSEL])
	for ereignis: Ereignis in a.wirtschaft.geplante_ereignisse():
		a.lauf.ereignis_planen(ereignis, stichtag_phase)
	a.zustand = KernZustand.new(a.status)
	assert_bool(a.zustand.geladen()).is_true()
	assert_bool(a.zustand.uhr_erreicht()).is_true()
	a.dienst = KommandoDienst.new(lauf_systeme, a.lauf, a.spielzeit, besitz, a.log, a.fehler, a.zustand, null, 0,
			JournalWeg.new(FakeSpeicher.new()))
	if a.ki != null:
		a.ki.port_setzen(a.dienst)
		for ereignis: Ereignis in a.ki.geplante_ereignisse():
			assert_bool(a.lauf.ereignis_planen(ereignis, PHASE_KI_ZUG)).is_true()
	return a


## Setzt die Kasse von [param besitzer] (Kassen-Seam des Testbaus, nur für den Ausgangswert des Falls).
func _kasse_setzen(a: Lauf, besitzer: int, wert: int) -> void:
	assert_bool(WirtschaftSeams.new(true).kasse_setzen(a.wirtschaft.konto(besitzer), wert)).is_true()


func _kasse(a: Lauf, besitzer: int = SPIELER) -> int:
	return a.wirtschaft.konto(besitzer).kasse


## Sendet [param art] von Besitzer 1 in der laufenden Sekunde und lässt die Sekunde zu Ende laufen (Phase 255).
func _senden(a: Lauf, art: StringName, nutzdaten: Dictionary) -> PruefErgebnis:
	var e: PruefErgebnis = a.dienst.kommando_senden(Szenario.kommando(a.spielzeit.sekunden(), SPIELER, art, nutzdaten))
	a.lauf.bis(a.spielzeit.sekunden())
	return e


func _marken_verstoesse(a: Lauf) -> Array:
	return a.wirtschaft.kaufmarken_verstoesse(LesesichtRegister.new(a.spielzeit, [a.wirtschaft, a.schiffe, a.huelle]))


func _kauf_k() -> Dictionary:
	return InvestitionenKauf.schiff_nutzdaten(1, KLASSE_K)


func _schiffe_von(a: Lauf, besitzer: int) -> int:
	var n: int = 0
	for s: Schiff in a.schiffe.zustand().schiffe():
		if s.besitzer == besitzer:
			n += 1
	return n


func _betrieb(a: Lauf, periode: int) -> int:
	var zeile: HauptbuchZeile = a.wirtschaft.konto(SPIELER).zeile_suchen(periode, HauptbuchZeile.Art.BETRIEB)
	return zeile.betrag if zeile != null else -1


func _ki_doppelkauf() -> Array[Kommando]:
	var nutz: Dictionary = InvestitionenKauf.schiff_nutzdaten(5, KLASSE_K)
	return [Szenario.kommando(T_W + 3600, KI, &"schiff_kaufen", nutz), Szenario.kommando(T_W + 3600, KI, &"schiff_kaufen", nutz)]


# --- AC-10, erster Teil ---
# Die Obergrenze "höchstens ein Kauf je Sekunde" der echten KI gehört zu KI AC-39 im KI-Epic; hier gibt das Double fehlerhaft zwei.

func test_ac10_ki_gibt_zwei_kaeufe_in_einer_sekunde_nur_der_erste_wirkt() -> void:
	var a: Lauf = _aufbau(_ki_doppelkauf())
	assert_int(_kasse(a, KI)).is_equal(10_000_000)
	var schiffe_vorher: int = _schiffe_von(a, KI)
	var kasse_spieler: int = _kasse(a, SPIELER)

	a.lauf.bis(T_W + 3600)

	# Beide Kommandos kamen aus dem `ki_zug` in Phase 60, beide sind nach der Prüfung angenommen.
	assert_int(a.ki.ergebnisse.size()).is_equal(2)
	assert_bool(a.ki.ergebnisse[0].angenommen).is_true()
	assert_bool(a.ki.ergebnisse[1].angenommen).is_true()
	assert_int(a.log.groesse()).is_equal(2)
	# Am Ende der Sekunde wirkt nur der erste.
	assert_int(_schiffe_von(a, KI)).is_equal(schiffe_vorher + 1)
	assert_int(_kasse(a, KI)).is_equal(2_800_000)  # 10 000 000 - PREIS_K
	assert_int(_kasse(a, KI)).is_greater_equal(0)
	# Der zweite bleibt ohne Wirkung, E bleibt unverändert; der Spieler ist unberührt.
	assert_int(a.fehler.wert).is_equal(0)
	assert_int(_kasse(a, SPIELER)).is_equal(kasse_spieler)
	assert_array(_marken_verstoesse(a)).is_empty()


func test_ac10_kasse_bleibt_in_den_folgesekunden_unveraendert_und_nie_negativ() -> void:
	var a: Lauf = _aufbau(_ki_doppelkauf())
	a.lauf.bis(T_W + 3600)
	var schiffe: int = _schiffe_von(a, KI)
	a.lauf.bis(T_W + 3600 + 100)
	assert_int(_kasse(a, KI)).is_equal(2_800_000)
	assert_int(_schiffe_von(a, KI)).is_equal(schiffe)
	assert_int(a.fehler.wert).is_equal(0)


# --- AC-12: Kaufzeitpunkt ohne Kaufenster ---

func test_ac12_plus_21599_wird_angenommen() -> void:
	var lauf: Lauf = _aufbau()
	_kasse_setzen(lauf, SPIELER, 7_300_000)
	lauf.lauf.bis(T_W + STICHTAG_1 - 1)
	assert_int(_kasse(lauf)).is_equal(7_300_000)
	assert_int(_schiffe_von(lauf, SPIELER)).is_equal(1)

	var ergebnis: PruefErgebnis = _senden(lauf, &"schiff_kaufen", _kauf_k())

	assert_bool(ergebnis.angenommen).is_true()
	assert_int(_schiffe_von(lauf, SPIELER)).is_equal(2)
	assert_int(_kasse(lauf)).is_equal(100_000)
	assert_array(_marken_verstoesse(lauf)).is_empty()
	assert_int(lauf.fehler.wert).is_equal(0)


func test_ac12_stichtagssekunde_bucht_betrieb_vor_dem_kauf_und_die_kasse_lehnt_ab() -> void:
	# Der Stichtag (Phase 50) bucht `betrieb` 200 000 vor der Kaufwirkung (Phase 255) derselben Sekunde.
	var lauf: Lauf = _aufbau()
	_kasse_setzen(lauf, SPIELER, 7_300_000)
	lauf.lauf.bis(T_W + STICHTAG_1)
	assert_int(_betrieb(lauf, PERIODE_1)).is_equal(BETRIEB_ERSTER_STICHTAG)
	assert_int(_kasse(lauf)).is_equal(7_100_000)

	var ergebnis: PruefErgebnis = _senden(lauf, &"schiff_kaufen", _kauf_k())

	assert_bool(ergebnis.angenommen).is_false()
	assert_str(String(ergebnis.grund)).is_equal("kasse_reicht_nicht")
	assert_int(_schiffe_von(lauf, SPIELER)).is_equal(1)
	assert_int(_kasse(lauf)).is_equal(7_100_000)
	assert_int(lauf.log.groesse()).is_equal(0)
	assert_array(_marken_verstoesse(lauf)).is_empty()
	assert_int(lauf.fehler.wert).is_equal(0)


func test_ac12_plus_1_wird_angenommen() -> void:
	var lauf: Lauf = _aufbau()
	_kasse_setzen(lauf, SPIELER, 7_300_000)
	lauf.lauf.bis(T_W + 1)

	var ergebnis: PruefErgebnis = _senden(lauf, &"schiff_kaufen", _kauf_k())

	assert_bool(ergebnis.angenommen).is_true()
	assert_int(_kasse(lauf)).is_equal(100_000)
	assert_int(_schiffe_von(lauf, SPIELER)).is_equal(2)
	assert_array(_marken_verstoesse(lauf)).is_empty()


func test_ac12_plus_43200_kasse_reicht_nicht_fuer_k() -> void:
	var lauf: Lauf = _aufbau()
	_kasse_setzen(lauf, SPIELER, 7_300_000)
	lauf.lauf.bis(T_W + 43_200)
	assert_int(_kasse(lauf)).is_equal(7_100_000)

	var ergebnis: PruefErgebnis = _senden(lauf, &"schiff_kaufen", _kauf_k())

	assert_bool(ergebnis.angenommen).is_false()
	assert_str(String(ergebnis.grund)).is_equal("kasse_reicht_nicht")
	assert_int(_kasse(lauf)).is_equal(7_100_000)
	assert_array(_marken_verstoesse(lauf)).is_empty()


func test_ac12_plus_43200_nimmt_einen_kai_fuer_drei_millionen_an() -> void:
	# Hafen 2 hat in der Fixture `start_kais` 1; Zielzahl 2 kostet 1 Kai: 3 000 000 (`kai_preis` der Fixture) mal (2 - 1).
	var lauf: Lauf = _aufbau()
	_kasse_setzen(lauf, SPIELER, 7_300_000)
	lauf.lauf.bis(T_W + 43_200)

	var ergebnis: PruefErgebnis = _senden(lauf, &"kai_kaufen", Investitionen.kai_nutzdaten(2, 2, PREIS_KAI))

	assert_bool(ergebnis.angenommen).is_true()
	assert_int(_kasse(lauf)).is_equal(4_100_000)
	assert_array(_marken_verstoesse(lauf)).is_empty()
	assert_int(lauf.fehler.wert).is_equal(0)


func test_ac12_es_gibt_kein_kaufenster_jede_sekunde_zwischen_den_stichtagen_nimmt_an() -> void:
	# Stichproben quer durch die Periode: kein Zeitpunkt vor dem ersten Stichtag lehnt einen gedeckten Kauf ab.
	for sekunde: int in [0, 1, 3599, 10_800, 21_598]:
		var lauf: Lauf = _aufbau()
		lauf.lauf.bis(T_W + sekunde)
		var ergebnis: PruefErgebnis = _senden(lauf, &"schiff_kaufen", _kauf_k())
		assert_bool(ergebnis.angenommen).is_true()
		assert_int(_kasse(lauf)).is_equal(10_000_000 - PREIS_K)


# --- AC-12: Zustand des Kerns ---

func test_ac12_nachholen_lehnt_spielerkauf_ohne_vormerkung_ab() -> void:
	var lauf: Lauf = _aufbau()
	lauf.lauf.bis(T_W + 100)
	assert_bool(lauf.zustand.rueckstand_ueberschritten()).is_true()

	_ablehnung_ohne_vormerkung_pruefen(lauf)

	# Rückweg nach Live.
	assert_bool(lauf.zustand.uhr_erreicht()).is_true()
	_keine_wirkung_nach_rueckkehr_pruefen(lauf)


func test_ac12_pausiert_lehnt_spielerkauf_ohne_vormerkung_ab() -> void:
	var lauf: Lauf = _aufbau()
	lauf.lauf.bis(T_W + 100)
	assert_bool(lauf.zustand.verstecken()).is_true()

	_ablehnung_ohne_vormerkung_pruefen(lauf)

	# Rückweg: Pausiert, `zeigen()`, Nachholen, `uhr_erreicht()`, Live.
	assert_bool(lauf.zustand.zeigen()).is_true()
	assert_bool(lauf.zustand.uhr_erreicht()).is_true()
	_keine_wirkung_nach_rueckkehr_pruefen(lauf)


func _ablehnung_ohne_vormerkung_pruefen(lauf: Lauf) -> void:
	var ergebnis: PruefErgebnis = _senden(lauf, &"schiff_kaufen", _kauf_k())
	assert_bool(ergebnis.angenommen).is_false()
	assert_str(String(ergebnis.grund)).is_equal("nicht_live")
	assert_bool(ergebnis.offen).is_false()
	assert_int(lauf.log.groesse()).is_equal(0)
	assert_int(_kasse(lauf)).is_equal(10_000_000)
	assert_int(_schiffe_von(lauf, SPIELER)).is_equal(1)


## Zurück in Live und weiter gelaufen: der abgelehnte Kauf wirkt nicht nachträglich.
func _keine_wirkung_nach_rueckkehr_pruefen(lauf: Lauf) -> void:
	assert_str(String(lauf.zustand.zustand())).is_equal(String(KernZustand.LIVE))
	lauf.lauf.bis(T_W + 200)
	assert_int(_kasse(lauf)).is_equal(10_000_000)
	assert_int(_schiffe_von(lauf, SPIELER)).is_equal(1)
	assert_int(lauf.log.groesse()).is_equal(0)
	assert_array(_marken_verstoesse(lauf)).is_empty()
	assert_int(lauf.fehler.wert).is_equal(0)


func test_ac12_ki_kauft_in_nachholen() -> void:
	var nutz: Dictionary = InvestitionenKauf.schiff_nutzdaten(5, KLASSE_K)
	var lauf: Lauf = _aufbau([Szenario.kommando(T_W + 3600, KI, &"schiff_kaufen", nutz)])
	assert_bool(lauf.zustand.rueckstand_ueberschritten()).is_true()
	var schiffe_vorher: int = _schiffe_von(lauf, KI)

	lauf.lauf.bis(T_W + 3600)

	assert_int(lauf.ki.ergebnisse.size()).is_equal(1)
	assert_bool(lauf.ki.ergebnisse[0].angenommen).is_true()
	assert_int(_schiffe_von(lauf, KI)).is_equal(schiffe_vorher + 1)
	assert_int(_kasse(lauf, KI)).is_equal(10_000_000 - PREIS_K)
	assert_array(_marken_verstoesse(lauf)).is_empty()
	assert_int(lauf.fehler.wert).is_equal(0)
