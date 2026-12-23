## Messszene für Spielstand-Story 042 (AC-43): Speicherbedarf mit `navigator.storage.estimate` gegen den echten
## [IdbAdapter] und einen Kern wie in Story 036 (Testsysteme, `testbau = true`). Erreichbar im Preset `Testbau` über
## `?szene=spielstand_speicher`. Achtung: Die Szene löscht `otd_spielstand` auf ihrem Origin.
## Ablauf: (1) Datenbank neu anlegen, `estimate` lesen: E0. (2) Generation beanspruchen, zwei Plätze (A und B) bestätigen
## lassen, `estimate` lesen: E1, dazu die Wertlängen in `plaetze` und `klein`. (3) N Journal-Einträge einzeln bestätigen
## lassen, `estimate` lesen: E2, dazu die Wertlängen in `journal`. (4) Auswertung nach den Formeln des Entwurfs
## (`production/qa/evidence/spielstand-messung-speicherbedarf.md`).
## Zeilen: `SPIELSTAND_SPEICHER: WERT <name>=<zahl>`, `FORTSCHRITT`, `PROBLEM`, `ENDE urteil=...`.
## Grenzen: Die Plätze tragen die Abschnitte der Testsysteme, nicht die einer echten Welt (`platz_bytes` weicht von den
## 28 000 Byte einer gegründeten Welt ab); `o_idb` bezieht sich auf den gemessenen `platz_bytes`. `klein` enthält nur den
## Generationseintrag aus dem Beanspruchen (der Weg `zuletzt_aktiv` ist hier nicht angebunden). `estimate` kann nach dem
## Schreiben verzögert nachziehen: Vor jedem Lesen wartet die Szene [constant SETTLE_SEKUNDEN].
extends Control

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const ART: StringName = TestSystemKommandos.ART_B
const FRIST_MS: int = 5000
## Anzahl der Journal-Einträge (Festlegung im Entwurf der Evidence).
const N: int = 1000
const ID_DIREKT: int = 900000
const DB_NAME: String = "otd_spielstand"
const WARTE_SEKUNDEN: float = 15.0
## Wartezeit vor jedem `estimate`, damit der Browser die Belegung nachzieht.
const SETTLE_SEKUNDEN: float = 2.0
const FORTSCHRITT_SCHRITT: int = 100

@onready var _anzeige: Label = %Anzeige

var _adapter: IdbAdapter = null
var _direkt: int = ID_DIREKT
var _antworten: Dictionary = {}
var _probleme: PackedStringArray = []
var _zeilen: PackedStringArray = []


