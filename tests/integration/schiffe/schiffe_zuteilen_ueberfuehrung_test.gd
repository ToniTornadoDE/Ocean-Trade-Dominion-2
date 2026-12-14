## Prüft das Zuteilen mit Überführung und die Ankunft am Wendehafen (Schiffe Story 015, GDD AC-14, AC-15,
## Regeln 4 und 5, ADR-0005 §4 und §8). Aufbau: `S1` (Regeldaten), `W1` (Distanzen), Linie L über die Häfen 1, 2, 3
## (Wendehäfen 1 und 3), `FN-Double`, `EG-Double` mit einem Kai je Hafen und das echte [SchiffeSystem].
extends GdUnitTestSuite

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const SPIELER: int = 1
const L: int = 100
const T: int = 1794200000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"
const KLASSE_H: StringName = &"2"


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit Liniennetz-Lesesicht und der Laufzeit des Tests.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null
	var zeit: int = T

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return zeit


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var register: Register = Register.new()
	var fracht: FrachtDouble = FrachtDouble.new()
	var engpass: EngpassDouble = EngpassDouble.new()
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var naechste_quelle: int = 1000


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	a.haus.fehler_port_setzen(FehlerPort.new(a.e))
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [1, 2, 3]
	netz.zustand().setzen(Linie.new(L, SPIELER, haefen, 1))
	a.register.liniennetz = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten,
			KeineQuelle.new(), {} as Dictionary[int, int], T)
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): LiniennetzFake.new(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): a.fracht,
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): a.engpass,
	}
	a.haus.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	a.haus.nach_laden_ableiten(a.register)
	return a


func _schiff(a: Aufbau, klasse: StringName, hafen: int) -> Schiff:
	var s: Schiff = Schiff.new(a.naechste_quelle, SPIELER, klasse, hafen)
	a.naechste_quelle += 1
	a.haus.zustand().schiff_setzen(s)
	return s


func _setzen(a: Aufbau, soll: int) -> Wirkung:
	var k: Kommando = Kommando.new()
	k.art = &"schiffszahl_setzen"
	k.besitzer = SPIELER
	k.zeitstempel = T
	k.nutzdaten = {"linie": L, "soll": soll}
	return a.haus.kommando_anwenden(k)


func _ankuenfte(a: Aufbau) -> Array[Ereignis]:
	var liste: Array[Ereignis] = []
	for e: Ereignis in a.haus.geplante_ereignisse():
		if e.art == SchiffeSystem.EREIGNIS_ANKUNFT:
			liste.append(e)
	return liste


# AC-14: Ziel und Zeiten der Tabelle. Ziel 3 heißt Richtung `hin` (Ankunft am letzten Hafen), Ziel 1 `zurueck`.
func _ac14(klasse: StringName, hafen: int, ziel_letzter: bool, reise_s: int) -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, klasse, hafen)
	_setzen(a, 1)
	assert_int(s.linie).is_equal(L)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.UEBERFUEHRUNG)
	assert_int(s.t_start).is_equal(T)
	assert_int(s.t_ankunft).is_equal(T + reise_s)
	assert_int(s.ladung_teu()).is_equal(0)
	assert_int(s.hafen).is_equal(hafen)
	assert_int(s.richtung).is_equal(Linie.Richtung.HIN if ziel_letzter else Linie.Richtung.ZURUECK)
	var ankuenfte: Array[Ereignis] = _ankuenfte(a)
	assert_int(ankuenfte.size()).is_equal(1)
	assert_int(ankuenfte[0].zeit).is_equal(T + reise_s)
	assert_int(ankuenfte[0].quelle).is_equal(s.quelle)
	assert_int(ankuenfte[0].nummer).is_equal(0)
	assert_int(s.reisezaehler).is_equal(1)
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(0)
	assert_int(a.e.wert).is_equal(0)


func test_ac14_hafen_4_k_ziel_3() -> void:
	_ac14(KLASSE_K, 4, true, 22500)


func test_ac14_hafen_5_k_ziel_1() -> void:
	_ac14(KLASSE_K, 5, false, 22500)


func test_ac14_hafen_6_h_ziel_1() -> void:
	_ac14(KLASSE_H, 6, false, 6000)


func test_ac14_hafen_2_h_ziel_1() -> void:
	_ac14(KLASSE_H, 2, false, 10000)


