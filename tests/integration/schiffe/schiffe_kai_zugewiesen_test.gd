## Prüft Löschen, Laden und den Beginn der Liegezeit beim Erhalt des Kais (Schiffe Story 017, GDD Regeln 9 und 10,
## AC-25, AC-35 Zeile 10) und den Austritt aus dem Zähler (Story 016, AC-B1). Aufbau wie in Story 016: Linie L über
## die Häfen 1, 2, 3, `EG-Double` mit einem Kai je Hafen, `FN-Double`, echtes [SchiffeSystem]; der Kern ist nicht beteiligt.
extends GdUnitTestSuite

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const SPIELER: int = 1
const L: int = 100
const T: int = 1794200000
const T_ANKUNFT: int = T + 22500
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"
## Liegezeit aus AC-25: 1200 + 6 · (60 gelöscht + 70 geladen).
const LIEGEZEIT_AC25: int = 1980


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit Liniennetz-Lesesicht und veränderlicher Laufzeit.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null
	var zeit: int = T

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return zeit


## `EG-Double`, der die Tiefe des Aufrufbaums mitzählt: `kai_freigeben` ist Ebene 1, der Rückruf `kai_zugewiesen`
## Ebene 2, jeder Aufruf des Rückrufs an Fracht oder Engpass Ebene 3.
class TiefenEngpass extends EngpassDouble:
	var tiefe: int = 0
	var max_tiefe: int = 0

	func kai_freigeben(schiff: int, hafen: int) -> void:
		tiefe += 1
		max_tiefe = maxi(max_tiefe, tiefe)
		super.kai_freigeben(schiff, hafen)
		tiefe -= 1

	func kai_anfragen(schiff: int, hafen: int) -> Antwort:
		max_tiefe = maxi(max_tiefe, tiefe + 2)
		return super.kai_anfragen(schiff, hafen)


## `FN-Double`, der die Ebene seiner Aufrufe im Baum des [TiefenEngpass] festhält.
class TiefenFracht extends FrachtDouble:
	var engpass: TiefenEngpass = null

	func ladung_holen(hafen: int, linie: int, richtung: Linie.Richtung, frei: int) -> Array[Posten]:
		_ebene()
		return super.ladung_holen(hafen, linie, richtung, frei)

	func ladung_abgeben(hafen: int, posten: Array[Posten]) -> void:
		_ebene()
		super.ladung_abgeben(hafen, posten)

	func _ebene() -> void:
		engpass.max_tiefe = maxi(engpass.max_tiefe, engpass.tiefe + 2)


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var register: Register = Register.new()
	var fracht: FrachtDouble = FrachtDouble.new()
	var engpass: EngpassDouble = EngpassDouble.new()
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var port: FehlerPort


func _bauen(tiefe_messen: bool = false) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	if tiefe_messen:
		var eg: TiefenEngpass = TiefenEngpass.new()
		var fn: TiefenFracht = TiefenFracht.new()
		fn.engpass = eg
		a.engpass = eg
		a.fracht = fn
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	a.port = FehlerPort.new(a.e)
	a.haus.fehler_port_setzen(a.port)
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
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
	a.engpass.schiffe_setzen(a.haus.api())
	return a


# Schiff K in Richtung hin, unterwegs von Hafen 1 nach Hafen 2 (Abschnitt 0), mit den Posten aus AC-25.
func _faehrt(a: Aufbau, quelle: int, hafen: int = 1, abschnitt: int = 0) -> Schiff:
	var s: Schiff = Schiff.new(quelle, SPIELER, KLASSE_K, hafen)
	s.linie = L
	s.richtung = Linie.Richtung.HIN
	s.abschnitt = abschnitt
	s.zustand = SchiffZustand.Wert.FAEHRT
	s.t_start = T
	s.t_ankunft = T_ANKUNFT
	s.posten = [Posten.neu(1, 60, 2), Posten.neu(2, 40, 3)]
	s.reise_vergeben()
	a.haus.zustand().schiff_setzen(s)
	return s


func _ankunft(s: Schiff) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.zeit = T_ANKUNFT
	e.art = SchiffeSystem.EREIGNIS_ANKUNFT
	e.quelle = s.quelle
	e.nummer = s.reisezaehler - 1
	return e


