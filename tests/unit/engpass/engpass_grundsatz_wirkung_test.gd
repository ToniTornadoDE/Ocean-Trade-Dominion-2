## Prüft die Wirkung von `grundsatz_setzen` (Engpass Story 016; GDD Regel 9, AC-19, AC-27 Teil Wirkung;
## ADR-0005 §4, §8: die Wirkung wiederholt die Prüfung).
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 2
const BESITZER: int = 1


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


## Verbindet das `SR-Double` mit der Quelle der Ordnungen (Takt und Lösch-Menge je Schiff).
class DoubleQuelle extends EngpassOrdnung.Quelle:
	var double: EgSrDouble

	func takt_h_von(schiff: int) -> int:
		return double.takt_h_von(schiff)

	func loesch_menge_von(schiff: int, _hafen: int) -> int:
		return double.loesch_menge_von(schiff)


var _zeit: ZeitRegister
var _double: EgSrDouble
var _e: Fehlerzaehler


func _q(laufnummer: int) -> int:
	return (BESITZER << 23) + laufnummer


func _haus() -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3]:
		haefen.append({"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1", "start_kais": "1"})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), null, WeltLeser.aus_abschnitt(daten))
	_zeit = ZeitRegister.new()
	haus.lesesichten_setzen(_zeit)
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	_double = EgSrDouble.new()
	haus.apis_verdrahten(ApiRegister.new(&"engpass", {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): _double}))
	var quelle: DoubleQuelle = DoubleQuelle.new()
	quelle.double = _double
	haus.ordnung_quelle_setzen(quelle)
	return haus


func _kommando(fach: Variant, wahl: Variant, besitzer: int = BESITZER) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = &"grundsatz_setzen"
	k.besitzer = besitzer
	k.nutzdaten = {"fach": fach, "wahl": wahl}
	return k


func _sekunde(haus: Engpass, sekunde: int) -> void:
	_zeit.sekunde = sekunde
	_double.jetzt_s = sekunde


func _anfragen(haus: Engpass, schiff: int, sekunde: int) -> void:
	_sekunde(haus, sekunde)
	haus.api().kai_anfragen(schiff, HAFEN)


func _stand(haus: Engpass) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# AC-19: Freigabe und Kommando fallen in t zusammen; die Freigabe läuft zuerst (Phase 255 danach),
# also gilt die neue Wahl erst bei der nächsten Freigabe.
func test_ac19_gleiche_sekunde_wahl_gilt_erst_danach() -> void:
	var haus: Engpass = _haus()
	_double.schiff_eintragen(_q(1), BESITZER, 1, 6, 0)
	_double.schiff_eintragen(_q(2), BESITZER, 1, 6, 120)
	_double.schiff_eintragen(_q(3), BESITZER, 1, 6, 80)
	_double.schiff_eintragen(_q(4), BESITZER, 1, 6, 0)
	_anfragen(haus, _q(1), T - 100)
	_anfragen(haus, _q(2), T)
	_anfragen(haus, _q(3), T + 10)
	_anfragen(haus, _q(4), T + 20)
	_sekunde(haus, T + 1000)
	haus.api().kai_freigeben(_q(1), HAFEN)
	var zuweisungen_vorher: int = _double.zuweisungen.size()
	var paar_belegt: int = haus.zustand().paar(BESITZER, HAFEN).belegt
	var warten_vorher: int = haus.zustand().paar(BESITZER, HAFEN).warteschlange.size()
	var wirkung: Wirkung = haus.kommando_anwenden(_kommando("am_kai", "wenig_arbeit"))
	assert_object(wirkung).is_not_null()
	assert_array(_double.zugewiesene_schiffe()).is_equal([_q(2)])
	# Die Wirkung berührt weder Zuweisungen noch Kai-Belegung noch Warteschlange.
	assert_int(_double.zuweisungen.size()).is_equal(zuweisungen_vorher)
	assert_int(haus.zustand().paar(BESITZER, HAFEN).belegt).is_equal(paar_belegt)
	assert_int(haus.zustand().paar(BESITZER, HAFEN).warteschlange.size()).is_equal(warten_vorher)
	assert_that(haus.zustand().grundsaetze(BESITZER).am_kai).is_equal(&"wenig_arbeit")
	# Nächste Freigabe: wenig_arbeit wählt S4 (Menge 0) vor S3 (80).
	_sekunde(haus, T + 2000)
	haus.api().kai_freigeben(_q(2), HAFEN)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_q(2), _q(4)])
	assert_int(_e.wert).is_equal(0)


