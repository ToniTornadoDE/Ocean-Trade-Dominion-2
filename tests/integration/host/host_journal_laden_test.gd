## Story spielstand/051: Das Journal wirkt beim Laden (ADR-0002 §9 Schritt 6 und 11, Kern Regel 26, Spielstand Regel 9).
## Die Hauptszene gründet über den Produktweg, kauft einen Kai und schließt; eine zweite Sitzung lädt denselben
## Fake-Speicher. Der Kauf nennt die Kaizahl nach dem Kauf und den Preis: Ein verlorener Kauf fehlt an den Kais, ein
## doppelter zeigt sich an der Kasse.
extends GdUnitTestSuite

## So groß, dass in Live während eines Tests kein Platz fällig wird.
const OHNE_PLATZ_IN_LIVE: int = 1_000_000_000
const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 60
const LOG_MAX: int = 1_000_000
const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const SEED_BYTES: PackedByteArray = [1, 2, 3, 4]
## Genug Spielzeit für mindestens ein KI-Kommando (siehe [method _ki_kommandos], im Test geprüft).
const KI_VORLAUF_S: int = 3000
## Unter `live_rueckstand_max_s`: kein Rückfall nach Nachholen und damit kein Platz an dessen Ende.
const KI_SCHRITT_S: int = 5
## Gemeinsame Uhrstände aller Läufe: Ende der ersten Unterbrechung und Ende des Laufs.
const UNTERBRECHUNG_ENDE_S: int = UHR_START_S + 3200
const NACHLAUF_ENDE_S: int = UHR_START_S + 6500

var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _hafen: int = -1
var _preis: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0
	_hafen = -1


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		# Fester Welt-Seed: Zwei Gründungen ergeben dieselbe Welt.
		e.zufall_quelle = func() -> PackedByteArray: return SEED_BYTES
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		# Fester Stand: Fristen und Lücken-Erkennung hängen nicht an der Last des Rechners.
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		# Diese Datei prüft den Weg über das Journal ohne Platz dazwischen; die Plätze in Live (Story spielstand/053)
		# prüft host_platz_takt_test.gd.
		e.platz_takt_s = OHNE_PLATZ_IN_LIVE
		e.journal_platz_max = OHNE_PLATZ_IN_LIVE
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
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


# Ein Sprung ab `besuch_pause_s` ist ein Öffnen (Kern Regel 17) und startet den Zeitraffer, der die Rechnung bremst; der
# Test tippt ihn weg wie ein Spieler.
func _uhr_weiter(host: Host, sekunden: int) -> void:
	_uhr_s += sekunden
	for _i: int in MAX_SCHRITTE:
		await _bild()
		host.start_ergebnis().zeitraffer_anschluss.eingabe.karte_tipp()
		var kern: Kern = host.start_ergebnis().kern
		if kern.zustand() == KernZustand.LIVE and kern.spielzeit_s() == _uhr_s and not kern.arbeit_offen():
			return
	assert_int(host.start_ergebnis().kern.spielzeit_s()).is_equal(_uhr_s)


# Versteckt den Tab und wartet, bis der zusätzliche Platz bestätigt ist.
func _verstecken(host: Host) -> void:
	var e: Host.Ergebnis = host.start_ergebnis()
	var vorher: Array[PackedByteArray] = _plaetze()
	e.kern.sichtbarkeit_setzen(false)
	for _i: int in MAX_SCHRITTE:
		_adapter.vorruecken(VERZUG_MS)
		if _plaetze() != vorher and not e.spielstand.platz_schreiber().schreibt():
			break
	assert_bool(_plaetze() != vorher).is_true()


func _plaetze() -> Array[PackedByteArray]:
	return [_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, AdapterFormat.text_schluessel("A")),
			_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, AdapterFormat.text_schluessel("B"))]


# Lässt die Uhr laufen, bis die KI ein Kommando ins Log geschrieben hat.
func _ki_vorlauf(host: Host) -> void:
	var log_vorher: int = _log(host).size()
	for _i: int in KI_VORLAUF_S / KI_SCHRITT_S:
		_uhr_s += KI_SCHRITT_S
		for _bilder: int in MAX_SCHRITTE:
			host.start_ergebnis().kern.bild()
			if not host.start_ergebnis().kern.arbeit_offen():
				break
	await _uhr_weiter(host, 0)
	assert_int(_log(host).size()).override_failure_message("kein KI-Kommando im Log").is_greater(log_vorher)


