## Namen in Rückkehr-Halbblatt und Logbuch mit dem echten Host (Zeitraffer Story 014 und 016, GDD
## `design/gdd/zeitraffer-rueckkehr-logbuch.md` Regel 17, AC-24; Befund im Web-Bau 2026-12-22: „Angekündigt: #0“ und
## „#2 erschließt #4.“). Jede Zeilenart nennt Hafen, Region, Reederei und Ereignis beim Namen, nie mit ihrer Kennung.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const ZWEI_TAGE_S: int = 172_800
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 40
const MAX_NACHHOL_FRAMES: int = 4000
const SUEDKREUZ: int = 2
const AFRIKA: int = 4
const SANTOS: int = 5
const DAKAR: int = 7

var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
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
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


func _vorruecken_bis_live(host: Host, schritte: int) -> void:
	for _i: int in schritte:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")


# Gegründete Welt in Live.
func _gegruendet() -> Host:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _vorruecken_bis_live(host, MAX_SCHRITTE)
	await get_tree().process_frame
	return host


# Texte aller Zeilen (Knoten `Text`) unter [param blatt] in Anzeigereihenfolge.
func _texte(blatt: Node) -> Array[String]:
	var texte: Array[String] = []
	for l: Node in blatt.find_children("Text", "Label", true, false):
		texte.append((l as Label).text)
	return texte


func _zeile(zeit: int, art: int, a: int, b: int) -> LogbuchQuelle.Zeile:
	return LogbuchQuelle.Zeile.new(zeit, art, a, b)


func _ereignis(k: int, hafen: int, anlass_key: String) -> EreignisseLesesicht.EreignisSicht:
	var e: EreignisseLesesicht.EreignisSicht = EreignisseLesesicht.EreignisSicht.new()
	e.kennung = k
	e.hafen = hafen
	e.anlass_key = anlass_key
	return e


func _snapshot_mit(ereignisse: Array[EreignisseLesesicht.EreignisSicht]) -> Snapshot:
	var sicht: EreignisseLesesicht = EreignisseLesesicht.new()
	sicht._ereignisse = ereignisse
	var s: Snapshot = Snapshot.new()
	s.spielzeit_s = UHR_START_S
	s.sicht_ablegen(HostZeitraffer.SICHT_EREIGNISSE, sicht)
	return s


# Der gemeldete Weg: gründen, schließen, zwei Tage später laden und nachholen. Die Ereignisse plant der echte Kern.
func test_rueckkehr_nach_zwei_tagen_nennt_ereignisse_und_reederei_beim_namen() -> void:
	var erster: Host = await _gegruendet()
	remove_child(erster)
	await get_tree().process_frame
	_uhr_s = UHR_START_S + ZWEI_TAGE_S
	var zweiter: Host = _hauptszene()
	await _vorruecken_bis_live(zweiter, MAX_NACHHOL_FRAMES)
	await get_tree().process_frame
	var a: HostZeitraffer = zweiter.start_ergebnis().zeitraffer_anschluss
	var ereignisse: int = 0
	for blatt: Node in [a.halbblatt, a.logbuch]:
		var texte: Array[String] = _texte(blatt)
		assert_array(texte).is_not_empty()
		for t: String in texte:
			assert_str(t).not_contains("#")
			assert_str(t).not_contains("hafen.")
			if t.begins_with("Angekündigt: "):
				ereignisse += 1
				assert_str(t).contains(" in ")
	assert_int(ereignisse).is_greater(0)


