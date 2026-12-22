## Spielstand Regel 7 über den echten Host (Story spielstand/053): In Live schreibt das Spiel bei sichtbarem Tab alle
## `platz_takt_s` oder ab `journal_platz_max` ungesicherten Spielerkommandos einen Platz. Der Fake-Speicher antwortet erst
## nach `VERZUG_MS`; Takt und Zahl kommen aus der Datendatei.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
const UHR_SCHRITT_US: int = 1000
const MAX_SCHRITTE: int = 60
const LOG_MAX: int = 1_000_000
const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const SEED_BYTES: PackedByteArray = [1, 2, 3, 4]
const VIEWPORT: Vector2i = Vector2i(390, 844)

var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _groesse_vorher: Vector2i = Vector2i.ZERO
var _einstieg: EinstiegFortschritt = null
var _hafen: int = -1
var _preis: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_groesse_vorher = get_tree().root.size
	get_tree().root.size = VIEWPORT
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0
	_hafen = -1


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher
	get_tree().root.size = _groesse_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		# Fester Welt-Seed: Zwei Gründungen ergeben dieselbe Welt.
		e.zufall_quelle = func() -> PackedByteArray: return SEED_BYTES
		e.scheiben_zeit = func() -> int:
			_uhr_us += UHR_SCHRITT_US
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		# Fester Stand: Fristen und Lücken-Erkennung hängen nicht an der Last des Rechners.
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		_einstieg = e.einstieg_quelle as EinstiegFortschritt
		_einstieg.teil1_setzen(true)
	add_child(host)
	return auto_free(host)


func _bild() -> void:
	_adapter.vorruecken(VERZUG_MS)
	await get_tree().process_frame


func _bis_live(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
		await _bild()
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")


# Gründet und lässt beide Plätze bestätigen; danach ruht der Speicher.
func _gegruendet() -> Host:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _bis_live(host)
	for _i: int in 4:
		await _bild()
	return host


func _schliessen(host: Host) -> void:
	remove_child(host)
	host.free()
	await get_tree().process_frame


func _neu_laden() -> Host:
	var host: Host = _hauptszene()
	await _bis_live(host)
	assert_str(String(host.start_ergebnis().kern.lade_grund())).is_empty()
	return host


func _kais(host: Host) -> int:
	var sicht: EngpassRegisterLesesicht = host.start_ergebnis().kern.lesesicht_register().sicht(&"engpass")
	return sicht.paar_sicht(SPIELER, _hafen).kais


func _kasse(host: Host) -> int:
	for modul: Fachsystem in host.start_ergebnis().kern.module_in_ordnung():
		if modul is Wirtschaft:
			return (modul as Wirtschaft).lesesicht_aufbauen(SPIELER).kasse
	return -1


func _log(host: Host) -> Array:
	return host.start_ergebnis().kern.lesesicht_register().log_lesen(0, LOG_MAX)


func _spieler_kaeufe(host: Host) -> int:
	var zahl: int = 0
	for le: LogEintrag in _log(host):
		if le.art == Investitionen.ART_KAI_KAUFEN and le.besitzer == SPIELER:
			zahl += 1
	return zahl


func _kauf_kommando(host: Host) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = SPIELER
	k.art = Investitionen.ART_KAI_KAUFEN
	k.nutzdaten = Investitionen.kai_nutzdaten(_hafen, _kais(host) + 1, _preis)
	return k


# Hafen und Preis aus dem Investieren-Blatt, einmal je Test.
func _hafen_waehlen(host: Host) -> void:
	var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche
	o._kontor_oeffnen()
	o._kontor_eintrag(Kontor.EINTRAG_INVESTIEREN)
	(o.inhalt_knoten() as EoInvestierenBlattKnoten).knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN).pressed.emit()
	_hafen = (o.investieren_blatt().eintraege()["waehlbar"] as PackedInt64Array)[0]
	_preis = (host.start_ergebnis().befund as LadeBefund).investitionen_regeldaten.kai_preis()


# Kauft einen Kai über den Kommandodienst und wartet, bis der Kauf bestätigt im Log steht. Die Uhr steht dabei: Der Kauf
# wirkt erst mit der nächsten Sekunde.
func _kai_kaufen(host: Host) -> void:
	var vorher: int = _spieler_kaeufe(host)
	var antwort: PruefErgebnis = host.start_ergebnis().kern.kommando_dienst().kommando_senden(_kauf_kommando(host))
	assert_bool(antwort.angenommen or antwort.offen).override_failure_message(String(antwort.grund)).is_true()
	for _i: int in MAX_SCHRITTE:
		if _spieler_kaeufe(host) > vorher:
			break
		await _bild()
	assert_int(_spieler_kaeufe(host)).is_equal(vorher + 1)


