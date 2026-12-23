## Kommandoweg eines Sheets der Entscheidungs-Oberfläche (EO Story 005; GDD Entscheidungs-Oberfläche Regeln 9, 10, 11;
## ADR-0007 §2; ADR-0005 §7; TR-oberflaeche-002, TR-oberflaeche-003).
##
## Kapselt Prüfen (Cache je Snapshot-ID), Wählen (Feld oder Zähler mit Zielzahl, höchstens eine Wahl je Sheet), Senden und
## Warten auf das Journal. Reine Logik ohne Knoten: Das Sheet liest die Zustände und zeichnet sie, die Wurzel reicht die
## Zeit über [method aktualisieren] und die Journal-Antwort über [method journal_entschieden] (oder das Signal
## `kommando_entschieden` des Ports, falls er es hat) herein.
##
## - Prüfen: [method oeffnen] und jede neue Snapshot-ID ([method snapshot]) prüfen jedes Feld mit
##   [method KommandoPort.kommando_pruefen]; bei gleicher Snapshot-ID wird nicht erneut geprüft. Prüfen ist wirkungsfrei
##   und vergibt keine Eingriffs-ID. Ein abgelehntes Feld ist gesperrt und trägt den Satz des besitzenden Systems.
## - Wählen: Ein Tipp wählt, ein zweiter auf dieselbe Wahl hebt sie auf. Der Zähler wählt, solange das Ziel von der
##   aktuellen Zahl abweicht. Kein Tipp sendet.
## - Senden: Nur [method bestaetigen] sendet über [method KommandoPort.kommando_senden]. Immer nur ein Kommando unterwegs;
##   ein zweites lehnt der Weg selbst mit `wartet_auf_sicherung` ab, ohne den Kern zu erreichen.
## - Warten: Ab dem Senden nimmt der Weg keine Eingabe an und setzt [constant EingabeSperre.Grund.JOURNAL]; der Knopf
##   steht im Druckzustand, ab `sichern_verzug_ms` mit „Wird gesichert“. Angenommen: Eintrag „Maßnahme gesetzt“, Wahl
##   aufgehoben, Sheet offen. Abgelehnt (etwa `nicht_gesichert`): Text des Kerns am Knopf, die Wahl bleibt.
## - Nicht Live (EO Story 006, Regel 12, TR-oberflaeche-004): [method kern_zustand_setzen] mit dem Zustand aus
##   `LesesichtPort.kern_status()`. Außerhalb von Live ist der Primärknopf gesperrt und trägt „Netz holt auf“ (Satz des
##   Grunds [constant GRUND_NICHT_LIVE] über `grund_text`), die Wahl bleibt, Prüfungen neuer Snapshots warten, und
##   [method senden] erreicht den Kern nicht. Ansehen und Wählen bleiben möglich. Nach der Rückkehr zu Live prüft der Weg
##   alle Felder neu. [method verwerfen] hebt die Wahl ohne Kommando auf (neuer Besuch).
##
## Einhängen (Story 006): Die [Oberflaeche] hält je Sheet im Stapel einen Weg ([method Oberflaeche.kommando_weg]), reicht
## je Bild Snapshot-ID, Kernzustand und Zeit herein und ruft [method loesen], wenn das Sheet den Stapel verlässt.
class_name KommandoWeg
extends RefCounted

## Darstellungszustand des Primärknopfs (eigener Zustand, nicht Godot-Fokus; Dual-Focus 4.6).
enum Knopf { GESPERRT, FREI, DRUCK, SICHERN }

## Kommandoarten, die ein Eingriff sind und eine Eingriffs-ID tragen (GDD Nachweis Regel 1, ADR-0005 §4). `schiff_kaufen` und
## `region_erschliessen` tragen die ID 0.
const ARTEN_EINGRIFF: Array[StringName] = [Liniennetz.ART_TAKT_SETZEN, SchiffeApi.ART_SCHIFFSZAHL_SETZEN,
		EngpassApi.ART_GRUNDSATZ_SETZEN, Investitionen.ART_LINIE_KAUFEN, Investitionen.ART_KAI_KAUFEN,
		Liniennetz.ART_LINIE_AUFLOESEN]
## Grund der eigenen Ablehnung eines zweiten Kommandos (gleich dem Grund des Kerns, ADR-0005 §4).
const GRUND_WARTET: StringName = KommandoDienst.GRUND_WARTET
## Kein Feld gewählt.
const KEINE_WAHL: int = -1
## Index der Wahl, wenn der Zähler gewählt ist.
const WAHL_ZAEHLER: int = -2
## Grund der Sperre außerhalb von Live (gleich dem Grund des Kerns); `grund_text` löst ihn zu „Netz holt auf“ auf
## (Text `bm_nicht_live` von Brennpunkte und Maßnahmen).
const GRUND_NICHT_LIVE: StringName = KernZustand.GRUND_NICHT_LIVE

