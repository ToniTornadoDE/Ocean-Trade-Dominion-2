## Jedes Blatt passt ins Bild und scrollt, wenn sein Inhalt höher ist (GDD Formeln `sheet_oben`, `daumen_oben`, `bedien_h`
## und „Aufbau jeder Oberfläche“; UX `kontor.md` KO-1, `panels.md` PN-3, PN-4). Griff, Titelzeile, Felder und Knopfzeile
## stehen fest, jeder andere Teil ist durch Scrollen erreichbar. Echte Szene `oberflaeche.tscn` mit den Wertedateien des
## Spiels und den längsten Inhalten, die ein Blatt zeigen kann.
extends GdUnitTestSuite

const Fx := preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const MELDUNGEN: String = "res://assets/data/darstellung/spielstand_meldungen.json"
const BESITZER: int = 0
const ID: int = 7
const TOLERANZ: float = 0.5
## Kleinste Höhe eines Bedienelements in dp (GDD `bedien_min`).
const BEDIEN_MIN: float = 44.0
const REGELN: Dictionary = {"zins_bp": 100, "zinsdeckel_pm": 150, "tilgung_pm": 300, "kurz_teu": 60, "kais_max": 4}
const LANG: String = "Nordatlantik Rundlauf"
const LANGER_NAME: String = "Buenos Aires – Rotterdam: Takt 6 h statt 12 h"
const ZU_WENIG: String = "Nur 2 freie Schiffe."

## Bilder: 568 dp hoch ohne Safe Area (iPhone SE im Browser), die Referenz mit 47/34, dazu SE und das schmalste Bild.
const BILDER: Array[Dictionary] = [
	{"b": 375.0, "h": 568.0, "safe_o": 0.0, "safe_u": 0.0}, {"b": 320.0, "h": 568.0, "safe_o": 0.0, "safe_u": 0.0},
	{"b": 375.0, "h": 667.0, "safe_o": 20.0, "safe_u": 0.0}, {"b": 390.0, "h": 844.0, "safe_o": 47.0, "safe_u": 34.0}]

## Knappste Bilder: 568 dp hoch mit Statusleiste.
const BILDER_KNAPP: Array[Dictionary] = [
	{"b": 375.0, "h": 568.0, "safe_o": 20.0, "safe_u": 0.0}, {"b": 320.0, "h": 568.0, "safe_o": 20.0, "safe_u": 0.0}]


## Lesesicht des Spielstands mit festem Status „gesichert“; der Dienst dahinter fehlt im Test.
class FesteSicht extends SpielstandLesesicht:
	func _status() -> SpeicherStatus.Wert:
		return SpeicherStatus.Wert.GESICHERT


var _bild: SubViewport
var _plattform: FestePlattform
var _karte: EoFakeKarte
var _wls: WirtschaftLesesicht
var _o: Oberflaeche
var _geraete: GeraeteEinstellungen
var _schiffe: int = 8
var _kerbe: bool = false
var _vorschau: String = ""
## Maßnahmen mit Liniennamen statt kurzer Grundsätze.
var _lange_namen: bool = false
var _kern: EoFakeKernJournal
var _touch_vorher: bool = false


func before_test() -> void:
	_schiffe = 8
	_lange_namen = false
	_kerbe = false
	_vorschau = ""
	_plattform = FestePlattform.new()
	_wls = WirtschaftLesesicht.new()
	_wls.besitzer = BESITZER
	_wls.kassen = {BESITZER: -5_000}
	_wls.schuld_je_besitzer = {BESITZER: 1_000_000}
	_wls.rahmen_je_besitzer = {BESITZER: 4_000_000}
	_bild = auto_free(SubViewport.new())
	add_child(_bild)
	# Ein [ScrollContainer] folgt dem Finger nur mit Touch-Bildschirm; headless meldet Godot ihn über diese Nachbildung.
	_touch_vorher = Input.emulate_touch_from_mouse
	Input.emulate_touch_from_mouse = true


func after_test() -> void:
	Input.emulate_touch_from_mouse = _touch_vorher


# --- Jedes Blatt auf jedem Bild ------------------------------------------------------------------------------------

func test_jedes_blatt_bleibt_im_bild_und_jeder_knopf_ist_erreichbar() -> void:
	for bild: Dictionary in BILDER:
		_aufbauen(bild)
		for name_: String in _wege():
			_o.schliessen()
			(_wege()[name_] as Callable).call()
			await _layout()
			var wo: String = "%s bei %d × %d" % [name_, bild["b"], bild["h"]]
			assert_object(_o.inhalt_knoten() if name_ != "Menü" else _o.menue_spielstand()) \
					.override_failure_message(wo + ": kein Inhalt").is_not_null()
			await _pruefen(wo, bild)
		_o.free()


# --- Blätter, die nach einer Aktion wachsen ------------------------------------------------------------------------

# Auf 568 dp Höhe mit Safe Area oben (App auf dem iPhone SE der ersten Generation) bleibt jedes Blatt nach der Aktion
# darunter; Griff, Titel, Felder und Knopfzeile stehen, nur Lesezeilen scrollen (GDD `sheet_oben`).
func test_blatt_bleibt_nach_einer_aktion_unter_der_safe_area() -> void:
	for bild: Dictionary in BILDER_KNAPP:
		_aufbauen(bild)
		var aktionen: Dictionary[String, Callable] = _aktionen()
		for name_: String in aktionen:
			_o.schliessen()
			(_wege()[name_] as Callable).call()
			await _layout()
			await _pruefen("%s vor der Aktion bei %d × %d" % [name_, bild["b"], bild["h"]], bild)
			(aktionen[name_] as Callable).call()
			await _layout()
			await _pruefen("%s nach der Aktion bei %d × %d" % [name_, bild["b"], bild["h"]], bild)
		_o.free()


# Die neue Lesezeile „Gilt ab der nächsten Zuweisung.“ ist da und ganz lesbar: dem Kopf bleibt mindestens eine Zeile
# (GDD `kopf_min`).
func test_grundsaetze_zeigt_gilt_ab_nach_dem_setzen_im_scrollenden_kopf() -> void:
	_aufbauen(BILDER_KNAPP[0])
	(_wege()["Grundsätze"] as Callable).call()
	(_aktionen()["Grundsätze"] as Callable).call()
	await _layout()
	var zeilen: Array[Node] = _rolle().find_children("Kopf*", "Label", true, false)
	assert_array(zeilen.map(func(l: Label) -> String: return l.text)).contains(["Gilt ab der nächsten Zuweisung."])
	var gilt_ab: Label = zeilen.filter(func(l: Label) -> bool: return l.text.begins_with("Gilt ab"))[0]
	_rolle().ensure_control_visible(gilt_ab)
	await _layout()
	assert_bool(_rolle().get_global_rect().grow(1.0).encloses(gilt_ab.get_global_rect())).is_true()


# Die Liste rollt genau so weit wie der Finger.
func test_liste_folgt_dem_finger_eins_zu_eins() -> void:
	_aufbauen(BILDER[0])
	_o.leiste().kontor_getippt.emit()
	await _layout()
	var ort: Vector2 = _rolle().get_global_rect().get_center()
	_finger(ort, true)
	for i: int in 6:
		_ziehen(ort - Vector2(0.0, 10.0 * i), ort - Vector2(0.0, 10.0 * (i + 1)))
	assert_int(_rolle().scroll_vertical).is_equal(60)