# AC-1: Der Kauf steht nur im Journal; nach dem Neuladen wirkt er genau einmal.
func test_kommando_ohne_platzsicherung_wirkt_nach_dem_neuladen() -> void:
	# Arrange
	var erster: Host = await _gegruendet()
	_hafen_waehlen(erster)
	var kais: int = _kais(erster)
	var kasse: int = _kasse(erster)
	var plaetze: Array[PackedByteArray] = _plaetze()
	_uhr_s += 5
	await _kai_kaufen(erster)
	await _uhr_weiter(erster, 1)
	assert_int(_kais(erster)).is_equal(kais + 1)
	assert_int(_kasse(erster)).is_equal(kasse - _preis)
	assert_array(_plaetze()).is_equal(plaetze)
	await _schliessen(erster)

	# Act
	var zweiter: Host = await _neu_laden()
	await _uhr_weiter(zweiter, 1)

	# Assert
	assert_int(_kais(zweiter)).is_equal(kais + 1)
	assert_int(_kasse(zweiter)).is_equal(kasse - _preis)
	assert_int(_spieler_kaeufe(zweiter)).is_equal(1)


# AC-2: Ein in Live gesicherter Platz enthält den Kauf schon; das Journal wiederholt ihn nicht.
func test_im_platz_enthaltenes_kommando_wirkt_nicht_doppelt() -> void:
	var erster: Host = await _gegruendet()
	_hafen_waehlen(erster)
	var kais: int = _kais(erster)
	var kasse: int = _kasse(erster)
	_uhr_s += 5
	await _kai_kaufen(erster)
	await _uhr_weiter(erster, 1)
	_verstecken(erster)
	await _schliessen(erster)

	var zweiter: Host = await _neu_laden()
	await _uhr_weiter(zweiter, 1)

	assert_int(_kais(zweiter)).is_equal(kais + 1)
	assert_int(_kasse(zweiter)).is_equal(kasse - _preis)
	assert_int(zweiter.start_ergebnis().kern.fehler_wert()).is_equal(0)
	assert_int(zweiter.start_ergebnis().lader.stand().log_ende).is_equal(1)


# AC-2: Verstecken in der Sekunde des Kaufs, bevor er gewirkt hat.
func test_verstecken_in_der_sekunde_des_kommandos_verliert_und_verdoppelt_nichts() -> void:
	var erster: Host = await _gegruendet()
	_hafen_waehlen(erster)
	var kais: int = _kais(erster)
	var kasse: int = _kasse(erster)
	_uhr_s += 5
	await _kai_kaufen(erster)
	_verstecken(erster)
	await _schliessen(erster)

	var zweiter: Host = await _neu_laden()
	await _uhr_weiter(zweiter, 1)

	assert_int(_kais(zweiter)).is_equal(kais + 1)
	assert_int(_kasse(zweiter)).is_equal(kasse - _preis)
	assert_int(zweiter.start_ergebnis().kern.fehler_wert()).is_equal(0)


# AC-2: ein Kauf vor und einer nach der Sicherung.
func test_kommando_vor_und_nach_der_sicherung_wirken_je_einmal() -> void:
	var erster: Host = await _gegruendet()
	_hafen_waehlen(erster)
	var kais: int = _kais(erster)
	var kasse: int = _kasse(erster)
	_uhr_s += 5
	await _kai_kaufen(erster)
	await _uhr_weiter(erster, 1)
	_verstecken(erster)
	_uhr_s += 2
	erster.start_ergebnis().kern.sichtbarkeit_setzen(true)
	await _bis_live(erster)
	await _uhr_weiter(erster, 5)
	await _kai_kaufen(erster)
	await _uhr_weiter(erster, 1)
	assert_int(_kais(erster)).is_equal(kais + 2)
	await _schliessen(erster)

	var zweiter: Host = await _neu_laden()
	await _uhr_weiter(zweiter, 1)

	assert_int(_kais(zweiter)).is_equal(kais + 2)
	assert_int(_kasse(zweiter)).is_equal(kasse - 2 * _preis)


