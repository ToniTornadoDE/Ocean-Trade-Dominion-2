## Prüft die Phasenreihenfolge und die Kommandosekunde (Schiffe Story 027, GDD AC-37, AC-38, AC-39; ADR-0005 §5).
## Die Ereignisse laufen durch die echte [EreignisWarteschlange] mit den Phasen aus den ausgelieferten Regeldaten
## der Ereignisarten; neu geplante Ereignisse (zum Beispiel `abfahrt` nach einem Reservieren) reiht der Test nach.
## Linie L hat die Häfen [2, 3]: Hafen 2 ist Wendehafen mit einem Kai.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = 100
const T: int = 1794110000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"
const A: int = 1 * 8388608 + 1
const B: int = 1 * 8388608 + 2
const C: int = 1 * 8388608 + 3
const D: int = 1 * 8388608 + 4
const ART_KOMMANDO: StringName = &"schiffszahl_setzen"
# `preload` statt Klassenname: ein veralteter Klassen-Cache ohne Import-Lauf kennt die neue Attrappe noch nicht.
const NetzDouble: GDScript = preload("res://tests/support/fakes/liniennetz_double.gd")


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


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var register: Register = Register.new()
	var fracht: FrachtDouble = FrachtDouble.new()
	var engpass: EngpassDouble = EngpassDouble.new()
	var netz: NetzDouble = NetzDouble.new()
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler_schlange: Fehlerzaehler = Fehlerzaehler.new()
	var phasen: Dictionary
	var bekannt: Dictionary = {}
	var gelaufen: Array[Ereignis] = []


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	a.haus.fehler_port_setzen(FehlerPort.new(a.e))
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [2, 3]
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
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	a.phasen = befund.regeln.ereignisphasen()
	assert_int(a.phasen[SchiffeSystem.EREIGNIS_LIEGEZEIT_ENDE] as int).is_equal(20)
	assert_int(a.phasen[SchiffeSystem.EREIGNIS_ABFAHRT] as int).is_equal(30)
	assert_int(a.phasen[SchiffeSystem.EREIGNIS_ANKUNFT] as int).is_equal(40)
	return a


func _schiff(a: Aufbau, quelle: int, zustand: SchiffZustand.Wert, hafen: int, abschnitt: int,
		richtung: Linie.Richtung, t_abfahrt: int = Linie.KEINE) -> Schiff:
	var s: Schiff = Schiff.new(quelle, SPIELER, KLASSE_K, hafen, richtung)
	s.linie = L
	s.abschnitt = abschnitt
	s.zustand = zustand
	s.t_abfahrt = t_abfahrt
	s.planungsnummer = 3
	s.posten = [] as Array[Posten]
	if zustand == SchiffZustand.Wert.FAEHRT:
		s.t_start = T - 22500
		s.t_ankunft = T
		s.reise_vergeben()
	a.haus.zustand().schiff_setzen(s)
	return s


# Schiff Am Kai an Hafen 2 (Wendehafen), Liegezeitende T; der Kai ist belegt.
func _am_kai(a: Aufbau, quelle: int) -> Schiff:
	var s: Schiff = _schiff(a, quelle, SchiffZustand.Wert.AM_KAI, 2, 0, Linie.Richtung.ZURUECK, T)
	a.engpass.kai_anfragen(quelle, 2)
	a.engpass.protokoll.clear()
	return s


# Fahrendes Schiff von Hafen 3 nach Hafen 2 mit Ankunft T.
func _fahrend(a: Aufbau, quelle: int) -> Schiff:
	return _schiff(a, quelle, SchiffZustand.Wert.FAEHRT, 3, 1, Linie.Richtung.ZURUECK)


# Schiff, das an Hafen 2 auf die Abfahrt in Richtung hin wartet.
func _wartend(a: Aufbau, quelle: int, t_abfahrt: int) -> Schiff:
	return _schiff(a, quelle, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 2, 0, Linie.Richtung.HIN, t_abfahrt)


func _schluessel(e: Ereignis) -> String:
	return "%s|%d|%d" % [e.art, e.quelle, e.nummer]


