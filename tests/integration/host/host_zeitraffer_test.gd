## Zeitraffer, Host-Anschluss (Epic `production/epics/zeitraffer/`, GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`):
## Der Produktionsstart hängt den Zeitraffer über der Oberfläche ein, verbindet ihn mit der Entscheidungs-Oberfläche,
## ruft `lauf_beginnt` genau einmal beim Verlassen von RUHE und meldet ungültige Wertedateien als Fehlerart `zeitraffer`.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const _Z := ZeitrafferZustand.Zustand

var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _anpassen(e: Host.Eingaben) -> void:
	e.uhr_quelle = func() -> float: return 1_700_000_000.0
	e.scheiben_zeit = func() -> int:
		_uhr_us += 1000
		return _uhr_us
	e.scheibe_uhr = func() -> int:
		_uhr_us += 1000
		return _uhr_us
	e.tag_quelle = func(_name: StringName) -> bool: return false
	e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
	e.speicher = FakeSpeicher.new()
	e.fehler_senke = func(_art: StringName) -> void: pass
	e.max_fps_schnittstelle = HostTakt.MaxFps.new()


func _host(anpassen: Callable = _anpassen) -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = anpassen
	add_child(host)
	return host


# (a) Der echte Start hängt den Zeitraffer über der Oberfläche und unter dem Ladebildschirm ein; die EO ist verbunden.
func test_host_zeitraffer_haengt_ueber_der_oberflaeche_und_ist_mit_der_eo_verbunden() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.zeitraffer).is_not_null()
	assert_object(e.zeitraffer.get_parent()).is_same(host)
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	assert_bool(o.get_index() < e.zeitraffer.get_index()).is_true()
	assert_bool(e.zeitraffer.get_index() < e.ladebildschirm.get_index()).is_true()
	assert_object(o._zeitraffer).is_same(e.zeitraffer)
	host.queue_free()


# (b) RUHE → LAUF → AUFHOLEN → EINSETZEN ruft `lauf_beginnt` genau einmal.
func test_host_zeitraffer_lauf_beginnt_genau_einmal_beim_verlassen_von_ruhe() -> void:
	var host: Host = _host()
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	assert_object(a).is_not_null()
	var rufe: Array[int] = [0]
	a.lauf_beginnt_ziel_setzen(func() -> void: rufe[0] += 1)
	var z: ZeitrafferZustand = a.zustand()
	z.zustand_geaendert.emit(_Z.RUHE, _Z.LAUF)
	z.zustand_geaendert.emit(_Z.LAUF, _Z.AUFHOLEN)
	z.zustand_geaendert.emit(_Z.AUFHOLEN, _Z.EINSETZEN)
	assert_int(rufe[0]).is_equal(1)
	host.queue_free()


# (b, ohne Double) Der Standard-Ziel ist `Oberflaeche.lauf_beginnt`: nach RUHE → EINSETZEN gilt die Lauf-Sperre.
func test_host_zeitraffer_lauf_beginnt_erreicht_die_echte_oberflaeche() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.start_ergebnis()
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	assert_bool(o._im_lauf).is_false()
	e.zeitraffer_anschluss.zustand().zustand_geaendert.emit(_Z.RUHE, _Z.EINSETZEN)
	assert_bool(o._im_lauf).is_true()
	host.queue_free()


# (d) Ungültige Zeitraffer-Daten sind ein Startfehler `zeitraffer`.
func test_host_zeitraffer_ungueltige_bildwerte_sind_startfehler() -> void:
	var host: Host = _host(func(e: Host.Eingaben) -> void:
		_anpassen(e)
		e.zeitraffer_roh[HostZeitraffer.PFAD_BILD] = "{}")
	assert_str(String(host.start_ergebnis().fehler)).is_equal(String(Host.FEHLER_ZEITRAFFER))
	assert_object(host.start_ergebnis().zeitraffer).is_null()
	host.queue_free()


# (d) Fehlt die Eingabe-Datei, ist das ebenfalls ein Startfehler.
func test_host_zeitraffer_fehlende_eingabewerte_sind_startfehler() -> void:
	var host: Host = _host(func(e: Host.Eingaben) -> void:
		_anpassen(e)
		e.zeitraffer_roh[HostZeitraffer.PFAD_EINGABE] = "")
	assert_str(String(host.start_ergebnis().fehler)).is_equal(String(Host.FEHLER_ZEITRAFFER))
	host.queue_free()