# AC-2: Der Platz entsteht im Nachholen, bevor der Eintrag an der Reihe ist (Kern AC-71 im echten Ladeweg). Der Eintrag
# bleibt offen: Er wirkt beim dritten Start genau einmal, und die gespeicherte Warteschlange bringt ihn nicht zusätzlich.
func test_platz_im_nachholen_vor_dem_eintrag_laesst_ihn_offen() -> void:
	var erster: Host = await _gegruendet()
	_hafen_waehlen(erster)
	var kais: int = _kais(erster)
	var kasse: int = _kasse(erster)
	_uhr_s += 5
	await _kai_kaufen(erster)
	await _uhr_weiter(erster, 1)
	await _schliessen(erster)

	var zweiter: Host = _hauptszene()
	var kern: Kern = zweiter.start_ergebnis().kern
	for _i: int in MAX_SCHRITTE:
		if kern.zustand() == KernZustand.NACHHOLEN:
			break
		_adapter.vorruecken(VERZUG_MS)
	assert_str(String(kern.zustand())).is_equal("nachholen")
	assert_int(_kais(zweiter)).is_equal(kais)
	_verstecken(zweiter)
	assert_int(_kais(zweiter)).is_equal(kais)
	await _schliessen(zweiter)

	var dritter: Host = await _neu_laden()
	await _uhr_weiter(dritter, 1)

	assert_int(_kais(dritter)).is_equal(kais + 1)
	assert_int(_kasse(dritter)).is_equal(kasse - _preis)
	assert_int(_spieler_kaeufe(dritter)).is_equal(1)
	assert_int(dritter.start_ergebnis().kern.fehler_wert()).is_equal(0)


# AC-3: KI-Kommandos belegen Log-Indizes, stehen aber nicht im Journal.
func test_spielerkommando_nach_einem_ki_kommando_wirkt_nach_dem_neuladen() -> void:
	var erster: Host = await _gegruendet()
	_hafen_waehlen(erster)
	var plaetze: Array[PackedByteArray] = _plaetze()
	await _ki_vorlauf(erster)
	var kais: int = _kais(erster)
	await _kai_kaufen(erster)
	await _uhr_weiter(erster, 1)
	assert_int(_kais(erster)).is_equal(kais + 1)
	assert_array(_plaetze()).override_failure_message("Platz gesichert").is_equal(plaetze)
	var kasse: int = _kasse(erster)
	var log_groesse: int = _log(erster).size()
	await _schliessen(erster)

	var zweiter: Host = await _neu_laden()
	await _uhr_weiter(zweiter, 1)

	assert_int(_kais(zweiter)).is_equal(kais + 1)
	assert_int(_kasse(zweiter)).is_equal(kasse)
	assert_int(_log(zweiter).size()).is_equal(log_groesse)


# AC-2 und AC-3 zusammen: Kauf, KI-Kommando, Kauf ohne Platz dazwischen. Beim zweiten Start rechnet die Wiedergabe die Lücke
# bis zum zweiten Kauf; genau dort entsteht ein Platz, während dieser Kauf noch wartet. Danach wirkt jeder Kauf einmal.
func test_platz_im_nachholen_nach_einer_ki_luecke_verliert_und_verdoppelt_nichts() -> void:
	var erster: Host = await _gegruendet()
	_hafen_waehlen(erster)
	var plaetze: Array[PackedByteArray] = _plaetze()
	var kais: int = _kais(erster)
	_uhr_s += 5
	await _kai_kaufen(erster)
	await _uhr_weiter(erster, 1)
	await _ki_vorlauf(erster)
	await _kai_kaufen(erster)
	await _uhr_weiter(erster, 1)
	assert_int(_kais(erster)).is_equal(kais + 2)
	assert_array(_plaetze()).override_failure_message("Platz gesichert").is_equal(plaetze)
	var kasse: int = _kasse(erster)
	var fehler: int = erster.start_ergebnis().kern.fehler_wert()
	await _schliessen(erster)

	var zweiter: Host = _hauptszene()
	var kern: Kern = zweiter.start_ergebnis().kern
	for _i: int in MAX_SCHRITTE:
		if kern.zustand() == KernZustand.NACHHOLEN:
			break
		_adapter.vorruecken(VERZUG_MS)
	assert_str(String(kern.zustand())).is_equal("nachholen")
	assert_int(_kais(zweiter)).is_equal(kais + 1)
	_verstecken(zweiter)
	await _schliessen(zweiter)

	var dritter: Host = await _neu_laden()
	await _uhr_weiter(dritter, 1)

	assert_int(_kais(dritter)).is_equal(kais + 2)
	assert_int(_kasse(dritter)).is_equal(kasse)
	# Das Log beginnt nach dem Laden bei log_beginn (GDD Regel 14); der zweite Kauf kam aus dem Journal dazu.
	assert_int(_spieler_kaeufe(dritter)).is_equal(1)
	assert_int(dritter.start_ergebnis().kern.fehler_wert()).is_equal(fehler)