## Das Kommando ist angenommen und im Journal gesichert.
signal angenommen(kommando: Kommando, ergebnis: PruefErgebnis)
## Das gesendete Kommando ist abgelehnt (sofort oder nach dem Journal, etwa `nicht_gesichert`).
signal abgelehnt(kommando: Kommando, ergebnis: PruefErgebnis)
## Wahl, Feldzustand oder Knopf haben sich geändert; das Sheet zeichnet neu.
signal geaendert


## Werte des Kommandowegs aus `assets/data/darstellung/kommando_weg.json` (Game Feel „Senden bis Antwort“).
class Werte:
	extends RefCounted

	## Pfad der Werte-Datei.
	const DATEI: String = "res://assets/data/darstellung/kommando_weg.json"

	## Wartezeit bis „Wird gesichert“ in ms (Startwert 100, Bereich 50 bis 300).
	var sichern_verzug_ms: int = 0
	## Texte nach Schlüssel `eo_*`.
	var texte: Dictionary[String, String] = {}

	## Liest [param roh]; `null` bei ungültigem JSON, fehlendem Feld oder Verzug außerhalb seines Bereichs.
	static func aus_text(roh: String) -> Werte:
		var daten: Variant = JSON.parse_string(roh)
		if not (daten is Dictionary):
			return null
		var d: Dictionary = daten
		for feld: String in ["sichern_verzug_ms", "sichern_verzug_min_ms", "sichern_verzug_max_ms"]:
			var wert: Variant = d.get(feld)
			if not (wert is float or wert is int) or not is_equal_approx(float(wert), roundf(float(wert))):
				return null
		var verzug: int = int(d["sichern_verzug_ms"])
		if verzug < int(d["sichern_verzug_min_ms"]) or verzug > int(d["sichern_verzug_max_ms"]):
			return null
		if not (d.get("texte") is Dictionary):
			return null
		var w: Werte = Werte.new()
		w.sichern_verzug_ms = verzug
		var t: Dictionary = d["texte"]
		for schluessel: String in ["eo_sichern", "eo_gesetzt"]:
			if not (t.get(schluessel) is String):
				return null
			w.texte[schluessel] = t[schluessel]
		return w


var _port: KommandoPort
var _werte: Werte
var _sperre: EingabeSperre
var _grund_text: Callable

var _kandidaten: Array[Kommando] = []
var _ergebnisse: Array[PruefErgebnis] = []
var _snapshot_id: int = -1
var _snapshot_offen: bool = false
var _wahl: int = KEINE_WAHL
var _gesetzt: Dictionary[int, bool] = {}

var _zaehler_da: bool = false
var _zaehler_aktuell: int = 0
var _zaehler_ziel: int = 0
var _zaehler_min: int = 0
var _zaehler_max: int = 0
var _zaehler_kommando: Callable

var _unterwegs: Kommando = null
var _unterwegs_wahl: int = KEINE_WAHL
var _gesendet_ms: int = 0
var _sichern: bool = false
var _knopf_text: String = ""
var _live: bool = true


## [param port]: Kommandoweg des Kerns. [param werte]: geprüfte Werte. [param sperre]: zentrale Eingabesperre (optional,
## sonst null). [param grund_text]: `func(grund: StringName) -> String` liefert den Satz des besitzenden Systems bzw. des
## Kerns zu einem Ablehnungsgrund. Hat [param port] das Signal `kommando_entschieden(ergebnis)`, hört der Weg darauf.
func _init(port: KommandoPort, werte: Werte, sperre: EingabeSperre, grund_text: Callable) -> void:
	_port = port
	_werte = werte
	_sperre = sperre
	_grund_text = grund_text
	if _port.has_signal(&"kommando_entschieden"):
		_port.connect(&"kommando_entschieden", journal_entschieden)


## Öffnet das Sheet mit [param kandidaten] (Felder in Anzeigereihenfolge) zum Snapshot [param snapshot_id]: setzt Wahl,
## Zähler und Einträge zurück und prüft jedes Feld (Regel 9).
func oeffnen(snapshot_id: int, kandidaten: Array[Kommando]) -> void:
	_kandidaten = kandidaten.duplicate()
	_wahl = KEINE_WAHL
	_gesetzt.clear()
	_zaehler_da = false
	_knopf_text = ""
	_pruefen(snapshot_id)
	geaendert.emit()


