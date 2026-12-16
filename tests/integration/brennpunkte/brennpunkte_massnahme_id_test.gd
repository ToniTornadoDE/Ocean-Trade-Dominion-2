## Jede Maßnahme ein Kommando mit eigener Eingriffs-ID, ohne Kosten (Brennpunkte Story 016; GDD Regeln 1 und 14,
## AC-6, AC-24, Edge Cases „gegenläufige Maßnahmen“ und „Maßnahme zurücknehmen“; TR-brennpunkte-001).
## Echter Kern mit echtem Liniennetz, Schiffe und Engpass. Den Sender spielt das Testgerüst über
## [method KommandoDienst.kommando_senden]; Brennpunkte selbst sendet nie. Die Buchungs-Lesesicht der Wirtschaft ist
## nicht Teil dieses Aufbaus; es gilt das [BmWaDouble] (Kontostand) und der Betrag jedes Logeintrags.
extends GdUnitTestSuite

const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const A: int = (1 << 23) + 1
const B: int = (1 << 23) + 2
const C: int = (1 << 23) + 3
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const STAU_DAUER_S: int = 14400
const KONTO_START: int = 5000


## Ein Aufbau mit dem echten Kern und den drei echten Fachsystemen.
class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var netz: Liniennetz
	var schiffe: SchiffeSystem
	var engpass: Engpass
	var wa: BmWaDouble = BmWaDouble.new()


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var block: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	a.kern.rueckstand_max_setzen(block[&"live_rueckstand_max_s"] as int)
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	a.netz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, SchiffeFixture.welt_leser())
	a.schiffe = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	var ep: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(STAU_DAUER_S, 600, 60, 1200, 6, 300, 120)
	assert_bool(ep.ok()).is_true()
	a.engpass = Engpass.new(KernEinstellungen.new(), ep.regeldaten, SchiffeFixture.welt_leser())
	a.kern.api_anmelden(&"liniennetz", &"LiniennetzApi", a.netz.api())
	a.kern.api_anmelden(&"schiffe", &"SchiffeApi", a.schiffe.api())
	a.kern.api_anmelden(&"schiffe", &"UmlaufQuelle", a.schiffe.umlauf_quelle())
	a.kern.api_anmelden(&"fracht", &"FrachtApi", FrachtDouble.new())
	a.kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	a.kern.api_anmelden(&"engpass", &"EngpassApi", a.engpass.api())
	var vorgaben: Dictionary = {&"liniennetz": a.netz, &"schiffe": a.schiffe, &"engpass": a.engpass}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	a.kern._nach_laden_ableiten(false)
	a.kern.stand_uebernehmen(a.sz.uhr.jetzt_s())
	a.kern.zeit_pruefen()
	assert_str(String(a.kern.zustand())).is_equal("live")
	for linie: int in [A, B, C]:
		var haefen: Array[int] = [1, 2, 3]
		a.netz.zustand().setzen(Linie.new(linie, SPIELER, haefen, 1))
	# Vier freie Schiffe des Spielers: reichen für `schiffszahl_setzen(A, 3)` und `(C, 1)`.
	for i: int in 4:
		a.schiffe.zustand().schiff_setzen(Schiff.new(1001 + i, SPIELER, &"1", 1))
	a.wa.kontostand_setzen(SPIELER, KONTO_START)
	return a


# Das Testgerüst als Sender: ein Kommando über den Kern-Port, mit Antrag auf eine Eingriffs-ID.
func _senden(a: Aufbau, art: StringName, nutzdaten: Dictionary) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = SPIELER
	k.nutzdaten = nutzdaten.duplicate()
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var e: PruefErgebnis = a.kern.kommando_dienst().kommando_senden(k)
	a.sz.speicher.ausliefern()
	return e


func _takt(a: Aufbau, linie: int, stufe: int) -> PruefErgebnis:
	return _senden(a, &"takt_setzen", {"linie": linie, "stufe": stufe})


func _schiffszahl(a: Aufbau, linie: int, soll: int) -> PruefErgebnis:
	return _senden(a, &"schiffszahl_setzen", {"linie": linie, "soll": soll})


func _grundsatz(a: Aufbau, fach: StringName, wahl: StringName) -> PruefErgebnis:
	return _senden(a, &"grundsatz_setzen", {"fach": fach, "wahl": wahl})


func _log(a: Aufbau) -> Array[LogEintrag]:
	return a.kern.lesesicht_port().log_lesen(0, 100)


# Lässt den Kern Sekunden vorrücken, bis die Kommandos der Sekunde angewendet sind.
func _anwenden(a: Aufbau, sekunden: int = 3) -> void:
	for i: int in sekunden:
		a.kern.bild()
		a.sz.uhr.vorwaerts(1)
		a.kern.zeit_pruefen()
	a.kern.bild()


func _ids(eintraege: Array[LogEintrag]) -> Array[int]:
	var ids: Array[int] = []
	for e: LogEintrag in eintraege:
		ids.append(e.eingriff_id)
	return ids


