## Story 016 Hafen-Panel: Engpass AC-41, Fracht AC-65, AC-66 (Texte und Knoten; Screenshots in der Belegszene
## `tests/web/hafen_panel_szene.gd`).
extends GdUnitTestSuite

const Lagen: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/hafen_panel_lagen.gd")


func _panel(d: HafenPanel.Daten) -> HafenPanel:
	var p: HafenPanel = auto_free(HafenPanel.new(Lagen.werte(), Lagen.texte()))
	p.zeigen(d)
	return p


func _text(p: HafenPanel, pfad: String) -> String:
	var l: Label = p.get_node_or_null(pfad if pfad == "Titel" else "Rolle/Inhalt/" + pfad) as Label
	return l.text if l != null else "<fehlt: %s>" % pfad


# --- Engpass AC-41 ---

func test_hafen_panel_ac41_lage_ac25_zeigt_kai_abschnitt() -> void:
	var p: HafenPanel = _panel(Lagen.ac25())
	assert_str(_text(p, "Titel")).is_equal("Hafen 3 · Kai und Umstieg")
	assert_str(_text(p, "KaiZeile")).is_equal("Kais: 1, belegt 1")
	assert_str(_text(p, "LastZeile")).is_equal("Kai-Last 18 %")
	assert_str(_text(p, "WartenZeile")).is_equal("Warten auf Kai: 2 Schiffe")
	assert_str(_text(p, "Schiff0")).is_equal("Feeder · Linie Z · wartet seit mindestens 6 h, geht vor")
	assert_str(_text(p, "Schiff1")).is_equal("Feeder · Linie Y")
	assert_str(_text(p, "StauZeile")).is_equal("Stau seit 9 h")
	assert_str(_text(p, "UmsteigerZeile")).is_equal("Umsteiger gebremst: 780 von 600 TEU")


func test_hafen_panel_ac41_wartendes_schiff_ohne_klasse_oder_linie_ohne_trennpunkt() -> void:
	var d: HafenPanel.Daten = Lagen.ac25()
	d.warteschlange[0].klasse = ""
	d.warteschlange[0].linie = ""
	d.warteschlange[0].vorgehend = false
	d.warteschlange[1].linie = ""
	var p: HafenPanel = _panel(d)
	assert_object(p.get_node_or_null("Rolle/Inhalt/Schiff0")).is_null()
	assert_str(_text(p, "Schiff1")).is_equal("Feeder")


func test_hafen_panel_ac41_kais_noetig_gleich_kais_ruhig_zeile_entfaellt() -> void:
	var p: HafenPanel = _panel(Lagen.ac25())
	assert_object(p.get_node_or_null("Rolle/Inhalt/RuhigZeile")).is_null()


func test_hafen_panel_ac41_1067_promille_zeigt_107_prozent_und_zwei_kais() -> void:
	var d: HafenPanel.Daten = Lagen.ac25()
	d.kai_last_pm = 1067
	d.kais_noetig = 2
	var p: HafenPanel = _panel(d)
	assert_str(_text(p, "LastZeile")).is_equal("Kai-Last 107 %")
	assert_str(_text(p, "RuhigZeile")).is_equal("Für ruhigen Betrieb: 2 Kais")


func test_hafen_panel_ac41_stau_3599_s_zeigt_unter_1_h() -> void:
	var d: HafenPanel.Daten = Lagen.ac25()
	d.jetzt = d.stau_seit + 3599
	assert_str(_text(_panel(d), "StauZeile")).is_equal("Stau seit unter 1 h")


func test_hafen_panel_ac41_stau_5400_s_rundet_auf_2_h() -> void:
	var d: HafenPanel.Daten = Lagen.ac25()
	d.jetzt = d.stau_seit + 5400
	assert_str(_text(_panel(d), "StauZeile")).is_equal("Stau seit 2 h")


