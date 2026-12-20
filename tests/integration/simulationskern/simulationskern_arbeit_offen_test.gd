## Story simulationskern/055: [method Kern.arbeit_offen] und [member KernStatus.arbeit_offen] am echten [Kern].
## Belegt AC-1 bis AC-4 mit der Auslegung V2 des technical-director (Abnehmer zählt nur mit nicht leerem Puffer).
extends GdUnitTestSuite

const ART: StringName = TestSystemKommandos.ART_B
const BETRAG: int = 77
const ZEITRAFFER_US: int = 2000000
const ABWESENHEIT_S: int = 3600

## Nachweis-Spion: ein Auftrag je Eingriff.
class Spion extends TestNachweis:
	func kommando_angenommen(_kommando: Kommando, log_index: int, zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		var liste: Array[KontrollAuftrag] = []
		var auftrag: KontrollAuftrag = KontrollAuftrag.new()
		auftrag.t_z = zeit
		auftrag.eingriff_id = log_index + 1
		liste.append(auftrag)
		return liste


## Prognose mit einstellbarer Arbeit.
class PrognoseDouble extends RechenPlaner.PrognoseRechner:
	var arbeit: bool = true

	func hat_arbeit() -> bool:
		return arbeit


var _sz: SzFabrik.SzAufbau
var _kern: Kern


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_kern.nachweis_anmelden(Spion.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = "86400"
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	_kern.ereignis_tabellen_setzen({}, {})
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", BETRAG)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()


func _eingriff_mit_halt() -> void:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	assert_bool(_kern.zwischenstand_ablauf().senden(k, _sz.uhr.jetzt_s()).angenommen).is_true()
	for auftrag: KontrollAuftrag in _kern.kontroll_verwaltung().offene_in_reihenfolge():
		auftrag.halt = HaltMarke.new()
		auftrag.halt.t_s = _kern.spielzeit_s()
		auftrag.halt.vor_log_index = -1


func _beide_wege(erwartet: bool) -> void:
	assert_bool(_kern.arbeit_offen()).is_equal(erwartet)
	assert_bool(_kern.kern_status().arbeit_offen).is_equal(erwartet)


func _bis_live() -> void:
	var n: int = 0
	while _kern.zustand() == KernZustand.NACHHOLEN and n < 1000:
		_kern.bild()
		n += 1


# AC-2: Live ohne alles meldet false, über beide Wege (AC-3, Fall false).
func test_ac2_live_ohne_arbeit_meldet_false() -> void:
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	_beide_wege(false)


# AC-2: Pausiert meldet false, auch mit Rückstand.
func test_ac2_pausiert_meldet_false() -> void:
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	assert_bool(_kern.zustandsmaschine().verstecken()).is_true()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.PAUSIERT))
	_beide_wege(false)


# AC-1, AC-3 (Fall true), AC-4: Nachholen meldet true, nach dem Ende in bild() direkt false.
func test_ac1_ac4_nachholen_true_und_nach_der_scheibe_false() -> void:
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	_beide_wege(true)
	var n: int = 0
	while _kern.zustand() == KernZustand.NACHHOLEN and n < 1000:
		assert_bool(_kern.arbeit_offen()).is_true()
		_kern.bild()
		n += 1
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	_beide_wege(false)


# AC-4: Beginnt ein Nachholen durch Laden, meldet der Kern direkt danach true.
func test_ac4_nach_dem_laden_mit_nachholen_true() -> void:
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	_bis_live()
	_beide_wege(false)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	_beide_wege(true)


# AC-1: Nachweis-Vorlauf mit fälligem Auftrag im Nachholen.
func test_ac1_nachweis_vorlauf_im_nachholen_true() -> void:
	_eingriff_mit_halt()
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.zeit_pruefen()
	assert_bool(_kern._vorlauf.hat_arbeit()).is_true()
	_beide_wege(true)


# AC-1: Laufende Prognose in Live.
func test_ac1_laufende_prognose_true() -> void:
	var prognose: PrognoseDouble = PrognoseDouble.new()
	_kern.rechen_planer().prognose_setzen(prognose)
	_beide_wege(true)
	prognose.arbeit = false
	_beide_wege(false)


# AC-1: Offener Kontrollverlauf in Live.
func test_ac1_offener_kontrollverlauf_true() -> void:
	_eingriff_mit_halt()
	_beide_wege(true)


# AC-1: Live mit Rückstand nach der Scheibe (Zielzeit hinter der Spielzeit, unter der Rückstandsgrenze).
func test_ac1_live_mit_rueckstand_true_danach_false() -> void:
	_kern.rueckstand_max_setzen(5)
	_sz.uhr.vorwaerts(2)
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(_kern.zielzeit_s()).is_greater(_kern.spielzeit_s())
	_beide_wege(true)
	var n: int = 0
	while _kern.arbeit_offen() and n < 100:
		_kern.bild()
		n += 1
	assert_int(_kern.spielzeit_s()).is_equal(_kern.zielzeit_s())
	_beide_wege(false)


# V2 (Erweiterung AC-2): angemeldeter Abnehmer mit leerem Puffer false, mit mindestens einem Eintrag true.
func test_v2_abnehmer_zaehlt_nur_mit_nicht_leerem_puffer() -> void:
	var strom: Ereignisstrom = _kern.ereignisstrom() as Ereignisstrom
	assert_bool(strom.abonnieren(ZEITRAFFER_US)).is_true()
	strom.bemessen(ZEITRAFFER_US, ABWESENHEIT_S, 1000)
	assert_int(strom.eintraege()).is_equal(0)
	_beide_wege(false)
	assert_bool(strom._anhaengen(1, 1, 0, 0, 0, 0)).is_true()
	assert_int(strom.eintraege()).is_equal(1)
	_beide_wege(true)
	strom.entnehmen(1)
	_beide_wege(false)


# Reine Abfrage: ändert die Prüfsumme nicht.
func test_abfrage_ohne_nebenwirkung() -> void:
	var vorher: int = _kern.spielzeit_s()
	_kern.arbeit_offen()
	_kern.kern_status()
	assert_int(_kern.spielzeit_s()).is_equal(vorher)
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