# --- Kontor (KO-1) -------------------------------------------------------------------------------------------------

func test_kontor_liste_beginnt_bei_daumen_oben_und_scrollt_bis_spielstand() -> void:
	for bild: Dictionary in [BILDER[0], BILDER[3]]:
		_aufbauen(bild)
		_o.leiste().kontor_getippt.emit()
		await _layout()
		var rolle: ScrollContainer = _rolle()
		var daumen: float = Fx.masse().daumen_oben(bild["h"], bild["safe_o"], bild["safe_u"], 0.0, 0.0)
		assert_float(rolle.get_global_rect().position.y).is_equal_approx(daumen, 1.0)
		assert_float(rolle.get_global_rect().end.y).is_equal_approx(bild["h"] - bild["safe_u"] - 16.0, TOLERANZ)

		var letzter: Button = (_o.inhalt_knoten() as Kontor).knopf(Kontor.EINTRAG_SPIELSTAND)
		assert_bool(rolle.get_global_rect().encloses(letzter.get_global_rect())).is_false()
		await _wischen(rolle, -2000.0)
		assert_float(letzter.get_global_rect().end.y).is_equal_approx(rolle.get_global_rect().end.y, 1.0)
		assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KONTOR)

		await _tippen(letzter)
		assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.SPIELSTAND)
		_o.free()


# --- Linien-Panel: Liste ab `daumen_oben` (UX `panels.md` PN-2, PN-4; GDD Regel 1) ------------------------------------

# Kopf, Liste, Felder und Knopf liegen auf den drei Bildern der Spec genau auf ihren Linien.
func test_linien_panel_liste_beginnt_bei_daumen_oben_und_scrollt_bis_linie_aufloesen() -> void:
	for fall: Array in [[BILDER[3], 474.0], [BILDER[2], 291.0], [BILDER_KNAPP[1], 192.0]]:
		var bild: Dictionary = fall[0]
		var daumen: float = fall[1]
		var wo: String = "%d × %d" % [bild["b"], bild["h"]]
		_aufbauen(bild)
		_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
		await _layout()
		var lp := _o.inhalt_knoten() as LinienPanel

		assert_float(lp.liste().get_global_rect().position.y).override_failure_message(wo).is_equal_approx(daumen, TOLERANZ)
		assert_float(lp.liste().size.y).override_failure_message(wo).is_equal_approx(60.0, TOLERANZ)
		assert_float(lp.kopf().get_global_rect().end.y).override_failure_message(wo).is_equal_approx(daumen, TOLERANZ)
		assert_float(_gemeldet()).override_failure_message(wo).is_equal_approx(
				_o.sheet().get_global_rect().position.y, 1.0)
		assert_int(lp.liste().verdeckte()).is_equal(8)
		assert_str(lp.liste().hinweis_text()).is_not_empty()

		var letzter: Button = lp.liste().inhalt().get_node(^"Aufloesen")
		await _wischen(lp.liste(), -40.0)
		assert_int(lp.liste().scroll_vertical).is_greater(0)
		lp.liste().ensure_control_visible(letzter)
		await _layout()
		assert_float(letzter.get_global_rect().end.y).is_equal_approx(lp.liste().get_global_rect().end.y, 1.0)
		assert_str(lp.liste().hinweis_text()).is_empty()
		_o.free()


# Eine Wahl mit Grund, Vorschau und Prognose-Zeile verschiebt weder Liste noch Felder noch Knopf (feste Feldhöhe, K10).
func test_linien_panel_wahl_verschiebt_nichts() -> void:
	for bild: Dictionary in [BILDER[3], BILDER[2], BILDER_KNAPP[1]]:
		_aufbauen(bild)
		_vorschau = "2 Schiffe kommen dazu. Erstes am Wendehafen in etwa 12 h."
		_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
		await _layout()
		var lp := _o.inhalt_knoten() as LinienPanel
		var vorher: Array[Rect2] = _lagen(lp)
		lp.plus()
		lp.plus()
		lp.prognose_text_setzen("Plus · mittel · lohnt nach dem Fenster · vorläufig")
		await _layout()
		assert_array(_lagen(lp)).override_failure_message("%d × %d: %s statt %s" % [bild["b"], bild["h"], _lagen(lp), vorher]) \
				.is_equal(vorher)
		_o.free()


# Ohne Schiffe steht nur „Linie auflösen“ in der Liste; sie bleibt unter `daumen_oben` und braucht keinen Hinweis.
func test_linien_panel_ohne_schiffe_zeigt_nur_aufloesen_ohne_hinweis() -> void:
	_schiffe = 0
	_aufbauen(BILDER[3])
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
	await _layout()
	var lp := _o.inhalt_knoten() as LinienPanel
	assert_float(lp.liste().get_global_rect().position.y).is_equal_approx(474.0, TOLERANZ)
	assert_str(lp.liste().hinweis_text()).is_empty()


# Nach „Abbrechen“ im Bestätigungsstreifen liegt das Panel wie vorher.
func test_linien_panel_nach_dem_streifen_liegt_wie_vorher() -> void:
	_aufbauen(BILDER[3])
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
	await _layout()
	var lp := _o.inhalt_knoten() as LinienPanel
	var vorher: Array[Rect2] = _lagen(lp)
	lp.aufloesen_gewaehlt.emit(ID)
	await _layout()
	assert_object(lp.liste()).is_null()
	(lp.find_child("Abbrechen", true, false) as Button).pressed.emit()
	_o._process(0.0)
	await _layout()
	assert_array(_lagen(lp)).is_equal(vorher)


# Bei 200 % scrollen die Felder; auch mit Wahl bleibt das Panel im Bild und bedient nur unter der Liste.
func test_textgroesse_200_linien_panel_mit_wahl_bleibt_im_bild() -> void:
	for bild: Dictionary in BILDER + BILDER_KNAPP:
		_aufbauen(bild, 200)
		_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
		await _layout()
		var lp := _o.inhalt_knoten() as LinienPanel
		lp.plus()
		lp.plus()
		lp.prognose_text_setzen("Plus · mittel · lohnt nach dem Fenster · vorläufig")
		await _layout()
		await _pruefen("Linie mit Wahl, 200 %%, %d × %d" % [bild["b"], bild["h"]], bild)
		_o.free()


# Letzte Oberkante, die die Karte bekam.
func _gemeldet() -> float:
	return float(_karte.rufe.filter(func(r: Array) -> bool: return r[0] == EoFakeKarte.RUF_SHEET_OBERKANTE).back()[1])


func _lagen(lp: LinienPanel) -> Array[Rect2]:
	var aus: Array[Rect2] = []
	for k: Node in lp.get_children():
		aus.append((k as Control).get_global_rect())
	for k: Node in lp.felder().inhalt().get_children():
		aus.append((k as Control).get_global_rect())
	return aus


# Ein Wischer über einem Eintrag scrollt und löst ihn nicht aus.
func test_wischen_auf_einem_eintrag_oeffnet_ihn_nicht() -> void:
	_aufbauen(BILDER[0])
	_o.leiste().kontor_getippt.emit()
	await _layout()
	await _wischen(_rolle(), -100.0)
	assert_int(_rolle().scroll_vertical).is_greater(0)
	assert_int(_o.stapel().tiefe()).is_equal(1)


