## Prüft `kai_verlassen` und die Fehlaufrufe von `kai_anfragen` und `kai_freigeben` (Engpass
## Story 010; GDD Regel 5, Edge Case "Fehlaufrufe", AC-13, AC-15; ADR-0005 §8, §13).
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 2


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


var _zeit: ZeitRegister
var _double: EgSrDouble
var _e: Fehlerzaehler


# Quelle eines Schiffs: besitzer · 2^23 + laufnummer (ADR-0005 §2).
func _quelle(besitzer: int, laufnummer: int) -> int:
	return (besitzer << 23) + laufnummer


# Alle Häfen haben einen Kai (Mini-Welt); Schiffe sind über das SR-Double verdrahtet.
func _haus() -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3]:
		haefen.append({
			"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1", "start_kais": "1",
		})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), null, WeltLeser.aus_abschnitt(daten))
	_zeit = ZeitRegister.new()
	haus.lesesichten_setzen(_zeit)
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	_double = EgSrDouble.new()
	var angebot: Dictionary = {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): _double}
	haus.apis_verdrahten(ApiRegister.new(&"engpass", angebot))
	return haus


func _anfragen(haus: Engpass, schiff: int, sekunde: int) -> void:
	_zeit.sekunde = sekunde
	_double.jetzt_s = sekunde
	haus.api().kai_anfragen(schiff, HAFEN)


# Zustand des Paars (Besitzer 1, Hafen 2) als Text, zum Vergleich vor und nach einem Aufruf.
func _stand(haus: Engpass) -> String:
	var p: EngpassZustand.EngpassPaar = haus.zustand().paar(1, HAFEN)
	if p == null:
		return "kein Eintrag"
	var schiffe: Array[int] = []
	for a: EngpassZustand.EngpassAnfrage in p.warteschlange:
		schiffe.append(a.schiff)
	return "belegt=%d stau=%d wartend=%s" % [p.belegt, p.stau_seit, str(schiffe)]


# AC-13: S2 ist der einzige Wartende und verlässt die Warteschlange.
func test_ac13_verlassen_leert_warteschlange() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _quelle(1, 1), T)
	_anfragen(haus, _quelle(1, 2), T + 5)
	haus.api().kai_verlassen(_quelle(1, 2), HAFEN)
	var p: EngpassZustand.EngpassPaar = haus.zustand().paar(1, HAFEN)
	assert_int(p.belegt).is_equal(1)
	assert_bool(p.warteschlange.is_empty()).is_true()
	assert_int(p.stau_seit).is_equal(EngpassZustand.KEINE)
	assert_int(_double.zuweisungen.size()).is_equal(0)
	assert_int(_e.wert).is_equal(0)


# Bleiben andere Wartende, bleibt `stau_seit`; nur das genannte Schiff geht.
func test_verlassen_laesst_andere_wartende_und_stau_seit() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _quelle(1, 1), T)
	_anfragen(haus, _quelle(1, 2), T + 5)
	_anfragen(haus, _quelle(1, 3), T + 9)
	haus.api().kai_verlassen(_quelle(1, 2), HAFEN)
	assert_str(_stand(haus)).is_equal("belegt=1 stau=%d wartend=[%d]" % [T + 5, _quelle(1, 3)])
	assert_int(_e.wert).is_equal(0)


# `kai_verlassen` für ein Schiff, das nicht wartet: Zustand bleibt, E steigt.
func test_verlassen_ohne_wartendes_schiff_ist_fehlaufruf() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _quelle(1, 1), T)
	_anfragen(haus, _quelle(1, 2), T + 5)
	var vorher: String = _stand(haus)
	haus.api().kai_verlassen(_quelle(1, 1), HAFEN)
	haus.api().kai_verlassen(_quelle(1, 9), HAFEN)
	assert_str(_stand(haus)).is_equal(vorher)
	assert_int(_e.wert).is_equal(2)


