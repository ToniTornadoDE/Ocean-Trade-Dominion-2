## S1 Zuteilen und S4 Schiff der KI-Prüfleiter (Story ki/007, AC-14, AC-16, AC-21 im Spiel als Wahl und Kassengrenze).
## Unit-Test ohne Kern und ohne Dateizugriff: Weltdaten im Speicher, Lagebild von Hand, Port und Sichten als Doubles.
## Die `quelle` des ersten Kaufs (AC-40) prüft der Integrationstest `ki_s1_s4_kern_test`.
extends GdUnitTestSuite

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const Doubles := preload("res://tests/support/ki/ki_lese_doubles.gd")
const AufrufProtokoll := preload("res://tests/support/ki/aufruf_protokoll.gd")

const KI: int = 2
const LINIE_A: int = 20_971_520
const LINIE_B: int = 20_971_523
const KUESTE: int = 1
const HOCHSEE: int = 2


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


func _welt() -> WeltLeser:
	var haefen: Array = []
	for h: int in range(1, KiWeltKlasse.HAEFEN + 1):
		haefen.append({"id": str(h), "region_id": str(KiWeltKlasse.region_von(h)), "name_key": "hafen.h%d" % h})
	var regionen: Array = []
	for r: int in range(1, KiWeltKlasse.REGIONEN + 1):
		regionen.append({"id": str(r), "name_key": "region.r%d" % r})
	var distanzen: Array = []
	for a: int in range(1, KiWeltKlasse.HAEFEN + 1):
		for b: int in range(a + 1, KiWeltKlasse.HAEFEN + 1):
			distanzen.append({"hafen_a": str(a), "hafen_b": str(b), "distanz": str(KiWeltKlasse.distanz(a, b))})
	var klassen: Array = [
		{"id": "1", "betriebskosten_tag": str(KiWeltKlasse.BETRIEBSKOSTEN_K), "name_key": "klasse.k"},
		{"id": "2", "betriebskosten_tag": str(KiWeltKlasse.BETRIEBSKOSTEN_H), "name_key": "klasse.h"},
	]
	return WeltLeser.aus_abschnitt({"haefen": haefen, "regionen": regionen, "distanzen": distanzen,
			"schiffsklassen": klassen})


func _regeldaten(hochsee_sm: int = 400) -> KiRegeldaten:
	var regionen: Dictionary = {}
	for h: int in range(1, KiWeltKlasse.HAEFEN + 1):
		regionen[h] = KiWeltKlasse.region_von(h)
	var a: Dictionary = {"ki_takt_s": "3600", "ki_reserve_tage": "2", "ki_hochsee_sm": str(hochsee_sm),
		"ki_schwelle_teu": "120", "ki_last_pm": "1500", "ki_ruhe_s": "86400", "ki_heimathafen_ersatz": "1",
		"ki_heimathaefen": [{"besitzer": "2", "hafen": "5"}]}
	var p: KiRegeldaten.Pruefung = KiRegeldaten.aus_abschnitt(a, KiWeltKlasse.DECKEL_TEU, KiWeltKlasse.KAPAZITAET_H,
			KiWeltKlasse.STAU_DAUER_S, regionen)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _linie(quelle: int, haefen: Array[int], bedarf: int, zugeteilt: int) -> KiLage.LinieLage:
	var l: KiLage.LinieLage = KiLage.LinieLage.new()
	l.quelle = quelle
	l.haefen = haefen
	l.schiffe_bedarf = bedarf
	l.schiffe_zugeteilt = zugeteilt
	return l


func _schiff(quelle: int, linie: int, klasse: StringName = &"1") -> KiLage.SchiffLage:
	var s: KiLage.SchiffLage = KiLage.SchiffLage.new()
	s.quelle = quelle
	s.klasse = klasse
	s.linie = linie
	s.hafen = 5
	return s