# Nach dem Scrollen schließt der Griff das Blatt wie zuvor.
func test_gescrolltes_kontor_schliesst_am_griff() -> void:
	_aufbauen(BILDER[0])
	_o.leiste().kontor_getippt.emit()
	await _layout()
	_rolle().scroll_vertical = 1000
	await _layout()
	var y: float = _o.sheet().get_global_rect().position.y + 6.0
	_finger(Vector2(180, y), true)
	_ziehen(Vector2(180, y), Vector2(180, y + 120.0))
	_finger(Vector2(180, y + 120.0), false)
	assert_bool(_o.stapel().leer()).is_true()


# Das Bild wird bei offenem Blatt niedriger (Browserleiste): Das Blatt rechnet neu und bleibt im Bild.
func test_offenes_blatt_folgt_einem_niedrigeren_bild() -> void:
	_aufbauen(BILDER[3])
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
	await _layout()
	_bild.size = Vector2i(320, 568)
	_plattform.lage_setzen(PlattformLage.new())
	await _layout()
	await _pruefen("Linie nach Drehung", BILDER[1])


# Kurzer Inhalt behält seine Höhe: keine leere Fläche, nichts zu scrollen.
func test_kurzes_blatt_scrollt_nicht() -> void:
	_schiffe = 1
	_aufbauen(BILDER[3])
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
	await _layout()
	assert_bool(_rolle().get_v_scroll_bar().visible).is_false()


# Im Host trägt jedes Bild einen neuen Snapshot: Die Scrollstelle der Lesezeilen bleibt.
func test_scrollstelle_bleibt_ueber_neue_snapshots() -> void:
	_aufbauen(BILDER[0])
	_karte.melden(Oberflaeche.TREFFER_HAFEN, ID)
	await _layout()
	_rolle().scroll_vertical = 100
	for _i: int in 5:
		_o._process(0.0)
		await get_tree().process_frame
		assert_int(_rolle().scroll_vertical).is_equal(100)


# --- Höhe der Bedienelemente (UX `kontor.md`: Knöpfe 48; `brennpunkt.md`: Listeneinträge 60) ------------------------

func test_kredit_und_tilgen_knopf_ist_48_dp_hoch() -> void:
	_aufbauen(BILDER[3])
	for name_: String in ["Kredit", "Tilgen"]:
		_o.schliessen()
		(_wege()[name_] as Callable).call()
		await _layout()
		assert_float((_o.inhalt_knoten() as KreditSheet).primaerknopf().size.y).is_equal_approx(48.0, TOLERANZ)


func test_eintrag_der_brennpunktliste_ist_60_dp_hoch() -> void:
	_aufbauen(BILDER[3])
	_o.leiste().brennpunkte_getippt.emit()
	await _layout()
	var b: Button = _o.inhalt_knoten().find_child("Eintrag0", true, false) as Button
	assert_float(b.size.y).is_equal_approx(60.0, TOLERANZ)


# --- Wischen auf einer Ergebniskarte mit Kerbe ----------------------------------------------------------------------

func test_wischen_auf_ergebniskarte_scrollt_und_meldet_keinen_tipp() -> void:
	_kerbe = true
	_aufbauen(BILDER[0])
	_karte.melden(Oberflaeche.TREFFER_KERBE, ID)
	await _layout()
	var getippt: Array[int] = []
	(_o.inhalt_knoten() as ErgebniskartenSheet).karte_angetippt.connect(func(i: int) -> void: getippt.append(i))
	var ort: Vector2 = _rolle().get_global_rect().get_center()
	await _wischen(_rolle(), -60.0)
	assert_int(_rolle().scroll_vertical).is_greater(0)
	assert_array(getippt).is_empty()
	await _ausrollen(_rolle())

	_finger(ort, true)
	await get_tree().process_frame
	_finger(ort, false)
	assert_int(getippt.size()).is_equal(1)


# --- Schiffsliste im Hafen-Panel (Schiffe und Reisen AC-54) ----------------------------------------------------------

func test_tipp_auf_schiff_im_hafen_panel_oeffnet_schiffs_panel_und_zurueck() -> void:
	_aufbauen(BILDER[3])
	(_wege()["Hafen"] as Callable).call()
	await _layout()
	var b: Button = _o.inhalt_knoten().find_child("SchiffEintrag0", true, false)
	(_o.inhalt_knoten().get_node(^"Linien") as ScrollContainer).ensure_control_visible(b)
	await _layout()
	await _tippen(b)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.SCHIFF)
	assert_int(_o.stapel().tiefe()).is_equal(2)
	_o.zurueck()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.HAFEN)


# --- Textgröße (GDD Regel 25, AC-48) --------------------------------------------------------------------------------

# Eine gespeicherte Stufe gilt ab dem Start in jedem Blatt, für jede Schriftrolle.
func test_gespeicherte_textgroesse_200_verdoppelt_jede_schrift_in_jedem_blatt() -> void:
	var normal: Dictionary[String, Array] = await _schriften(0)
	var doppelt: Dictionary[String, Array] = await _schriften(200)
	for name_: String in normal:
		var soll: Array = normal[name_].map(func(e: Array) -> Array: return [e[0], int(e[1]) * 2])
		assert_array(doppelt[name_]).override_failure_message("%s: %s statt %s" % [name_, doppelt[name_], soll]).is_equal(soll)


func test_textgroesse_200_jedes_blatt_bleibt_im_bild_und_schneidet_keinen_text_ab() -> void:
	var bild: Dictionary = BILDER[3]
	_aufbauen(bild, 200)
	for name_: String in _wege():
		_o.schliessen()
		(_wege()[name_] as Callable).call()
		await _layout()
		await _pruefen(name_ + " bei 200 %", bild)
		for t: Control in _texte_im_blatt():
			var eltern: Control = t.get_parent() as Control
			# Der Kopf der Ebene 2 liegt absichtlich über seinem Knoten.
			while eltern != _o.sheet() and not eltern is ScrollContainer and not eltern is EoEbenenKopf:
				assert_bool(eltern.get_global_rect().grow(1.0).encloses(t.get_global_rect())).override_failure_message(
						"%s: „%s“ %s ragt aus %s %s" % [name_, _text_von(t), t.get_global_rect(), eltern.name,
						eltern.get_global_rect()]).is_true()
				eltern = eltern.get_parent() as Control


# Nach der Wahl im Blatt „Darstellung“ steht das Kontor darunter schon in der neuen Größe (sofort, ohne Bestätigen).
func test_wahl_der_textgroesse_wirkt_im_blatt_darunter() -> void:
	_aufbauen(BILDER[3])
	(_wege()["Darstellung"] as Callable).call()
	var vorher: int = _o.sheet().get_theme_default_font_size()
	(_o.inhalt_knoten() as DarstellungSheet).stufe_tippen(200)
	assert_int(_o.sheet().get_theme_default_font_size()).is_equal(vorher * 2)
	_o.zurueck()
	await _layout()
	assert_int((_o.inhalt_knoten() as Kontor).knopf(Kontor.EINTRAG_KREDIT).get_theme_font_size(&"font_size")) \
			.is_equal(vorher * 2)
	_geraete.textgroesse_waehlen(100)
	assert_int(_o.sheet().get_theme_default_font_size()).is_equal(vorher)


