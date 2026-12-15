## Prüft das Anwenden beim Senken (Schiffe Story 022, GDD Regeln 4, 6, 7, 15, 19, AC-18 Teil 1, AC-30, AC-32 Teil 2):
## Schiffe in Wartet auf Abfahrt und Wartet auf Kai sind sofort unzugeteilt, `kai_verlassen` für die Warteschlange,
## Ladung geht über `ladung_zurueck` an den aktuellen Hafen, `abfahrt_storniert` einmal je Richtung, `linie_bedient(nein)`
## bei 0. Aufbau wie in Story 021 mit einem Liniennetz-Fake, der `abfahrt_storniert` aufzeichnet.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = 100
const T: int = 1794095000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"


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


## Liniennetz-Fake: zeichnet Reservierungen, Erfolge und Stornos auf.
class ReservierFake extends "res://tests/fixtures/schiffe/liniennetz_api_fake.gd":
	var reservierungen: Array[Dictionary] = []
	var erfolge: Array[Dictionary] = []

	func abfahrt_erfolgt(linie: int, richtung: Linie.Richtung, t_jetzt: int) -> void:
		erfolge.append({"linie": linie, "richtung": richtung, "t": t_jetzt})

	var stornos: Array[Dictionary] = []
	## Zeiten, die `abfahrt_storniert` liefert; leer heißt: keine Übernahme.
	var zeiten: Array[int] = []

	func abfahrt_storniert(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]:
		stornos.append({"linie": linie, "richtung": richtung, "n": n, "t": t_jetzt})
		return zeiten.duplicate()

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


func _schiff(a: Aufbau, quelle: int, zustand: SchiffZustand.Wert, t_abfahrt: int = Linie.KEINE) -> Schiff:
	var s: Schiff = Schiff.new(quelle, SPIELER, KLASSE_K, 1, Linie.Richtung.HIN)
	s.linie = L
	s.zustand = zustand
	s.t_abfahrt = t_abfahrt
	s.planungsnummer = 3
	a.haus.zustand().schiff_setzen(s)
	return s


func _setzen(a: Aufbau, soll: int) -> void:
	var k: Kommando = Kommando.new()
	k.art = &"schiffszahl_setzen"
	k.besitzer = SPIELER
	k.zeitstempel = T
	k.nutzdaten = {"linie": L, "soll": soll}
	a.haus.kommando_anwenden(k)


func _posten(teu: int) -> Array[Posten]:
	var p: Posten = Posten.new()
	p.kennung = 1
	p.menge_teu = teu
	p.ausstieg_hafen = 2
	var liste: Array[Posten] = [p]
	return liste


# AC-18 Teil 1: S4 Wartet auf Kai, S5 und S6 Wartet auf Abfahrt, `soll` 0: alle sofort unzugeteilt, `kai_verlassen` einmal (S4).
func test_ac18_senken_auf_null_macht_alle_unzugeteilt_und_ruft_kai_verlassen_einmal() -> void:
	var a: Aufbau = _bauen()
	a.engpass.kai_anfragen(9, 1)
	var s4: Schiff = _schiff(a, 4, SchiffZustand.Wert.WARTET_AUF_KAI)
	a.engpass.kai_anfragen(4, 1)
	WartezeitZaehler.eintritt(a.haus.zustand(), SPIELER, T - 100)
	var s5: Schiff = _schiff(a, 5, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T + 43200)
	var s6: Schiff = _schiff(a, 6, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T + 21600)
	a.engpass.protokoll.clear()
	_setzen(a, 0)
	for s: Schiff in [s4, s5, s6]:
		assert_int(s.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
		assert_int(s.linie).is_equal(Schiff.KEINE_LINIE)
	assert_int(a.engpass.anzahl(&"kai_verlassen")).is_equal(1)
	assert_int(a.engpass.protokoll[0]["schiff"] as int).is_equal(4)
	assert_int(a.engpass.protokoll[0]["hafen"] as int).is_equal(1)
	assert_int(a.haus.zustand().zaehler(SPIELER).n).is_equal(0)
	assert_int(a.e.wert).is_equal(0)


# AC-32 Teil 2: 80 TEU, Wartet auf Abfahrt: im selben Schritt `ladung_zurueck` an Hafen 1, `ladung_teu` 0.
func test_ac32_wartet_auf_abfahrt_gibt_ladung_zurueck() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, 5, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T + 21600)
	s.posten = _posten(80)
	_setzen(a, 0)
	assert_int(s.ladung_teu()).is_equal(0)
	assert_int(a.fracht.anzahl(&"ladung_zurueck")).is_equal(1)
	var eintrag: Dictionary = a.fracht.protokoll[0]
	assert_int(eintrag["hafen"] as int).is_equal(1)
	assert_int((eintrag["posten"] as Array[Posten])[0].menge_teu).is_equal(80)
	assert_int(a.e.wert).is_equal(0)


# AC-32 Teil 2: dasselbe für Wartet auf Kai.
func test_ac32_wartet_auf_kai_gibt_ladung_zurueck() -> void:
	var a: Aufbau = _bauen()
	a.engpass.kai_anfragen(9, 1)
	var s: Schiff = _schiff(a, 4, SchiffZustand.Wert.WARTET_AUF_KAI)
	a.engpass.kai_anfragen(4, 1)
	WartezeitZaehler.eintritt(a.haus.zustand(), SPIELER, T - 50)
	s.posten = _posten(80)
	_setzen(a, 0)
	assert_int(s.ladung_teu()).is_equal(0)
	assert_int(a.fracht.anzahl(&"ladung_zurueck")).is_equal(1)
	assert_int(a.fracht.protokoll[0]["hafen"] as int).is_equal(1)
	assert_int(a.e.wert).is_equal(0)