# Alle Zeilenarten in beiden Blättern, Wortlaut nach GDD Regel 17 und KI-Reederei AC-48.
func test_alle_zeilenarten_stehen_in_beiden_blaettern_mit_namen() -> void:
	var host: Host = await _gegruendet()
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	var t: int = host.start_ergebnis().kern.spielzeit_s()
	var snapshot: Snapshot = _snapshot_mit([_ereignis(0, 1, "ereignis.anlass.hafenmesse"),
			_ereignis(1, 9, EreignisseLesesicht.RICHTUNG_FLAUTE_KEY)] as Array[EreignisseLesesicht.EreignisSicht])
	var e: int = LogbuchUebernahme.ART_EREIGNIS
	assert_bool(a._quelle.zeilen_setzen([
		_zeile(t + 1, LogbuchUebernahme.ART_ABRECHNUNG, 1, 0),
		_zeile(t + 2, LogbuchUebernahme.ART_KI, SUEDKREUZ, (LogbuchUebernahme.KI_REGION_ERSCHLIESSEN << 48) | AFRIKA),
		_zeile(t + 3, LogbuchUebernahme.ART_KI, SUEDKREUZ,
				(LogbuchUebernahme.KI_LINIE_KAUFEN << 48) | (SANTOS << 24) | DAKAR),
		_zeile(t + 4, e, LogbuchUebernahme.PHASE_ANGEKUENDIGT, 0),
		_zeile(t + 5, e, LogbuchUebernahme.PHASE_BEGONNEN, 0),
		_zeile(t + 6, e, LogbuchUebernahme.PHASE_BEENDET, 0),
		_zeile(t + 7, e, LogbuchUebernahme.PHASE_BEGONNEN, 1 << 32),
		_zeile(t + 8, e, LogbuchUebernahme.PHASE_BEENDET, 99 << 32),
	] as Array[LogbuchQuelle.Zeile])).is_true()
	a._inhalte_setzen(snapshot)
	var erwartet: Array[String] = ["Abrechnung + 0", "Südkreuz erschließt Afrika.", "Südkreuz eröffnet Santos – Dakar.",
			"Angekündigt: Hafenmesse in Hamburg", "Begonnen: Hafenmesse in Hamburg", "Beendet: Hafenmesse in Hamburg",
			"Begonnen: Weniger Fracht in Singapur", "Beendet: Ereignis"]
	assert_array(_texte(a.halbblatt)).is_equal(erwartet)
	assert_array(_texte(a.logbuch)).is_equal(erwartet)


# Der Abschnitt `logbuch` kommt vor dem Kern an: Die Zeilen entstehen ohne Lesesicht und bekommen den Namen, sobald sie da ist.
func test_name_folgt_sobald_die_lesesicht_das_ereignis_zeigt() -> void:
	var host: Host = await _gegruendet()
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	var t: int = host.start_ergebnis().kern.spielzeit_s()
	a._quelle.zeilen_setzen([_zeile(t + 1, LogbuchUebernahme.ART_EREIGNIS, 0, 0)] as Array[LogbuchQuelle.Zeile])
	a._inhalte_setzen(_snapshot_mit([] as Array[EreignisseLesesicht.EreignisSicht]))
	assert_array(_texte(a.logbuch)).is_equal(["Angekündigt: Ereignis"])
	a._inhalte_setzen(_snapshot_mit([_ereignis(0, 2, "ereignis.anlass.ernte")] as Array[EreignisseLesesicht.EreignisSicht]))
	assert_array(_texte(a.logbuch)).is_equal(["Angekündigt: Ernte in Rotterdam"])
	assert_array(_texte(a.halbblatt)).is_equal(["Angekündigt: Ernte in Rotterdam"])