# Lagebild ohne Linien und Schiffe; `kasse` 100 Mio., Regionspreis „keine“, damit S7 nie eingreift.
func _lage(kasse: int = 100_000_000) -> KiLage:
	var l: KiLage = KiLage.new()
	l.besitzer = KI
	l.hat_konto = true
	l.kasse = kasse
	l.regionen = [1, 2, 3, 4, 5, 6] as Array[int]
	l.preis_naechste_region = InvestitionenLesesicht.KEIN_PREIS
	l.preis_schiff = {KUESTE: KiWeltKlasse.KAUFPREIS_K, HOCHSEE: KiWeltKlasse.KAUFPREIS_H}
	return l


# `frei` unzugeteilte Schiffe, `zugeteilt` Schiffe auf Linie A.
func _lage_mit(linien: Array[KiLage.LinieLage], zugeteilt: int, frei: int, kasse: int = 100_000_000) -> KiLage:
	var l: KiLage = _lage(kasse)
	l.linien = linien
	var q: int = 20_971_600
	for i: int in zugeteilt:
		l.schiffe.append(_schiff(q, LINIE_A))
		q += 1
	for i: int in frei:
		l.schiffe.append(_schiff(q, KiLage.KEINE_LINIE))
		q += 1
	return l


func _register(antwort: StringName = InvestitionenLesesicht.GRUND_OK) -> Doubles.Register:
	var r: Doubles.Register = Doubles.Register.new()
	var sicht: VorpruefSicht = VorpruefSicht.new()
	sicht.antwort = antwort
	r.sichten = {&"investitionen": sicht}
	return r


func _leiter(port: PortDouble, protokoll: AufrufProtokoll = null, hochsee_sm: int = 400) -> KiPruefleiter:
	var leiter: KiPruefleiter = KiPruefleiter.new(_welt(), _regeldaten(hochsee_sm), _register(), port)
	if protokoll != null:
		leiter.beobachter = func(name: StringName, argumente: Array) -> void: protokoll.eintragen(name, argumente)
	return leiter


func _nur(linie: KiLage.LinieLage) -> Array[KiLage.LinieLage]:
	return [linie] as Array[KiLage.LinieLage]


# Prüft ein S1-Kommando: Art, Linie, Soll, Besitzer, Eingriffs-ID 0.
func _pruefe_s1(k: Kommando, linie: int, soll: int) -> void:
	assert_object(k).is_not_null()
	assert_str(String(k.art)).is_equal("schiffszahl_setzen")
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_LINIE] as int).is_equal(linie)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_SOLL] as int).is_equal(soll)
	assert_int(k.besitzer).is_equal(KI)
	assert_int(k.eingriff_id).is_equal(0)


# AC-16: Bedarf 2, zugeteilt 1, frei 3: Fehlbestand 1, Soll 2.
func test_ac16_bedarf_2_zugeteilt_1_frei_3() -> void:
	var port: PortDouble = PortDouble.new()
	var protokoll: AufrufProtokoll = AufrufProtokoll.new()
	var l: KiLage = _lage_mit(_nur(_linie(LINIE_A, [5, 6] as Array[int], 2, 1)), 1, 3)
	var k: Kommando = _leiter(port, protokoll).laufen(l, 3600)
	_pruefe_s1(k, LINIE_A, 2)
	# S1 ist kein Kauf: keine Vorprüfung, genau eine Prüfung.
	assert_int(protokoll.anzahl(AufrufProtokoll.KAUF_VORPRUEFEN)).is_equal(0)
	assert_int(protokoll.anzahl(AufrufProtokoll.KOMMANDO_PRUEFEN)).is_equal(1)


# AC-16: Bedarf 5, zugeteilt 1, frei 2: Fehlbestand 4, Soll 3.
func test_ac16_bedarf_5_zugeteilt_1_frei_2() -> void:
	var l: KiLage = _lage_mit(_nur(_linie(LINIE_A, [5, 6] as Array[int], 5, 1)), 1, 2)
	_pruefe_s1(_leiter(PortDouble.new()).laufen(l, 3600), LINIE_A, 3)


