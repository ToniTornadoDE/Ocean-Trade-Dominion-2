## Prüft die Alterssicherung (Engpass Story 014; GDD Regel 8, AC-17): Schiffe mit Wartezeit ab
## `stau_dauer_s` gehen vor der Ordnung des Grundsatzes Am Kai, früheste `anfrage_t` zuerst, dann
## kleinere `quelle`.
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 2
const BESITZER: int = 1
const STAU_DAUER_S: int = 21600


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


class DoubleQuelle extends EngpassOrdnung.Quelle:
	var double: EgSrDouble

	func takt_h_von(schiff: int) -> int:
		return double.takt_h_von(schiff)

	func loesch_menge_von(schiff: int, _hafen: int) -> int:
		return double.loesch_menge_von(schiff)


var _zeit: ZeitRegister
var _double: EgSrDouble


func _q(laufnummer: int) -> int:
	return (BESITZER << 23) + laufnummer


func _haus(wahl: StringName) -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3]:
		haefen.append({"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1", "start_kais": "1"})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var regeldaten: EngpassRegeldaten = EngpassRegeldaten.pruefen(STAU_DAUER_S, 600, 60, 1200, 6, 300, 120).regeldaten
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), regeldaten, WeltLeser.aus_abschnitt(daten))
	_zeit = ZeitRegister.new()
	haus.lesesichten_setzen(_zeit)
	haus.fehler_port_setzen(FehlerPort.new(Fehlerzaehler.new()))
	_double = EgSrDouble.new()
	haus.apis_verdrahten(ApiRegister.new(&"engpass", {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): _double}))
	var quelle: DoubleQuelle = DoubleQuelle.new()
	quelle.double = _double
	haus.ordnung_quelle_setzen(quelle)
	var g: EngpassZustand.EngpassGrundsaetze = EngpassZustand.EngpassGrundsaetze.new()
	g.am_kai = wahl
	haus.zustand().grundsaetze_setzen(BESITZER, g)
	return haus


func _anfragen(haus: Engpass, schiff: int, sekunde: int) -> void:
	_zeit.sekunde = sekunde
	_double.jetzt_s = sekunde
	haus.api().kai_anfragen(schiff, HAFEN)


# S9 liegt am Kai; die Schiffe in `daten` (Nummer: [anfrage_t, takt_h, loesch_menge]) warten in Nummernfolge.
func _wartend(wahl: StringName, daten: Dictionary) -> Engpass:
	var haus: Engpass = _haus(wahl)
	_double.schiff_eintragen(_q(9), BESITZER, 3, 1, 0)
	_anfragen(haus, _q(9), T - 100)
	for n: int in daten:
		var d: Array = daten[n]
		_double.schiff_eintragen(_q(n), BESITZER, 1, d[1], d[2])
		_anfragen(haus, _q(n), d[0])
	return haus


func _freigeben(haus: Engpass, sekunde: int) -> void:
	_zeit.sekunde = sekunde
	_double.jetzt_s = sekunde
	haus.api().kai_freigeben(_q(9), HAFEN)


# AC-17 Teil 1: S1 (T, Takt 24) und S2 (T + 3600, Takt 6); bei T + 21599 geht S2, bei T + 21600 S1.
func test_ac17_schwelle_21599_dichter_takt_waehlt_s2() -> void:
	var haus: Engpass = _wartend(&"dichter_takt", {1: [T, 24, 0], 2: [T + 3600, 6, 0]})
	_freigeben(haus, T + 21599)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_q(2)])


func test_ac17_schwelle_21600_alterssicherung_waehlt_s1() -> void:
	var haus: Engpass = _wartend(&"dichter_takt", {1: [T, 24, 0], 2: [T + 3600, 6, 0]})
	_freigeben(haus, T + 21600)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_q(1)])


# AC-17 Teil 2: S1 und S3 mit gleicher `anfrage_t`, beide alt: kleinere `quelle` zuerst.
func test_ac17_gleiche_anfrage_t_kleinere_quelle_zuerst() -> void:
	var haus: Engpass = _wartend(&"dichter_takt", {1: [T, 24, 0], 3: [T, 6, 0]})
	_freigeben(haus, T + 21600)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_q(1)])


# Zweiter AC: alle alt, `wenig_arbeit` wirkt nicht; reine Ankunftsfolge S1, S3, S2.
func test_alle_alt_ist_reine_ankunftsfolge() -> void:
	var haus: Engpass = _wartend(&"wenig_arbeit", {1: [T, 1, 120], 2: [T + 100, 1, 0], 3: [T + 50, 1, 40]})
	var jetzt: int = T + 100 + STAU_DAUER_S
	_freigeben(haus, jetzt)
	var haltend: int = _double.zuweisungen[0].schiff
	for i: int in 2:
		_zeit.sekunde = jetzt + 10 * (i + 1)
		_double.jetzt_s = _zeit.sekunde
		haus.api().kai_freigeben(haltend, HAFEN)
		haltend = _double.zuweisungen[i + 1].schiff
	assert_array(_double.zugewiesene_schiffe()).is_equal([_q(1), _q(3), _q(2)])


# Dritter AC: `ueber_alter` liefert die vorgehenden Schiffe (nach `anfrage_t`, `quelle`) und ändert nichts.
func test_ueber_alter_liefert_menge_ohne_zustandsaenderung() -> void:
	var haus: Engpass = _wartend(&"zuerst_da", {1: [T, 1, 0], 2: [T + 3600, 1, 0], 3: [T, 1, 0]})
	var paar: EngpassZustand.EngpassPaar = haus.zustand().paar(BESITZER, HAFEN)
	var vorher: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(vorher)
	assert_array(haus.ueber_alter(paar, T + 21599)).is_empty()
	assert_array(haus.ueber_alter(paar, T + 21600)).is_equal([_q(1), _q(3)])
	assert_array(haus.ueber_alter(paar, T + 3600 + 21600)).is_equal([_q(1), _q(3), _q(2)])
	var nachher: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(nachher)
	assert_array(nachher.werte()).is_equal(vorher.werte())