# (c) Nach einem Bild mit einem Stichtag-Eintrag im Kern-Ring hält die Logbuch-Quelle ihn als Abrechnungszeile.
func test_host_zeitraffer_bild_uebernimmt_eintrag_aus_dem_kern_ring() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.start_ergebnis()
	var a: HostZeitraffer = e.zeitraffer_anschluss
	var vorher: int = a._quelle.zeilen_anzahl()
	var ev: Ereignis = Ereignis.new()
	ev.zeit = e.kern.spielzeit_s()
	ev.art = Wirtschaft.EREIGNIS_STICHTAG
	ev.quelle = Kennungen.konto_quelle(LogbuchZusammenfassungen.BESITZER_SPIELER)
	ev.werte = PackedInt64Array([1234, 0])
	assert_bool(e.kern.logbuch_zusammenfassungen().ereignis_aufnehmen(ev, PackedInt64Array([1234, 0]))).is_true()
	a.bild()
	assert_int(a._quelle.zeilen_anzahl()).is_equal(vorher + 1)
	assert_int(a._quelle.zeile(a._quelle.zeilen_anzahl() - 1).art).is_equal(LogbuchUebernahme.ART_ABRECHNUNG)
	host.queue_free()


# „Bewegung reduzieren“ (Story 012, GDD Regel 7): Der Host gibt den Wert der Geräte-Einstellungen beim Start und bei jeder
# Änderung an die Eingabe im Lauf weiter (und damit an Streifen und Zustandsmaschine).
func test_host_zeitraffer_bewegung_reduziert_folgt_den_geraete_einstellungen() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	var g: GeraeteEinstellungen = e.oberflaeche.geraete
	assert_object(g).is_not_null()
	var eingabe: LaufEingabe = e.zeitraffer_anschluss.eingabe
	assert_bool(eingabe._reduziert).is_equal(g.bewegung_reduziert())
	g.bewegung_geaendert.emit(true)
	assert_bool(eingabe._reduziert).is_true()
	assert_bool(e.zeitraffer_anschluss.zustand()._bewegung_reduziert).is_true()
	g.bewegung_geaendert.emit(false)
	assert_bool(eingabe._reduziert).is_false()
	host.queue_free()


# Textgröße (EO Regel 25, AC-48): Halbblatt und Logbuch folgen dem Schriftfaktor der Geräte-Einstellungen, beim Start und
# nach jeder Änderung.
func test_host_zeitraffer_textgroesse_folgt_den_geraete_einstellungen() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	var a: HostZeitraffer = e.zeitraffer_anschluss
	var titel: Callable = func(blatt: Control) -> int:
		return (blatt.get_node("Kopf") as Control).get_theme_font_size(&"font_size")
	var vorher: int = titel.call(a.halbblatt)
	e.oberflaeche.geraete.schrift_geaendert.emit(2000)
	assert_int(titel.call(a.halbblatt)).is_equal(2 * vorher)
	assert_int(titel.call(a.logbuch)).is_equal(2 * vorher)
	host.queue_free()


# Bildgröße bei Resize: Meldet der Viewport `size_changed`, lesen Halbblatt, Logbuch und Zeitraffer (Bildhöhe für
# „Halbblatt zu“ an die Karte) das neue Maß.
func test_host_zeitraffer_liest_die_bildgroesse_bei_resize_neu() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	var a: HostZeitraffer = e.zeitraffer_anschluss
	var neu: Vector2i = Vector2i(430, 932)
	a.bild_quelle_setzen(func() -> Vector2i: return neu)
	host.get_viewport().size_changed.emit()
	assert_vector(Vector2(a.halbblatt._bild)).is_equal(Vector2(neu))
	assert_vector(Vector2(a.logbuch._bild)).is_equal(Vector2(neu))
	assert_int(e.zeitraffer._bild_h).is_equal(neu.y)
	host.queue_free()


# Ein Snapshot je Bild (ADR-0007 §1): Karte, Oberfläche und Zeitraffer lesen über dieselbe Hülle; in einem Bild liefert
# sie dieselbe Instanz.
func test_host_karte_oberflaeche_und_zeitraffer_teilen_einen_snapshot_je_bild() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	var port: LesesichtPort = e.karte._lesesicht
	assert_bool(port is BildLesesichtPort).is_true()
	assert_object(e.oberflaeche.oberflaeche._lesesicht).is_same(port)
	assert_object(e.zeitraffer_anschluss.lesesicht()).is_same(port)
	assert_object(port.snapshot()).is_same(port.snapshot())
	host.queue_free()