## Port des Kerns: Platz und Journal laufen mit der Generation des Kerns in den Adapter.
class TabPort extends SpeicherPort:
	var schreiber: PlatzSchreiber
	var journal: Journal
	var tab_generation: int = 1
	var versionen: Dictionary = {}
	var log_ende: int = -1

	func laden_starten(_regeln: Regeldaten) -> void:
		geladen.emit(null)

	func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
		var platz: Dictionary = {}
		for schluessel: Variant in abschnitte.keys():
			platz[schluessel] = PlatzFormat.Abschnitt.new(versionen.get(String(schluessel), 1), abschnitte[schluessel])
		return schreiber.schreiben(platz, kopf, log_ende)

	func journal_anhaengen(log_index: int, kommando: Kommando) -> int:
		return journal.anhaengen(log_index, kommando)

	# Das Kürzen nach Regel 9 läuft im Journal selbst; hier sind die Enden ungültig, es wird nie gekürzt.
	func journal_kuerzen(_log_ende: int) -> int:
		return 0

	func klein_schreiben(_schluessel: StringName, _wert: int) -> int:
		return -1

	func schreibt() -> bool:
		return schreiber.schreibt()

	func generation() -> int:
		return tab_generation

	func welt_anlegen(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return -1


class Lauf extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var spielstand: Spielstand
	var port: TabPort


func _ready() -> void:
	_zeige("Messung Speicherbedarf (Story 042)")
	if not OS.has_feature("web"):
		print("SPIELSTAND_SPEICHER: NICHT GEMESSEN (kein Web-Build)")
		return
	await _lauf()


func _lauf() -> void:
	_adapter = IdbAdapter.new()
	_adapter.fertig.connect(func(id: int, e: StringName, d: PackedByteArray) -> void: _antworten[id] = [String(e), d])
	if not await _db_neu():
		_ende("Datenbank ließ sich nicht neu anlegen")
		return
	var e0: Array = await _schaetzen()
	if e0.is_empty():
		_ende("estimate E0 nicht lesbar")
		return
	_wert("quota", e0[0] as int)
	_wert("E0", e0[1] as int)

	var g: Array = await _auftrag_warten(func(id: int) -> void: _adapter.beanspruchen(id, false))
	if g[0] != "ok":
		_ende("Beanspruchen: %s" % g[0])
		return
	var l: Lauf = _lauf_bauen(AdapterFormat.bytes_zu_int(g[1] as PackedByteArray))
	if l == null or not _live(l):
		_ende("Kern ließ sich nicht aufbauen oder nicht live setzen")
		return
	for platz: int in 2:
		var id: int = _platz_schreiben(l)
		if id <= 0 or not await _warte_auf(func() -> bool: return not l.port.schreiber.schreibt(), "Platz %d bestätigt" % platz) \
				or l.port.schreiber.nicht_gesichert():
			_ende("Platz %d nicht bestätigt (ID %d)" % [platz, id])
			return
	var e1: Array = await _schaetzen()
	var plaetze: AdapterFormat.LesenAntwort = await _lesen(AdapterFormat.STORE_PLAETZE)
	var klein: AdapterFormat.LesenAntwort = await _lesen(AdapterFormat.STORE_KLEIN)
	if e1.is_empty() or plaetze == null or klein == null:
		_ende("E1 oder Stores nicht lesbar")
		return
	var platz_a: int = (plaetze.texte.get("A", PackedByteArray()) as PackedByteArray).size()
	var platz_b: int = (plaetze.texte.get("B", PackedByteArray()) as PackedByteArray).size()
	var klein_bytes: int = _summe_texte(klein)
	_wert("E1", e1[1] as int)
	_wert("platz_a_bytes", platz_a)
	_wert("platz_b_bytes", platz_b)
	_wert("klein_bytes", klein_bytes)
	if platz_a <= 0 or platz_b <= 0:
		_ende("Platz A oder B fehlt in plaetze")
		return

	for i: int in N:
		if not await _eintrag(l, i):
			_ende("Journal-Eintrag %d nicht bestätigt" % (i + 1))
			return
		if (i + 1) % FORTSCHRITT_SCHRITT == 0:
			print("SPIELSTAND_SPEICHER: FORTSCHRITT %d" % (i + 1))
	var e2: Array = await _schaetzen()
	var journal: AdapterFormat.LesenAntwort = await _lesen(AdapterFormat.STORE_JOURNAL)
	if e2.is_empty() or journal == null:
		_ende("E2 oder Journal nicht lesbar")
		return
	var journal_bytes: int = 0
	for w: PackedByteArray in journal.werte:
		journal_bytes += w.size()
	_wert("E2", e2[1] as int)
	_wert("N", journal.werte.size())
	_wert("journal_bytes", journal_bytes)
	if journal.werte.size() != N:
		_ende("%d Journal-Einträge statt %d" % [journal.werte.size(), N])
		return

	var platz_bytes: float = float(platz_a + platz_b) / 2.0
	var eintrag_bytes: float = float(journal_bytes) / float(N)
	var o_idb: float = float(e1[1] as int) - float(e0[1] as int) - 2.0 * platz_bytes - float(klein_bytes)
	var o_eintrag: float = float(e2[1] as int - e1[1] as int) / float(N) - eintrag_bytes
	var formel: float = 2.0 * platz_bytes + float(journal_bytes) + float(N) * o_eintrag + float(klein_bytes) + o_idb
	_wert_f("platz_bytes", platz_bytes)
	_wert_f("eintrag_bytes", eintrag_bytes)
	_wert_f("o_idb", o_idb)
	_wert_f("o_eintrag", o_eintrag)
	_wert_f("speicher_bytes_formel", formel)
	_wert("zuwachs_E2_minus_E0", (e2[1] as int) - (e0[1] as int))
	await _datensatz_phase(AdapterFormat.bytes_zu_int(g[1] as PackedByteArray))
	_ende("")


## Story spielstand/049 (AC-7): schreibt, lädt und löscht einen Zwischenstand-Datensatz und eine Versuchsmarke über den
## echten [IdbAdapter]. Läuft nach der Messung, damit E0 bis E2 unberührt bleiben. Zeilen `zwischenstand_*=1` heißen bestanden.
func _datensatz_phase(generation: int) -> void:
	var schluessel: PackedByteArray = ZwischenstandSchreiber.schluessel_fuer(7200).to_utf8_buffer()
	var marke_schluessel: PackedByteArray = ZwischenstandSchreiber.SCHLUESSEL_MARKE.to_utf8_buffer()
	var inhalt: PackedByteArray = PackedByteArray([1, 2, 3, 4, 5, 6, 7, 8])
	# Zwei Aufträge, je [t_z, eingriff_id, versuche] (ADR-0015 Regel 3, Nachtrag 2026-12-23).
	var marke: PackedByteArray = PackedByteArray()
	for zahl: int in [7200, 11, 3, 7200, 12, 2]:
		marke.append_array(AdapterFormat.int_zu_bytes(zahl))
	var w1: Array = await _auftrag_warten(func(id: int) -> void:
		_adapter.schreiben(id, AdapterFormat.STORE_PLAETZE, schluessel, inhalt, generation))
	var w2: Array = await _auftrag_warten(func(id: int) -> void:
		_adapter.schreiben(id, AdapterFormat.STORE_KLEIN, marke_schluessel, marke, generation))
	var plaetze: AdapterFormat.LesenAntwort = await _lesen(AdapterFormat.STORE_PLAETZE)
	var klein: AdapterFormat.LesenAntwort = await _lesen(AdapterFormat.STORE_KLEIN)
	var gelesen: bool = w1[0] == "ok" and w2[0] == "ok" and plaetze != null and klein != null \
			and plaetze.texte.get(ZwischenstandSchreiber.schluessel_fuer(7200)) == inhalt \
			and klein.texte.get(ZwischenstandSchreiber.SCHLUESSEL_MARKE) == marke
	_wert("zwischenstand_schreiben_laden", 1 if gelesen else 0)
	var l1: Array = await _auftrag_warten(func(id: int) -> void:
		_adapter.loeschen(id, AdapterFormat.STORE_PLAETZE, schluessel, generation))
	var l2: Array = await _auftrag_warten(func(id: int) -> void:
		_adapter.loeschen(id, AdapterFormat.STORE_PLAETZE, schluessel, generation))
	var danach: AdapterFormat.LesenAntwort = await _lesen(AdapterFormat.STORE_PLAETZE)
	var geloescht: bool = l1[0] == "ok" and l2[0] == "ok" and danach != null \
			and not danach.texte.has(ZwischenstandSchreiber.schluessel_fuer(7200))
	_wert("zwischenstand_loeschen", 1 if geloescht else 0)
	var fremd: Array = await _auftrag_warten(func(id: int) -> void:
		_adapter.loeschen(id, AdapterFormat.STORE_PLAETZE, schluessel, generation - 1))
	_wert("zwischenstand_waechter", 1 if fremd[0] == "woanders_geoeffnet" else 0)
	# Marke wieder entfernen, damit der Speicher der Szene sauber bleibt.
	var marke_weg: Array = await _auftrag_warten(func(id: int) -> void:
		_adapter.loeschen(id, AdapterFormat.STORE_KLEIN, marke_schluessel, generation))
	var klein_danach: AdapterFormat.LesenAntwort = await _lesen(AdapterFormat.STORE_KLEIN)
	var marke_entfernt: bool = marke_weg[0] == "ok" and klein_danach != null \
			and not klein_danach.texte.has(ZwischenstandSchreiber.SCHLUESSEL_MARKE)
	_wert("zwischenstand_marke_entfernt", 1 if marke_entfernt else 0)
	if not marke_entfernt:
		_probleme.append("Versuchsmarke ließ sich nicht entfernen")
	if not (gelesen and geloescht and fremd[0] == "woanders_geoeffnet"):
		_probleme.append("Zwischenstand-Datensatz (AC-7) nicht bestanden")


# --- Messen ----------------------------------------------------------------------------------

## Schickt einen Eintrag ab und wartet auf die Bestätigung des Journals; false bei Ablehnung oder Zeitablauf.
func _eintrag(l: Lauf, index: int) -> bool:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	var e: PruefErgebnis = l.kern.kommando_dienst().kommando_senden(k)
	if not (e.angenommen or e.offen):
		_probleme.append("Kommando %d abgelehnt, Grund %s" % [index + 1, e.grund])
		return false
	return await _warte_auf(func() -> bool: return not l.port.journal.eintrag_offen(), "Journal-Eintrag %d" % (index + 1)) \
			and l.port.journal.eintraege_zahl() == index + 1


## [quota, usage] aus `estimate` über die Brücke (Story 028) nach einer Wartezeit; leer bei Fehler.
func _schaetzen() -> Array:
	await get_tree().create_timer(SETTLE_SEKUNDEN).timeout
	var r: Array = await _auftrag_warten(func(id: int) -> void: _adapter.speicher_schaetzen(id))
	var d: PackedByteArray = r[1] as PackedByteArray
	if r[0] != "ok" or d.size() != 16:
		_probleme.append("estimate: %s, %d Byte" % [r[0], d.size()])
		return []
	return [AdapterFormat.bytes_zu_int(d.slice(0, 8)), AdapterFormat.bytes_zu_int(d.slice(8, 16))]


func _lesen(store: StringName) -> AdapterFormat.LesenAntwort:
	var r: Array = await _auftrag_warten(func(id: int) -> void: _adapter.lesen_alle(id, store))
	if r[0] != "ok":
		_probleme.append("Lesen von %s: %s" % [store, r[0]])
		return null
	return AdapterFormat.antwort_lesen(r[1] as PackedByteArray)


static func _summe_texte(antwort: AdapterFormat.LesenAntwort) -> int:
	var summe: int = 0
	for k: Variant in antwort.texte.keys():
		summe += (antwort.texte[k] as PackedByteArray).size()
	return summe


# --- Kern ------------------------------------------------------------------------------------

func _lauf_bauen(generation: int) -> Lauf:
	var l: Lauf = Lauf.new()
	l.sz = SzFabrik.sz_bauen()
	l.spielstand = Spielstand.new()
	l.port = TabPort.new()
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
	l.port.journal = l.spielstand.journal_bauen(_adapter, generation, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	l.port.schreiber.geschrieben.connect(func(id: int, e: StringName) -> void: l.port.geschrieben.emit(id, e))
	l.port.journal.angehaengt.connect(func(id: int, _i: int, e: StringName) -> void: l.port.geschrieben.emit(id, e))
	for schreiber: AbschnittSchreiber in l.kern.abschnitte_schreiben():
		l.port.versionen[String(schreiber.schluessel)] = schreiber.version
	return l


func _live(l: Lauf) -> bool:
	l.kern.stand_uebernehmen(l.sz.uhr.jetzt_s())
	l.kern.zeit_pruefen()
	return String(l.kern.zustand()) == "live"


func _platz_schreiben(l: Lauf) -> int:
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in l.kern.abschnitte_schreiben():
		abschnitte[String(schreiber.schluessel)] = schreiber.werte()
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = l.kern.spielzeit_s()
	kopf.regeldaten_version = l.sz.regeln.version()
	return l.port.platz_schreiben(abschnitte, kopf)


# --- Browser und Warten ----------------------------------------------------------------------

## Löscht die Datenbank und öffnet sie neu. false bei Fehler oder `onblocked`.
func _db_neu() -> bool:
	JavaScriptBridge.eval("window.SPM={fertig:false,fehler:''};var r=indexedDB.deleteDatabase('%s');" % DB_NAME +
			"r.onsuccess=function(){SPM.fertig=true;};r.onerror=function(){SPM.fehler='error';SPM.fertig=true;};" +
			"r.onblocked=function(){SPM.fehler='blocked';SPM.fertig=true;};", true)
	if not await _warte_auf(func() -> bool: return bool(JavaScriptBridge.eval("!!SPM.fertig", true)), "Datenbank löschen") \
			or str(JavaScriptBridge.eval("SPM.fehler", true)) != "":
		return false
	var o: Array = await _auftrag_warten(func(id: int) -> void: _adapter.oeffnen(id))
	return o[0] == "ok"


func _auftrag_warten(aufruf: Callable) -> Array:
	_direkt += 1
	var id: int = _direkt
	aufruf.call(id)
	await _warte_auf(func() -> bool: return _antworten.has(id), "Antwort auf Auftrag %d" % id)
	return _antworten.get(id, ["zeitueberschreitung", PackedByteArray()])


func _warte_auf(bedingung: Callable, was: String) -> bool:
	var ende: int = Time.get_ticks_msec() + int(WARTE_SEKUNDEN * 1000.0)
	while not bool(bedingung.call()) and Time.get_ticks_msec() < ende:
		await get_tree().process_frame
	var ok: bool = bool(bedingung.call())
	if not ok:
		_probleme.append("Zeitüberschreitung %s" % was)
	return ok


# --- Ausgabe ---------------------------------------------------------------------------------

func _wert(name: String, wert: int) -> void:
	print("SPIELSTAND_SPEICHER: WERT %s=%d" % [name, wert])
	_zeige("%s = %d" % [name, wert])


func _wert_f(name: String, wert: float) -> void:
	print("SPIELSTAND_SPEICHER: WERT %s=%.2f" % [name, wert])
	_zeige("%s = %.2f" % [name, wert])


## Beendet den Lauf. [param grund] ist leer bei Erfolg; sonst steht er mit allen Problemen in der Ausgabe.
func _ende(grund: String) -> void:
	for p: String in _probleme:
		print("SPIELSTAND_SPEICHER: PROBLEM %s" % p)
	if grund != "":
		print("SPIELSTAND_SPEICHER: PROBLEM %s" % grund)
	var urteil: String = "GEMESSEN" if grund == "" and _probleme.is_empty() else "ABGEBROCHEN"
	_zeige("Urteil: %s" % urteil)
	print("SPIELSTAND_SPEICHER: ENDE urteil=%s" % urteil)


func _zeige(text: String) -> void:
	_zeilen.append(text)
	_anzeige.text = "\n".join(_zeilen)
