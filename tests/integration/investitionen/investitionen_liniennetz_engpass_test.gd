## Investitionen mit dem echten Liniennetz und Takt und dem echten Engpass und Grundsätze (Investitionen Story 015; GDD Regel 11,
## 13, Edge Cases "Linie ohne freies Schiff" und "Kai an einem Hafen ohne eigene Linie"; AC-29, AC-31; erfüllt Liniennetz AC-40).
## Kern, Wirtschaft, Liniennetz, Schiffe, Engpass und Investitionen sind die Produktionsklassen ([EchterKernAufbau]); Uhr, Scheibe
## und Speicher sind Fakes. Kommandos laufen über den Weg des Hosts ([ZwischenstandAblauf]).
##
## Test-Naht für AC-31: Die Warteschlange an Hafen 2 entsteht über die echte [EngpassApi.kai_anfragen] mit Schiffskennungen ohne
## Eintrag in Schiffe. Damit das Zuweisen kein unbekanntes Schiff in Schiffe trifft, verdrahtet der Test den Engpass neu und setzt
## als [SchiffeApi] eine aufzeichnende Hülle ([ZuweisungsHuelle]), die Sekunde und Schiff je `kai_zugewiesen` festhält.
## Die Wirkung `kai_zugewiesen` auf echte Schiffe deckt Engpass Story 028 ab.
##
## Abdeckung von [method EngpassApi.kais_setzen_zuwachs] (zusätzliche Anforderung): Der Test liest den Zuwachs über die echte Api
## in [method test_kais_setzen_zuwachs_der_echten_api_ist_ziel_minus_aktuell]; der Unit-Test steht in tests/unit/engpass/engpass_kais_setzen_zuwachs_test.gd.
extends GdUnitTestSuite

const SPIELER: int = 1
const KLASSE_K: int = 1
const HEIMATHAFEN: int = EchterKernAufbau.HEIMATHAFEN
const HAFEN_REGION_2: int = 3
const REGION_2: int = 2
const REGION_3: int = 3
## Hafen 2 hat in den Weltdaten 1 Kai (`start_kais`).
const HAFEN_KAI: int = 2
const TAG_S: int = 86_400
## Kasse des Falls AC-31.
const KASSE_AC31: int = 10_000_000
## Laufnummern der vier Schiffe an Hafen 2 (hoch, damit sie keine Schiffe des Aufbaus treffen).
const NUMMER_S1: int = 9001
const NUMMER_S2: int = 9002
const NUMMER_S3: int = 9003
const NUMMER_S4: int = 9004

var _a: EchterKernAufbau
var _huelle_sicht: ZuweisungsHuelle


## Aufzeichnende [SchiffeApi] für den Engpass: hält Schiff und Spielsekunde jedes `kai_zugewiesen` fest, sonst ohne Wirkung.
class ZuweisungsHuelle:
	extends SchiffeApi
	## Je Aufruf `[schiff, sekunde]`.
	var zuweisungen: Array[Array] = []
	var _sekunde: Callable

	func _init(sekunde: Callable) -> void:
		_sekunde = sekunde

	func kai_zugewiesen(schiff: int) -> void:
		zuweisungen.append([schiff, _sekunde.call()])

	func takt_geaendert(_linie: int) -> void:
		return

	func linie_aufgeloest(_linie: int) -> void:
		return

	func schiff_anlegen_pruefen(_besitzer: int, _hafen: int, _klasse: int) -> PruefErgebnis:
		return PruefErgebnis.new()

	func schiff_anlegen(_quelle: int, _besitzer: int, _hafen: int, _klasse: int) -> void:
		return

	func schiffe() -> Array[int]:
		var ids: Array[int] = []
		for z: Array in zuweisungen:
			ids.append(z[0] as int)
		return ids


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.abarbeiten()


func after_test() -> void:
	_a = null
	_huelle_sicht = null


# --- Hilfen ---

func _wirtschaft() -> Wirtschaft:
	return _a.system(&"wirtschaft") as Wirtschaft


func _huelle() -> Investitionen:
	return _a.system(&"investitionen") as Investitionen


func _netz() -> Liniennetz:
	return _a.system(&"liniennetz") as Liniennetz


