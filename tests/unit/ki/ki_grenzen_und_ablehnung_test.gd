## Grenzen und abgelehnte Prüfungen der KI-Prüfleiter (Story ki/012, GDD AC-26, AC-27 und AC-37 auf Leiter-Ebene).
## Unit-Test ohne Kern und ohne Dateizugriff: Weltdaten im Speicher, Lagebild von Hand, Port und Vorprüfsicht als Doubles.
## Jeder Fall „kein Kauf“ hat einen Gegenlauf, der zeigt, dass ohne die Grenze genau dieser Kauf wirken würde; geprüft wird
## die Art des Kommandos, nicht nur ihre Zahl. Den Kern-Beleg (E unverändert, `quelle_erschoepft` des echten Kerns) liefern
## `ki_grenzen_kern_test` und `ki_regel_8_log_test`.
extends GdUnitTestSuite

const Bau := preload("res://tests/support/ki/ki_leiter_bau.gd")
const Doubles := preload("res://tests/support/ki/ki_lese_doubles.gd")
const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")

const HUB: int = 5
## Freies Ziel: kein Linie [5, 3] unter den zwölf Linien.
const ZIEL_FREI: int = 3
const LINIEN_ZAHL: int = 12
const SCHIFFE_ZAHL: int = 150
const KASSE_AC: int = 100_000_000
## Reicht über Reserve (150 K · 2 Tage · 800 000 = 240 000 000) und jeden Preis; so ist nur die Grenze der Grund für „kein Kauf“.
const KASSE_REICH: int = 1_000_000_000
const ERLAUBT: Array[StringName] = [&"schiffszahl_setzen", &"grundsatz_setzen", &"takt_setzen"]
const KAUF_ARTEN: Array[StringName] = [&"linie_kaufen", &"kai_kaufen", &"schiff_kaufen", &"region_erschliessen",
		&"kredit_aufnehmen"]


## Port, der die Arten in [member abgelehnt] ablehnt, alle anderen annimmt, und jede Prüfung mitschreibt.
class ArtenPort:
	extends KommandoPort
	var abgelehnt: Array[StringName] = []
	var grund: StringName = &"flotte_max"
	var geprueft: Array[Kommando] = []

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		geprueft.append(kommando)
		var e: PruefErgebnis = PruefErgebnis.new()
		e.angenommen = not abgelehnt.has(kommando.art)
		if not e.angenommen:
			e.grund = grund
		return e

	func kommando_senden(kommando: Kommando) -> PruefErgebnis:
		return kommando_pruefen(kommando)


## Beobachter, der die Aufrufnamen zählt.
class Zaehler:
	extends RefCounted
	var vorpruefen: int = 0
	var pruefen: int = 0

	func hoeren(name: StringName, _argumente: Array) -> void:
		if name == KiPruefleiter.AUFRUF_KAUF_VORPRUEFEN:
			vorpruefen += 1
		elif name == KiPruefleiter.AUFRUF_KOMMANDO_PRUEFEN:
			pruefen += 1


func _leiter(port: ArtenPort, zaehler: Zaehler = null) -> KiPruefleiter:
	var r: Doubles.Register = Doubles.Register.new()
	r.sichten = {&"investitionen": Bau.VorpruefSicht.new()}
	var l: KiPruefleiter = KiPruefleiter.new(Bau.welt(), Bau.regeldaten(), r, port)
	l.linienregeln_setzen(LINIEN_ZAHL, 0)
	l.kaisregel_setzen(4)
	if zaehler != null:
		l.beobachter = zaehler.hoeren
	return l


# `KI-Welt` der Grenzen: 12 Linien (sieben um den Hub 5, fünf weitere), 150 Schiffe ohne Fehlbestand, kais 4 an allen Häfen,
# alle Regionen erschlossen, offen 500 an Hafen 3 (Linie [5, 3] gibt es nicht), alle Preise bekannt.
func _lage_grenzen(kasse: int, wartend_s5: int = 0) -> KiLage:
	var l: KiLage = Bau.lage(kasse)
	l.linien.clear()
	l.schiffe.clear()
	var paare: Array = [[5, 6], [5, 7], [5, 8], [5, 9], [5, 10], [5, 11], [5, 12], [1, 2], [1, 3], [2, 4], [3, 4], [2, 3]]
	for i: int in LINIEN_ZAHL:
		var linie: KiLage.LinieLage = Bau.linie(Bau.LINIE_A + i, [paare[i][0], paare[i][1]] as Array[int])
		l.linien.append(linie)
	for i: int in SCHIFFE_ZAHL:
		var s: KiLage.SchiffLage = KiLage.SchiffLage.new()
		s.quelle = 20_971_600 + i
		s.klasse = &"1"
		s.linie = Bau.LINIE_A + (i % LINIEN_ZAHL)
		l.schiffe.append(s)
		l.linien[i % LINIEN_ZAHL].schiffe_zugeteilt += 1
	for linie: KiLage.LinieLage in l.linien:
		linie.schiffe_bedarf = linie.schiffe_zugeteilt
	for h: int in range(1, KiWeltKlasse.HAEFEN + 1):
		l.kais[h] = 4
	l.regionen = [1, 2, 3, 4, 5, 6] as Array[int]
	l.preis_naechste_region = 10_800_000
	l.kreditrahmen = 3_600_000
	l.welt_ladung[ZIEL_FREI] = {HUB: 500}
	l.linien[0].wartend_hin = wartend_s5
	return l


