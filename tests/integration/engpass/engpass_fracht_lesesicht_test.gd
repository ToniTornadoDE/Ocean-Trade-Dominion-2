## Engpass Story 036: `wartend_b` der Paarsicht kommt im echten Kern aus der Lesesicht `fracht` des
## [LesesichtRegister] (ADR-0005 §3 und §7); ohne Sicht meldet Engpass einen benannten Fehler (E + 1).
extends GdUnitTestSuite

const HAFEN: int = 1
const BESITZER: int = 1
## Über der Schwelle, ab der wartende Ladung ein Engpass ist.
const VIEL_TEU: int = 5000
const PHASEN: Dictionary = {&"nachfrage_wandel": 5, &"fracht_entsteht": 10, &"fracht_start": 20,
		&"nachfrage_phase": 30}


## Double der [SchiffeApi]: nimmt nur Rückrufe auf.
class SchiffeDouble extends SchiffeApi:
	func kai_zugewiesen(_schiff: int) -> void:
		return

	func takt_geaendert(_linie: int) -> void:
		return

	func linie_aufgeloest(_linie: int) -> void:
		return

	func schiff_anlegen_pruefen(_besitzer: int, _hafen: int, _klasse: int) -> PruefErgebnis:
		return PruefErgebnis.new()

	func schiff_anlegen(_quelle: int, _besitzer: int, _hafen: int, _klasse: int) -> void:
		return


## Zählt die Bauten je Schlüssel am Register des Verlaufs.
class Zaehler extends LesesichtRegister:
	var quelle: LesesichtRegister = null
	var bauten: Dictionary[StringName, int] = {}

	func sicht(schluessel: StringName) -> Lesesicht:
		bauten[schluessel] = bauten.get(schluessel, 0) + 1
		return quelle.sicht(schluessel)

	func laufzeit_s() -> int:
		return quelle.laufzeit_s()


## Liest die Fracht-Sicht für jeden Hafen neu; Vergleichswert für die Sicht je Besitzer.
class QuelleJeHafen extends EngpassPaarSicht.Quelle:
	var register: LesesichtRegister = null

	func wartend_b(besitzer: int, hafen: int) -> int:
		return (register.sicht(&"fracht") as FrachtLesesicht).wartend_besitzer(hafen, besitzer)


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Engpass
	var fracht: Fracht = null


func _engpass() -> Engpass:
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(14400, 600, 60, 1200, 6, 300, 120)
	assert_bool(p.ok()).is_true()
	return Engpass.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))