## Meldet den Snapshot [param snapshot_id]. Bei unveränderter ID geschieht nichts; sonst prüft der Weg alle Felder neu.
## Während des Wartens auf das Journal und außerhalb von Live wird die Prüfung zurückgestellt. Eine Wahl auf einem jetzt
## gesperrten Feld fällt weg. Ist [param kandidaten] ein `Array[Kommando]`, ersetzt es den Katalog (neu gelesen, Wunsch
## der Stories 007 und 008): Wahl und „Maßnahme gesetzt“ folgen dem gleichen Kommando (gleiche Art und Nutzdaten) an seine
## neue Stelle oder fallen weg, und der Weg prüft auch bei gleicher ID neu.
func snapshot(snapshot_id: int, kandidaten: Variant = null) -> void:
	if kandidaten is Array:
		_katalog_ersetzen(kandidaten)
		_snapshot_id = -1
	if snapshot_id == _snapshot_id:
		return
	if wartet() or not _live:
		_snapshot_offen = true
		_snapshot_id = snapshot_id
		return
	_pruefen(snapshot_id)
	geaendert.emit()


## Richtet den Zähler mit Zielzahl ein (Regel 10, P8): [param aktuell] ist die aktuelle Zahl, [param minimum] und
## [param maximum] die Grenzen (aus Schiffe und Reisen), [param kommando_zu]: `func(ziel: int) -> Kommando`.
func zaehler_einrichten(aktuell: int, minimum: int, maximum: int, kommando_zu: Callable) -> void:
	_zaehler_da = true
	_zaehler_aktuell = aktuell
	_zaehler_ziel = aktuell
	_zaehler_min = minimum
	_zaehler_max = maximum
	_zaehler_kommando = kommando_zu
	if _wahl == WAHL_ZAEHLER:
		_wahl = KEINE_WAHL
	geaendert.emit()


## Tipp auf Feld [param index]: wählt es oder hebt die eigene Wahl auf. Ohne Wirkung auf gesperrte Felder und solange der
## Weg keine Eingabe annimmt. Liefert true, wenn sich die Wahl geändert hat. Sendet nie.
func tippen(index: int) -> bool:
	if not nimmt_eingabe() or index < 0 or index >= _kandidaten.size() or feld_gesperrt(index):
		return false
	if _wahl == index:
		_wahl = KEINE_WAHL
	else:
		_wahl = index
		_zaehler_ziel = _zaehler_aktuell
	_knopf_text = ""
	geaendert.emit()
	return true


## Tipp auf + ([param schritt] 1) oder − ([param schritt] -1) des Zählers. Das Ziel bleibt in den Grenzen; die Wahl besteht,
## solange das Ziel von der aktuellen Zahl abweicht. Liefert true, wenn sich das Ziel geändert hat.
func zaehler_tippen(schritt: int) -> bool:
	if not nimmt_eingabe() or not _zaehler_da:
		return false
	var ziel: int = clampi(_zaehler_ziel + schritt, _zaehler_min, _zaehler_max)
	if ziel == _zaehler_ziel:
		return false
	_zaehler_ziel = ziel
	_wahl = WAHL_ZAEHLER if ziel != _zaehler_aktuell else KEINE_WAHL
	_knopf_text = ""
	geaendert.emit()
	return true


## Tipp auf den Primärknopf zur Zeit [param jetzt_ms]: sendet das gewählte Kommando. Liefert das Ergebnis des Sendens oder
## null, wenn der Knopf gesperrt ist.
func bestaetigen(jetzt_ms: int) -> PruefErgebnis:
	if knopf() != Knopf.FREI:
		return null
	return senden(gewaehltes_kommando(), jetzt_ms)


## Sendet [param kommando] zur Zeit [param jetzt_ms] (auch Test-Hook). Ist schon ein Kommando unterwegs, lehnt der Weg mit
## [constant GRUND_WARTET] ab und der Kern erhält nichts.
func senden(kommando: Kommando, jetzt_ms: int) -> PruefErgebnis:
	if wartet() or not _live:
		var e: PruefErgebnis = PruefErgebnis.new()
		e.grund = GRUND_WARTET if wartet() else GRUND_NICHT_LIVE
		return e
	_unterwegs = kommando
	_unterwegs_wahl = _wahl
	_gesendet_ms = jetzt_ms
	_sichern = false
	_knopf_text = ""
	_sperre_setzen(true)
	var ergebnis: PruefErgebnis = _port.kommando_senden(_mit_eingriff(kommando))
	if ergebnis.offen:
		geaendert.emit()
		return ergebnis
	journal_entschieden(ergebnis)
	return ergebnis


