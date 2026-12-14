## Weg eines Spielerkommandos in das Journal (GDD Regeln 11 und 26, ADR-0002 §3 und §6).
##
## Der Weg hängt den Eintrag über den [SpeicherPort] an und hält fest, ob die Bestätigung noch
## aussteht. Der Speicher antwortet asynchron über [signal SpeicherPort.geschrieben]; der Kern
## wartet über diesen Zustand, nicht über eine Uhr. Ein Schreiben gilt erst mit der Antwort
## [code]ok[/code] als erfolgt. Jede andere Antwort ist ein Scheitern (Grund [constant GRUND_NICHT_GESICHERT]).
## Antwortet der Speicher noch innerhalb des Aufrufs, steht das Ergebnis schon bei der Rückkehr von
## [method anhaengen] fest und [signal abgeschlossen] bleibt aus; sonst kommt es mit der Antwort.
## Die Frist misst [JournalFrist] (Story 028); läuft sie ab, ruft sie [method haengt_setzen]: der Eintrag
## bleibt offen, spätere Antworten zählen nicht, und der Weg schreibt nichts mehr.
## Die Auftrags-ID -1 ist kein Sentinel mehr: [member _id_da] trennt „ID unbekannt“ von „Port gab -1“.
## Ein Port, der -1 liefert, hat keinen Auftrag; kein Treffer, keine Antwort, die Frist beendet das Warten.
class_name JournalWeg
extends RefCounted

## Ablehnung: Das Journal-Schreiben scheiterte, das Kommando wirkt nicht.
const GRUND_NICHT_GESICHERT: StringName = &"nicht_gesichert"
## Ablehnung: Ein Journal-Eintrag ist offen; kein weiteres Spielerkommando wird angenommen.
const GRUND_WARTET: StringName = &"wartet_auf_sicherung"
## Ablehnung: Die Frist des offenen Eintrags ist abgelaufen; ob das Kommando gilt, zeigt das Neuladen.
const GRUND_HAENGT: StringName = &"sichern_haengt"

## Die Bestätigung eines offenen Eintrags ist später eingetroffen; [param gesichert] ist true bei [code]ok[/code].
signal abgeschlossen(gesichert: bool)
## Ein Eintrag ist offen geblieben (die Antwort kam nicht innerhalb des Aufrufs von [method anhaengen]).
signal offen_geworden
## Die Frist lief ab: der offene Eintrag gilt erst nach dem Neuladen (Journal entscheidet).
signal haengt_geworden

var _speicher: SpeicherPort
var _offen: bool = false
var _gesichert: bool = false
var _im_aufruf: bool = false
var _erwartet_id: int = -1
var _id_da: bool = false
var _haengt: bool = false
# Antworten, die vor der Rückgabe der Auftrags-ID eintrafen: [id, ergebnis].
var _vorab: Array[Array] = []


func _init(speicher: SpeicherPort) -> void:
	_speicher = speicher
	_speicher.geschrieben.connect(_auf_geschrieben)


## true, solange ein Eintrag auf seine Bestätigung wartet.
func wartet() -> bool:
	return _offen


## Ergebnis des letzten abgeschlossenen Eintrags: true nur bei Bestätigung. Vor dem ersten Eintrag false.
func gesichert() -> bool:
	return _gesichert


## Hängt [param kommando] unter [param log_index] an das Journal an. Danach gilt [method wartet],
## es sei denn, die Antwort kam schon innerhalb des Aufrufs; dann gibt [method gesichert] das Ergebnis.
## Mit einem offenen Eintrag ist der Aufruf ein Programmfehler und tut nichts.
func anhaengen(log_index: int, kommando: Kommando) -> void:
	if _offen:
		return
	_offen = true
	_gesichert = false
	_erwartet_id = -1
	_id_da = false
	_vorab.clear()
	_im_aufruf = true
	var id: int = _speicher.journal_anhaengen(log_index, kommando)
	if id < 0:
		# Nicht angenommen (fracht/026 AC-B5): gescheitert, kein Eintrag bleibt offen, -1 wird nie erwartet.
		_id_da = true
		_vorab.clear()
		_abschliessen(false)
		_im_aufruf = false
		return
	_erwartet_id = id
	_id_da = true
	for antwort: Array in _vorab:
		if antwort[0] == id:
			_abschliessen(antwort[1] == &"ok")
			break
	_vorab.clear()
	_im_aufruf = false
	if _offen:
		offen_geworden.emit()


## Löst den Weg vom Speicher (Gründung einer neuen Welt, Story 051): spätere Antworten erreichen ihn nie mehr.
func loesen() -> void:
	if _speicher.geschrieben.is_connected(_auf_geschrieben):
		_speicher.geschrieben.disconnect(_auf_geschrieben)


## true, nachdem die Frist ablief; der Eintrag bleibt offen, der Weg nimmt nichts mehr an.
func haengt() -> bool:
	return _haengt


## Die Frist des offenen Eintrags ist abgelaufen. Ohne offenen Eintrag oder wenn schon gesetzt: ohne Wirkung.
func haengt_setzen() -> void:
	if not _offen or _haengt:
		return
	_haengt = true
	haengt_geworden.emit()


func _auf_geschrieben(auftrag_id: int, ergebnis: StringName) -> void:
	if not _offen or _haengt:
		return
	if not _id_da:
		_vorab.append([auftrag_id, ergebnis])
	elif auftrag_id == _erwartet_id and _erwartet_id != -1:
		_abschliessen(ergebnis == &"ok")


func _abschliessen(gesichert_: bool) -> void:
	_offen = false
	_gesichert = gesichert_
	if not _im_aufruf:
		abgeschlossen.emit(gesichert_)