# Echter Kern mit echtem Engpass; `mit_fracht` false lässt die Stelle `fracht` ein Testsystem ohne Lesesicht belegen.
func _bauen(mit_fracht: bool) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = _engpass()
	var vorgaben: Dictionary = {&"engpass": a.haus}
	if mit_fracht:
		a.fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
		vorgaben[&"fracht"] = a.fracht
	var regeln: Regeldaten = Regeldaten.new(1, null, PHASEN)
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, regeln, null, KernEinstellungen.new())
	if mit_fracht:
		a.kern.ereignisplan_anmelden(&"fracht")
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	a.kern.api_anmelden(&"schiffe", &"SchiffeApi", SchiffeDouble.new())
	a.kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	a.kern.api_anmelden(&"engpass", &"EngpassApi", a.haus.api())
	var ok: bool = a.kern.starten()
	assert_str(a.kern.startfehler()).is_empty()
	assert_bool(ok).is_true()
	assert_int(a.kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	return a


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = HAFEN
	g.welt_seed = 20261215
	return g


func _ladung_legen(a: Aufbau, menge: int) -> void:
	a.fracht.zustand().ladung_anlegen(HAFEN, 2, menge, BESITZER, HAFEN, 0)


# AC-1, AC-2: ohne eingespeistes Register und ohne gesetzte Quelle ändert wartende Ladung in B die Paarsicht.
func test_ac2_wartende_ladung_in_b_aendert_die_paarsicht_im_echten_kern() -> void:
	var a: Aufbau = _bauen(true)
	assert_int(a.haus.paar_sicht(BESITZER, HAFEN).wartend_b).is_equal(0)
	_ladung_legen(a, 70)
	assert_int(a.haus.paar_sicht(BESITZER, HAFEN).wartend_b).is_equal(70)
	_ladung_legen(a, 30)
	assert_int(a.haus.paar_sicht(BESITZER, HAFEN).wartend_b).is_equal(100)
	assert_int(a.haus.paar_sicht(BESITZER, 2).wartend_b).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-1: der Wert stammt aus der Fracht-Lesesicht des Kern-Registers, nicht aus einem Double.
func test_ac1_wert_gleicht_der_fracht_lesesicht_des_registers() -> void:
	var a: Aufbau = _bauen(true)
	_ladung_legen(a, 55)
	var sicht: FrachtLesesicht = a.fracht.lesesicht(LesesichtRegister.new(null, a.kern.module_in_ordnung())) as FrachtLesesicht
	assert_int(sicht.wartend_besitzer(HAFEN, BESITZER)).is_equal(55)
	assert_int(a.haus.paar_sicht(BESITZER, HAFEN).wartend_b).is_equal(sicht.wartend_besitzer(HAFEN, BESITZER))


# AC-3: ohne Lesesicht `fracht` meldet Engpass einen benannten Fehler; E steigt um 1, der Wert ist 0.
func test_ac3_fehlende_fracht_sicht_meldet_fehler_und_e_steigt_um_eins() -> void:
	var a: Aufbau = _bauen(false)
	var vorher: int = a.kern.fehler_wert()
	assert_int(a.haus.paar_sicht(BESITZER, HAFEN).wartend_b).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(vorher + 1)
	assert_str(String(Engpass.FEHLER_FRACHT_SICHT_FEHLT)).is_equal("engpass_fracht_sicht_fehlt")


func _eintraege_als_text(sicht: EngpassBesitzerSicht) -> Array[String]:
	var aus: Array[String] = [str(sicht.gesamtzahl)]
	for e: EngpassBesitzerSicht.Eintrag in sicht.engpaesse:
		var werte: Array[String] = []
		for eigenschaft: Dictionary in e.get_property_list():
			if int(eigenschaft["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
				werte.append("%s=%s" % [eigenschaft["name"], e.get(eigenschaft["name"])])
		aus.append(", ".join(PackedStringArray(werte)))
	return aus


# Bildzeit (Befund 2 in `production/qa/evidence/eo-tippen-2026-12-22.md`): Die Karte liest die Sicht je Besitzer in jedem
# Bild; die Fracht-Sicht wächst mit der wartenden Ladung und entsteht darum je Aufruf nur einmal, nicht je Hafen.
func test_besitzer_sicht_baut_die_fracht_sicht_einmal_je_aufruf() -> void:
	var a: Aufbau = _bauen(true)
	var zaehler: Zaehler = Zaehler.new()
	zaehler.quelle = a.kern.lesesicht_register()
	a.haus.lesesichten_setzen(zaehler)

	a.haus.besitzer_sicht(BESITZER)
	assert_int(zaehler.bauten.get(&"fracht", 0)).is_equal(1)
	a.haus.besitzer_sicht(BESITZER)
	assert_int(zaehler.bauten.get(&"fracht", 0)).is_equal(2)


func test_besitzer_sicht_gleicht_dem_lesen_je_hafen_und_folgt_dem_stand() -> void:
	var a: Aufbau = _bauen(true)
	var je_hafen: QuelleJeHafen = QuelleJeHafen.new()
	je_hafen.register = a.kern.lesesicht_register()
	var vorher: int = a.haus.besitzer_sicht(BESITZER).gesamtzahl
	a.fracht.zustand().ladung_anlegen(HAFEN, 2, VIEL_TEU, BESITZER, HAFEN, 0)
	a.fracht.zustand().ladung_anlegen(2, HAFEN, 2 * VIEL_TEU, BESITZER, 2, 0)

	var ist: Array[String] = _eintraege_als_text(a.haus.besitzer_sicht(BESITZER))
	assert_int(a.haus.besitzer_sicht(BESITZER).gesamtzahl).is_equal(vorher + 2)
	a.haus.sicht_quelle_setzen(je_hafen)
	assert_array(ist).is_equal(_eintraege_als_text(a.haus.besitzer_sicht(BESITZER)))


# Ohne Fracht-Sicht bleibt es bei einem Fehler je Hafen.
func test_besitzer_sicht_ohne_fracht_sicht_meldet_je_hafen_einen_fehler() -> void:
	var a: Aufbau = _bauen(false)
	var vorher: int = a.kern.fehler_wert()
	a.haus.besitzer_sicht(BESITZER)
	assert_int(a.kern.fehler_wert()).is_equal(vorher + WeltLeser.aus_abschnitt(WeltMini.daten()).haefen().size())
