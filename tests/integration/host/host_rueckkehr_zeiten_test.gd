## Befund 5 des Tipplaufs vom 2026-12-22 im echten Host (GDD `zeitraffer-rueckkehr-logbuch.md` Regeln 1, 2, 12 und 15):
## Die Abwesenheit im Rückkehr-Blatt zählt ab der Spielzeit des geladenen Stands, nicht ab der ersten Kern-Scheibe
## danach, und ein Neuladen im selben Besuch zeigt das Blatt nicht noch einmal.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
## 05:50 Weltzeit: In die Abwesenheit fällt der Stichtag 06:00, das Blatt hat also eine Zeile.
const UHR_START_S: int = 1_699_941_000
const VERZUG_MS: int = 10
const MAX_SCHRITTE: int = 400
## Abbruch beim Warten auf das Blatt in ms Echtzeit. Der Zeitraffer spielt rund 6 s nach der Wanduhr; wie viele Bilder
## das sind, hängt davon ab, wie schnell sie zeichnen.
const BLATT_MAX_MS: int = 30_000
## Abwesenheit ohne Lauf (unter `lauf_min_s`), aber über `besuch_pause_s`.
const ABWESEND_S: int = 1200
const ABWESEND_LANG_S: int = 48 * 3600
const VIEWPORT: Vector2i = Vector2i(390, 844)
## Der Spieler lässt das Blatt länger als `besuch_pause_s` offen, ohne ein Kommando; die Uhr geht in Schritten unter
## `live_rueckstand_max_s`.
const OFFEN_S: int = 400
const UHR_SCHRITT_S: int = 4
const NEULADEN_NACH_S: int = 10
const _Z := ZeitrafferZustand.Zustand

var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
## `Date.getTimezoneOffset()` des nachgestellten Geräts in Minuten (westlich positiv).
var _js_versatz_min: int = 0
var _max_fps_vorher: int = 0
var _groesse_vorher: Vector2i = Vector2i.ZERO


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_groesse_vorher = get_tree().root.size
	get_tree().root.size = VIEWPORT
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0
	_js_versatz_min = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher
	get_tree().root.size = _groesse_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.versatz_quelle = func() -> int: return _js_versatz_min
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.tag_quelle = func(name: StringName) -> bool: return name == Host.TAG_WEB
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


func _bild() -> void:
	_adapter.vorruecken(VERZUG_MS)
	await get_tree().process_frame


func _maschine(host: Host) -> ZeitrafferZustand:
	return host.start_ergebnis().zeitraffer_anschluss.zustand()


