## Lesekosten der Brennpunktliste je Bild (Befund 2 in `production/qa/evidence/eo-tippen-2026-12-22.md`): Die Liste baute für
## jede Einzelabfrage eine Lesesicht neu, je Bild über hundert. Die Sicht der Fracht wächst mit der wartenden Ladung, darum
## stieg die Bildzeit nach 48 Stunden auf ein Vielfaches. ADR-0005 Abschnitt 3 und ADR-0007: Die Darstellung liest aus dem
## Snapshot; nur was er nicht trägt, kommt aus dem Register, je Aufruf höchstens einmal.
extends GdUnitTestSuite

const SCHLUESSEL: Array[StringName] = [&"engpass", &"fracht", &"liniennetz", &"schiffe"]
## Weit über jeder Frachtberg-Schwelle, damit die Liste einen Eintrag hat.
const WARTEND_TEU: int = 100_000
const SPIELER: int = KommandoDienst.BESITZER_SPIELER


## Zählt die Bauten je Schlüssel, die der Leser am Register auslöst.
class Zaehler extends LesesichtRegister:
	var quelle: LesesichtRegister = null
	var bauten: Dictionary[StringName, int] = {}

	func sicht(schluessel: StringName) -> Lesesicht:
		bauten[schluessel] = bauten.get(schluessel, 0) + 1
		return quelle.sicht(schluessel)

	func laufzeit_s() -> int:
		return quelle.laufzeit_s()


var _aufbau: EchterKernAufbau = null
var _zaehler: Zaehler = null


func before_test() -> void:
	_aufbau = EchterKernAufbau.bauen()
	assert_array(_aufbau.startfehler).is_empty()
	assert_bool(_aufbau.gruenden()).is_true()
	_aufbau.bestuecken()
	_zaehler = Zaehler.new()
	_zaehler.quelle = _aufbau.kern.lesesicht_register()


func _quelle() -> Callable:
	return HostOberflaeche.brennpunkt_liste_quelle(_zaehler, _aufbau.befund, SPIELER)


func _frachtberg_anlegen() -> void:
	(_aufbau.system(&"fracht") as Fracht).zustand().ladung_anlegen(1, 2, WARTEND_TEU, 0, 1, _aufbau.uhr.jetzt_s())


func _als_text(liste: BrennpunktListe) -> Array[String]:
	var aus: Array[String] = [str(liste.gesamt)]
	for b: Brennpunkt in liste.eintraege:
		aus.append("%d/%d/%d/%d/%s" % [b.art, b.hafen, b.linie, b.schwere, b.gruende])
	return aus


# Die Liste wie bisher: jede Einzelabfrage liest das Register neu.
func _ohne_merken() -> BrennpunktListe:
	var a: HostBrennpunkte.Adapter = HostBrennpunkte.bauen(_aufbau.kern.lesesicht_register(), _aufbau.befund)
	return BrennpunkteLesesicht.liste_lesen(SPIELER, a.quellen, _aufbau.befund.brennpunkte_regeln, Fehlerzaehler.new())


func test_ohne_sichten_im_snapshot_baut_ein_aufruf_jede_sicht_hoechstens_einmal() -> void:
	_quelle().call(Snapshot.new())

	assert_dict(_zaehler.bauten).is_not_empty()
	for k: StringName in _zaehler.bauten:
		assert_int(_zaehler.bauten[k]).override_failure_message("%s: %d Bauten" % [k, _zaehler.bauten[k]]).is_equal(1)


func test_mit_sichten_im_snapshot_baut_ein_aufruf_keine_sicht() -> void:
	var port: LesesichtPort = _aufbau.kern.lesesicht_port()
	port.sichten_anmelden(SCHLUESSEL)

	_quelle().call(port.snapshot())

	assert_dict(_zaehler.bauten).is_empty()


func test_liste_gleicht_der_liste_aus_einzelabfragen() -> void:
	_frachtberg_anlegen()
	var port: LesesichtPort = _aufbau.kern.lesesicht_port()
	port.sichten_anmelden(SCHLUESSEL)
	var erwartet: Array[String] = _als_text(_ohne_merken())
	assert_int(erwartet.size()).is_greater(1)

	assert_array(_als_text(_quelle().call(port.snapshot()))).is_equal(erwartet)
	assert_array(_als_text(_quelle().call(Snapshot.new()))).is_equal(erwartet)
	assert_array(_als_text(_quelle().call(null))).is_equal(erwartet)


func test_naechster_aufruf_sieht_den_neuen_stand() -> void:
	var quelle: Callable = _quelle()
	var vorher: BrennpunktListe = quelle.call(null)

	_frachtberg_anlegen()

	assert_int((quelle.call(null) as BrennpunktListe).gesamt).is_greater(vorher.gesamt)
