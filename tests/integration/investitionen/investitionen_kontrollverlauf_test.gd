## Kontrollverlauf ohne Kauf und abgelehnte Käufe im Kontrollverlauf (Investitionen Story 016; GDD Regeln 3, 7, 8, 11,
## Edge Cases "Nachweis und Kontrollverlauf"; AC-32, AC-33). Wirtschaft, Schiffe, Liniennetz, Engpass, Fracht und die
## Hülle sind die Produktionsklassen aus [HostSysteme] mit den Regeldaten `IN-Welt`; Kommandos laufen durch den echten
## [KommandoDienst], die Kontrollverläufe durch echte [KernFork] und [Kontrollverlauf] (ohne Nachweis: Messwerte und
## Ergebnis je Eingriff gehören dem Nachweis-Epic, hier zählen Kasse, Netz, `quelle` und E). Es gibt keinen vollen [Kern]
## und darum kein `kontroll_grenzen_setzen`: der Kontrollverlauf wird ohne Planer von Hand gebaut.
##
## Abweichung vom GDD: AC-33 nutzt ein eigenes Double (`MassnahmeMitLieferung`) statt des `FA-Doubles` aus Wirtschaft (dessen
## `kopieren()` den Fork ohne Lieferung ließe); Planer und `HaltMarke` mit Kontingenten übt dieser Test nicht aus (AC-16 steht in
## `investitionen_eingriffs_ids_test`).
##
## Abweichung vom GDD: "Szenario `IN`" hat Kaufsummen (6 + 2 + 3 + 7,2 Mio.), die die 10 Mio. Startkasse übersteigen. Der
## Test setzt die Kasse von Besitzer 1 bei +0 auf [constant KASSE_IN]; AC-32 vergleicht nur Unterschiede.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")

const T_W: int = Szenario.T_W
const SPIELER: int = Szenario.SPIELER
const WELT_SEED: int = 20261220
## Genug Kasse für alle Käufe des Szenarios `IN` (Test-Ausgangswert).
const KASSE_IN: int = 40_000_000
## Phase der Lieferung des Doubles (Phase 30, wie das `FA-Double`).
const PHASE_LIEFERUNG: int = 30
## Ausgangskasse und Lieferung von AC-33.
const KASSE_33: int = 6_150_000
const LIEFERUNG_ERLOES: int = 2_100_000
const LIEFERUNG_MENGE: int = 400
const BETRIEB_ERSTER_STICHTAG: int = 200_000
const STICHTAG_1: int = 21_600
const T_MASSNAHME: int = 60
const T_LIEFERUNG: int = 3_600
const T_REGION_33: int = 25_200
const T_LINIE_33: int = 28_800
const REGION_2: int = 2
const LINIE_HAEFEN: Array[int] = [1, 3]


## `MA-Double` und `FA-Double` in einem System (Stelle `fracht` neben der echten Fracht: die Matrix erlaubt nur dort `fracht>wirtschaft>WirtschaftApi`): nimmt `test_massnahme` an und
## liefert zur geplanten Sekunde 400 TEU von 1 nach 2 an die Wirtschaft, nur wenn die Maßnahme gewirkt hat. Eigenes
## `kopieren()`: sonst wäre die Kopie im Fork ein nacktes Zeitsystem, das nie liefert, und AC-33 würde ohne Bedingung grün.
class MassnahmeMitLieferung:
	extends TestSystemTermine

	const ART_LIEFERUNG: StringName = &"massnahme_lieferung"
	const ART_MASSNAHME: StringName = &"test_massnahme"

	## Erlös je Lieferung in Reihenfolge (Rückgabe von `fracht_abgeliefert`).
	var erloese: Array[int] = []
	var _wirtschaft: WirtschaftApi = null

	func _init(zeiten: Array[int], version_: int = 1) -> void:
		super._init(&"fracht", ART_LIEFERUNG, zeiten, version_)

	func apis_verdrahten(register: ApiRegister) -> void:
		_wirtschaft = register.api(&"wirtschaft", &"WirtschaftApi") as WirtschaftApi

	func kommandoarten() -> Array[StringName]:
		return [ART_MASSNAHME]

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		var e: PruefErgebnis = PruefErgebnis.new()
		e.angenommen = kommando.art == ART_MASSNAHME
		return e

	func kommando_anwenden(kommando: Kommando) -> Wirkung:
		if kommando.art == ART_MASSNAHME:
			zustandswert += 1
		return Wirkung.new()

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		super.ereignis_behandeln(ereignis)
		if ereignis.art == ART_LIEFERUNG and zustandswert > 0 and _wirtschaft != null:
			erloese.append(_wirtschaft.fracht_abgeliefert(SPIELER, 1, 2, LIEFERUNG_MENGE))

	func kopieren() -> Fachsystem:
		var kopie: MassnahmeMitLieferung = MassnahmeMitLieferung.new(_zeiten, _version)
		kopie.behandelt_anzahl = behandelt_anzahl
		kopie.zustandswert = zustandswert
		kopie.erloese = erloese.duplicate()
		return kopie