# EI-UX-AC-30: „Weiter“ steht fest im Bild, der letzte Punkt ist durch Scrollen erreichbar.
func test_was_ist_neu_haelt_weiter_im_bild_und_scrollt_bis_zum_letzten_punkt() -> void:
	for fall: Array in [[BILDER[3], 0], [BILDER_KNAPP[1], 0], [BILDER_KNAPP[1], 200]]:
		# Arrange
		var bild: Dictionary = fall[0]
		var wo: String = "%d dp, Stufe %d" % [bild["b"], fall[1]]
		_aufbauen(bild, fall[1])

		# Act
		_o.neuigkeiten_oeffnen(_neuigkeiten().seit(""))
		await _layout()

		# Assert
		var blatt := _o.inhalt_knoten() as EoNeuigkeitenBlatt
		var weiter: Rect2 = blatt.weiter_knopf().get_global_rect()
		assert_float(weiter.end.y).override_failure_message(wo).is_equal_approx(bild["h"] - bild["safe_u"] - 16.0, 1.0)
		assert_float(_gemeldet()).override_failure_message(wo).is_equal_approx(_o.sheet().global_position.y, 1.0)
		var letzter: Control = blatt.rolle().inhalt().get_children().back().get_children().back()
		blatt.rolle().scroll_vertical = 100_000
		await _layout()
		assert_bool(blatt.rolle().get_global_rect().grow(1.0).encloses(letzter.get_global_rect())) \
				.override_failure_message(wo).is_true()
		assert_float(blatt.rolle().get_global_rect().end.y).is_less_equal(weiter.position.y)
		blatt.weiter_knopf().pressed.emit()
		assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
		_o.free()


func test_was_ist_neu_steht_im_kontor_vor_spielstand_und_zeigt_alle_versionen_ohne_weiter() -> void:
	_aufbauen(BILDER[3])
	_o.leiste().kontor_getippt.emit()
	var k := _o.inhalt_knoten() as Kontor
	assert_array(k.inhalt_lesen().eintraege.slice(-3)).is_equal(
			[Kontor.EINTRAG_EINSTIEG, Kontor.EINTRAG_NEUIGKEITEN, Kontor.EINTRAG_SPIELSTAND])
	assert_str(k.knopf(Kontor.EINTRAG_NEUIGKEITEN).text).is_equal("Was ist neu\nVersion %s" % _neuigkeiten().aktuelle())
	k.tippen(Kontor.EINTRAG_NEUIGKEITEN)
	await _layout()
	var blatt := _o.inhalt_knoten() as EoNeuigkeitenBlatt
	assert_object(blatt.weiter_knopf()).is_null()
	assert_int(_texte_im_blatt().filter(func(c: Control) -> bool: return _text_von(c).begins_with("Version ")).size()) \
			.is_equal(2)
	_o.zurueck()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KONTOR)


func test_ohne_neuigkeiten_fehlt_der_eintrag_im_kontor() -> void:
	_aufbauen(BILDER[3])
	_o.neuigkeiten_setzen(null)
	_o.leiste().kontor_getippt.emit()
	assert_object((_o.inhalt_knoten() as Kontor).knopf(Kontor.EINTRAG_NEUIGKEITEN)).is_null()


# Ändert das System die Größe bei offenem Panel, zeichnet es im selben Zug neu.
func test_neue_textgroesse_zeichnet_das_offene_panel_neu() -> void:
	_aufbauen(BILDER[3])
	(_wege()["Hafen"] as Callable).call()
	await _layout()
	_geraete.textgroesse_waehlen(200)
	await _layout()
	assert_int((_o.inhalt_knoten().find_child("Fuss", true, false) as Label).get_theme_font_size(&"font_size")).is_equal(26)


# AC-48: Brennpunkt-Sheet bei 200 % auf 390 × 844, kein Bedienelement über `daumen_oben`.
func test_textgroesse_200_brennpunkt_sheet_bedient_nur_unter_daumen_oben() -> void:
	var bild: Dictionary = BILDER[3]
	_aufbauen(bild, 200)
	# Wie im Spiel steht über den Einträgen immer eine Lesezeile.
	_o.brennpunkt_texte_quellen_setzen(func(_bp: Brennpunkt, _s: Snapshot) -> EoBrennpunktText:
		var t := EoBrennpunktText.new()
		t.titel = "Rotterdam · Engpass · Kai"
		t.beleg = "Stau seit 9 h"
		return t, Callable(), Callable())
	_o.brennpunkt_sheet_oeffnen(ID)
	await _layout()
	var daumen: float = _o.stapel().oben().daumen_oben(Fx.masse(), bild)
	for b: Node in _o.inhalt_knoten().find_children("*", "Button", true, false):
		assert_float((b as Button).get_global_rect().position.y).override_failure_message(
				"„%s“ über daumen_oben %.0f" % [b.name, daumen]).is_greater_equal(daumen - TOLERANZ)


# Drei Maßnahmen mit langen Liniennamen sind bei 200 % höher als das Bild: Titel und Knopf bleiben stehen, die Felder
# scrollen dazwischen.
func test_textgroesse_200_brennpunkt_sheet_mit_langen_namen_bleibt_im_bild() -> void:
	# Arrange
	var bild: Dictionary = BILDER[3]
	_lange_namen = true
	_aufbauen(bild, 200)
	# Act
	_o.brennpunkt_sheet_oeffnen(ID)
	await _layout()
	# Assert
	var titel: Control = _o.inhalt_knoten().find_child("Titel", true, false) as Control
	assert_float(titel.get_global_rect().position.y).is_greater_equal(bild["safe_o"])
	await _pruefen("Brennpunkt mit langen Namen bei 200 %", bild)


# Am Schiffszahl-Zähler bricht bei 200 % kein Wort mitten im Wort um.
func test_textgroesse_200_schiffszahl_bricht_nicht_im_wort_um() -> void:
	_aufbauen(BILDER[3], 200)
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
	await _layout()
	var a: Label = _o.inhalt_knoten().find_child("Anzeige", true, false) as Label
	var laengstes: float = 0.0
	for wort: String in a.text.split(" "):
		laengstes = maxf(laengstes, a.get_theme_font(&"font").get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
				a.get_theme_font_size(&"font_size")).x)
	assert_float(a.size.x).is_greater_equal(laengstes)


# „Auf Bedarf“ bricht bei 200 % um; genau auf Wortbreite schneidet der Browser den letzten Buchstaben ab.
func test_textgroesse_200_auf_bedarf_ist_breiter_als_sein_laengstes_wort() -> void:
	# Arrange
	_aufbauen(BILDER[3], 200)

	# Act
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
	await _layout()

	# Assert
	var b: Button = _o.inhalt_knoten().find_children("Bedarf", "Button", true, false)[0] as Button
	var wort: float = b.get_theme_font(&"font").get_string_size("Bedarf", HORIZONTAL_ALIGNMENT_LEFT, -1.0,
			b.get_theme_font_size(&"font_size")).x
	assert_float(b.size.x).is_greater_equal(
			wort + b.get_theme_stylebox(&"normal").get_minimum_size().x + LinienPanel.BEDARF_LUFT)


# Wird die Größe im offenen Sheet kleiner, stehen die Felder wieder fest.
func test_textgroesse_zurueck_auf_100_stellt_die_felder_wieder_fest() -> void:
	_lange_namen = true
	_aufbauen(BILDER[3], 200)
	_o.brennpunkt_sheet_oeffnen(ID)
	_geraete.textgroesse_waehlen(100)
	await _layout()
	assert_object(_o.inhalt_knoten().find_child("Feld0", false, false)).is_not_null()


