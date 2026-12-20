## Startzustand der KI-Reederei aus den Regeldaten (Story ki/003, GDD AC-4 und AC-5, ADR-0005 §8 Nachtrag 2026-12-20).
## Investitionen wird mit den Heimathäfen und dem Ersatzhafen aus `befund.ki_regeldaten` gebaut (wie der Host) und legt den
## Startzustand mit den Doubles des Gerüsts an. Kasse, Grundsätze und der Schlüssel `ki` bauen Wirtschaft, Engpass und KI
## (investitionen/006, ki/001); hier zählen Herkunft des Heimathafens, Region, Linie, Schiff und `quelle`.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")
const IdentitaetSpion := preload("res://tests/support/investitionen/in_identitaet_spion.gd")

const PFAD: String = "res://tests/fixtures/ki-reederei/regeldaten_ki0.json"
const QUELLE_LINIE_KI: int = 20_971_520
const QUELLE_SCHIFF_KI: int = 20_971_521


class Aufbau:
	extends RefCounted
	var huelle: Investitionen
	var geruest: Szenario.Geruest
	var gruendung: Gruendung
	var zaehler: Fehlerzaehler
	var besitz: Besitz
	var register: LesesichtRegister


func _aufbau(spieler_hafen: int) -> Aufbau:
	var befund: LadeBefund = RegeldatenLader.new().laden(Szenario.buendel_text(PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var a: Aufbau = Aufbau.new()
	a.huelle = Investitionen.new([1, 2] as Array[int], befund.investitionen_regeldaten, befund.regeln.welt,
			befund.ki_regeldaten.heimathaefen(), befund.ki_regeldaten.heimathafen_ersatz())
	a.geruest = Szenario.geruest_bauen()
	a.geruest.verdrahten(a.huelle)
	a.zaehler = Fehlerzaehler.new()
	var fehler: FehlerPort = FehlerPort.new(a.zaehler)
	a.huelle.fehler_port_setzen(fehler)
	a.besitz = Besitz.new()
	a.gruendung = Gruendung.new()
	a.gruendung.binden(a.besitz, fehler)
	var systeme: Array[Fachsystem] = [a.huelle, IdentitaetSpion.new(spieler_hafen)]
	a.register = LesesichtRegister.new(null, systeme)
	return a


func _linie(a: Aufbau, besitzer: int) -> Array:
	for x: Variant in a.geruest.protokoll.aufrufe:
		if x.name == &"linie_anlegen" and x.argumente[1] == besitzer:
			return x.argumente
	return []


func _schiff(a: Aufbau, besitzer: int) -> Array:
	for x: Variant in a.geruest.protokoll.aufrufe:
		if x.name == &"schiff_anlegen" and x.argumente[1] == besitzer:
			return x.argumente
	return []


# AC-4: Heimathafen 5 kommt aus `ki_heimathaefen`.
func test_ac4_heimathafen_der_ki_kommt_aus_den_regeldaten() -> void:
	var a: Aufbau = _aufbau(1)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_array(a.huelle.regionen(2)).is_equal([3])
	assert_array(_linie(a, 2).slice(0, 4)).is_equal([QUELLE_LINIE_KI, 2, [5, 6], 0])
	assert_array(_schiff(a, 2).slice(0, 4)).is_equal([QUELLE_SCHIFF_KI, 2, 5, Szenario.KLASSE_K])
	assert_array(a.geruest.protokoll.argumente_von(&"startzuteilung_setzen", 1)).is_equal([2, QUELLE_LINIE_KI, 1])
	assert_int(a.zaehler.wert).is_equal(0)
	assert_int(a.geruest.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
	assert_int(a.besitz.naechster_eingriff()).is_equal(Besitz.new().naechster_eingriff())


# AC-4: Ändert sich `ki_heimathaefen`, ändert sich der Startzustand; die Konstante des Hosts spielt keine Rolle mehr.
func test_ac4_anderer_heimathafen_aus_den_regeldaten_wirkt() -> void:
	var b: Dictionary = JSON.parse_string(Szenario.buendel_text(PFAD)) as Dictionary
	(b["ki"] as Dictionary)["ki_heimathaefen"] = [{"besitzer": "2", "hafen": "7"}]
	(b["ki"] as Dictionary).erase("abdruck")
	(b["ki"] as Dictionary)["abdruck"] = Abdruck.rechnen(b["ki"] as Dictionary)
	var befund: LadeBefund = RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var huelle: Investitionen = Investitionen.new([1, 2] as Array[int], befund.investitionen_regeldaten,
			befund.regeln.welt, befund.ki_regeldaten.heimathaefen(), befund.ki_regeldaten.heimathafen_ersatz())
	var geruest: Szenario.Geruest = Szenario.geruest_bauen()
	geruest.verdrahten(huelle)
	var zaehler: Fehlerzaehler = Fehlerzaehler.new()
	var fehler: FehlerPort = FehlerPort.new(zaehler)
	huelle.fehler_port_setzen(fehler)
	var gruendung: Gruendung = Gruendung.new()
	gruendung.binden(Besitz.new(), fehler)
	var systeme: Array[Fachsystem] = [huelle, IdentitaetSpion.new(1)]
	huelle.startzustand_anlegen(gruendung, LesesichtRegister.new(null, systeme))
	assert_array(huelle.regionen(2)).is_equal([4])


# AC-5: Besitzer 1 mit Heimathafen 6 (Region 3): Besitzer 2 nimmt den Ersatzhafen 1.
func test_ac5_spieler_in_der_region_der_ki_gibt_den_ersatzhafen() -> void:
	var a: Aufbau = _aufbau(6)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_array(a.huelle.regionen(1)).is_equal([3])
	assert_array(a.huelle.regionen(2)).is_equal([1])
	assert_array(_linie(a, 1).slice(1, 4)).is_equal([1, [6, 5], 0])
	assert_array(_linie(a, 2).slice(0, 4)).is_equal([QUELLE_LINIE_KI, 2, [1, 2], 0])
	assert_array(_schiff(a, 2).slice(0, 4)).is_equal([QUELLE_SCHIFF_KI, 2, 1, Szenario.KLASSE_K])
	assert_int(a.zaehler.wert).is_equal(0)


# Gegenprobe: Der Ersatz greift nur bei Kollision.
func test_ersatzhafen_gilt_nur_bei_gleicher_region() -> void:
	var a: Aufbau = _aufbau(3)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_array(a.huelle.regionen(2)).is_equal([3])
