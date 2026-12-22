## Tests des Rückkehr-Halbblatts (Zeitraffer-Story 014; ZR AC-18, AC-21; GDD `zeitraffer-rueckkehr-logbuch.md`
## Regeln 12 und 14, F8). Prüft Kopf, Höhe, Scrollbereich und Knopf, Reihenfolge, leere Blöcke und die Zieh-Schwelle.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/zeitraffer/rueckkehr_halbblatt.tscn"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## Bildmaß der Referenz (390 × 844 dp).
const BILD: Vector2i = Vector2i(390, 844)
## Montag 19:40 Weltzeit (`neu_ab_s`).
const KOPF_T_S: int = 4 * 86400 + 19 * 3600 + 40 * 60
## 14 h Abwesenheit.
const ABW_S: int = 14 * 3600
## Abstand der Beispiel-Einträge in s.
const SCHRITT_S: int = 600
## Höchsthöhe bei 844 dp und 45 % (AC-21).
const HOEHE_MAX_844: int = 380


func _pct() -> int:
	return int((JSON.parse_string(FileAccess.get_file_as_string(PFAD_REGELN)) as Dictionary)["blatt_hoehe_max"])


func _blatt() -> RueckkehrHalbblatt:
	var hb: RueckkehrHalbblatt = (load(SZENE) as PackedScene).instantiate() as RueckkehrHalbblatt
	add_child(auto_free(hb))
	hb.einrichten(ZeitrafferBildWerte.laden(), ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)),
			_pct(), BILD)
	return hb


func _warten() -> void:
	for i: int in 4:
		await get_tree().process_frame


func _eintraege(n: int) -> Array[LogbuchListe.Eintrag]:
	var liste: Array[LogbuchListe.Eintrag] = []
	for i: int in n:
		var e: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
		e.zeile = LogbuchQuelle.Zeile.new(KOPF_T_S + (i + 1) * SCHRITT_S, 1, i, 0)
		liste.append(e)
	return liste


func _fertig() -> Dictionary:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.stufe = 2
	d.stufe_text = "Plus · mittel"
	d.satz = "Mehr Abfahrten, weniger Ladung blieb liegen."
	d.betrag_text = "+6 300,00 Geld"
	return {"daten": d, "rechnet": false}


func _rechnet() -> Dictionary:
	return {"daten": null, "rechnet": true}


func _namen(hb: RueckkehrHalbblatt) -> Array[String]:
	var namen: Array[String] = []
	for k: Node in hb.find_child("Inhalt", true, false).get_children():
		namen.append(String(k.name))
	return namen


func test_kopf_und_unterzeile() -> void:
	var hb: RueckkehrHalbblatt = _blatt()
	hb.inhalt_setzen(KOPF_T_S, ABW_S, [_rechnet(), _fertig()], _eintraege(2))
	await _warten()
	assert_str((hb.find_child("Kopf", true, false) as Label).text).is_equal("Seit Mo 19:40")
	assert_str((hb.find_child("Unterzeile", true, false) as Label).text).is_equal("14 h · 2 Fenster")


func test_hoehe_formel() -> void:
	assert_int(RueckkehrHalbblatt.hoehe(1000, BILD.y, 45)).is_equal(HOEHE_MAX_844)
	assert_int(RueckkehrHalbblatt.hoehe(200, BILD.y, 45)).is_equal(200)


func test_30_eintraege_hoehe_scroll_und_knopf() -> void:
	var oberkanten: Array[int] = []
	var hb: RueckkehrHalbblatt = _blatt()
	hb.oberkante_geaendert.connect(func(y: int) -> void: oberkanten.append(y))
	hb.inhalt_setzen(KOPF_T_S, ABW_S, [_rechnet(), _fertig()], _eintraege(30))
	await _warten()
	assert_int(hb.blatt_hoehe()).is_less_equal(HOEHE_MAX_844)
	assert_int(int(hb.size.y)).is_equal(hb.blatt_hoehe())
	assert_bool(oberkanten.is_empty()).is_false()
	assert_int(oberkanten.back()).is_equal(BILD.y - hb.blatt_hoehe())
	var liste: ScrollContainer = hb.find_child("Liste", true, false) as ScrollContainer
	var weiter: Control = hb.find_child("Weiter", true, false) as Control
	assert_object(liste).is_not_null()
	assert_object(weiter).is_not_null()
	assert_bool(liste.is_ancestor_of(weiter)).is_false()
	var inhalt: Control = hb.find_child("Inhalt", true, false) as Control
	assert_bool(inhalt.get_combined_minimum_size().y > liste.size.y).is_true()
	assert_bool(weiter.get_global_rect().end.y <= BILD.y).is_true()


func test_reihenfolge_fenster_und_eintraege() -> void:
	var verlauf: Array[LogbuchListe.Eintrag] = _eintraege(2)
	var hinweis: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
	hinweis.text_schluessel = LogbuchListe.HINWEIS_NICHT_GEHALTEN
	verlauf.push_front(hinweis)
	var hb: RueckkehrHalbblatt = _blatt()
	hb.inhalt_setzen(KOPF_T_S, ABW_S, [_rechnet(), _fertig()], verlauf)
	await _warten()
	assert_array(_namen(hb)).contains_exactly(["NachweisKopf", "Fenster0", "Fenster1", "VerlaufKopf", "Eintrag0",
			"Eintrag1", "Eintrag2"])
	var inhalt: Node = hb.find_child("Inhalt", true, false)
	assert_str((inhalt.get_node("Fenster0") as Label).text).is_equal("Nachweis wird gerechnet")
	assert_bool(inhalt.get_node("Fenster1") is Ergebniskarte).is_true()
	assert_str((inhalt.get_node("Eintrag0/Text") as Label).text).is_equal("Ältere Einträge nicht gehalten")
	assert_str((inhalt.get_node("Eintrag1/Zeit") as Label).text).is_equal("Mo 19:50")
	assert_str((inhalt.get_node("Eintrag2/Zeit") as Label).text).is_equal("Mo 20:00")