# Sendet einen Grundsatzwechsel und wartet auf die Bestätigung des Journals; [param i] wechselt zwischen zwei Wahlen.
func _grundsatz(host: Host, i: int) -> void:
	var k: Kommando = Kommando.new()
	k.besitzer = SPIELER
	k.art = EngpassApi.ART_GRUNDSATZ_SETZEN
	k.nutzdaten = {Engpass.NUTZ_FACH: &"bei_stau", Engpass.NUTZ_WAHL: EngpassZustand.BEI_STAU_WAHLEN[(i + 1) % 2]}
	var vorher: int = host.start_ergebnis().spielstand.journal().eintraege_zahl()
	var antwort: PruefErgebnis = host.start_ergebnis().kern.kommando_dienst().kommando_senden(k)
	assert_bool(antwort.angenommen or antwort.offen).override_failure_message(String(antwort.grund)).is_true()
	_uhr_s += 1
	for _i: int in MAX_SCHRITTE:
		await _bild()
		if host.start_ergebnis().spielstand.journal().eintraege_zahl() > vorher:
			return


func _werte() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(Host.PFAD_SPIELSTAND_WERTE)) as Dictionary


func _takt_s() -> int:
	return int(_werte()["platz_takt_s"])


# Der jüngste gültige Platz im Speicher.
func _platz() -> LadePipeline.GelesenerPlatz:
	var bester: LadePipeline.GelesenerPlatz = null
	for name: StringName in [&"A", &"B"]:
		var p: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(name,
				_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, AdapterFormat.text_schluessel(String(name))))
		if p != null and (bester == null or p.sicherungsnummer > bester.sicherungsnummer):
			bester = p
	return bester


# Lässt [param sekunden] in Live vergehen, eine Sekunde je Bild.
func _live(sekunden: int) -> void:
	for _i: int in sekunden:
		_uhr_s += 1
		await _bild()


# Wartet ohne Uhrschritt, bis eine laufende Platztransaktion beantwortet ist.
func _ruhe(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		await _bild()
		if not host.start_ergebnis().spielstand.platz_schreiber().schreibt():
			return


# Regel 7: vor Ablauf des Takts kein Platz, mit ihm genau einer, danach wieder nach einem Takt.
func test_live_schreibt_je_takt_einen_platz() -> void:
	var host: Host = await _gegruendet()
	var nummer: int = _platz().sicherungsnummer
	await _live(_takt_s() - 1)
	await _ruhe(host)
	assert_int(_platz().sicherungsnummer).is_equal(nummer)
	await _live(2)
	await _ruhe(host)
	assert_int(_platz().sicherungsnummer).is_equal(nummer + 1)
	assert_int(_platz().spielzeit).is_greater_equal(UHR_START_S + _takt_s())
	await _live(_takt_s() - 5)
	await _ruhe(host)
	assert_int(_platz().sicherungsnummer).is_equal(nummer + 1)
	await _live(8)
	await _ruhe(host)
	assert_int(_platz().sicherungsnummer).is_equal(nummer + 2)


# Regel 7: `journal_platz_max` Kommandos ohne bestätigten Platz lösen vor dem Takt aus.
func test_volles_journal_loest_vor_dem_takt_aus() -> void:
	var host: Host = await _gegruendet()
	_hafen_waehlen(host)
	var nummer: int = _platz().sicherungsnummer
	var grenze: int = int(_werte()["journal_platz_max"])
	for i: int in grenze:
		assert_int(_platz().sicherungsnummer).override_failure_message("Platz schon nach %d Kommandos" % i).is_equal(nummer)
		await _grundsatz(host, i)
	await _live(1)
	await _ruhe(host)
	assert_int(_uhr_s - UHR_START_S).is_less(_takt_s())
	assert_int(_platz().sicherungsnummer).is_equal(nummer + 1)
	# Gezählt wird ab dem bestätigten Platz neu.
	await _live(3)
	await _ruhe(host)
	assert_int(_platz().sicherungsnummer).is_equal(nummer + 1)


# Absturz ohne Verstecken: Der Platz ist höchstens einen Takt alt, der Kauf wirkt genau einmal.
func test_absturz_kostet_hoechstens_einen_takt_und_keinen_kauf() -> void:
	var host: Host = await _gegruendet()
	_hafen_waehlen(host)
	var kais: int = _kais(host)
	await _live(5)
	await _kai_kaufen(host)
	await _live(2 * _takt_s() + 10)
	await _ruhe(host)
	assert_int(_uhr_s - _platz().spielzeit).is_less(_takt_s())
	await _kai_kaufen(host)
	await _live(2)
	var kasse: int = _kasse(host)
	await _schliessen(host)

	var zweiter: Host = await _neu_laden()
	assert_int(_kais(zweiter)).is_equal(kais + 2)
	assert_int(_kasse(zweiter)).is_equal(kasse)
	# Regel 14: Ohne Zwischenstand beginnt das Log des Platzes an dessen Log-Ende. Der erste Kauf steckt im Zustand, im Log
	# steht nur der zweite aus dem Journal.
	assert_int(_spieler_kaeufe(zweiter)).is_equal(1)


# Eigenabschnitte (hier `einstieg`) stehen in keinem Journal: Nur ein Platz in Live rettet sie über einen Absturz.
func test_absturz_nach_dem_takt_behaelt_den_eigenabschnitt() -> void:
	var host: Host = await _gegruendet()
	_einstieg.teil2_setzen(true)
	await _live(_takt_s() + 1)
	await _ruhe(host)
	await _schliessen(host)
	await _neu_laden()
	assert_bool(_einstieg.teil2_fertig()).is_true()


# Verstecken, während ein Platz aus Live noch schreibt: Der Speicher nimmt keinen zweiten an (Regel 8). Die Antwort auf den
# ersten zählt nicht als Sicherung des Versteckens; nach dem Zeigen folgt ein Platz mit dem neuen Stand.
func test_verstecken_bei_offenem_platz_wird_nach_dem_zeigen_nachgeholt() -> void:
	var host: Host = await _gegruendet()
	var kern: Kern = host.start_ergebnis().kern
	var schreiber: PlatzSchreiber = host.start_ergebnis().spielstand.platz_schreiber()
	var nummer: int = _platz().sicherungsnummer
	await _live(_takt_s() - 2)
	for _i: int in 10:
		_uhr_s += 1
		await get_tree().process_frame
		if schreiber.schreibt():
			break
	assert_bool(schreiber.schreibt()).is_true()
	_einstieg.teil2_setzen(true)

	kern.sichtbarkeit_setzen(false)
	_adapter.vorruecken(VERZUG_MS)
	assert_int(_platz().sicherungsnummer).is_equal(nummer + 1)
	assert_bool(kern.platz_nachzusichern()).is_true()
	kern.sichtbarkeit_setzen(true)
	await _live(3)
	await _ruhe(host)
	assert_int(_platz().sicherungsnummer).is_equal(nummer + 2)
	assert_bool(kern.platz_nachzusichern()).is_false()
	await _schliessen(host)
	await _neu_laden()
	assert_bool(_einstieg.teil2_fertig()).is_true()


# Regel 9: Enthalten beide Plätze den Kauf, entfällt sein Journal-Eintrag.
func test_zwei_plaetze_in_live_kuerzen_das_journal() -> void:
	var host: Host = await _gegruendet()
	_hafen_waehlen(host)
	await _live(5)
	await _kai_kaufen(host)
	var journal: Journal = host.start_ergebnis().spielstand.journal()
	assert_int(journal.eintraege_zahl()).is_equal(1)
	await _live(2 * _takt_s() + 10)
	await _ruhe(host)
	await _ruhe(host)
	assert_int(journal.eintraege_zahl()).is_equal(0)


# Regel 8 und 10: Scheitert das Schreiben, folgt je Ereignisrand höchstens ein Versuch; danach endet „nicht gesichert“.
func test_gescheitertes_schreiben_wird_je_sekunde_hoechstens_einmal_wiederholt() -> void:
	var host: Host = await _gegruendet()
	var nummer: int = _platz().sicherungsnummer
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR, 0)
	await _live(_takt_s())
	var vorher: int = _platz_versuche()
	for _i: int in 20:
		await get_tree().process_frame
	assert_int(_platz_versuche() - vorher).is_less_equal(1)
	await _live(3)
	assert_int(_platz_versuche() - vorher).is_between(1, 4)
	assert_bool(host.start_ergebnis().spielstand.platz_schreiber().nicht_gesichert()).is_true()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	await _live(3)
	await _ruhe(host)
	assert_int(_platz().sicherungsnummer).is_equal(nummer + 1)
	assert_bool(host.start_ergebnis().spielstand.platz_schreiber().nicht_gesichert()).is_false()