# Ergebniskarten sind auch Zeilen beider Blätter: Linie über ihre Häfen, Kai über den Hafen, Grundsatz über Fach und Wahl.
func test_ergebniskarten_nennen_linie_hafen_und_grundsatz_beim_namen() -> void:
	var host: Host = await _gegruendet()
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	var snapshot: Snapshot = a._snapshot
	var netz: LiniennetzLesesicht = snapshot.sicht(Karte.SICHT_LINIENNETZ) as LiniennetzLesesicht
	var linie: LiniennetzLesesicht.LinienSicht = netz.linien()[0]
	assert_array(linie.haefen).is_equal([1, 2])
	var strecke: String = "Hamburg – Rotterdam"
	for fall: Array in [
		[NachweisSatz.ART_TAKT, linie.quelle, 86_400, 43_200, "Takt %s von 24 h auf 12 h." % strecke],
		[NachweisSatz.ART_SCHIFFSZAHL, linie.quelle, 1, 2, "Schiffe auf %s von 1 auf 2." % strecke],
		[NachweisSatz.ART_LINIE_KAUFEN, linie.quelle, 0, 0, "Neue Linie %s." % strecke],
		[NachweisSatz.ART_LINIE_AUFLOESEN, linie.quelle, 0, 0, "Linie %s aufgelöst." % strecke],
		[NachweisSatz.ART_KAI_KAUFEN, 9, 1, 2, "Neuer Kai in Singapur."],
		[NachweisSatz.ART_GRUNDSATZ, 0, 0, 1, "Grundsatz Am Kai von Wer zuerst kommt auf Dichter Takt zuerst."],
		[NachweisSatz.ART_GRUNDSATZ, 2, 1, 0, "Grundsatz Bei Stau von Kurz laden auf Voll laden."],
	]:
		var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
		z.art = fall[0]
		z.ziel = fall[1]
		z.alter_wert = fall[2]
		z.neuer_wert = fall[3]
		z.ermittelt = true
		var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
		f.ergebnisse_da = true
		f.zeilen.append(z)
		var karten: Array[Ergebniskarte.Daten] = ErgebniskarteDatenAusFenster.daten(f, a._satz, 0, -1, a._texte, a._bausteine)
		assert_str(karten[0].satz).is_equal(fall[4])
		assert_str(karten[0].bezug_text).not_contains(str(linie.quelle))


# GDD „Listenzeilen in Halbblatt und Logbuch“: Ereignistexte brechen um und werden nicht gekürzt.
func test_lange_texte_brechen_im_halbblatt_um() -> void:
	var host: Host = await _gegruendet()
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	var t: int = host.start_ergebnis().kern.spielzeit_s()
	a._quelle.zeilen_setzen([_zeile(t + 1, LogbuchUebernahme.ART_EREIGNIS, 0, 0)] as Array[LogbuchQuelle.Zeile])
	a._inhalte_setzen(_snapshot_mit(
			[_ereignis(0, 6, "ereignis.anlass.handelsabkommen")] as Array[EreignisseLesesicht.EreignisSicht]))
	var l: Label = a.halbblatt.find_children("Text", "Label", true, false)[0] as Label
	assert_str(l.text).is_equal("Angekündigt: Handelsabkommen in Buenos Aires")
	assert_int(l.autowrap_mode).is_equal(TextServer.AUTOWRAP_WORD_SMART)
	assert_int(l.text_overrun_behavior).is_equal(TextServer.OVERRUN_NO_TRIMMING)


# `ki_name` ist Klasse B (KI-Reederei, UI Requirements): aktive Datei vor Vorgabe; fehlt er, bleibt er leer ohne Verstoß.
func test_ki_name_kommt_aus_den_stellschrauben() -> void:
	var regeln: String = FileAccess.get_file_as_string(Host.PFAD_REGELDATEN)
	var vorgaben: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Host.PFAD_VORGABEN))
	var aktiv: Dictionary = vorgaben.duplicate()
	assert_str(str(vorgaben.get("ki_name"))).is_equal("Südkreuz")
	aktiv["ki_name"] = "Polarstern"
	assert_str(_ki_name(regeln, vorgaben, aktiv)).is_equal("Polarstern")
	aktiv["ki_name"] = ""
	assert_str(_ki_name(regeln, vorgaben, aktiv)).is_equal("Südkreuz")
	aktiv.erase("ki_name")
	vorgaben.erase("ki_name")
	assert_str(_ki_name(regeln, vorgaben, aktiv)).is_equal("")


func _ki_name(regeln: String, vorgaben: Dictionary, aktiv: Dictionary) -> String:
	var b: LadeBefund = RegeldatenLader.new().laden(regeln, JSON.stringify(vorgaben), JSON.stringify(aktiv), "")
	assert_object(b.verstoss_a).is_null()
	return b.ki_name
