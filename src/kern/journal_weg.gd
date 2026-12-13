## Weg eines Spielerkommandos in das Journal (GDD Regeln 11 und 26, ADR-0002 §3 und §6).
##
## Der Weg hängt den Eintrag über den [SpeicherPort] an und hält fest, ob die Bestätigung noch
## aussteht. Der Speicher antwortet asynchron über [signal SpeicherPort.geschrieben]; der Kern
## wartet über diesen Zustand, nicht über eine Uhr. Ein Schreiben gilt erst mit der Antwort
## [code]ok[/code] als erfolgt. Jede andere Antwort ist ein Scheitern (Grund [constant GRUND_NICHT_GESICHERT]).
## Antwortet der Speicher noch innerhalb des Aufrufs, steht das Ergebnis schon bei der Rückkehr von
## [method anhaengen] fest und [signal abgeschlossen] bleibt aus; sonst kommt es mit der Antwort.
## Frist und „Sichern hängt“ gehören nicht hierher (Story 028).
class_name JournalWeg
extends RefCounted

## Ablehnung: Das Journal-Schreiben scheiterte, das Kommando wirkt nicht.
const GRUND_NICHT_GESICHERT: StringName = &"nicht_gesichert"
## Ablehnung: Ein Journal-Eintrag ist offen; kein weiteres Spielerkommando wird angenommen.
const GRUND_WARTET: StringName = &"wartet_auf_sicherung"

## Die Bestätigung eines offenen Eintrags ist später eingetroffen; [param gesichert] ist true bei [code]ok[/code].
signal abgeschlossen(gesichert: bool)

var _speicher: SpeicherPort
var _offen: bool = false
var _gesichert: bool = false
var _im_aufruf: bool = false
var _erwartet_id: int = -1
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
	_vorab.clear()
	_im_aufruf = true
	var id: int = _speicher.journal_anhaengen(log_index, kommando)
	_erwartet_id = id
	for antwort: Array in _vorab:
		if antwort[0] == id:
			_abschliessen(antwort[1] == &"ok")
			break
	_vorab.clear()
	_im_aufruf = false


func _auf_geschrieben(auftrag_id: int, ergebnis: StringName) -> void:
	if not _offen:
		return
	if _erwartet_id == -1:
		_vorab.append([auftrag_id, ergebnis])
	elif auftrag_id == _erwartet_id:
		_abschliessen(ergebnis == &"ok")


func _abschliessen(gesichert_: bool) -> void:
	_offen = false
	_gesichert = gesichert_
	if not _im_aufruf:
		abgeschlossen.emit(gesichert_)
