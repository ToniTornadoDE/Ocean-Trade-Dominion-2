## S6 Linienwahl der KI-Prüfleiter (Story ki/008, AC-11, AC-12 a bis e, AC-13 und Regel 6): offen(z), Schwelle, Hub, Wahl,
## Kaufschwelle und kein Rückfall. Unit-Test ohne Kern und ohne Dateizugriff: Weltdaten im Speicher, Lagebild von Hand,
## Port und Sichten als Doubles. Die Kette AC-15 im echten Kern prüft `ki_kette_test`.
extends GdUnitTestSuite

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const Doubles := preload("res://tests/support/ki/ki_lese_doubles.gd")
const AufrufProtokoll := preload("res://tests/support/ki/aufruf_protokoll.gd")

const KI: int = 2
const LINIE_A: int = 20_971_520
const KUESTE: int = 1
const HOCHSEE: int = 2
const LINIE_PREIS: int = 2_000_000
const LINIEN_MAX: int = 12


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


func _register(antwort: StringName = InvestitionenLesesicht.GRUND_OK) -> Doubles.Register:
	var r: Doubles.Register = Doubles.Register.new()
	var sicht: VorpruefSicht = VorpruefSicht.new()
	sicht.antwort = antwort
	r.sichten = {&"investitionen": sicht}
	return r


func _leiter(port: PortDouble, protokoll: AufrufProtokoll = null, antwort: StringName = InvestitionenLesesicht.GRUND_OK,
		linien_max: int = LINIEN_MAX) -> KiPruefleiter:
	var leiter: KiPruefleiter = KiPruefleiter.new(_welt(), _regeldaten(), _register(antwort), port)
	leiter.linienregeln_setzen(linien_max, 0)
	if protokoll != null:
		leiter.beobachter = func(name: StringName, argumente: Array) -> void: protokoll.eintragen(name, argumente)
	return leiter


func _linie(quelle: int, haefen: Array[int]) -> KiLage.LinieLage:
	var l: KiLage.LinieLage = KiLage.LinieLage.new()
	l.quelle = quelle
	l.haefen = haefen
	l.schiffe_bedarf = 1
	l.schiffe_zugeteilt = 1
	return l


# Lagebild nach AC-12: Regionen 3 bis 5 erschlossen, Linie [5, 6] mit einem zugeteilten Küstenfrachter, kein freies
# Schiff, `kasse` und Preise nach IN0. `preis_naechste_region` ist „keine“, damit S7 nur gewollt eingreift.
func _lage(kasse: int, linien: Array = [[5, 6]], regionen: Array[int] = [3, 4, 5] as Array[int]) -> KiLage:
	var l: KiLage = KiLage.new()
	l.besitzer = KI
	l.hat_konto = true
	l.kasse = kasse
	l.regionen = regionen
	l.heimatregion_spieler = 1
	l.preis_naechste_region = InvestitionenLesesicht.KEIN_PREIS
	l.preis_linie = LINIE_PREIS
	l.preis_schiff = {KUESTE: KiWeltKlasse.KAUFPREIS_K, HOCHSEE: KiWeltKlasse.KAUFPREIS_H}
	var q: int = LINIE_A
	for h: Array in linien:
		var typisiert: Array[int] = []
		for x: int in h:
			typisiert.append(x)
		l.linien.append(_linie(q, typisiert))
		q += 3
	var s: KiLage.SchiffLage = KiLage.SchiffLage.new()
	s.quelle = 20_971_600
	s.klasse = &"1"
	s.linie = LINIE_A
	l.schiffe.append(s)
	return l


# Welt-Ladung von [param a] nach [param b] (Besitzer 0).
func _ladung(l: KiLage, a: int, b: int, teu: int) -> void:
	var je_ziel: Dictionary = l.welt_ladung.get(a, {})
	je_ziel[b] = teu
	l.welt_ladung[a] = je_ziel


# Prüft ein `linie_kaufen`: Haefen, Stufe, Kaufpreis, Anforderung eines Stammobjekts, Besitzer, Eingriffs-ID 0.
func _pruefe_linie(k: Kommando, haefen: Array[int]) -> void:
	assert_object(k).is_not_null()
	assert_str(String(k.art)).is_equal("linie_kaufen")
	assert_array(k.nutzdaten[KiPruefleiter.NUTZ_HAEFEN] as Array).is_equal(haefen)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_STUFE] as int).is_equal(0)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_KAUFPREIS] as int).is_equal(LINIE_PREIS)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_STAMM_NEU] as int).is_equal(1)
	assert_int(k.besitzer).is_equal(KI)
	assert_int(k.eingriff_id).is_equal(0)


