## Prüft die Kai-Zuweisung als Schritt 9 der Ladefolge am echten Kern (Engpass Story 025; GDD Edge Case „neue
## Regeldaten ändern `start_kais`“; ADR-0002 §9, ADR-0004 §5; TR-engpass-009).
## Echt: Kern, Engpass, Fracht (mit Liniennetz-Sicht). Double: Schiffe (EgSrDouble, lädt in `kai_zugewiesen`
## über die echte FrachtApi). Die Protokoll-Unterklassen melden Schritt 8, 9, 10 und das Wirken des Journals.
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 2
const BESITZER: int = 1
const L: int = 1
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]

var _protokoll: Array[String] = []


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit Liniennetz-Sicht; die Laufzeit reicht es vom Register des Kerns durch.
class Register extends LesesichtRegister:
	var innen: LesesichtRegister
	var liniennetz: LiniennetzLesesicht

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else innen.sicht(schluessel)

	func laufzeit_s() -> int:
		return innen.laufzeit_s()


class PFracht extends Fracht:
	var protokoll: Array[String]
	var liniennetz: LiniennetzLesesicht

	func nach_laden_ableiten(lesesichten: LesesichtRegister) -> void:
		protokoll.append("8:wegplan")
		var r: Register = Register.new()
		r.innen = lesesichten
		r.liniennetz = liniennetz
		super(r)


class PEngpass extends Engpass:
	var protokoll: Array[String]
	var schlange: Callable
	var wartend_bei_invarianten: int = -1

	func nach_laden(ladekontext: Ladekontext) -> void:
		protokoll.append("9:start")
		super(ladekontext)

	func belegt_verstoesse(lesesichten: LesesichtRegister) -> Array[Vector2i]:
		protokoll.append("10:invarianten")
		wartend_bei_invarianten = int(schlange.call())
		return super(lesesichten)


class PSchiffe extends EgSrDouble:
	var protokoll: Array[String]
	var fracht: PFracht
	var rechnungen_vor_holen: Array[int] = []
	var geholt: Array[int] = []

	func kai_zugewiesen(schiff: int) -> void:
		protokoll.append("9:kai_zugewiesen")
		super(schiff)
		rechnungen_vor_holen.append(fracht.wegplan_rechnungen())
		geholt.append(fracht.api().ladung_holen(HAFEN, L, Linie.Richtung.HIN, 120).size())


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: PEngpass
	var fracht: PFracht
	var schiffe: PSchiffe


func _quelle(nr: int) -> int:
	return (BESITZER << 23) + nr


func _welt(start_hafen2: int) -> WeltLeser:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3, 4]:
		haefen.append({"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1",
				"start_kais": str(start_hafen2 if id == HAFEN else 1)})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	return WeltLeser.aus_abschnitt(daten)