# AC-16: Bedarf 1, zugeteilt 3, frei 2: kein Fehlbestand, S1 greift nicht, das Soll sinkt nie; S4 braucht Fehlbestand.
func test_ac16_ohne_fehlbestand_greift_s1_nicht() -> void:
	var port: PortDouble = PortDouble.new()
	var l: KiLage = _lage_mit(_nur(_linie(LINIE_A, [5, 6] as Array[int], 1, 3)), 3, 2)
	assert_object(_leiter(port).laufen(l, 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)


# AC-16: zwei Linien mit Fehlbestand 2 und ein freies Schiff: die kleinere `quelle` bekommt zugeteilt + 1.
func test_ac16_gleicher_fehlbestand_kleinere_quelle() -> void:
	var a: KiLage.LinieLage = _linie(LINIE_A, [5, 6] as Array[int], 3, 1)
	var b: KiLage.LinieLage = _linie(LINIE_B, [5, 7] as Array[int], 3, 1)
	var l: KiLage = _lage_mit([b, a] as Array[KiLage.LinieLage], 1, 1)
	_pruefe_s1(_leiter(PortDouble.new()).laufen(l, 3600), LINIE_A, 2)


# S1 wählt den größten Fehlbestand vor der kleineren `quelle`.
func test_s1_groesster_fehlbestand_vor_quelle() -> void:
	var a: KiLage.LinieLage = _linie(LINIE_A, [5, 6] as Array[int], 2, 1)
	var b: KiLage.LinieLage = _linie(LINIE_B, [5, 7] as Array[int], 4, 1)
	var l: KiLage = _lage_mit([a, b] as Array[KiLage.LinieLage], 1, 2)
	_pruefe_s1(_leiter(PortDouble.new()).laufen(l, 3600), LINIE_B, 3)


# Ein ausscheidendes Schiff ohne Linie ist nicht frei.
func test_ausscheidendes_schiff_ist_nicht_frei() -> void:
	var port: PortDouble = PortDouble.new()
	var l: KiLage = _lage_mit(_nur(_linie(LINIE_A, [5, 6] as Array[int], 2, 1)), 1, 1)
	l.schiffe[1].ausscheidend = true
	var k: Kommando = _leiter(port).laufen(l, 3600)
	# Kein freies Schiff: S4 kauft statt S1 zuzuteilen.
	assert_str(String(k.art)).is_equal("schiff_kaufen")


# S1 abgelehnt: die Leiter geht weiter (S4 greift nicht, weil ein Schiff frei ist): Ruhe.
func test_s1_abgelehnt_ist_ruhe() -> void:
	var port: PortDouble = PortDouble.new()
	port.annehmen = false
	var l: KiLage = _lage_mit(_nur(_linie(LINIE_A, [5, 6] as Array[int], 2, 1)), 1, 1)
	assert_object(_leiter(port).laufen(l, 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(1)


# AC-14 im Spiel: [5, 8] (399 sm) kauft K, [5, 10] (400 sm) kauft H; Hafen ist der erste der Linie.
func test_ac14_s4_klasse_aus_linienlaenge() -> void:
	for fall: Array in [[8, KUESTE], [10, HOCHSEE]]:
		var port: PortDouble = PortDouble.new()
		var protokoll: AufrufProtokoll = AufrufProtokoll.new()
		var l: KiLage = _lage_mit(_nur(_linie(LINIE_A, [5, fall[0] as int] as Array[int], 2, 1)), 1, 0)
		var k: Kommando = _leiter(port, protokoll).laufen(l, 3600)
		assert_object(k).is_not_null()
		assert_str(String(k.art)).is_equal("schiff_kaufen")
		assert_dict(k.nutzdaten).is_equal(InvestitionenKauf.schiff_nutzdaten(5, fall[1] as int))
		assert_int(k.besitzer).is_equal(KI)
		assert_int(k.eingriff_id).is_equal(0)
		assert_int(protokoll.anzahl(AufrufProtokoll.KAUF_VORPRUEFEN)).is_equal(1)
		assert_int(protokoll.anzahl(AufrufProtokoll.KOMMANDO_PRUEFEN)).is_equal(1)


# AC-14: `ki_hochsee_sm` 1001 heißt „nie“, 100 macht schon 100 sm zum Hochseefrachter.
func test_ac14_s4_hochsee_sm_randwerte() -> void:
	var l: KiLage = _lage_mit(_nur(_linie(LINIE_A, [5, 12] as Array[int], 2, 1)), 1, 0)
	var k: Kommando = _leiter(PortDouble.new(), null, 1001).laufen(l, 3600)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_KLASSE] as int).is_equal(KUESTE)
	l = _lage_mit(_nur(_linie(LINIE_A, [5, 6] as Array[int], 2, 1)), 1, 0)
	k = _leiter(PortDouble.new(), null, 100).laufen(l, 3600)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_KLASSE] as int).is_equal(HOCHSEE)


