## Prüft die Lesesicht je (Besitzer, Hafen) von Engpass (Engpass Story 019; GDD Regeln 13 und 15,
## States and Transitions, AC-25 Teil Felder, AC-26; ADR-0005 §3).
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 3
const BESITZER: int = 1


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


## Test-Quelle: liefert Linien und wartende Ladung aus festen Werten (Stand des FN-Doubles).
class FesteQuelle extends EngpassPaarSicht.Quelle:
	var wartend: int = 0
	var anlaeufe: Array[EngpassPaarSicht.LinienAnlauf] = []

	func wartend_b(_besitzer: int, _hafen: int) -> int:
		return wartend

	func linien_am_hafen(_besitzer: int, _hafen: int) -> Array[EngpassPaarSicht.LinienAnlauf]:
		return anlaeufe


var _zeit: ZeitRegister
var _quelle: FesteQuelle
var _e: Fehlerzaehler


func _regeldaten() -> EngpassRegeldaten:
	return EngpassRegeldaten.pruefen(21600, 600, 60, 1200, 6, 300, 120).regeldaten


func _schiff(laufnummer: int) -> int:
	return (BESITZER << 23) + laufnummer


# Hafen 3 hat 1 Kai (Mini-Welt).
func _haus() -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3]:
		haefen.append({"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1", "start_kais": "1"})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), _regeldaten(), WeltLeser.aus_abschnitt(daten))
	_zeit = ZeitRegister.new()
	haus.lesesichten_setzen(_zeit)
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	_quelle = FesteQuelle.new()
	haus.sicht_quelle_setzen(_quelle)
	return haus


func _anlauf(besuche: int, takt_s: int, halt_s: int) -> EngpassPaarSicht.LinienAnlauf:
	return EngpassPaarSicht.LinienAnlauf.neu(besuche, takt_s, halt_s)


func _anfragen(haus: Engpass, schiff: int, sekunde: int) -> void:
	_zeit.sekunde = sekunde
	haus.api().kai_anfragen(schiff, HAFEN)


func _stand(haus: Engpass) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# AC-25 Teil Felder.
func test_ac25_felder_aus_dem_beispiel() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _schiff(1), T)
	_anfragen(haus, _schiff(2), T)
	_quelle.wartend = 780
	_quelle.anlaeufe = [_anlauf(2, 21600, 1920)]
	_zeit.sekunde = T + 32400
	var s: EngpassPaarSicht = haus.paar_sicht(BESITZER, HAFEN)
	assert_int(s.kais).is_equal(1)
	assert_int(s.belegt).is_equal(1)
	assert_int(s.stau_seit).is_equal(T)
	assert_int(s.wartend_b).is_equal(780)
	assert_bool(s.bremse_greift).is_true()
	assert_int(s.anlaeufe_tag).is_equal(8)
	assert_int(s.kai_last_pm).is_equal(178)
	assert_int(s.kais_noetig).is_equal(1)
	assert_int(s.gueltig_ab_s).is_equal(T + 32400)
	assert_int(s.snapshot_id).is_equal(-1)
	assert_int(s.lage).is_equal(EngpassPaarSicht.Lage.KAI_ENGPASS)
	assert_int(s.bremse).is_equal(EngpassPaarSicht.Bremse.GEBREMST)


# Mehrere Linien (GDD-Beispiel): 6 Wendelinien mit 2 Besuchen, Takt 6 h, Halt 1920: 48 Anläufe, 1067 ‰, 2 Kais.
func test_ac25_beispiel_knoten_summiert_linien() -> void:
	var haus: Engpass = _haus()
	for i: int in 6:
		_quelle.anlaeufe.append(_anlauf(2, 21600, 1920))
	var s: EngpassPaarSicht = haus.paar_sicht(BESITZER, HAFEN)
	assert_int(s.anlaeufe_tag).is_equal(48)
	assert_int(s.kai_last_pm).is_equal(1067)
	assert_int(s.kais_noetig).is_equal(2)


# Linien mit verschiedenem Halt: die Last ist die Summe der Anlaufzeiten.
func test_unterschiedlicher_halt_je_linie() -> void:
	var haus: Engpass = _haus()
	_quelle.anlaeufe = [_anlauf(1, 28800, 3000), _anlauf(2, 21600, 1920)]
	var s: EngpassPaarSicht = haus.paar_sicht(BESITZER, HAFEN)
	# 3 * 3000 + 8 * 1920 = 24360 s; 24360 * 1000 / 86400 = 281,9
	assert_int(s.anlaeufe_tag).is_equal(11)
	assert_int(s.kai_last_pm).is_equal(282)
	assert_int(s.kais_noetig).is_equal(1)