func _bis_live(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		await _bild()
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")


func _schliessen(host: Host) -> void:
	remove_child(host)
	host.free()
	await get_tree().process_frame


# Gründet, sichert beim Verstecken und schließt. Liefert die Spielzeit des Platzes.
func _gruenden_und_schliessen() -> int:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await _bis_live(host)
	# Zwei Bilder in Live: Der letzte Snapshot der Darstellung liegt sonst noch im Vorlauf der Gründung. Die Besuchsgrenzen
	# genau am Ende des Vorlaufs setzt einstieg/028.
	await _bild()
	await _bild()
	host.start_ergebnis().kern.sichtbarkeit_setzen(false)
	for _i: int in 60:
		await _bild()
	var stand_s: int = host.start_ergebnis().kern.spielzeit_s()
	await _schliessen(host)
	return stand_s


# Lädt und wartet, bis das Rückkehr-Blatt offen ist.
func _bis_blatt() -> Host:
	var host: Host = _hauptszene()
	var ende_ms: int = Time.get_ticks_msec() + BLATT_MAX_MS
	while Time.get_ticks_msec() < ende_ms:
		await _bild()
		if _maschine(host).zustand() == _Z.RUECKKEHR:
			break
	assert_int(_maschine(host).zustand()).is_equal(_Z.RUECKKEHR)
	return host


func test_host_abwesenheit_zaehlt_ab_der_spielzeit_des_geladenen_stands() -> void:
	# Arrange
	var stand_s: int = await _gruenden_und_schliessen()
	_uhr_s += ABWESEND_S
	# Act
	var host: Host = await _bis_blatt()
	# Assert
	assert_int(_maschine(host).geladen_s).is_equal(stand_s)
	assert_int(_maschine(host).abw_s).is_equal(ABWESEND_S)
	var zeile: Label = host.start_ergebnis().zeitraffer_anschluss.halbblatt.get_node("Unterzeile")
	assert_str(zeile.text).starts_with("20 min")


# Zeitraffer-Story 019: Der Host gibt den Versatz des Geräts an Blatt, Logbuch und Kontor; der Kern bleibt bei Weltzeit.
func test_host_zeigt_ortszeit_und_rechnet_in_weltzeit() -> void:
	# Arrange
	await _gruenden_und_schliessen()
	_uhr_s += ABWESEND_S
	_js_versatz_min = -60
	# Act
	var host: Host = await _bis_blatt()
	# Assert: Stichtag um 06:00 Weltzeit, gezeigt als 07:00.
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	assert_str((a.halbblatt.find_child("Kopf", true, false) as Label).text).starts_with("Seit Di 06:5")
	assert_str((a.halbblatt.find_child("Eintrag0", true, false).get_node("Zeit") as Label).text).is_equal("Di 07:00")
	assert_int(host.start_ergebnis().kern.spielzeit_s()).is_equal(_uhr_s)
	var ls: WirtschaftLesesicht = host.start_ergebnis().kern.lesesicht_port().snapshot().sicht(&"wirtschaft")
	assert_int(posmod(ls.naechster_stichtag_s, 86400)).is_equal(18 * 3600)
	var werte: Abrechnungsbogen.Werte = host.start_ergebnis().oberflaeche.oberflaeche.get(&"_bogen_werte")
	assert_str(Kontor.inhalt(ls, 0, werte).stichtag).contains("19:00")
	# Das Menü Spielstand nutzt dieselbe Ortszeit.
	assert_object(host.start_ergebnis().oberflaeche.oberflaeche.ortszeit).is_same(host.start_ergebnis().ortszeit)
	assert_object(a.ortszeit).is_same(host.start_ergebnis().ortszeit)


# GDD Entscheidungs-Oberfläche, `kf_oben`: Der Host gibt den Rand der Karte weiter; ohne ihn lägen alle Sheets zu hoch.
func test_host_gibt_der_oberflaeche_den_rand_der_karte() -> void:
	# Arrange
	var werte: KarteWerte = KarteWerte.aus_text(FileAccess.get_file_as_string("res://assets/data/darstellung/karte.json"))
	await _gruenden_und_schliessen()
	_uhr_s += ABWESEND_S
	# Act
	var host: Host = await _bis_blatt()
	# Assert
	var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche
	assert_float(o.get(&"_kartenrand")).is_equal(werte.rand_oben)
	assert_float(o.get(&"_kartenrand_band")).is_equal(werte.rand_oben_band)


func test_host_liest_den_versatz_bei_jedem_oeffnen_neu() -> void:
	# Arrange
	await _gruenden_und_schliessen()
	_uhr_s += ABWESEND_S
	var host: Host = await _bis_blatt()
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	assert_str((a.halbblatt.find_child("Eintrag0", true, false).get_node("Zeit") as Label).text).is_equal("Di 06:00")
	# Act: Umstellung, während das Spiel verborgen ist.
	host.start_ergebnis().kern.sichtbarkeit_setzen(false)
	await _bild()
	_js_versatz_min = -120
	_uhr_s += ABWESEND_S
	host.start_ergebnis().kern.sichtbarkeit_setzen(true)
	for _i: int in MAX_SCHRITTE:
		await _bild()
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
	await _bild()
	# Assert
	assert_int(a.ortszeit.versatz_s).is_equal(7200)
	# Die erste Zeile stammt von der Gründungssekunde: 05:50 Weltzeit minus Vorlauf von 9750 s (investitionen/018).
	assert_str((a.logbuch.find_child("Zeile0", true, false).find_child("Zeit", true, false) as Label).text).is_equal("05:07")


func test_host_neuladen_im_selben_besuch_zeigt_das_blatt_nicht_erneut() -> void:
	# Arrange: Das Blatt steht offen und wird nicht bestätigt.
	await _gruenden_und_schliessen()
	_uhr_s += ABWESEND_S
	var erster: Host = await _bis_blatt()
	for _i: int in OFFEN_S / UHR_SCHRITT_S:
		_uhr_s += UHR_SCHRITT_S
		await _bild()
	await _schliessen(erster)
	_uhr_s += NEULADEN_NACH_S
	# Act
	var zweiter: Host = _hauptszene()
	await _bis_live(zweiter)
	for _i: int in 60:
		await _bild()
	# Assert
	assert_int(zweiter.start_ergebnis().kern.kern_status().oeffnen_seit).is_equal(-1)
	assert_int(_maschine(zweiter).zustand()).is_equal(_Z.RUHE)


# Kontor, Investieren, „Kai kaufen“, Hafen, „Weiter“, „Kaufen“; wartet, bis der Kauf im Log steht.
func _kai_kaufen(host: Host) -> void:
	var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche
	o._kontor_oeffnen()
	o._kontor_eintrag(Kontor.EINTRAG_INVESTIEREN)
	var k: EoInvestierenBlattKnoten = o.inhalt_knoten() as EoInvestierenBlattKnoten
	k.knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN).pressed.emit()
	var hafen: int = (o.investieren_blatt().eintraege()["waehlbar"] as PackedInt64Array)[0]
	o._auf_treffer(Karte.TREFFER_HAFEN, PackedInt64Array([hafen]), Vector2.ZERO)
	k.knopf(EoInvestierenBlattKnoten.T_WEITER).pressed.emit()
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	for _i: int in 60:
		await _bild()
	assert_array(_nachweis(host).fenster_beginne()).has_size(1)


