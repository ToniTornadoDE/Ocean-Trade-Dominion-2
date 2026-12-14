## Prüft die Lesesicht je Besitzer von Engpass: Grundsätze, Engpassliste mit Gründen und Schwere,
## Gesamtzahl (Engpass Story 021; GDD Regeln 13 und 14, AC-6, AC-25 Teil Gründe; ADR-0005 §3).
extends GdUnitTestSuite

const JETZT: int = 200000
const BESITZER: int = 1
const FREMD: int = 2


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


## Wartende Ladung von b je Hafen aus festen Werten.
class FesteQuelle extends EngpassPaarSicht.Quelle:
	var wartend: Dictionary[int, int] = {}

	func wartend_b(_besitzer: int, hafen: int) -> int:
		return wartend.get(hafen, 0)


var _zeit: ZeitRegister
var _quelle: FesteQuelle
var _e: Fehlerzaehler


func _schiff(besitzer: int, laufnummer: int) -> int:
	return (besitzer << 23) + laufnummer


# Häfen 1 bis 6, je 1 Kai (Mini-Welt).
func _haus() -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3, 4, 5, 6]:
		haefen.append({"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1", "start_kais": "1"})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var regeldaten: EngpassRegeldaten = EngpassRegeldaten.pruefen(21600, 600, 60, 1200, 6, 300, 120).regeldaten
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), regeldaten, WeltLeser.aus_abschnitt(daten))
	_zeit = ZeitRegister.new()
	haus.lesesichten_setzen(_zeit)
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	_quelle = FesteQuelle.new()
	haus.sicht_quelle_setzen(_quelle)
	return haus


func _stand(haus: Engpass) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# Ein Schiff liegt am Kai, ein zweites wartet seit `JETZT - alter_s`.
func _stau(haus: Engpass, besitzer: int, hafen: int, alter_s: int) -> void:
	_zeit.sekunde = 1000
	haus.api().kai_anfragen(_schiff(besitzer, hafen * 10), hafen)
	_zeit.sekunde = JETZT - alter_s
	haus.api().kai_anfragen(_schiff(besitzer, hafen * 10 + 1), hafen)
	_zeit.sekunde = JETZT


func _ac6() -> Engpass:
	var haus: Engpass = _haus()
	_stau(haus, BESITZER, 4, 38880)
	_stau(haus, BESITZER, 3, 32400)
	_stau(haus, BESITZER, 2, 32400)
	_stau(haus, BESITZER, 6, 25920)
	_stau(haus, BESITZER, 1, 21600)
	_stau(haus, FREMD, 5, 50000)
	return haus


func _haefen(s: EngpassBesitzerSicht) -> Array[int]:
	var liste: Array[int] = []
	for eintrag: EngpassBesitzerSicht.Eintrag in s.engpaesse:
		liste.append(eintrag.hafen)
	return liste


# AC-6.
func test_ac6_drei_schwerste_gesamtzahl_fremder_stau_zaehlt_nicht() -> void:
	var haus: Engpass = _ac6()
	var s: EngpassBesitzerSicht = haus.besitzer_sicht(BESITZER)
	assert_array(_haefen(s)).is_equal([4, 2, 3])
	assert_int(s.gesamtzahl).is_equal(5)
	assert_int(s.engpaesse[0].schwere_pm).is_equal(1800)
	assert_int(s.engpaesse[1].schwere_pm).is_equal(1500)
	assert_int(s.gueltig_ab_s).is_equal(JETZT)
	assert_int(s.snapshot_id).is_equal(-1)
	assert_int(haus.besitzer_sicht(FREMD).gesamtzahl).is_equal(1)


# AC-25 Teil Gründe.
func test_ac25_gruende_kai_vor_umstieg_bei_1500_zu_1300() -> void:
	var haus: Engpass = _haus()
	_stau(haus, BESITZER, 3, 32400)
	_quelle.wartend[3] = 780
	var e: EngpassBesitzerSicht.Eintrag = haus.besitzer_sicht(BESITZER).engpaesse[0]
	assert_array(e.gruende).is_equal([EngpassBesitzerSicht.Grund.KAI, EngpassBesitzerSicht.Grund.UMSTIEG])
	assert_array(e.schweren).is_equal([1500, 1300])
	assert_int(e.schwere_pm).is_equal(1500)


