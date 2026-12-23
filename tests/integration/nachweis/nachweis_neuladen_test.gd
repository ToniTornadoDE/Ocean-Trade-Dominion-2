## Nachweis Story 023 (GDD AC-53, ADR-0015 Lücke 4): Der Tab schließt, während ein Kontrollverlauf rechnet. Echter Host, echter
## Kern, echtes Platzformat; nur Speicher ([FakeAdapter]) und Uhren sind ersetzt. Ein Abbruch heißt hier: Die Versuchsmarke ist
## bestätigt, der Host verschwindet vor dem nächsten Bild und damit vor dem Ergebnis.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
const ABWESEND_S: int = 48 * 3600
const VIEWPORT: Vector2i = Vector2i(390, 844)
const MAX_SCHRITTE: int = 60
const MAX_SCHEIBEN: int = 20_000
const LOG_MAX: int = 1_000_000
const SEED_BYTES: PackedByteArray = [1, 2, 3, 4]
const VERSUCHE_MAX: int = 3
const Z := NachweisZustand.Wert
## Auftrags-IDs der Eingriffe dieses Tests in den Speicher, weit über denen des Spiels.
const EIGENER_AUFTRAG: int = 1_000_000


## Speicher, in dem auf Wunsch kein Platz mehr ankommt, alles andere (Marke, Journal, Zwischenstand) aber schon: Der Tab
## schließt vor dem nächsten Platz.
class PlatzSperreAdapter extends FakeAdapter:
	var plaetze_gesperrt: bool = false

	func schreiben(auftrag_id: int, store: StringName, schluessel: PackedByteArray, daten: PackedByteArray,
			generation: int) -> void:
		if plaetze_gesperrt and store == AdapterFormat.STORE_PLAETZE and schluessel.size() == 1:
			plan_setzen(auftrag_id, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))
		super.schreiben(auftrag_id, store, schluessel, daten, generation)


class FesteUhr extends UhrPort:
	func jetzt_s() -> int:
		return UHR_START_S


var _adapter: PlatzSperreAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _kasse_ohne_neuladen: int = 0
var _max_fps_vorher: int = 0
var _groesse_vorher: Vector2i = Vector2i.ZERO


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_groesse_vorher = get_tree().root.size
	get_tree().root.size = VIEWPORT
	_adapter = PlatzSperreAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0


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
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		# Fester Stand: Fristen und Lücken-Erkennung hängen nicht an der Last des Rechners.
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.tag_quelle = func(_name: StringName) -> bool: return false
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