func _nachweis(host: Host) -> Nachweis:
	return host.start_ergebnis().kern.get(&"_nachweis") as Nachweis


func _verstecken_und_schliessen(host: Host) -> void:
	host.start_ergebnis().kern.sichtbarkeit_setzen(false)
	for _i: int in 60:
		await _bild()
	await _schliessen(host)


func _hat_nachweis(blatt: Control) -> bool:
	return blatt.find_child("NachweisKopf", true, false) != null


# Regel 12: Der Block NACHWEIS zeigt nur Fenster, die seit dem letzten Besuch fertig wurden oder noch rechnen. Nach
# „Weiter“ steht das alte Fenster nur noch im Logbuch unter „Alle“.
func test_host_zweite_rueckkehr_zeigt_das_fenster_der_ersten_nicht_erneut() -> void:
	# Arrange: Eingriff, zwei Tage weg, erste Rückkehr mit dem Fenster.
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await _bis_live(host)
	await _kai_kaufen(host)
	_uhr_s += 1
	await _bild()
	await _verstecken_und_schliessen(host)
	_uhr_s += ABWESEND_LANG_S
	var erster: Host = await _bis_blatt()
	var t_z: int = _nachweis(erster).fenster_beginne()[0]
	for _i: int in MAX_SCHRITTE:
		if _nachweis(erster).fenster_freigegeben(t_z):
			break
		await _bild()
	assert_bool(_nachweis(erster).fenster_freigegeben(t_z)).is_true()
	assert_bool(_hat_nachweis(erster.start_ergebnis().zeitraffer_anschluss.halbblatt)).is_true()
	erster.start_ergebnis().zeitraffer_anschluss.halbblatt.schliessen_verlangt.emit()
	for _i: int in 60:
		await _bild()
	await _verstecken_und_schliessen(erster)
	# Act: 20 min später, über den Stichtag 06:00 hinweg; das Blatt hat also eine Zeile.
	_uhr_s += ABWESEND_S
	var zweiter: Host = await _bis_blatt()
	await _bild()
	# Assert
	var anschluss: HostZeitraffer = zweiter.start_ergebnis().zeitraffer_anschluss
	assert_bool(_hat_nachweis(anschluss.halbblatt)).is_false()
	assert_array(_nachweis(zweiter).fenster_beginne()).is_equal([t_z])
	anschluss.logbuch.oeffnen(LogbuchBlatt.Filter.NEU)
	assert_object(anschluss.logbuch.find_child("FensterKopf0", true, false)).is_null()
	anschluss.logbuch.oeffnen(LogbuchBlatt.Filter.ALLE)
	assert_object(anschluss.logbuch.find_child("FensterKopf0", true, false)).is_not_null()