# AC-26 Lage.
func test_ac26_lage_frei_voll_stau_kai_engpass() -> void:
	var haus: Engpass = _haus()
	assert_int(haus.paar_sicht(BESITZER, HAFEN).lage).is_equal(EngpassPaarSicht.Lage.FREI)
	_anfragen(haus, _schiff(1), T)
	assert_int(haus.paar_sicht(BESITZER, HAFEN).lage).is_equal(EngpassPaarSicht.Lage.VOLL)
	_anfragen(haus, _schiff(2), T)
	_zeit.sekunde = T + 21599
	assert_int(haus.paar_sicht(BESITZER, HAFEN).lage).is_equal(EngpassPaarSicht.Lage.STAU)
	_zeit.sekunde = T + 21600
	assert_int(haus.paar_sicht(BESITZER, HAFEN).lage).is_equal(EngpassPaarSicht.Lage.KAI_ENGPASS)


# AC-26 Bremse.
func test_ac26_bremse_offen_bei_599_gebremst_bei_600() -> void:
	var haus: Engpass = _haus()
	_quelle.wartend = 599
	var s: EngpassPaarSicht = haus.paar_sicht(BESITZER, HAFEN)
	assert_int(s.bremse).is_equal(EngpassPaarSicht.Bremse.OFFEN)
	assert_bool(s.bremse_greift).is_false()
	_quelle.wartend = 600
	s = haus.paar_sicht(BESITZER, HAFEN)
	assert_int(s.bremse).is_equal(EngpassPaarSicht.Bremse.GEBREMST)
	assert_bool(s.bremse_greift).is_true()


# AC-26: Engpass speichert keinen Engpass; Lesen legt keinen Eintrag an.
func test_ac26_lesen_legt_keinen_zustand_an() -> void:
	var haus: Engpass = _haus()
	var vorher: Array = _stand(haus)
	haus.paar_sicht(BESITZER, HAFEN)
	assert_array(_stand(haus)).is_equal(vorher)
	assert_int(haus.zustand().paar_anzahl()).is_equal(0)


# Hafen ohne Kais (unbekannt): keine Last, Lage Frei, keine Teilung durch 0.
func test_unbekannter_hafen_hat_null_kais_und_keine_last() -> void:
	var haus: Engpass = _haus()
	_quelle.anlaeufe = [_anlauf(2, 21600, 1920)]
	var s: EngpassPaarSicht = haus.paar_sicht(BESITZER, 99)
	assert_int(s.kais).is_equal(0)
	assert_int(s.kai_last_pm).is_equal(0)
	assert_int(_e.wert).is_equal(0)


# Ohne Quelle: keine Linien, keine Ladung.
func test_ohne_quelle_sind_linienwerte_null() -> void:
	var haus: Engpass = _haus()
	haus.sicht_quelle_setzen(null)
	var s: EngpassPaarSicht = haus.paar_sicht(BESITZER, HAFEN)
	assert_int(s.anlaeufe_tag).is_equal(0)
	assert_int(s.wartend_b).is_equal(0)
	assert_int(s.kais_noetig).is_equal(0)


# AC dritter Punkt: Schreiben in die Rückgabe ändert nichts; tausend Lesungen lassen P und E gleich.
func test_schreiben_in_die_rueckgabe_aendert_den_zustand_nicht() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _schiff(1), T)
	_anfragen(haus, _schiff(2), T)
	var vorher: Array = _stand(haus)
	var s: EngpassPaarSicht = haus.paar_sicht(BESITZER, HAFEN)
	s.kais = 99
	s.belegt = 99
	s.stau_seit = 5
	s.wartend_b = 5
	assert_array(_stand(haus)).is_equal(vorher)
	var s2: EngpassPaarSicht = haus.paar_sicht(BESITZER, HAFEN)
	assert_int(s2.kais).is_equal(1)
	assert_int(s2.belegt).is_equal(1)
	for i: int in 1000:
		haus.paar_sicht(BESITZER, HAFEN)
	assert_array(_stand(haus)).is_equal(vorher)
	assert_int(_e.wert).is_equal(0)
