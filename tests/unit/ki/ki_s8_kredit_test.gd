## S8 Kreditlücke der KI-Prüfleiter (Story ki/009, AC-10, AC-12 d und e, AC-22; Formel „Kreditlücke“, Regel 5 S8 und
## Regel 6 „kein Rückfall“). Unit-Test ohne Kern und ohne Dateizugriff: Weltdaten im Speicher, Lagebild von Hand, Port und
## Sichten als Doubles. Die Läufe im echten Kern (AC-22 Wirkung, AC-23) prüft `ki_s8_kredit_kern_test`.
extends GdUnitTestSuite

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const Doubles := preload("res://tests/support/ki/ki_lese_doubles.gd")
const AufrufProtokoll := preload("res://tests/support/ki/aufruf_protokoll.gd")

const KI: int = 2
const LINIE_A: int = 20_971_520
const KUESTE: int = 1
const HOCHSEE: int = 2
const LINIE_PREIS: int = 2_000_000
const REGION_PREIS: int = 10_800_000
## Kreditrahmen einer Flotte mit 1 K (7 200 000 · 500 / 1000).
const RAHMEN_1K: int = 3_600_000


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


func _leiter(port: PortDouble, protokoll: AufrufProtokoll = null) -> KiPruefleiter:
	var r: Doubles.Register = Doubles.Register.new()
	r.sichten = {&"investitionen": VorpruefSicht.new()}
	var leiter: KiPruefleiter = KiPruefleiter.new(_welt(), _regeldaten(), r, port)
	leiter.linienregeln_setzen(12, 0)
	if protokoll != null:
		leiter.beobachter = func(name: StringName, argumente: Array) -> void: protokoll.eintragen(name, argumente)
	return leiter


# Lagebild nach AC-8: Linie [5, 6] mit einem zugeteilten K, Regionen 3 bis 5, Rahmen 3 600 000, Schuld 0.
# `preis_naechste_region` ist „keine“, damit S7 nur gewollt eingreift.
func _lage(kasse: int, regionen: Array[int] = [3, 4, 5] as Array[int]) -> KiLage:
	var l: KiLage = KiLage.new()
	l.besitzer = KI
	l.hat_konto = true
	l.kasse = kasse
	l.kreditrahmen = RAHMEN_1K
	l.schuld = 0
	l.regionen = regionen
	l.heimatregion_spieler = 1
	l.preis_naechste_region = InvestitionenLesesicht.KEIN_PREIS
	l.preis_linie = LINIE_PREIS
	l.preis_schiff = {KUESTE: KiWeltKlasse.KAUFPREIS_K, HOCHSEE: KiWeltKlasse.KAUFPREIS_H}
	var linie: KiLage.LinieLage = KiLage.LinieLage.new()
	linie.quelle = LINIE_A
	linie.haefen = [5, 6] as Array[int]
	linie.schiffe_bedarf = 1
	linie.schiffe_zugeteilt = 1
	l.linien.append(linie)
	var s: KiLage.SchiffLage = KiLage.SchiffLage.new()
	s.quelle = 20_971_600
	s.klasse = &"1"
	s.linie = LINIE_A
	l.schiffe.append(s)
	return l


func _ladung(l: KiLage, a: int, b: int, teu: int) -> void:
	var je_ziel: Dictionary = l.welt_ladung.get(a, {})
	je_ziel[b] = teu
	l.welt_ladung[a] = je_ziel


# Prüft ein `kredit_aufnehmen(betrag)` im Nutzdaten-Vertrag der Wirtschaft.
func _pruefe_kredit(k: Kommando, betrag: int) -> void:
	assert_object(k).is_not_null()
	assert_str(String(k.art)).is_equal("kredit_aufnehmen")
	assert_dict(k.nutzdaten).is_equal({KiPruefleiter.NUTZ_BETRAG: betrag})
	assert_int(k.besitzer).is_equal(KI)
	assert_int(k.eingriff_id).is_equal(0)


# --- Formeln ---

func test_formel_kredit_luecke_und_frei_rahmen() -> void:
	assert_int(KiFormeln.kredit_luecke(10_800_000, 7_300_000)).is_equal(3_500_000)
	assert_int(KiFormeln.frei_rahmen(3_600_000, 0)).is_equal(3_600_000)
	assert_int(KiFormeln.frei_rahmen(3_600_000, 3_500_000)).is_equal(100_000)
	assert_int(KiFormeln.frei_rahmen(3_600_000, 4_000_000)).is_equal(0)


func test_formel_kredit_greift_grenzen() -> void:
	assert_bool(KiFormeln.kredit_greift(0, 1, 1)).is_true()
	assert_bool(KiFormeln.kredit_greift(0, 2, 1)).is_false()
	assert_bool(KiFormeln.kredit_greift(0, 0, 5)).is_false()
	assert_bool(KiFormeln.kredit_greift(-1, 1, 5)).is_false()