# Gründet, kauft einen Kai, bleibt zwei Tage weg und wartet in der Rückkehr, bis der Vergleich des Fensters fertig ist.
func _rueckkehr_mit_fertigem_vergleich() -> Host:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await _bis_live(host)
	await _kai_kaufen(host)
	_uhr_s += 1
	await _bild()
	await _verstecken_und_schliessen(host)
	_uhr_s += ABWESEND_LANG_S
	var rueckkehr: Host = await _bis_blatt()
	await _bis_vergleich_fertig(rueckkehr)
	return rueckkehr


func _bis_vergleich_fertig(host: Host) -> void:
	var t_z: int = _nachweis(host).fenster_beginne()[0]
	for _i: int in MAX_SCHRITTE:
		if _nachweis(host).fenster_freigegeben(t_z):
			break
		await _bild()
	assert_bool(_nachweis(host).fenster_freigegeben(t_z)).is_true()


# Nachweis AC-53, ADR-0015 Lücke 4: Stirbt der Tab, bevor ein Platz das fertige Fenster enthält, rechnet das nächste Laden
# den Vergleich aus dem Zwischenstand neu und kommt auf dasselbe Ergebnis.
func test_host_fertiger_vergleich_uebersteht_einen_absturz_vor_dem_naechsten_platz() -> void:
	# Arrange
	var erster: Host = await _rueckkehr_mit_fertigem_vergleich()
	var vorher: NachweisEintrag = _nachweis(erster).eintraege()[0]
	assert_str(String(vorher.grund)).is_empty()
	# Act: Schließen ohne Verstecken, das Loslassen des Speichers beantwortet nichts mehr.
	for _i: int in 5:
		await _bild()
	await _schliessen(erster)
	_uhr_s += NEULADEN_NACH_S
	var zweiter: Host = _hauptszene()
	await _bis_live(zweiter)
	await _bis_vergleich_fertig(zweiter)
	# Assert
	var nachher: NachweisEintrag = _nachweis(zweiter).eintraege()[0]
	assert_str(String(nachher.grund)).is_empty()
	assert_int(nachher.ergebnis).is_equal(vorher.ergebnis)
	assert_int(nachher.se).is_equal(vorher.se)


# Spielstand Regeln 15 und 17, ADR-0015 Lücke 4 Regel 7: Der Export trägt keine Zwischenstände. Ein Vergleich, der im
# exportierten Platz fertig war, bleibt nach dem Import in eine leere App fertig.
func test_host_fertiger_vergleich_uebersteht_export_und_import() -> void:
	# Arrange
	var quelle: Host = await _rueckkehr_mit_fertigem_vergleich()
	var vorher: NachweisEintrag = _nachweis(quelle).eintraege()[0]
	quelle.start_ergebnis().kern.sichtbarkeit_setzen(false)
	for _i: int in 60:
		await _bild()
	var block: PackedByteArray = quelle.start_ergebnis().merker.lokaler_stand().exportieren()
	await _schliessen(quelle)
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	var leer: Host = _hauptszene()
	for _i: int in 10:
		await _bild()
	# Act
	var weg: HostImport = leer.start_ergebnis().import
	assert_int(weg.ersetzen(weg.pruefen(block))).is_greater_equal(0)
	for _i: int in 60:
		await _bild()
	await _schliessen(leer)
	_uhr_s += NEULADEN_NACH_S
	var ziel: Host = _hauptszene()
	await _bis_live(ziel)
	# Assert
	var nachher: NachweisEintrag = _nachweis(ziel).eintraege()[0]
	assert_bool(nachher.fertig).is_true()
	assert_str(String(nachher.grund)).is_empty()
	assert_int(nachher.ergebnis).is_equal(vorher.ergebnis)
