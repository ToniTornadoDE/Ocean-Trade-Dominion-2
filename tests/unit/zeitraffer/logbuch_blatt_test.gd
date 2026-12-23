## Tests des Logbuch-Blatts (Zeitraffer-Story 016; ZR AC-23, AC-24, AC-26, AC-31; KI-Reederei AC-48; GDD
## `zeitraffer-rueckkehr-logbuch.md` Regeln 16, 17 und 19). Prüft Tagesköpfe, Reihenfolge und Lage am Ende, die
## Eintragsarten über die echte Übernahme der Zusammenfassungen, Tipps und das Schließen bei „Öffnen“.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/zeitraffer/logbuch_blatt.tscn"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
const PFAD_BILD: String = "res://assets/data/darstellung/zeitraffer_bild.json"
## Bildmaß der Referenz (390 × 844 dp).
const BILD: Vector2i = Vector2i(390, 844)
const TAG: int = 86400
const STUNDE: int = 3600
## Besuchspause für die Regeldatei (nur Haltung, ohne Einfluss auf die Prüfung).
const BESUCH_PAUSE_S: int = 600
## Nummern der Zusammenfassungen im Doppel (Tabellen wie beim Host).
const NR_STICHTAG: int = 1
const NR_PLANEN: int = 2
const NR_BEGINN: int = 3
const NR_ENDE: int = 4
const NR_LINIE: int = 1
const NR_REGION: int = 2
const NR_KREDIT: int = 3
const NR_EIGEN: int = 4
## Spieler und KI-Reederei „Südkreuz“.
const SPIELER: int = 0
const SUEDKREUZ: int = 2
const AFRIKA: int = 5
const SANTOS: int = 11
const DAKAR: int = 12
const SALDO: int = 9440000


## Lesesicht-Doppel: liefert nur den Ring der Zusammenfassungen.
class RingPort:
	extends LesesichtPort
	var ring: PackedInt64Array = PackedInt64Array()

	func snapshot() -> Snapshot:
		return null

	func kern_status() -> KernStatus:
		return null

	func log_lesen(_ab_index: int, _max_n: int) -> Array[LogEintrag]:
		return []

	func zusammenfassungen_lesen(ab_folge: int, max_n: int) -> PackedInt64Array:
		var w: int = LogbuchZusammenfassungen.WERTE_JE_EINTRAG
		return ring.slice(ab_folge * w, mini(ring.size(), (ab_folge + max_n) * w))

	func zusammenfassungen_ende() -> int:
		return ring.size() / LogbuchZusammenfassungen.WERTE_JE_EINTRAG

	func zusammenfassungen_verworfen() -> int:
		return 0

	func eintrag(zeit: int, nummer: int, besitzer: int, w4: int = 0, w5: int = 0) -> void:
		ring.append_array(PackedInt64Array([zeit, nummer, 0, besitzer, w4, w5]))


func _werte() -> ZeitrafferBildWerte:
	return ZeitrafferBildWerte.laden()


func _blatt() -> LogbuchBlatt:
	var lb: LogbuchBlatt = (load(SZENE) as PackedScene).instantiate() as LogbuchBlatt
	add_child(auto_free(lb))
	lb.einrichten(_werte(), ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)), BILD)
	return lb


func _warten() -> void:
	for i: int in 6:
		await get_tree().process_frame


func _eintrag(z: LogbuchQuelle.Zeile) -> LogbuchListe.Eintrag:
	var e: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
	e.zeile = z
	return e


func _hinweis() -> LogbuchListe.Eintrag:
	var e: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
	e.text_schluessel = LogbuchListe.HINWEIS_NICHT_GEHALTEN
	return e


func _fenster(beginn_s: int, kerbe: bool, bezug: Variant) -> Dictionary:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.stufe = 2
	d.stufe_text = "Plus · mittel"
	d.satz = "Linie Nord · Takt 8 h"
	d.betrag_text = "+6 300,00 Geld"
	d.kerbe = kerbe
	return {"daten": d, "beginn_s": beginn_s, "bezug": bezug}


func _namen(art: StringName, wert: int) -> String:
	var tabelle: Dictionary = {
		LogbuchBlatt.NAME_REEDEREI: {SUEDKREUZ: "Südkreuz"},
		LogbuchBlatt.NAME_REGION: {AFRIKA: "Afrika"},
		LogbuchBlatt.NAME_HAFEN: {SANTOS: "Santos", DAKAR: "Dakar"},
	}
	return (tabelle.get(art, {}) as Dictionary).get(wert, "")