# Nachweis-Fenster als Ergebniskarten (ADR-0013-Nachtrag §4): Der Host lädt die Texte des Nachweises und gibt
# `fenster_max_s` und die Wörter der Oberfläche an den Zeitraffer.
func test_host_zeitraffer_bekommt_nachweis_texte_und_fenster_quellen() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	var a: HostZeitraffer = e.zeitraffer_anschluss
	assert_object(a._satz).is_not_null()
	assert_int(e.fenster_max_s).is_greater(0)
	assert_int(a._fenster_max_s).is_equal(e.fenster_max_s)
	assert_bool(a._texte.is_valid()).is_true()
	host.queue_free()


func test_host_zeitraffer_ungueltige_nachweis_texte_sind_startfehler() -> void:
	var host: Host = _host(func(e: Host.Eingaben) -> void:
		_anpassen(e)
		e.zeitraffer_roh[HostZeitraffer.PFAD_NACHWEIS_TEXTE] = "")
	assert_str(String(host.start_ergebnis().fehler)).is_equal(String(Host.FEHLER_ZEITRAFFER))
	host.queue_free()


# ADR-0007 §3, Nachtrag 2026-12-22: Die Darstellung meldet die Lesesicht `ereignisse` an.
func test_host_sichten_der_darstellung_enthalten_ereignisse() -> void:
	assert_bool(Host.sichten_der_darstellung().has(Ereignisse.SCHLUESSEL)).is_true()


# ADR-0007 §3, Nachtrag 2026-12-22: Ein beim geladenen Stand aktives Ereignis bekommt beim Eintritt in LAUF eine Klammer
# ab t0, obwohl sein Beginn nicht im Strom steht.
func test_host_zeitraffer_klammer_fuer_beim_laden_aktives_ereignis() -> void:
	var host: Host = _host()
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	var t0: int = 1_699_900_000
	var e: EreignisseLesesicht.EreignisSicht = EreignisseLesesicht.EreignisSicht.new()
	e.kennung = 7
	e.zustand = EreignisEintrag.AKTIV
	e.beginn = t0 - 3600
	e.ende = t0 + 500_000
	var sicht: EreignisseLesesicht = EreignisseLesesicht.new()
	sicht._ereignisse = [e] as Array[EreignisseLesesicht.EreignisSicht]
	var snapshot: Snapshot = Snapshot.new()
	snapshot.spielzeit_s = t0
	snapshot.sicht_ablegen(Ereignisse.SCHLUESSEL, sicht)
	a._snapshot = snapshot
	a.lauf_beginnt_ziel_setzen(func() -> void: pass)
	a.zustand()._oeffnen_auswerten(t0, &"aufholen")
	a.streifen.stand_setzen(t0 + 1000, false, false)
	assert_int(LogstreifenZeichen.mit_rolle(a.streifen.zeichen(), &"klammer").size()).is_equal(1)
	host.queue_free()


# AC-24, Ereignisse Edge Case „Fracht lehnt ab“: Ein Bild übernimmt neben dem Ring die Zeile „Beendet“ eines
# abgelehnten Ereignisses aus der Lesesicht `ereignisse` des Snapshots.
func test_host_zeitraffer_logbuch_beendet_fuer_abgelehntes_ereignis() -> void:
	var host: Host = _host()
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	var e: EreignisseLesesicht.EreignisSicht = EreignisseLesesicht.EreignisSicht.new()
	e.kennung = 11
	e.zustand = EreignisEintrag.BEENDET
	e.beginn = host.start_ergebnis().kern.spielzeit_s()
	e.ende = e.beginn
	var sicht: EreignisseLesesicht = EreignisseLesesicht.new()
	sicht._ereignisse = [e] as Array[EreignisseLesesicht.EreignisSicht]
	var snapshot: Snapshot = Snapshot.new()
	snapshot.spielzeit_s = e.ende
	snapshot.sicht_ablegen(HostZeitraffer.SICHT_EREIGNISSE, sicht)
	var vorher: int = a._quelle.zeilen_anzahl()
	a.logbuch_uebernehmen(snapshot)
	assert_int(a._quelle.zeilen_anzahl()).is_equal(vorher + 1)
	var z: LogbuchQuelle.Zeile = a._quelle.zeilen().back()
	assert_int(z.a).is_equal(LogbuchUebernahme.PHASE_BEENDET)
	assert_int(z.b).is_equal(11 << 32)
	host.queue_free()