# Prüfsumme je Abschnitt des Verlaufs, damit ein Fehlschlag den Abschnitt nennt; dazu E.
func _summen(host: Host) -> Dictionary:
	var summen: Dictionary = {"fehler": host.start_ergebnis().kern.fehler_wert()}
	for schreiber: AbschnittSchreiber in host.start_ergebnis().kern.abschnitte_schreiben():
		var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([schreiber] as Array[AbschnittSchreiber])
		summen[String(schreiber.schluessel)] = e.als_text()
	return summen


# Versteckt den Tab, lässt die Uhr [param sekunden] laufen und zeigt ihn wieder.
func _verstecken_und_zeigen(host: Host, sekunden: int) -> void:
	_verstecken(host)
	_uhr_s += sekunden
	host.start_ergebnis().kern.sichtbarkeit_setzen(true)
	await _uhr_weiter(host, 0)


# Lädt neu bis ins Nachholen und versteckt dort, [param anzahl] Mal nacheinander; liefert den Host danach geladen.
func _im_nachholen_verstecken(host: Host, anzahl: int) -> Host:
	for _i: int in anzahl:
		await _schliessen(host)
		_uhr_s += 60
		host = _hauptszene()
		# Ohne Bild: Der Kern rechnet noch nicht und bleibt im Nachholen.
		for _j: int in MAX_SCHRITTE:
			if host.start_ergebnis().kern.zustand() == KernZustand.NACHHOLEN:
				break
			_adapter.vorruecken(VERZUG_MS)
		assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("nachholen")
		_verstecken(host)
	return await _neu(host)


# Kauf, KI-Kommando, Kauf, danach weiter mit KI. [param zwischen] läuft zwischen KI-Kommando und zweitem Kauf,
# [param danach] nach ihm; beide liefern den Host, mit dem es weitergeht. Die Uhr läuft in jedem Lauf gleich weit.
func _kauf_ki_kauf(zwischen: Callable, danach: Callable) -> Dictionary:
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0
	var host: Host = await _gegruendet()
	_hafen_waehlen(host)
	_uhr_s += 5
	await _kai_kaufen(host)
	await _uhr_weiter(host, 1)
	await _ki_vorlauf(host)
	host = await zwischen.call(host)
	await _uhr_weiter(host, UNTERBRECHUNG_ENDE_S - _uhr_s)
	await _kai_kaufen(host)
	await _uhr_weiter(host, 1)
	host = await danach.call(host)
	await _uhr_weiter(host, NACHLAUF_ENDE_S - _uhr_s)
	var ergebnis: Dictionary = _summen(host)
	ergebnis["kaeufe"] = _kais(host)
	ergebnis["kasse"] = _kasse(host)
	await _schliessen(host)
	return ergebnis


# AC-7: Nach jeder Unterbrechung gleicht der Zustand Abschnitt für Abschnitt dem durchgehenden Lauf.
func test_pruefsumme_nach_unterbrechung_gleicht_dem_durchgehenden_lauf(fall: String, zwischen: Callable,
		danach: Callable, _test_parameters := [
		["neu laden nach dem zweiten Kauf", _weiter, _neu],
		["neu laden zwischen KI-Kommando und Kauf", _neu, _neu],
		["verstecken und zeigen nach dem Kauf", _weiter, _kurz_weg],
		["verstecken und zeigen zwischen KI-Kommando und Kauf, dann neu laden", _kurz_weg, _neu],
		["mehrfach im Nachholen verstecken", _weiter, _oft_im_nachholen],
		]) -> void:
	var durchgehend: Dictionary = await _kauf_ki_kauf(_weiter, _weiter)
	var unterbrochen: Dictionary = await _kauf_ki_kauf(zwischen, danach)
	assert_dict(unterbrochen).override_failure_message("%s:\n%s\n%s" % [fall, durchgehend, unterbrochen]) \
			.is_equal(durchgehend)


func _weiter(host: Host) -> Host:
	return host


# Lädt neu und beendet den Rückkehr-Lauf mit einem Tipp: Bis dahin rechnet der Kern nur bis `t_lauf` (GDD Regel 24).
func _neu(host: Host) -> Host:
	await _schliessen(host)
	var geladen: Host = await _neu_laden()
	geladen.start_ergebnis().zeitraffer._abnehmer.tipp()
	return geladen


func _kurz_weg(host: Host) -> Host:
	await _verstecken_und_zeigen(host, 30)
	await _verstecken_und_zeigen(host, 30)
	return host


