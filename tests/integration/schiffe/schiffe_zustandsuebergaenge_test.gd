## Prüft die Zustandsübergänge im Gesamtszenario (Schiffe Story 028, GDD States and Transitions, AC-35, AC-36;
## ADR-0005 §9). Teil 1: jede Zeile der Übergangstabelle einzeln mit Ausgangszustand, Auslöser, Zielzustand und den
## Aufrufen `kai_anfragen`, `kai_freigeben`, `kai_verlassen` des `EG-Double`. Teil 2: ein Lauf durch die echte
## [EreignisWarteschlange]; nach jedem Ereignis und Kommando ist jeder Wechsel ein erlaubtes Paar, und die Zahl der
## Schiffe Am Kai je Hafen gleicht der Kaibelegung des Doubles.
## Der Zustand wird nach jedem Schritt aus dem Abschnitt gelesen; ein Seam ist dafür nicht nötig.
## Linie L hat die Häfen [1, 2, 3]: 1 und 3 sind Wendehäfen mit einem Kai, 2 ist Zwischenhafen.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = 100
const T: int = 1794400000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"
const ART_KOMMANDO: StringName = &"schiffszahl_setzen"
const REISE_4_NACH_3_S: int = 22500
const NetzDouble: GDScript = preload("res://tests/support/fakes/liniennetz_double.gd")

## Erlaubte Paare (von, nach) der Tabelle des GDD.
const ERLAUBT: Array[Array] = [
	[SchiffZustand.Wert.UNZUGETEILT, SchiffZustand.Wert.UEBERFUEHRUNG],
	[SchiffZustand.Wert.UNZUGETEILT, SchiffZustand.Wert.AM_KAI],
	[SchiffZustand.Wert.UNZUGETEILT, SchiffZustand.Wert.WARTET_AUF_KAI],
	[SchiffZustand.Wert.UEBERFUEHRUNG, SchiffZustand.Wert.AM_KAI],
	[SchiffZustand.Wert.UEBERFUEHRUNG, SchiffZustand.Wert.WARTET_AUF_KAI],
	[SchiffZustand.Wert.UEBERFUEHRUNG, SchiffZustand.Wert.UNZUGETEILT],
	[SchiffZustand.Wert.FAEHRT, SchiffZustand.Wert.AM_KAI],
	[SchiffZustand.Wert.FAEHRT, SchiffZustand.Wert.WARTET_AUF_KAI],
	[SchiffZustand.Wert.FAEHRT, SchiffZustand.Wert.UNZUGETEILT],
	[SchiffZustand.Wert.WARTET_AUF_KAI, SchiffZustand.Wert.AM_KAI],
	[SchiffZustand.Wert.WARTET_AUF_KAI, SchiffZustand.Wert.UNZUGETEILT],
	[SchiffZustand.Wert.AM_KAI, SchiffZustand.Wert.FAEHRT],
	[SchiffZustand.Wert.AM_KAI, SchiffZustand.Wert.WARTET_AUF_ABFAHRT],
	[SchiffZustand.Wert.AM_KAI, SchiffZustand.Wert.UNZUGETEILT],
	[SchiffZustand.Wert.WARTET_AUF_ABFAHRT, SchiffZustand.Wert.FAEHRT],
	[SchiffZustand.Wert.WARTET_AUF_ABFAHRT, SchiffZustand.Wert.UNZUGETEILT],
]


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


## Ergebnis einer Tabellenzeile: beobachteter Zustand und die Aufrufe des Schiffs am Engpass-Double.
class Beobachtung extends RefCounted:
	var zustand: SchiffZustand.Wert
	var anfragen: int = 0
	var freigeben: int = 0
	var verlassen: int = 0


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
		s.t_start = T - REISE_4_NACH_3_S
		s.t_ankunft = T
		s.reise_vergeben()
	a.haus.zustand().schiff_setzen(s)
	return s