# `schiffe_zugeteilt` fällt von 1 auf 0: genau ein `linie_bedient(L, nein)`; bei 2 auf 1 keines.
func test_zugeteilt_faellt_auf_null_ruft_linie_bedient_nein_einmal() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, 5, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T + 21600)
	_schiff(a, 6, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T + 43200)
	_setzen(a, 1)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(0)
	_setzen(a, 0)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(1)
	assert_int(a.fracht.protokoll[0]["linie"] as int).is_equal(L)
	assert_bool(a.fracht.protokoll[0]["bedient"] as bool).is_false()


# AC-30 (Teil 022): S2 (späteste Zeit) wird unzugeteilt, `abfahrt_storniert(L, hin, 1)` genau einmal im selben Schritt,
# S1 behält seine Zeit und legt genau einmal ab, das alte Ereignis von S2 tut nichts, E bleibt 0.
func test_ac30_senken_um_eins_storniert_einmal_und_s2_altes_ereignis_tut_nichts() -> void:
	var a: Aufbau = _bauen()
	var s1: Schiff = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794111600)
	var s2: Schiff = _schiff(a, 2, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794133200)
	var altes: Ereignis = null
	for e: Ereignis in a.haus.geplante_ereignisse():
		if e.quelle == s2.quelle:
			altes = e
	assert_object(altes).is_not_null()
	_setzen(a, 1)
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_int(s1.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(s1.t_abfahrt).is_equal(1794111600)
	assert_int(a.netz.stornos.size()).is_equal(1)
	assert_int(a.netz.stornos[0]["linie"] as int).is_equal(L)
	assert_int(a.netz.stornos[0]["richtung"] as int).is_equal(Linie.Richtung.HIN)
	assert_int(a.netz.stornos[0]["n"] as int).is_equal(1)
	assert_int(a.netz.stornos[0]["t"] as int).is_equal(T)
	a.haus.ereignis_behandeln(altes)
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_int(a.netz.erfolge.size()).is_equal(0)
	var liste: Array[Ereignis] = a.haus.geplante_ereignisse()
	assert_int(liste.size()).is_equal(1)
	assert_int(liste[0].quelle).is_equal(s1.quelle)
	a.register.zeit = liste[0].zeit
	a.haus.ereignis_behandeln(liste[0])
	assert_int(s1.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(a.netz.erfolge.size()).is_equal(1)
	assert_int(a.e.wert).is_equal(0)


# AC-30 (Teil Übernahme, Story 025): S2 geht, `abfahrt_storniert` liefert zwei Zeiten; S1 und S3 übernehmen sie in der
# Reihenfolge `t_abfahrt`, `quelle` mit erhöhter `planungsnummer`; das alte Ereignis von S1 tut nichts, das neue legt einmal ab.
func test_ac30_uebernahme_der_zeiten_aus_abfahrt_storniert() -> void:
	var a: Aufbau = _bauen()
	var s3: Schiff = _schiff(a, 3, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794122000)
	var s1: Schiff = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794111600)
	var s2: Schiff = _schiff(a, 2, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794133200)
	var altes: Ereignis = null
	for e: Ereignis in a.haus.geplante_ereignisse():
		if e.quelle == s1.quelle:
			altes = e
	a.netz.zeiten = [1794105600, 1794127200]
	_setzen(a, 2)
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_int(s1.t_abfahrt).is_equal(1794105600)
	assert_int(s3.t_abfahrt).is_equal(1794127200)
	assert_int(s1.planungsnummer).is_equal(4)
	assert_int(s3.planungsnummer).is_equal(4)
	a.haus.ereignis_behandeln(altes)
	assert_int(s1.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(a.netz.erfolge.size()).is_equal(0)
	for e: Ereignis in a.haus.geplante_ereignisse():
		if e.quelle == s1.quelle:
			a.register.zeit = e.zeit
			a.haus.ereignis_behandeln(e)
	assert_int(s1.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(a.netz.erfolge.size()).is_equal(1)
	assert_int(a.e.wert).is_equal(0)


# Eine Lieferung mit falscher Länge wird nicht übernommen und als Fehler gemeldet.
func test_ac30_lieferung_falscher_laenge_aendert_nichts_und_meldet_fehler() -> void:
	var a: Aufbau = _bauen()
	var s1: Schiff = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794111600)
	_schiff(a, 2, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794133200)
	a.netz.zeiten = [1794105600, 1794127200]
	_setzen(a, 1)
	assert_int(s1.t_abfahrt).is_equal(1794111600)
	assert_int(s1.planungsnummer).is_equal(3)
	assert_int(a.e.wert).is_greater(0)


# Wer nur aus Wartet auf Kai geht, löst keinen Storno aus (keine reservierte Abfahrt).
func test_wartet_auf_kai_allein_ruft_kein_abfahrt_storniert() -> void:
	var a: Aufbau = _bauen()
	a.engpass.kai_anfragen(9, 1)
	_schiff(a, 4, SchiffZustand.Wert.WARTET_AUF_KAI)
	a.engpass.kai_anfragen(4, 1)
	WartezeitZaehler.eintritt(a.haus.zustand(), SPIELER, T - 10)
	_setzen(a, 0)
	assert_int(a.netz.stornos.size()).is_equal(0)
	assert_int(a.engpass.anzahl(&"kai_verlassen")).is_equal(1)