## Zeit [param jetzt_ms] für den Wechsel vom Druckzustand zu „Wird gesichert“ (ab `sichern_verzug_ms`).
func aktualisieren(jetzt_ms: int) -> void:
	if wartet() and not _sichern and jetzt_ms - _gesendet_ms >= _werte.sichern_verzug_ms:
		_sichern = true
		geaendert.emit()


## Endgültige Antwort des Kerns auf das unterwegs befindliche Kommando (Journal bestätigt oder abgelehnt).
func journal_entschieden(ergebnis: PruefErgebnis) -> void:
	if not wartet() or ergebnis.offen:
		return
	var kommando: Kommando = _unterwegs
	var wahl_vorher: int = _unterwegs_wahl
	_unterwegs = null
	_unterwegs_wahl = KEINE_WAHL
	_sichern = false
	_sperre_setzen(false)
	if ergebnis.angenommen:
		if wahl_vorher >= 0:
			_gesetzt[wahl_vorher] = true
		elif wahl_vorher == WAHL_ZAEHLER:
			_zaehler_aktuell = _zaehler_ziel
		_wahl = KEINE_WAHL
		_knopf_text = ""
	else:
		_knopf_text = _text_zu(ergebnis.grund)
	if _snapshot_offen and _live:
		_pruefen(_snapshot_id)
	if ergebnis.angenommen:
		angenommen.emit(kommando, ergebnis)
	else:
		abgelehnt.emit(kommando, ergebnis)
	geaendert.emit()


## Meldet den Zustand des Kerns [param zustand] (aus `LesesichtPort.kern_status().zustand`, [KernZustand]). Nur
## [constant KernZustand.LIVE] gibt den Primärknopf frei. Der Wechsel zurück zu Live prüft alle Felder neu (während des
## Wartens erst nach der Antwort des Journals). Die Wahl bleibt bei jedem Wechsel bestehen, solange ihr Feld frei bleibt.
func kern_zustand_setzen(zustand: StringName) -> void:
	var live: bool = zustand == KernZustand.LIVE
	if live == _live:
		return
	_live = live
	if live and not _kandidaten.is_empty():
		if wartet():
			_snapshot_offen = true
		else:
			_pruefen(_snapshot_id)
	geaendert.emit()


## Wahr, solange der zuletzt gemeldete Kernzustand Live ist.
func kern_live() -> bool:
	return _live


## Verwirft Wahl, Zielzahl des Zählers und Knopftext ohne Kommando (Edge Case „neuer Besuch“). Ein unterwegs
## befindliches Kommando bleibt davon unberührt.
func verwerfen() -> void:
	_wahl = KEINE_WAHL
	_zaehler_ziel = _zaehler_aktuell
	_knopf_text = ""
	geaendert.emit()


## Trennt den Weg vom Port und gibt die Sperre des Journals frei, wenn das Sheet den Stapel verlässt.
func loesen() -> void:
	if _port.has_signal(&"kommando_entschieden") and _port.is_connected(&"kommando_entschieden", journal_entschieden):
		_port.disconnect(&"kommando_entschieden", journal_entschieden)
	if wartet():
		_sperre_setzen(false)


## Wahr, solange ein Kommando auf die Antwort des Journals wartet.
func wartet() -> bool:
	return _unterwegs != null


## Wahr, wenn Tipps auf Felder, Zähler, Griff und Karte wirken dürfen (nicht während des Wartens auf das Journal).
func nimmt_eingabe() -> bool:
	return not wartet()


## Index der Wahl: Feldindex, [constant WAHL_ZAEHLER] oder [constant KEINE_WAHL].
func wahl() -> int:
	return _wahl


## Wahr, wenn Feld [param index] gewählt ist (Umriss 3 dp Knochenweiß, keine Füllung zeichnet das Sheet).
func gewaehlt(index: int) -> bool:
	return _wahl == index


## Das Kommando der Wahl; null ohne Wahl.
func gewaehltes_kommando() -> Kommando:
	if _wahl >= 0:
		return _kandidaten[_wahl]
	if _wahl == WAHL_ZAEHLER:
		return _zaehler_kommando.call(_zaehler_ziel)
	return null


## Zielzahl des Zählers.
func zaehler_ziel() -> int:
	return _zaehler_ziel


## Wahr, wenn Feld [param index] bei der letzten Prüfung abgelehnt wurde (gedimmt).
func feld_gesperrt(index: int) -> bool:
	return not _ergebnisse[index].angenommen