func test_ac25_gleiche_schwere_kai_zuerst() -> void:
	var haus: Engpass = _haus()
	_stau(haus, BESITZER, 3, 28080)
	_quelle.wartend[3] = 780
	var e: EngpassBesitzerSicht.Eintrag = haus.besitzer_sicht(BESITZER).engpaesse[0]
	assert_array(e.gruende).is_equal([EngpassBesitzerSicht.Grund.KAI, EngpassBesitzerSicht.Grund.UMSTIEG])
	assert_array(e.schweren).is_equal([1300, 1300])
	assert_int(e.schwere_pm).is_equal(1300)


# Umstieg-Grund ohne Eintrag im Zustand; ein Grund allein.
func test_umstieg_ohne_paar_eintrag_ist_engpass() -> void:
	var haus: Engpass = _haus()
	_quelle.wartend[5] = 600
	var s: EngpassBesitzerSicht = haus.besitzer_sicht(BESITZER)
	assert_array(_haefen(s)).is_equal([5])
	assert_array(s.engpaesse[0].gruende).is_equal([EngpassBesitzerSicht.Grund.UMSTIEG])
	assert_int(s.engpaesse[0].schwere_pm).is_equal(1000)
	_quelle.wartend[5] = 599
	assert_int(haus.besitzer_sicht(BESITZER).gesamtzahl).is_equal(0)


# Kein Engpass unter der Schwelle; Grundsätze mit Standardwahl.
func test_leer_und_grundsaetze() -> void:
	var haus: Engpass = _haus()
	_stau(haus, BESITZER, 3, 21599)
	var s: EngpassBesitzerSicht = haus.besitzer_sicht(BESITZER)
	assert_int(s.gesamtzahl).is_equal(0)
	assert_array(s.engpaesse).is_empty()
	assert_str(String(s.am_kai)).is_equal(String(EngpassZustand.AM_KAI_WAHLEN[0]))
	assert_str(String(s.beim_laden)).is_equal(String(EngpassZustand.BEIM_LADEN_WAHLEN[0]))
	assert_str(String(s.bei_stau)).is_equal(String(EngpassZustand.BEI_STAU_WAHLEN[0]))


# Gleiche Schwere: kleinere Hafenkennung zuerst (bei mehr als engpass_max wird abgeschnitten).
func test_gleiche_schwere_kleinere_hafenkennung_zuerst() -> void:
	var haus: Engpass = _haus()
	_stau(haus, BESITZER, 6, 32400)
	_stau(haus, BESITZER, 2, 32400)
	assert_array(_haefen(haus.besitzer_sicht(BESITZER))).is_equal([2, 6])


# Zeitraffer: der Stand zur gelesenen Zeit.
func test_zeitraffer_liefert_stand_zur_gelesenen_zeit() -> void:
	var haus: Engpass = _haus()
	_stau(haus, BESITZER, 3, 21000)
	assert_int(haus.besitzer_sicht(BESITZER).gesamtzahl).is_equal(0)
	_zeit.sekunde = JETZT + 600
	var s: EngpassBesitzerSicht = haus.besitzer_sicht(BESITZER)
	assert_int(s.gesamtzahl).is_equal(1)
	assert_int(s.gueltig_ab_s).is_equal(JETZT + 600)
	assert_int(s.engpaesse[0].schwere_pm).is_equal(1000)
	_zeit.sekunde = JETZT + 11400
	# Alter 32400 s.
	assert_int(haus.besitzer_sicht(BESITZER).engpaesse[0].schwere_pm).is_equal(1500)


# Lesen ändert nichts: kein Eintrag, kein Zähler.
func test_tausend_lesungen_aendern_nichts() -> void:
	var haus: Engpass = _ac6()
	var vorher: Array = _stand(haus)
	for i: int in 1000:
		haus.besitzer_sicht(BESITZER)
		haus.besitzer_sicht(3)
	assert_array(_stand(haus)).is_equal(vorher)
	assert_int(_e.wert).is_equal(0)