# AC-21 im Spiel: Flotte 1 K, Kaufpreis 7 200 000 + Reserve 1 600 000: 8 800 000 greift, 8 799 999 nicht.
func test_ac21_s4_kassengrenze_ohne_das_neue_schiff() -> void:
	var port: PortDouble = PortDouble.new()
	var protokoll: AufrufProtokoll = AufrufProtokoll.new()
	var leiter: KiPruefleiter = _leiter(port, protokoll)
	var linie: KiLage.LinieLage = _linie(LINIE_A, [5, 6] as Array[int], 2, 1)
	assert_object(leiter.laufen(_lage_mit(_nur(linie), 1, 0, 8_799_999), 3600)).is_null()
	assert_int(protokoll.anzahl(AufrufProtokoll.KAUF_VORPRUEFEN)).is_equal(0)
	assert_object(leiter.erster_kassenmangel).is_not_null()
	assert_str(String(leiter.erster_kassenmangel.art)).is_equal("schiff_kaufen")
	assert_object(leiter.laufen(_lage_mit(_nur(linie), 1, 0, 8_800_000), 3600)).is_not_null()
	assert_object(leiter.erster_kassenmangel).is_null()


# AC-21 für H: [5, 10] (400 sm) braucht 24 000 000 + 1 600 000: 25 600 000 greift, 25 599 999 nicht.
func test_ac21_s4_kassengrenze_hochseefrachter() -> void:
	var leiter: KiPruefleiter = _leiter(PortDouble.new())
	var linie: KiLage.LinieLage = _linie(LINIE_A, [5, 10] as Array[int], 2, 1)
	assert_object(leiter.laufen(_lage_mit(_nur(linie), 1, 0, 25_599_999), 3600)).is_null()
	assert_object(leiter.erster_kassenmangel).is_not_null()
	var k: Kommando = leiter.laufen(_lage_mit(_nur(linie), 1, 0, 25_600_000), 3600)
	assert_object(k).is_not_null()
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_KLASSE] as int).is_equal(HOCHSEE)
	assert_object(leiter.erster_kassenmangel).is_null()


# Ein fehlendes Konto ist kein Kassenmangel: kein Kauf und nichts für S8 vorgemerkt (S4 und S7).
func test_ohne_konto_kein_kassenmangel() -> void:
	var leiter: KiPruefleiter = _leiter(PortDouble.new())
	var l: KiLage = _lage_mit(_nur(_linie(LINIE_A, [5, 6] as Array[int], 2, 1)), 1, 0)
	l.hat_konto = false
	assert_object(leiter.laufen(l, 3600)).is_null()
	assert_object(leiter.erster_kassenmangel).is_null()
	l = _lage()
	l.regionen = [3] as Array[int]
	l.preis_naechste_region = 6_000_000
	l.hat_konto = false
	assert_object(leiter.laufen(l, 3600)).is_null()
	assert_object(leiter.erster_kassenmangel).is_null()