func _bis_live(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
		await _bild()
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")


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


func _nachweis(host: Host) -> Nachweis:
	return host.start_ergebnis().kern.get(&"_nachweis") as Nachweis


# Setzt die Schiffszahl der ersten Spielerlinie auf 0 und wartet auf die Annahme; liefert den Log-Eintrag.
func _schiffszahl_null(host: Host) -> LogEintrag:
	return await _schiffszahl(host, 0)


# Wie [method _schiffszahl_null] mit beliebiger Zahl; liefert den neuesten Eintrag dieser Art.
func _schiffszahl(host: Host, soll: int) -> LogEintrag:
	var kern: Kern = host.start_ergebnis().kern
	var netz: LiniennetzLesesicht = kern.lesesicht_register().sicht(&"liniennetz") as LiniennetzLesesicht
	var k: Kommando = Kommando.new()
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.art = SchiffeApi.ART_SCHIFFSZAHL_SETZEN
	k.nutzdaten = {SchiffeApi.NUTZ_SOLL: soll, KommandoDienst.NUTZ_EINGRIFF: 1}
	for l: LiniennetzLesesicht.LinienSicht in netz.linien():
		if l.besitzer == KommandoDienst.BESITZER_SPIELER:
			k.nutzdaten[SchiffeApi.NUTZ_LINIE] = l.quelle
			break
	var vorher: int = _eintraege(kern, k.art).size()
	kern.zwischenstand_ablauf().senden(k, _uhr_s)
	for _i: int in MAX_SCHRITTE:
		var liste: Array[LogEintrag] = _eintraege(kern, k.art)
		if liste.size() > vorher:
			return liste.back()
		await _bild()
	return null


func _eintraege(kern: Kern, art: StringName) -> Array[LogEintrag]:
	var liste: Array[LogEintrag] = []
	for le: LogEintrag in kern.lesesicht_register().log_lesen(0, LOG_MAX):
		if le.art == art:
			liste.append(le)
	return liste


func _kasse(host: Host) -> int:
	var sicht: WirtschaftLesesicht = host.start_ergebnis().kern.lesesicht_register().sicht(&"wirtschaft") as WirtschaftLesesicht
	return sicht.kasse_von(KommandoDienst.BESITZER_SPIELER)


# Rechnet ohne Antworten des Speichers, bis das Fenster seinen Hauptwert hat: Ein neuer Versuch kann so nicht beginnen.
func _bis_fensterende_ohne_speicher(host: Host, t_z: int) -> void:
	for _i: int in MAX_SCHEIBEN:
		var f: NachweisFenster = _nachweis(host).fenster_zu(t_z)
		if f != null and f.ist_gesichert():
			return
		host.start_ergebnis().kern.bild()


# Rechnet, bis die Marke von Versuch [param versuch] bestätigt ist; der Verlauf selbst liefe erst im nächsten Bild.
func _bis_versuch(host: Host, t_z: int, eingriff: int, versuch: int) -> void:
	var kern: Kern = host.start_ergebnis().kern
	for _i: int in MAX_SCHEIBEN:
		_adapter.vorruecken(VERZUG_MS)
		var auftrag: KontrollAuftrag = kern.kontroll_verwaltung().auftrag_finden(t_z, eingriff)
		if auftrag != null and auftrag.versuche >= versuch:
			assert_int(auftrag.versuche).is_equal(versuch)
			assert_str(String(auftrag.status)).is_equal("offen")
			return
		kern.bild()
	fail("Versuch %d begann nicht" % versuch)


func _fertig_rechnen(host: Host) -> void:
	var kern: Kern = host.start_ergebnis().kern
	for _i: int in MAX_SCHEIBEN:
		_adapter.vorruecken(VERZUG_MS)
		kern.bild()
		if kern.zustand() == KernZustand.LIVE and kern.spielzeit_s() == _uhr_s and not kern.arbeit_offen():
			return
	fail("Rechnen endete nicht")


func _platz_schreiben(host: Host) -> void:
	host.start_ergebnis().kern.sichtbarkeit_setzen(false)
	for _i: int in MAX_SCHRITTE:
		_adapter.vorruecken(VERZUG_MS)


# Schiffszahl einer Linie auf 0 (senkt den Erlös), danach ein Platz mit offenem Fenster. Liefert [host, t_z, eingriff_id].
func _eingriff_mit_platz() -> Array:
	var host: Host = await _gegruendet()
	var le: LogEintrag = await _schiffszahl_null(host)
	await _bild()
	_uhr_s += 1
	await _bild()
	_platz_schreiben(host)
	host.start_ergebnis().kern.sichtbarkeit_setzen(true)
	return [host, le.zeit, le.eingriff_id]


# Neu laden, ohne dass der Kern nach dem Aufbau schon rechnet oder der Speicher einen neuen Versuch bestätigt.
func _host_nach_neuladen() -> Host:
	var host: Host = _hauptszene()
	for _i: int in MAX_SCHRITTE:
		if host.start_ergebnis() != null and host.start_ergebnis().kern != null \
				and host.start_ergebnis().kern.kontroll_verwaltung() != null \
				and _nachweis(host).fensterdaten_lesen() != null:
			break
		await _bild()
	assert_str(String(host.start_ergebnis().kern.lade_grund())).is_empty()
	return host


func _zustand(host: Host, eingriff: int) -> int:
	return _nachweis(host).eintrag_zustand(eingriff)


func _versuche(host: Host, t_z: int, eingriff: int) -> int:
	return host.start_ergebnis().kern.kontroll_verwaltung().auftrag_finden(t_z, eingriff).versuche


# Schließt den Tab mitten in Versuch 1. Mit [param platz_vor_fensterende] kennt der letzte Platz das Fensterende nicht.
func _abgebrochen(platz_vor_fensterende: bool) -> Array:
	var k: Array = await _eingriff_mit_platz()
	var host: Host = k[0]
	_adapter.plaetze_gesperrt = platz_vor_fensterende
	_uhr_s += host.start_ergebnis().fenster_max_s + 1
	_bis_versuch(host, k[1], k[2], 1)
	await _schliessen(host)
	_adapter.plaetze_gesperrt = false
	return k


# Ergebnis desselben Eingriffs in einer gleichen Welt, ohne den Tab je zu schließen.
func _ergebnis_ohne_neuladen() -> int:
	_adapter = PlatzSperreAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	var k: Array = await _eingriff_mit_platz()
	var host: Host = k[0]
	_uhr_s += host.start_ergebnis().fenster_max_s + 1
	_fertig_rechnen(host)
	var e: NachweisEintrag = _nachweis(host).eintrag_finden(k[2])
	assert_bool(e.fertig).is_true()
	assert_str(String(e.grund)).is_empty()
	# Ungleich 0, sonst bewiese der Vergleich nichts.
	assert_int(e.ergebnis).is_less(0)
	_kasse_ohne_neuladen = _kasse(host)
	return e.ergebnis


func _speicher_warten() -> void:
	for _i: int in MAX_SCHRITTE:
		_adapter.vorruecken(VERZUG_MS)


# Ändert den Abschnitt `fenster` beider Plätze und schreibt sie mit gültiger Prüfsumme zurück.
func _fenster_im_platz_aendern(aendern: Callable) -> void:
	for name: String in ["A", "B"]:
		var platz: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(StringName(name),
				_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer()))
		if platz == null:
			continue
		var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
		kopf.schema_version = platz.schema_version
		kopf.regeldaten_version = platz.regeldaten_version
		kopf.generation = platz.generation
		kopf.journal_basis = platz.journal_basis
		kopf.sicherungsnummer = platz.sicherungsnummer
		kopf.spielzeit = platz.spielzeit
		kopf.gruendungszeit = platz.gruendungszeit
		var roh: Dictionary = AbschnittMigration._zerlegen(platz.bytes)
		var abschnitte: Dictionary = {}
		for schluessel: StringName in roh:
			abschnitte[String(schluessel)] = PlatzFormat.Abschnitt.new(roh[schluessel].version, roh[schluessel].wert)
		aendern.call(abschnitte)
		var gebaut: PlatzFormat.Ergebnis = PlatzFormat.bauen(kopf, abschnitte, FesteUhr.new())
		assert_bool(gebaut.ok).is_true()
		_adapter.schreiben(EIGENER_AUFTRAG, AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer(), gebaut.bytes, platz.generation)
	_speicher_warten()


