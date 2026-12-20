## Prüft den Zustand "Ohne Speicher" des Einstiegs (einstieg/005; GDD Einstieg Regel 2 Zeile L10, States).
## Reine Logik ohne Knoten: Sheet, Gründungsblatt, Wechsel nach Live, Sperre des Gründungsblatts.
extends GdUnitTestSuite

const HINWEIS: String = "Hinweis-Testtext"


func _l10() -> Einstieg:
	var e: Einstieg = Einstieg.new(_texte())
	e.auf_ladeergebnis(&"L10")
	return e


func _texte() -> EinstiegTexte:
	var t: EinstiegTexte = EinstiegTexte.laden()
	t.hinweisband_ohne_speicher = HINWEIS
	return t


func test_l10_zeigt_zuerst_das_sheet_im_zustand_gruendung() -> void:
	var e: Einstieg = _l10()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH)
	assert_str(String(e.zustand())).is_equal("gruendung")
	assert_bool(e.hinweisband().is_empty()).is_true()


func test_sheet_schliessen_zeigt_das_gruendungsblatt_und_meldet_es_einmal() -> void:
	var e: Einstieg = _l10()
	var gemeldet: Array[int] = []
	e.bildschirm_gewechselt.connect(func(b: Verteilung.Bildschirm) -> void: gemeldet.append(b))
	assert_bool(e.sheet_schliessen()).is_true()
	assert_bool(e.sheet_schliessen()).is_false()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
	assert_array(gemeldet).is_equal([Verteilung.Bildschirm.GRUENDUNGSBLATT])


func test_sheet_schliessen_ohne_l10_ist_wirkungslos() -> void:
	var e: Einstieg = Einstieg.new()
	e.auf_ladeergebnis(&"L1")
	assert_bool(e.sheet_schliessen()).is_false()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)


func test_kern_live_vor_dem_blatt_aendert_nichts() -> void:
	var e: Einstieg = _l10()
	assert_bool(e.kern_ist_live()).is_false()
	assert_str(String(e.zustand())).is_equal("gruendung")


func test_kern_live_nach_dem_blatt_geht_in_ohne_speicher_mit_karte_und_band() -> void:
	var e: Einstieg = _l10()
	e.sheet_schliessen()
	# Das Blatt steht nach dem Sheet; der Einstieg wechselt erst nach seinem Abgleiten (identitaet/010).
	e.gruendung_blatt_abgeglitten()
	var zustaende: Array[StringName] = []
	e.zustand_gewechselt.connect(func(z: StringName) -> void: zustaende.append(z))
	assert_bool(e.kern_ist_live()).is_true()
	assert_str(String(e.zustand())).is_equal("ohne_speicher")
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
	assert_str(e.hinweisband()).is_equal(HINWEIS)
	assert_array(zustaende).is_equal([&"ohne_speicher"])
	assert_bool(e.kern_ist_live()).is_false()


func test_ohne_speicher_sperrt_gruendungsblatt_api() -> void:
	var e: Einstieg = _l10()
	e.sheet_schliessen()
	# Das Blatt steht nach dem Sheet; der Einstieg wechselt erst nach seinem Abgleiten (identitaet/010).
	e.gruendung_blatt_abgeglitten()
	e.kern_ist_live()
	var gemeldet: Array[int] = []
	e.bildschirm_gewechselt.connect(func(b: Verteilung.Bildschirm) -> void: gemeldet.append(b))
	assert_bool(e.darf_gruendungsblatt_oeffnen()).is_false()
	assert_bool(e.gruendungsblatt_oeffnen()).is_false()
	assert_array(gemeldet).is_empty()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)


func test_neues_einstieg_objekt_setzt_den_zustand_zurueck() -> void:
	var e: Einstieg = _l10()
	e.sheet_schliessen()
	# Das Blatt steht nach dem Sheet; der Einstieg wechselt erst nach seinem Abgleiten (identitaet/010).
	e.gruendung_blatt_abgeglitten()
	e.kern_ist_live()
	var neu: Einstieg = Einstieg.new()
	assert_str(String(neu.zustand())).is_equal("laden")
	assert_bool(neu.hinweisband().is_empty()).is_true()


func test_l2_gruendung_kern_live_bleibt_ohne_hinweisband() -> void:
	var e: Einstieg = Einstieg.new()
	e.ist_app = true
	e.auf_ladeergebnis(&"L2")
	assert_bool(e.darf_gruendungsblatt_oeffnen()).is_true()
	e.kern_ist_live()
	assert_bool(e.hinweisband().is_empty()).is_true()
	assert_str(String(e.zustand())).is_not_equal("ohne_speicher")


func test_gruendungsblatt_oeffnen_bei_offenem_sheet_liefert_false_und_das_sheet_bleibt_offen() -> void:
	var e: Einstieg = _l10()
	var gemeldet: Array[int] = []
	e.bildschirm_gewechselt.connect(func(b: Verteilung.Bildschirm) -> void: gemeldet.append(b))
	assert_bool(e.darf_gruendungsblatt_oeffnen()).is_false()
	assert_bool(e.gruendungsblatt_oeffnen()).is_false()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH)
	assert_array(gemeldet).is_empty()
	assert_bool(e.sheet_schliessen()).is_true()


func test_sheet_schliessen_nach_kern_live_wechselt_nicht_zurueck_zum_blatt() -> void:
	var e: Einstieg = _l10()
	e.sheet_schliessen()
	# Das Blatt steht nach dem Sheet; der Einstieg wechselt erst nach seinem Abgleiten (identitaet/010).
	e.gruendung_blatt_abgeglitten()
	e.kern_ist_live()
	assert_bool(e.sheet_schliessen()).is_false()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)


func test_texte_pruefen_fehlende_oder_leere_felder() -> void:
	assert_object(EinstiegTexte.aus_text("")).is_null()
	assert_object(EinstiegTexte.aus_text("{}")).is_null()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EinstiegTexte.DATEI))
	d["hinweisband_ohne_speicher"] = ""
	assert_object(EinstiegTexte.aus_text(JSON.stringify(d))).is_null()
	d["hinweisband_ohne_speicher"] = 3
	assert_object(EinstiegTexte.aus_text(JSON.stringify(d))).is_null()
	d["hinweisband_ohne_speicher"] = "x"
	assert_str(EinstiegTexte.aus_text(JSON.stringify(d)).hinweisband_ohne_speicher).is_equal("x")


func test_datei_traegt_den_hinweisband_text() -> void:
	var t: EinstiegTexte = EinstiegTexte.laden()
	assert_object(t).is_not_null()
	assert_str(t.hinweisband_ohne_speicher).is_equal("Speichern nicht möglich")