func test_nutzdaten_gleich_wirtschaft() -> void:
	assert_str(String(KiPruefleiter.ART_KREDIT_AUFNEHMEN)).is_equal(String(Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN))
	assert_str(KiPruefleiter.NUTZ_BETRAG).is_equal(Wirtschaft.NUTZ_BETRAG)


# --- AC-22 (Entscheidung im Unit-Test; Wirkung im Kern-Test) ---

func test_ac22_kasse_7_300_000_kredit_3_500_000() -> void:
	var l: KiLage = _lage(7_300_000)
	_ladung(l, 7, 5, 120)
	var port: PortDouble = PortDouble.new()
	_pruefe_kredit(_leiter(port).laufen(l, 7200), 3_500_000)
	assert_int(port.geprueft.size()).is_equal(1)


func test_ac22_kasse_7_200_000_kredit_3_600_000() -> void:
	var l: KiLage = _lage(7_200_000)
	_ladung(l, 7, 5, 120)
	_pruefe_kredit(_leiter(PortDouble.new()).laufen(l, 7200), 3_600_000)


func test_ac22_kasse_7_199_999_ruhe() -> void:
	var l: KiLage = _lage(7_199_999)
	_ladung(l, 7, 5, 120)
	var port: PortDouble = PortDouble.new()
	assert_object(_leiter(port).laufen(l, 7200)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)


func test_ac22_kasse_4_000_000_ruhe() -> void:
	var l: KiLage = _lage(4_000_000)
	_ladung(l, 7, 5, 120)
	assert_object(_leiter(PortDouble.new()).laufen(l, 7200)).is_null()


# Nach dem Kredit (Kasse = Bedarf) kauft der nächste Zug die Linie, nicht noch einen Kredit.
func test_nach_kredit_kommt_der_kauf() -> void:
	var l: KiLage = _lage(10_800_000)
	l.schuld = 3_600_000
	_ladung(l, 7, 5, 120)
	var k: Kommando = _leiter(PortDouble.new()).laufen(l, 10_800)
	assert_str(String(k.art)).is_equal("linie_kaufen")


# --- AC-10 ---