func _engpass() -> Engpass:
	return _a.system(&"engpass") as Engpass


func _kasse_setzen(wert: int) -> void:
	assert_bool(WirtschaftSeams.new(true).kasse_setzen(_wirtschaft().konto(SPIELER), wert)).is_true()


func _kasse() -> int:
	return _wirtschaft().konto(SPIELER).kasse


func _senden(art: StringName, nutzdaten: Dictionary) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = SPIELER
	k.nutzdaten = nutzdaten.duplicate()
	var e: PruefErgebnis = _a.kern.zwischenstand_ablauf().senden(k, _a.kern.spielzeit_s())
	_a.abarbeiten()
	return e


func _angenommen(e: PruefErgebnis) -> PruefErgebnis:
	assert_str(String(e.grund)).is_equal("")
	assert_bool(e.angenommen).is_true()
	return e


func _linie_nutzdaten(haefen: Array[int]) -> Dictionary:
	return Investitionen.linie_nutzdaten(haefen, 0, _huelle().regeldaten().linie_preis())


## Nutzdaten für die Zielzahl [param zahl]; der Kaufpreis ist `kai_preis` mal Zuwachs (Hafen 2 hat 1 Kai).
func _kai_nutzdaten(zahl: int) -> Dictionary:
	var zuwachs: int = zahl - _engpass().kais_von(SPIELER, HAFEN_KAI)
	return Investitionen.kai_nutzdaten(HAFEN_KAI, zahl, _huelle().regeldaten().kai_preis() * zuwachs)


func _linien_von_spieler() -> Array[Linie]:
	var liste: Array[Linie] = []
	for l: Linie in _netz().zustand().linien():
		if l.besitzer == SPIELER and l.status == Linie.Status.AKTIV:
			liste.append(l)
	return liste


func _invest_sicht() -> InvestitionenLesesicht:
	return _a.kern.lesesicht_register().sicht(&"investitionen") as InvestitionenLesesicht


func _netz_sicht() -> LiniennetzLesesicht:
	return _a.kern.lesesicht_register().sicht(&"liniennetz") as LiniennetzLesesicht


func _schiff(nummer: int) -> int:
	return SPIELER * Kennungen.LAUFNUMMERN + nummer


## Verdrahtet den Engpass neu: aufzeichnende Hülle statt der echten [SchiffeApi], Wirtschaft bleibt echt.
func _huelle_verdrahten() -> void:
	_huelle_sicht = ZuweisungsHuelle.new(func() -> int: return _a.kern.spielzeit_s())
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): _huelle_sicht,
		ApiRegister.angebot_schluessel(&"wirtschaft", &"WirtschaftApi"): _wirtschaft().api(),
	}
	_engpass().apis_verdrahten(ApiRegister.new(&"engpass", angebot))


## Hafen 2: S1 am Kai, S2, S3, S4 wartend (in dieser Reihenfolge der Anfragen).
func _warteschlange_aufbauen() -> void:
	_huelle_verdrahten()
	var api: EngpassApi = _engpass().api()
	assert_int(api.kai_anfragen(_schiff(NUMMER_S1), HAFEN_KAI)).is_equal(EngpassApi.Antwort.AM_KAI)
	for nummer: int in [NUMMER_S2, NUMMER_S3, NUMMER_S4]:
		assert_int(api.kai_anfragen(_schiff(nummer), HAFEN_KAI)).is_equal(EngpassApi.Antwort.WARTEN)
		_a.uhr.vorwaerts(1)
		_a.kern.zeit_pruefen()
		_a.abarbeiten()


# --- AC-29: Liniennetz und Takt ---