# Macht den Zwischenstand des Fensters [param t_z] nach ADR-0015 Regel 4 oder 7 unbrauchbar.
func _unbrauchbar_machen(fall: String, t_z: int) -> void:
	var datensatz: PackedByteArray = ZwischenstandSchreiber.schluessel_fuer(t_z).to_utf8_buffer()
	var bytes: PackedByteArray = _adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, datensatz)
	assert_int(bytes.size()).is_greater(PlatzFormat.KOPF_BYTES)
	match fall:
		"fehlt":
			_adapter.loeschen(EIGENER_AUFTRAG, AdapterFormat.STORE_PLAETZE, datensatz, LOG_MAX)
			_speicher_warten()
		"beschaedigt":
			bytes[bytes.size() - 1] ^= 0xFF
			_adapter.schreiben(EIGENER_AUFTRAG, AdapterFormat.STORE_PLAETZE, datensatz, bytes, LOG_MAX)
			_speicher_warten()
		"abdruck_weicht_ab":
			_fenster_im_platz_aendern(func(a: Dictionary) -> void:
				var z: Array = a["fenster"].inhalt["kontrolle"]["zwischenstaende"][0]
				z[2] = (z[2] as int) ^ 1)
		"log_gekuerzt":
			_fenster_im_platz_aendern(func(a: Dictionary) -> void:
				var beginn: int = KernAbschnitt.lesen(a["kern"].inhalt as Array).log_beginn
				a["fenster"].inhalt["kontrolle"]["zwischenstaende"][0][1] = beginn - 1)
		"platz_version_2":
			_fenster_im_platz_aendern(func(a: Dictionary) -> void:
				(a["fenster"].inhalt as Dictionary).erase("kontrolle")
				a["fenster"].version = 2)


