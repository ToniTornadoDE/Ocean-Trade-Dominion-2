## Prüft die Prüfkette von `grundsatz_setzen` (Engpass Story 015; GDD Regel 9, AC-27, Klärung K1).
extends GdUnitTestSuite


func _haus() -> Engpass:
	return Engpass.new(KernEinstellungen.new(), null, null)


func _kommando(fach: Variant, wahl: Variant, besitzer: int = 1) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = &"grundsatz_setzen"
	k.besitzer = besitzer
	k.nutzdaten = {"fach": fach, "wahl": wahl}
	return k


func _grund(haus: Engpass, fach: Variant, wahl: Variant) -> StringName:
	return haus.kommando_pruefen(_kommando(fach, wahl)).grund


func _stand(haus: Engpass) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# AC-27: je ein Fall pro Grund und der angenommene Fall (Text und Name).
func test_ac27_tabelle() -> void:
	var haus: Engpass = _haus()
	assert_that(_grund(haus, "abfahrt", "xyz")).is_equal(&"fach_unbekannt")
	assert_that(_grund(haus, "am_kai", "xyz")).is_equal(&"wahl_unbekannt")
	assert_that(_grund(haus, "am_kai", "voll_laden")).is_equal(&"wahl_unbekannt")
	assert_that(_grund(haus, "am_kai", "zuerst_da")).is_equal(&"wahl_unveraendert")
	assert_that(_grund(haus, &"am_kai", &"zuerst_da")).is_equal(&"wahl_unveraendert")
	var angenommen: PruefErgebnis = haus.kommando_pruefen(_kommando("bei_stau", "kurz_laden"))
	assert_bool(angenommen.angenommen).is_true()
	assert_that(angenommen.grund).is_equal(&"")
	assert_bool(haus.kommando_pruefen(_kommando(&"beim_laden", &"direkt")).angenommen).is_true()


# Zwei Verstöße: der zuerst genannte Grund gilt.
func test_zwei_verstoesse_erster_grund() -> void:
	var haus: Engpass = _haus()
	assert_that(_grund(haus, "abfahrt", "xyz")).is_equal(&"fach_unbekannt")
	assert_that(_grund(haus, "am_kai", "zuerst_da_xyz")).is_equal(&"wahl_unbekannt")


# Fehlende oder falsche Nutzdaten lehnen mit dem ersten Grund ab, ohne Fehler.
func test_nutzdaten_fehlen_oder_falsch() -> void:
	var haus: Engpass = _haus()
	var leer: Kommando = Kommando.new()
	leer.art = &"grundsatz_setzen"
	leer.besitzer = 1
	assert_that(haus.kommando_pruefen(leer).grund).is_equal(&"fach_unbekannt")
	assert_that(_grund(haus, 5, "x")).is_equal(&"fach_unbekannt")
	assert_that(_grund(haus, "am_kai", 5)).is_equal(&"wahl_unbekannt")


# Die geltende Wahl gehört dem Besitzer; ein anderer Besitzer behält den Standard.
func test_geltende_wahl_je_besitzer() -> void:
	var haus: Engpass = _haus()
	haus.zustand().grundsaetze(2).am_kai = &"dichter_takt"
	assert_that(haus.kommando_pruefen(_kommando("am_kai", "dichter_takt", 2)).grund).is_equal(&"wahl_unveraendert")
	assert_bool(haus.kommando_pruefen(_kommando("am_kai", "dichter_takt", 1)).angenommen).is_true()
	assert_bool(haus.kommando_pruefen(_kommando("am_kai", "zuerst_da", 2)).angenommen).is_true()


# Fremde Art: unbekannte_art, kein Fehlerzähler.
func test_fremde_art() -> void:
	var haus: Engpass = _haus()
	var k: Kommando = _kommando("am_kai", "dichter_takt")
	k.art = &"kais_setzen"
	var e: PruefErgebnis = haus.kommando_pruefen(k)
	assert_bool(e.angenommen).is_false()
	assert_that(e.grund).is_equal(&"unbekannte_art")


# Wirkungsfrei: P samt Zählern bleibt nach jedem Aufruf gleich; kein Fehler an E.
func test_pruefung_wirkungsfrei() -> void:
	var haus: Engpass = _haus()
	haus.zustand().grundsaetze(2).bei_stau = &"kurz_laden"
	var p: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p.belegt = 1
	haus.zustand().paar_setzen(1, 3, p)
	var e_zaehler: Fehlerzaehler = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(e_zaehler))
	var vorher: Array = _stand(haus)
	var anzahl_paare: int = haus.zustand().paar_anzahl()
	var besitzer_vorher: Array[int] = haus.zustand().grundsatz_besitzer()
	var faelle: Array = [["abfahrt", "xyz"], ["am_kai", "xyz"], ["am_kai", "zuerst_da"],
			["bei_stau", "kurz_laden"], ["am_kai", "dichter_takt"]]
	for besitzer: int in [1, 2, 7, 0]:
		for f: Array in faelle:
			haus.kommando_pruefen(_kommando(f[0], f[1], besitzer))
	assert_array(_stand(haus)).is_equal(vorher)
	assert_int(haus.zustand().paar_anzahl()).is_equal(anzahl_paare)
	assert_array(haus.zustand().grundsatz_besitzer()).is_equal(besitzer_vorher)
	assert_int(e_zaehler.wert).is_equal(0)
	assert_int(haus.fehlerzaehler()).is_equal(0)


# K1: ein angenommenes Kommando trägt im Kommando-Log den Namen, keine Nummer.
func test_k1_name_im_log() -> void:
	var haus: Engpass = _haus()
	assert_array(haus.kommandoarten()).is_equal([&"grundsatz_setzen"])
	var k: Kommando = _kommando(&"bei_stau", &"kurz_laden")
	assert_bool(haus.kommando_pruefen(k).angenommen).is_true()
	var log: KommandoLog = KommandoLog.new()
	assert_int(log.anhaengen(KommandoLog.kopiere_kommando(k))).is_equal(0)
	var eintrag: Dictionary = log.als_wertbaum()[0]
	assert_that(eintrag["art"]).is_equal("grundsatz_setzen")
	assert_int(typeof(eintrag["art"])).is_equal(TYPE_STRING)
