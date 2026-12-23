## Review 2026-12-22 (EO Story 011, 017): „Neue Linie“ bis `linie_kaufen` und „Linie auflösen“ bis `linie_aufloesen` am
## Produktionshost mit Speicher (FakeAdapter mit Datenbank) und echter Gründung, damit
## der Spieler erschlossene Häfen hat und der echte Kommando-Log geprüft wird.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const LOG_MAX: int = 1_000_000
## Fake-Verzug je Speichertransaktion und höchste Schrittzahl (wie `einstieg_gruendung_uebernahme_test.gd`).
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 12
const WAND_START_S: float = 1_700_000_000.0
## Sekunden, um die [method _spielzeit_laufen] die Wanduhr stellt.
const LAUF_S: float = 2.0

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
# Wanduhr in Sekunden; sie läuft nur in [method _spielzeit_laufen], damit der Kern angenommene Kommandos anwendet.
var _wand_s: float = WAND_START_S
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.new()
	# In der App ist der Speicher dauerhaft; im Tab sichert die Gründung nicht (wie einstieg_gruendung_uebernahme_test).
	_adapter.ist_app = true
	_uhr_us = 0
	_wand_s = WAND_START_S


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _wand_s
		# Ohne eigene Uhr zählt echte Zeit: Ein Bild über `sichtbar_luecke_ms` gälte als Verstecken und Zeigen des Tabs,
		# und der Kern bliebe bei stehender Wanduhr in Nachholen. Unter Last scheiterte der Test dadurch zeitweise.
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


# Gründung wie `host_gruendung_produktion_test.gd` und `einstieg_gruendung_uebernahme_test.gd`; der Fake-Speicher
# antwortet sofort, gewartet wird nur auf begrenzt viele Frames, nicht auf Zeit.
func _gruenden(host: Host) -> void:
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	for _i: int in MAX_SCHRITTE:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			return
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame


func _arten_ab(register: LesesichtRegister, ab: int) -> Array[StringName]:
	var arten: Array[StringName] = []
	for le: LogEintrag in register.log_lesen(ab, LOG_MAX):
		arten.append(le.art)
	return arten


# Wartet begrenzt viele Frames, bis nach [param ab] die Kommandoart [param art] im Log steht (deterministische Uhr).
func _im_log(register: LesesichtRegister, ab: int, art: StringName) -> LogEintrag:
	for _i: int in MAX_SCHRITTE:
		for le: LogEintrag in register.log_lesen(ab, LOG_MAX):
			if le.art == art:
				return le
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame
	return null


func _bis_eingabe_frei(o: Oberflaeche) -> void:
	for _i: int in MAX_SCHRITTE:
		if o.eingabe_frei():
			return
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame


# Lässt Spielzeit vergehen, bis angenommene Kommandos in den Lesesichten stehen. Der Host liest die Uhr in Live nicht neu
# (nur nach einer Journal-Bestätigung, beim Laden und beim Zeigen; Stand 2026-12-22); darum ruft der Test `zeit_pruefen` selbst.
func _spielzeit_laufen(kern: Kern) -> void:
	_wand_s += LAUF_S
	kern.zeit_pruefen()
	for _i: int in MAX_SCHRITTE:
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame


# „000“ mit dem Tausender-Trenner der Wertedatei davor.
func _tausend() -> String:
	var werte: Abrechnungsbogen.Werte = Abrechnungsbogen.Werte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_BOGEN))
	return werte.tausender_trenner + "000"


func _investieren(o: Oberflaeche) -> EoInvestierenBlattKnoten:
	o._kontor_oeffnen()
	o._kontor_eintrag(Kontor.EINTRAG_INVESTIEREN)
	return o.inhalt_knoten() as EoInvestierenBlattKnoten


# Hafenwahl, Takt 12 h und Streifen für die Folge [param haefen].
func _linie_bis_streifen(o: Oberflaeche, k: EoInvestierenBlattKnoten, haefen: Array) -> void:
	k.knopf(EoInvestierenBlattKnoten.T_NEUE_LINIE).pressed.emit()
	for h: int in haefen:
		o._auf_treffer(Karte.TREFFER_HAFEN, PackedInt64Array([h]), Vector2.ZERO)
	k.knopf(EoInvestierenBlattKnoten.T_WEITER_TAKT).pressed.emit()
	assert_str(k.stufen_knopf(1).accessibility_name).starts_with("12 h ")
	k.stufen_knopf(1).pressed.emit()
	k.knopf(EoInvestierenBlattKnoten.T_WEITER).pressed.emit()