# AC-1. Der letzte Platz kennt das Fensterende schon (false) oder noch nicht (true); „gestartet“ steht in keinem von beiden,
# der Zustand kommt aus der Versuchsmarke. Danach startet Versuch 2 ab dem Zwischenstand mit demselben Ergebnis.
func test_ac1_tab_vor_dem_naechsten_platz_geschlossen(platz_vor_fensterende: bool,
		_test_parameters := [[false], [true]]) -> void:
	var k: Array = await _abgebrochen(platz_vor_fensterende)
	var t_z: int = k[1]
	var id: int = k[2]

	var host: Host = await _host_nach_neuladen()
	assert_bool(_nachweis(host).fenster_zu(t_z).ist_gesichert()).is_equal(not platz_vor_fensterende)
	_bis_fensterende_ohne_speicher(host, t_z)

	assert_int(_versuche(host, t_z, id)).is_equal(1)
	assert_int(_zustand(host, id)).is_equal(Z.WIRD_GERECHNET)
	assert_bool(_nachweis(host).fenster_freigegeben(t_z)).is_false()
	_bis_versuch(host, t_z, id, 2)
	_fertig_rechnen(host)
	var e: NachweisEintrag = _nachweis(host).eintrag_finden(id)
	assert_bool(e.fertig).is_true()
	assert_str(String(e.grund)).is_empty()
	var ergebnis: int = e.ergebnis
	await _schliessen(host)
	assert_int(ergebnis).is_equal(await _ergebnis_ohne_neuladen())


# AC-1. „gestartet“ steht schon im Platz: Nach dem ersten Neuladen schreibt das Verstecken einen Platz, dann schließt der Tab.
func test_ac1_gestartet_steht_schon_im_platz() -> void:
	var k: Array = await _abgebrochen(false)
	var t_z: int = k[1]
	var id: int = k[2]
	var host: Host = await _host_nach_neuladen()
	_platz_schreiben(host)
	await _schliessen(host)
	# Ohne Marke und mit Zähler 0 im Platz bleiben allein die Fensterdaten des Nachweises.
	_adapter.loeschen(EIGENER_AUFTRAG, AdapterFormat.STORE_KLEIN,
			ZwischenstandSchreiber.SCHLUESSEL_MARKE.to_utf8_buffer(), LOG_MAX)
	_fenster_im_platz_aendern(func(a: Dictionary) -> void:
		for auftrag: Array in a["fenster"].inhalt["kontrolle"]["auftraege"]:
			auftrag[2] = 0)

	host = await _host_nach_neuladen()

	assert_int(_versuche(host, t_z, id)).is_equal(0)
	assert_int(_zustand(host, id)).is_equal(Z.WIRD_GERECHNET)
	_fertig_rechnen(host)
	assert_str(String(_nachweis(host).eintrag_finden(id).grund)).is_empty()


# AC-2. Drei Versuche, drei geschlossene Tabs: Beim nächsten Laden endet der Auftrag, und das Fenster ist freigegeben.
func test_ac2_drei_abgebrochene_versuche_ergeben_versuche_erschoepft() -> void:
	var k: Array = await _abgebrochen(false)
	var t_z: int = k[1]
	var id: int = k[2]
	for versuch: int in range(2, VERSUCHE_MAX + 1):
		var host: Host = await _host_nach_neuladen()
		assert_int(_zustand(host, id)).is_equal(Z.WIRD_GERECHNET)
		_bis_versuch(host, t_z, id, versuch)
		await _schliessen(host)

	var letzter: Host = await _host_nach_neuladen()
	_fertig_rechnen(letzter)

	var e: NachweisEintrag = _nachweis(letzter).eintrag_finden(id)
	assert_str(String(e.grund)).is_equal(String(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT))
	assert_int(_versuche(letzter, t_z, id)).is_equal(VERSUCHE_MAX)
	assert_bool(_nachweis(letzter).fenster_freigegeben(t_z)).is_true()
	assert_int(_zustand(letzter, id)).is_equal(Z.BEREIT)


