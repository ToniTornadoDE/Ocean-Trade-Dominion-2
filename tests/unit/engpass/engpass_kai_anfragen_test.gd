## Prüft `kai_anfragen` (Engpass Story 008; GDD Regeln 2 und 3, AC-10).
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 2
const FREMDER_HAFEN: int = 5


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


var _zeit: ZeitRegister


# Quelle eines Schiffs: besitzer · 2^23 + laufnummer (ADR-0005 §2).
func _quelle(besitzer: int, laufnummer: int) -> int:
	return (besitzer << 23) + laufnummer


# Abschnitt `welt` mit sechs Häfen; Hafen 5 hat zwei Kais, sonst einen.
func _haus() -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3, 4, 5, 6]:
		haefen.append({
			"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1",
			"start_kais": "2" if id == FREMDER_HAFEN else "1",
		})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), null, WeltLeser.aus_abschnitt(daten))
	_zeit = ZeitRegister.new()
	haus.lesesichten_setzen(_zeit)
	return haus


func _anfragen(haus: Engpass, schiff: int, hafen: int, sekunde: int) -> EngpassApi.Antwort:
	_zeit.sekunde = sekunde
	return haus.api().kai_anfragen(schiff, hafen)


# AC-10: Hafen 2 mit 1 Kai; S1 in T, S2 in T + 10, F1 (Besitzer 2) in T + 20.
func test_ac10_am_kai_warten_am_kai() -> void:
	var haus: Engpass = _haus()
	var s1: int = _quelle(1, 1)
	var s2: int = _quelle(1, 2)
	var f1: int = _quelle(2, 1)
	assert_int(_anfragen(haus, s1, HAFEN, T)).is_equal(EngpassApi.Antwort.AM_KAI)
	assert_int(_anfragen(haus, s2, HAFEN, T + 10)).is_equal(EngpassApi.Antwort.WARTEN)
	assert_int(_anfragen(haus, f1, HAFEN, T + 20)).is_equal(EngpassApi.Antwort.AM_KAI)
	var p1: EngpassZustand.EngpassPaar = haus.zustand().paar(1, HAFEN)
	assert_int(p1.belegt).is_equal(1)
	assert_int(p1.warteschlange.size()).is_equal(1)
	assert_int(p1.warteschlange[0].schiff).is_equal(s2)
	assert_int(p1.warteschlange[0].quelle).is_equal(s2)
	assert_int(p1.warteschlange[0].anfrage_t).is_equal(T + 10)
	assert_int(p1.stau_seit).is_equal(T + 10)
	var p2: EngpassZustand.EngpassPaar = haus.zustand().paar(2, HAFEN)
	assert_int(p2.belegt).is_equal(1)
	assert_bool(p2.warteschlange.is_empty()).is_true()
	assert_int(p2.stau_seit).is_equal(EngpassZustand.KEINE)


# Wartet schon ein Schiff, bleibt `stau_seit` beim ersten Wert.
func test_stau_seit_bleibt_beim_ersten_wartenden() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _quelle(1, 1), HAFEN, T)
	_anfragen(haus, _quelle(1, 2), HAFEN, T + 10)
	assert_int(_anfragen(haus, _quelle(1, 3), HAFEN, T + 30)).is_equal(EngpassApi.Antwort.WARTEN)
	var p: EngpassZustand.EngpassPaar = haus.zustand().paar(1, HAFEN)
	assert_int(p.stau_seit).is_equal(T + 10)
	assert_int(p.warteschlange.size()).is_equal(2)
	assert_int(p.warteschlange[1].anfrage_t).is_equal(T + 30)


# Ein fremdes Schiff steht nie in der Warteschlange eines anderen Besitzers.
func test_fremdes_schiff_nie_in_fremder_warteschlange() -> void:
	var haus: Engpass = _haus()
	for lauf: int in [1, 2]:
		assert_int(_anfragen(haus, _quelle(2, lauf), FREMDER_HAFEN, T)).is_equal(EngpassApi.Antwort.AM_KAI)
	assert_int(_anfragen(haus, _quelle(2, 3), FREMDER_HAFEN, T + 1)).is_equal(EngpassApi.Antwort.WARTEN)
	var s1: int = _quelle(1, 1)
	assert_int(_anfragen(haus, s1, FREMDER_HAFEN, T + 2)).is_equal(EngpassApi.Antwort.AM_KAI)
	assert_int(haus.zustand().paar(1, FREMDER_HAFEN).belegt).is_equal(1)
	assert_int(_anfragen(haus, _quelle(1, 2), FREMDER_HAFEN, T + 3)).is_equal(EngpassApi.Antwort.AM_KAI)
	assert_int(_anfragen(haus, _quelle(1, 3), FREMDER_HAFEN, T + 4)).is_equal(EngpassApi.Antwort.WARTEN)
	var p2: EngpassZustand.EngpassPaar = haus.zustand().paar(2, FREMDER_HAFEN)
	assert_int(p2.warteschlange.size()).is_equal(1)
	for a: EngpassZustand.EngpassAnfrage in p2.warteschlange:
		assert_int(Kennungen.besitzer_von(a.quelle)).is_equal(2)
	var p1: EngpassZustand.EngpassPaar = haus.zustand().paar(1, FREMDER_HAFEN)
	for a: EngpassZustand.EngpassAnfrage in p1.warteschlange:
		assert_int(Kennungen.besitzer_von(a.quelle)).is_equal(1)


# Die Zeit kommt aus den Lesesichten des Kerns; ohne sie gilt Sekunde 0.
func test_zeit_aus_lesesichten() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _quelle(1, 1), HAFEN, 5)
	_anfragen(haus, _quelle(1, 2), HAFEN, 777)
	assert_int(haus.zustand().paar(1, HAFEN).warteschlange[0].anfrage_t).is_equal(777)


# Ungültige Schiffe und Häfen ohne Kais ändern den Zustand nicht; ein Fork behält die Warteschlange.
func test_ungueltiger_aufruf_aendert_nichts() -> void:
	var haus: Engpass = _haus()
	var leer: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(leer)
	assert_int(_anfragen(haus, 0, HAFEN, T)).is_equal(EngpassApi.Antwort.WARTEN)
	assert_int(_anfragen(haus, _quelle(1, 1), 99, T)).is_equal(EngpassApi.Antwort.WARTEN)
	assert_int(haus.zustand().paar_anzahl()).is_equal(0)
	var danach: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(danach)
	assert_array(danach.werte()).is_equal(leer.werte())