# AC-27 (Teil Wirkung): die Wahl gilt für Besitzer 1; Besitzer 2 bleibt unverändert.
func test_ac27_wahl_gilt_fuer_den_besitzer() -> void:
	var haus: Engpass = _haus()
	haus.zustand().grundsaetze(2).am_kai = &"dichter_takt"
	var k: Kommando = _kommando("bei_stau", "kurz_laden", 1)
	assert_bool(haus.kommando_pruefen(k).angenommen).is_true()
	haus.kommando_anwenden(k)
	assert_that(haus.zustand().grundsaetze(1).bei_stau).is_equal(&"kurz_laden")
	assert_that(haus.zustand().grundsaetze(1).am_kai).is_equal(&"zuerst_da")
	assert_that(haus.zustand().grundsaetze(2).bei_stau).is_equal(&"voll_laden")
	assert_that(haus.zustand().grundsaetze(2).am_kai).is_equal(&"dichter_takt")
	assert_int(_e.wert).is_equal(0)


# Die Wirkung wiederholt die Prüfung: eine abgelehnte Wahl ändert nichts, E steigt.
func test_abgelehnte_wahl_aendert_nichts_und_zaehlt_in_e() -> void:
	var haus: Engpass = _haus()
	var vorher: Array = _stand(haus)
	haus.kommando_anwenden(_kommando("am_kai", "zuerst_da"))
	haus.kommando_anwenden(_kommando("abfahrt", "x"))
	assert_array(_stand(haus)).is_equal(vorher)
	assert_int(_e.wert).is_equal(2)


# Zurück auf den Standard: der Besitzer fällt aus dem Abschnitt, der Zustand ist bitgleich dem neuen.
func test_zurueck_auf_standard_ist_bitgleich_neuer_zustand() -> void:
	var haus: Engpass = _haus()
	var neu: Array = _stand(haus)
	haus.kommando_anwenden(_kommando("am_kai", "dichter_takt"))
	assert_array(_stand(haus)).is_not_equal(neu)
	haus.kommando_anwenden(_kommando("am_kai", "zuerst_da"))
	assert_array(_stand(haus)).is_equal(neu)


# Eine Kopie vorher bleibt unverändert; die Wirkung schreibt nur in das Original.
func test_kopie_bleibt_unveraendert() -> void:
	var haus: Engpass = _haus()
	var kopie: Engpass = haus.kopieren() as Engpass
	var vorher: Array = _stand(kopie)
	haus.kommando_anwenden(_kommando("beim_laden", "direkt"))
	assert_array(_stand(kopie)).is_equal(vorher)


# AC-B1: Nutzdaten-Schlüssel stehen als Konstanten; die Namen sind `fach` und `wahl`
# (das GDD nennt sie noch nicht, offen beim game-designer).
func test_acb1_nutzdaten_schluessel() -> void:
	assert_str(Engpass.NUTZ_FACH).is_equal("fach")
	assert_str(Engpass.NUTZ_WAHL).is_equal("wahl")
	var haus: Engpass = _haus()
	var k: Kommando = Kommando.new()
	k.art = Engpass.ART_GRUNDSATZ_SETZEN
	k.besitzer = BESITZER
	k.nutzdaten = {Engpass.NUTZ_FACH: "am_kai", Engpass.NUTZ_WAHL: "dichter_takt"}
	assert_bool(haus.kommando_pruefen(k).angenommen).is_true()


# AC-B2: ungültiger Besitzer wird abgelehnt; kein Eintrag entsteht, der Zustand bleibt, die Wirkung zählt je Aufruf in E.
func test_acb2_ungueltiger_besitzer() -> void:
	var haus: Engpass = _haus()
	var vorher: Array = _stand(haus)
	for besitzer: int in [0, -1, 256]:
		var k: Kommando = _kommando("am_kai", "dichter_takt", besitzer)
		var e: PruefErgebnis = haus.kommando_pruefen(k)
		assert_bool(e.angenommen).is_false()
		assert_that(e.grund).is_equal(&"besitzer_ungueltig")
		haus.kommando_anwenden(k)
		assert_array(_stand(haus)).is_equal(vorher)
		assert_int(haus.zustand().grundsatz_besitzer().size()).is_equal(0)
	assert_int(_e.wert).is_equal(3)


# AC-B2: die Wirkung legt über `grundsaetze_setzen` an und lässt keinen Standardeintrag zurück.
func test_acb2_kein_standardeintrag_nach_wirkung() -> void:
	var haus: Engpass = _haus()
	haus.kommando_anwenden(_kommando("am_kai", "dichter_takt"))
	haus.kommando_anwenden(_kommando("am_kai", "zuerst_da"))
	assert_int(haus.zustand().grundsatz_besitzer().size()).is_equal(0)
	var kopie: Engpass = haus.kopieren() as Engpass
	assert_array(_stand(kopie)).is_equal(_stand(haus))