func _kinder(lb: LogbuchBlatt) -> Array[Node]:
	return lb.find_child("Inhalt", true, false).get_children()


func _zaehlen(lb: LogbuchBlatt) -> Dictionary:
	var n: Dictionary = {}
	for k: Node in _kinder(lb):
		var art: StringName = k.get_meta(&"art", &"")
		n[art] = int(n.get(art, 0)) + 1
	return n


# Fünf Tage mit je zwei Abrechnungen (06:00, 18:00); ein Fenster am Tag 3 um 10:00.
func _fuenf_tage() -> Array[LogbuchListe.Eintrag]:
	var v: Array[LogbuchListe.Eintrag] = [_hinweis()]
	for tag: int in 5:
		for h: int in [6, 18]:
			v.append(_eintrag(LogbuchQuelle.Zeile.new(tag * TAG + h * STUNDE, LogbuchUebernahme.ART_ABRECHNUNG, SPIELER,
					tag * 1000 + h)))
	return v


func test_ac23_alle_tageskoepfe_chronologisch_und_fenster_am_beginn() -> void:
	var lb: LogbuchBlatt = _blatt()
	lb.inhalt_setzen(_fuenf_tage(), [_fenster(3 * TAG + 10 * STUNDE, true, 1)], 0, 4 * TAG + 20 * STUNDE)
	lb.oeffnen(LogbuchBlatt.Filter.ALLE)
	await _warten()
	var namen: Array[String] = []
	for k: Node in _kinder(lb):
		namen.append(String(k.name))
	assert_array(namen).is_equal(["Hinweis", "Tag0", "Zeile0", "Zeile1", "Tag1", "Zeile2", "Zeile3", "Tag2", "Zeile4",
			"Zeile5", "Tag3", "Zeile6", "Fenster0", "Zeile7", "Tag4", "Zeile8", "Zeile9"])
	assert_str((lb.find_child("Tag3", true, false) as Label).text).is_equal("GESTERN")
	assert_str((lb.find_child("Tag4", true, false) as Label).text).is_equal("HEUTE")
	assert_str((lb.find_child("Tag0", true, false) as Label).text).is_equal("DO")
	assert_str(((lb.find_child("Zeile9", true, false) as Node).find_child("Zeit", true, false) as Label).text) \
			.is_equal("18:00")


func test_ac23_neuester_eintrag_ohne_scrollen_sichtbar() -> void:
	var lb: LogbuchBlatt = _blatt()
	lb.inhalt_setzen(_fuenf_tage(), [_fenster(3 * TAG + 10 * STUNDE, true, 1)], 0, 4 * TAG + 20 * STUNDE)
	lb.oeffnen(LogbuchBlatt.Filter.ALLE)
	await _warten()
	var liste: ScrollContainer = lb.find_child("Liste", true, false) as ScrollContainer
	var letzte: Control = lb.find_child("Zeile9", true, false) as Control
	assert_int(liste.scroll_vertical).is_greater(0)
	var sicht: Rect2 = liste.get_global_rect()
	var r: Rect2 = letzte.get_global_rect()
	assert_bool(r.position.y >= sicht.position.y - 0.5 and r.end.y <= sicht.end.y + 0.5).is_true()


func test_ac23_oberkante_und_filter_ohne_animation() -> void:
	var lb: LogbuchBlatt = _blatt()
	lb.inhalt_setzen(_fuenf_tage(), [], 4 * TAG, 4 * TAG + 20 * STUNDE)
	lb.oeffnen(LogbuchBlatt.Filter.ALLE)
	await _warten()
	assert_float(lb.position.y).is_equal(float(_werte().lb_oberkante))
	(lb.find_child("Neu", true, false) as Button).pressed.emit()
	assert_int(lb.filter()).is_equal(LogbuchBlatt.Filter.NEU)
	var n: Dictionary = _zaehlen(lb)
	assert_int(int(n.get(&"abrechnung", 0))).is_equal(2)
	assert_int(int(n.get(&"hinweis", 0))).is_equal(0)


func test_neu_ohne_eintraege_zeigt_ruhezeile() -> void:
	var lb: LogbuchBlatt = _blatt()
	lb.inhalt_setzen(_fuenf_tage(), [], 5 * TAG, 5 * TAG + STUNDE)
	lb.oeffnen(LogbuchBlatt.Filter.NEU)
	assert_str((lb.find_child("Ruhe", true, false) as Label).text).is_equal("Ruhige Fahrt. Nichts Besonderes seit Di 00:00.")