func test_offen_ist_summe_beider_richtungen() -> void:
	assert_int(KiFormeln.offen(70, 50)).is_equal(120)
	assert_int(KiFormeln.offen(0, 0)).is_equal(0)


# AC-11 x = 50: offen(7) = 120 (genau die Schwelle zählt), die 500 TEU nach Ziel 6 zählen nicht (Paar 7-6, Hub 5).
func test_ac11_x50_schwelle_erreicht_linie_kaufen_5_7() -> void:
	var l: KiLage = _lage(30_000_000, [[5, 6]], [3, 4] as Array[int])
	_ladung(l, 7, 5, 70)
	_ladung(l, 5, 7, 50)
	_ladung(l, 7, 6, 500)
	var port: PortDouble = PortDouble.new()
	var protokoll: AufrufProtokoll = AufrufProtokoll.new()
	var k: Kommando = _leiter(port, protokoll).laufen(l, 7200)
	_pruefe_linie(k, [5, 7] as Array[int])
	assert_int(k.zeitstempel).is_equal(7200)
	assert_int(protokoll.anzahl(AufrufProtokoll.KAUF_VORPRUEFEN)).is_equal(1)
	assert_int(protokoll.anzahl(AufrufProtokoll.KOMMANDO_PRUEFEN)).is_equal(1)


# AC-11 x = 49: offen(7) = 119, S6 greift nicht, S7 gibt `region_erschliessen(5)`.
func test_ac11_x49_unter_der_schwelle_greift_s7() -> void:
	var l: KiLage = _lage(30_000_000, [[5, 6]], [3, 4] as Array[int])
	l.preis_naechste_region = 10_800_000
	_ladung(l, 7, 5, 70)
	_ladung(l, 5, 7, 49)
	_ladung(l, 7, 6, 500)
	var k: Kommando = _leiter(PortDouble.new()).laufen(l, 7200)
	assert_object(k).is_not_null()
	assert_str(String(k.art)).is_equal("region_erschliessen")
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_REGION] as int).is_equal(5)


# AC-12 a: offen(7) 150, offen(8) 200: das größte offen gewinnt.
func test_ac12a_groesstes_offen_gewinnt() -> void:
	var l: KiLage = _lage(19_200_000)
	_ladung(l, 7, 5, 150)
	_ladung(l, 8, 5, 200)
	_pruefe_linie(_leiter(PortDouble.new()).laufen(l, 10_800), [5, 8] as Array[int])


# AC-12 b: offen(7) 150, offen(9) 150, beide 220 sm: die kleinere Kennung gewinnt.
func test_ac12b_gleiche_distanz_kleinere_kennung() -> void:
	var l: KiLage = _lage(19_200_000)
	_ladung(l, 9, 5, 150)
	_ladung(l, 7, 5, 150)
	_pruefe_linie(_leiter(PortDouble.new()).laufen(l, 10_800), [5, 7] as Array[int])


# AC-12 c: offen(7) 150, offen(8) 150: 7 liegt mit 220 sm näher als 8 mit 399 sm.
func test_ac12c_gleiches_offen_kuerzere_distanz() -> void:
	var l: KiLage = _lage(19_200_000)
	_ladung(l, 8, 5, 150)
	_ladung(l, 7, 5, 150)
	_pruefe_linie(_leiter(PortDouble.new()).laufen(l, 10_800), [5, 7] as Array[int])