func _kommando(soll: int, zeit: int = T) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART_KOMMANDO
	k.besitzer = SPIELER
	k.zeitstempel = zeit
	k.nutzdaten = {"linie": L, "soll": soll}
	return k


func _ereignis(a: Aufbau, quelle: int) -> Ereignis:
	for e: Ereignis in a.haus.geplante_ereignisse():
		if e.quelle == quelle:
			return e
	return null


func _beobachten(a: Aufbau, s: Schiff) -> Beobachtung:
	var b: Beobachtung = Beobachtung.new()
	b.zustand = s.zustand
	b.anfragen = _aufrufe(a, &"kai_anfragen", s.quelle)
	b.freigeben = _aufrufe(a, &"kai_freigeben", s.quelle)
	b.verlassen = _aufrufe(a, &"kai_verlassen", s.quelle)
	return b


func _aufrufe(a: Aufbau, aufruf: StringName, schiff: int) -> int:
	var n: int = 0
	for r: Dictionary in a.engpass.protokoll:
		if r["aufruf"] == aufruf and r["schiff"] == schiff:
			n += 1
	return n


# Der Kai am Hafen gehört einem fremden Schiff; das Protokoll beginnt danach leer.
func _kai_sperren(a: Aufbau, hafen: int) -> void:
	a.engpass.kai_anfragen(999, hafen)
	a.engpass.protokoll.clear()


# Löst das Ereignis des Schiffs zu dessen Zeit aus.
func _ereignis_laufen(a: Aufbau, quelle: int) -> void:
	var e: Ereignis = _ereignis(a, quelle)
	assert_object(e).is_not_null()
	a.register.zeit = e.zeit
	a.haus.ereignis_behandeln(e)


# Unzugeteiltes Schiff an [param hafen]; das Kommando teilt es der Linie zu.
func _zuteilen(a: Aufbau, hafen: int) -> Schiff:
	var s: Schiff = Schiff.new(1000, SPIELER, KLASSE_K, hafen)
	a.haus.zustand().schiff_setzen(s)
	a.haus.kommando_anwenden(_kommando(1))
	return s


