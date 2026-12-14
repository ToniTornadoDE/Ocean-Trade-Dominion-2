## Prüft das `SR-Double` und das Szenario `LT` (Liniennetz Story 024, AC-12, AC-17, Testvoraussetzungen).
## Das Double steht an der [LiniennetzApi]; der Test baut nur den Aufbau mit der Klasse `Liniennetz`.
extends GdUnitTestSuite

const SZENARIO_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/szenario_lt.json"
const R1_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/regeldaten_r1.json"
const WELT_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/welt_haefen_1_bis_6.json"
const SPIELER: int = 1
const STUFE: int = 3
const T_BEREIT: int = 1794090000
const TAKT_S: int = 21600
const SIEBEN_TAGE_S: int = 7 * 86400
const ABSTAND_S: int = 30000
const UNBEKANNTER_HAFEN: int = 99


func _json(pfad: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(pfad)) as Dictionary


func _zahl(roh: Variant) -> int:
	var e: GanzzahlErgebnis = Ganzzahl.lesen(roh)
	assert_bool(e.ok).is_true()
	return e.wert


func _regeldaten() -> LiniennetzRegeldaten:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.aus_abschnitt(_json(R1_PFAD)["liniennetz"])
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _welt() -> WeltLeser:
	return WeltLeser.aus_abschnitt(_json(WELT_PFAD))


func _haus() -> Liniennetz:
	var haus: Liniennetz = Liniennetz.new(KernEinstellungen.new(), _regeldaten(), _welt())
	haus.fehler_port_setzen(FehlerPort.new())
	return haus


func _linie(haus: Liniennetz, laufnummer: int, haefen: Array[int]) -> int:
	var quelle: int = Kennungen.quelle_bilden(SPIELER, laufnummer)
	haus.zustand().setzen(Linie.new(quelle, SPIELER, haefen, STUFE))
	return quelle


func _double(haus: Liniennetz) -> LiniennetzSrDouble:
	var d: LiniennetzSrDouble = LiniennetzSrDouble.new(haus.api())
	haus._schiffe = d
	return d


func _bytes(haus: Liniennetz) -> PackedByteArray:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = haus.schluessel()
	s.version = haus.version()
	haus.abschnitt_schreiben(s)
	var e: WertbaumKodierer.Ergebnis = s.kodieren()
	assert_bool(e.ok).is_true()
	return e.bytes


func _ac12(reihenfolge: Array[int]) -> Dictionary[int, int]:
	var haus: Liniennetz = _haus()
	var linie: int = _linie(haus, 0, [1, 2] as Array[int])
	var d: LiniennetzSrDouble = _double(haus)
	for schluessel: int in reihenfolge:
		d.bereit_einreihen(schluessel, T_BEREIT, linie, Linie.Richtung.HIN)
	d.ablaufen()
	return d.abfahrt_je_schluessel


func test_ac12_zwei_schiffe_gleiche_sekunde_in_schluesselreihenfolge() -> void:
	var ergebnis: Dictionary[int, int] = _ac12([1, 2] as Array[int])
	assert_int(ergebnis[1]).is_equal(T_BEREIT)
	assert_int(ergebnis[2]).is_equal(T_BEREIT + TAKT_S)


func test_ac12_vertauschte_einfuegefolge_liefert_je_schluessel_dasselbe() -> void:
	var vorwaerts: Dictionary[int, int] = _ac12([1, 2] as Array[int])
	var rueckwaerts: Dictionary[int, int] = _ac12([2, 1] as Array[int])
	assert_dict(rueckwaerts).is_equal(vorwaerts)


func test_ac17_linie_ohne_schiffe_sieben_tage_ohne_aufruf() -> void:
	var haus: Liniennetz = _haus()
	var linie: int = _linie(haus, 0, [1, 2] as Array[int])
	var vorher: PackedByteArray = _bytes(haus)
	var d: LiniennetzSrDouble = _double(haus)
	var linien: Array[int] = [linie]
	d.bereit_im_abstand(linien, T_BEREIT, T_BEREIT + SIEBEN_TAGE_S, ABSTAND_S)
	d.ablaufen()
	assert_array(d.protokoll).is_empty()
	assert_int(haus._fehler_port.wert()).is_equal(0)
	assert_array(_bytes(haus)).is_equal(vorher)
	assert_int(haus.zustand().linie(linie).hin.letzte_abfahrt).is_equal(Linie.KEINE)
	var keine_schiffe: Dictionary[int, int] = {}
	var sicht: LiniennetzLesesicht = LiniennetzLesesicht.aufbauen(haus.zustand(), _regeldaten(),
			_FesterUmlauf.new(), keine_schiffe, T_BEREIT + SIEBEN_TAGE_S)
	assert_int(sicht.linie(linie).lage).is_equal(LageUrteil.Lage.OHNE_SCHIFFE)


func test_mit_schiffen_laufen_die_bereit_zeiten_im_abstand() -> void:
	var haus: Liniennetz = _haus()
	var linie: int = _linie(haus, 0, [1, 2] as Array[int])
	var d: LiniennetzSrDouble = _double(haus)
	d.schiffe_zugeteilt[linie] = 1
	var linien: Array[int] = [linie]
	d.bereit_im_abstand(linien, T_BEREIT, T_BEREIT + 3 * ABSTAND_S, ABSTAND_S)
	d.ablaufen()
	# 3 Bereit-Zeiten je Richtung; Abstand 30000 s über dem Takt 21600 s: jede Abfahrt ist ihre Bereit-Zeit.
	assert_int(d.protokoll.size()).is_equal(6)
	assert_int(d.abfahrt_je_schluessel[0]).is_equal(T_BEREIT)
	assert_int(d.abfahrt_je_schluessel[2]).is_equal(T_BEREIT + 2 * ABSTAND_S)