# Produktionsdaten: Die Klasse B des Kerns trägt `puffer_max` und `ereignisse_pro_tag`, sonst baut der Kern keinen
# Ereignisstrom, die Anmeldung des Zeitraffers scheitert, und der Lauf hängt (Befund im Web-Testbau 2026-12-22).
func test_host_produktions_klasse_b_baut_den_ereignisstrom() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.kern.ereignisstrom()).is_not_null()
	assert_bool(e.kern.ereignisstrom().abonnieren(2_000_000)).is_true()
	e.kern.ereignisstrom().abmelden()
	host.queue_free()


# ADR-0015 Nachtrag 2026-12-22: Zeitraffer und Kerbe-Weg der Oberfläche bekommen die Kontingente aus Klasse B, damit der
# Grund „Grenze erreicht“ die echte Zahl nennt.
func test_host_gibt_die_kontingente_an_zeitraffer_und_oberflaeche() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	var a: HostZeitraffer = e.zeitraffer_anschluss
	assert_int(a._bausteine.eingriffe_max).is_greater(0)
	assert_int(a._bausteine.investitionen_max).is_greater(0)
	assert_int(a._bausteine.versuche_max).is_greater(0)
	if e.oberflaeche != null:
		assert_object(e.oberflaeche.ergebnis_bausteine).is_not_null()
		assert_int(e.oberflaeche.ergebnis_bausteine.eingriffe_max).is_equal(a._bausteine.eingriffe_max)
	host.queue_free()


# Regel 7 im echten Baum: Die Karte liegt vollflächig unter dem Streifen und nimmt jeden Zeiger an. Ein Tipp auf den
# Streifen und einer auf die Karte beenden den Lauf, auf dem Streifen auch ein Mausklick (Befund im Web-Testbau
# 2026-12-22: alles blieb ohne Wirkung). Eigener Viewport, weil der Headless-Viewport nur 64 × 64 misst.
func test_host_tipp_auf_streifen_und_karte_beendet_den_lauf() -> void:
	assert_int(await _zustand_nach_zeiger(Vector2(28.0, 400.0), false)).is_not_equal(_Z.LAUF)
	assert_int(await _zustand_nach_zeiger(Vector2(28.0, 400.0), true)).is_not_equal(_Z.LAUF)
	assert_int(await _zustand_nach_zeiger(Vector2(250.0, 400.0), false)).is_not_equal(_Z.LAUF)


# Regel 7: Auch über und unter der Kartenfläche beendet ein Tipp den Lauf. Unten steht sonst die Leiste, im Lauf ist sie aus.
func test_host_tipp_ausserhalb_der_kartenflaeche_beendet_den_lauf() -> void:
	assert_int(await _zustand_nach_zeiger(Vector2(195.0, 774.0), false)).is_not_equal(_Z.LAUF)
	assert_int(await _zustand_nach_zeiger(Vector2(195.0, 10.0), false)).is_not_equal(_Z.LAUF)


# Zustand nach Druck und Loslassen bei [param ort] in einem Lauf des echten Hosts.
func _zustand_nach_zeiger(ort: Vector2, maus: bool) -> int:
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = Vector2i(390, 844)
	add_child(bild)
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = _anpassen
	bild.add_child(host)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	e.ladebildschirm.visible = false
	for i: int in 3:
		await get_tree().process_frame
	# Ohne Spielstand liegt das Blatt „Anleitung“ über allem; im Lauf steht es nicht.
	var anleitung: Control = host.find_child("Anleitung", true, false) as Control
	if anleitung != null:
		anleitung.visible = false
	var z: ZeitrafferZustand = e.zeitraffer_anschluss.zustand()
	z._wechseln(_Z.LAUF)
	for gedrueckt: bool in [true, false]:
		var ev: InputEvent = null
		if maus:
			var m: InputEventMouseButton = InputEventMouseButton.new()
			m.button_index = MOUSE_BUTTON_LEFT
			m.position = ort
			m.pressed = gedrueckt
			ev = m
		else:
			var t: InputEventScreenTouch = InputEventScreenTouch.new()
			t.position = ort
			t.pressed = gedrueckt
			ev = t
		bild.push_input(ev, true)
	var danach: int = z.zustand()
	host.queue_free()
	await get_tree().process_frame
	return danach


# Karte „Lauf (Zeitraffer)“ (keine Namen): Der Takt läuft nach dem Host und vor Karte und Oberfläche, damit die Karte den
# Lauf im selben Bild zeichnet, in dem der Streifen erscheint.
func test_host_zeitraffer_takt_laeuft_vor_karte_und_oberflaeche() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.start_ergebnis()
	var takt: int = e.zeitraffer_anschluss.takt.process_priority
	assert_int(takt).is_greater(host.process_priority)
	assert_int(takt).is_less((host.find_child("Karte", true, false) as Karte).process_priority)
	assert_int(takt).is_less(e.oberflaeche.oberflaeche.process_priority)
	host.queue_free()