# Plant jedes geplante Ereignis von Schiffe, das die Schlange noch nicht kennt, mit der Phase aus den Regeldaten.
# Gibt zurück, ob alle neuen Ereignisse planbar waren.
func _nachplanen(a: Aufbau) -> bool:
	var alle: bool = true
	for e: Ereignis in a.haus.geplante_ereignisse():
		var k: String = _schluessel(e)
		if a.bekannt.has(k):
			continue
		a.bekannt[k] = true
		if not a.schlange.planen(e, a.phasen[e.art] as int, a.fehler_schlange):
			alle = false
	return alle


func _kommando(quelle_soll: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART_KOMMANDO
	k.besitzer = SPIELER
	k.zeitstempel = T
	k.nutzdaten = {"linie": L, "soll": quelle_soll}
	return k


# Reiht das Kommando als Ereignis der Phase 255 mit Quelle 0 ein.
func _kommando_planen(a: Aufbau, k: Kommando, nummer: int) -> void:
	var e: Ereignis = Ereignis.new()
	e.zeit = k.zeitstempel
	e.art = k.art
	e.quelle = 0
	e.nummer = nummer
	assert_bool(a.schlange.planen(e, EreignisSchluessel.PHASE_KOMMANDO, a.fehler_schlange)).is_true()


# Lässt das nächste Ereignis der Schlange laufen; ein Kommando wirkt über `kommando_anwenden`, wenn [param k] gesetzt ist.
func _schritt(a: Aufbau, k: Kommando = null) -> Ereignis:
	var e: Ereignis = a.schlange.entnehmen()
	a.register.zeit = e.zeit
	if e.art == ART_KOMMANDO:
		a.haus.kommando_anwenden(k)
	else:
		a.haus.ereignis_behandeln(e)
	a.schlange.laufendes_beenden()
	a.gelaufen.append(e)
	_nachplanen(a)
	return e


# Lässt alle Ereignisse der Sekunde [param t] laufen.
func _sekunde(a: Aufbau, t: int, k: Kommando = null) -> void:
	while not a.schlange.ist_leer() and a.schlange.vorschau().zeit == t:
		_schritt(a, k)


func _arten(a: Aufbau) -> Array[String]:
	var r: Array[String] = []
	for e: Ereignis in a.gelaufen:
		r.append("%s:%d" % [e.art, e.quelle])
	return r


func _index(a: Aufbau, methode: StringName, schiff: int) -> int:
	for i: int in a.engpass.protokoll.size():
		var r: Dictionary = a.engpass.protokoll[i]
		if r["aufruf"] == methode and r["schiff"] == schiff:
			return i
	return -1


# AC-37: eingefügt in der Folge D, C, B, A, laufen A (20), dann die Abfahrten (30), dann die Ankünfte (40).
func test_ac37_phasen_ordnen_liegezeitende_abfahrt_ankunft_trotz_umgekehrter_einfuegefolge() -> void:
	var a: Aufbau = _bauen()
	var schiff_a: Schiff = _am_kai(a, A)
	var schiff_b: Schiff = _schiff(a, B, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 3, 1, Linie.Richtung.ZURUECK, T)
	var schiff_c: Schiff = _fahrend(a, C)
	var schiff_d: Schiff = _fahrend(a, D)
	var folge: Array[Ereignis] = a.haus.geplante_ereignisse()
	folge.sort_custom(func(x: Ereignis, y: Ereignis) -> bool: return x.quelle > y.quelle)
	for e: Ereignis in folge:
		a.bekannt[_schluessel(e)] = true
		assert_bool(a.schlange.planen(e, a.phasen[e.art] as int, a.fehler_schlange)).is_true()
	_sekunde(a, T)
	# A reserviert in Phase 20 mit Ergebnis T: dessen `abfahrt` läuft in Phase 30 derselben Sekunde, vor B und C.
	assert_array(_arten(a)).is_equal(["liegezeit_ende:%d" % A, "abfahrt:%d" % A, "abfahrt:%d" % B,
			"ankunft:%d" % C, "ankunft:%d" % D])
	assert_int(schiff_a.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(schiff_b.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(_index(a, &"kai_freigeben", A)).is_greater_equal(0)
	assert_int(_index(a, &"kai_anfragen", C)).is_greater(_index(a, &"kai_freigeben", A))
	assert_int(schiff_c.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	# Die kleinere `quelle` erhält den Kai, D wartet.
	assert_int(schiff_d.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	assert_int(a.netz.reservierungen.size()).is_equal(1)
	assert_int(a.e.wert).is_equal(0)
	assert_int(a.fehler_schlange.wert).is_equal(0)


# AC-38: Das Kommando (Phase 255) wirkt nach `abfahrt` von S2 und `ankunft` von S1; S1 liegt dann am Kai.
func test_ac38_kommando_wirkt_nach_ereignissen_der_sekunde() -> void:
	var a: Aufbau = _bauen()
	var s1: Schiff = _fahrend(a, C)
	var s2: Schiff = _wartend(a, B, T)
	var k: Kommando = _kommando(1)
	_kommando_planen(a, k, 0)
	_nachplanen(a)
	_sekunde(a, T, k)
	assert_array(_arten(a)).is_equal(["abfahrt:%d" % B, "ankunft:%d" % C, "%s:0" % ART_KOMMANDO])
	assert_int(s1.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_bool(s1.ausscheidend).is_true()
	assert_bool(s2.ausscheidend).is_false()
	assert_int(SchiffszahlPruefung.zugeteilt(a.haus.zustand(), L)).is_equal(1)
	assert_int(a.e.wert).is_equal(0)
	assert_int(a.fehler_schlange.wert).is_equal(0)


# AC-39, erster Teil: `abfahrten_neu` liefert T + 1; die Abfahrt läuft in Phase 30 von T + 1.
func test_ac39_abfahrt_in_sekunde_nach_der_kommandosekunde_laeuft_in_phase_30() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _wartend(a, B, T + 43200)
	a.netz.neu_zeit_s = T + 1
	_takt_im_kommando(a)
	assert_int(s.t_abfahrt).is_equal(T + 1)
	_sekunde(a, T + 1)
	assert_str(String(a.gelaufen.back().art)).is_equal("abfahrt")
	assert_int(a.gelaufen.back().zeit).is_equal(T + 1)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.t_start).is_equal(T + 1)
	assert_int(a.e.wert).is_equal(0)
	assert_int(a.fehler_schlange.wert).is_equal(0)


# AC-39, zweiter Teil: Die Attrappe liefert die Kommandosekunde T; Schiffe plant bei T + 1, der Kern lehnt nichts ab.
func test_ac39_attrappe_liefert_kommandosekunde_dann_plant_schiffe_die_naechste() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _wartend(a, B, T + 43200)
	a.netz.neu_zeit_s = T
	_takt_im_kommando(a)
	assert_int(s.t_abfahrt).is_equal(T + 1)
	assert_int(a.netz.neu_aufrufe[0]["t"] as int).is_equal(T)
	_sekunde(a, T + 1)
	assert_int(a.gelaufen.back().zeit).is_equal(T + 1)
	assert_str(String(a.gelaufen.back().art)).is_equal("abfahrt")
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.t_start).is_equal(T + 1)
	assert_int(a.e.wert).is_equal(0)
	assert_int(a.fehler_schlange.wert).is_equal(0)


# Ein Taktwechsel läuft in einem Kommando (Phase 255, Sekunde T); danach plant der Test die neuen Ereignisse.
# Das laufende Ereignis bleibt gesetzt, sodass die Schlange kleinere oder gleiche Schlüssel ablehnt.
func _takt_im_kommando(a: Aufbau) -> void:
	_kommando_planen(a, _kommando(1), 0)
	var e: Ereignis = a.schlange.entnehmen()
	a.register.zeit = e.zeit
	a.haus.api().takt_geaendert(L)
	assert_bool(_nachplanen(a)).is_true()
	a.schlange.laufendes_beenden()
