## Prüfleiter-Gerüst, S7 Region und Reserve der KI (Story ki/006, AC-8, AC-9, AC-49 als Wahl und Aufrufprotokoll).
## Unit-Test ohne Kern und ohne Dateizugriff: Weltdaten im Speicher, Lagebild von Hand, Port und Sichten als Doubles.
## Die Kassenstände am Sekundenende prüft der Integrationstest `ki_s7_region_kern_test`.
extends GdUnitTestSuite

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const Doubles := preload("res://tests/support/ki/ki_lese_doubles.gd")
const AufrufProtokoll := preload("res://tests/support/ki/aufruf_protokoll.gd")

const KI: int = 2


## Port, der jede Prüfung annimmt (oder ablehnt) und mitzählt.
class PortDouble:
	extends KommandoPort
	var annehmen: bool = true
	var geprueft: Array[Kommando] = []

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		geprueft.append(kommando)
		var e: PruefErgebnis = PruefErgebnis.new()
		e.angenommen = annehmen
		return e

	func kommando_senden(kommando: Kommando) -> PruefErgebnis:
		return kommando_pruefen(kommando)


## Investitionen-Sicht, die `kauf_vorpruefen` nach Vorgabe beantwortet.
class VorpruefSicht:
	extends InvestitionenLesesicht
	var antwort: StringName = InvestitionenLesesicht.GRUND_OK

	func kauf_vorpruefen(_b: int, _k: Kommando) -> StringName:
		return antwort


func _welt(ohne_paare: Array[String] = []) -> WeltLeser:
	var haefen: Array = []
	for h: int in range(1, KiWeltKlasse.HAEFEN + 1):
		haefen.append({"id": str(h), "region_id": str(KiWeltKlasse.region_von(h)), "name_key": "hafen.h%d" % h})
	var regionen: Array = []
	for r: int in range(1, KiWeltKlasse.REGIONEN + 1):
		regionen.append({"id": str(r), "name_key": "region.r%d" % r})
	var distanzen: Array = []
	for a: int in range(1, KiWeltKlasse.HAEFEN + 1):
		for b: int in range(a + 1, KiWeltKlasse.HAEFEN + 1):
			if ohne_paare.has("%d-%d" % [a, b]):
				continue
			distanzen.append({"hafen_a": str(a), "hafen_b": str(b), "distanz": str(KiWeltKlasse.distanz(a, b))})
	var klassen: Array = [
		{"id": "1", "betriebskosten_tag": str(KiWeltKlasse.BETRIEBSKOSTEN_K), "name_key": "klasse.k"},
		{"id": "2", "betriebskosten_tag": str(KiWeltKlasse.BETRIEBSKOSTEN_H), "name_key": "klasse.h"},
	]
	return WeltLeser.aus_abschnitt({"haefen": haefen, "regionen": regionen, "distanzen": distanzen,
			"schiffsklassen": klassen})


func _regeldaten() -> KiRegeldaten:
	var regionen: Dictionary = {}
	for h: int in range(1, KiWeltKlasse.HAEFEN + 1):
		regionen[h] = KiWeltKlasse.region_von(h)
	var a: Dictionary = {"ki_takt_s": "3600", "ki_reserve_tage": "2", "ki_hochsee_sm": "400",
		"ki_schwelle_teu": "120", "ki_last_pm": "1500", "ki_ruhe_s": "86400", "ki_heimathafen_ersatz": "1",
		"ki_heimathaefen": [{"besitzer": "2", "hafen": "5"}]}
	var p: KiRegeldaten.Pruefung = KiRegeldaten.aus_abschnitt(a, KiWeltKlasse.DECKEL_TEU, KiWeltKlasse.KAPAZITAET_H,
			KiWeltKlasse.STAU_DAUER_S, regionen)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


# Lagebild nach dem Start: Region 3, Startlinie [5, 6], ein Küstenfrachter, `kasse` 10 000 000, Preis der 2. Region 6 000 000.
func _lage(erschlossen: Array[int] = [3], kasse: int = 10_000_000, preis: int = 6_000_000, spieler_region: int = 1) -> KiLage:
	var l: KiLage = KiLage.new()
	l.besitzer = KI
	l.hat_konto = true
	l.kasse = kasse
	l.regionen = erschlossen
	l.preis_naechste_region = preis
	l.heimatregion_spieler = spieler_region
	var linie: KiLage.LinieLage = KiLage.LinieLage.new()
	linie.quelle = 20_971_520
	linie.haefen = [5, 6] as Array[int]
	l.linien = [linie] as Array[KiLage.LinieLage]
	var s: KiLage.SchiffLage = KiLage.SchiffLage.new()
	s.klasse = &"1"
	s.hafen = 5
	l.schiffe = [s] as Array[KiLage.SchiffLage]
	return l


func _register(antwort: StringName = InvestitionenLesesicht.GRUND_OK) -> Doubles.Register:
	var r: Doubles.Register = Doubles.Register.new()
	var sicht: VorpruefSicht = VorpruefSicht.new()
	sicht.antwort = antwort
	r.sichten = {&"investitionen": sicht}
	return r