func test_host_neue_linie_nach_region_kauft_und_loest_wieder_auf() -> void:
	# Arrange
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	await _gruenden(host)
	assert_str(String(e.kern.zustand())).is_equal("live")
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	var register: LesesichtRegister = e.kern.lesesicht_register()
	var start: PackedInt64Array = o.investieren_blatt().eintraege()["waehlbar"]
	var ab: int = register.log_lesen(0, LOG_MAX).size()

	# Act 1: Die Startlinie verbindet schon die zwei Starthäfen; der Kern lehnt sie ab, der Satz steht im Streifen.
	var k: EoInvestierenBlattKnoten = _investieren(o)
	_linie_bis_streifen(o, k, [start[0], start[1]])
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	await _bis_eingabe_frei(o)
	assert_str(o.investieren_blatt().streifen().grund()).is_equal("Diese Linie gibt es schon.")
	k.knopf(EoInvestierenBlattKnoten.T_ABBRECHEN).pressed.emit()
	k.knopf(EoInvestierenBlattKnoten.T_ABBRECHEN).pressed.emit()

	# Act 2: Region erschließen, dann eine Linie in einen neuen Hafen kaufen.
	k.knopf(EoInvestierenBlattKnoten.T_NAECHSTE_REGION).pressed.emit()
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	assert_object(await _im_log(register, ab, Investitionen.ART_REGION_ERSCHLIESSEN)).is_not_null()
	await _bis_eingabe_frei(o)
	await _spielzeit_laufen(e.kern)
	var neu: int = 0
	for h: int in o.investieren_blatt().eintraege()["waehlbar"]:
		if not start.has(h):
			neu = h
	assert_int(neu).is_greater(0)
	_linie_bis_streifen(o, k, [start[0], neu])
	# Beträge wie im Kontor: Anzeigeskala und Tausender-Trenner, keine Rohzahl (Tipptest im Web-Bau 2026-12-22).
	assert_str("\n".join(o.investieren_blatt().streifen().text_zeilen())).contains("Preis 20 000 · Kasse danach 20 000".replace(" 000", _tausend()))
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	var kauf: LogEintrag = await _im_log(register, ab, Investitionen.ART_LINIE_KAUFEN)

	# Assert: Linie mit Folge und Stufe, Kauf mit Eingriffs-ID
	assert_object(kauf).is_not_null()
	assert_int(kauf.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	await _bis_eingabe_frei(o)
	await _spielzeit_laufen(e.kern)
	_nachweis_pruefen(e.kern, kauf)
	var linie: int = 0
	for ls: LiniennetzLesesicht.LinienSicht in (register.sicht(&"liniennetz") as LiniennetzLesesicht).linien():
		if ls.besitzer == KommandoDienst.BESITZER_SPIELER and Array(ls.haefen).has(neu):
			linie = ls.quelle
			assert_int(ls.takt_h).is_equal(12)
	assert_int(linie).is_greater(0)
	assert_bool(o.investieren_blatt().nimmt_treffer()).is_false()

	# Act 3: dieselbe Linie über ihr Panel auflösen.
	o.schliessen()
	o._auf_treffer(Karte.TREFFER_EIGENE_LINIE, PackedInt64Array([linie]), Vector2.ZERO)
	(o.inhalt_knoten().get_node("Liste/Inhalt/Aufloesen") as Button).pressed.emit()
	(o.inhalt_knoten().get_node("Streifen/Ausfuehren") as Button).pressed.emit()
	var weg: LogEintrag = await _im_log(register, ab, Liniennetz.ART_LINIE_AUFLOESEN)
	assert_object(weg).is_not_null()
	assert_int(weg.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	await _bis_eingabe_frei(o)
	assert_bool(o.stapel().leer()).is_true()
	await _spielzeit_laufen(e.kern)
	_nachweis_pruefen(e.kern, weg)


func test_host_grundsaetze_blatt_liest_geltende_wahl_und_setzt_sie() -> void:
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	await _gruenden(host)
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	var register: LesesichtRegister = e.kern.lesesicht_register()
	var ab: int = register.log_lesen(0, LOG_MAX).size()
	o._kontor_oeffnen()
	o._kontor_eintrag(Kontor.EINTRAG_GRUNDSAETZE)
	var b: GrundsaetzeBlatt = o.grundsaetze_blatt()
	var gilt: Array[bool] = []
	for i: int in b.anzahl_wahlen():
		gilt.append(b.feld_gilt_jetzt(i))
	assert_int(gilt.count(true)).is_equal(1)
	var frei: int = gilt.find(false)
	(o.inhalt_knoten().get_node("Feld%d" % frei) as Button).pressed.emit()
	(o.inhalt_knoten().get_node("Setzen") as Button).pressed.emit()
	var gesetzt: LogEintrag = await _im_log(register, ab, EngpassApi.ART_GRUNDSATZ_SETZEN)
	assert_object(gesetzt).is_not_null()
	await _bis_eingabe_frei(o)
	await _spielzeit_laufen(e.kern)
	assert_bool(b.feld_gilt_jetzt(frei)).is_true()
	_nachweis_pruefen(e.kern, gesetzt)


# Der Nachweis des echten Kerns führt zum Log-Eintrag [param le] genau den Eintrag mit dessen Eingriffs-ID.
func _nachweis_pruefen(kern: Kern, le: LogEintrag) -> void:
	assert_int(le.eingriff_id).override_failure_message(String(le.art)).is_not_equal(Kennungen.KEIN_EINGRIFF)
	var nachweis: Nachweis = kern._nachweis as Nachweis
	assert_object(nachweis).is_not_null()
	var eintrag: NachweisEintrag = nachweis.eintrag_finden(le.eingriff_id)
	assert_object(eintrag).override_failure_message(String(le.art)).is_not_null()
	if eintrag != null:
		assert_str(String(eintrag.kommando_art)).is_equal(String(le.art))


# GDD Nachweis Regel 1: Takt, Schiffszahl und Kai über denselben Kommandoweg wie Brennpunkt-Sheet, Linien-Panel und Streifen.
func test_host_massnahmen_und_kai_ergeben_nachweis_eintraege() -> void:
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	await _gruenden(host)
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	var register: LesesichtRegister = e.kern.lesesicht_register()
	var linie: LiniennetzLesesicht.LinienSicht = null
	for ls: LiniennetzLesesicht.LinienSicht in (register.sicht(&"liniennetz") as LiniennetzLesesicht).linien():
		if ls.besitzer == KommandoDienst.BESITZER_SPIELER:
			linie = ls
	var kommandos: Array[Kommando] = [
		_spielerkommando(Liniennetz.ART_TAKT_SETZEN, {Liniennetz.NUTZ_LINIE: linie.quelle,
				Liniennetz.NUTZ_STUFE: 1 if linie.takt_h != 12 else 2}),
		_spielerkommando(SchiffeApi.ART_SCHIFFSZAHL_SETZEN, {SchiffeApi.NUTZ_LINIE: linie.quelle, SchiffeApi.NUTZ_SOLL: 0}),
		o.investieren_blatt()._quellen.kai_kommando.call(linie.haefen[0]),
	]
	for k: Kommando in kommandos:
		var ab: int = register.log_lesen(0, LOG_MAX).size()
		var weg: KommandoWeg = KommandoWeg.new(o._kommandos, o._weg_werte_holen(), o._sperre, o._grund_satz)
		var antwort: PruefErgebnis = weg.senden(k, 0)
		assert_bool(antwort.angenommen or antwort.offen).override_failure_message("%s: %s" % [k.art, antwort.grund]).is_true()
		var le: LogEintrag = await _im_log(register, ab, k.art)
		assert_object(le).is_not_null()
		await _bis_eingabe_frei(o)
		await _spielzeit_laufen(e.kern)
		if le != null:
			_nachweis_pruefen(e.kern, le)
		weg.loesen()


func _spielerkommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.art = art
	k.nutzdaten = nutzdaten
	return k


# EO Story 028: Die Ergebniskarten im Kerbe-Sheet nennen das Fenster; der Host reicht dafür `fenster_max_s` weiter.
func test_host_reicht_fenster_max_s_an_die_oberflaeche() -> void:
	var e: Host.Ergebnis = _hauptszene().start_ergebnis()
	assert_int(e.fenster_max_s).is_greater(0)
	assert_int(e.oberflaeche.fenster_max_s).is_equal(e.fenster_max_s)
