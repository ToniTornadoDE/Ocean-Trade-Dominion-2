## Bauteile der Leiter-Tests von S2, S3 und S5 (Story ki/010): Weltdaten im Speicher (mit Kapazität je Klasse), Regeldaten
## `KI0`, ein Port und eine Vorprüfsicht als Doubles und das Basis-Lagebild (Linie [5, 6], ein Küstenfrachter, Konto gedeckt).
## Kein Dateizugriff: nur Unit-Tests dürfen es einbinden.
extends RefCounted

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const Doubles := preload("res://tests/support/ki/ki_lese_doubles.gd")

const KI: int = 2
const LINIE_A: int = 20_971_520
const LINIE_B: int = 20_971_521
const KUESTE: int = 1
const HOCHSEE: int = 2
const KAI_PREIS: int = 3_000_000
## Reserve eines Küstenfrachters: 2 Tage · 800 000.
const RESERVE_1K: int = 1_600_000
const RAHMEN_1K: int = 3_600_000
const STUFEN: int = 4


## Port, der Kommandos annimmt (oder nicht) und mitschreibt.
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


## Vorprüfsicht von Investitionen mit fester Antwort.
class VorpruefSicht:
	extends InvestitionenLesesicht
	var antwort: StringName = InvestitionenLesesicht.GRUND_OK

	func kauf_vorpruefen(_b: int, _k: Kommando) -> StringName:
		return antwort


static func welt() -> WeltLeser:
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
		{"id": "1", "betriebskosten_tag": str(KiWeltKlasse.BETRIEBSKOSTEN_K), "kapazitaet": str(KiWeltKlasse.KAPAZITAET_K),
			"name_key": "klasse.k"},
		{"id": "2", "betriebskosten_tag": str(KiWeltKlasse.BETRIEBSKOSTEN_H), "kapazitaet": str(KiWeltKlasse.KAPAZITAET_H),
			"name_key": "klasse.h"},
	]
	return WeltLeser.aus_abschnitt({"haefen": haefen, "regionen": regionen, "distanzen": distanzen,
			"schiffsklassen": klassen})


## Regeldaten `KI0`; [param last_pm] und [param ruhe_s] sind abweichend einstellbar.
static func regeldaten(last_pm: int = 1500, ruhe_s: int = 86_400) -> KiRegeldaten:
	var regionen: Dictionary = {}
	for h: int in range(1, KiWeltKlasse.HAEFEN + 1):
		regionen[h] = KiWeltKlasse.region_von(h)
	var a: Dictionary = {"ki_takt_s": "3600", "ki_reserve_tage": "2", "ki_hochsee_sm": "400",
		"ki_schwelle_teu": "120", "ki_last_pm": str(last_pm), "ki_ruhe_s": str(ruhe_s), "ki_heimathafen_ersatz": "1",
		"ki_heimathaefen": [{"besitzer": "2", "hafen": "5"}]}
	var p: KiRegeldaten.Pruefung = KiRegeldaten.aus_abschnitt(a, KiWeltKlasse.DECKEL_TEU, KiWeltKlasse.KAPAZITAET_H,
			KiWeltKlasse.STAU_DAUER_S, regionen)
	return p.regeldaten


static func leiter(port: PortDouble, kais_max: int = 4, rd: KiRegeldaten = null) -> KiPruefleiter:
	var r: Doubles.Register = Doubles.Register.new()
	r.sichten = {&"investitionen": VorpruefSicht.new()}
	var l: KiPruefleiter = KiPruefleiter.new(welt(), rd if rd != null else regeldaten(), r, port)
	l.linienregeln_setzen(12, 0)
	l.kaisregel_setzen(kais_max)
	return l


## Basis-Lagebild: Linie A [5, 6] (K, Stufe 0, im Takt, 1 Schiff), Regionen 3 bis 5, kein Engpass, keine wartende Ladung.
static func lage(kasse: int) -> KiLage:
	var l: KiLage = KiLage.new()
	l.besitzer = KI
	l.hat_konto = true
	l.kasse = kasse
	l.kreditrahmen = RAHMEN_1K
	l.regionen = [3, 4, 5] as Array[int]
	l.heimatregion_spieler = 1
	l.preis_naechste_region = InvestitionenLesesicht.KEIN_PREIS
	l.preis_linie = 2_000_000
	l.preis_kai = KAI_PREIS
	l.preis_schiff = {KUESTE: KiWeltKlasse.KAUFPREIS_K, HOCHSEE: KiWeltKlasse.KAUFPREIS_H}
	l.grundsatz_bei_stau = &"voll_laden"
	l.grundsatz_beim_laden = &"aelteste"
	l.grundsatz_am_kai = &"zuerst_da"
	l.linien.append(linie(LINIE_A, [5, 6] as Array[int]))
	var s: KiLage.SchiffLage = KiLage.SchiffLage.new()
	s.quelle = 20_971_600
	s.klasse = &"1"
	s.linie = LINIE_A
	l.schiffe.append(s)
	return l


## Eine Linie im Takt, Stufe 0 von [constant STUFEN], ein Schiff Bedarf und Zuteilung.
static func linie(quelle: int, haefen: Array[int]) -> KiLage.LinieLage:
	var n: KiLage.LinieLage = KiLage.LinieLage.new()
	n.quelle = quelle
	n.haefen = haefen
	n.lage = KiLage.LAGE_IM_TAKT
	n.takt_stufe = 0
	n.stufenzahl = STUFEN
	n.schiffe_bedarf = 1
	n.schiffe_zugeteilt = 1
	return n


## Hängt einen Engpass an Hafen [param hafen] mit den Gründen [param gruende] an das Lagebild und setzt dessen Kaizahl.
static func engpass(l: KiLage, hafen: int, gruende: Array[int], schwere_pm: int, kais: int) -> void:
	var e: KiLage.EngpassLage = KiLage.EngpassLage.new()
	e.hafen = hafen
	e.schwere_pm = schwere_pm
	e.gruende = gruende
	l.engpaesse.append(e)
	l.kais[hafen] = kais
