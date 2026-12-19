## Web-Testbau des Spielstands mit echtem Kern gegen den echten [IdbAdapter] (Spielstand-Story 036,
## GDD AC-38 Rest, AC-21 und AC-44). Erreichbar im Preset `Testbau` über `?szene=spielstand_kern`.
## Der Kern entsteht wie in Story 035 aus [SzFabrik] mit Testsystemen, aber mit
## `KernEinstellungen.testbau = true`; er schreibt über einen [TabPort] in den einen [IdbAdapter] der Seite
## (die Brücke kennt nur einen Antwort-Callback). Mehrere Kerne teilen ihn und haben je einen eigenen
## ID-Bereich ([constant ID_VERSATZ]). Eine zweite Seite ist deshalb nicht nötig.
## Prüfungen (je eine Konsolenzeile `SPIELSTAND_WEB: PRUEFUNG <name> - BESTANDEN|DURCHGEFALLEN`):
## - `ac21_haengt`: Ein Platzschreiben, dessen Antwort nie kommt (das Testskript hält die Antwort
##   der Brücke zurück, siehe `_js_antwort_haken`), ergibt nach `platz_frist_ms` „nicht gesichert“; der Kern rechnet weiter, das Protokoll zeigt
##   genau eine Platztransaktion, und ein Spielerkommando steht im Journal.
## - `ac21_bestaetigt`: Endet die alte Transaktion mit oncomplete, endet „nicht gesichert“, der Platz lädt als gültig.
## - `ac21_gescheitert_gleicher_platz`: Meldet der Haken stattdessen `gescheitert` (Godot-Seite von „onabort“), bleibt
##   „nicht gesichert“, und der nächste Versuch schreibt denselben Platz. Die Daten der Transaktion sind dabei schon
##   committet; ein echtes `onabort` belegt `ac16_abbruch` aus Story 029.
## - `ac44_platz`, `ac44_journal`, `ac44_zuletzt_aktiv`: Tab 1 (Generation 5) schreibt nach Tab 2 (Generation 6)
##   einen Platz, einen Journal-Eintrag beziehungsweise `zuletzt_aktiv`; die Transaktion bricht ohne Schreiben ab,
##   Tab 1 ist Gesperrt „woanders geöffnet“, Stores bytegleich zum Stand davor, `klein` nur mit den Einträgen von Tab 2.
## Geprüft ist die Godot-Seite von AC-21 (Frist, „nicht gesichert“, Kern rechnet, kein zweites Platzschreiben, Journal
## läuft); der IDB-Teil (überlappende Transaktionen nacheinander) ist nicht geprüft.
## Achtung: Die Szene löscht `otd_spielstand` auf ihrem Origin und gehört nur auf den Testbau-Origin.
## Zeilen: `SPIELSTAND_WEB: PRUEFUNG ...`, `SPIELSTAND_WEB: DETAIL ...`, am Ende `SPIELSTAND_WEB: ENDE ...`.
extends Control

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const ART: StringName = TestSystemKommandos.ART_B
## Platzfrist in ms (wie Story 035).
const FRIST_MS: int = 5000
const ZULETZT_AKTIV: StringName = &"zuletzt_aktiv"
const WERT_TAB_ZWEI: int = 4242
## Abstand der Auftrags-IDs je Kern auf dem geteilten Adapter.
const ID_VERSATZ: int = 1000
## Auftrags-IDs der direkten Aufrufe dieser Szene und der Pipelines.
const ID_DIREKT: int = 900000
const ID_PIPELINE: int = 500000
const DB_NAME: String = "otd_spielstand"
const WARTE_SEKUNDEN: float = 15.0
## Namen der Prüfungen in Reihenfolge der Konsolenausgabe.
const PRUEFUNGEN: Array[String] = ["ac21_haengt", "ac21_bestaetigt", "ac21_gescheitert_gleicher_platz", "ac44_platz", "ac44_journal",
		"ac44_zuletzt_aktiv"]

@onready var _anzeige: Label = %Anzeige

var _adapter: IdbAdapter = null
var _direkt: int = ID_DIREKT
var _pipelines: int = 0
## Auftrags-ID -> [ergebnis: String, daten: PackedByteArray].
var _antworten: Dictionary = {}
var _ergebnis: Dictionary = {}
var _zeilen: PackedStringArray = []
## Zeitüberschreitungen und Lesefehler seit der letzten Meldung; `_melde` macht daraus einen Befund.
var _probleme: PackedStringArray = []