func test_ac24_eintragsarten_aus_der_uebernahme() -> void:
	var port: RingPort = RingPort.new()
	var k: int = Ereignisstrom.KOMMANDO_VERSATZ
	port.eintrag(6 * STUNDE, NR_STICHTAG, SPIELER, SALDO)
	port.eintrag(7 * STUNDE, k + NR_REGION, SUEDKREUZ, AFRIKA)
	port.eintrag(8 * STUNDE, k + NR_LINIE, SUEDKREUZ, SANTOS, DAKAR)
	port.eintrag(9 * STUNDE, k + NR_KREDIT, SUEDKREUZ, 500000)
	port.eintrag(9 * STUNDE + 1800, k + NR_EIGEN, SPIELER, 1)
	port.eintrag(10 * STUNDE, NR_PLANEN, 0, 7, 1)
	port.eintrag(11 * STUNDE, NR_BEGINN, 0, 7, 1)
	port.eintrag(15 * STUNDE, NR_ENDE, 0, 7, 1)
	var quelle: LogbuchQuelle = LogbuchQuelle.new()
	var regeln: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD_REGELN), BESUCH_PAUSE_S)
	var uebernahme: LogbuchUebernahme = LogbuchUebernahme.new(quelle, LogbuchHaltung.new(quelle, regeln), port,
			{&"stichtag": NR_STICHTAG, &"ereignis_planen": NR_PLANEN, &"ereignis_beginn": NR_BEGINN,
			&"ereignis_ende": NR_ENDE},
			{&"linie_kaufen": NR_LINIE, &"region_erschliessen": NR_REGION, &"kredit_aufnehmen": NR_KREDIT,
			&"linie_eroeffnen": NR_EIGEN},
			func() -> int: return 20 * STUNDE, func() -> int: return 0)
	uebernahme.uebernehmen()
	var verlauf: Array[LogbuchListe.Eintrag] = []
	for z: LogbuchQuelle.Zeile in quelle.zeilen():
		verlauf.append(_eintrag(z))
	var lb: LogbuchBlatt = _blatt()
	lb.inhalt_setzen(verlauf, [_fenster(9 * STUNDE + 1800, true, 1)], 0, 20 * STUNDE, _namen)
	lb.oeffnen(LogbuchBlatt.Filter.ALLE)
	var n: Dictionary = _zaehlen(lb)
	assert_int(int(n.get(&"abrechnung", 0))).is_equal(1)
	assert_int(int(n.get(&"ereignis", 0))).is_equal(3)
	assert_int(int(n.get(&"ki", 0))).is_equal(2)
	assert_int(int(n.get(&"fenster", 0))).is_equal(1)
	assert_int(int(n.get(&"unbekannt", 0))).is_equal(0)
	assert_int(_kinder(lb).size()).is_equal(1 + 1 + 3 + 2 + 1)
	var ki: Array[String] = []
	for kind: Node in _kinder(lb):
		if kind.get_meta(&"art", &"") == &"ki":
			ki.append((kind.find_child("Text", true, false) as Label).text)
	assert_array(ki).is_equal(["Südkreuz erschließt Afrika.", "Südkreuz eröffnet Santos – Dakar."])
	assert_str((lb.find_child("Zeile0", true, false).find_child("Text", true, false) as Label).text) \
			.is_equal("Abrechnung + 94 400")


func test_zeilentext_je_phase_und_betrag() -> void:
	var w: ZeitrafferBildWerte = _werte()
	var ereignis: Callable = func(_art: StringName, _wert: int) -> String: return "Hafenmesse in Hamburg"
	for phase: int in 3:
		var z: LogbuchQuelle.Zeile = LogbuchQuelle.Zeile.new(0, LogbuchUebernahme.ART_EREIGNIS, phase, (7 << 32) | 1)
		assert_str(LogbuchBlatt.zeilen_text(w, z, ereignis)).is_equal(
				["Angekündigt: ", "Begonnen: ", "Beendet: "][phase] + "Hafenmesse in Hamburg")
	assert_str(LogbuchBlatt.betrag_text(-1230000, 100)).is_equal("− 12 300")
	assert_str(LogbuchBlatt.betrag_text(123456700, 100)).is_equal("+ 1 234 567")
	assert_str(LogbuchBlatt.betrag_text(0, 100)).is_equal("+ 0")