# AC-15: Am Wendehafen entsteht keine Reise; `kai_anfragen` genau einmal; freier Kai: Am Kai.
func test_ac15_wendehafen_1_freier_kai_ist_am_kai() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, KLASSE_K, 1)
	_setzen(a, 1)
	assert_int(_ankuenfte(a).size()).is_equal(0)
	assert_int(s.reisezaehler).is_equal(0)
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(1)
	assert_int(a.engpass.protokoll[0]["schiff"] as int).is_equal(s.quelle)
	assert_int(a.engpass.protokoll[0]["hafen"] as int).is_equal(1)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s.richtung).is_equal(Linie.Richtung.ZURUECK)
	assert_int(s.abschnitt).is_equal(0)
	assert_int(a.e.wert).is_equal(0)


# AC-15: Am Wendehafen 3 bei belegtem Kai: Wartet auf Kai, der Zähler `wartezeit_kai_s` zählt das Schiff.
func test_ac15_wendehafen_3_belegter_kai_wartet_und_zaehler_steigt() -> void:
	var a: Aufbau = _bauen()
	a.engpass.kai_anfragen(5, 3)
	var s: Schiff = _schiff(a, KLASSE_K, 3)
	_setzen(a, 1)
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(2)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	assert_int(s.richtung).is_equal(Linie.Richtung.HIN)
	assert_int(s.abschnitt).is_equal(2)
	assert_int(a.haus.zustand().zaehler(SPIELER).n).is_equal(1)
	assert_int(a.haus.zustand().zaehler(SPIELER).t).is_equal(T)
	assert_int(a.e.wert).is_equal(0)


# Erstes Schiff einer Linie: genau ein `linie_bedient(L, ja)`, ein weiteres Schiff keines.
func test_erstes_schiff_ruft_linie_bedient_einmal() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, KLASSE_K, 4)
	_schiff(a, KLASSE_K, 5)
	_schiff(a, KLASSE_K, 6)
	_setzen(a, 2)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(1)
	assert_bool(a.fracht.protokoll[0]["bedient"] as bool).is_true()
	assert_int(a.fracht.protokoll[0]["linie"] as int).is_equal(L)
	_setzen(a, 3)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(1)
	assert_int(_ankuenfte(a).size()).is_equal(3)


# Startzustand: Teilwirkung ohne Kommando; Schiff zugeteilt, `linie_bedient(L, ja)`.
func test_startzustand_teilwirkung_ohne_kommando() -> void:
	var a: Aufbau = _bauen()
	var quelle: int = Kennungen.quelle_bilden(SPIELER, 1)
	assert_bool(SchiffAnlegen.anlegen(a.haus.zustand(), SchiffeFixture.welt_leser(), quelle, SPIELER, 1, 1)).is_true()
	a.haus.schiffszahl_teilwirkung(SPIELER, L, 1)
	assert_int(a.haus.zustand().schiff(quelle).linie).is_equal(L)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(1)
	assert_int(a.e.wert).is_equal(0)


# Das Anwenden wiederholt die Prüfung: ein abgelehntes Kommando ändert nichts und steigt in E.
func test_anwenden_ohne_bestehende_pruefung_aendert_nichts_und_zaehlt_e() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, KLASSE_K, 4)
	_setzen(a, 5)
	assert_int(s.linie).is_equal(0)
	assert_int(a.e.wert).is_equal(1)
	assert_int(a.fracht.protokoll.size()).is_equal(0)


# Rückholen: ein ausscheidendes Schiff der Linie wird vor unzugeteilten gewählt, behält Zustand, Ziel und Reise.
func test_rueckholen_ausscheidendes_schiff_loescht_nur_das_merkmal() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, KLASSE_K, 2)
	s.linie = L
	s.zustand = SchiffZustand.Wert.FAEHRT
	s.ausscheidend = true
	var frei: Schiff = _schiff(a, KLASSE_K, 1)
	_setzen(a, 1)
	assert_bool(s.ausscheidend).is_false()
	assert_int(s.linie).is_equal(L)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.reisezaehler).is_equal(0)
	assert_int(frei.linie).is_equal(Schiff.KEINE_LINIE)
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(0)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(1)
	assert_int(a.e.wert).is_equal(0)