func test_protokoll_hat_aufrufe_mit_argumenten_und_rueckgabe_in_reihenfolge() -> void:
	var haus: Liniennetz = _haus()
	haus._fracht = load("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd").new() as FrachtApi
	var linie: int = _linie(haus, 0, [1, 2] as Array[int])
	var d: LiniennetzSrDouble = _double(haus)
	var r: LiniennetzApi.Reservierung = d.reservieren(linie, Linie.Richtung.HIN, T_BEREIT)
	d.erfolgt(linie, Linie.Richtung.HIN, T_BEREIT)
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.zeitstempel = T_BEREIT
	k.nutzdaten[Liniennetz.NUTZ_LINIE] = linie
	k.nutzdaten[Liniennetz.NUTZ_STUFE] = 1
	haus.kommando_anwenden(k)
	var neu: Array[int] = d.neu(linie, Linie.Richtung.HIN, 2, T_BEREIT)
	d.storniert(linie, Linie.Richtung.HIN, 1, T_BEREIT)
	var k2: Kommando = Kommando.new()
	k2.art = Liniennetz.ART_LINIE_AUFLOESEN
	k2.besitzer = SPIELER
	k2.nutzdaten[Liniennetz.NUTZ_LINIE] = linie
	haus.kommando_anwenden(k2)
	assert_array(d.namen()).is_equal([&"abfahrt_reservieren", &"abfahrt_erfolgt", &"takt_geaendert",
			&"abfahrten_neu", &"abfahrt_storniert", &"linie_aufgeloest"] as Array[StringName])
	assert_array(d.protokoll[0].argumente).is_equal([linie, Linie.Richtung.HIN, T_BEREIT])
	assert_int(d.protokoll[0].rueckgabe as int).is_equal(r.t_abfahrt)
	assert_array(d.protokoll[2].argumente).is_equal([linie])
	assert_array(d.protokoll[3].rueckgabe as Array).is_equal(neu)
	# Nur Paare der Matrix (ADR-0005 §8).
	for e: LiniennetzSrDouble.Eintrag in d.protokoll:
		var erlaubt: Array[StringName] = LiniennetzSrDouble.AUFRUFE_AN_LINIENNETZ if e.richtung == &"aus" \
				else LiniennetzSrDouble.EMPFANG_VOM_LINIENNETZ
		assert_bool(erlaubt.has(e.name)).override_failure_message(String(e.name)).is_true()


func test_szenario_lt_liegt_als_fixture_vor() -> void:
	var s: Dictionary = _json(SZENARIO_PFAD)
	assert_str(s["regeldaten"] as String).is_equal(R1_PFAD)
	assert_int(_zahl(s["bereit_abstand_s"])).is_equal(ABSTAND_S)
	assert_int(_zahl(s["ende_nach_tag"])).is_equal(5)
	var vor: Dictionary = s["bereit_vor_taktwechsel"]
	assert_int((vor["hin_s_vorher"] as Array).size()).is_equal(3)
	assert_int((vor["zurueck_s_vorher"] as Array).size()).is_equal(2)
	for sek: Variant in (vor["hin_s_vorher"] as Array) + (vor["zurueck_s_vorher"] as Array):
		assert_bool(_zahl(sek) > 0 and _zahl(sek) <= 3600).is_true()
	var folge: Array[String] = []
	for k: Dictionary in s["kommandos"]:
		var haefen: Array = k["haefen"]
		folge.append("%s:%s:%s:%s" % [k["tag"], k["art"], k["besitzer"], ",".join(PackedStringArray(haefen))])
	assert_array(folge).is_equal([
		"0:linie_anlegen:1:1,2", "0:linie_anlegen:1:2,3,4", "0:linie_anlegen:2:5,6",
		"2:takt_setzen:1:1,2", "3:linie_aufloesen:1:2,3,4", "4:linie_anlegen:1:1,3"] as Array[String])
	var takt: Dictionary = (s["kommandos"] as Array)[3]
	assert_int(_zahl(takt["stufe"])).is_equal(1)
	assert_int(_zahl(takt["wartende_hin"])).is_equal(2)
	assert_int(_zahl(takt["wartende_zurueck"])).is_equal(1)
	for k: Dictionary in s["kommandos"]:
		if k["art"] == "linie_anlegen":
			assert_int(_zahl(k["stufe"])).is_equal(STUFE)


func test_welt_fixture_hat_haefen_1_bis_6_und_99_ist_unbekannt() -> void:
	var welt: WeltLeser = _welt()
	for h: int in [1, 2, 3, 4, 5, 6]:
		assert_bool(welt.hat_kennung(WeltLeser.ART_HAFEN, h)).is_true()
	assert_bool(welt.hat_kennung(WeltLeser.ART_HAFEN, UNBEKANNTER_HAFEN)).is_false()


## Umlaufquelle mit festem Wert, nur damit die Lesesicht sich bauen lässt.
class _FesterUmlauf extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return 100000