func test_abrechnung_teilt_die_rohzahl_durch_die_geld_skala_und_rundet_halbe_von_null_weg() -> void:
	var w: ZeitrafferBildWerte = _werte()
	assert_int(w.lb_geld_skala).is_equal(100)
	var z: LogbuchQuelle.Zeile = LogbuchQuelle.Zeile.new(0, LogbuchUebernahme.ART_ABRECHNUNG, SPIELER, 9440050)
	assert_str(LogbuchBlatt.zeilen_text(w, z)).is_equal("Abrechnung + 94 401")
	z = LogbuchQuelle.Zeile.new(0, LogbuchUebernahme.ART_ABRECHNUNG, SPIELER, -1230049)
	assert_str(LogbuchBlatt.zeilen_text(w, z)).is_equal("Abrechnung − 12 300")


func test_ac26_zeilen_nicht_antippbar_karte_mit_kerbe_zeigt_bahn() -> void:
	var lb: LogbuchBlatt = _blatt()
	lb.inhalt_setzen(_fuenf_tage(), [_fenster(TAG, true, 7), _fenster(2 * TAG, false, 8)], 0, 4 * TAG)
	lb.oeffnen(LogbuchBlatt.Filter.ALLE)
	var bahnen: Array = []
	lb.bahn_zeigen_verlangt.connect(func(bezug: Variant) -> void: bahnen.append(bezug))
	var zeile: Control = lb.find_child("Zeile0", true, false) as Control
	var stapel: Array[Node] = [zeile]
	while not stapel.is_empty():
		var c: Node = stapel.pop_back()
		assert_bool(c is BaseButton).is_false()
		if c is Control:
			assert_int((c as Control).mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
		stapel.append_array(c.get_children())
	var mit: Ergebniskarte = lb.find_child("Fenster0", true, false) as Ergebniskarte
	var ohne: Ergebniskarte = lb.find_child("Fenster1", true, false) as Ergebniskarte
	assert_bool(ohne.ist_antippbar()).is_false()
	await _warten()
	for karte: Ergebniskarte in [mit, ohne]:
		(lb.find_child("Liste", true, false) as ScrollContainer).ensure_control_visible(karte)
		await _warten()
		for gedrueckt: bool in [true, false]:
			var t: InputEventScreenTouch = InputEventScreenTouch.new()
			t.position = karte.get_global_rect().get_center()
			t.pressed = gedrueckt
			Input.parse_input_event(t)
			Input.flush_buffered_events()
	assert_array(bahnen).is_equal([7])


func test_ac31_oeffnen_schliesst_ohne_uebergang() -> void:
	var lb: LogbuchBlatt = _blatt()
	lb.inhalt_setzen(_fuenf_tage(), [], 0, 4 * TAG)
	lb.oeffnen(LogbuchBlatt.Filter.NEU, true)
	var zu: Array = []
	lb.geschlossen.connect(func(aus: bool) -> void: zu.append(aus))
	assert_bool(lb.oeffnen_kam()).is_true()
	assert_bool(lb.visible).is_false()
	assert_array(zu).is_equal([true])
	assert_bool(lb.oeffnen_kam()).is_false()
	assert_array(zu).is_equal([true])


func test_werte_logbuch_tolerant_geladen() -> void:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PFAD_BILD))
	roh.erase("logbuch")
	var ohne: ZeitrafferBildWerte = ZeitrafferBildWerte.aus_text(JSON.stringify(roh))
	assert_object(ohne).is_not_null()
	assert_int(ohne.lb_oberkante).is_equal(91)
	assert_str(ohne.text(LogbuchBlatt.TEXT_KI_REGION)).is_equal("{reederei} erschließt {region}.")
	roh["logbuch"] = {"oberkante": 47, "zeile_h": -3, "liste_y": "x"}
	var mit: ZeitrafferBildWerte = ZeitrafferBildWerte.aus_text(JSON.stringify(roh))
	assert_int(mit.lb_oberkante).is_equal(47)
	assert_int(mit.lb_zeile_h).is_equal(48)
	assert_int(mit.lb_liste_y).is_equal(216)


