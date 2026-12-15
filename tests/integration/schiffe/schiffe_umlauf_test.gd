## Prüft den Umlauf über die ganze Linie (Schiffe Story 021, GDD Regeln 8 bis 12, AC-16, AC-23, AC-26).
## Aufbau wie in Story 019: Linie L über die Häfen 1, 2, 3, `EG-Double` mit einem Kai je Hafen, `FN-Double`
## ohne Ladung, ein Liniennetz-Fake (Abfahrt sofort) und das echte [SchiffeSystem]. Ein Treiber arbeitet die
## geplanten Ereignisse nach (Zeit, Phase) ab: `liegezeit_ende` 20, `abfahrt` 30, `ankunft` 40. Die Zeiten kommen aus
## [UmlaufZeitleiste], nicht aus Literalen.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = 100
const T: int = 1794200000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"
const KLASSE_H: StringName = &"2"


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null
	var zeit: int = T

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return zeit


## Liniennetz-Fake: Abfahrt sofort (`letzte_abfahrt` -1 in beiden Richtungen), zeichnet alle Aufrufe auf.
class ReservierFake extends "res://tests/fixtures/schiffe/liniennetz_api_fake.gd":
	var reservierungen: Array[Dictionary] = []
	var erfolge: Array[Dictionary] = []

	func abfahrt_erfolgt(linie: int, richtung: Linie.Richtung, t_jetzt: int) -> void:
		erfolge.append({"linie": linie, "richtung": richtung, "t": t_jetzt})

	func abfahrt_reservieren(linie: int, richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
		reservierungen.append({"linie": linie, "richtung": richtung, "t_bereit": t_bereit})
		var r: Reservierung = Reservierung.new()
		r.t_abfahrt = t_bereit
		return r


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var register: Register = Register.new()
	var fracht: FrachtDouble = FrachtDouble.new()
	var engpass: EngpassDouble = EngpassDouble.new()
	var netz: ReservierFake = ReservierFake.new()
	var e: Fehlerzaehler = Fehlerzaehler.new()
	## Jede behandelte Ereignisart mit Zeit und Quelle, in Laufreihenfolge.
	var lauf: Array[Dictionary] = []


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
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): a.netz,
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): a.fracht,
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): a.engpass,
	}
	a.haus.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	a.haus.nach_laden_ableiten(a.register)
	a.engpass.schiffe_setzen(a.haus.api())
	return a


func _zuteilen(a: Aufbau, klasse: StringName, hafen: int) -> Schiff:
	var s: Schiff = Schiff.new(1000, SPIELER, klasse, hafen)
	a.haus.zustand().schiff_setzen(s)
	var k: Kommando = Kommando.new()
	k.art = &"schiffszahl_setzen"
	k.besitzer = SPIELER
	k.zeitstempel = T
	k.nutzdaten = {"linie": L, "soll": 1}
	a.haus.kommando_anwenden(k)
	return s


func _phase(art: StringName) -> int:
	if art == SchiffeSystem.EREIGNIS_LIEGEZEIT_ENDE:
		return UmlaufZeitleiste.PHASE_LIEGEZEIT_ENDE
	if art == SchiffeSystem.EREIGNIS_ABFAHRT:
		return UmlaufZeitleiste.PHASE_ABFAHRT
	return UmlaufZeitleiste.PHASE_ANKUNFT


## Arbeitet geplante Ereignisse in (Zeit, Phase)-Reihenfolge ab, bis keines mehr bis `bis` (inklusive) fällig ist.
func _laufen(a: Aufbau, bis: int) -> void:
	for _schritt: int in 50:
		var naechstes: Ereignis = null
		for e: Ereignis in a.haus.geplante_ereignisse():
			if e.zeit > bis:
				continue
			if naechstes == null or e.zeit < naechstes.zeit \
					or (e.zeit == naechstes.zeit and _phase(e.art) < _phase(naechstes.art)):
				naechstes = e
		if naechstes == null:
			return
		a.register.zeit = naechstes.zeit
		a.lauf.append({"art": naechstes.art, "zeit": naechstes.zeit, "quelle": naechstes.quelle, "nummer": naechstes.nummer})
		a.haus.ereignis_behandeln(naechstes)
	fail("Treiber ohne Ende")


