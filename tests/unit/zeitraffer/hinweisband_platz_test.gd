## Tests zu ZR AC-27 (Zeitraffer-Story 017; GDD `zeitraffer-rueckkehr-logbuch.md` Regel 20; ADR-0007 §2). Meldet der
## Spielstand „nicht gesichert“, zeigt das nur das Hinweisband von 17 ([Hinweisband], hier unverändert benutzt): Halbblatt
## und Logbuch lassen den Platz des Bands oben frei, ihr Kopf trägt keine Pille, kein Zinnober und keinen eigenen Text
## der Meldung. Der Zeitraffer bekommt dafür keinen eigenen Schalter (ADR-0007: keine eigene Meldung).
extends GdUnitTestSuite

const Saetze = preload("res://tests/fixtures/zeitraffer/zr_017_saetze.gd")
const SZENE_HB: String = "res://src/anzeige/zeitraffer/rueckkehr_halbblatt.tscn"
const SZENE_LB: String = "res://src/anzeige/zeitraffer/logbuch_blatt.tscn"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
const PFAD_BAND: String = "res://assets/data/darstellung/hinweisband.json"
## Bildmaß der Referenz (390 × 844 dp).
const BILD: Vector2i = Vector2i(390, 844)
## Bild mit Safe Area oben wie im Safari-Tab (Fixture wie `hinweisband_eingehaengt_test.gd`).
const RAHMEN: Dictionary = {"b": 390.0, "h": 844.0, "safe_o": 47.0, "safe_u": 34.0}
## Genug Einträge, damit das Halbblatt seine Höchsthöhe erreicht (AC-21).
const EINTRAEGE_VIELE: int = 30
## Bilder bis zur Messung des Halbblatts.
const WARTE_BILDER: int = 3


## Lesesicht des Spielstands, die „Nicht gesichert“ meldet; Rangfolge und Texte bleiben die von 17.
class BandSicht extends SpielstandLesesicht:
	func _init() -> void:
		super(null, null, null)

	func band() -> StringName:
		return SpielstandLesesicht.BAND_NICHT_GESICHERT


func _werte() -> ZeitrafferBildWerte:
	return ZeitrafferBildWerte.laden()


func _band_werte() -> HinweisbandWerte:
	return HinweisbandWerte.aus_text(FileAccess.get_file_as_string(PFAD_BAND))


func _band() -> Hinweisband:
	var band: Hinweisband = Hinweisband.new()
	add_child(auto_free(band))
	band.einrichten(BandSicht.new(), _band_werte())
	band.bild_setzen(RAHMEN)
	band.aktualisieren(true)
	return band


func _halbblatt(n: int) -> RueckkehrHalbblatt:
	var hb: RueckkehrHalbblatt = (load(SZENE_HB) as PackedScene).instantiate() as RueckkehrHalbblatt
	add_child(auto_free(hb))
	var pct: int = int((JSON.parse_string(FileAccess.get_file_as_string(PFAD_REGELN)) as Dictionary)["blatt_hoehe_max"])
	hb.einrichten(_werte(), ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)), pct, BILD)
	hb.inhalt_setzen(Saetze.KOPF_T_S, Saetze.ABW_S, Saetze.halbblatt_fenster(), Saetze.halbblatt_verlauf(n))
	return hb


func _logbuch() -> LogbuchBlatt:
	var lb: LogbuchBlatt = (load(SZENE_LB) as PackedScene).instantiate() as LogbuchBlatt
	add_child(auto_free(lb))
	lb.einrichten(_werte(), ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)), BILD)
	lb.inhalt_setzen(Saetze.logbuch_verlauf(), Saetze.logbuch_fenster(), 0, Saetze.JETZT_S)
	lb.oeffnen(LogbuchBlatt.Filter.ALLE)
	return lb


# Im Kopf (oberhalb von Titel und Unterzeile) liegen nur `Kopf` und `Unterzeile`, beide ohne Kinder (keine Pille) und in
# Knochenweiß oder Knochenweiß zwei (kein Zinnober, keine Signalfarbe).
func _kopf_pruefen(blatt: Control) -> void:
	var w: ZeitrafferBildWerte = _werte()
	var grenze: int = w.hb_rand + w.hb_titel_h + w.hb_unterzeile_h
	var oben: Array[String] = []
	for kind: Node in blatt.get_children():
		if kind is Control and (kind as Control).position.y < grenze:
			oben.append(String(kind.name))
	assert_array(oben).contains_exactly_in_any_order(["Kopf", "Unterzeile"])
	for knoten: String in ["Kopf", "Unterzeile"]:
		var l: Label = blatt.get_node(knoten) as Label
		assert_int(l.get_child_count()).override_failure_message("%s trägt Kinder" % knoten).is_equal(0)
		var farbe: Color = l.get_theme_color(&"font_color")
		assert_bool(farbe == w.knochenweiss or farbe == w.hb_knochen_zwei) \
				.override_failure_message("%s in Farbe %s" % [knoten, farbe.to_html()]).is_true()


func test_band_nicht_gesichert_steht_mit_text_von_17() -> void:
	var band: Hinweisband = _band()
	assert_bool(band.steht()).is_true()
	assert_str(String(band.band())).is_equal(String(SpielstandLesesicht.BAND_NICHT_GESICHERT))
	assert_str(band.band_text()).is_equal(_band_werte().text_fuer(SpielstandLesesicht.BAND_NICHT_GESICHERT))
	assert_str(band.band_text()).is_not_empty()


func test_halbblatt_bei_hoechsthoehe_laesst_platz_fuer_band() -> void:
	var band: Hinweisband = _band()
	var hb: RueckkehrHalbblatt = _halbblatt(EINTRAEGE_VIELE)
	for i: int in WARTE_BILDER:
		await await_idle_frame()
	assert_int(hb.oberkante()).is_greater(0)
	assert_float(float(hb.oberkante())).is_greater_equal(band.unterkante())


func test_logbuch_laesst_platz_fuer_band() -> void:
	var band: Hinweisband = _band()
	var lb: LogbuchBlatt = _logbuch()
	assert_float(lb.position.y).is_greater_equal(band.unterkante())


func test_kopf_halbblatt_ohne_pille_und_zinnober() -> void:
	_band()
	var hb: RueckkehrHalbblatt = _halbblatt(3)
	await await_idle_frame()
	_kopf_pruefen(hb)


func test_kopf_logbuch_ohne_pille_und_zinnober() -> void:
	_band()
	_kopf_pruefen(_logbuch())


func test_blaetter_zeigen_keine_eigene_meldung() -> void:
	var text: String = _band_werte().text_fuer(SpielstandLesesicht.BAND_NICHT_GESICHERT).to_lower()
	var Verbote: GDScript = load("res://tests/fixtures/zeitraffer/verbote_017.gd")
	var hb: RueckkehrHalbblatt = _halbblatt(3)
	var lb: LogbuchBlatt = _logbuch()
	for blatt: Control in [hb, lb]:
		for t: String in Verbote.label_texte(blatt):
			assert_bool(t.to_lower().contains(text)).override_failure_message("eigene Meldung: " + t).is_false()
			assert_bool(t.to_lower().contains("gesichert")).override_failure_message("eigene Meldung: " + t).is_false()