# AC-12 d: Ziel 10 (400 sm, Klasse H) ist mit 19 200 000 nicht gedeckt; kein Rückfall auf 7, S7 greift nicht.
func test_ac12d_nicht_gedecktes_bestes_ziel_kein_rueckfall_kein_s7() -> void:
	var l: KiLage = _lage(19_200_000)
	l.preis_naechste_region = 10_800_000
	_ladung(l, 10, 5, 200)
	_ladung(l, 7, 5, 150)
	var port: PortDouble = PortDouble.new()
	var leiter: KiPruefleiter = _leiter(port)
	assert_object(leiter.laufen(l, 10_800)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
	# Für S8 vorgemerkt: der Kauf der Linie [5, 10].
	assert_object(leiter.erster_kassenmangel).is_not_null()
	assert_str(String(leiter.erster_kassenmangel.art)).is_equal("linie_kaufen")
	assert_array(leiter.erster_kassenmangel.nutzdaten[KiPruefleiter.NUTZ_HAEFEN] as Array).is_equal([5, 10] as Array[int])


# AC-12 e: gleiche Lage mit `kasse` 27 600 000 (Linie 2 000 000 + H 24 000 000 + Reserve 1 600 000): gedeckt.
func test_ac12e_kasse_genau_an_der_grenze_kauft() -> void:
	var l: KiLage = _lage(27_600_000)
	_ladung(l, 10, 5, 200)
	_ladung(l, 7, 5, 150)
	_pruefe_linie(_leiter(PortDouble.new()).laufen(l, 10_800), [5, 10] as Array[int])


# AC-12 e: ein Cent weniger: kein Kauf, S8-Vormerkung statt Rückfall.
func test_ac12e_kasse_eins_darunter_kauft_nicht() -> void:
	var l: KiLage = _lage(27_599_999)
	_ladung(l, 10, 5, 200)
	_ladung(l, 7, 5, 150)
	var leiter: KiPruefleiter = _leiter(PortDouble.new())
	assert_object(leiter.laufen(l, 10_800)).is_null()
	assert_object(leiter.erster_kassenmangel).is_not_null()


# AC-13 Fall 1: [5, 6], [7, 8], [7, 9]: Hub 7, Ziel 10.
func test_ac13_hub_mit_den_meisten_linien() -> void:
	var l: KiLage = _lage(100_000_000, [[5, 6], [7, 8], [7, 9]], [1, 2, 3, 4, 5, 6] as Array[int])
	_ladung(l, 10, 5, 150)
	_ladung(l, 10, 7, 150)
	_pruefe_linie(_leiter(PortDouble.new()).laufen(l, 3600), [7, 10] as Array[int])


# AC-13 Fall 2: [5, 6], [5, 7], [7, 8]: 5 und 7 haben je 2 Linien, der Heimathafen 5 gewinnt.
func test_ac13_gleichstand_heimathafen_gewinnt() -> void:
	var l: KiLage = _lage(100_000_000, [[5, 6], [5, 7], [7, 8]], [1, 2, 3, 4, 5, 6] as Array[int])
	_ladung(l, 10, 5, 150)
	_ladung(l, 10, 7, 150)
	_pruefe_linie(_leiter(PortDouble.new()).laufen(l, 3600), [5, 10] as Array[int])


# AC-13 Fall 3: 7, 8, 9 und 11 stehen gleich, die kleinere Kennung 7 gewinnt.
func test_ac13_gleichstand_ohne_heimathafen_kleinere_kennung() -> void:
	var l: KiLage = _lage(100_000_000, [[5, 6], [7, 8], [7, 11], [9, 8], [9, 11]], [1, 2, 3, 4, 5, 6] as Array[int])
	_ladung(l, 10, 5, 150)
	_ladung(l, 10, 7, 150)
	var leiter: KiPruefleiter = _leiter(PortDouble.new())
	assert_int(leiter.hub(l)).is_equal(7)
	_pruefe_linie(leiter.laufen(l, 3600), [7, 10] as Array[int])


# Regel 6: Ziel nur in einer erschlossenen Region (Hafen 9 liegt in Region 5).
func test_ziel_in_nicht_erschlossener_region_zaehlt_nicht() -> void:
	var l: KiLage = _lage(100_000_000, [[5, 6]], [3, 4] as Array[int])
	_ladung(l, 9, 5, 500)
	_ladung(l, 7, 5, 120)
	_pruefe_linie(_leiter(PortDouble.new()).laufen(l, 3600), [5, 7] as Array[int])


# Regel 6: eine Linie [Hub, Ziel] in einer der beiden Richtungen schließt das Ziel aus.
func test_ziel_mit_eigener_linie_in_beiden_richtungen_zaehlt_nicht() -> void:
	var l: KiLage = _lage(100_000_000, [[5, 6], [5, 7], [8, 5]])
	_ladung(l, 7, 5, 500)
	_ladung(l, 8, 5, 500)
	_ladung(l, 9, 5, 120)
	_pruefe_linie(_leiter(PortDouble.new()).laufen(l, 3600), [5, 9] as Array[int])


# Regel 6: die Kasse deckt Linie, Schiff und Reserve; ohne Konto kein Kauf.
func test_ohne_konto_kein_kauf() -> void:
	var l: KiLage = _lage(100_000_000)
	l.hat_konto = false
	_ladung(l, 7, 5, 200)
	var port: PortDouble = PortDouble.new()
	var leiter: KiPruefleiter = _leiter(port)
	assert_object(leiter.laufen(l, 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
	assert_object(leiter.erster_kassenmangel).is_null()


# Regel 6: `linien_max` erreicht: S6 findet kein Ziel, S7 darf greifen.
func test_linien_max_erreicht_s6_greift_nicht_s7_schon() -> void:
	var l: KiLage = _lage(100_000_000)
	l.preis_naechste_region = 10_800_000
	l.regionen = [3, 4] as Array[int]
	_ladung(l, 7, 5, 200)
	var k: Kommando = _leiter(PortDouble.new(), null, InvestitionenLesesicht.GRUND_OK, 1).laufen(l, 3600)
	assert_str(String(k.art)).is_equal("region_erschliessen")


# `linien_max` ist ohne Verdrahtung 0: kein Kauf (fail-closed).
func test_ohne_linienregeln_kein_kauf() -> void:
	var l: KiLage = _lage(100_000_000)
	_ladung(l, 7, 5, 200)
	var leiter: KiPruefleiter = KiPruefleiter.new(_welt(), _regeldaten(), _register(), PortDouble.new())
	assert_object(leiter.laufen(l, 3600)).is_null()


# fail-closed: lehnt die Vorprüfung ab, geht kein Kommando an den Port, und S7 greift nicht (es gab ein Ziel).
func test_vorpruefung_abgelehnt_kein_kommando_kein_s7() -> void:
	var l: KiLage = _lage(100_000_000)
	l.preis_naechste_region = 10_800_000
	_ladung(l, 7, 5, 200)
	var port: PortDouble = PortDouble.new()
	assert_object(_leiter(port, null, &"kasse").laufen(l, 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)


# fail-closed: lehnt der Port ab, bleibt der Zug in Ruhe.
func test_port_lehnt_ab_ruhe() -> void:
	var l: KiLage = _lage(100_000_000)
	_ladung(l, 7, 5, 200)
	var port: PortDouble = PortDouble.new()
	port.annehmen = false
	assert_object(_leiter(port).laufen(l, 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(1)


# Ohne Ladung über der Schwelle kein Ziel: S6 greift nicht, S7 darf.
func test_ohne_ziel_unter_schwelle_greift_s7() -> void:
	var l: KiLage = _lage(100_000_000)
	l.preis_naechste_region = 10_800_000
	l.regionen = [3, 4] as Array[int]
	_ladung(l, 7, 5, 119)
	var k: Kommando = _leiter(PortDouble.new()).laufen(l, 3600)
	assert_str(String(k.art)).is_equal("region_erschliessen")


# `erster_kassenmangel` nur bei kasse < Preis + Reserve: genau gedeckt setzt ihn nicht.
func test_gedeckter_kauf_setzt_keinen_kassenmangel() -> void:
	var l: KiLage = _lage(100_000_000)
	_ladung(l, 7, 5, 200)
	var leiter: KiPruefleiter = _leiter(PortDouble.new())
	assert_object(leiter.laufen(l, 3600)).is_not_null()
	assert_object(leiter.erster_kassenmangel).is_null()


# Fehlt der Preis der gewählten Klasse, meldet die Leiter den Fehler (Schlüssel: die Klasse) und bleibt in Ruhe; S7 greift nicht.
func test_fehlender_schiffspreis_meldet_fehler_und_ruhe() -> void:
	var l: KiLage = _lage(100_000_000)
	l.preis_schiff = {HOCHSEE: KiWeltKlasse.KAUFPREIS_H}
	l.preis_naechste_region = 10_800_000
	_ladung(l, 7, 5, 200)
	var port: PortDouble = PortDouble.new()
	var leiter: KiPruefleiter = _leiter(port)
	var meldungen: Array = []
	leiter.fehler = func(art: StringName, schluessel: int) -> void: meldungen.append([art, schluessel])
	assert_object(leiter.laufen(l, 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
	assert_array(meldungen).is_equal([[KiPruefleiter.FEHLER_PREIS, KUESTE]])


# S4: Fehlt der Preis der gewählten Klasse (Linie [5, 6], Fehlbestand, kein freies Schiff), meldet die Leiter den Fehler und bleibt in Ruhe.
func test_s4_fehlender_schiffspreis_meldet_fehler_und_ruhe() -> void:
	var l: KiLage = _lage(100_000_000)
	l.linien[0].schiffe_bedarf = 2
	l.preis_schiff = {HOCHSEE: KiWeltKlasse.KAUFPREIS_H}
	var port: PortDouble = PortDouble.new()
	var leiter: KiPruefleiter = _leiter(port)
	var meldungen: Array = []
	leiter.fehler = func(art: StringName, schluessel: int) -> void: meldungen.append([art, schluessel])
	assert_object(leiter.laufen(l, 3600)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
	assert_array(meldungen).is_equal([[KiPruefleiter.FEHLER_PREIS, KUESTE]])