func _zeiten(a: Aufbau, art: StringName) -> Array[int]:
	var z: Array[int] = []
	for l: Dictionary in a.lauf:
		if l["art"] == art:
			z.append((l["zeit"] as int) - T)
	return z


func _anzahl_ereignisse(a: Aufbau, art: StringName) -> int:
	return _zeiten(a, art).size()


# AC-23: Zeitleiste, Zählung 5/5/4 und Kennungen.
func test_ac23_zeitleiste_und_zaehlung_ueber_den_umlauf() -> void:
	var a: Aufbau = _bauen()
	var p: Dictionary = UmlaufZeitleiste.punkte()
	var s: Schiff = _zuteilen(a, KLASSE_K, 1)
	_laufen(a, T + (p["ende_5"] as int))
	assert_array(_zeiten(a, SchiffeSystem.EREIGNIS_LIEGEZEIT_ENDE)).is_equal([
		p["ende_1"], p["ende_2"], p["ende_3"], p["ende_4"], p["ende_5"]])
	assert_array(_zeiten(a, SchiffeSystem.EREIGNIS_ABFAHRT)).is_equal([
		p["ende_1"], p["ende_2"], p["ende_3"], p["ende_4"], p["ende_5"]])
	assert_array(_zeiten(a, SchiffeSystem.EREIGNIS_ANKUNFT)).is_equal([
		p["ankunft_1"], p["ankunft_2"], p["ankunft_3"], p["ankunft_4"]])
	assert_int(_anzahl_ereignisse(a, SchiffeSystem.EREIGNIS_LIEGEZEIT_ENDE)).is_equal(5)
	assert_int(_anzahl_ereignisse(a, SchiffeSystem.EREIGNIS_ABFAHRT)).is_equal(5)
	assert_int(_anzahl_ereignisse(a, SchiffeSystem.EREIGNIS_ANKUNFT)).is_equal(4)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.t_ankunft).is_equal(T + (p["t_ankunft_letzt"] as int))
	assert_int(s.richtung).is_equal(Linie.Richtung.HIN)
	assert_int(s.reisezaehler).is_equal(5)
	assert_int(s.abschnitt).is_equal(0)
	# Zwischen den beiden Abfahrten aus Hafen 1 liegen 94800 s.
	assert_int((p["ende_5"] as int) - (p["ende_1"] as int)).is_equal(94800)
	assert_int(a.e.wert).is_equal(0)


# AC-23: Reservierungen `hin` (Hafen 1), `zurueck` (Hafen 3), `hin` (Hafen 1) zu den Zeiten der Tabelle.
func test_ac23_reservierungen_in_richtung_und_zeit() -> void:
	var a: Aufbau = _bauen()
	var p: Dictionary = UmlaufZeitleiste.punkte()
	_zuteilen(a, KLASSE_K, 1)
	_laufen(a, T + (p["ende_5"] as int))
	var r: Array[Dictionary] = a.netz.reservierungen
	assert_int(r.size()).is_equal(3)
	assert_int(r[0]["richtung"] as int).is_equal(Linie.Richtung.HIN)
	assert_int(r[0]["t_bereit"] as int).is_equal(T + (p["ende_1"] as int))
	assert_int(r[1]["richtung"] as int).is_equal(Linie.Richtung.ZURUECK)
	assert_int(r[1]["t_bereit"] as int).is_equal(T + (p["ende_3"] as int))
	assert_int(r[2]["richtung"] as int).is_equal(Linie.Richtung.HIN)
	assert_int(r[2]["t_bereit"] as int).is_equal(T + (p["ende_5"] as int))