func _arten(ks: Array[Kommando]) -> Array[StringName]:
	var arten: Array[StringName] = []
	for k: Kommando in ks:
		arten.append(k.art)
	return arten


# 24 Züge auf derselben Lage; liefert die Kommandos (null als Ruhe wird übersprungen) und zählt die Ruhe.
func _zuege(leiter: KiPruefleiter, lage: KiLage, zuege: int = 24) -> Array:
	var kommandos: Array[Kommando] = []
	var ruhe: int = 0
	for i: int in zuege:
		var k: Kommando = leiter.laufen(lage, 3600 * (i + 1))
		if k == null:
			ruhe += 1
		else:
			kommandos.append(k)
	return [kommandos, ruhe]


# --- AC-26: Grenzen erreicht ---

func test_ac26_grenzen_erreicht_nur_s1_s2_s5_mit_s5_ziel() -> void:
	# Arrange: Linie 0 hat 180 wartende TEU (K, 1500 pm), also greift S5
	var port: ArtenPort = ArtenPort.new()
	var zaehler: Zaehler = Zaehler.new()
	var lage: KiLage = _lage_grenzen(KASSE_AC, 180)
	# Act
	var t: Array = _zuege(_leiter(port, zaehler), lage)
	# Assert: 24 Kommandos, jedes aus S5, kein Kauf, keine Vorprüfung
	var ks: Array[Kommando] = t[0]
	assert_int(ks.size()).is_equal(24)
	for k: Kommando in ks:
		assert_bool(ERLAUBT.has(k.art)).is_true()
		assert_str(String(k.art)).is_equal("takt_setzen")
	for art: StringName in _arten(port.geprueft):
		assert_bool(KAUF_ARTEN.has(art)).is_false()
	assert_int(zaehler.vorpruefen).is_equal(0)


func test_ac26_grenzen_erreicht_ohne_s5_ziel_24_mal_ruhe() -> void:
	var port: ArtenPort = ArtenPort.new()
	var zaehler: Zaehler = Zaehler.new()
	var t: Array = _zuege(_leiter(port, zaehler), _lage_grenzen(KASSE_AC))
	assert_int((t[0] as Array).size()).is_equal(0)
	assert_int(t[1] as int).is_equal(24)
	# Die Leiter hat keinen Kauf auch nur geprüft: Kein Kommando erreicht den Port, keine Vorprüfung.
	assert_int(port.geprueft.size()).is_equal(0)
	assert_int(zaehler.vorpruefen).is_equal(0)


func test_ac26_mit_reicher_kasse_gilt_dasselbe_grenze_nicht_kasse() -> void:
	var port: ArtenPort = ArtenPort.new()
	var t: Array = _zuege(_leiter(port), _lage_grenzen(KASSE_REICH))
	assert_int((t[0] as Array).size()).is_equal(0)
	assert_int(port.geprueft.size()).is_equal(0)


# Gegenlauf Linien: ohne die Grenze `linien_max` (13 statt 12) kauft S6 die Linie [5, 3] mit Preis und Stufe.
func test_ac26_gegenlauf_linien_max_13_gibt_linie_kaufen() -> void:
	var l: KiPruefleiter = _leiter(ArtenPort.new())
	l.linienregeln_setzen(LINIEN_ZAHL + 1, 0)
	var k: Kommando = l.laufen(_lage_grenzen(KASSE_REICH), 3600)
	assert_str(String(k.art)).is_equal("linie_kaufen")
	assert_array(k.nutzdaten[KiPruefleiter.NUTZ_HAEFEN] as Array).is_equal([HUB, ZIEL_FREI])