func test_ac6_drei_massnahmen_dreier_wege_drei_aufeinanderfolgende_ids() -> void:
	var a: Aufbau = _bauen()
	# Am Brennpunkt (Kandidat aus der Lesesicht), im Grundsätze-Blatt, im Linien-Panel (ohne Brennpunkt).
	var takt: PruefErgebnis = _takt(a, B, 2)
	var grundsatz: PruefErgebnis = _grundsatz(a, &"bei_stau", &"kurz_laden")
	var zahl: PruefErgebnis = _schiffszahl(a, A, 3)
	for e: PruefErgebnis in [takt, grundsatz, zahl]:
		assert_bool(e.angenommen).is_true()
		assert_int(e.eingriff_id).is_not_equal(0)
	var eintraege: Array[LogEintrag] = _log(a)
	assert_int(eintraege.size()).is_equal(3)
	var arten: Array[StringName] = [&"takt_setzen", &"grundsatz_setzen", &"schiffszahl_setzen"]
	for i: int in 3:
		assert_str(String(eintraege[i].art)).is_equal(String(arten[i]))
		assert_int(eintraege[i].besitzer).is_equal(SPIELER)
		assert_bool(BrennpunkteBearbeitet.ist_massnahme(eintraege[i])).is_true()
	var ids: Array[int] = _ids(eintraege)
	assert_int(ids[0]).is_not_equal(0)
	assert_int(ids[1]).is_equal(ids[0] + 1)
	assert_int(ids[2]).is_equal(ids[1] + 1)
	assert_array(ids).contains_exactly([takt.eingriff_id, grundsatz.eingriff_id, zahl.eingriff_id])
	# Kein Bündel: jeder Logeintrag trägt genau ein Kommando, die Liste der Maßnahmen hat drei Einträge.
	assert_int(BrennpunkteBearbeitet.massnahmen_lesen(a.kern.lesesicht_port()).size()).is_equal(3)
	assert_int(BrennpunkteBearbeitet.massnahmen_im_fenster(a.kern.lesesicht_port())).is_equal(3)


func test_ac6_ids_kommen_aus_dem_kern_zaehler_und_laufen_ueber_eine_ablehnung_hinweg_nicht_weiter() -> void:
	var a: Aufbau = _bauen()
	var erste: PruefErgebnis = _takt(a, A, 2)
	# Abgelehnt (Stufe außerhalb der Tabelle): keine ID, kein Logeintrag, der Zähler rückt nicht.
	var abgelehnt: PruefErgebnis = _takt(a, A, 99)
	assert_bool(abgelehnt.angenommen).is_false()
	var zweite: PruefErgebnis = _takt(a, A, 3)
	assert_int(zweite.eingriff_id).is_equal(erste.eingriff_id + 1)
	assert_int(_log(a).size()).is_equal(2)


func test_ac24_gleiche_sekunde_zwei_massnahmen_ohne_buchung_und_ruecknahme_mit_neuer_id() -> void:
	var a: Aufbau = _bauen()
	var kontostand: int = a.wa.kontostand(SPIELER)
	var takt: PruefErgebnis = _takt(a, A, 2)
	var zahl: PruefErgebnis = _schiffszahl(a, C, 1)
	assert_bool(takt.angenommen).is_true()
	assert_bool(zahl.angenommen).is_true()
	# Rücknahme unmittelbar danach: eine neue Maßnahme, keine Sperrfrist.
	var zurueck: PruefErgebnis = _takt(a, A, 3)
	assert_bool(zurueck.angenommen).is_true()
	assert_str(String(zurueck.grund)).is_equal("")
	var ids: Array[int] = [takt.eingriff_id, zahl.eingriff_id, zurueck.eingriff_id]
	assert_array(ids).not_contains([0])
	assert_int(ids[0]).is_not_equal(ids[1])
	assert_int(ids[0]).is_not_equal(ids[2])
	assert_int(ids[1]).is_not_equal(ids[2])
	var eintraege: Array[LogEintrag] = _log(a)
	assert_int(eintraege.size()).is_equal(3)
	# Zeitstempel: die ersten beiden Kommandos liegen in derselben Spielsekunde.
	assert_int(eintraege[0].zeit).is_equal(eintraege[1].zeit)
	# Ohne Kosten: kein Betrag im Log, das Konto der Wirtschaft ändert sich nicht.
	for e: LogEintrag in eintraege:
		assert_int(e.betrag).is_equal(0)
	assert_int(a.wa.kontostand(SPIELER)).is_equal(kontostand)
	# Die Rücknahme wirkt: nach dem Anwenden steht die Linie auf der letzten Stufe.
	_anwenden(a)
	assert_int(a.netz.zustand().linie(A).takt_stufe).is_equal(3)
	assert_int(a.schiffe.zustand().schiffe().size()).is_equal(4)


func test_gegenlaeufige_massnahmen_auf_derselben_linie_eigene_ids_spaetere_gilt() -> void:
	var a: Aufbau = _bauen()
	# Zwei Brennpunkte raten der Linie A entgegengesetzt: erst Stufe 3, dann Stufe 0.
	var erste: PruefErgebnis = _takt(a, A, 3)
	var zweite: PruefErgebnis = _takt(a, A, 0)
	assert_bool(erste.angenommen).is_true()
	assert_bool(zweite.angenommen).is_true()
	assert_int(erste.eingriff_id).is_not_equal(0)
	assert_int(zweite.eingriff_id).is_not_equal(0)
	assert_int(zweite.eingriff_id).is_not_equal(erste.eingriff_id)
	assert_int(_log(a).size()).is_equal(2)
	_anwenden(a)
	assert_int(a.netz.zustand().linie(A).takt_stufe).is_equal(0)