## Der Hauptverlauf mit allen Teilen, die [KernFork] als [KernFork.Verlauf] braucht.
class Lauf:
	extends RefCounted
	var spielzeit: Spielzeit
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var systeme: Array[Fachsystem] = []
	var wirtschaft: Wirtschaft
	var lauf: EreignisLauf
	var log: KommandoLog = KommandoLog.new()
	var besitz: Besitz = Besitz.new()
	var dienst: KommandoDienst
	var verlauf: KernFork.Verlauf
	var massnahme: MassnahmeMitLieferung = null


func _aufbau(mit_lieferung: bool = false, kasse: int = KASSE_IN) -> Lauf:
	var befund: LadeBefund = RegeldatenLader.new().laden(Szenario.buendel_text(Szenario.PFAD_IN_WELT), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var a: Lauf = Lauf.new()
	for s: Fachsystem in HostSysteme.bauen(befund, KernEinstellungen.new()):
		if not [&"identitaet", &"ki", &"ereignisse"].has(s.schluessel()):
			a.systeme.append(s)
	if mit_lieferung:
		a.massnahme = MassnahmeMitLieferung.new([T_W + T_LIEFERUNG] as Array[int])
		a.systeme.push_front(a.massnahme)
	var angebot: Dictionary = {}
	for s: Fachsystem in a.systeme:
		s.fehler_port_setzen(FehlerPort.new(a.fehler))
		if s is Wirtschaft:
			a.wirtschaft = s as Wirtschaft
			angebot[ApiRegister.angebot_schluessel(&"wirtschaft", &"WirtschaftApi")] = a.wirtschaft.api()
		elif s is SchiffeSystem:
			angebot[ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi")] = (s as SchiffeSystem).api()
			angebot[ApiRegister.angebot_schluessel(&"schiffe", &"UmlaufQuelle")] = (s as SchiffeSystem).umlauf_quelle()
		elif s is Liniennetz:
			angebot[ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi")] = (s as Liniennetz).api()
		elif s is Engpass:
			angebot[ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi")] = (s as Engpass).api()
		elif s is Fracht:
			angebot[ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi")] = (s as Fracht).api()
	for s: Fachsystem in a.systeme:
		s.apis_verdrahten(ApiRegister.new(s.schluessel(), angebot))
	a.spielzeit = Spielzeit.new(T_W)
	var register: LesesichtRegister = LesesichtRegister.new(a.spielzeit, a.systeme)
	var gruendung: Gruendung = Gruendung.new()
	gruendung.binden(a.besitz, FehlerPort.new(a.fehler))
	for s: Fachsystem in a.systeme:
		s.startzustand_anlegen(gruendung, register)
	assert_bool(WirtschaftSeams.new(true).kasse_setzen(a.wirtschaft.konto(SPIELER), kasse)).is_true()
	var stichtag_phase: int = EreignisseAufbau.regeln_befund().regeln.ereignisphasen()[Wirtschaft.EREIGNIS_STICHTAG]
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	a.lauf = EreignisLauf.new(schlange, a.spielzeit, a.fehler, a.systeme, 100)
	var phasen: Dictionary = {Wirtschaft.EREIGNIS_STICHTAG: stichtag_phase}
	if mit_lieferung:
		phasen[MassnahmeMitLieferung.ART_LIEFERUNG] = PHASE_LIEFERUNG
	a.lauf.phasen_setzen(phasen)
	a.lauf.folgeplan_setzen([Wirtschaft.SCHLUESSEL])
	for ereignis: Ereignis in a.wirtschaft.geplante_ereignisse():
		a.lauf.ereignis_planen(ereignis, stichtag_phase)
	if mit_lieferung:
		for ereignis: Ereignis in a.massnahme.geplante_ereignisse():
			assert_bool(a.lauf.ereignis_planen(ereignis, PHASE_LIEFERUNG)).is_true()
	var zustand: KernZustand = KernZustand.new(KernStatus.new())
	assert_bool(zustand.geladen()).is_true()
	assert_bool(zustand.uhr_erreicht()).is_true()
	a.dienst = KommandoDienst.new(a.systeme, a.lauf, a.spielzeit, a.besitz, a.log, a.fehler, zustand, null, 0,
			JournalWeg.new(FakeSpeicher.new()))
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = a.systeme
	v.schlange = schlange
	v.lauf = a.lauf
	v.spielzeit = a.spielzeit
	v.fehler = a.fehler
	v.besitz = a.besitz
	v.log = a.log
	v.zufall = ZufallZustand.new()
	v.welt_seed = WELT_SEED
	v.angebot = angebot
	a.verlauf = v
	return a


## Sendet [param art] von Besitzer 1 in der laufenden Sekunde, lässt die Sekunde zu Ende laufen (Phase 255).
func _senden(a: Lauf, art: StringName, nutzdaten: Dictionary, eingriff: bool) -> PruefErgebnis:
	var k: Kommando = Szenario.kommando(a.spielzeit.sekunden(), SPIELER, art, nutzdaten)
	if eingriff:
		k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var e: PruefErgebnis = a.dienst.kommando_senden(k)
	a.lauf.bis(a.spielzeit.sekunden())
	return e


func _angenommen(e: PruefErgebnis) -> PruefErgebnis:
	assert_str(String(e.grund)).is_equal("")
	assert_bool(e.angenommen).is_true()
	return e


## Kommando des Szenarios `IN` mit der Art [param art] (Nutzdaten wie in [Szenario]).
func _szenario_kommando(art: StringName) -> Kommando:
	for k: Kommando in Szenario.spieler_kommandos():
		if k.art == art:
			return k
	return null


## Sendet das Szenario-Kommando [param art] in seiner Sekunde (Weltsekunde `T_W` + [param sekunde]).
func _in_senden(a: Lauf, art: StringName, eingriff: bool) -> PruefErgebnis:
	var k: Kommando = _szenario_kommando(art)
	assert_object(k).is_not_null()
	a.lauf.bis(k.zeitstempel)
	return _angenommen(_senden(a, art, k.nutzdaten, eingriff))


func _kontrolle(a: Lauf, fork: KernFork, ohne_id: int) -> Kontrollverlauf:
	return Kontrollverlauf.new(fork, a.log, ohne_id, null)


func _halt(t_s: int) -> HaltMarke:
	var h: HaltMarke = HaltMarke.new()
	h.t_s = t_s
	return h


func _wirtschaft_von(systeme: Array[Fachsystem]) -> Wirtschaft:
	for s: Fachsystem in systeme:
		if s is Wirtschaft:
			return s as Wirtschaft
	return null


func _kasse_von(systeme: Array[Fachsystem]) -> int:
	return _wirtschaft_von(systeme).konto(SPIELER).kasse


func _linie_vorhanden(systeme: Array[Fachsystem]) -> bool:
	for s: Fachsystem in systeme:
		if s is Liniennetz:
			for l: Linie in (s as Liniennetz).zustand().linien():
				if l.besitzer == SPIELER and l.haefen == LINIE_HAEFEN:
					return true
	return false


func _schiff_quellen(systeme: Array[Fachsystem]) -> Array[int]:
	var quellen: Array[int] = []
	for s: Fachsystem in systeme:
		if s is SchiffeSystem:
			for schiff: Schiff in (s as SchiffeSystem).zustand().schiffe():
				if schiff.besitzer == SPIELER:
					quellen.append(schiff.quelle)
	quellen.sort()
	return quellen


func _massnahme_von(systeme: Array[Fachsystem]) -> MassnahmeMitLieferung:
	for s: Fachsystem in systeme:
		if s is MassnahmeMitLieferung:
			return s as MassnahmeMitLieferung
	return null


func _region_erschlossen(systeme: Array[Fachsystem]) -> bool:
	for s: Fachsystem in systeme:
		if s is Investitionen:
			return (s as Investitionen).erschlossen(SPIELER, 3)
	return false


# --- AC-32 ---

## Hauptverlauf des Szenarios `IN` ohne KI; [param linie_id] und [param kai_id] sind die Eingriffs-IDs. Die Forks stehen
## vor `linie_kaufen` (+7200): einer ohne die Linie, einer ohne den Kai.
class SzenarioIn:
	extends RefCounted
	var a: Lauf
	var linie_id: int = 0
	var kai_id: int = 0
	var fork_linie: KernFork
	var fork_kai: KernFork
	var ausgang_quellen: Array[int] = []


func _szenario_in_bauen() -> SzenarioIn:
	var s: SzenarioIn = SzenarioIn.new()
	s.a = _aufbau()
	s.ausgang_quellen = _schiff_quellen(s.a.systeme)
	_in_senden(s.a, Szenario.ART_REGION_ERSCHLIESSEN, false)
	s.a.lauf.bis(T_W + 7200)
	var e_vorher: int = s.a.fehler.wert
	s.fork_linie = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, s.a.verlauf)
	s.fork_kai = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, s.a.verlauf)
	assert_int(s.a.fehler.wert).is_equal(e_vorher)
	s.linie_id = _in_senden(s.a, Szenario.ART_LINIE_KAUFEN, true).eingriff_id
	s.kai_id = _in_senden(s.a, Szenario.ART_KAI_KAUFEN, true).eingriff_id
	_in_senden(s.a, Szenario.ART_SCHIFF_KAUFEN, false)
	assert_int(s.a.spielzeit.sekunden()).is_equal(Szenario.tag_beginn(2))
	return s


func test_ac32_kontrollverlauf_ohne_linie_hat_zwei_millionen_mehr_kasse_und_keine_linie() -> void:
	var s: SzenarioIn = _szenario_in_bauen()
	assert_int(s.linie_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(s.kai_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	assert_bool(_linie_vorhanden(s.a.systeme)).is_true()
	var haupt_kasse: int = _kasse_von(s.a.systeme)
	var haupt_e: int = s.a.fehler.wert
	var e_fork_vorher: int = s.fork_linie.fehler_wert()

	var kontrolle: Kontrollverlauf = _kontrolle(s.a, s.fork_linie, s.linie_id)
	assert_bool(kontrolle.rechnen(_halt(Szenario.tag_beginn(2)))).is_true()

	var fork_systeme: Array[Fachsystem] = s.fork_linie.systeme()
	assert_int(_kasse_von(fork_systeme) - haupt_kasse).is_equal(Szenario.PREIS_LINIE)
	assert_int(Szenario.PREIS_LINIE).is_equal(2_000_000)
	assert_bool(_linie_vorhanden(fork_systeme)).is_false()
	assert_int(s.fork_linie.fehler_wert()).is_equal(e_fork_vorher)
	assert_array(kontrolle.abgelehnte_indizes()).is_empty()
	# Der Hauptverlauf bleibt unberührt.
	assert_int(_kasse_von(s.a.systeme)).is_equal(haupt_kasse)
	assert_bool(_linie_vorhanden(s.a.systeme)).is_true()
	assert_int(s.a.fehler.wert).is_equal(haupt_e)


func test_ac32_schiff_aus_tag_2_hat_in_beiden_verlaeufen_dieselbe_quelle() -> void:
	var s: SzenarioIn = _szenario_in_bauen()
	var kontrolle: Kontrollverlauf = _kontrolle(s.a, s.fork_linie, s.linie_id)
	assert_bool(kontrolle.rechnen(_halt(Szenario.tag_beginn(2)))).is_true()

	var haupt: Array[int] = _schiff_quellen(s.a.systeme)
	var kontroll: Array[int] = _schiff_quellen(s.fork_linie.systeme())

	assert_int(haupt.size()).is_equal(s.ausgang_quellen.size() + 1)
	for quelle: int in haupt:
		assert_bool(Kennungen.quelle_gueltig(quelle)).is_true()
	assert_array(kontroll).is_equal(haupt)


func test_ac32_kontrollverlauf_ohne_kai_hat_drei_millionen_mehr_kasse() -> void:
	var s: SzenarioIn = _szenario_in_bauen()
	var haupt_kasse: int = _kasse_von(s.a.systeme)
	var e_fork_vorher: int = s.fork_kai.fehler_wert()

	var kontrolle: Kontrollverlauf = _kontrolle(s.a, s.fork_kai, s.kai_id)
	assert_bool(kontrolle.rechnen(_halt(Szenario.tag_beginn(2)))).is_true()

	assert_int(_kasse_von(s.fork_kai.systeme()) - haupt_kasse).is_equal(Szenario.PREIS_KAI)
	assert_int(Szenario.PREIS_KAI).is_equal(3_000_000)
	assert_int(s.fork_kai.fehler_wert()).is_equal(e_fork_vorher)
	assert_array(kontrolle.abgelehnte_indizes()).is_empty()
	# Die Linie ist hier gekauft, nur der Kai fehlt.
	assert_bool(_linie_vorhanden(s.fork_kai.systeme())).is_true()
	assert_array(_schiff_quellen(s.fork_kai.systeme())).is_equal(_schiff_quellen(s.a.systeme))


func test_ac32_region_und_schiff_werden_in_keinem_kontrollverlauf_weggelassen() -> void:
	var s: SzenarioIn = _szenario_in_bauen()
	# Region 2 und Schiff tragen keine Eingriffs-ID, also nennt kein Kontrollauftrag sie als weggelassen.
	var ids: Array[int] = []
	for i: int in s.a.log.groesse():
		ids.append(s.a.log.eintrag(i).eingriff_id)
	assert_array(ids).is_equal([Kennungen.KEIN_EINGRIFF, s.linie_id, s.kai_id, Kennungen.KEIN_EINGRIFF])
	for paar: Array in [[s.fork_linie, s.linie_id], [s.fork_kai, s.kai_id]]:
		var fork: KernFork = paar[0] as KernFork
		var kontrolle: Kontrollverlauf = _kontrolle(s.a, fork, paar[1] as int)
		assert_bool(kontrolle.rechnen(_halt(Szenario.tag_beginn(2)))).is_true()
		# Region 2 erschlossen, Schiff da, nichts abgelehnt: beide Kommandos liefen.
		assert_bool(_region_erschlossen(fork.systeme())).is_true()
		assert_int(_schiff_quellen(fork.systeme()).size()).is_equal(s.ausgang_quellen.size() + 1)
		assert_array(kontrolle.abgelehnte_indizes()).is_empty()
		assert_int(kontrolle.angenommen_anzahl()).is_equal(2)


# --- Fixture: `spieler_kommandos()` durch den Kern ---

func test_szenario_spieler_kommandos_werden_angenommen_und_buchen_je_kauf() -> void:
	var a: Lauf = _aufbau()
	var erwartet: Dictionary = {
		Szenario.ART_REGION_ERSCHLIESSEN: 6_000_000, Szenario.ART_LINIE_KAUFEN: Szenario.PREIS_LINIE,
		Szenario.ART_KAI_KAUFEN: Szenario.PREIS_KAI, Szenario.ART_SCHIFF_KAUFEN: 7_200_000}
	for k: Kommando in Szenario.spieler_kommandos():
		a.lauf.bis(k.zeitstempel)
		var vorher: int = _kasse_von(a.systeme)
		var e: PruefErgebnis = _angenommen(a.dienst.kommando_senden(k))
		a.lauf.bis(a.spielzeit.sekunden())
		assert_int(e.eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)
		assert_int(vorher - _kasse_von(a.systeme)).is_equal(erwartet[k.art] as int)
		# Die Anwendung scheitert nicht: E bleibt 0.
		assert_int(a.fehler.wert).is_equal(0)
	assert_int(a.log.groesse()).is_equal(4)
	assert_bool(_linie_vorhanden(a.systeme)).is_true()
	assert_bool(_region_erschlossen(a.systeme)).is_true()


# --- AC-33 ---

## Hauptverlauf von AC-33 mit dem Fork vor der Maßnahme (+0); liefert ihn samt den IDs.
class Fall33:
	extends RefCounted
	var a: Lauf
	var m: int = 0
	var fork: KernFork
	var fork_mit_m: KernFork
	var kasse_nach_stichtag: int = 0
	var kasse_nach_kaeufen: int = 0
	var log_index_region: int = 1


func _fall_33_bauen() -> Fall33:
	var f: Fall33 = Fall33.new()
	f.a = _aufbau(true, KASSE_33)
	f.fork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, f.a.verlauf)
	f.fork_mit_m = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, f.a.verlauf)
	f.a.lauf.bis(T_W + T_MASSNAHME)
	f.m = _angenommen(_senden(f.a, MassnahmeMitLieferung.ART_MASSNAHME, {}, true)).eingriff_id
	f.a.lauf.bis(T_W + STICHTAG_1)
	f.kasse_nach_stichtag = _kasse_von(f.a.systeme)
	f.a.lauf.bis(T_W + T_REGION_33)
	_angenommen(_senden(f.a, Szenario.ART_REGION_ERSCHLIESSEN, {Investitionen.NUTZ_REGION: REGION_2}, false))
	f.a.lauf.bis(T_W + T_LINIE_33)
	_angenommen(_senden(f.a, Szenario.ART_LINIE_KAUFEN, Investitionen.linie_nutzdaten(LINIE_HAEFEN, 0, Szenario.PREIS_LINIE), false))
	f.kasse_nach_kaeufen = _kasse_von(f.a.systeme)
	return f


func test_ac33_hauptverlauf_kasse_nach_stichtag_und_nach_beiden_kaeufen() -> void:
	var f: Fall33 = _fall_33_bauen()
	assert_int(f.m).is_not_equal(Kennungen.KEIN_EINGRIFF)
	assert_array(f.a.massnahme.erloese).is_equal([LIEFERUNG_ERLOES])
	assert_int(f.kasse_nach_stichtag).is_equal(8_050_000)
	assert_int(f.kasse_nach_stichtag).is_equal(KASSE_33 + LIEFERUNG_ERLOES - BETRIEB_ERSTER_STICHTAG)
	assert_int(f.kasse_nach_kaeufen).is_equal(50_000)
	assert_int(f.a.fehler.wert).is_equal(0)


func test_ac33_kontrollverlauf_ohne_massnahme_lehnt_region_ab_und_kauft_die_linie_trotzdem() -> void:
	var f: Fall33 = _fall_33_bauen()
	assert_int(f.a.log.groesse()).is_equal(3)
	var e_vorher: int = f.fork.fehler_wert()
	var kontrolle: Kontrollverlauf = _kontrolle(f.a, f.fork, f.m)

	assert_bool(kontrolle.rechnen(_halt(T_W + T_LINIE_33))).is_true()

	var systeme: Array[Fachsystem] = f.fork.systeme()
	var massnahme: MassnahmeMitLieferung = _massnahme_von(systeme)
	assert_object(massnahme).is_not_null()
	assert_int(massnahme.zustandswert).is_equal(0)
	assert_array(massnahme.erloese).is_empty()
	# Region 2 scheitert an der Kasse (5 950 000 < 6 000 000), E bleibt gleich.
	assert_array(kontrolle.abgelehnte_indizes()).is_equal([f.log_index_region])
	assert_int(f.fork.fehler_wert()).is_equal(e_vorher)
	assert_bool(_region_erschlossen(systeme)).is_false()
	# Die Linie läuft trotzdem, ohne erschlossene Region 2.
	assert_int(kontrolle.angenommen_anzahl()).is_equal(1)
	assert_bool(_linie_vorhanden(systeme)).is_true()
	assert_int(_kasse_von(systeme)).is_equal(KASSE_33 - BETRIEB_ERSTER_STICHTAG - Szenario.PREIS_LINIE)
	assert_int(_kasse_von(systeme)).is_equal(3_950_000)
	# Der Hauptverlauf bleibt unberührt.
	assert_int(_kasse_von(f.a.systeme)).is_equal(f.kasse_nach_kaeufen)
	assert_array(f.a.massnahme.erloese).is_equal([LIEFERUNG_ERLOES])


func test_ac33_gegenprobe_kontrollverlauf_mit_massnahme_liefert_und_nimmt_die_region_an() -> void:
	# Ohne die Linien-ID (nicht die Maßnahme) weggelassen: m bleibt, die Lieferung wirkt im Fork, die Region ist bezahlbar.
	var f: Fall33 = _fall_33_bauen()
	var kontrolle: Kontrollverlauf = _kontrolle(f.a, f.fork_mit_m, Kennungen.KEIN_EINGRIFF + 999)

	assert_bool(kontrolle.rechnen(_halt(T_W + T_LINIE_33))).is_true()

	var systeme: Array[Fachsystem] = f.fork_mit_m.systeme()
	var massnahme: MassnahmeMitLieferung = _massnahme_von(systeme)
	assert_array(massnahme.erloese).is_equal([LIEFERUNG_ERLOES])
	assert_array(kontrolle.abgelehnte_indizes()).is_empty()
	assert_bool(_region_erschlossen(systeme)).is_true()
	assert_int(_kasse_von(systeme)).is_equal(f.kasse_nach_kaeufen)