func test_hafen_panel_ac41_ohne_eigene_linie_und_ohne_stau_entfallen_zeilen() -> void:
	var d: HafenPanel.Daten = Lagen.ac25()
	d.eigene_linie = false
	d.stau = false
	d.gruende = []
	d.warteschlange = []
	d.bremse_greift = false
	d.wartend_b = 240
	var p: HafenPanel = _panel(d)
	assert_object(p.get_node_or_null("Rolle/Inhalt/LastZeile")).is_null()
	assert_object(p.get_node_or_null("Rolle/Inhalt/StauZeile")).is_null()
	assert_object(p.get_node_or_null("Rolle/Inhalt/WartenZeile")).is_null()
	assert_str(_text(p, "Titel")).is_equal("Hafen 3")
	assert_str(_text(p, "UmsteigerZeile")).is_equal("Eigene Umsteiger hier: 240 von 600 TEU")


# --- Fracht AC-65 ---

func test_hafen_panel_ac65_kopf_zeigt_410_und_teile_120_240_50() -> void:
	var p: HafenPanel = _panel(Lagen.ac65())
	assert_str(_text(p, "Gesamt")).is_equal("Wartend 410 TEU")
	assert_object(p.get_node_or_null("Rolle/Inhalt/Balken")).is_not_null()
	assert_str(_text(p, "Teile/Eigen")).is_equal("eigen 120")
	assert_str(_text(p, "Teile/Welt")).is_equal("Welt 240")
	assert_str(_text(p, "Teile/Fremd")).is_equal("fremd 50")


func test_hafen_panel_ac65_ziele_absteigend_vier_zeilen_und_rest() -> void:
	var p: HafenPanel = _panel(Lagen.ac65())
	assert_str(_text(p, "Ziel0/Text")).is_equal("Hafen 1: 120 TEU · über L1")
	assert_str(_text(p, "Ziel1/Text")).is_equal("Hafen 4: 100 TEU · kein Weg")
	assert_str(_text(p, "Ziel2/Text")).is_equal("Hafen 6: 70 TEU · über L3")
	assert_str(_text(p, "Ziel3/Text")).is_equal("Hafen 8: 70 TEU · über L1")
	assert_object(p.get_node_or_null("Rolle/Inhalt/Ziel4")).is_null()
	assert_str(_text(p, "ZielRest")).is_equal("2 weitere Ziele: 60 TEU")


func test_hafen_panel_ac65_rest_einzahl_bei_einem_weiteren_ziel() -> void:
	var d: HafenPanel.Daten = Lagen.ac65()
	d.ziele.pop_back()
	var p: HafenPanel = _panel(d)
	assert_str(_text(p, "ZielRest")).is_equal("1 weiteres Ziel: 20 TEU")


func test_hafen_panel_ac65_zeichen_gefuellt_mit_weg_umriss_ohne_weg() -> void:
	var p: HafenPanel = _panel(Lagen.ac65())
	assert_bool(p.get_node("Rolle/Inhalt/Ziel0/Zeichen").gefuellt()).is_true()
	assert_bool(p.get_node("Rolle/Inhalt/Ziel1/Zeichen").gefuellt()).is_false()


func test_hafen_panel_ac65_rundung_auf_10_halbe_auf() -> void:
	assert_int(HafenPanel.teu_runden(725)).is_equal(730)
	assert_int(HafenPanel.teu_runden(405)).is_equal(410)
	assert_int(HafenPanel.teu_runden(124)).is_equal(120)
	assert_int(HafenPanel.teu_runden(45)).is_equal(50)


# --- Fracht AC-66 ---

func test_hafen_panel_ac66_fuss_vor_mitternacht_zeigt_30() -> void:
	assert_str(_text(_panel(Lagen.ac66(false)), "Fuss")).is_equal("Heute abgeliefert: 30 TEU")


func test_hafen_panel_ac66_fuss_nach_mitternacht_zeigt_120() -> void:
	assert_str(_text(_panel(Lagen.ac66(true)), "Fuss")).is_equal("Heute abgeliefert: 120 TEU")


# --- Lesen über den Leser, ein Snapshot je Bild ---