func _leiter(port: PortDouble, register: Doubles.Register, protokoll: AufrufProtokoll = null) -> KiPruefleiter:
	var leiter: KiPruefleiter = KiPruefleiter.new(_welt(), _regeldaten(), register, port)
	if protokoll != null:
		leiter.beobachter = func(name: StringName, argumente: Array) -> void: protokoll.eintragen(name, argumente)
	return leiter


# Formel „Reserve“: Beispiel des GDD (1 K: 2 · 800 000) und gemischte Flotte.
func test_reserve_formel_beispiel_und_gemischte_flotte() -> void:
	assert_int(KiFormeln.ki_reserve(2, {1: 1}, {1: 800_000})).is_equal(1_600_000)
	assert_int(KiFormeln.ki_reserve(2, {1: 3, 2: 1}, {1: 800_000, 2: 2_600_000})).is_equal(10_000_000)
	assert_int(KiFormeln.ki_reserve(0, {1: 5}, {1: 800_000})).is_equal(0)
	assert_int(KiFormeln.ki_reserve(2, {}, {})).is_equal(0)


func test_reserve_aus_lagebild_mit_weltdaten() -> void:
	var leiter: KiPruefleiter = _leiter(PortDouble.new(), _register())
	assert_int(leiter.reserve(_lage())).is_equal(1_600_000)


# AC-8: erster Zug gibt region_erschliessen(4); genau 1 kauf_vorpruefen und 1 kommando_pruefen; Eingriffs-ID 0.
func test_ac8_erster_zug_gibt_region_4_mit_einem_aufrufpaar() -> void:
	var port: PortDouble = PortDouble.new()
	var protokoll: AufrufProtokoll = AufrufProtokoll.new()
	protokoll.zug_beginnen(3600)
	var k: Kommando = _leiter(port, _register(), protokoll).laufen(_lage(), 3600)
	assert_object(k).is_not_null()
	assert_str(String(k.art)).is_equal("region_erschliessen")
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_REGION] as int).is_equal(4)
	assert_int(k.besitzer).is_equal(KI)
	assert_int(k.eingriff_id).is_equal(0)
	assert_int(protokoll.anzahl(AufrufProtokoll.KAUF_VORPRUEFEN)).is_equal(1)
	assert_int(protokoll.anzahl(AufrufProtokoll.KOMMANDO_PRUEFEN)).is_equal(1)
	assert_int(port.geprueft.size()).is_equal(1)


# AC-8: Region 1 (150 sm) ist Heimatregion von Besitzer 1 und kommt zuletzt; 5 verliert den Gleichstand bei 220 sm.
func test_ac8_heimatregion_zuletzt_und_gleichstand_kleinere_kennung() -> void:
	var leiter: KiPruefleiter = _leiter(PortDouble.new(), _register())
	assert_int(leiter.s7_region(_lage())).is_equal(4)


# AC-9: die Reihenfolge bei wachsender Erschließung: 4, 5, 2, 6, 1.
func test_ac9_reihenfolge_4_5_2_6_1() -> void:
	var leiter: KiPruefleiter = _leiter(PortDouble.new(), _register())
	var erschlossen: Array[int] = [3]
	var folge: Array[int] = []
	for i: int in 5:
		var r: int = leiter.s7_region(_lage(erschlossen))
		folge.append(r)
		erschlossen.append(r)
	assert_array(folge).is_equal([4, 5, 2, 6, 1])
	assert_int(leiter.s7_region(_lage(erschlossen))).is_equal(0)


# AC-9: sind alle Regionen erschlossen (Preis „keine“), gibt der Zug kein Kommando.
func test_ac9_alle_erschlossen_ruhe() -> void:
	var port: PortDouble = PortDouble.new()
	var alle: Array[int] = [1, 2, 3, 4, 5, 6]
	assert_object(_leiter(port, _register()).laufen(_lage(alle, 200_000_000, InvestitionenLesesicht.KEIN_PREIS), 1)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)


# AC-49: ohne Heimatregion von Besitzer 1 gewinnt Region 1 (150 sm).
func test_ac49_leere_heimatregion_waehlt_region_1() -> void:
	var leiter: KiPruefleiter = _leiter(PortDouble.new(), _register())
	assert_int(leiter.s7_region(_lage([3], 10_000_000, 6_000_000, 0))).is_equal(1)