# Gegenlauf Kai: Engpass mit Grund Kai an Hafen 6. Bei kais 4 (= kais_max) bleibt es bei S2 `kurz_laden`, bei kais 3 kauft S3.
func test_ac26_kai_engpass_bei_kais_max_gibt_kein_kai_kaufen() -> void:
	var lage: KiLage = _lage_grenzen(KASSE_REICH)
	Bau.engpass(lage, 6, [KiLage.GRUND_KAI] as Array[int], 800, 4)
	var k: Kommando = _leiter(ArtenPort.new()).laufen(lage, 3600)
	assert_str(String(k.art)).is_equal("grundsatz_setzen")
	assert_str(String(k.nutzdaten[KiPruefleiter.NUTZ_WAHL])).is_equal("kurz_laden")


func test_ac26_gegenlauf_kais_3_gibt_kai_kaufen() -> void:
	var lage: KiLage = _lage_grenzen(KASSE_REICH)
	Bau.engpass(lage, 6, [KiLage.GRUND_KAI] as Array[int], 800, 3)
	var k: Kommando = _leiter(ArtenPort.new()).laufen(lage, 3600)
	assert_str(String(k.art)).is_equal("kai_kaufen")
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_HAFEN] as int).is_equal(6)
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_ZAHL] as int).is_equal(4)


# Gegenlauf Regionen: ist eine Region nicht erschlossen, kauft S7 sie.
func test_ac26_gegenlauf_region_offen_gibt_region_erschliessen() -> void:
	var lage: KiLage = _lage_grenzen(KASSE_REICH)
	lage.regionen = [1, 2, 3, 4, 5] as Array[int]
	var k: Kommando = _leiter(ArtenPort.new()).laufen(lage, 3600)
	assert_str(String(k.art)).is_equal("region_erschliessen")
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_REGION] as int).is_equal(6)


# Gegenlauf Kredit: S8 gibt nur für einen Kauf mit Kassenmangel. Die Grenzen nehmen ihn weg; ohne `linien_max` und mit
# kleiner Kasse (unter Reserve plus Preis) und freiem Rahmen nähme die KI den Kredit.
func test_ac26_gegenlauf_kassenmangel_ohne_grenze_gibt_kredit_aufnehmen() -> void:
	var lage: KiLage = _lage_grenzen(KASSE_AC)
	lage.kreditrahmen = 1_000_000_000
	var l: KiPruefleiter = _leiter(ArtenPort.new())
	l.linienregeln_setzen(LINIEN_ZAHL + 1, 0)
	var k: Kommando = l.laufen(lage, 3600)
	assert_str(String(k.art)).is_equal("kredit_aufnehmen")


func test_ac26_mit_grenzen_gibt_dieselbe_kasse_und_rahmen_keinen_kredit() -> void:
	var lage: KiLage = _lage_grenzen(KASSE_AC)
	lage.kreditrahmen = 1_000_000_000
	assert_object(_leiter(ArtenPort.new()).laufen(lage, 3600)).is_null()


# Gegenlauf Schiff: Fehlbestand ohne freies Schiff. Der Port lehnt `schiff_kaufen` mit `flotte_max` ab (150 Schiffe);
# nähme er an, gäbe S4 den Kauf.
func test_ac26_fehlbestand_bei_flotte_max_gibt_kein_schiff_kaufen() -> void:
	var lage: KiLage = _lage_grenzen(KASSE_REICH)
	lage.linien[0].schiffe_bedarf += 1
	var port: ArtenPort = ArtenPort.new()
	port.abgelehnt = [&"schiff_kaufen"]
	var t: Array = _zuege(_leiter(port, null), lage, 3)
	assert_int((t[0] as Array).size()).is_equal(0)
	# S4 hat gefragt (der Gegenlauf unten zeigt, dass er sonst gekauft hätte).
	assert_array(_arten(port.geprueft)).is_equal([&"schiff_kaufen", &"schiff_kaufen", &"schiff_kaufen"])


func test_ac26_gegenlauf_flotte_nicht_voll_gibt_schiff_kaufen() -> void:
	var lage: KiLage = _lage_grenzen(KASSE_REICH)
	lage.linien[0].schiffe_bedarf += 1
	var k: Kommando = _leiter(ArtenPort.new()).laufen(lage, 3600)
	assert_str(String(k.art)).is_equal("schiff_kaufen")
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_HAFEN] as int).is_equal(5)


# --- AC-27 / AC-37: abgelehnte Prüfung, die Leiter geht weiter ---