func test_ac29_neue_linie_ohne_schiffe_ist_aktiv_ohne_abfahrt_in_sieben_tagen() -> void:
	_kasse_setzen(100_000_000)
	_angenommen(_senden(&"region_erschliessen", {Investitionen.NUTZ_REGION: REGION_2}))
	var vorher: Array[int] = []
	for l: Linie in _linien_von_spieler():
		vorher.append(l.quelle)
	var kasse_vorher: int = _kasse()

	var nutz: Dictionary = _linie_nutzdaten([1, HAFEN_REGION_2] as Array[int])
	nutz[KommandoDienst.NUTZ_EINGRIFF] = true
	var e: PruefErgebnis = _angenommen(_senden(&"linie_kaufen", nutz))
	assert_int(e.eingriff_id).is_greater(0)

	var neu: Linie = null
	for l: Linie in _linien_von_spieler():
		if not vorher.has(l.quelle):
			neu = l
	assert_object(neu).is_not_null()
	assert_array(neu.haefen).is_equal([1, HAFEN_REGION_2])
	assert_int(_kasse()).is_equal(kasse_vorher - _huelle().regeldaten().linie_preis())
	var sicht: LiniennetzLesesicht.LinienSicht = _netz_sicht().linie(neu.quelle)
	assert_int(sicht.status).is_equal(Linie.Status.AKTIV)

	_a.live(7 * TAG_S, 3600)

	# Ohne Schiff keine Abfahrt: weder Zeitpunkt noch Zähler der Linie bewegen sich, die Lage bleibt `ohne_schiffe`.
	sicht = _netz_sicht().linie(neu.quelle)
	assert_int(sicht.status).is_equal(Linie.Status.AKTIV)
	assert_int(sicht.lage).is_equal(LageUrteil.Lage.OHNE_SCHIFFE)
	assert_int(sicht.letzte_abfahrt_hin).is_equal(Linie.KEINE)
	assert_int(sicht.letzte_abfahrt_zurueck).is_equal(Linie.KEINE)
	assert_int(_netz().zustand().linie(neu.quelle).zaehler_abfahrt).is_equal(0)
	assert_int(_a.kern.fehler_wert()).is_equal(0)


func test_ac29_zwoelf_aktive_linien_lehnen_den_naechsten_kauf_mit_linien_max_auch_bei_kasse_null_ab() -> void:
	_kasse_setzen(1_000_000_000)
	var max_linien: int = _a.befund.liniennetz_regeldaten.linien_max()
	# Der Spieler hat die Startlinie [1, 2] (GDD AC-22); die übrigen Linien bis zur Grenze kauft der Test über das Kommando, je mit
	# einer anderen Hafenfolge (dieselbe lehnt `linie_doppelt` ab, und diese Prüfung steht vor `linien_max`).
	assert_int(_linien_von_spieler().size()).is_equal(1)
	_angenommen(_senden(&"region_erschliessen", {Investitionen.NUTZ_REGION: REGION_2}))
	_angenommen(_senden(&"region_erschliessen", {Investitionen.NUTZ_REGION: REGION_3}))
	for von: int in range(1, 7):
		for bis: int in range(von + 1, 7):
			if _linien_von_spieler().size() >= max_linien:
				break
			if von == 1 and bis == 2:
				continue
			_angenommen(_senden(&"linie_kaufen", _linie_nutzdaten([von, bis] as Array[int])))
	assert_int(_linien_von_spieler().size()).is_equal(max_linien)
	_kasse_setzen(0)
	var log_vorher: int = _a.kern.lesesicht_port().log_lesen(0, 1000).size()

	var e: PruefErgebnis = _senden(&"linie_kaufen", _linie_nutzdaten([1, 2, 3, 4] as Array[int]))

	assert_bool(e.angenommen).is_false()
	assert_str(String(e.grund)).is_equal("linien_max")
	assert_int(_linien_von_spieler().size()).is_equal(max_linien)
	assert_int(_kasse()).is_equal(0)
	assert_int(_a.kern.lesesicht_port().log_lesen(0, 1000).size()).is_equal(log_vorher)