# AC-08: Springt die Uhr zurück, zählt der Takt ab der neuen Uhr.
func test_uhr_zurueck_zaehlt_den_takt_neu() -> void:
	var host: Host = await _gegruendet()
	var nummer: int = _platz().sicherungsnummer
	await _live(20)
	_uhr_s -= 1000
	await _live(_takt_s() - 5)
	await _ruhe(host)
	assert_int(_platz().sicherungsnummer).is_equal(nummer)
	await _live(8)
	await _ruhe(host)
	assert_int(_platz().sicherungsnummer).is_equal(nummer + 1)


# Schreibversuche auf den Store der Plätze, auch gescheiterte.
func _platz_versuche() -> int:
	var zahl: int = 0
	for e: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		if e.store == AdapterFormat.STORE_PLAETZE and e.art == FakeAdapter.ART_SCHREIBEN:
			zahl += 1
	return zahl


# Story spielstand/053 AC-7: Ohne einen der beiden Werte startet das Spiel nicht, statt still ohne Sicherung zu laufen.
func test_fehlender_wert_ist_ein_startfehler(name: StringName,
		_test_parameters := [[&"platz_takt_s"], [&"journal_platz_max"]]) -> void:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.fehler_senke = func(_art: StringName) -> void: pass
		assert_int(e.get(name) as int).is_greater(0)
		e.set(name, 0)
	add_child(host)
	auto_free(host)
	assert_str(String(host.start_ergebnis().fehler)).is_equal(String(Host.FEHLER_DATEI_FEHLT))
	assert_str(host.start_ergebnis().fehler_grund).contains(Host.PFAD_SPIELSTAND_WERTE)