# AC-2 ohne Platz: Zwischen Eingriff und Absturz entsteht nie ein Platz. Der geladene Platz kennt den Auftrag nicht, erst die
# Wiedergabe des Journals legt ihn an; die Versuchsmarke zählt auch dann weiter. Nach drei Versuchen und vier Neustarts ist Schluss.
func test_ac2_versuche_erschoepft_ohne_platz_seit_dem_eingriff() -> void:
	var host: Host = await _gegruendet()
	_adapter.plaetze_gesperrt = true
	var le: LogEintrag = await _schiffszahl_null(host)
	var t_z: int = le.zeit
	var id: int = le.eingriff_id
	_speicher_warten()
	_uhr_s += host.start_ergebnis().fenster_max_s + 2
	_bis_versuch(host, t_z, id, 1)
	await _schliessen(host)
	for versuch: int in range(2, VERSUCHE_MAX + 1):
		host = await _host_nach_neuladen()
		_bis_fensterende_ohne_speicher(host, t_z)
		assert_int(_versuche(host, t_z, id)).is_equal(versuch - 1)
		assert_int(_zustand(host, id)).is_equal(Z.WIRD_GERECHNET)
		_bis_versuch(host, t_z, id, versuch)
		await _schliessen(host)

	for _neustart: int in 2:
		host = await _host_nach_neuladen()
		_fertig_rechnen(host)
		var e: NachweisEintrag = _nachweis(host).eintrag_finden(id)
		assert_str(String(e.grund)).is_equal(String(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT))
		assert_int(_versuche(host, t_z, id)).is_equal(VERSUCHE_MAX)
		assert_bool(_nachweis(host).fenster_freigegeben(t_z)).is_true()
		await _schliessen(host)


func _marke_lesen() -> PackedByteArray:
	return _adapter.wert_lesen(AdapterFormat.STORE_KLEIN, ZwischenstandSchreiber.SCHLUESSEL_MARKE.to_utf8_buffer())


# Summe aller Versuche der offenen und beendeten Aufträge des Fensters [param t_z].
func _versuche_im_fenster(host: Host, t_z: int, ids: Array[int]) -> int:
	var summe: int = 0
	for id: int in ids:
		var a: KontrollAuftrag = host.start_ergebnis().kern.kontroll_verwaltung().auftrag_finden(t_z, id)
		summe += a.versuche if a != null else 0
	return summe


# Rechnet, bis irgendein Versuch bestätigt ist (true: jetzt stürzt der Tab ab) oder nichts mehr zu rechnen ist (false).
func _bis_naechster_versuch(host: Host, t_z: int, ids: Array[int]) -> bool:
	var kern: Kern = host.start_ergebnis().kern
	_bis_fensterende_ohne_speicher(host, t_z)
	var vorher: int = _versuche_im_fenster(host, t_z, ids)
	for _i: int in MAX_SCHEIBEN:
		_adapter.vorruecken(VERZUG_MS)
		if _versuche_im_fenster(host, t_z, ids) > vorher:
			return true
		kern.bild()
		if kern.zustand() == KernZustand.LIVE and kern.spielzeit_s() == _uhr_s and not kern.arbeit_offen():
			return false
	fail("Weder Versuch noch Ende")
	return false


