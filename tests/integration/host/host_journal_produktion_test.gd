## Fehlerbehebung (Befund der EO-Session, 2026-12-22): Der Produktionshost baute nach Gründung und Laden weder den
## [PlatzSchreiber] noch das [Journal] des Spielstands (ADR-0002 §9 Schritt 6, §16; offen laut host/story-010). Folge:
## `SpeicherBruecke.journal_anhaengen` lieferte -1 und der Kern lehnte jedes Spielerkommando mit `nicht_gesichert` ab.
## Der Test fährt die Hauptszene mit Fake-Adapter in der App (`ist_app`, Datenbank vorhanden), gründet über
## `Host.gruendung_bestaetigen` und sendet ein Spielerkommando über den Kommandoweg des Kerns; danach startet ein zweiter
## Host auf demselben Speicher, lädt (L1) und nimmt wieder ein Kommando an.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const LOG_MAX: int = 1_000_000
## Fake-Verzug je Speichertransaktion und höchste Schrittzahl (wie `einstieg_gruendung_uebernahme_test.gd`).
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 40

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return 1_700_000_000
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


func _vorruecken_bis(host: Host, ziel: StringName) -> void:
	for _i: int in MAX_SCHRITTE:
		if host.start_ergebnis().kern.zustand() == ziel:
			return
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame


func _gruenden(host: Host) -> void:
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _vorruecken_bis(host, KernZustand.LIVE)


func _grundsatz(wahl: String) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Engpass.ART_GRUNDSATZ_SETZEN
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[Engpass.NUTZ_FACH] = "am_kai"
	k.nutzdaten[Engpass.NUTZ_WAHL] = wahl
	return k


func _arten_ab(e: Host.Ergebnis, ab: int) -> Array[StringName]:
	var arten: Array[StringName] = []
	for le: LogEintrag in e.kern.lesesicht_register().log_lesen(ab, LOG_MAX):
		arten.append(le.art)
	return arten


# Sendet das Kommando und rückt die Fake-Zeit vor, bis der Dienst es endgültig entschieden hat und es im Log steht.
# Liefert das endgültige Ergebnis: die vorläufige Antwort, wenn sie nicht offen war, sonst die aus
# [signal KommandoDienst.kommando_entschieden].
func _senden_bis_entschieden(e: Host.Ergebnis, k: Kommando) -> PruefErgebnis:
	var vorher: int = e.kern.lesesicht_register().log_lesen(0, LOG_MAX).size()
	var entschieden: Array[PruefErgebnis] = []
	var dienst: KommandoDienst = e.kern.kommando_dienst()
	dienst.kommando_entschieden.connect(func(ergebnis: PruefErgebnis) -> void: entschieden.append(ergebnis))
	var antwort: PruefErgebnis = dienst.kommando_senden(k)
	if not antwort.offen:
		return antwort
	for _i: int in MAX_SCHRITTE:
		if not entschieden.is_empty() and _arten_ab(e, vorher).has(Engpass.ART_GRUNDSATZ_SETZEN):
			break
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame
	return entschieden[0] if not entschieden.is_empty() else antwort


func test_nach_gesicherter_gruendung_nimmt_der_kern_ein_spielerkommando_an() -> void:
	# Arrange
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	await _gruenden(host)
	assert_str(String(e.kern.zustand())).is_equal("live")
	assert_bool(e.kern.gruendung_ablauf().ohne_sicherung()).is_false()
	var vorher: int = e.kern.lesesicht_register().log_lesen(0, LOG_MAX).size()

	# Act
	var antwort: PruefErgebnis = await _senden_bis_entschieden(e, _grundsatz("dichter_takt"))

	# Assert
	assert_str(String(antwort.grund)).is_not_equal("nicht_gesichert")
	assert_bool(antwort.angenommen).is_true()
	assert_array(_arten_ab(e, vorher)).contains([Engpass.ART_GRUNDSATZ_SETZEN])


func test_nach_dem_laden_nimmt_der_kern_ein_spielerkommando_an() -> void:
	# Arrange: erste Sitzung gründet und schließt
	var erster: Host = _hauptszene()
	await _gruenden(erster)
	assert_str(String(erster.start_ergebnis().kern.zustand())).is_equal("live")
	remove_child(erster)
	erster.free()
	await get_tree().process_frame

	# Act: zweite Sitzung lädt denselben Speicher
	var zweiter: Host = _hauptszene()
	var e: Host.Ergebnis = zweiter.start_ergebnis()
	await _vorruecken_bis(zweiter, KernZustand.LIVE)
	assert_str(String(e.kern.zustand())).is_equal("live")
	var vorher: int = e.kern.lesesicht_register().log_lesen(0, LOG_MAX).size()
	var antwort: PruefErgebnis = await _senden_bis_entschieden(e, _grundsatz("dichter_takt"))

	# Assert
	assert_str(String(antwort.grund)).is_not_equal("nicht_gesichert")
	assert_bool(antwort.angenommen).is_true()
	assert_array(_arten_ab(e, vorher)).contains([Engpass.ART_GRUNDSATZ_SETZEN])


func test_erste_sicherung_nach_dem_laden_traegt_die_hoehere_nummer_und_gewinnt_beim_naechsten_laden() -> void:
	# Arrange: gründen, dann eine zweite Sitzung laden lassen
	var erster: Host = _hauptszene()
	await _gruenden(erster)
	remove_child(erster)
	erster.free()
	await get_tree().process_frame
	var zweiter: Host = _hauptszene()
	var e: Host.Ergebnis = zweiter.start_ergebnis()
	await _vorruecken_bis(zweiter, KernZustand.LIVE)
	var geladen: LadePipeline.GelesenerPlatz = e.lader.pipeline_ergebnis().platz
	assert_object(geladen).is_not_null()

	# Act: die zweite Sitzung sichert einen Platz (Tab verborgen), dann lädt eine dritte
	var schreibvorgaenge: int = _adapter.schreibvorgaenge()
	e.kern.sichtbarkeit_setzen(false)
	for _i: int in MAX_SCHRITTE:
		if _adapter.schreibvorgaenge() > schreibvorgaenge and not e.spielstand.platz_schreiber().schreibt():
			break
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame
	remove_child(zweiter)
	zweiter.free()
	await get_tree().process_frame
	var dritter: Host = _hauptszene()
	await _vorruecken_bis(dritter, KernZustand.LIVE)
	var neu: LadePipeline.GelesenerPlatz = dritter.start_ergebnis().lader.pipeline_ergebnis().platz

	# Assert: der andere Platz trägt die nächste Nummer und wird gewählt
	assert_int(_adapter.schreibvorgaenge()).is_greater(schreibvorgaenge)
	assert_str(String(neu.name)).is_not_equal(String(geladen.name))
	assert_int(neu.sicherungsnummer).is_equal(geladen.sicherungsnummer + 1)