# Schiffe und Reisen AC-56: Lehnt erst der Kern die Schiffszahl ab, steht der Satz mit der Zahl freier Schiffe am Knopf.
func test_schiffszahl_abgelehnt_vom_kern_nennt_die_freien_schiffe() -> void:
	# Arrange
	_aufbauen(BILDER[3])
	_kern.journal_grund = SchiffsPanel.GRUND_ZU_WENIG
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
	# Act
	(_o.inhalt_knoten().find_child("Plus", true, false) as Button).pressed.emit()
	(_o.inhalt_knoten().find_child("Setzen", true, false) as Button).pressed.emit()
	# Assert
	assert_str((_o.inhalt_knoten().find_child("Setzen", true, false) as Button).text).is_equal(ZU_WENIG)


# Dieselbe Ablehnung im Brennpunkt-Sheet nennt den Satz des gesperrten Felds statt des Kürzels.
func test_schiffsmassnahme_abgelehnt_vom_kern_nennt_kein_freies_schiff() -> void:
	# Arrange
	_lange_namen = true
	_aufbauen(BILDER[3])
	_kern.journal_grund = SchiffsPanel.GRUND_ZU_WENIG
	_o.brennpunkt_sheet_oeffnen(ID)
	# Act
	_o.brennpunkt_sheet().tippen(0)
	(_o.inhalt_knoten().find_child("Bestaetigen", true, false) as Button).pressed.emit()
	# Assert
	assert_str(_o.brennpunkt_sheet().ablehnung(0)).is_equal(String(HostOberflaeche.schluessel_als_text(
			BrennpunktSheet.S_KEIN_SCHIFF)))


# Die Karte erfährt die Oberkante, die das gewachsene Blatt wirklich hat.
func test_textgroesse_200_meldet_der_karte_die_wirkliche_oberkante() -> void:
	_aufbauen(BILDER[3], 200)
	(_wege()["Hafen"] as Callable).call()
	await _layout()
	_o._process(0.0)
	var gemeldet: Array = _karte.rufe.filter(func(r: Array) -> bool: return r[0] == EoFakeKarte.RUF_SHEET_OBERKANTE)
	assert_float(gemeldet[-1][1]).is_equal_approx(_o.sheet().get_global_rect().position.y, 1.0)


# Schriftgröße aller Texte je Blatt in Baumreihenfolge; Texte ohne Leerraum, denn der Umbruch hängt an der Schriftgröße.
func _schriften(stufe: int) -> Dictionary[String, Array]:
	_aufbauen(BILDER[3], stufe)
	var aus: Dictionary[String, Array] = {}
	for name_: String in _wege():
		_o.schliessen()
		(_wege()[name_] as Callable).call()
		await _layout()
		aus[name_] = _texte_im_blatt().map(func(c: Control) -> Array:
			return [_text_von(c).replace("\n", "").replace(" ", ""), c.get_theme_font_size(&"normal_font_size" if c is RichTextLabel else &"font_size")])
	_o.free()
	return aus


# Sichtbare Texte im offenen Blatt.
func _texte_im_blatt() -> Array[Control]:
	var aus: Array[Control] = []
	for art: String in ["Label", "Button", "RichTextLabel", "LineEdit", "TextEdit"]:
		for k: Node in _o.sheet().find_children("*", art, true, false):
			if (k as Control).is_visible_in_tree() and _text_von(k as Control) != "":
				aus.append(k as Control)
	return aus


static func _text_von(c: Control) -> String:
	return (c as RichTextLabel).get_parsed_text() if c is RichTextLabel else String(c.get(&"text"))


# --- Prüfung -------------------------------------------------------------------------------------------------------

# Oberkante unter der Safe Area; Titel sichtbar; jeder Knopf außerhalb des Scrollbereichs ganz im Bild, jeder darin nach
# dem Scrollen auch.
func _pruefen(wo: String, bild: Dictionary) -> void:
	var sheet: Rect2 = _o.sheet().get_global_rect()
	var unten: float = bild["h"] - bild["safe_u"]
	assert_float(sheet.position.y).override_failure_message("%s: Oberkante %.0f" % [wo, sheet.position.y]) \
			.is_greater_equal(bild["safe_o"])
	assert_float(sheet.end.y).override_failure_message(wo + ": Unterkante").is_equal_approx(bild["h"], TOLERANZ)
	assert_float(sheet.size.x).override_failure_message("%s: Breite %.0f" % [wo, sheet.size.x]) \
			.is_equal_approx(bild["b"], TOLERANZ)
	for k: Node in _o.sheet().find_children("*", "Button", true, false):
		var b: Button = k as Button
		if not b.is_visible_in_tree():
			continue
		assert_float(b.size.y).override_failure_message("%s: „%s“ ist %.0f dp hoch" % [wo, b.text, b.size.y]) \
				.is_greater_equal(BEDIEN_MIN)
		var fenster := Rect2(0.0, sheet.position.y, bild["b"], unten - sheet.position.y)
		var eltern: Node = b.get_parent()
		while eltern != _o.sheet():
			if eltern is ScrollContainer:
				(eltern as ScrollContainer).ensure_control_visible(b)
				await get_tree().process_frame
				fenster = fenster.intersection((eltern as ScrollContainer).get_global_rect())
			eltern = eltern.get_parent()
		# Bei großer Schrift kann ein Eintrag höher sein als der Scrollbereich; dann genügt eine Tippfläche davon.
		var getroffen: Rect2 = fenster.intersection(b.get_global_rect())
		if b.size.y > fenster.size.y and _o.sheet().theme != null and getroffen.size.y >= BEDIEN_MIN:
			continue
		assert_bool(fenster.grow(1.0).encloses(b.get_global_rect())).override_failure_message(
				"%s: „%s“ %s nicht in %s" % [wo, b.text, b.get_global_rect(), fenster]).is_true()


func _rolle() -> ScrollContainer:
	return _o.inhalt_knoten().find_children("*", "ScrollContainer", true, false)[0]


# --- Eingaben ------------------------------------------------------------------------------------------------------

func _finger(ort: Vector2, gedrueckt: bool) -> void:
	var t := InputEventScreenTouch.new()
	t.position = ort
	t.pressed = gedrueckt
	_bild.push_input(t, true)
	var m := InputEventMouseButton.new()
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.button_index = MOUSE_BUTTON_LEFT
	m.button_mask = MOUSE_BUTTON_MASK_LEFT if gedrueckt else 0
	m.pressed = gedrueckt
	m.position = ort
	m.global_position = ort
	_bild.push_input(m, true)


func _ziehen(von: Vector2, nach: Vector2) -> void:
	var z := InputEventScreenDrag.new()
	z.position = nach
	z.relative = nach - von
	_bild.push_input(z, true)
	var m := InputEventMouseMotion.new()
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.button_mask = MOUSE_BUTTON_MASK_LEFT
	m.position = nach
	m.global_position = nach
	m.relative = nach - von
	_bild.push_input(m, true)


# Wischt von der Mitte von [param rolle] um [param weg] dp in Schritten.
func _wischen(rolle: ScrollContainer, weg: float) -> void:
	var ort: Vector2 = rolle.get_global_rect().get_center()
	_finger(ort, true)
	for i: int in 10:
		var nach: Vector2 = ort + Vector2(0.0, weg / 10.0)
		_ziehen(ort, nach)
		ort = nach
		await get_tree().process_frame
	_finger(ort, false)
	await _layout()