# Nachtrag 2026-12-23 (ADR-0015 Regel 3): Stürzt der Tab bei jedem Vergleich des Fensters ab und entsteht dazwischen nie ein
# Platz, ist nach je drei Versuchen Schluss. Früher zählte die eine Marke den ersten Auftrag wieder von vorn, ohne Ende.
func test_jeder_vergleich_stuerzt_ab_und_das_spiel_kommt_trotzdem_zur_ruhe() -> void:
	var host: Host = await _gegruendet()
	_adapter.plaetze_gesperrt = true
	var erster: LogEintrag = await _schiffszahl_null(host)
	var zweiter: LogEintrag = await _schiffszahl(host, 1)
	var t_z: int = erster.zeit
	var ids: Array[int] = [erster.eingriff_id, zweiter.eingriff_id, Kennungen.KEIN_EINGRIFF]
	_speicher_warten()
	_uhr_s += host.start_ergebnis().fenster_max_s + 2
	var abstuerze: int = 0
	while abstuerze <= VERSUCHE_MAX * ids.size() and _bis_naechster_versuch(host, t_z, ids):
		abstuerze += 1
		await _schliessen(host)
		host = await _host_nach_neuladen()

	assert_int(abstuerze).is_equal(VERSUCHE_MAX * ids.size())
	for id: int in [erster.eingriff_id, zweiter.eingriff_id]:
		assert_str(String(_nachweis(host).eintrag_finden(id).grund)) \
				.is_equal(String(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT))
	assert_bool(_nachweis(host).fenster_freigegeben(t_z)).is_true()
	assert_int(_marke_lesen().size()).is_equal(24 * ids.size())


# Ein Spielstand von vor dem Nachtrag trägt eine Marke mit 24 Byte. Er lädt ohne Migration und ohne Verlust: Der Zähler gilt
# weiter, und Welt und Vergleich enden wie ohne Neuladen.
func test_spielstand_mit_alter_marke_laedt_ohne_verlust() -> void:
	var k: Array = await _abgebrochen(false)
	var t_z: int = k[1]
	var id: int = k[2]
	var alt: PackedByteArray = PackedByteArray()
	alt.resize(24)
	for i: int in 3:
		var wert: int = [t_z, id, 2][i]
		for b: int in 8:
			alt[8 * i + b] = (wert >> (8 * (7 - b))) & 0xFF
	_adapter.schreiben(EIGENER_AUFTRAG, AdapterFormat.STORE_KLEIN, ZwischenstandSchreiber.SCHLUESSEL_MARKE.to_utf8_buffer(),
			alt, LOG_MAX)
	_speicher_warten()
	assert_array(_marke_lesen()).is_equal(alt)

	var host: Host = await _host_nach_neuladen()

	assert_int(_versuche(host, t_z, id)).is_equal(2)
	assert_int(_zustand(host, id)).is_equal(Z.WIRD_GERECHNET)
	_fertig_rechnen(host)
	var e: NachweisEintrag = _nachweis(host).eintrag_finden(id)
	assert_str(String(e.grund)).is_empty()
	assert_int(_versuche(host, t_z, id)).is_equal(3)
	var ergebnis: int = e.ergebnis
	var kasse: int = _kasse(host)
	await _schliessen(host)
	assert_int(ergebnis).is_equal(await _ergebnis_ohne_neuladen())
	assert_int(kasse).is_equal(_kasse_ohne_neuladen)


# AC-3. Jeder Fall aus ADR-0015 Regel 4 und der Platz der Version 2; den gültigen Datensatz prüft AC-1 mit demselben Aufbau.
func test_ac3_zwischenstand_fehlt_bei_unbrauchbarem_datensatz(fall: String, _test_parameters := [["fehlt"], ["beschaedigt"],
		["abdruck_weicht_ab"], ["log_gekuerzt"], ["platz_version_2"]]) -> void:
	var k: Array = await _abgebrochen(false)
	_unbrauchbar_machen(fall, k[1])

	var host: Host = await _host_nach_neuladen()
	_fertig_rechnen(host)

	_zwischenstand_fehlt_pruefen(host, k[1], k[2])


func _importieren(host: Host, block: PackedByteArray) -> void:
	var weg: HostImport = host.start_ergebnis().import
	var ergebnisse: Array[StringName] = []
	weg.ersetzt.connect(func(e: StringName) -> void: ergebnisse.append(e))
	assert_int(weg.ersetzen(weg.pruefen(block))).is_greater_equal(0)
	_speicher_warten()
	assert_array(ergebnisse).is_equal([&"ok"])