func test_ac29_kauf_vorpruefen_lehnt_nicht_erschlossenen_hafen_ab_und_es_entsteht_kein_kommando() -> void:
	var log_vorher: int = _a.kern.lesesicht_port().log_lesen(0, 1000).size()
	var kasse_vorher: int = _kasse()
	var linien_vorher: int = _linien_von_spieler().size()
	var k: Kommando = Kommando.new()
	k.art = &"linie_kaufen"
	k.besitzer = SPIELER
	k.nutzdaten = _linie_nutzdaten([1, HAFEN_REGION_2] as Array[int])

	var grund: StringName = _invest_sicht().kauf_vorpruefen(SPIELER, k)

	assert_str(String(grund)).is_equal("hafen_nicht_erschlossen")
	assert_int(_a.kern.lesesicht_port().log_lesen(0, 1000).size()).is_equal(log_vorher)
	assert_int(_kasse()).is_equal(kasse_vorher)
	assert_int(_linien_von_spieler().size()).is_equal(linien_vorher)
	# Nach der Erschließung lässt dieselbe Vorprüfung den Kauf durch.
	_kasse_setzen(100_000_000)
	_angenommen(_senden(&"region_erschliessen", {Investitionen.NUTZ_REGION: REGION_2}))
	assert_str(String(_invest_sicht().kauf_vorpruefen(SPIELER, k))).is_equal("ok")


# --- AC-31: Engpass und Grundsätze ---

func test_ac31_kai_kaufen_weist_wartenden_schiffen_in_derselben_sekunde_kais_zu() -> void:
	_kasse_setzen(KASSE_AC31)
	_warteschlange_aufbauen()
	assert_int(_engpass().kais_von(SPIELER, HAFEN_KAI)).is_equal(1)
	assert_array(_huelle_sicht.zuweisungen).is_empty()
	var t: int = _a.kern.spielzeit_s()

	_angenommen(_senden(&"kai_kaufen", _kai_nutzdaten(3)))

	# S2 und S3 bekommen in t einen Kai, in dieser Reihenfolge; S4 wartet.
	assert_array(_huelle_sicht.schiffe()).is_equal([_schiff(NUMMER_S2), _schiff(NUMMER_S3)])
	for z: Array in _huelle_sicht.zuweisungen:
		assert_int(z[1] as int).is_equal(t)
	var paar: EngpassPaarSicht = _engpass().paar_sicht(SPIELER, HAFEN_KAI)
	assert_int(paar.kais).is_equal(3)
	assert_int(paar.belegt).is_equal(3)
	assert_array(paar.warteschlange).is_equal([_schiff(NUMMER_S4)])
	assert_int(_engpass().kais_von(SPIELER, HAFEN_KAI)).is_equal(3)
	var preis_zwei_kais: int = 2 * _huelle().regeldaten().kai_preis()
	assert_int(_kasse()).is_equal(KASSE_AC31 - preis_zwei_kais)
	# `kasse` 4 000 000 des GDD: Ausgang minus Preis für zwei Kais.
	assert_int(_kasse()).is_equal(KASSE_AC31 - 2 * _huelle().regeldaten().kai_preis())
	# Die Lesesicht von Engpass zeigt 3 Kais.
	var sicht: EngpassPaarSicht = (_a.kern.lesesicht_register().sicht(&"engpass") as EngpassRegisterLesesicht).paar_sicht(SPIELER, HAFEN_KAI)
	assert_int(sicht.kais).is_equal(3)
	assert_int(sicht.belegt).is_equal(3)
	assert_int(_a.kern.fehler_wert()).is_equal(0)


# --- Zusatz: EngpassApi.kais_setzen_zuwachs ---

func test_kais_setzen_zuwachs_der_echten_api_ist_ziel_minus_aktuell() -> void:
	var api: EngpassApi = _engpass().api()
	assert_int(_engpass().kais_von(SPIELER, HAFEN_KAI)).is_equal(1)
	assert_int(api.kais_setzen_zuwachs(SPIELER, HAFEN_KAI, 3)).is_equal(2)
	assert_int(api.kais_setzen_zuwachs(SPIELER, HAFEN_KAI, 1)).is_equal(0)
	# Rückbau: negativer Zuwachs mit Vorzeichen.
	api.kais_setzen(SPIELER, HAFEN_KAI, 3)
	assert_int(api.kais_setzen_zuwachs(SPIELER, HAFEN_KAI, 1)).is_equal(-2)
	# Wirkungsfrei: die Zahl bleibt.
	assert_int(_engpass().kais_von(SPIELER, HAFEN_KAI)).is_equal(3)
	assert_int(_a.kern.fehler_wert()).is_equal(0)
