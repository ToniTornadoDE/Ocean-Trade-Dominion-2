## Kern-Double mit verzögerter Journal-Bestätigung für den Kommandoweg (EO Story 005; GDD Entscheidungs-Oberfläche AC-16;
## Brennpunkte und Maßnahmen AC-27). Erweitert [EoFakeKern] um Ablehnung je Kommandoart beim Prüfen, um eine Verzögerung
## bis zur Antwort des Journals und um das Signal `kommando_entschieden` wie [KommandoDienst]. Meldet eine Annahme an die
## angeschlossene Prognose, wie es der Kern tut.
class_name EoFakeKernJournal
extends EoFakeKern

## Endgültige Antwort nach dem Journal, wie [signal KommandoDienst.kommando_entschieden].
signal kommando_entschieden(ergebnis: PruefErgebnis)

## Ablehnungsgrund beim Prüfen je Kommandoart; fehlt die Art, ist sie angenommen.
var pruef_gruende: Dictionary[StringName, StringName] = {}
## Verzögerung bis zur Antwort des Journals in ms; 0 antwortet sofort.
var verzug_ms: int = 0
## Grund der Journal-Antwort; leer heißt angenommen (etwa `nicht_gesichert`).
var journal_grund: StringName = &""
## Prognose, die eine Annahme erfährt (optional).
var prognose: PrognosePort = null
## Zuletzt vergebene Eingriffs-ID.
var letzte_id: int = 0

var _offen: Kommando = null
var _faellig_ms: int = 0
## Zeit des Doubles in ms; der Test setzt sie über [method zeit].
var jetzt_ms: int = 0


func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	geprueft.append(kommando)
	var e: PruefErgebnis = PruefErgebnis.new()
	e.grund = pruef_gruende.get(kommando.art, &"")
	e.angenommen = e.grund == &""
	return e


func kommando_senden(kommando: Kommando) -> PruefErgebnis:
	if _offen != null:
		var w: PruefErgebnis = PruefErgebnis.new()
		w.grund = KommandoDienst.GRUND_WARTET
		return w
	gesendet.append(kommando)
	if verzug_ms <= 0:
		return _ende(kommando)
	_offen = kommando
	_faellig_ms = jetzt_ms + verzug_ms
	var e: PruefErgebnis = PruefErgebnis.new()
	e.offen = true
	return e


## Setzt die Zeit auf [param ms]; ist die Verzögerung abgelaufen, kommt die Antwort über das Signal.
func zeit(ms: int) -> void:
	jetzt_ms = ms
	if _offen != null and ms >= _faellig_ms:
		var k: Kommando = _offen
		_offen = null
		kommando_entschieden.emit(_ende(k))


func _ende(kommando: Kommando) -> PruefErgebnis:
	var e: PruefErgebnis = PruefErgebnis.new()
	if journal_grund != &"":
		e.grund = journal_grund
		return e
	e.angenommen = true
	letzte_id += 1
	e.eingriff_id = letzte_id
	if prognose != null:
		prognose.kommando_angenommen(kommando)
	return e