# Wartet, bis [param rolle] nach dem Wischer steht; ein Tipp davor hält nur das Rollen an.
func _ausrollen(rolle: ScrollContainer) -> void:
	var beendet: Array[bool] = [false]
	rolle.scroll_ended.connect(func() -> void: beendet[0] = true)
	for _i: int in 300:
		if beendet[0]:
			break
		await get_tree().process_frame
	assert_bool(beendet[0]).override_failure_message("Der Bereich rollt noch.").is_true()


func _tippen(b: Button) -> void:
	var ort: Vector2 = b.get_global_rect().get_center()
	_finger(ort, true)
	await get_tree().process_frame
	_finger(ort, false)
	await _layout()


func _layout() -> void:
	for _i: int in 4:
		await get_tree().process_frame


# --- Aufbau --------------------------------------------------------------------------------------------------------

# Name des Blatts und wie es sich öffnet.
func _wege() -> Dictionary[String, Callable]:
	var kontor: Callable = func(eintrag: StringName) -> void:
		_o.leiste().kontor_getippt.emit()
		(_o.inhalt_knoten() as Kontor).tippen(eintrag)
	return {
		"Kontor": func() -> void: _o.leiste().kontor_getippt.emit(),
		"Abrechnung": kontor.bind(Kontor.EINTRAG_ABRECHNUNG),
		"Grundsätze": kontor.bind(Kontor.EINTRAG_GRUNDSAETZE),
		"Kredit": kontor.bind(Kontor.EINTRAG_KREDIT),
		"Tilgen": kontor.bind(Kontor.EINTRAG_TILGEN),
		"Darstellung": kontor.bind(Kontor.EINTRAG_DARSTELLUNG),
		"Was ist neu": kontor.bind(Kontor.EINTRAG_NEUIGKEITEN),
		"Was ist neu nach Update": func() -> void: _o.neuigkeiten_oeffnen(_neuigkeiten().versionen),
		"Menü": kontor.bind(Kontor.EINTRAG_SPIELSTAND),
		"Brennpunkte": func() -> void: _o.leiste().brennpunkte_getippt.emit(),
		"Brennpunkt": func() -> void: _o.brennpunkt_sheet_oeffnen(ID),
		"Linie": func() -> void: _karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID),
		"Linie auflösen": func() -> void:
			_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
			(_o.inhalt_knoten() as LinienPanel).aufloesen_gewaehlt.emit(ID),
		"Schiff": func() -> void:
			_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, ID)
			(_o.inhalt_knoten() as LinienPanel).schiff_gewaehlt.emit(ID),
		"Hafen": func() -> void: _karte.melden(Oberflaeche.TREFFER_HAFEN, ID),
		"Fremde Linie": func() -> void: _karte.melden(Oberflaeche.TREFFER_FREMDE_LINIE, ID),
		"Ergebniskarten": func() -> void: _karte.melden(Oberflaeche.TREFFER_KERBE, ID),
		"Export": func() -> void: _o.spielstand_export_zeigen("otd-2026-12-22.otd", false, 1336, 0, 273_600),
		"Import": func() -> void: _o.spielstand_import_zeigen(&"datei_beschaedigt"),
		"Vergleich": func() -> void: _o.spielstand_vergleich_zeigen(_pruefung()),
		"Neue Welt": func() -> void: _o.spielstand_neue_welt_streifen_zeigen("Reederei Nordlicht", "Petrol", "Hamburg"),
	}


# Aktion je Blatt, nach der es mehr Inhalt zeigt als beim Öffnen.
func _aktionen() -> Dictionary[String, Callable]:
	var druecken: Callable = func(knoten: String) -> void:
		(_o.inhalt_knoten().find_child(knoten, true, false) as Button).pressed.emit()
	return {
		"Grundsätze": func() -> void:
			druecken.call("Feld1")
			druecken.call("Setzen"),
		"Kredit": func() -> void:
			(_o.inhalt_knoten() as KreditSheet).stufe_tippen(0)
			druecken.call("Primaer"),
		"Brennpunkt": func() -> void:
			druecken.call("Feld0")
			druecken.call("Bestaetigen"),
		"Export": func() -> void: _o.spielstand_export_melden(&"fehlgeschlagen"),
		"Import": func() -> void: _o.spielstand_import_zeigen(&"datei_beschaedigt"),
		"Linie": func() -> void: (_o.inhalt_knoten() as LinienPanel).aufloesen_gewaehlt.emit(ID),
		# Zuletzt: Die gewählte Größe gilt danach für jedes Blatt.
		"Darstellung": func() -> void: (_o.inhalt_knoten() as DarstellungSheet).stufe_tippen(200),
	}


# [param stufe]: Textgröße in Prozent, die schon im Geräte-Speicher liegt; 0 ohne Eintrag.
# --- Abrechnungsbogen (UX `kontor.md`, Layout Zones; KO-3, KO-4, KO-11) ----------------------------------------------

# Feste Oberkante `bogen_oben`, Zeilen bis `daumen_oben`, darunter die Einträge; „Weiter“ steht fest am unteren Rand.
func test_bogen_oberkante_fest_und_eintraege_ab_daumen_oben() -> void:
	for fall: Array in [[BILDER[3], 231.0, 555.7], [BILDER[2], 204.0, 451.3], [BILDER_KNAPP[1], 204.0, 385.3]]:
		for in_folge: bool in [true, false]:
			# Arrange
			var bild: Dictionary = fall[0]
			_aufbauen(bild)
			_o.kartenrand_setzen(24.0, 44.0)

			# Act
			_bogen_oeffnen(in_folge)
			await _layout()

			# Assert
			var wo: String = "%d × %d, Folge %s" % [bild["b"], bild["h"], in_folge]
			var b: Abrechnungsbogen = _o.inhalt_knoten() as Abrechnungsbogen
			assert_float(_o.sheet().global_position.y).override_failure_message(wo).is_equal_approx(fall[1], 1.0)
			assert_float(_gemeldet()).override_failure_message(wo).is_equal_approx(fall[1], 1.0)
			assert_float(b.kopf().get_global_rect().position.y).is_equal_approx(fall[1], 1.0)
			assert_float(b.kopf().size.x).is_equal_approx(bild["b"], TOLERANZ)
			assert_float(b.kopf().size.y).override_failure_message(wo).is_equal_approx(44.0, 1.0)
			assert_float(b.liste().global_position.y).override_failure_message(wo).is_equal_approx(fall[2], 1.0)
			assert_bool(b.weiter_knopf() != null).is_equal(in_folge)
			if in_folge:
				assert_float(b.weiter_knopf().get_global_rect().end.y).override_failure_message(wo) \
						.is_equal_approx(bild["h"] - bild["safe_u"] - 16.0, 1.0)
				assert_float(b.liste().get_global_rect().end.y).is_less_equal(b.weiter_knopf().global_position.y)
			_o.free()


# KO11: Auf 320 × 568 passen drei Einträge und „Weiter“ nicht zusammen; die Liste scrollt und nennt den Rest.
func test_bogen_liste_scrollt_auf_320_und_nennt_den_rest() -> void:
	# Arrange
	_aufbauen(BILDER_KNAPP[1])
	_o.kartenrand_setzen(24.0, 44.0)

	# Act
	_bogen_oeffnen(true)
	await _layout()

	# Assert
	var b: Abrechnungsbogen = _o.inhalt_knoten() as Abrechnungsbogen
	assert_int(b.liste().verdeckte()).is_equal(1)
	assert_str(b.liste().hinweis_text()).is_not_empty()