func _kennungen(posten: Array[Posten]) -> Array[int]:
	var k: Array[int] = []
	for p: Posten in posten:
		k.append(p.kennung)
	return k


# AC-25: erst `ladung_abgeben` (60 TEU), dann `ladung_holen(2, L, hin, 80)`, Ladung 110, Liegezeit 1980.
func test_ac25_loescht_dann_laedt_und_plant_das_liegezeitende() -> void:
	var a: Aufbau = _bauen()
	var geliefert: Array[Posten] = [Posten.neu(9, 70, 3)]
	a.fracht.posten_setzen(2, L, Linie.Richtung.HIN, 80, geliefert)
	var s: Schiff = _faehrt(a, 1000)
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(a.fracht.protokoll.size()).is_equal(2)
	assert_str(String(a.fracht.protokoll[0]["aufruf"])).is_equal("ladung_abgeben")
	assert_int(a.fracht.protokoll[0]["hafen"] as int).is_equal(2)
	var abgegeben: Array[Posten] = a.fracht.protokoll[0]["posten"]
	assert_array(_kennungen(abgegeben)).is_equal([1])
	assert_int(abgegeben[0].menge_teu).is_equal(60)
	assert_str(String(a.fracht.protokoll[1]["aufruf"])).is_equal("ladung_holen")
	assert_int(a.fracht.protokoll[1]["frei"] as int).is_equal(80)
	assert_array(_kennungen(s.posten)).is_equal([2, 9])
	assert_int(s.ladung_teu()).is_equal(110)
	assert_int(s.t_abfahrt).is_equal(T_ANKUNFT + LIEGEZEIT_AC25)
	var liste: Array[Ereignis] = a.haus.geplante_ereignisse()
	assert_int(liste.size()).is_equal(1)
	assert_str(String(liste[0].art)).is_equal("liegezeit_ende")
	assert_int(liste[0].zeit).is_equal(T_ANKUNFT + LIEGEZEIT_AC25)
	assert_int(liste[0].quelle).is_equal(1000)
	# Ein später eintreffender Posten führt zu keinem weiteren `ladung_holen`.
	a.register.zeit = T_ANKUNFT + 100
	assert_int(a.haus.geplante_ereignisse().size()).is_equal(1)
	assert_int(a.fracht.anzahl(&"ladung_holen")).is_equal(1)
	assert_int(a.e.wert).is_equal(0)


# Voll beladen: `frei` ist 0, die Anfrage entfällt; nichts zu löschen, kein `ladung_abgeben`.
func test_ohne_freien_platz_entfaellt_ladung_holen() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _faehrt(a, 1000)
	s.posten = [Posten.neu(1, 120, 3)]
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(a.fracht.protokoll.size()).is_equal(0)
	assert_int(s.t_abfahrt).is_equal(T_ANKUNFT + 1200)


# Wendehafen: die Anfrage trägt die Richtung der nächsten Abfahrt (am letzten Hafen zurück).
func test_am_wendehafen_gilt_die_richtung_der_naechsten_abfahrt() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _faehrt(a, 1000, 2, 1)
	s.posten = []
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(s.hafen).is_equal(3)
	assert_int(a.fracht.anzahl(&"ladung_holen")).is_equal(1)
	assert_int(a.fracht.protokoll[0]["richtung"] as int).is_equal(Linie.Richtung.ZURUECK)
	assert_int(a.fracht.protokoll[0]["frei"] as int).is_equal(120)


# Story-AC 2 und AC-35 Zeile 10: wartendes Schiff löscht und lädt erst bei `kai_zugewiesen`; Austritt zählt die Wartezeit.
func test_wartendes_schiff_laedt_erst_bei_der_zuweisung() -> void:
	var a: Aufbau = _bauen()
	a.engpass.kai_anfragen(5, 2)
	var s: Schiff = _faehrt(a, 1000)
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	assert_int(a.fracht.protokoll.size()).is_equal(0)
	a.register.zeit = T_ANKUNFT + 500
	a.engpass.kai_freigeben(5, 2)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(a.fracht.anzahl(&"ladung_abgeben")).is_equal(1)
	assert_int(a.fracht.anzahl(&"ladung_holen")).is_equal(1)
	assert_int(s.t_abfahrt).is_equal(T_ANKUNFT + 500 + 1200 + 6 * 60)
	var z: WartezeitZaehler = a.haus.zustand().zaehler(SPIELER)
	assert_int(z.n).is_equal(0)
	assert_int(z.summe).is_equal(500)
	assert_int(a.e.wert).is_equal(0)