# Baut die Zeile [param name], löst ihren Auslöser aus und beobachtet das Schiff `1` beziehungsweise `1000`.
func _zeile(name: String) -> Array:
	var a: Aufbau = _bauen()
	var s: Schiff = null
	match name:
		"U->Ueberfuehrung":
			s = _zuteilen(a, 4)
		"U->AmKai":
			s = _zuteilen(a, 1)
		"U->WartetAufKai":
			_kai_sperren(a, 1)
			s = _zuteilen(a, 1)
		"Ueberfuehrung->AmKai":
			s = _zuteilen(a, 4)
			a.engpass.protokoll.clear()
			_ereignis_laufen(a, s.quelle)
		"Ueberfuehrung->WartetAufKai":
			s = _zuteilen(a, 4)
			_kai_sperren(a, 3)
			_ereignis_laufen(a, s.quelle)
		"Ueberfuehrung->U ausscheidend":
			s = _zuteilen(a, 4)
			a.haus.kommando_anwenden(_kommando(0))
			a.engpass.protokoll.clear()
			_ereignis_laufen(a, s.quelle)
		"Faehrt->AmKai":
			s = _schiff(a, 1, SchiffZustand.Wert.FAEHRT, 2, 1, Linie.Richtung.HIN)
			_ereignis_laufen(a, s.quelle)
		"Faehrt->WartetAufKai":
			s = _schiff(a, 1, SchiffZustand.Wert.FAEHRT, 2, 1, Linie.Richtung.HIN)
			_kai_sperren(a, 3)
			_ereignis_laufen(a, s.quelle)
		"Faehrt->U ausscheidend":
			s = _schiff(a, 1, SchiffZustand.Wert.FAEHRT, 2, 1, Linie.Richtung.HIN)
			s.ausscheidend = true
			_ereignis_laufen(a, s.quelle)
		"WartetAufKai->AmKai":
			s = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_KAI, 1, 0, Linie.Richtung.HIN)
			_kai_sperren(a, 1)
			a.engpass.kai_anfragen(s.quelle, 1)
			WartezeitZaehler.eintritt(a.haus.zustand(), SPIELER, T - 100)
			a.engpass.protokoll.clear()
			a.engpass.kai_freigeben(999, 1)
		"WartetAufKai->U Regel 6":
			s = _wartet_auf_kai(a)
			a.haus.kommando_anwenden(_kommando(0))
		"WartetAufKai->U Regel 16":
			s = _wartet_auf_kai(a)
			a.haus.api().linie_aufgeloest(L)
		"AmKai->WartetAufAbfahrt Zwischenhafen":
			s = _schiff(a, 1, SchiffZustand.Wert.AM_KAI, 2, 1, Linie.Richtung.HIN, T)
			a.engpass.kai_anfragen(s.quelle, 2)
			a.engpass.protokoll.clear()
			_ereignis_laufen(a, s.quelle)
		"AmKai->WartetAufAbfahrt Wendehafen":
			s = _schiff(a, 1, SchiffZustand.Wert.AM_KAI, 3, 2, Linie.Richtung.HIN, T)
			a.engpass.kai_anfragen(s.quelle, 3)
			a.engpass.protokoll.clear()
			_ereignis_laufen(a, s.quelle)
		"AmKai->U ausscheidend":
			s = _schiff(a, 1, SchiffZustand.Wert.AM_KAI, 3, 2, Linie.Richtung.HIN, T)
			s.ausscheidend = true
			a.engpass.kai_anfragen(s.quelle, 3)
			a.engpass.protokoll.clear()
			_ereignis_laufen(a, s.quelle)
		"WartetAufAbfahrt->Faehrt":
			s = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1, 0, Linie.Richtung.HIN, T)
			_ereignis_laufen(a, s.quelle)
		"WartetAufAbfahrt->U Regel 6":
			s = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1, 0, Linie.Richtung.HIN, T + 500)
			a.haus.kommando_anwenden(_kommando(0))
		"WartetAufAbfahrt->U Regel 16":
			s = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1, 0, Linie.Richtung.HIN, T + 500)
			a.haus.api().linie_aufgeloest(L)
		_:
			fail("unbekannte Zeile: %s" % name)
	assert_int(a.e.wert).override_failure_message("Fehler gemeldet in Zeile %s" % name).is_equal(0)
	return [_beobachten(a, s), a]


func _wartet_auf_kai(a: Aufbau) -> Schiff:
	var s: Schiff = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_KAI, 1, 0, Linie.Richtung.HIN)
	_kai_sperren(a, 1)
	a.engpass.kai_anfragen(s.quelle, 1)
	WartezeitZaehler.eintritt(a.haus.zustand(), SPIELER, T - 100)
	a.engpass.protokoll.clear()
	return s