# KO-5: Mehrere Stichtage seit dem letzten Besuch stehen mit Zahl und letzter Uhrzeit rechts im Kopf.
# Auflagen der Bildabnahme 2026-12-23: Beträge fluchten auch neben dem Scrollbalken mit den Pfeilen, der Kopf nennt den
# verdeckten Rest (UR6), „Weiter“ hat einen Druckzustand (KO-15).
func test_bogen_auf_320_fluchtet_nennt_den_rest_und_zeigt_den_druck() -> void:
	# Arrange
	_aufbauen({"b": 320.0, "h": 568.0, "safe_o": 20.0, "safe_u": 0.0})

	# Act
	_bogen_oeffnen(true)
	for _i: int in 3:
		await get_tree().process_frame
	var b := _o.inhalt_knoten() as Abrechnungsbogen

	# Assert
	assert_bool(b.zeilen().get_v_scroll_bar().visible).is_true()
	var betrag: Control = b.verlauf().get_parent()
	assert_float(betrag.get_global_rect().end.x).is_equal_approx(b.weiter_knopf().get_global_rect().end.x, 1.0)
	assert_str(b.zeilen().hinweis_text()).is_equal("scrollt")
	var ruhe := b.weiter_knopf().get_theme_stylebox(&"normal") as StyleBoxFlat
	var druck := b.weiter_knopf().get_theme_stylebox(&"pressed") as StyleBoxFlat
	assert_bool(ruhe.bg_color.is_equal_approx(druck.bg_color)).is_false()
	assert_bool(b.weiter_knopf().get_theme_color(&"font_pressed_color").is_equal_approx(druck.bg_color)).is_false()


# Regel 25: Bei 200 % auf 320 × 568 bleiben unter dem Kopf die Kasse und die folgende Zeile lesbar, nichts liegt darüber.
# Der Titel steht fest; der Stichtag scrollt dort als Lesezeile mit.
func test_bogen_zeigt_bei_200_prozent_auf_kleinem_bild_die_kasse_ganz() -> void:
	for bild: Dictionary in BILDER_KNAPP:
		# Arrange
		_aufbauen(bild, 200)
		_o.kartenrand_setzen(24.0, 44.0)
		_o.stichtage_quelle_setzen(func(_s: Snapshot) -> int: return 4)
		# Ohne Dispo-Band; mit ihm steht zuerst die Warnung.
		_wls.kassen = {BESITZER: 5_000}
		_wls.naechster_stichtag_s = 64_800
		var z := HauptbuchZeile.new()
		z.besitzer = BESITZER
		_wls.hauptbuch = [z]
		_o._process(0.0)

		# Act
		_o.call(&"_folge_oeffnen", Oberflaeche.ABRECHNUNGSBOGEN)
		await _layout()

		# Assert
		var b := _o.inhalt_knoten() as Abrechnungsbogen
		var wo: String = "%d × %d" % [bild["b"], bild["h"]]
		var kasse: Label = b.zeilen().find_children("*", "Label", true, false).filter(
				func(l: Label) -> bool: return l.text == b.inhalt_lesen().kasse.name)[0]
		var zeile_h: float = b.kopf().get_theme_default_font().get_height(26)
		assert_float(b.zeilen().get_global_rect().end.y - kasse.get_global_rect().end.y).override_failure_message(
				wo + ": Platz unter der Kasse").is_greater_equal(zeile_h)
		assert_str(b.zeilen().hinweis_text()).override_failure_message(wo + ": Hinweis über den Zeilen").is_empty()
		assert_object(b.kopf().find_child("Titel", true, false)).is_not_null()
		var stichtag: Label = b.find_child("Stichtag", true, false)
		assert_str(stichtag.text).is_equal(b.inhalt_lesen().kopf_stichtag).starts_with("4")
		b.zeilen().ensure_control_visible(stichtag)
		await _layout()
		assert_bool(b.zeilen().get_global_rect().grow(1.0).encloses(stichtag.get_global_rect())).override_failure_message(
				wo + ": Stichtag nicht erreichbar").is_true()
		_o.free()


# Reicht der Platz, bleibt der Stichtag auch bei 200 % rechts im Kopf (KO-5).
func test_bogen_laesst_den_stichtag_bei_genug_platz_im_kopf() -> void:
	for fall: Array in [[BILDER_KNAPP[1], 100], [BILDER[3], 200]]:
		_aufbauen(fall[0], fall[1])
		_o.kartenrand_setzen(24.0, 44.0)
		_o.stichtage_quelle_setzen(func(_s: Snapshot) -> int: return 4)
		var z := HauptbuchZeile.new()
		z.besitzer = BESITZER
		_wls.hauptbuch = [z]
		_o._process(0.0)
		_o.call(&"_folge_oeffnen", Oberflaeche.ABRECHNUNGSBOGEN)
		await _layout()
		assert_object((_o.inhalt_knoten() as Abrechnungsbogen).kopf().find_child("Stichtag", true, false)).is_not_null()
		_o.free()


func test_bogen_kopf_nennt_die_zahl_der_stichtage() -> void:
	for fall: Array in [[0, "Stichtag 06:00"], [1, "Stichtag 06:00"], [3, "3 Stichtage · zuletzt 06:00"]]:
		# Arrange
		_aufbauen(BILDER[3])
		_o.stichtage_quelle_setzen(func(_s: Snapshot) -> int: return fall[0])
		_wls.naechster_stichtag_s = 64_800
		var z := HauptbuchZeile.new()
		z.besitzer = BESITZER
		_wls.hauptbuch = [z]
		_o._process(0.0)

		# Act
		_bogen_oeffnen(true)

		# Assert
		var text: Label = (_o.inhalt_knoten() as Abrechnungsbogen).kopf().find_child("Stichtag", true, false)
		assert_str(text.text).is_equal(fall[1])
		_o.free()


func _bogen_oeffnen(in_folge: bool) -> void:
	if in_folge:
		_o.call(&"_folge_oeffnen", Oberflaeche.ABRECHNUNGSBOGEN)
		return
	_o.call(&"_kontor_oeffnen")
	(_o.inhalt_knoten() as Kontor).tippen(Kontor.EINTRAG_ABRECHNUNG)