func test_leerer_block_entfaellt_samt_ueberschrift() -> void:
	var nur_verlauf: RueckkehrHalbblatt = _blatt()
	nur_verlauf.inhalt_setzen(KOPF_T_S, ABW_S, [], _eintraege(2))
	var nur_nachweis: RueckkehrHalbblatt = _blatt()
	var leer: Array[LogbuchListe.Eintrag] = []
	nur_nachweis.inhalt_setzen(KOPF_T_S, ABW_S, [_fertig()], leer)
	await _warten()
	assert_array(_namen(nur_verlauf)).contains_exactly(["VerlaufKopf", "Eintrag0", "Eintrag1"])
	assert_array(_namen(nur_nachweis)).contains_exactly(["NachweisKopf", "Fenster0"])


func test_schwelle_30_prozent() -> void:
	assert_bool(RueckkehrHalbblatt.logbuch_schwelle_erreicht(30, 100)).is_false()
	assert_bool(RueckkehrHalbblatt.logbuch_schwelle_erreicht(31, 100)).is_true()
	assert_bool(RueckkehrHalbblatt.logbuch_schwelle_erreicht(114, HOEHE_MAX_844)).is_false()
	assert_bool(RueckkehrHalbblatt.logbuch_schwelle_erreicht(115, HOEHE_MAX_844)).is_true()
	assert_bool(RueckkehrHalbblatt.logbuch_schwelle_erreicht(10, 0)).is_false()


func test_ziehen_beendet_sendet_logbuch_neu() -> void:
	var gesendet: Array[bool] = []
	var hb: RueckkehrHalbblatt = _blatt()
	hb.logbuch_neu_verlangt.connect(func(aus_rueckkehr: bool) -> void: gesendet.append(aus_rueckkehr))
	hb.inhalt_setzen(KOPF_T_S, ABW_S, [_rechnet(), _fertig()], _eintraege(30))
	await _warten()
	assert_bool(hb.ziehen_beendet(hb.blatt_hoehe() * 30 / 100)).is_false()
	assert_bool(gesendet.is_empty()).is_true()
	assert_bool(hb.ziehen_beendet(hb.blatt_hoehe())).is_true()
	assert_array(gesendet).contains_exactly([true])


func test_werte_ohne_halbblatt_gelten_startwerte() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ZeitrafferBildWerte.PFAD))
	d.erase("halbblatt")
	(d["texte"] as Dictionary).erase("zr.seit")
	var w: ZeitrafferBildWerte = ZeitrafferBildWerte.aus_text(JSON.stringify(d))
	assert_object(w).is_not_null()
	assert_int(w.hb_rand).is_equal(ZeitrafferBildWerte.new().hb_rand)
	assert_str(w.text(ZeitrafferBildWerte.TEXT_SEIT)).is_equal(ZeitrafferBildWerte.TEXTE_HALBBLATT[&"zr.seit"])


# Fensterkopf (GDD nachweis.md, Reihenfolge in der Liste, Punkt 2): Trägt ein Eintrag `kopf`, steht der Kopf als eigene Zeile
# davor; die Unterzeile zählt dann Fenster (Einträge mit Kopf), nicht Karten.
func test_fensterkopf_steht_vor_der_ersten_karte_und_unterzeile_zaehlt_fenster() -> void:
	var rechnend: Dictionary = _rechnet()
	rechnend["kopf"] = "Fenster ab Mo 18:40"
	var erste: Dictionary = _fertig()
	erste["kopf"] = "Fenster ab Mo 20:00 · 8 h"
	var hb: RueckkehrHalbblatt = _blatt()
	var leer: Array[LogbuchListe.Eintrag] = []
	hb.inhalt_setzen(KOPF_T_S, ABW_S, [rechnend, erste, _fertig()], leer)
	await _warten()
	assert_array(_namen(hb)).contains_exactly(["NachweisKopf", "FensterKopf0", "Fenster0", "FensterKopf1", "Fenster1",
			"Fenster2"])
	var inhalt: Node = hb.find_child("Inhalt", true, false)
	assert_str((inhalt.get_node("FensterKopf1") as Label).text).is_equal("Fenster ab Mo 20:00 · 8 h")
	assert_str((hb.find_child("Unterzeile", true, false) as Label).text).ends_with("· 2 Fenster")


# Fracht AC-63: Die Rückkehr-Ansicht nennt die Summe der in der Abwesenheit abgelieferten TEU als Teil der Unterzeile,
# mit Leerzeichen je drei Stellen; ohne Ablieferung entfällt der Teil.
func test_unterzeile_nennt_abgelieferte_teu() -> void:
	var hb: RueckkehrHalbblatt = _blatt()
	hb.inhalt_setzen(KOPF_T_S, ABW_S, [_rechnet(), _fertig()], _eintraege(2), Callable(), 1240)
	await _warten()
	assert_str((hb.find_child("Unterzeile", true, false) as Label).text).is_equal(
			"14 h · 2 Fenster · abgeliefert 1 240 TEU")


func test_unterzeile_ohne_ablieferung_ohne_teu() -> void:
	var hb: RueckkehrHalbblatt = _blatt()
	hb.inhalt_setzen(KOPF_T_S, ABW_S, [_rechnet(), _fertig()], _eintraege(2), Callable(), 0)
	await _warten()
	assert_str((hb.find_child("Unterzeile", true, false) as Label).text).is_equal("14 h · 2 Fenster")