func _oft_im_nachholen(host: Host) -> Host:
	return await _im_nachholen_verstecken(host, 3)


# Fehlt ein Spieler-Eintrag, füllt kein KI-Kommando seinen Log-Index: Die Wiedergabe endet dort. Der spätere Kauf wirkt
# nicht an falscher Stelle, und die Kasse bleibt unberührt.
func test_fehlender_spieler_eintrag_gilt_nicht_als_ki_luecke(mit_ki: bool, _test_parameters := [[false], [true]]) -> void:
	var erster: Host = await _gegruendet()
	_hafen_waehlen(erster)
	var kais: int = _kais(erster)
	var kasse: int = _kasse(erster)
	var journal: Dictionary = _adapter._stores[AdapterFormat.STORE_JOURNAL]
	var vorher: Array = journal.keys()
	_uhr_s += 5
	await _kai_kaufen(erster)
	await _uhr_weiter(erster, 1)
	var neue: Array = journal.keys().filter(func(k: String) -> bool: return not vorher.has(k))
	assert_array(neue).has_size(1)
	if mit_ki:
		await _ki_vorlauf(erster)
	await _kai_kaufen(erster)
	await _uhr_weiter(erster, 1)
	assert_int(_kais(erster)).is_equal(kais + 2)
	await _schliessen(erster)
	(_adapter._stores[AdapterFormat.STORE_JOURNAL] as Dictionary).erase(neue[0])

	var zweiter: Host = await _neu_laden()
	await _uhr_weiter(zweiter, 0)

	assert_int(_kais(zweiter)).is_equal(kais)
	assert_int(_kasse(zweiter)).is_equal(kasse)
	assert_int(_spieler_kaeufe(zweiter)).is_equal(0)
	assert_int(zweiter.start_ergebnis().kern.wiedergabe_abbruch()).is_greater_equal(1)


# Story simulationskern/077: Eine Live-Scheibe endet am Budget, während ein KI-Zug der laufenden Sekunde noch offen ist, und
# der Spieler greift vor dem nächsten Bild zum ersten Mal ein. Ein Probelauf derselben Welt nennt die Sekunde des Zugs.
func test_erster_eingriff_bei_offenem_ki_zug_wirkt_nach_dem_neuladen() -> void:
	# Arrange
	var probe: Host = await _gegruendet()
	await _ki_vorlauf(probe)
	var zug_s: int = (_log(probe)[0] as LogEintrag).zeit
	await _schliessen(probe)
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0
	var erster: Host = await _gegruendet()
	_hafen_waehlen(erster)
	var kern: Kern = erster.start_ergebnis().kern
	while _uhr_s < zug_s - 1:
		_uhr_s = mini(_uhr_s + KI_SCHRITT_S, zug_s - 1)
		for _bilder: int in MAX_SCHRITTE:
			kern.bild()
			if not kern.arbeit_offen():
				break
	await _uhr_weiter(erster, 0)
	assert_int(_log(erster).size()).is_equal(0)
	# Ein früheres Ereignis derselben Sekunde hat die Spielzeit schon weitergestellt, dann endete die Scheibe.
	_uhr_s = zug_s
	kern._spielzeit.vorruecken_auf(zug_s)
	var offen: Ereignis = kern._schlange.vorschau()
	assert_int(offen.zeit).is_equal(zug_s)
	assert_str(String(offen.art)).is_equal(String(KiReederei.EREIGNIS_ZUG))
	assert_str(String(kern.zustand())).is_equal("live")
	var kais: int = _kais(erster)
	var kauf: Kommando = _kauf_kommando(erster)
	kauf.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = 1

	# Act
	var antwort: PruefErgebnis = kern.zwischenstand_ablauf().senden(kauf, _uhr_s)
	assert_bool(antwort.offen).override_failure_message(String(antwort.grund)).is_true()
	await _uhr_weiter(erster, 1)
	assert_int(_kais(erster)).is_equal(kais + 1)
	var kasse: int = _kasse(erster)
	var log_groesse: int = _log(erster).size()
	assert_int(log_groesse).is_greater(1)
	await _schliessen(erster)
	var zweiter: Host = await _neu_laden()
	await _uhr_weiter(zweiter, 0)

	# Assert
	assert_int(zweiter.start_ergebnis().kern.wiedergabe_abbruch()).is_equal(-1)
	assert_int(_kais(zweiter)).is_equal(kais + 1)
	assert_int(_kasse(zweiter)).is_equal(kasse)
	assert_int(_log(zweiter).size()).is_equal(log_groesse)
