## Prüft den Grundsatz `kurz_laden` im Zusammenspiel mit dem echten [Engpass], dem echten [Fracht] und dem echten
## [SchiffeSystem] (Engpass Story 028; GDD Regel 7 Bei Stau, Formel `kurz_teu`, AC-20, TR-engpass-004).
## Linie L = 1 über die Häfen 1, 2, 3 von Besitzer 1, ein Kai an Hafen 2. Ein Blocker hält den Kai; die Schiffe
## kommen über das Ereignis `ankunft` an und fragen den Kai selbst an. Der Kai geht über `kai_freigeben` oder
## `kais_setzen` an die Wartenden; Engpass ruft `kai_zugewiesen`, Schiffe löscht und lädt über [FrachtApi], Fracht
## fragt `lade_regeln` an der [EngpassApi]. Der Kern ist nicht beteiligt.
extends GdUnitTestSuite

const T: int = EngpassSchiffeAufbau.T
const T_ANKUNFT: int = T + 22500
const L: int = 1
const BESITZER: int = 1
const HAFEN: int = 2
const KLASSE_K: StringName = &"1"
## Quellen: Y (K mit 100 TEU für Hafen 2), S9 (wartet mit leerem Laderaum) und der Blocker, der den Kai hält.
const Y: int = 1 * 8388608 + 1
const S9: int = 1 * 8388608 + 9
const BLOCKER: int = 1 * 8388608 + 5
## Liegezeit nach AC-20: grund_s 1200 + je_teu_s 6 · (100 gelöscht + geladen).
const GRUND_S: int = 1200
const JE_TEU_S: int = 6


# Ein Schiff K, unterwegs von Hafen 1 nach Hafen 2 (Abschnitt 0, hin), mit den gegebenen Posten.
func _faehrt(a: EngpassSchiffeAufbau, quelle: int, posten: Array[Posten]) -> Schiff:
	var s: Schiff = Schiff.new(quelle, BESITZER, KLASSE_K, 1)
	s.linie = L
	s.richtung = Linie.Richtung.HIN
	s.abschnitt = 0
	s.zustand = SchiffZustand.Wert.FAEHRT
	s.t_start = T
	s.t_ankunft = T_ANKUNFT
	s.posten = posten
	s.reise_vergeben()
	a.schiffe.zustand().schiff_setzen(s)
	return s


# Lässt [param s] zur Sekunde [param zeit] am Hafen 2 ankommen; es fragt den Kai selbst an.
func _kommt_an(a: EngpassSchiffeAufbau, s: Schiff, zeit: int) -> void:
	a.register.zeit = zeit
	var e: Ereignis = Ereignis.new()
	e.zeit = zeit
	e.art = SchiffeSystem.EREIGNIS_ANKUNFT
	e.quelle = s.quelle
	e.nummer = s.reisezaehler - 1
	a.schiffe.ereignis_behandeln(e)