# S4 wird mit `flotte_max` abgelehnt; die Leiter geht weiter zu S6 und gibt `linie_kaufen` (Ablehnung ändert nichts am Lauf).
func test_ac27_s4_abgelehnt_s6_gibt_linie_kaufen_kein_schiff_kaufen() -> void:
	var lage: KiLage = Bau.lage(30_000_000)
	lage.linien[0].schiffe_bedarf = 2
	lage.regionen = [3, 4] as Array[int]
	lage.welt_ladung[7] = {5: 70}
	lage.welt_ladung[5] = {7: 50}
	var port: ArtenPort = ArtenPort.new()
	port.abgelehnt = [&"schiff_kaufen"]
	var k: Kommando = _leiter(port).laufen(lage, 3600)
	assert_str(String(k.art)).is_equal("linie_kaufen")
	assert_array(k.nutzdaten[KiPruefleiter.NUTZ_HAEFEN] as Array).is_equal([5, 7])
	assert_array(_arten(port.geprueft)).is_equal([&"schiff_kaufen", &"linie_kaufen"])
	# Die Ablehnung steht nirgends als Ergebnis des Zugs: das Kommando des Zugs ist die Linie, nicht das Schiff.
	assert_bool(k.art == &"schiff_kaufen").is_false()


func test_ac27_gegenlauf_ohne_ablehnung_gibt_s4_schiff_kaufen() -> void:
	var lage: KiLage = Bau.lage(30_000_000)
	lage.linien[0].schiffe_bedarf = 2
	lage.regionen = [3, 4] as Array[int]
	lage.welt_ladung[7] = {5: 70}
	lage.welt_ladung[5] = {7: 50}
	var k: Kommando = _leiter(ArtenPort.new()).laufen(lage, 3600)
	assert_str(String(k.art)).is_equal("schiff_kaufen")


# AC-37: erschöpfter Bereich lehnt jedes Kommando ab, das ein Stammobjekt anlegt (`stammobjekte_neu` 1); S4 und S6 fallen,
# S7 (kein Stammobjekt) greift.
func test_ac37_quelle_erschoepft_s4_s6_abgelehnt_s7_gibt_region_erschliessen() -> void:
	var lage: KiLage = Bau.lage(30_000_000)
	lage.linien[0].schiffe_bedarf = 2
	lage.regionen = [3, 4] as Array[int]
	lage.preis_naechste_region = 10_800_000
	var port: ArtenPort = ArtenPort.new()
	port.abgelehnt = [&"schiff_kaufen", &"linie_kaufen"]
	port.grund = &"quelle_erschoepft"
	var k: Kommando = _leiter(port).laufen(lage, 3600)
	assert_str(String(k.art)).is_equal("region_erschliessen")
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_REGION] as int).is_equal(5)
	assert_array(_arten(port.geprueft)).is_equal([&"schiff_kaufen", &"region_erschliessen"])


# Hat S6 ein Ziel und wird abgelehnt, folgt S7 nicht (GDD Regel 6, kein Rückfall): die Leiter endet in Ruhe, ohne Kauf.
func test_ac37_s6_mit_ziel_abgelehnt_kein_rueckfall_auf_s7() -> void:
	var lage: KiLage = Bau.lage(30_000_000)
	lage.regionen = [3, 4] as Array[int]
	lage.preis_naechste_region = 10_800_000
	lage.welt_ladung[7] = {5: 70}
	lage.welt_ladung[5] = {7: 50}
	var port: ArtenPort = ArtenPort.new()
	port.abgelehnt = [&"linie_kaufen"]
	port.grund = &"quelle_erschoepft"
	assert_object(_leiter(port).laufen(lage, 3600)).is_null()
	assert_array(_arten(port.geprueft)).is_equal([&"linie_kaufen"])


func test_ac37_gegenlauf_bereich_frei_gibt_s4_schiff_kaufen() -> void:
	var lage: KiLage = Bau.lage(30_000_000)
	lage.linien[0].schiffe_bedarf = 2
	lage.regionen = [3, 4] as Array[int]
	lage.preis_naechste_region = 10_800_000
	var k: Kommando = _leiter(ArtenPort.new()).laufen(lage, 3600)
	assert_str(String(k.art)).is_equal("schiff_kaufen")
	assert_int(k.nutzdaten[KiPruefleiter.NUTZ_STAMM_NEU] as int).is_equal(1)


# Ablehnung der Vorprüfung (Investitionen) ist dieselbe Weiche: die Leiter geht weiter, `kommando_pruefen` wird nicht gefragt.
func test_vorpruefung_abgelehnt_leiter_geht_weiter_ohne_kommando_pruefen() -> void:
	var lage: KiLage = Bau.lage(30_000_000)
	lage.linien[0].schiffe_bedarf = 2
	var port: ArtenPort = ArtenPort.new()
	var l: KiPruefleiter = _leiter(port)
	var sicht: Bau.VorpruefSicht = (l.get("_register") as LesesichtRegister).sicht(&"investitionen") as Bau.VorpruefSicht
	sicht.antwort = &"flotte_max"
	var k: Kommando = l.laufen(lage, 3600)
	assert_object(k).is_null()
	assert_int(port.geprueft.size()).is_equal(0)
