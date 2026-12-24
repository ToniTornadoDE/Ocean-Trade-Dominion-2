## Ein fahrendes Schiff rückt auf der Karte der echten Hauptszene weiter (Karte Regel 9, Formel `rumpf_ort`; Schiffe und Reisen
## AC-46 und AC-53): gegründet über den Produktweg, Lesesichten aus dem echten Kern. Die nachgestellten Lesesichten der
## Kartentests tragen `ziel_hafen` immer; ob der Kern ihn liefert, zeigt nur dieser Weg.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const REF: Vector2i = Vector2i(390, 844)
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const SCHIFF_1: int = 12_582_913
const MAX_BILDER: int = 200
## Schritt der Uhr; unter `lauf_min_s` (1800), damit kein Lauf des Zeitraffers beginnt.
const SCHRITT_S: int = 1000
## Schritte während der Rückreise (9750 s).
const SCHRITTE: int = 8
## Obergrenze der Schritte, bis das Schiff in Rotterdam wieder ablegt: zwei Takte der Stufe 0.
const ABFAHRT_SCHRITTE: int = 173
## Zulässige Abweichung des Orts vom erwarteten Anteil der Strecke.
const TOLERANZ: float = 0.03
## Weg ab dem Kern des Starthafens in dp (Karte AC-47, Küstenfrachter): darunter ist noch keine Marke der Heckwelle neben dem
## Hafenpunkt, darüber immer mindestens eine; dazwischen entscheidet die Phase.
const OHNE_WELLE_BIS: float = 17.5
const MIT_WELLE_AB: float = 26.5

var _uhr_us: int = 0
var _uhr_s: int = UHR_START_S
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_s = UHR_START_S
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _starten(reduziert: bool) -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.plattform = FestePlattform.new(PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0,
				&"reduzierte_bewegung_system": reduziert}))
		e.adapter_fabrik = func() -> SpeicherAdapter: return FakeAdapter.ohne_datenbank()
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = REF
	add_child(bild)
	bild.add_child(host)
	await _bilder(3)
	host.start_ergebnis().einstieg.anleitung_verlassen()
	host.gruendung_bestaetigen("Nordlicht", &"minze", HAMBURG)
	for _i: int in MAX_BILDER:
		await get_tree().process_frame
		if host.start_ergebnis().teil1.teil().laeuft():
			break
	host.start_ergebnis().teil1.teil().ueberspringen()
	await _bilder(3)
	return host


# Rückt die Uhr um einen Schritt vor, bis der Kern sie live erreicht hat.
func _schritt(host: Host) -> void:
	var kern: Kern = host.start_ergebnis().kern
	_uhr_s += SCHRITT_S
	for _b: int in MAX_BILDER:
		await get_tree().process_frame
		if kern.spielzeit_s() == _uhr_s and kern.zustand() == KernZustand.LIVE:
			break
	await _bilder(3)


func _schiff(host: Host) -> SchiffeLesesicht.SchiffSicht:
	return (host.start_ergebnis().kern.lesesicht_register().sicht(&"schiffe") as SchiffeLesesicht).schiff(SCHIFF_1)


# Die erste Reise liegt im Vorlauf der Gründung (investitionen/018): Beim Öffnen liegt das Startschiff in Rotterdam. Wartet
# auf die Abfahrt der Rückreise.
func _bis_rueckreise(host: Host) -> void:
	assert_int(_schiff(host).hafen).is_equal(ROTTERDAM)
	assert_int(_eintraege(host, false).size()).is_equal(0)
	for _i: int in ABFAHRT_SCHRITTE:
		if _schiff(host).ziel_hafen == HAMBURG:
			break
		await _schritt(host)
	assert_int(_schiff(host).ziel_hafen).is_equal(HAMBURG)


func _bilder(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


## Einträge des eigenen fahrenden Schiffs auf der Karte: Rümpfe oder Marken der Heckwelle.
func _eintraege(host: Host, wellen: bool) -> Array[Zeichenliste.Eintrag]:
	var aus: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in host.start_ergebnis().karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FAHRENDE_EIGENE and (e.form != Zeichenliste.FORM_RUMPF) == wellen:
			aus.append(e)
	return aus


func _hafen(host: Host, hafen: int) -> Vector2:
	var karte: Karte = host.start_ergebnis().karte
	return karte.bild().transform.nach_bild(karte.weltdaten().hafen_lage(hafen) as Vector2)


func test_das_startschiff_rueckt_auf_der_karte_von_rotterdam_nach_hamburg() -> void:
	var host: Host = await _starten(false)
	var kern: Kern = host.start_ergebnis().kern
	await _bis_rueckreise(host)
	var schiff: SchiffeLesesicht.SchiffSicht = _schiff(host)
	var von: Vector2 = _hafen(host, ROTTERDAM)
	var strecke: Vector2 = _hafen(host, HAMBURG) - von
	var vorher: float = -1.0
	var mit_welle: int = 0

	for i: int in SCHRITTE + 1:
		if i > 0:
			await _schritt(host)
		var ruempfe: Array[Zeichenliste.Eintrag] = _eintraege(host, false)
		assert_int(ruempfe.size()).override_failure_message("Nach %d s: kein fahrender Rumpf" % (i * SCHRITT_S)).is_equal(1)
		if ruempfe.size() != 1:
			return
		var anteil: float = (ruempfe[0].punkte[0] - von).dot(strecke) / strecke.length_squared()
		var soll: float = float(kern.spielzeit_s() - schiff.t_start) / float(schiff.t_ankunft - schiff.t_start)
		assert_float(anteil).is_equal_approx(soll, TOLERANZ)
		assert_float(anteil).is_greater(vorher)
		assert_float(ruempfe[0].punkte[1].normalized().dot(strecke.normalized())).is_greater(0.9)
		var weg: float = ruempfe[0].punkte[0].distance_to(von)
		var wellen: int = _eintraege(host, true).size()
		if weg < OHNE_WELLE_BIS:
			assert_int(wellen).override_failure_message("Heckwelle auf dem Hafenpunkt bei %.1f dp" % weg).is_equal(0)
		elif weg > MIT_WELLE_AB:
			assert_int(wellen).override_failure_message("Keine Heckwelle bei %.1f dp" % weg).is_greater(0)
			mit_welle += 1
		vorher = anteil
	assert_int(mit_welle).is_greater(0)


func test_mit_reduzierter_bewegung_rueckt_das_schiff_ohne_heckwelle() -> void:
	var host: Host = await _starten(true)
	await _bis_rueckreise(host)
	assert_int(_eintraege(host, false).size()).is_equal(1)
	assert_int(_eintraege(host, true).size()).is_equal(0)