# AC-23: Kennungen der Reisen (quelle, 0) bis (quelle, 4): die Nummern der behandelten `ankunft`-Ereignisse
# zählen von 0; die fünfte Reise trägt die Nummer 4.
func test_ac23_reisekennungen_zaehlen_von_0_bis_4() -> void:
	var a: Aufbau = _bauen()
	var p: Dictionary = UmlaufZeitleiste.punkte()
	var s: Schiff = _zuteilen(a, KLASSE_K, 1)
	var nummern: Array[int] = []
	_laufen(a, T + (p["ende_5"] as int))
	for l: Dictionary in a.lauf:
		if l["art"] == SchiffeSystem.EREIGNIS_ANKUNFT:
			assert_int(l["quelle"] as int).is_equal(s.quelle)
			nummern.append(l["nummer"] as int)
	assert_array(nummern).is_equal([0, 1, 2, 3])
	nummern.clear()
	for e: Ereignis in a.haus.geplante_ereignisse():
		if e.art == SchiffeSystem.EREIGNIS_ANKUNFT:
			nummern.append(e.nummer)
	assert_array(nummern).is_equal([4])
	assert_int(s.reisezaehler).is_equal(5)


# AC-26: je 3 `abfahrt_reservieren` und `abfahrt_erfolgt`, keines an Hafen 2 (Zwischenhafen).
func test_ac26_je_drei_reservierungen_und_erfolge_keines_am_zwischenhafen() -> void:
	var a: Aufbau = _bauen()
	var p: Dictionary = UmlaufZeitleiste.punkte()
	_zuteilen(a, KLASSE_K, 1)
	_laufen(a, T + (p["ende_5"] as int))
	assert_int(a.netz.reservierungen.size()).is_equal(3)
	assert_int(a.netz.erfolge.size()).is_equal(3)
	var zwischen: Array[int] = [
		T + (p["ende_2"] as int), T + (p["ende_4"] as int)]
	for er: Dictionary in a.netz.erfolge:
		assert_bool(zwischen.has(er["t"] as int)).is_false()
	for re: Dictionary in a.netz.reservierungen:
		assert_bool(zwischen.has(re["t_bereit"] as int)).is_false()
	assert_int(a.e.wert).is_equal(0)


# AC-16: H von Hafen 6, zugeteilt in T: Ankunft T + 6000, Liegezeit bis T + 7200, Reservierung `hin`,
# Ablegen nach Hafen 2, `t_ankunft` T + 17200.
func test_ac16_h_von_hafen_6_reserviert_hin_und_faehrt_nach_hafen_2() -> void:
	var a: Aufbau = _bauen()
	var h: int = UmlaufZeitleiste.SEKUNDEN_JE_SM_H
	var s: Schiff = _zuteilen(a, KLASSE_H, 6)
	var an: int = UmlaufZeitleiste.reise_s(6, 1, h)
	var ende: int = an + UmlaufZeitleiste.liegezeit_s()
	assert_int(s.t_ankunft).is_equal(T + an)
	_laufen(a, T + ende)
	assert_int(a.netz.reservierungen.size()).is_equal(1)
	assert_int(a.netz.reservierungen[0]["richtung"] as int).is_equal(Linie.Richtung.HIN)
	assert_int(a.netz.reservierungen[0]["t_bereit"] as int).is_equal(T + ende)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.t_start).is_equal(T + ende)
	assert_int(s.t_ankunft).is_equal(T + ende + UmlaufZeitleiste.reise_s(1, 2, h))
	assert_int(a.e.wert).is_equal(0)


# AC-16: K von Hafen 4, Ankunft T + 22500 an Hafen 3, Liegezeit bis T + 23700, Reservierung `zurueck`,
# Ablegen nach Hafen 2, `t_ankunft` T + 53700.
func test_ac16_k_von_hafen_4_reserviert_zurueck_und_faehrt_nach_hafen_2() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _zuteilen(a, KLASSE_K, 4)
	var an: int = UmlaufZeitleiste.reise_s(4, 3)
	var ende: int = an + UmlaufZeitleiste.liegezeit_s()
	assert_int(s.t_ankunft).is_equal(T + an)
	_laufen(a, T + ende)
	assert_int(a.netz.reservierungen.size()).is_equal(1)
	assert_int(a.netz.reservierungen[0]["richtung"] as int).is_equal(Linie.Richtung.ZURUECK)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.richtung).is_equal(Linie.Richtung.ZURUECK)
	assert_int(s.t_ankunft).is_equal(T + ende + UmlaufZeitleiste.reise_s(3, 2))
	assert_int(a.e.wert).is_equal(0)