# S1 abgelehnt bei freiem Schiff: S4 kauft nicht (ein Schiff ist frei), genau eine Prüfung, Ruhe.
func test_s4_mit_freiem_schiff_kauft_nicht_auch_nach_abgelehntem_s1() -> void:
	var port: PortDouble = PortDouble.new()
	port.annehmen = false
	var l: KiLage = _lage_mit(_nur(_linie(LINIE_A, [5, 6] as Array[int], 2, 1)), 1, 1)
	assert_object(_leiter(port).laufen(l, 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(1)
	assert_str(String(port.geprueft[0].art)).is_equal("schiffszahl_setzen")


# S4 greift nicht, wenn kein Fehlbestand besteht.
func test_s4_ohne_fehlbestand_kauft_nicht() -> void:
	var port: PortDouble = PortDouble.new()
	var ohne: KiLage = _lage_mit(_nur(_linie(LINIE_A, [5, 6] as Array[int], 1, 1)), 1, 0)
	assert_object(_leiter(port).laufen(ohne, 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)


# S4 wählt die Linie mit dem größten Fehlbestand, bei Gleichstand die kleinere `quelle`; Hafen ist ihr erster.
func test_s4_waehlt_linie_und_ersten_hafen() -> void:
	var a: KiLage.LinieLage = _linie(LINIE_A, [5, 6] as Array[int], 2, 1)
	var b: KiLage.LinieLage = _linie(LINIE_B, [7, 5] as Array[int], 4, 1)
	var k: Kommando = _leiter(PortDouble.new()).laufen(_lage_mit([a, b] as Array[KiLage.LinieLage], 1, 0), 3600)
	assert_dict(k.nutzdaten).is_equal(InvestitionenKauf.schiff_nutzdaten(7, KUESTE))
	b.schiffe_bedarf = 2
	k = _leiter(PortDouble.new()).laufen(_lage_mit([b, a] as Array[KiLage.LinieLage], 1, 0), 3600)
	assert_dict(k.nutzdaten).is_equal(InvestitionenKauf.schiff_nutzdaten(5, KUESTE))


# Ablehnung der Vorprüfung oder der Prüfung ergibt Ruhe; ohne Konto kein Kauf.
func test_s4_ablehnung_und_ohne_konto_ist_ruhe() -> void:
	var port: PortDouble = PortDouble.new()
	var linie: KiLage.LinieLage = _linie(LINIE_A, [5, 6] as Array[int], 2, 1)
	var leiter: KiPruefleiter = KiPruefleiter.new(_welt(), _regeldaten(),
			_register(InvestitionenLesesicht.GRUND_HAFEN_NICHT_ERSCHLOSSEN), port)
	assert_object(leiter.laufen(_lage_mit(_nur(linie), 1, 0), 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
	var l: KiLage = _lage_mit(_nur(linie), 1, 0)
	l.hat_konto = false
	assert_object(_leiter(port).laufen(l, 3600)).is_null()


# Ohne Preis der Klasse im Lagebild oder ohne Distanz der Linie kauft S4 nicht.
func test_s4_ohne_preis_oder_distanz_ist_ruhe() -> void:
	var port: PortDouble = PortDouble.new()
	var l: KiLage = _lage_mit(_nur(_linie(LINIE_A, [5, 6] as Array[int], 2, 1)), 1, 0)
	l.preis_schiff = {}
	assert_object(_leiter(port).laufen(l, 3600)).is_null()
	l = _lage_mit(_nur(_linie(LINIE_A, [5] as Array[int], 2, 1)), 1, 0)
	assert_object(_leiter(port).laufen(l, 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