## Grund, aus dem Feld [param index] bei der letzten Prüfung abgelehnt wurde; `&""`, wenn es frei ist.
func feld_grund(index: int) -> StringName:
	return _ergebnisse[index].grund if feld_gesperrt(index) else &""


## Satz am Feld [param index]: Grund der Sperre, „Maßnahme gesetzt“ nach der Annahme, sonst leer.
func feld_text(index: int) -> String:
	if _gesetzt.get(index, false):
		return _werte.texte["eo_gesetzt"]
	if feld_gesperrt(index):
		return _text_zu(_ergebnisse[index].grund)
	return ""


## Wahr, wenn Feld [param index] nach einer Annahme die V-Kerbe und „Maßnahme gesetzt“ trägt.
func feld_gesetzt(index: int) -> bool:
	return _gesetzt.get(index, false)


## Geprüfte, freie und noch nicht gesetzte Kandidaten in Anzeigereihenfolge (für die Prognose, Story 007).
func offene_kandidaten() -> Array[Kommando]:
	var aus: Array[Kommando] = []
	for i: int in _kandidaten.size():
		if not feld_gesperrt(i) and not _gesetzt.get(i, false):
			aus.append(_kandidaten[i])
	return aus


## Zustand des Primärknopfs: gesperrt ohne Wahl oder unter einer Eingabesperre, Druck und „Wird gesichert“ beim Warten.
func knopf() -> Knopf:
	if wartet():
		return Knopf.SICHERN if _sichern else Knopf.DRUCK
	if _wahl == KEINE_WAHL or not senden_frei():
		return Knopf.GESPERRT
	return Knopf.FREI


## Wahr, wenn ein Kommando jetzt den Kern erreichen darf: nichts unterwegs, Kern Live, keine Eingabesperre (Regeln 11 und
## 12). Gilt auch ohne Wahl, etwa für den Bestätigungsstreifen.
func senden_frei() -> bool:
	return not wartet() and _live and not (_sperre != null and _sperre.primaerknoepfe_gesperrt())


## Text am Primärknopf, der den Text des Fachsystems ersetzt: „Wird gesichert“, außerhalb von Live „Netz holt auf“, der
## Text des Kerns nach einer Ablehnung (bis zur nächsten Eingabe), sonst leer.
func knopf_text() -> String:
	if wartet():
		return _werte.texte["eo_sichern"] if _sichern else ""
	if not _live:
		return _text_zu(GRUND_NICHT_LIVE)
	return _knopf_text


func _pruefen(snapshot_id: int) -> void:
	_snapshot_id = snapshot_id
	_snapshot_offen = false
	_ergebnisse.clear()
	for k: Kommando in _kandidaten:
		_ergebnisse.append(_port.kommando_pruefen(k))
	if _wahl >= 0 and feld_gesperrt(_wahl):
		_wahl = KEINE_WAHL


func _sperre_setzen(an: bool) -> void:
	if _sperre != null:
		_sperre.setzen(EingabeSperre.Grund.JOURNAL, an)


func _text_zu(grund: StringName) -> String:
	return _grund_text.call(grund)


func _katalog_ersetzen(neu_roh: Array) -> void:
	var neu: Array[Kommando] = []
	neu.assign(neu_roh)
	var gesetzt_neu: Dictionary[int, bool] = {}
	var wahl_neu: int = _wahl if _wahl < 0 else KEINE_WAHL
	for i: int in neu.size():
		for j: int in _kandidaten.size():
			if _gleich(neu[i], _kandidaten[j]):
				if j == _wahl:
					wahl_neu = i
				if _gesetzt.get(j, false):
					gesetzt_neu[i] = true
	_kandidaten = neu
	_gesetzt = gesetzt_neu
	_wahl = wahl_neu
	if _unterwegs_wahl >= 0:
		_unterwegs_wahl = KEINE_WAHL


# Kopie von [param kommando] mit Anforderung einer Eingriffs-ID, wenn seine Art ein Eingriff ist ([constant ARTEN_EINGRIFF]).
# Der Kandidat selbst bleibt unverändert: Snapshot- und Prognose-Vergleich lesen seine `nutzdaten`. Ganzzahl 1, denn das
# Journal kodiert kein `bool` und lehnte das Kommando mit `nicht_gesichert` ab.
func _mit_eingriff(kommando: Kommando) -> Kommando:
	if kommando == null or not ARTEN_EINGRIFF.has(kommando.art):
		return kommando
	var kopie: Kommando = KommandoLog.kopiere_kommando(kommando)
	kopie.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = 1
	return kopie


func _gleich(a: Kommando, b: Kommando) -> bool:
	return a.besitzer == b.besitzer and a.art == b.art and a.nutzdaten == b.nutzdaten