# Fensterkopf (GDD nachweis.md, Reihenfolge in der Liste, Punkt 2) als eigene Zeile vor der ersten Karte des Fensters.
func test_fensterkopf_steht_vor_der_ersten_karte_des_fensters() -> void:
	var lb: LogbuchBlatt = _blatt()
	var erste: Dictionary = _fenster(3 * TAG + 10 * STUNDE, true, 1)
	erste["kopf"] = "Fenster ab Do 10:00 · 8 h"
	lb.inhalt_setzen(_fuenf_tage(), [erste, _fenster(3 * TAG + 10 * STUNDE, false, 1)], 0, 4 * TAG + 20 * STUNDE)
	lb.oeffnen(LogbuchBlatt.Filter.ALLE)
	await _warten()
	var namen: Array[String] = []
	for k: Node in _kinder(lb):
		namen.append(String(k.name))
	var i: int = namen.find("FensterKopf0")
	assert_int(i).is_greater(-1)
	assert_str(namen[i + 1]).is_equal("Fenster0")
	assert_str(namen[i + 2]).is_equal("Fenster1")
	assert_str((lb.find_child("FensterKopf0", true, false) as Label).text).is_equal("Fenster ab Do 10:00 · 8 h")


func _sicht_ereignis(k: int, zustand: int, beginn: int, ende: int) -> EreignisseLesesicht.EreignisSicht:
	var e: EreignisseLesesicht.EreignisSicht = EreignisseLesesicht.EreignisSicht.new()
	e.kennung = k
	e.zustand = zustand
	e.beginn = beginn
	e.ende = ende
	return e


# AC-24, Ereignisse Edge Case „Fracht lehnt ab“: Ein abgelehntes Ereignis endet ohne `ereignis_ende` (Ende = Beginn);
# die Zeile „Beendet“ kommt aus der Lesesicht, genau einmal. Regulär beendete und angekündigte Ereignisse geben keine.
func test_ac24_abgelehntes_ereignis_beendet_aus_der_lesesicht() -> void:
	var port: RingPort = RingPort.new()
	port.eintrag(10 * STUNDE, NR_PLANEN, 0, 8)
	port.eintrag(12 * STUNDE, NR_BEGINN, 0, 8)
	port.eintrag(13 * STUNDE, NR_BEGINN, 0, 9)
	port.eintrag(14 * STUNDE, NR_ENDE, 0, 9)
	var quelle: LogbuchQuelle = LogbuchQuelle.new()
	var regeln: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD_REGELN), BESUCH_PAUSE_S)
	var uebernahme: LogbuchUebernahme = LogbuchUebernahme.new(quelle, LogbuchHaltung.new(quelle, regeln), port,
			{&"ereignis_planen": NR_PLANEN, &"ereignis_beginn": NR_BEGINN, &"ereignis_ende": NR_ENDE}, {},
			func() -> int: return 20 * STUNDE, func() -> int: return 0)
	uebernahme.uebernehmen()
	var sicht: Array[EreignisseLesesicht.EreignisSicht] = [
		_sicht_ereignis(8, EreignisEintrag.BEENDET, 12 * STUNDE, 12 * STUNDE),
		_sicht_ereignis(9, EreignisEintrag.BEENDET, 13 * STUNDE, 14 * STUNDE),
		_sicht_ereignis(10, EreignisEintrag.ANGEKUENDIGT, 30 * STUNDE, 40 * STUNDE),
	]
	assert_int(uebernahme.abgelehnte_beenden(sicht)).is_equal(1)
	assert_int(uebernahme.abgelehnte_beenden(sicht)).is_equal(0)
	var beendet: Array[LogbuchQuelle.Zeile] = []
	for z: LogbuchQuelle.Zeile in quelle.zeilen():
		if z.art == LogbuchUebernahme.ART_EREIGNIS and z.a == LogbuchUebernahme.PHASE_BEENDET:
			beendet.append(z)
	assert_int(beendet.size()).is_equal(2)
	assert_int(beendet[0].zeit).is_equal(12 * STUNDE)
	assert_int(beendet[0].b).is_equal(8 << 32)
	assert_int(quelle.zeilen_anzahl()).is_equal(5)


# Regel 16 auf kleinen Bildern: Die Liste endet über der Safe Area des Bilds, nicht bei 810 dp des Mockups; sonst läge der
# neueste Eintrag unter dem Bildrand.
func test_liste_endet_auf_jeder_bildhoehe_ueber_der_safe_area() -> void:
	for bild: Vector2i in [BILD, Vector2i(320, 568), Vector2i(430, 932)]:
		var lb: LogbuchBlatt = _blatt()
		lb.einrichten(_werte(), ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)), bild)
		var liste: Control = lb.find_child("Liste", true, false) as Control
		assert_float(lb.position.y + liste.position.y + liste.size.y).is_equal(float(bild.y - _werte().safe_u))