func _bauen(start_hafen2: int) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = PEngpass.new(KernEinstellungen.new(), null, _welt(start_hafen2))
	a.haus.protokoll = _protokoll
	a.haus.kais_max_setzen(4)
	a.haus.schlange = func() -> int: return a.kern.warteschlange().eintraege_kopieren().size()
	a.fracht = PFracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	a.fracht.protokoll = _protokoll
	a.fracht.welt_setzen(WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	var defs: Array[NetzWp.LinienDef] = NetzWp.linien()
	for i: int in defs.size():
		netz.zustand().setzen(Linie.new(i + 1, defs[i].besitzer, defs[i].haefen, 1))
	a.fracht.liniennetz = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T)
	a.schiffe = PSchiffe.new()
	a.schiffe.protokoll = _protokoll
	a.schiffe.fracht = a.fracht
	a.schiffe.jetzt_s = T
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var vorgaben: Dictionary = {&"engpass": a.haus, &"fracht": a.fracht, a.sz.termine.schluessel(): a.sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	a.kern.api_anmelden(&"schiffe", &"SchiffeApi", a.schiffe)
	a.kern.api_anmelden(&"fracht", &"FrachtApi", a.fracht.api())
	a.kern.api_anmelden(&"engpass", &"EngpassApi", a.haus.api())
	a.kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	assert_bool(a.kern.starten()).is_true()
	return a


# Quelle: Kai 1, S1 am Kai, S2 und S3 wartend; Fracht mit bedienter Linie L und einer Ladung an Hafen 2.
func _quellstand() -> LadeStand:
	var q: Aufbau = _bauen(1)
	for i: int in [1, 2, 3]:
		q.haus.api().kai_anfragen(_quelle(i), HAFEN)
	q.fracht.zustand().bedient_setzen(L, true)
	q.fracht.zustand().ladung_anlegen(2, 3, 60, 0, HAFEN, T)
	var stand: LadeStand = LadeStand.new()
	for s: AbschnittSchreiber in q.kern.abschnitte_schreiben():
		stand.abschnitte[String(s.schluessel)] = LadeStand.Abschnitt.new(s.version, s.werte())
	stand.kopf.spielzeit_s = 60
	stand.kopf.journal_basis = 1
	stand.log_ende = 0
	var k: Kommando = Kommando.new()
	k.art = &"grundsatz_setzen"
	k.besitzer = BESITZER
	k.nutzdaten = {"fach": "beim_laden", "wahl": "aelteste"}
	stand.eintraege.append(JournalWiedergabe.Eintrag.aus_kommando(0, 1, k))
	return stand


func _laden(start_hafen2: int) -> Aufbau:
	var stand: LadeStand = _quellstand()
	_protokoll.clear()
	var a: Aufbau = _bauen(start_hafen2)
	_protokoll.clear()
	Laden.new(a.sz.speicher).platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	a.sz.uhr.vorwaerts(60)
	assert_bool(a.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	# Das Journal wirkt beim Nachholen: Kommandos laufen in Phase 255.
	var n: int = 0
	while a.kern.arbeit_offen() and n < 10000:
		a.kern.bild()
		n += 1
	return a


func _erste(praefix: String) -> int:
	for i: int in _protokoll.size():
		if _protokoll[i].begins_with(praefix):
			return i
	return -1


# AC-1: Schritt 8 (Wegplan) vor 9 (kai_zugewiesen) vor 10 (Invarianten) vor dem Wirken des Journals.
func test_ac1_reihenfolge_8_9_10_journal() -> void:
	var a: Aufbau = _laden(3)
	assert_str(String(a.kern.lade_grund())).is_empty()
	var i8: int = _erste("8:")
	var i9: int = _erste("9:kai_zugewiesen")
	var i10: int = _erste("10:")
	assert_int(i8).is_greater_equal(0)
	assert_int(i9).is_greater(i8)
	assert_int(i10).is_greater(i9)
	# Das Journal-Kommando steht beim Prüfen der Invarianten noch nicht in der Schlange, danach schon.
	assert_int(a.haus.wartend_bei_invarianten).is_equal(0)
	assert_int(a.kern.warteschlange().eintraege_kopieren().size()).is_equal(1)
	assert_int(a.schiffe.zugewiesene_schiffe().size()).is_equal(2)
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-2: Das zugewiesene Schiff lädt über das echte Fracht; der Wegplan stammt aus Schritt 8, keine Neurechnung.
func test_ac2_zugewiesenes_schiff_laedt_ueber_echtes_fracht_mit_wegplan() -> void:
	var a: Aufbau = _laden(3)
	assert_int(a.schiffe.geholt.size()).is_equal(2)
	assert_int(a.schiffe.geholt[0]).is_equal(1)
	assert_int(a.schiffe.geholt[1]).is_equal(0)
	assert_int(a.schiffe.rechnungen_vor_holen[0]).is_greater(0)
	assert_int(a.schiffe.rechnungen_vor_holen[1]).is_equal(a.schiffe.rechnungen_vor_holen[0])
	assert_object(a.fracht.wegplan_lesen(BESITZER).erste_linie(2, 3)).is_not_null()


# AC-3: umstieg_grenze_teu 599 bei kapazitaet_max 300 ist ein Fehler; die Plätze bleiben unberührt.
func test_ac3_regeldaten_ausserhalb_des_bereichs_starten_nicht_plaetze_unberuehrt() -> void:
	var a: Aufbau = _bauen(1)
	Laden.new(a.sz.speicher).platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	var vor_a: PackedByteArray = a.sz.speicher.platz_bytes(&"A")
	var vor_b: PackedByteArray = a.sz.speicher.platz_bytes(&"B")
	var vor_gen: int = a.sz.speicher.gespeicherte_generation()
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(14400, 599, 60, 1200, 6, 300, 120)
	assert_bool(p.ok()).is_false()
	assert_array(p.fehler).is_equal([&"umstieg_grenze_teu"])
	assert_object(p.regeldaten).is_null()
	var roh: String = FileAccess.get_file_as_string(EreignisseAufbau.REGELDATEN_PFAD).replace("\"600\"", "\"599\"")
	var befund: LadeBefund = EreignisseAufbau.regeln_befund(roh)
	assert_bool(befund.ist_gueltig()).is_false()
	assert_bool(a.sz.speicher.platz_bytes(&"A") == vor_a).is_true()
	assert_bool(a.sz.speicher.platz_bytes(&"B") == vor_b).is_true()
	assert_int(a.sz.speicher.gespeicherte_generation()).is_equal(vor_gen)