# AC-3, Regel 7: Der Export trägt keine Zwischenstände. Auf einem anderen Gerät fehlt der Ausgangsstand.
func test_ac3_import_auf_anderem_geraet_ergibt_zwischenstand_fehlt() -> void:
	var k: Array = await _abgebrochen(false)
	var host: Host = await _host_nach_neuladen()
	var block: PackedByteArray = host.start_ergebnis().spielstand_ablauf.export_block()
	await _schliessen(host)
	_adapter = PlatzSperreAdapter.new()
	_adapter.ist_app = true
	host = _hauptszene()
	await _bild()
	_importieren(host, block)
	await _schliessen(host)

	host = await _host_nach_neuladen()
	_fertig_rechnen(host)

	_zwischenstand_fehlt_pruefen(host, k[1], k[2])


# AC-3 „nur“: Auf demselben Gerät liegt der Datensatz noch, und sein Abdruck passt zum importierten Platz. Der Vergleich
# rechnet dann aus dem richtigen Ausgangsstand und endet mit einem Ergebnis.
func test_ac3_import_auf_demselben_geraet_behaelt_das_ergebnis() -> void:
	var k: Array = await _abgebrochen(false)
	var host: Host = await _host_nach_neuladen()
	var block: PackedByteArray = host.start_ergebnis().spielstand_ablauf.export_block()
	# Ein weiterer Platz: Ein bytegleicher Block gälte als „Schon geladen“.
	_platz_schreiben(host)
	_importieren(host, block)
	await _schliessen(host)

	host = await _host_nach_neuladen()
	_fertig_rechnen(host)

	var e: NachweisEintrag = _nachweis(host).eintrag_finden(k[2])
	assert_str(String(e.grund)).is_empty()
	assert_bool(e.fertig).is_true()
	var ergebnis: int = e.ergebnis
	await _schliessen(host)
	assert_int(ergebnis).is_equal(await _ergebnis_ohne_neuladen())


func _zwischenstand_fehlt_pruefen(host: Host, t_z: int, eingriff: int) -> void:
	var e: NachweisEintrag = _nachweis(host).eintrag_finden(eingriff)
	assert_object(e).is_not_null()
	if e == null:
		return
	assert_str(String(e.grund)).is_equal(String(NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT))
	assert_bool(_nachweis(host).fenster_freigegeben(t_z)).is_true()


# Neuladen im offenen Fenster, danach ein zweiter Eingriff im selben Fenster: Der Verlauf ohne alle (ID 0) wird erst mit dem
# zweiten Platz fällig und muss den ersten Eingriff aus der Zeit vor dem Neuladen mitzählen. Sonst wartet der Nachweis bis
# zum nächsten Laden auf „Wird gerechnet“.
func test_zweiter_eingriff_nach_neuladen_im_offenen_fenster_wird_bereit() -> void:
	var k: Array = await _eingriff_mit_platz()
	var t_z: int = k[1]
	await _schliessen(k[0])
	var host: Host = await _host_nach_neuladen()
	await _bis_live(host)

	var zweiter: LogEintrag = await _schiffszahl(host, 1)

	assert_object(zweiter).is_not_null()
	assert_int(_nachweis(host).eintrag_finden(zweiter.eingriff_id).t_z).is_equal(t_z)
	assert_object(host.start_ergebnis().kern.kontroll_verwaltung().auftrag_finden(t_z, Kennungen.KEIN_EINGRIFF)).is_not_null()
	_uhr_s += host.start_ergebnis().fenster_max_s + 1
	_fertig_rechnen(host)
	assert_bool(_nachweis(host).fenster_freigegeben(t_z)).is_true()
	for id: int in [k[2], zweiter.eingriff_id]:
		assert_int(_zustand(host, id)).is_equal(Z.BEREIT)
		assert_str(String(_nachweis(host).eintrag_finden(id).grund)).is_empty()