## Port eines Kerns: Platz, Journal und kleiner Eintrag laufen mit der Generation des Kerns in den Adapter.
class TabPort extends SpeicherPort:
	var schreiber: PlatzSchreiber
	var journal: Journal
	var adapter: SpeicherAdapter
	var zaehler: AuftragsZaehler
	var tab_generation: int = 1
	var versionen: Dictionary = {}
	var log_ende: int = -1
	var lade_ergebnis: LadeErgebnis = null
	var _klein_ids: Dictionary = {}

	func laden_starten(_regeln: Regeldaten) -> void:
		geladen.emit(lade_ergebnis)

	func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
		var platz: Dictionary = {}
		for schluessel: Variant in abschnitte.keys():
			platz[schluessel] = PlatzFormat.Abschnitt.new(versionen.get(String(schluessel), 1), abschnitte[schluessel])
		return schreiber.schreiben(platz, kopf, log_ende)

	func journal_anhaengen(log_index: int, kommando: Kommando) -> int:
		return journal.anhaengen(log_index, kommando)

	# Das Kürzen nach Regel 9 läuft im Journal selbst (`Journal._kuerzen_versuchen`), nicht über den Port.
	func journal_kuerzen(_log_ende: int) -> int:
		return 0

	func klein_schreiben(schluessel: StringName, wert: int) -> int:
		var id: int = zaehler.naechste()
		_klein_ids[id] = true
		adapter.schreiben(id, AdapterFormat.STORE_KLEIN, AdapterFormat.text_schluessel(String(schluessel)),
				AdapterFormat.int_zu_bytes(wert), tab_generation)
		return id

	func schreibt() -> bool:
		return schreiber.schreibt()

	func generation() -> int:
		return tab_generation

	func welt_anlegen(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 7

	func auf_fertig(id: int, ergebnis: StringName, _daten: PackedByteArray) -> void:
		if _klein_ids.has(id):
			_klein_ids.erase(id)
			geschrieben.emit(id, ergebnis)


## Fachabschnitt-Sicht auf ein Fachsystem für Schritt 5 der Ladepipeline; die Migration ist die Identität.
class ModulAbschnitt extends AbschnittMigration.Fachabschnitt:
	var _modul: Fachsystem

	func _init(modul: Fachsystem) -> void:
		_modul = modul

	func schluessel() -> StringName:
		return _modul.schluessel()

	func version() -> int:
		return _modul.version()

	func migrieren(_von_version: int, wert: Variant) -> Variant:
		return wert


## Ein Kern mit Uhr, Spielstand und Port.
class Lauf extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var spielstand: Spielstand
	var port: TabPort


func _ready() -> void:
	_zeige("Web-Testbau Spielstand mit Kern (Story 036)")
	if not OS.has_feature("web"):
		print("SPIELSTAND_WEB: NICHT GEMESSEN (kein Web-Build)")
		return
	await _lauf()


func _lauf() -> void:
	JavaScriptBridge.eval(_js_aufbau(), true)
	_adapter = IdbAdapter.new()
	_adapter.fertig.connect(_auf_fertig)
	if not await _db_neu():
		_alle_durchgefallen("Datenbank ließ sich nicht anlegen")
		return
	await _ac21()
	if not await _db_neu():
		_alle_durchgefallen("Datenbank ließ sich nicht neu anlegen")
		return
	await _ac44()
	_ende()


# --- AC-21 -----------------------------------------------------------------------------------

func _ac21() -> void:
	var g: Array = await _auftrag_warten(func(id: int) -> void: _adapter.beanspruchen(id, false))
	if g[0] != "ok":
		_alle_durchgefallen("Beanspruchen: %s" % g[0])
		return
	var generation: int = AdapterFormat.bytes_zu_int(g[1] as PackedByteArray)
	var l: Lauf = _lauf_bauen(generation, 0)
	if l == null or not _live(l):
		_melde("ac21_haengt", "Kern ließ sich nicht aufbauen oder nicht live setzen", "")
		return
	l.spielstand.sichtbare_zeit_setzen(0)
	var vorher: int = l.kern.spielzeit_s()
	var haengt: String = await _platz_haengen(l)
	# Jetzt hält der Haken die Antwort zurück.
	var zweiter: int = _platz_schreiben(l)
	l.spielstand.sichtbare_zeit_setzen(FRIST_MS)
	l.sz.uhr.vorwaerts(10)
	l.kern.zeit_pruefen()
	_abarbeiten(l)
	# Mit IndexedDB antwortet das Journal asynchron: das Kommando ist zunächst offen und gilt erst mit der Bestätigung.
	var senden: PruefErgebnis = l.kern.kommando_dienst().kommando_senden(_kommando())
	# Sonde (nur im Detail, kein Befund): eine Schreibtransaktion auf einem anderen Store.
	JavaScriptBridge.eval("SW.probe='lauf';try{var pt=LWBruecke.S.db.transaction(['klein'],'readwrite');" +
			"pt.objectStore('klein').put(new ArrayBuffer(1),'sonde');pt.oncomplete=function(){SW.probe='ok';};" +
			"pt.onabort=function(){SW.probe='abbruch';};}catch(e){SW.probe='fehler '+e;}", true)
	await _warte_auf(func() -> bool: return not l.port.journal.eintrag_offen(), "Bestätigung des Journal-Eintrags")
	# `offen` gilt nur, wenn das Journal den Eintrag danach bestätigt hat.
	var angenommen: bool = senden.angenommen or (senden.offen and not l.port.journal.eintrag_offen())
	var eintraege: int = await _warte_eintraege(1)
	var sonde: String = str(JavaScriptBridge.eval("SW.probe", true))
	var alle_tx: String = str(JavaScriptBridge.eval("JSON.stringify(SW.log)", true))
	var protokoll: Array = _protokoll_platz()
	var befund: String = haengt
	if befund == "" and zweiter != -1:
		befund = "zweites Platzschreiben nicht abgelehnt (%d)" % zweiter
	if befund == "" and not l.port.schreiber.nicht_gesichert():
		befund = "nach platz_frist_ms nicht „nicht gesichert“"
	if befund == "" and l.kern.spielzeit_s() <= vorher:
		befund = "Kern rechnet nicht weiter"
	if befund == "" and not angenommen:
		befund = "Spielerkommando abgelehnt, Grund %s" % senden.grund
	if befund == "" and eintraege != 1:
		befund = "%d Journal-Einträge statt 1" % eintraege
	if befund == "" and protokoll.size() != 1:
		befund = "%d Platztransaktionen statt 1" % protokoll.size()
	_melde("ac21_haengt", befund, "Journal %d, Platztransaktionen %d, offen %s, angenommen %s, Eintrag offen %s, Sonde klein %s, Transaktionen %s" % [
			eintraege, protokoll.size(), senden.offen, senden.angenommen, l.port.journal.eintrag_offen(), sonde, alle_tx])

	# Die alte Transaktion endet mit oncomplete. Die Ladepipeline beansprucht eine neue Generation und sperrt damit
	# weitere Schreibvorgänge dieses Kerns; sie läuft deshalb erst ganz am Ende.
	JavaScriptBridge.eval("SW.freigeben('ok');", true)
	await _warte_auf(func() -> bool: return not l.port.schreiber.nicht_gesichert() and not l.port.schreiber.schreibt(),
			"Bestätigung des Platzes")
	var b2: String = ""
	if l.port.schreiber.nicht_gesichert():
		b2 = "nach oncomplete weiter „nicht gesichert“"

	# Die Antwort der nächsten Transaktion lautet `gescheitert` (Godot-Seite von onabort); der nächste Versuch geht auf
	# denselben Platz.
	var h2: String = await _platz_haengen(l)
	JavaScriptBridge.eval("SW.freigeben('abbruch');", true)
	await _warte_auf(func() -> bool: return not l.port.schreiber.schreibt(), "Ende des gescheiterten Schreibens")
	var gesichert_nach_abbruch: bool = not l.port.schreiber.nicht_gesichert()
	var neu: int = _platz_schreiben(l)
	await _warte_auf(func() -> bool: return not l.port.schreiber.schreibt(), "Bestätigung des nächsten Versuchs")
	var schluessel: Array = _puts_plaetze()
	var b3: String = h2
	if b3 == "" and gesichert_nach_abbruch:
		b3 = "nach `gescheitert` nicht „nicht gesichert“"
	if b3 == "" and neu <= 0:
		b3 = "nächster Versuch nicht angenommen (%d)" % neu
	var soll_platz: String = PlatzSchreiber.PLATZNAMEN[1]
	if b3 == "" and (schluessel.size() != 2 or schluessel[0] != soll_platz or schluessel[1] != soll_platz):
		b3 = "Platzschlüssel %s statt [%s, %s]: der Versuch nach `gescheitert` geht nicht auf denselben Platz" % [
				str(schluessel), soll_platz, soll_platz]
	if b3 == "" and l.port.schreiber.nicht_gesichert():
		b3 = "nach dem nächsten Versuch weiter „nicht gesichert“"
	_melde("ac21_gescheitert_gleicher_platz", b3, "Platzschlüssel %s" % str(schluessel))
	var p: LadePipeline.Ergebnis = await _laden(l)
	if b2 == "" and (p.status != LadePipeline.Status.GEWAEHLT or p.platz == null):
		b2 = "Pipeline Status %d statt GEWAEHLT" % p.status
	_melde("ac21_bestaetigt", b2, "Status %d" % p.status)


## Setzt den Haken, schreibt einen Platz und wartet, bis der Haken die Antwort der Brücke zurückhält. "" bei Erfolg.
func _platz_haengen(l: Lauf) -> String:
	JavaScriptBridge.eval(_js_antwort_haken() + "SW.log.length=0;SW.puts.length=0;SW.haengt=false;SW.gehalten=null;SW.stumm=null;", true)
	var id: int = _platz_schreiben(l)
	if id <= 0:
		return "Platzschreiben nicht angenommen (%d)" % id
	# Die Antwort der Brücke kommt immer asynchron: die ID ist gesetzt, bevor sie eintreffen kann.
	JavaScriptBridge.eval("SW.stumm=%d;" % id, true)
	if not await _warte_js("SW.haengt"):
		return "Antwort nicht zurückgehalten (schreibt %s, nicht gesichert %s, Transaktionen %s)" % [
				l.port.schreiber.schreibt(), l.port.schreiber.nicht_gesichert(), str(JavaScriptBridge.eval("JSON.stringify(SW.log)", true))]
	return ""


# --- AC-44 -----------------------------------------------------------------------------------

func _ac44() -> void:
	for i: int in 5:
		var r: Array = await _auftrag_warten(func(id: int) -> void: _adapter.beanspruchen(id, false))
		if r[0] != "ok":
			_alle_durchgefallen_ab(3, "Beanspruchen %d: %s" % [i + 1, r[0]])
			return
	var eins: Lauf = _lauf_bauen(5, 0)
	if eins == null or not _live(eins):
		_alle_durchgefallen_ab(3, "Tab 1 ließ sich nicht aufbauen")
		return
	await _senden_warten(eins)
	eins.port.log_ende = 1
	_platz_schreiben(eins)
	await _warte_auf(func() -> bool: return not eins.port.schreiber.schreibt())
	await _warte_eintraege(1)
	var r6: Array = await _auftrag_warten(func(id: int) -> void: _adapter.beanspruchen(id, false))
	var zwei: Lauf = _lauf_bauen(6, ID_VERSATZ, 1, 1)
	if r6[0] != "ok" or zwei == null or not _live(zwei):
		_alle_durchgefallen_ab(3, "Tab 2 ließ sich nicht aufbauen")
		return
	await _senden_warten(zwei)
	await _senden_warten(zwei)
	zwei.port.log_ende = 2
	_platz_schreiben(zwei)
	zwei.port.klein_schreiben(ZULETZT_AKTIV, WERT_TAB_ZWEI)
	await _warte_auf(func() -> bool: return not zwei.port.schreiber.schreibt())
	await _warte_klein_zwei(zwei)

	# Versuch 1: Platz (Tab 1 selbst).
	var v1: Array = await _stores()
	var von1: int = eins.spielstand.auftraege().vorschau()
	var id1: int = _platz_schreiben(eins)
	var b1: String = "Platzschreiben von Tab 1 begann nicht (%d)" % id1
	if id1 > 0:
		await _warte_auf(func() -> bool: return eins.kern.woanders_geoeffnet(), "Sperre von Tab 1")
		b1 = await _befund_gesperrt(eins, v1, false, von1)
	_melde("ac44_platz", b1, "Platz, Antworten %s" % _antwort_liste(von1))

	# Versuch 2: Journal-Eintrag (frischer Kern, Generation 5).
	var zwei_kern: Lauf = _lauf_bauen(5, 2 * ID_VERSATZ)
	var v2: Array = await _stores()
	var von2: int = 0
	var b2: String = "Kern ließ sich nicht aufbauen"
	if zwei_kern != null and _live(zwei_kern):
		von2 = zwei_kern.spielstand.auftraege().vorschau()
		zwei_kern.kern.kommando_dienst().kommando_senden(_kommando())
		await _warte_auf(func() -> bool: return zwei_kern.kern.woanders_geoeffnet(), "Sperre von Tab 1 (Journal)")
		b2 = await _befund_gesperrt(zwei_kern, v2, true, von2)
	_melde("ac44_journal", b2, "Journal-Eintrag, Antworten %s" % _antwort_liste(von2))

	# Versuch 3: zuletzt_aktiv (Verstecken, frischer Kern, Generation 5).
	var drei: Lauf = _lauf_bauen(5, 3 * ID_VERSATZ)
	var v3: Array = await _stores()
	var von3: int = 0
	var b3: String = "Kern ließ sich nicht aufbauen"
	if drei != null and _live(drei):
		drei.sz.uhr.vorwaerts(30)
		von3 = drei.spielstand.auftraege().vorschau()
		drei.kern.sichtbarkeit_setzen(false)
		await _warte_auf(func() -> bool: return drei.kern.woanders_geoeffnet(), "Sperre von Tab 1 (zuletzt_aktiv)")
		b3 = await _befund_gesperrt(drei, v3, false, von3)
	_melde("ac44_zuletzt_aktiv", b3, "zuletzt_aktiv beim Verstecken, Antworten %s" % _antwort_liste(von3))


## "" wenn der Kern Gesperrt „woanders geöffnet“ ist, die Stores gleich [param vorher] sind und `klein` nur die
## Einträge von Tab 2 trägt; [param journal_pruefen] prüft zusätzlich, dass nur der Eintrag von Tab 2 im Journal steht.
func _befund_gesperrt(l: Lauf, vorher: Array, journal_pruefen: bool, von: int) -> String:
	var abweisung: String = _befund_abweisung(von)
	if abweisung != "":
		return abweisung
	if not l.kern.woanders_geoeffnet():
		return "Kern ist nicht „woanders geöffnet“"
	if String(l.kern.zustand()) != "pausiert" or String(l.kern.kern_status().grund) != "woanders_geoeffnet":
		return "Zustand %s, Grund %s" % [l.kern.zustand(), l.kern.kern_status().grund]
	var nachher: Array = await _stores()
	if nachher != vorher:
		return "Plätze, Journal oder klein haben sich geändert"
	var klein: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(nachher[2] as PackedByteArray)
	if klein == null or klein.texte.size() != 2 or not klein.texte.has(String(ZULETZT_AKTIV)) \
			or not klein.texte.has(AdapterFormat.SCHLUESSEL_GENERATION):
		return "klein enthält nicht genau zuletzt_aktiv und generation"
	if AdapterFormat.bytes_zu_int(klein.texte[String(ZULETZT_AKTIV)] as PackedByteArray) != WERT_TAB_ZWEI:
		return "zuletzt_aktiv ist nicht der Wert von Tab 2"
	if AdapterFormat.bytes_zu_int(klein.texte[AdapterFormat.SCHLUESSEL_GENERATION] as PackedByteArray) != 6:
		return "Generation in klein ist nicht 6"
	if journal_pruefen:
		var journal: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(nachher[1] as PackedByteArray)
		if journal == null or journal.werte.size() != 1 or Journal.eintrag_lesen(journal.werte[0]).generation != 6:
			return "Journal enthält nicht nur den Eintrag von Tab 2 (%s)" % _journal_beschreibung(journal)
	return ""


## Obere Grenze (ausschließlich) des ID-Bereichs des Kerns, zu dem [param von] gehört. Kern k zählt ab k * ID_VERSATZ;
## ein Fenster von `von + ID_VERSATZ` reichte in den Bereich des nächsten Kerns (Lauf 5: Antworten von Tab 2).
static func _bereich_ende(von: int) -> int:
	return (von / ID_VERSATZ + 1) * ID_VERSATZ


## Art je Auftrag-ID, wie der Haken sie bei jedem Aufruf der Brücke notiert (`schreiben:klein`, `lesen_alle:journal`, ...).
func _arten() -> Dictionary:
	var roh: Variant = JSON.parse_string(str(JavaScriptBridge.eval("JSON.stringify(SW.arten)", true)))
	return roh as Dictionary if roh is Dictionary else {}


## Die Antworten der Aufträge dieses Kerns ab [param von] je Auftrag als Text `id:art:ergebnis(Bytes)`, für das Detail.
func _antwort_liste(von: int) -> String:
	var arten: Dictionary = _arten()
	var teile: PackedStringArray = []
	var ids: Array = _antworten.keys()
	ids.sort()
	for id: Variant in ids:
		if int(id) >= von and int(id) < _bereich_ende(von):
			var a: Array = _antworten[id] as Array
			teile.append("%d:%s:%s(%d)" % [int(id), arten.get(str(int(id)), "?"), a[0], (a[1] as PackedByteArray).size()])
	return ", ".join(teile)


## Ist der Auftrag ein Schreibauftrag (oder von unbekannter Art)? Lesen und Öffnen gelten nicht.
static func _ist_schreiben(art: String) -> bool:
	return art == "?" or art.begins_with("schreiben") or art.begins_with("loeschen_bis") \
			or art.begins_with("journal_ersetzen") or art.begins_with("beanspruchen")


## Zählt die Schreibaufträge dieses Kerns ab der ID [param von] nach Ergebnis (Lesen zählt nicht).
func _antwort_zahlen(von: int) -> Dictionary:
	var arten: Dictionary = _arten()
	var z: Dictionary = {}
	for id: Variant in _antworten.keys():
		if int(id) >= von and int(id) < _bereich_ende(von) and _ist_schreiben(String(arten.get(str(int(id)), "?"))):
			var e: String = String((_antworten[id] as Array)[0])
			z[e] = int(z.get(e, 0)) + 1
	return z


## "" wenn die Brücke mindestens einen Auftrag des Versuchs mit `woanders_geoeffnet` beantwortet und keinen mit `ok`.
## Ohne das wäre Tab 1 womöglich aus einem anderen Grund gesperrt.
func _befund_abweisung(von: int) -> String:
	var z: Dictionary = _antwort_zahlen(von)
	if int(z.get("woanders_geoeffnet", 0)) < 1:
		return "keine Antwort woanders_geoeffnet auf den Versuch von Tab 1 (Antworten %s)" % str(z)
	if int(z.get("ok", 0)) > 0:
		return "ein Schreiben von Tab 1 war erfolgreich (Antworten %s)" % str(z)
	return ""


## Wartet, bis `klein` zuletzt_aktiv und Generation 6 trägt und Tab 2 nichts mehr schreibt.
func _warte_klein_zwei(zwei: Lauf) -> void:
	var ende: int = Time.get_ticks_msec() + int(WARTE_SEKUNDEN * 1000.0)
	while Time.get_ticks_msec() < ende:
		var s: Array = await _stores()
		var klein: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(s[2] as PackedByteArray)
		var journal: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(s[1] as PackedByteArray)
		if klein != null and journal != null and klein.texte.has(String(ZULETZT_AKTIV)) and journal.werte.size() == 1 \
				and Journal.eintrag_lesen(journal.werte[0]).generation == 6 and not zwei.port.journal.eintrag_offen():
			return
		await get_tree().process_frame
	_probleme.append("Zeitüberschreitung Tab 2: klein und Journal erreichen den Endstand nicht")


# --- Kern ------------------------------------------------------------------------------------

## Baut einen Kern der Generation [param generation] auf dem geteilten Adapter; null bei Fehlern.
func _lauf_bauen(generation: int, id_versatz: int, ende_a: int = SicherungRegeln.UNGUELTIG,
		ende_b: int = SicherungRegeln.UNGUELTIG) -> Lauf:
	var l: Lauf = Lauf.new()
	l.sz = SzFabrik.sz_bauen()
	l.spielstand = Spielstand.new()
	for _i: int in id_versatz:
		l.spielstand.auftraege().naechste()
	l.port = TabPort.new()
	l.port.adapter = _adapter
	l.port.zaehler = l.spielstand.auftraege()
	l.port.tab_generation = generation
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.testbau = true
	l.kern = Kern.new(l.sz.uhr, l.sz.scheibe, l.port, l.sz.regeln, null, einstellungen)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	if not l.kern.klasse_b_uebernehmen(daten["klasse_b"] as Dictionary):
		return null
	l.kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		l.kern.modul_registrieren(system)
	if not l.kern.starten():
		return null
	l.port.schreiber = l.spielstand.platz_schreiber_bauen(_adapter, l.sz.uhr, FRIST_MS, generation,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	l.port.journal = l.spielstand.journal_bauen(_adapter, generation, ende_a, ende_b)
	l.port.schreiber.geschrieben.connect(func(id: int, e: StringName) -> void: l.port.geschrieben.emit(id, e))
	l.port.journal.angehaengt.connect(func(id: int, _i: int, e: StringName) -> void: l.port.geschrieben.emit(id, e))
	_adapter.fertig.connect(l.port.auf_fertig)
	for schreiber: AbschnittSchreiber in l.kern.abschnitte_schreiben():
		l.port.versionen[String(schreiber.schluessel)] = schreiber.version
	return l


func _live(l: Lauf) -> bool:
	l.kern.stand_uebernehmen(l.sz.uhr.jetzt_s())
	l.kern.zeit_pruefen()
	return String(l.kern.zustand()) == "live"


func _abarbeiten(l: Lauf) -> void:
	var n: int = 0
	while l.kern.arbeit_offen() and n < 100000:
		l.kern.bild()
		n += 1


static func _kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	return k


func _senden(l: Lauf) -> void:
	var k: Kommando = _kommando()
	l.kern.kommando_dienst().kommando_senden(k)


## Sendet ein Kommando und wartet auf die Bestätigung des Journals. Ein offener Eintrag lehnt weitere Kommandos
## und das Platzschreiben ab; mit IndexedDB antwortet das Journal erst asynchron.
func _senden_warten(l: Lauf) -> void:
	_senden(l)
	await _warte_auf(func() -> bool: return not l.port.journal.eintrag_offen())


func _platz_schreiben(l: Lauf) -> int:
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in l.kern.abschnitte_schreiben():
		abschnitte[String(schreiber.schluessel)] = schreiber.werte()
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = l.kern.spielzeit_s()
	kopf.regeldaten_version = l.sz.regeln.version()
	return l.port.platz_schreiben(abschnitte, kopf)


## Lädt mit einer neuen [LadePipeline] (eigener ID-Bereich) und liefert ihr Ergebnis.
func _laden(l: Lauf) -> LadePipeline.Ergebnis:
	_pipelines += 1
	var fach: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in l.kern.module_in_ordnung():
		fach.append(ModulAbschnitt.new(modul))
	var pipeline: LadePipeline = LadePipeline.new(_adapter, RegeldatenPruefer.new(), ID_PIPELINE + _pipelines * 100)
	pipeline.abschnitte_setzen(fach, {})
	var fertig: Array[bool] = [false]
	pipeline.fertig.connect(func(_e: LadePipeline.Ergebnis) -> void: fertig[0] = true)
	pipeline.starten()
	await _warte_auf(func() -> bool: return fertig[0])
	return pipeline.ergebnis()


# --- Speicher --------------------------------------------------------------------------------

## Die rohen Bytes von Plätzen, Journal und klein (in dieser Reihenfolge), so wie `lesen_alle` sie liefert.
func _stores() -> Array:
	var aus: Array = []
	for store: StringName in [AdapterFormat.STORE_PLAETZE, AdapterFormat.STORE_JOURNAL, AdapterFormat.STORE_KLEIN]:
		var r: Array = await _auftrag_warten(func(id: int) -> void: _adapter.lesen_alle(id, store))
		if r[0] != "ok":
			_probleme.append("Lesen von %s: %s" % [store, r[0]])
		aus.append(r[1] as PackedByteArray)
	return aus


## Wartet, bis das Journal [param soll] Einträge hat (oder die Zeit abläuft) und liefert die Zahl.
func _warte_eintraege(soll: int) -> int:
	var n: int = -1
	var ende: int = Time.get_ticks_msec() + int(WARTE_SEKUNDEN * 1000.0)
	while Time.get_ticks_msec() < ende:
		var r: Array = await _auftrag_warten(func(id: int) -> void: _adapter.lesen_alle(id, AdapterFormat.STORE_JOURNAL))
		var a: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(r[1] as PackedByteArray)
		n = a.werte.size() if a != null else 0
		if n >= soll:
			return n
		await get_tree().process_frame
	_probleme.append("Zeitüberschreitung Journal-Einträge (%d von %d)" % [n, soll])
	return n


## Löscht die Datenbank (Verbindung vorher schließen), öffnet sie neu. false bei Fehler oder `onblocked`.
func _db_neu() -> bool:
	_adapter.schliessen()
	# Jeder Kern zählt seine Auftrags-IDs ab seinem Bereich neu; Antworten und Arten der Vorphase würden sonst die der
	# nächsten überlagern (Lauf 7: Auftrag 4 war die Antwort `ok` aus AC-21, nicht ein Schreiben von Tab 1).
	_antworten.clear()
	JavaScriptBridge.eval(_js_loeschen(), true)
	if not await _warte_js("SW.db_fertig") or str(JavaScriptBridge.eval("SW.db_fehler", true)) != "":
		return false
	var o: Array = await _auftrag_warten(func(id: int) -> void: _adapter.oeffnen(id))
	return o[0] == "ok"


## Platztransaktionen im Protokoll: readwrite auf genau `plaetze`.
func _protokoll_platz() -> Array:
	var roh: Variant = JSON.parse_string(str(JavaScriptBridge.eval("JSON.stringify(SW.log)", true)))
	var aus: Array = []
	if roh is Array:
		for t: Variant in roh as Array:
			var d: Dictionary = t as Dictionary
			if d.get("mode", "") == "readwrite" and d.get("stores", []) == ["plaetze"]:
				aus.append(d)
	return aus


## Schlüssel der `put`-Aufrufe auf `plaetze` seit dem letzten Zurücksetzen.
func _puts_plaetze() -> Array:
	var roh: Variant = JSON.parse_string(str(JavaScriptBridge.eval("JSON.stringify(SW.puts)", true)))
	return roh as Array if roh is Array else []


# --- Browser-Hilfen --------------------------------------------------------------------------

## JS: setzt `SW` und umhüllt `IDBDatabase.transaction` (Protokoll mit Modus) und `IDBObjectStore.put` (Schlüssel von
## `plaetze`). Das Hängen sitzt auf der Ebene des Antwort-Callbacks, siehe [method _js_antwort_haken].
static func _js_aufbau() -> String:
	return ("window.SW={log:[],puts:[],arten:{},stumm:null,gehalten:null,haengt:false,db_fertig:false,db_fehler:'',orig:null};" +
			"if(!window.__otdUmhuellt){window.__otdUmhuellt=true;" +
			"var t0=IDBDatabase.prototype.transaction;" +
			"IDBDatabase.prototype.transaction=function(s,m,o){SW.log.push({stores:Array.isArray(s)?s.slice():[s],mode:m||'readonly'});return t0.call(this,s,m,o);};" +
			"var p0=IDBObjectStore.prototype.put;" +
			"IDBObjectStore.prototype.put=function(v,k){var q=p0.call(this,v,k);if(this.name==='plaetze'){SW.puts.push(String(k));}return q;};}")


## JS: „nie antworten“ auf Callback-Ebene (einmal je Seite). Die Brücke ruft `LWBruecke.S.antwort` mit
## `[auftragId, ergebnis, daten]`. Der Haken hält die Antwort für die ID in `SW.stumm` zurück (`SW.haengt` wird wahr);
## die IndexedDB-Transaktion selbst läuft und ist längst abgeschlossen. `SW.freigeben('ok')` reicht die gehaltene Antwort
## nach („FS bestätigt die alte Transaktion“), `SW.freigeben('abbruch')` meldet stattdessen `gescheitert` („onabort“).
static func _js_antwort_haken() -> String:
	return ("if(!SW.orig){['oeffnen','beanspruchen','schreiben','loeschen_bis','journal_ersetzen','lesen_alle','anzeigeart','persist','schaetzen']" +
			".forEach(function(n){var f=LWBruecke[n];LWBruecke[n]=function(){var a=Array.prototype.slice.call(arguments);" +
			"SW.arten[a[0]]=n+(typeof a[1]==='string'?':'+a[1]:'');return f.apply(LWBruecke,a);};});" +
			"SW.orig=LWBruecke.S.antwort;LWBruecke.S.antwort=function(a){" +
			"if(SW.stumm!==null&&a[0]===SW.stumm){SW.gehalten=a;SW.haengt=true;return;}SW.orig(a);};" +
			"SW.freigeben=function(m){var a=SW.gehalten;SW.stumm=null;SW.gehalten=null;SW.haengt=false;if(!a){return;}" +
			"if(m==='ok'){SW.orig(a);}else{SW.orig([a[0],'gescheitert','']);}};}")


static func _js_loeschen() -> String:
	return ("SW.db_fertig=false;SW.db_fehler='';SW.arten={};var r=indexedDB.deleteDatabase('%s');" % DB_NAME +
			"r.onsuccess=function(){SW.db_fertig=true;};r.onerror=function(){SW.db_fehler='error';SW.db_fertig=true;};" +
			"r.onblocked=function(){SW.db_fehler='blocked';SW.db_fertig=true;};")


func _auf_fertig(auftrag_id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
	_antworten[auftrag_id] = [String(ergebnis), daten]


func _auftrag_warten(aufruf: Callable) -> Array:
	_direkt += 1
	var id: int = _direkt
	aufruf.call(id)
	await _warte_auf(func() -> bool: return _antworten.has(id), "Antwort auf Auftrag %d" % id)
	return _antworten.get(id, ["zeitueberschreitung", PackedByteArray()])


## Wartet bis [param bedingung] wahr ist oder [constant WARTE_SEKUNDEN] vergehen. Bei Zeitablauf merkt sich
## [member _probleme] „Zeitüberschreitung <was>“ (die nächste Meldung wird dann durchgefallen) und die Methode liefert false.
func _warte_auf(bedingung: Callable, was: String = "Bedingung") -> bool:
	var ende: int = Time.get_ticks_msec() + int(WARTE_SEKUNDEN * 1000.0)
	while not bool(bedingung.call()) and Time.get_ticks_msec() < ende:
		await get_tree().process_frame
	var ok: bool = bool(bedingung.call())
	if not ok:
		_probleme.append("Zeitüberschreitung %s" % was)
	return ok


func _warte_js(bedingung: String) -> bool:
	return await _warte_auf(func() -> bool: return bool(JavaScriptBridge.eval("!!(%s)" % bedingung, true)), "JS " + bedingung)


# --- Ausgabe ---------------------------------------------------------------------------------

func _melde(name: String, befund_roh: String, detail: String) -> void:
	var befund: String = befund_roh
	if not _probleme.is_empty():
		befund = (befund + "; " if befund != "" else "") + "; ".join(_probleme)
		_probleme.clear()
	_ergebnis[name] = befund == ""
	var urteil: String = "BESTANDEN" if befund == "" else "DURCHGEFALLEN"
	_zeige("%s: %s" % [name, urteil])
	print("SPIELSTAND_WEB: PRUEFUNG %s - %s" % [name, urteil])
	print("SPIELSTAND_WEB: DETAIL %s befund=%s | %s" % [name, befund if befund != "" else "-", detail])


func _alle_durchgefallen(befund: String) -> void:
	_alle_durchgefallen_ab(0, befund)


## Meldet alle Prüfungen ab Index [param ab], die noch kein Urteil haben, als durchgefallen, und beendet den Lauf.
func _alle_durchgefallen_ab(ab: int, befund: String) -> void:
	for i: int in range(ab, PRUEFUNGEN.size()):
		if not _ergebnis.has(PRUEFUNGEN[i]):
			_melde(PRUEFUNGEN[i], befund, "Lauf abgebrochen")
	_ende()


func _ende() -> void:
	var gut: int = 0
	for n: String in PRUEFUNGEN:
		if _ergebnis.get(n, false):
			gut += 1
	var urteil: String = "BESTANDEN" if gut == PRUEFUNGEN.size() else "DURCHGEFALLEN"
	_zeige("Urteil: %s" % urteil)
	print("SPIELSTAND_WEB: ENDE urteil=%s bestanden=%d von %d" % [urteil, gut, PRUEFUNGEN.size()])


func _zeige(text: String) -> void:
	_zeilen.append(text)
	_anzeige.text = "\n".join(_zeilen)


## Kurzbeschreibung der Journal-Einträge: Zahl und Generationen.
static func _journal_beschreibung(journal: AdapterFormat.LesenAntwort) -> String:
	if journal == null:
		return "unlesbar"
	var gens: Array[int] = []
	for w: PackedByteArray in journal.werte:
		gens.append(Journal.eintrag_lesen(w).generation)
	return "%d Einträge, Generationen %s" % [journal.werte.size(), str(gens)]