# Story-AC 3: im Rückruf kein weiteres `kai_anfragen`; zwei Wartende erhalten nacheinander je einen Kai.
func test_rueckruf_loest_kein_weiteres_kai_anfragen_aus() -> void:
	var a: Aufbau = _bauen()
	a.engpass.kai_anfragen(5, 2)
	var s1: Schiff = _faehrt(a, 1000)
	var s2: Schiff = _faehrt(a, 1001)
	a.haus.ereignis_behandeln(_ankunft(s1))
	a.haus.ereignis_behandeln(_ankunft(s2))
	a.register.zeit = T_ANKUNFT + 5
	var vorher: int = a.engpass.anzahl(&"kai_anfragen")
	a.engpass.kai_freigeben(5, 2)
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(vorher)
	assert_array(a.engpass.zuweisungen).is_equal([1000])
	assert_int(s1.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	assert_int(a.e.wert).is_equal(0)


# ADR-0005 §8: Tiefe des Aufrufbaums höchstens 4 (kai_freigeben, kai_zugewiesen, Fracht-Aufrufe), kein Wiedereintritt.
func test_rueckruf_haelt_die_tiefengrenze_von_vier_ein() -> void:
	var a: Aufbau = _bauen(true)
	var eg: TiefenEngpass = a.engpass as TiefenEngpass
	eg.kai_anfragen(5, 2)
	var s1: Schiff = _faehrt(a, 1000)
	var s2: Schiff = _faehrt(a, 1001)
	a.haus.ereignis_behandeln(_ankunft(s1))
	a.haus.ereignis_behandeln(_ankunft(s2))
	eg.max_tiefe = 0
	var anfragen: int = eg.anzahl(&"kai_anfragen")
	a.register.zeit = T_ANKUNFT + 5
	eg.kai_freigeben(5, 2)
	assert_int(eg.max_tiefe).is_equal(3)
	assert_int(eg.max_tiefe).is_less_equal(4)
	assert_int(eg.anzahl(&"kai_anfragen")).is_equal(anfragen)
	assert_int(a.fracht.anzahl(&"ladung_holen")).is_equal(1)
	assert_int(eg.tiefe).is_equal(0)


# AC-B1 (Austritt): lehnt der Zähler den Austritt ab (hier `n` 0), meldet Schiffe genau einmal die benannte Art mit
# der `quelle`; E steigt um 1, der Zähler bleibt, das Schiff ist Am Kai.
func test_ablehnung_des_austritts_meldet_einen_fehler() -> void:
	var a: Aufbau = _bauen()
	a.engpass.kai_anfragen(5, 2)
	var s: Schiff = _faehrt(a, 1000)
	a.haus.ereignis_behandeln(_ankunft(s))
	a.haus.zustand().zaehler_setzen(SPIELER, WartezeitZaehler.neu(7, 0, T_ANKUNFT))
	a.register.zeit = T_ANKUNFT + 10
	a.engpass.kai_freigeben(5, 2)
	assert_int(a.e.wert).is_equal(1)
	assert_str(String(a.port.erste_art())).is_equal(String(SchiffeKai.FEHLER_WARTEZEIT_AUSTRITT))
	assert_int(a.port.erster_schluessel()).is_equal(1000)
	var z: WartezeitZaehler = a.haus.zustand().zaehler(SPIELER)
	assert_int(z.summe).is_equal(7)
	assert_int(z.n).is_equal(0)
	assert_int(z.t).is_equal(T_ANKUNFT)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.AM_KAI)


# Eine Zuweisung an ein unbekanntes oder nicht wartendes Schiff ist ein Fehlaufruf ohne Wirkung.
func test_zuweisung_im_falschen_zustand_aendert_nichts_und_zaehlt_e() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _faehrt(a, 1000)
	a.haus.api().kai_zugewiesen(1000)
	a.haus.api().kai_zugewiesen(4242)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(a.fracht.protokoll.size()).is_equal(0)
	assert_int(a.e.wert).is_equal(2)
	assert_str(String(a.port.erste_art())).is_equal(String(SchiffeKai.FEHLER_ZUWEISUNG))