## Zeilen: Name, Zielzustand, erwartete Aufrufe `kai_anfragen`, `kai_freigeben`, `kai_verlassen` des Schiffs.
func _tabelle() -> Array[Array]:
	return [
		["U->Ueberfuehrung", SchiffZustand.Wert.UEBERFUEHRUNG, 0, 0, 0],
		["U->AmKai", SchiffZustand.Wert.AM_KAI, 1, 0, 0],
		["U->WartetAufKai", SchiffZustand.Wert.WARTET_AUF_KAI, 1, 0, 0],
		["Ueberfuehrung->AmKai", SchiffZustand.Wert.AM_KAI, 1, 0, 0],
		["Ueberfuehrung->WartetAufKai", SchiffZustand.Wert.WARTET_AUF_KAI, 1, 0, 0],
		["Ueberfuehrung->U ausscheidend", SchiffZustand.Wert.UNZUGETEILT, 0, 0, 0],
		["Faehrt->AmKai", SchiffZustand.Wert.AM_KAI, 1, 0, 0],
		["Faehrt->WartetAufKai", SchiffZustand.Wert.WARTET_AUF_KAI, 1, 0, 0],
		["Faehrt->U ausscheidend", SchiffZustand.Wert.UNZUGETEILT, 0, 0, 0],
		["WartetAufKai->AmKai", SchiffZustand.Wert.AM_KAI, 0, 0, 0],
		["WartetAufKai->U Regel 6", SchiffZustand.Wert.UNZUGETEILT, 0, 0, 1],
		["WartetAufKai->U Regel 16", SchiffZustand.Wert.UNZUGETEILT, 0, 0, 1],
		["AmKai->WartetAufAbfahrt Zwischenhafen", SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 0, 1, 0],
		["AmKai->WartetAufAbfahrt Wendehafen", SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 0, 1, 0],
		["AmKai->U ausscheidend", SchiffZustand.Wert.UNZUGETEILT, 0, 1, 0],
		["WartetAufAbfahrt->Faehrt", SchiffZustand.Wert.FAEHRT, 0, 0, 0],
		["WartetAufAbfahrt->U Regel 6", SchiffZustand.Wert.UNZUGETEILT, 0, 0, 0],
		["WartetAufAbfahrt->U Regel 16", SchiffZustand.Wert.UNZUGETEILT, 0, 0, 0],
	]


# AC-35: jede Zeile einzeln; ein Fehler nennt den Namen der Zeile.
func test_ac35_jede_zeile_der_tabelle_erreicht_zielzustand_und_kai_aufrufe() -> void:
	for z: Array in _tabelle():
		var name: String = z[0] as String
		var erg: Array = _zeile(name)
		var b: Beobachtung = erg[0] as Beobachtung
		assert_int(b.zustand).override_failure_message("Zielzustand in Zeile %s" % name).is_equal(z[1] as int)
		assert_int(b.anfragen).override_failure_message("kai_anfragen in Zeile %s" % name).is_equal(z[2] as int)
		assert_int(b.freigeben).override_failure_message("kai_freigeben in Zeile %s" % name).is_equal(z[3] as int)
		assert_int(b.verlassen).override_failure_message("kai_verlassen in Zeile %s" % name).is_equal(z[4] as int)


# Der Weg Am Kai -> Fährt ohne Zwischenhalt auf Reede gibt es nicht: die Abfahrt läuft immer über `abfahrt`.
func test_ac35_tabelle_deckt_alle_ausgangszustaende_und_ist_vollstaendig() -> void:
	var ausgang: Dictionary = {}
	for z: Array in _tabelle():
		ausgang[(z[0] as String).get_slice("->", 0)] = true
	assert_int(ausgang.size()).is_equal(6)
	assert_int(_tabelle().size()).is_equal(18)


# Weitere Beobachtung der Zeile `WartetAufAbfahrt->Faehrt`: Abfahrt wird beim Liniennetz gemeldet.
func test_ac35_abfahrt_meldet_erfolg_und_setzt_start() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1, 0, Linie.Richtung.HIN, T)
	_ereignis_laufen(a, s.quelle)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.t_start).is_equal(T)
	assert_int(a.netz.erfolge.size()).is_equal(1)


# ---- AC-36: Lauf durch die Warteschlange ----

class Lauf extends RefCounted:
	var a: Aufbau
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler_schlange: Fehlerzaehler = Fehlerzaehler.new()
	var phasen: Dictionary
	var bekannt: Dictionary = {}
	var kommandos: Dictionary = {}
	var vorher: Dictionary = {}
	var wechsel: int = 0
	var verboten: Array[String] = []
	var kai_abweichungen: Array[String] = []


func _lauf() -> Lauf:
	var l: Lauf = Lauf.new()
	l.a = _bauen()
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	l.phasen = befund.regeln.ereignisphasen()
	return l


func _schluessel(e: Ereignis) -> String:
	return "%s|%d|%d|%d" % [e.art, e.quelle, e.nummer, e.zeit]