# Bedingung kasse >= preis + reserve: 7 599 999 reicht nicht (kein Aufruf, Mangel gemerkt), 7 600 000 reicht.
func test_s7_bedingung_kasse_plus_reserve_grenze() -> void:
	var port: PortDouble = PortDouble.new()
	var protokoll: AufrufProtokoll = AufrufProtokoll.new()
	var leiter: KiPruefleiter = _leiter(port, _register(), protokoll)
	assert_object(leiter.laufen(_lage([3], 7_599_999), 1)).is_null()
	assert_int(protokoll.anzahl(AufrufProtokoll.KAUF_VORPRUEFEN)).is_equal(0)
	assert_object(leiter.erster_kassenmangel).is_not_null()
	assert_int(leiter.erster_kassenmangel.nutzdaten[KiPruefleiter.NUTZ_REGION] as int).is_equal(4)
	assert_object(leiter.laufen(_lage([3], 7_600_000), 1)).is_not_null()
	assert_object(leiter.erster_kassenmangel).is_null()


# Eine Ablehnung der Vorprüfung oder der Prüfung ergibt Ruhe, ohne Fehler.
func test_ablehnung_von_vorpruefung_oder_pruefung_ist_ruhe() -> void:
	var port: PortDouble = PortDouble.new()
	assert_object(_leiter(port, _register(InvestitionenLesesicht.GRUND_HAFEN_NICHT_ERSCHLOSSEN)).laufen(_lage(), 1)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
	port.annehmen = false
	assert_object(_leiter(port, _register()).laufen(_lage(), 1)).is_null()
	assert_int(port.geprueft.size()).is_equal(1)


# Hub ohne Linien oder bei Gleichstand: Heimathafen; sonst der Hafen mit den meisten Linien.
func test_hub_heimathafen_und_meiste_linien() -> void:
	var leiter: KiPruefleiter = _leiter(PortDouble.new(), _register())
	assert_int(leiter.hub(_lage())).is_equal(5)
	var l: KiLage = _lage()
	l.linien.clear()
	assert_int(leiter.hub(l)).is_equal(5)
	var zweite: KiLage.LinieLage = KiLage.LinieLage.new()
	zweite.haefen = [6, 7] as Array[int]
	l = _lage()
	l.linien.append(zweite)
	assert_int(leiter.hub(l)).is_equal(6)


# Liegt der Heimathafen in der Heimatregion des Spielers, gilt der Ersatzhafen als Heimathafen.
func test_hub_ersatzhafen_wenn_heimat_in_spielerregion() -> void:
	var leiter: KiPruefleiter = _leiter(PortDouble.new(), _register())
	var l: KiLage = _lage([3], 10_000_000, 6_000_000, 3)
	l.linien.clear()
	assert_int(leiter.hub(l)).is_equal(1)


# Ohne Investitionen-Sicht im Register gibt es keine Vorprüfung: Ruhe, keine Prüfung am Port (nie fail-open).
func test_ohne_investitionen_sicht_ist_ruhe() -> void:
	var port: PortDouble = PortDouble.new()
	assert_object(_leiter(port, Doubles.Register.new()).laufen(_lage(), 1)).is_null()
	assert_object(_leiter(port, null).laufen(_lage(), 1)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)


# Fehlt das Hafenpaar zum Hub, zählt der Hafen nicht (nie Abstand 0): Region 4 hat nur 5-7 und 5-8; fehlen beide, gewinnt 5.
func test_fehlendes_hafenpaar_wird_uebersprungen() -> void:
	var leiter: KiPruefleiter = KiPruefleiter.new(_welt(["5-7", "5-8"] as Array[String]), _regeldaten(), _register(), PortDouble.new())
	assert_int(leiter.s7_region(_lage())).is_equal(5)


# Nicht lesbare Schiffsklasse: Ruhe, Meldung `ki_schiffsklasse_ungueltig`, kein Aufruf am Port.
func test_unlesbare_schiffsklasse_meldet_fehler_und_bleibt_in_ruhe() -> void:
	for name: StringName in [&"kuestenfrachter", &"", &"99"]:
		var port: PortDouble = PortDouble.new()
		var meldungen: Array = []
		var leiter: KiPruefleiter = _leiter(port, _register())
		leiter.fehler = func(art: StringName, schluessel: int) -> void: meldungen.append([art, schluessel])
		var l: KiLage = _lage()
		l.schiffe[0].klasse = name
		l.schiffe[0].quelle = 77
		assert_object(leiter.laufen(l, 1)).is_null()
		assert_array(meldungen).is_equal([[KiPruefleiter.FEHLER_KLASSE, 77]])
		assert_int(port.geprueft.size()).is_equal(0)


# Ein Hafen, der in einer Linie doppelt steht, zählt für den Hub nur einmal.
func test_doppelter_hafen_einer_linie_zaehlt_einmal() -> void:
	var leiter: KiPruefleiter = _leiter(PortDouble.new(), _register())
	var l: KiLage = _lage()
	l.linien[0].haefen = [7, 7] as Array[int]
	var zweite: KiLage.LinieLage = KiLage.LinieLage.new()
	zweite.haefen = [6] as Array[int]
	l.linien.append(zweite)
	# 7 einmal, 6 einmal: Gleichstand, nicht der Heimathafen 5 (0 Linien) und nicht 7 mit 2: kleinere Kennung 6.
	assert_int(leiter.hub(l)).is_equal(6)