# Y mit 100 TEU für Hafen 2 und `menge` TEU ladbarer Fracht von Hafen 2 nach Hafen 3.
func _lage(a: EngpassSchiffeAufbau, menge: int) -> Schiff:
	a.fracht.zustand().ladung_anlegen(2, 3, menge, 0, HAFEN, T)
	assert_int(a.engpass.api().kai_anfragen(BLOCKER, HAFEN)).is_equal(EngpassApi.Antwort.AM_KAI)
	var posten: Array[Posten] = [Posten.neu(1, 100, HAFEN)]
	var y: Schiff = _faehrt(a, Y, posten)
	_kommt_an(a, y, T_ANKUNFT)
	assert_int(y.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	return y


func _wartender(a: EngpassSchiffeAufbau) -> Schiff:
	var s: Schiff = _faehrt(a, S9, [] as Array[Posten])
	_kommt_an(a, s, T_ANKUNFT + 10)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	return s


# Der Blocker gibt den Kai zur Sekunde `zeit` frei.
func _freigeben(a: EngpassSchiffeAufbau, zeit: int) -> void:
	a.register.zeit = zeit
	a.engpass.api().kai_freigeben(BLOCKER, HAFEN)


func _liegezeit(s: Schiff, zeit: int) -> int:
	return s.t_abfahrt - zeit


func _fehlerfrei(a: EngpassSchiffeAufbau) -> void:
	assert_int(a.fehler_e.wert).is_equal(0)
	assert_int(a.fehler_s.wert).is_equal(0)


# AC-20: S9 wartet, `lade_regeln(1, 2)` liefert 60, Y lädt 60 TEU und liegt 2160 s.
func test_ac20_mit_wartendem_lade_regeln_60_laedt_60_liegt_2160() -> void:
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.bauen()
	var y: Schiff = _lage(a, 200)
	var s9: Schiff = _wartender(a)
	assert_int(a.engpass.api().lade_regeln(BESITZER, HAFEN).hoechstmenge_teu).is_equal(60)
	var zeit: int = T_ANKUNFT + 500
	_freigeben(a, zeit)
	assert_int(y.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(y.ladung_teu()).is_equal(60)
	assert_int(_liegezeit(y, zeit)).is_equal(GRUND_S + JE_TEU_S * (100 + 60))
	assert_int(_liegezeit(y, zeit)).is_equal(2160)
	assert_int(s9.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	_fehlerfrei(a)


# AC-20 (ohne Wartenden): Y lädt 120 TEU und liegt 2520 s.
func test_ac20_ohne_wartenden_laedt_120_liegt_2520() -> void:
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.bauen()
	var y: Schiff = _lage(a, 200)
	var zeit: int = T_ANKUNFT + 500
	_freigeben(a, zeit)
	assert_int(y.ladung_teu()).is_equal(120)
	assert_int(_liegezeit(y, zeit)).is_equal(2520)
	_fehlerfrei(a)


# AC-20 (ohne Wartenden), nur 40 TEU Fracht: Y lädt 40 TEU und liegt 2040 s; die Höchstmenge greift nicht.
func test_ac20_ohne_wartenden_bei_40_teu_fracht_laedt_40_liegt_2040() -> void:
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.bauen()
	var y: Schiff = _lage(a, 40)
	var zeit: int = T_ANKUNFT + 500
	_freigeben(a, zeit)
	assert_int(y.ladung_teu()).is_equal(40)
	assert_int(_liegezeit(y, zeit)).is_equal(2040)
	_fehlerfrei(a)


# AC-20 (`voll_laden`): `lade_regeln` liefert `KEINE` trotz Wartendem; Y lädt 120 TEU und liegt 2520 s.
func test_ac20_voll_laden_liefert_keine_hoechstmenge_und_laedt_120() -> void:
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.bauen("voll_laden")
	var y: Schiff = _lage(a, 200)
	_wartender(a)
	assert_int(a.engpass.api().lade_regeln(BESITZER, HAFEN).hoechstmenge_teu).is_equal(LadeRegeln.KEINE)
	var zeit: int = T_ANKUNFT + 500
	_freigeben(a, zeit)
	assert_int(y.ladung_teu()).is_equal(120)
	assert_int(_liegezeit(y, zeit)).is_equal(2520)
	_fehlerfrei(a)


# AC-20 (Erhöhung): `kais_setzen` auf 3 mit zwei Wartenden; Y, zuerst zugewiesen, sieht S9 noch (60 TEU),
# S9 sieht danach keinen Wartenden mehr und lädt den Rest bis zur Kapazität (120 TEU).
func test_ac20_kais_erhoehung_erstes_schiff_sieht_den_zweiten_wartenden() -> void:
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.bauen()
	var y: Schiff = _lage(a, 200)
	var s9: Schiff = _wartender(a)
	var zeit: int = T_ANKUNFT + 500
	a.register.zeit = zeit
	a.engpass.api().kais_setzen(BESITZER, HAFEN, 3)
	assert_int(y.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s9.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(y.ladung_teu()).is_equal(60)
	assert_int(_liegezeit(y, zeit)).is_equal(2160)
	assert_int(s9.ladung_teu()).is_equal(120)
	_fehlerfrei(a)