func _aufbauen(bild: Dictionary, stufe: int = 0) -> void:
	# Je Bild ein eigenes Gerät, sonst gilt die gewählte Textgröße weiter.
	_plattform = FestePlattform.new()
	_bild.size = Vector2i(int(bild["b"]), int(bild["h"]))
	_o = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(_o)
	_o.set_process(false)
	_karte = auto_free(EoFakeKarte.new())
	var umgebung: SpeicherUmgebung = SpeicherUmgebung.new(FakeAdapter.new(), AuftragsZaehler.new())
	umgebung.pruefen()
	_kern = EoFakeKernJournal.new()
	_o.einrichten(EoFakeLs.new(), _kern, EoFakePrognose.new(), _karte, _text,
			EoFakeLs.brennpunkte_lesen, OberflaecheMasse.aus_text(_lesen(HostOberflaeche.PFAD_MASSE)),
			FesteSicht.new(umgebung, null, KernStatus.new()), null, SpielstandMeldungenWerte.aus_text(_lesen(MELDUNGEN)))
	_o.zeit_quelle_setzen(func() -> int: return 0)
	var darstellung: DarstellungSheet.Werte = DarstellungSheet.Werte.aus_text(_lesen(HostOberflaeche.PFAD_DARSTELLUNG))
	_o.kontor_werte_setzen(Abrechnungsbogen.Werte.aus_text(_lesen(HostOberflaeche.PFAD_BOGEN)),
			GrundsaetzeBlatt.Werte.aus_text(_lesen(HostOberflaeche.PFAD_GRUNDSAETZE)),
			KreditSheet.Werte.aus_text(_lesen(HostOberflaeche.PFAD_KREDIT)),
			KreditSheet.Gruende.aus_text(_lesen(HostOberflaeche.PFAD_GRUENDE)), darstellung, darstellung.feld_h)
	_o.kontor_quellen_setzen(func(_s: Snapshot) -> WirtschaftLesesicht: return _wls, BESITZER,
			func() -> String: return "", Callable(), REGELN)
	if stufe > 0:
		GeraeteEinstellungen.new(_plattform, darstellung.textgroesse_stufen).textgroesse_waehlen(stufe)
	_geraete = GeraeteEinstellungen.new(_plattform, darstellung.textgroesse_stufen)
	_o.geraete_setzen(_geraete)
	_o.neuigkeiten_setzen(_neuigkeiten())
	var schiffs_roh: String = _lesen(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(_lesen(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_LINIEN_PANEL)), SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.karte_zweig_quellen_setzen(_brennpunkte, _linie, _schiff, _hafen,
			func(_s: Snapshot, _id: int) -> InfokarteFremdeLinie.Daten: return InfokarteFremdeLinie.Daten.new())
	_o.brennpunkt_quellen_setzen(func(_bp: Brennpunkt) -> Array[Kommando]: return _kandidaten(), 3)
	_o.ergebniskarten_quelle_setzen(func(_s: Snapshot, _p: PackedInt64Array) -> Array: return _ergebniskarten())
	_plattform.lage_setzen(PlattformLage.new({&"safe_o": bild["safe_o"], &"safe_u": bild["safe_u"]}))
	_o.plattform_verbinden(_plattform, HostOberflaeche.schluessel_als_text)


# Der Text des Spiels als neueste von zwei Versionen.
func _neuigkeiten() -> Neuigkeiten:
	var d: Dictionary = JSON.parse_string(_lesen(Neuigkeiten.DATEI))
	var alt: Dictionary = (d["versionen"][0] as Dictionary).merged({"version": "0.0.1"}, true)
	(d["versionen"] as Array).append(alt)
	return Neuigkeiten.aus_text(JSON.stringify(d))


func _text(schluessel: StringName) -> String:
	if _lange_namen and String(schluessel).begins_with("bm_feld_"):
		return LANGER_NAME
	return HostOberflaeche.schluessel_als_text(schluessel)


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _brennpunkte(_s: Snapshot) -> BrennpunktListe:
	var l := BrennpunktListe.new()
	for i: int in 5:
		l.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.ENGPASS, ID + i, 0, 1000 - i, [] as Array[StringName]))
	l.gesamt = 9
	return l


func _kandidaten() -> Array[Kommando]:
	var r: Array[Kommando] = []
	for i: int in 3:
		var k := Kommando.new()
		if _lange_namen:
			k.art = LiniennetzApi.ART_TAKT_SETZEN if i > 0 else SchiffeApi.ART_SCHIFFSZAHL_SETZEN
			k.nutzdaten = {LiniennetzApi.NUTZ_LINIE: ID, LiniennetzApi.NUTZ_STUFE: i} if i > 0 \
					else {SchiffeApi.NUTZ_LINIE: ID, SchiffeApi.NUTZ_SOLL: 9}
			r.append(k)
			continue
		k.art = EngpassApi.ART_GRUNDSATZ_SETZEN
		k.nutzdaten = {EngpassApi.NUTZ_WAHL: &"kurz_laden"}
		r.append(k)
	return r


func _linie(_s: Snapshot, kennung: int) -> LinienPanel.Daten:
	var d := LinienPanel.Daten.new()
	d.linie_id = kennung
	d.linie = LANG
	d.lage = "hinkt nach"
	d.aktuell = 8
	d.frei = 2
	d.bedarf = 9
	d.flotte_max = 12
	d.text_zu_wenig = ZU_WENIG
	d.vorschau_zu = func(_soll: int) -> String: return _vorschau
	d.takt_stufen.assign([{"h": 24, "bedarf": 3}, {"h": 12, "bedarf": 5}, {"h": 8, "bedarf": 7}, {"h": 6, "bedarf": 9}])
	d.takt_stufe = 3
	for i: int in 2:
		var r := LinienPanel.Richtung.new()
		r.richtung = "Richtung Rotterdam"
		r.hafen = "Hamburg"
		r.teu = 1200
		d.wartend.append(r)
	for i: int in _schiffe:
		var s := LinienPanel.SchiffEintrag.new()
		s.id = i + 1
		s.text = "Feeder · fährt nach Rotterdam, Ankunft in 3 h"
		d.schiffe.append(s)
	return d


func _schiff(_s: Snapshot, kennung: int) -> SchiffsPanel.Daten:
	var d := SchiffsPanel.Daten.new()
	d.schiff_id = kennung
	d.klasse = "Feeder"
	d.zustand = SchiffsPanel.Zustand.AUSSCHEIDEND
	d.linie_id = ID
	d.linie = LANG
	d.reede_hafen = "Rotterdam"
	d.ziel_hafen = "Hamburg"
	d.t_ankunft_s = 3600
	d.ladung_teu = 400
	d.kapazitaet_teu = 900
	return d


func _hafen(_s: Snapshot, _kennung: int) -> HafenPanel.Daten:
	var d := HafenPanel.Daten.new()
	d.hafen = "Rotterdam"
	d.gruende = [HafenPanel.Grund.KAI]
	d.kais = 2
	d.belegt = 2
	d.eigene_linie = true
	d.kai_last_pm = 1200
	d.kais_noetig = 3
	d.stau = true
	d.jetzt = 90_000
	d.stau_dauer_s = 21_600
	d.wartend_b = 300
	d.grenze_b = 400
	d.wartend_gesamt = 3000
	d.wartend_eigen = 1000
	d.wartend_welt = 1000
	d.wartend_fremd = 1000
	for i: int in 6:
		var w := HafenPanel.WarteSchiff.new()
		w.klasse = "Feeder"
		w.linie = LANG
		d.warteschlange.append(w)
		var z := HafenPanel.Ziel.new()
		z.name = "Hamburg"
		z.teu = 100 * (i + 1)
		z.linie = LANG
		d.ziele.append(z)
		var l := HafenPanel.LinienEintrag.new()
		l.id = i + 1
		l.linie = LANG
		d.linien.append(l)
	var schiff := HafenPanel.SchiffEintrag.new()
	schiff.id = ID
	schiff.klasse = "Feeder"
	d.schiffe.append(schiff)
	return d


func _ergebniskarten() -> Array:
	var karten: Array = []
	for _i: int in 6:
		var d := Ergebniskarte.Daten.new()
		d.kerbe = _kerbe
		karten.append(d)
	return karten


func _pruefung() -> ImportPruefung:
	var p: ImportPruefung = ImportPruefung.new()
	p.grund = ImportPruefung.Grund.OK
	p.lokal_vorhanden = true
	p.lokal_spielzeit = 9 * 86400
	p.lokal_sicherungszeit = 1_797_000_000
	p.import_spielzeit = 3 * 86400
	p.import_sicherungszeit = 1_796_000_000
	p.import_aelter = true
	return p