# AC-28: Bricht ein neues „Öffnen“ den Lauf ab, beginnen Streifen und Dauer beim letzten `t_lauf` und nicht bei der
# Spielzeit des Snapshots, die der Kern schon darüber hinaus gerechnet hat.
func test_host_abbruch_durch_neues_oeffnen_beginnt_beim_letzten_t_lauf() -> void:
	var host: Host = _host()
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	var gezeigt: int = 1_699_900_000
	a.lauf_beginnt_ziel_setzen(func() -> void: pass)
	a._snapshot = _snapshot_bei(gezeigt)
	a.zustand()._oeffnen_auswerten(gezeigt, &"aufholen")
	a.zustand()._wechseln(_Z.RUHE)
	a.zustand()._t0_abbruch = gezeigt
	a._snapshot = _snapshot_bei(gezeigt + 5000)
	a.zustand()._oeffnen_auswerten(gezeigt + 5000, &"aufholen")
	assert_int(a.zustand().zustand()).is_equal(_Z.LAUF)
	assert_int(a.streifen._zeichen.t0).is_equal(gezeigt)
	assert_int(a._abw_s).is_equal(1_700_000_000 - gezeigt)
	host.queue_free()


# AC-28 mit Fracht AC-63: Nach dem Abbruch zählen die TEU ab dem zuletzt gezeigten Stand, passend zur Dauer.
func test_host_abbruch_zaehlt_teu_ab_dem_zuletzt_gezeigten_stand() -> void:
	var host: Host = _host()
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	a.lauf_beginnt_ziel_setzen(func() -> void: pass)
	a._snapshot = _snapshot_bei(1_699_900_000)
	a.zustand()._oeffnen_auswerten(1_699_900_000, &"aufholen")
	a._teu_gezeigt = 120
	a.zustand()._wechseln(_Z.RUHE)
	a.zustand()._t0_abbruch = 1_699_900_000
	a.zustand()._oeffnen_auswerten(1_699_905_000, &"aufholen")
	assert_int(a._teu_t0).is_equal(120)
	# Ein Öffnen ohne Abbruch zählt wieder ab dem Snapshot (hier ohne Fracht-Sicht: −1).
	a.zustand()._wechseln(_Z.EINSETZEN)
	a.zustand()._wechseln(_Z.RUHE)
	a.zustand()._oeffnen_auswerten(1_699_905_000, &"aufholen")
	assert_int(a._teu_t0).is_equal(-1)
	host.queue_free()


# Regel 18a: Fehlen die Zeiten im Abschnitt `logbuch`, gilt die Spielzeit des geladenen Stands. Der Abschnitt kommt vor
# dem Kern an; das erste Bild nach dem Laden setzt den Wert nach.
func test_host_t0_folgt_dem_geladenen_kern_stand() -> void:
	var host: Host = _host()
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	var port: PortDouble = PortDouble.new()
	port.stand = _snapshot_bei(1_699_900_000)
	a._port = port
	a._quelle.geladen.emit()
	var vor_dem_kern: int = a._t0_s[0]
	port.status.zustand = &"laden"
	a.bild()
	assert_int(a._t0_s[0]).is_equal(vor_dem_kern)
	port.status.zustand = &"aufholen"
	a.bild()
	assert_int(a._t0_s[0]).is_equal(1_699_900_000)
	# Danach bleibt der Wert stehen: Er ist der geladene Stand, nicht die laufende Zeit.
	port.stand = _snapshot_bei(1_699_903_600)
	a.bild()
	assert_int(a._t0_s[0]).is_equal(1_699_900_000)
	host.queue_free()


# Lesesicht mit einstellbarem Kern-Status und Snapshot.
class PortDouble extends LesesichtPort:
	var status: KernStatus = KernStatus.new()
	var stand: Snapshot = null

	func kern_status() -> KernStatus:
		return status

	func snapshot() -> Snapshot:
		return stand

	func log_lesen(_ab_index: int, _max_n: int) -> Array[LogEintrag]:
		return []

	func zusammenfassungen_lesen(_ab_folge: int, _max_n: int) -> PackedInt64Array:
		return PackedInt64Array()

	func zusammenfassungen_ende() -> int:
		return 0

	func zusammenfassungen_verworfen() -> int:
		return 0


func _snapshot_bei(spielzeit_s: int) -> Snapshot:
	var s: Snapshot = Snapshot.new()
	s.spielzeit_s = spielzeit_s
	return s