# Ohne Eintrag: E steigt, es entsteht kein Eintrag.
func test_verlassen_ohne_eintrag_ist_fehlaufruf() -> void:
	var haus: Engpass = _haus()
	haus.api().kai_verlassen(_quelle(1, 1), HAFEN)
	assert_object(haus.zustand().paar(1, HAFEN)).is_null()
	assert_int(_e.wert).is_equal(1)


# Doppelte Anfrage eines wartenden Schiffs: Warteschlange und `stau_seit` bleiben, E steigt.
func test_doppelte_anfrage_eines_wartenden_ist_fehlaufruf() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _quelle(1, 1), T)
	_anfragen(haus, _quelle(1, 2), T + 5)
	var vorher: String = _stand(haus)
	_anfragen(haus, _quelle(1, 2), T + 50)
	assert_str(_stand(haus)).is_equal(vorher)
	assert_int(_e.wert).is_equal(1)


# Freigabe ohne Eintrag: E steigt, es entsteht kein Eintrag.
func test_freigabe_ohne_eintrag_ist_fehlaufruf() -> void:
	var haus: Engpass = _haus()
	haus.api().kai_freigeben(_quelle(1, 1), HAFEN)
	assert_object(haus.zustand().paar(1, HAFEN)).is_null()
	assert_int(_e.wert).is_equal(1)


# Freigabe bei `belegt` 0 mit vorhandenem Eintrag (Abweichung von `start_kais`): `belegt` bleibt 0.
func test_freigabe_bei_belegt_null_ist_fehlaufruf() -> void:
	var haus: Engpass = _haus()
	var p: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p.kais = 2
	haus.zustand().paar_setzen(1, HAFEN, p)
	haus.api().kai_freigeben(_quelle(1, 1), HAFEN)
	assert_int(haus.zustand().paar(1, HAFEN).belegt).is_equal(0)
	assert_int(_e.wert).is_equal(1)


# Doppelte Freigabe desselben Schiffs: die zweite trifft `belegt` 0 und zählt als Fehlaufruf.
func test_doppelte_freigabe_ist_fehlaufruf() -> void:
	var haus: Engpass = _haus()
	var s1: int = _quelle(1, 1)
	_anfragen(haus, s1, T)
	haus.api().kai_freigeben(s1, HAFEN)
	assert_int(_e.wert).is_equal(0)
	haus.api().kai_freigeben(s1, HAFEN)
	assert_object(haus.zustand().paar(1, HAFEN)).is_null()
	assert_int(_e.wert).is_equal(1)


# Freigabe durch ein wartendes Schiff: es ist nicht am Kai; Zustand bleibt, E steigt.
func test_freigabe_eines_wartenden_ist_fehlaufruf() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _quelle(1, 1), T)
	_anfragen(haus, _quelle(1, 2), T + 5)
	var vorher: String = _stand(haus)
	haus.api().kai_freigeben(_quelle(1, 2), HAFEN)
	assert_str(_stand(haus)).is_equal(vorher)
	assert_int(_double.zuweisungen.size()).is_equal(0)
	assert_int(_e.wert).is_equal(1)


# AC-15 (die ohne Schiffszustand erkennbaren Aufrufe): S1 am Kai, S2 wartend; die Aufrufe
# `kai_anfragen(S2)`, `kai_freigeben(S2)`, `kai_verlassen(S1)` ändern nichts, E steigt um 3.
# Offen: `kai_anfragen(S1)` für ein Schiff am Kai (Zustand führt keine Liste, siehe Story-Datei).
func test_ac15_fehlaufrufe_aendern_nichts() -> void:
	var haus: Engpass = _haus()
	var s1: int = _quelle(1, 1)
	var s2: int = _quelle(1, 2)
	_anfragen(haus, s1, T)
	_anfragen(haus, s2, T + 5)
	var vorher: String = _stand(haus)
	_anfragen(haus, s2, T + 10)
	haus.api().kai_freigeben(s2, HAFEN)
	haus.api().kai_verlassen(s1, HAFEN)
	assert_str(_stand(haus)).is_equal(vorher)
	assert_int(_e.wert).is_equal(3)
	assert_int(_double.zuweisungen.size()).is_equal(0)