func test_hafen_panel_aktualisieren_liest_je_snapshot_id_einmal() -> void:
	var gelesen: Array[int] = [0]
	var leser: Callable = func(_s: Snapshot) -> HafenPanel.Daten:
		gelesen[0] += 1
		return Lagen.ac66(gelesen[0] > 1)
	var p: HafenPanel = auto_free(HafenPanel.new(Lagen.werte(), Lagen.texte(), leser))
	var s1: Snapshot = Snapshot.new()
	s1.snapshot_id = 1
	p.aktualisieren(s1)
	p.aktualisieren(s1)
	assert_int(gelesen[0]).is_equal(1)
	var s2: Snapshot = Snapshot.new()
	s2.snapshot_id = 2
	p.aktualisieren(s2)
	assert_int(gelesen[0]).is_equal(2)
	assert_str(_text(p, "Fuss")).is_equal("Heute abgeliefert: 120 TEU")


func test_hafen_panel_texte_fehlender_schluessel_liefert_null() -> void:
	var d: Dictionary = Lagen.TEXTE.duplicate()
	d.erase("fuss")
	assert_object(HafenPanel.Texte.aus_dict(d)).is_null()


# --- Linien je Hafen (EO Regel 8; UX `panels.md`, Linien-Eintrag) ---

func test_hafen_panel_linien_je_hafen_name_und_lage_als_letzte_liste() -> void:
	var p: HafenPanel = _panel(Lagen.mit_linien())
	var eintraege: Node = p.get_node("Linien/Eintraege")
	assert_int(eintraege.get_child_count()).is_equal(2)
	assert_str((eintraege.get_node("Linie0") as Button).text).is_equal("Nord · hinkt ›")
	assert_str((eintraege.get_node("Linie1") as Button).text).is_equal("Süd ›")
	assert_float((eintraege.get_node("Linie0") as Button).custom_minimum_size.y).is_equal(60.0)
	assert_object(p.get_child(p.get_child_count() - 1)).is_same(p.get_node("Linien"))


func test_hafen_panel_linien_je_hafen_tipp_meldet_kennung() -> void:
	var p: HafenPanel = _panel(Lagen.mit_linien())
	var gemeldet: Array[int] = []
	p.linie_gewaehlt.connect(func(id: int) -> void: gemeldet.append(id))
	(p.get_node("Linien/Eintraege/Linie1") as Button).pressed.emit()
	assert_array(gemeldet).is_equal([9])


func test_hafen_panel_ohne_eigene_linie_keine_liste() -> void:
	var p: HafenPanel = _panel(Lagen.mit_linien())
	p.zeigen(Lagen.ac25())
	assert_object(p.get_node_or_null("Linien")).is_null()


# UX PN-4: viele Einträge scrollen in sich; ein angeschnittener Eintrag zeigt, dass mehr kommt.
func test_hafen_panel_viele_linien_scrollen_in_sich() -> void:
	var d: HafenPanel.Daten = Lagen.mit_linien()
	var eine: Control = _panel(d).get_node("Linien")
	assert_float(eine.custom_minimum_size.y).is_equal(128.0)
	for i: int in 10:
		var l: HafenPanel.LinienEintrag = HafenPanel.LinienEintrag.new()
		l.id = 20 + i
		l.linie = "L%d" % i
		d.linien.append(l)
	var viele: Control = _panel(d).get_node("Linien")
	assert_float(viele.custom_minimum_size.y).is_equal(150.0)
	assert_int(viele.get_node("Eintraege").get_child_count()).is_equal(12)


# --- Schiffsliste im Hafen-Panel (Schiffe und Reisen AC-54; UX `panels.md`, Schiffs-Eintrag: Name · Zustand, Ladung) ---

func test_hafen_panel_schiffe_stehen_nach_den_linien_mit_zustand_und_ladung() -> void:
	var p: HafenPanel = _panel(Lagen.mit_schiffen())
	var texte: Array = p.get_node("Linien/Eintraege").get_children().map(func(b: Button) -> String: return b.text)
	assert_array(texte).is_equal(["Nord · hinkt ›", "Süd ›", "Feeder · Am Kai, 180 von 300 TEU ›",
			"Feeder · Wartet auf Kai, 0 von 300 TEU ›", "Feeder · Frei auf Reede ›"])


