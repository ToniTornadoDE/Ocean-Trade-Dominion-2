## Nachweis Story 022, AC-1: Rundlauf der Fensterdaten über den echten Kern ([EchterKernAufbau]) und den echten Wertbaum-Kodierer.
extends GdUnitTestSuite

const SPIELER: int = 1
const STUFE_A: int = 2
const STUFE_B: int = 3

var _a: EchterKernAufbau
var _nachweis: Nachweis


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	_nachweis = Nachweis.new()
	_a.kern.nachweis_anmelden(_nachweis)
	_nachweis.planer_quelle_setzen(_a.kern.kontroll_planer)
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_a.abarbeiten()


func _eingriff(stufe: int) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten = {Liniennetz.NUTZ_LINIE: EchterKernAufbau.LINIE, Liniennetz.NUTZ_STUFE: stufe, KommandoDienst.NUTZ_EINGRIFF: true}
	return _a.kern.zwischenstand_ablauf().senden(k, _a.kern.spielzeit_s())


## Der Platz, den der Kern beim Verstecken des Tabs schreibt, als Abschnittstabelle.
func _platz() -> Dictionary:
	_a.kern.sichtbarkeit_setzen(false)
	var name: StringName = &"A" if _a.speicher.platz_nummer(&"A") >= _a.speicher.platz_nummer(&"B") else &"B"
	var roh: Array = bytes_to_var(_a.speicher.platz_bytes(name)) as Array
	return roh[0] as Dictionary


## Zwei Eingriffe, danach läuft der Kern, bis die Kontrollverläufe Werte haben.
func _fenster_erzeugen() -> void:
	assert_bool(_eingriff(STUFE_A).angenommen).is_true()
	_a.live(1_000, 100)
	assert_bool(_eingriff(STUFE_B).angenommen).is_true()
	_a.live(300_000, 100)


func _kodiert(wert: Variant) -> PackedByteArray:
	var k: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(wert)
	assert_bool(k.ok).override_failure_message(k.fehler_text).is_true()
	return k.bytes


## Das Fenster steht im Abschnitt `fenster` des Platzes, geht durch den Wertbaum-Kodierer und kommt über den Ladeweg des Kerns
## (`laden_starten`, `Kern._nachweis_nach_laden`) wortgleich in den Nachweis zurück.
func test_ac1_fenster_im_platz_kommt_nach_dem_laden_wortgleich_zurueck() -> void:
	_fenster_erzeugen()
	var vorher: Variant = _nachweis.fensterdaten_lesen()
	assert_object(vorher).is_not_null()
	assert_int((_nachweis.fensterdaten_lesen() as Dictionary)["eintraege"].size()).is_equal(2)
	var platz: Dictionary = _platz()
	var abschnitt: Dictionary = platz[String(Kern.FENSTER_SCHLUESSEL)] as Dictionary
	assert_array(_kodiert(abschnitt["nachweis"] as Dictionary)).is_equal(_kodiert(vorher))
	var gelesen: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(_kodiert(abschnitt))
	assert_bool(gelesen.ok).is_true()
	var fenster: Dictionary = gelesen.wert as Dictionary
	var stand: LadeStand = _a.stand_sichern()
	stand.fenster_kern = (fenster["kern"] as Array).duplicate(true)
	stand.fensterdaten = (fenster["nachweis"] as Dictionary).duplicate(true)
	stand.fenster_kontrolle = (fenster["kontrolle"] as Dictionary).duplicate(true)
	_nachweis.zuruecksetzen(null)
	assert_object(_nachweis.fensterdaten_lesen()).is_null()
	assert_bool(_a.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	_a.speicher.ausliefern()
	_a.abarbeiten()
	assert_str(_a.kern.lade_grund()).is_equal(&"")
	assert_int(_nachweis.fenster_anzahl()).is_equal(1)
	assert_int(_nachweis.eintraege().size()).is_equal(2)
	assert_bool(_nachweis.fenster_zu(_nachweis.eintraege()[0].t_z).gestartet).is_true()
	var nachher: Dictionary = _nachweis.fensterdaten_lesen() as Dictionary
	assert_array(_kodiert(nachher["fenster"])).is_equal(_kodiert((vorher as Dictionary)["fenster"]))
	assert_array(_kodiert(nachher["eintraege"])).is_equal(_kodiert((vorher as Dictionary)["eintraege"]))


## Die Prüfsumme P hängt nicht an den Nachweis-Daten: gleich mit Fenstern und Einträgen und ohne sie.
func test_ac1_pruefsumme_ist_mit_und_ohne_nachweis_daten_gleich() -> void:
	_fenster_erzeugen()
	assert_object(_nachweis.fensterdaten_lesen()).is_not_null()
	var mit: String = _a.summe()
	assert_bool(mit.begins_with(EchterKernAufbau.SUMME_UNGUELTIG)).is_false()
	_nachweis.zuruecksetzen(null)
	assert_str(_a.summe()).is_equal(mit)