func _nachplanen(l: Lauf) -> void:
	for e: Ereignis in l.a.haus.geplante_ereignisse():
		var k: String = _schluessel(e)
		if l.bekannt.has(k):
			continue
		l.bekannt[k] = true
		assert_bool(l.schlange.planen(e, l.phasen[e.art] as int, l.fehler_schlange)).is_true()


func _kommando_planen(l: Lauf, k: Kommando, nummer: int) -> void:
	l.kommandos[nummer] = k
	var e: Ereignis = Ereignis.new()
	e.zeit = k.zeitstempel
	e.art = k.art
	e.quelle = 0
	e.nummer = nummer
	assert_bool(l.schlange.planen(e, EreignisSchluessel.PHASE_KOMMANDO, l.fehler_schlange)).is_true()


func _zustaende(l: Lauf) -> Dictionary:
	var d: Dictionary = {}
	for s: Schiff in l.a.haus.zustand().schiffe():
		d[s.quelle] = s.zustand
	return d


# Prüft nach einem Schritt: jeder Wechsel ein erlaubtes Paar, Am Kai je Hafen gleich Kaibelegung.
func _pruefen(l: Lauf, e: Ereignis) -> void:
	var jetzt: Dictionary = _zustaende(l)
	for q: int in jetzt:
		var neu: int = jetzt[q] as int
		var alt: int = l.vorher.get(q, SchiffZustand.Wert.UNZUGETEILT) as int
		if alt != neu:
			l.wechsel += 1
			if not ERLAUBT.has([alt, neu]):
				l.verboten.append("%s|%d|%d: %d->%d" % [e.art, e.quelle, e.zeit, alt, neu])
	l.vorher = jetzt
	for h: int in [1, 2, 3, 4]:
		var am_kai: int = 0
		for s: Schiff in l.a.haus.zustand().schiffe():
			if s.zustand == SchiffZustand.Wert.AM_KAI and s.hafen == h:
				am_kai += 1
		if am_kai != l.a.engpass.belegt(h):
			l.kai_abweichungen.append("%s|%d|%d Hafen %d: %d gegen %d" % [e.art, e.quelle, e.zeit, h, am_kai,
					l.a.engpass.belegt(h)])


func _schritt(l: Lauf) -> Ereignis:
	var e: Ereignis = l.schlange.entnehmen()
	l.a.register.zeit = e.zeit
	if e.art == ART_KOMMANDO:
		l.a.haus.kommando_anwenden(l.kommandos[e.nummer] as Kommando)
	else:
		l.a.haus.ereignis_behandeln(e)
	l.schlange.laufendes_beenden()
	_nachplanen(l)
	_pruefen(l, e)
	return e


# AC-36: drei Schiffe an Hafen 1, eines an Hafen 4; Kommando auf 4 Schiffe, später auf 1 Schiff (Ausscheiden).
func test_ac36_wechsel_sind_erlaubte_paare_und_am_kai_gleicht_kaibelegung() -> void:
	var l: Lauf = _lauf()
	for i: int in 3:
		l.a.haus.zustand().schiff_setzen(Schiff.new(1001 + i, SPIELER, KLASSE_K, 1))
	l.a.haus.zustand().schiff_setzen(Schiff.new(1004, SPIELER, KLASSE_K, 4))
	_kommando_planen(l, _kommando(4, T), 0)
	_kommando_planen(l, _kommando(1, T + 200000), 1)
	var schritte: int = 0
	var ende: int = 0
	while not l.schlange.ist_leer() and schritte < 400:
		_schritt(l)
		ende = l.a.register.zeit
		schritte += 1
	assert_array(l.verboten).is_empty()
	assert_array(l.kai_abweichungen).is_empty()
	assert_int(l.wechsel).is_greater(10)
	assert_int(ende).is_greater_equal(T + 200000)
	assert_int(l.a.e.wert).is_equal(0)
	assert_int(l.fehler_schlange.wert).is_equal(0)