func test_ac10_luecke_ueber_freiem_rahmen_ruhe() -> void:
	var l: KiLage = _lage(4_000_000, [3, 4] as Array[int])
	l.preis_naechste_region = REGION_PREIS
	var port: PortDouble = PortDouble.new()
	var leiter: KiPruefleiter = _leiter(port)
	assert_object(leiter.laufen(l, 7200)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
	# Vorgemerkt ist S7 mit Bedarf 10 800 000 + 1 600 000; die Lücke 8 400 000 übersteigt den Rahmen 3 600 000.
	assert_int(leiter.kassenmangel_bedarf).is_equal(12_400_000)
	assert_int(KiFormeln.kredit_luecke(leiter.kassenmangel_bedarf, 4_000_000)).is_equal(8_400_000)


func test_s7_luecke_im_rahmen_kredit() -> void:
	var l: KiLage = _lage(9_000_000, [3, 4] as Array[int])
	l.preis_naechste_region = REGION_PREIS
	_pruefe_kredit(_leiter(PortDouble.new()).laufen(l, 7200), 3_400_000)


# --- AC-12 d und e: kein Rückfall, S8 für das beste Ziel ---

func _lage_ac12(kasse: int) -> KiLage:
	var l: KiLage = _lage(kasse, [3, 4, 5] as Array[int])
	_ladung(l, 10, 5, 200)
	_ladung(l, 7, 5, 150)
	return l


func test_ac12d_ziel_10_ungedeckt_ruhe_kein_rueckfall_auf_7() -> void:
	var port: PortDouble = PortDouble.new()
	var leiter: KiPruefleiter = _leiter(port)
	assert_object(leiter.laufen(_lage_ac12(19_200_000), 10_800)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
	# Vorgemerkt ist S6 [5, 10] mit H: 2 000 000 + 24 000 000 + Reserve 1 600 000; die Lücke übersteigt den freien Rahmen.
	assert_int(leiter.kassenmangel_bedarf).is_equal(27_600_000)
	assert_int(KiFormeln.kredit_luecke(leiter.kassenmangel_bedarf, 19_200_000)).is_equal(8_400_000)


func test_ac12e_kasse_27_600_000_linie_kaufen_5_10() -> void:
	var k: Kommando = _leiter(PortDouble.new()).laufen(_lage_ac12(27_600_000), 10_800)
	assert_str(String(k.art)).is_equal("linie_kaufen")
	assert_array(k.nutzdaten[KiPruefleiter.NUTZ_HAEFEN] as Array).is_equal([5, 10])


func test_ac12e_kasse_27_599_999_kredit_1() -> void:
	_pruefe_kredit(_leiter(PortDouble.new()).laufen(_lage_ac12(27_599_999), 10_800), 1)


# --- weitere Regeln ---

func test_schuld_mindert_den_freien_rahmen() -> void:
	var l: KiLage = _lage(7_300_000)
	l.schuld = 100_001
	_ladung(l, 7, 5, 120)
	assert_object(_leiter(PortDouble.new()).laufen(l, 7200)).is_null()
	l.schuld = 100_000
	_pruefe_kredit(_leiter(PortDouble.new()).laufen(l, 7200), 3_500_000)


func test_kein_teilkredit() -> void:
	var l: KiLage = _lage(7_000_000)
	l.schuld = 0
	_ladung(l, 7, 5, 120)
	assert_object(_leiter(PortDouble.new()).laufen(l, 7200)).is_null()


func test_im_dispo_kein_kredit() -> void:
	var l: KiLage = _lage(-1)
	l.im_dispo = true
	_ladung(l, 7, 5, 120)
	assert_object(_leiter(PortDouble.new()).laufen(l, 7200)).is_null()


func test_zustand_dispo_kein_kredit() -> void:
	var l: KiLage = _lage(7_300_000)
	l.zustand_dispo = true
	l.im_dispo = true
	_ladung(l, 7, 5, 120)
	assert_object(_leiter(PortDouble.new()).laufen(l, 7200)).is_null()


func test_ohne_konto_kein_kredit() -> void:
	var l: KiLage = _lage(7_300_000)
	l.hat_konto = false
	_ladung(l, 7, 5, 120)
	assert_object(_leiter(PortDouble.new()).laufen(l, 7200)).is_null()


# Ohne Kassenmangel (kein Kauf mit wahrer Bedingung) gibt es keinen Kredit, auch bei knapper Kasse.
func test_ohne_kaufwunsch_kein_kredit() -> void:
	assert_object(_leiter(PortDouble.new()).laufen(_lage(100), 7200)).is_null()


# S4 wird vorgemerkt: Fehlbestand, kein freies Schiff, Kasse unter Preis plus Reserve.
func test_s4_luecke_im_rahmen_kredit() -> void:
	var l: KiLage = _lage(8_000_000)
	l.linien[0].schiffe_bedarf = 2
	# Schiff K 7 200 000 + Reserve 1 600 000 = 8 800 000; Lücke 800 000.
	_pruefe_kredit(_leiter(PortDouble.new()).laufen(l, 7200), 800_000)


func test_lehnt_der_port_ab_ruhe() -> void:
	var l: KiLage = _lage(7_300_000)
	_ladung(l, 7, 5, 120)
	var port: PortDouble = PortDouble.new()
	port.annehmen = false
	assert_object(_leiter(port).laufen(l, 7200)).is_null()
	assert_int(port.geprueft.size()).is_equal(1)


# Der Kredit ist kein Kauf: keine `kauf_vorpruefen`, nur `kommando_pruefen`.
func test_kredit_ohne_kauf_vorpruefen() -> void:
	var l: KiLage = _lage(7_300_000)
	_ladung(l, 7, 5, 120)
	var p: AufrufProtokoll = AufrufProtokoll.new()
	_pruefe_kredit(_leiter(PortDouble.new(), p).laufen(l, 7200), 3_500_000)
	assert_int(p.anzahl(KiPruefleiter.AUFRUF_KAUF_VORPRUEFEN)).is_equal(0)
	assert_int(p.anzahl(KiPruefleiter.AUFRUF_KOMMANDO_PRUEFEN)).is_equal(1)


# Die KI gibt nie `kredit_tilgen`: bei Schuld und reicher Kasse bleibt es beim Kauf oder der Ruhe.
func test_nie_kredit_tilgen() -> void:
	var l: KiLage = _lage(50_000_000)
	l.schuld = 3_000_000
	var k: Kommando = _leiter(PortDouble.new()).laufen(l, 7200)
	assert_object(k).is_null()


# --- Lagebild liest Rahmen, Schuld und Zustand von Besitzer 2 ---

func test_lagebild_liest_rahmen_schuld_zustand() -> void:
	var r: Doubles.Register = Doubles.Register.new()
	var w: WirtschaftLesesicht = WirtschaftLesesicht.new()
	w.kassen = {1: 999, KI: 4_000_000}
	w.rahmen_je_besitzer = {1: 5, KI: RAHMEN_1K}
	w.schuld_je_besitzer = {1: 6, KI: 250_000}
	r.sichten = {&"wirtschaft": w}
	var l: KiLage = KiLage.bauen(r, KI)
	assert_int(l.kreditrahmen).is_equal(RAHMEN_1K)
	assert_int(l.schuld).is_equal(250_000)
	assert_bool(l.zustand_dispo).is_false()
	assert_bool(l.im_dispo).is_false()
	w.zustand_je_besitzer = {KI: Konto.Zustand.IM_DISPO}
	var b: KiLage = KiLage.bauen(r, KI)
	assert_bool(b.zustand_dispo).is_true()
	assert_bool(b.im_dispo).is_true()
	assert_int(KiLage.ZUSTAND_DISPO).is_equal(int(Konto.Zustand.IM_DISPO))