func test_hafen_panel_tipp_auf_schiff_meldet_kennung() -> void:
	var p: HafenPanel = _panel(Lagen.mit_schiffen())
	var gemeldet: Array[int] = []
	p.schiff_gewaehlt.connect(func(id: int) -> void: gemeldet.append(id))
	(p.get_node("Linien/Eintraege/SchiffEintrag1") as Button).pressed.emit()
	assert_array(gemeldet).is_equal([32])


func test_hafen_panel_nur_schiffe_ohne_linie_zeigt_die_liste() -> void:
	var d: HafenPanel.Daten = Lagen.mit_schiffen()
	d.linien.clear()
	assert_int(_panel(d).get_node("Linien/Eintraege").get_child_count()).is_equal(3)


# --- Schiffe je Zustand (Schiffe und Reisen AC-57, UI Requirements „je Hafen“; UX `panels.md` UR5, UR7) ---

func _aufteilung(p: HafenPanel) -> Array:
	return p.get_node("Rolle/Inhalt").get_children().filter(func(k: Node) -> bool:
			return k.name.begins_with("Zustand") or k.name.begins_with("FreiKlasse")).map(
			func(l: Label) -> String: return l.text)


func test_hafen_panel_ac57_zaehlt_schiffe_je_zustand_und_freie_je_klasse() -> void:
	var d: HafenPanel.Daten = Lagen.mit_schiffen()
	for w: Array in [["Feeder", HafenPanel.SchiffLage.AM_KAI], ["Panamax", HafenPanel.SchiffLage.FREI],
			["Feeder", HafenPanel.SchiffLage.FREI], ["Feeder", HafenPanel.SchiffLage.WARTET_AUF_ABFAHRT]]:
		var s: HafenPanel.SchiffEintrag = HafenPanel.SchiffEintrag.new()
		s.klasse = w[0]
		s.lage = w[1]
		d.schiffe.append(s)
	assert_array(_aufteilung(_panel(d))).is_equal(["Am Kai: 2", "Wartet auf Kai: 1", "Wartet auf Abfahrt: 1",
			"Frei auf Reede: 3", "davon Feeder: 2", "davon Panamax: 1"])


func test_hafen_panel_ac57_zeilen_mit_wert_0_entfallen() -> void:
	var p: HafenPanel = _panel(Lagen.mit_schiffen())
	assert_array(_aufteilung(p)).is_equal(["Am Kai: 1", "Wartet auf Kai: 1", "Frei auf Reede: 1", "davon Feeder: 1"])
	p.zeigen(Lagen.mit_linien())
	assert_array(_aufteilung(p)).is_empty()


# UR7: Die Aufteilung ist die letzte Gruppe vor der Fußzeile.
func test_hafen_panel_ac57_aufteilung_steht_direkt_vor_dem_fuss() -> void:
	var namen: Array = _panel(Lagen.mit_schiffen()).get_node("Rolle/Inhalt").get_children().map(
			func(k: Node) -> String: return k.name)
	assert_array(namen.slice(-5)).is_equal(["Zustand0", "Zustand1", "Zustand3", "FreiKlasse0", "Fuss"])


# UX `panels.md`, Information Hierarchy (UR7): Fracht und Ziele vor Kai und Warteschlange, danach Umsteiger und Fuß.
func test_hafen_panel_lesezeilen_stehen_in_der_reihenfolge_der_spec() -> void:
	# Arrange
	var d: HafenPanel.Daten = Lagen.ac25()
	var fracht: HafenPanel.Daten = Lagen.ac65()
	d.wartend_gesamt = fracht.wartend_gesamt
	d.ziele = fracht.ziele

	# Act
	var inhalt: Node = _panel(d).get_node("Rolle/Inhalt")

	# Assert
	var folge: Array[int] = []
	for knoten: String in ["Gesamt", "Balken", "Teile", "Ziel0", "ZielRest", "KaiZeile", "LastZeile", "WartenZeile",
			"StauZeile", "UmsteigerZeile", "Fuss"]:
		folge.append(inhalt.get_node(knoten).get_index())
	var sortiert: Array[int] = folge.duplicate()
	sortiert.sort()
	assert_array(folge).is_equal(sortiert)
