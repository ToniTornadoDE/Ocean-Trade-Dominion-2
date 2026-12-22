## Kern-Seite des Ladens: Platzwahl-Ergebnis, beide Plätze ungültig, Schreibfehler
## (GDD Regel 26, ADR-0002 §6 und §9; Story 029).
##
## Die Platzwahl selbst (höchste Sicherungsnummer unter den gültigen, Rückfall auf den älteren)
## liegt hinter dem [SpeicherPort]; der Kern wertet nur das [LadeErgebnis] aus. Eine Laufzeit-
## Verdrahtung in [Kern] gibt es noch nicht (Story 030 und 032); die Klasse hängt nur am Port.
##
## Laden: [method starten] ruft den Port. [method bereit] ist nur bei L1 wahr. Bei L2 (leer) und
## L6 (beide Plätze ungültig) bleibt der Kern in Laden: dieser Ablauf schreibt nichts, auch keinen
## Platz, und eine neue Welt entsteht erst nach [method neue_welt_bestaetigen].
##
## Sichern: [method platz_sichern] schreibt einen Platz. Scheitert ein Schreibvorgang, bleibt der
## andere Platz erhalten und [method nicht_gesichert] gilt bis zum nächsten bestätigten Platz.
## Journal-Einträge unter [code]log_ende[/code] werden erst gekürzt, wenn die beiden zuletzt
## bestätigten Plätze sie enthalten (Regel 26: "beide Plätze enthalten sie und beide Schreibvorgänge
## bestätigt").
class_name Laden
extends RefCounted

## Die Antwort des Ladens ist eingetroffen; [param bereit] ist true nur bei L1.
signal abgeschlossen(bereit: bool)

## Ein von [method platz_sichern] gestarteter Platzauftrag wurde beantwortet; [param ok] ist true bei `ok`.
## Nur eigene Aufträge melden sich hier, fremde Antworten (Journal, kleine Einträge) nie.
signal platz_beantwortet(ok: bool)

var _speicher: SpeicherPort
var _ergebnis: LadeErgebnis
var _neue_welt_bestaetigt: bool = false
var _nicht_gesichert: bool = false
var _im_aufruf: bool = false
# Auftrags-ID -> log_ende des Platzes, solange unbestätigt.
var _offen: Dictionary = {}
# Antworten, die vor der Rückgabe der Auftrags-ID eintrafen: [id, ergebnis].
var _vorab: Array[Array] = []
# log_ende der bestätigten Plätze, ältester zuerst; es bleiben höchstens zwei.
var _bestaetigt: Array[int] = []
var _gekuerzt_bis: int = 0
# Übernahme beim Kern (Story 049): gerufen bei L1, bevor [signal abgeschlossen] kommt.
var _uebernahme: Callable = Callable()


## Bindet den Ablauf an [param speicher] und lauscht auf [signal SpeicherPort.geladen] und
## [signal SpeicherPort.geschrieben].
func _init(speicher: SpeicherPort) -> void:
	_speicher = speicher
	_speicher.geladen.connect(_auf_geladen)
	_speicher.geschrieben.connect(_auf_geschrieben)


## Bindet die Übernahme des Kerns (Schritte 7 bis 11): [param uebernahme]
## ([code]func() -> void[/code]) läuft bei L1 vor [signal abgeschlossen]. Bei L2 und L4 bis L9 läuft sie
## nie; der Kern bleibt in Laden und nichts wird übernommen oder geschrieben.
func uebernahme_anbinden(uebernahme: Callable) -> void:
	_uebernahme = uebernahme


## Beginnt das Laden (Schritte 2 bis 6 liegen beim Spielstand); die Antwort kommt über den Port.
func starten(regeln: Regeldaten) -> void:
	_ergebnis = null
	_neue_welt_bestaetigt = false
	_speicher.laden_starten(regeln)


## Das letzte [LadeErgebnis]; null, solange keines eintraf.
func ergebnis() -> LadeErgebnis:
	return _ergebnis


## true nur, wenn ein gültiger Platz geladen wurde (L1).
func bereit() -> bool:
	return _ergebnis != null and _ergebnis.code == &"L1"


## true, wenn kein gültiger Platz da ist und die Gründung folgen darf: L2 (leer, App), L6 (beide ungültig) und L10 (Speichern
## nicht möglich; danach folgt das Gründungsblatt wie bei „leer“). L6 zählt zugleich als
## [method gescheitert] (Simulationskern AC-42 und AC-46); alle anderen Codes erfüllen genau ein Prädikat.
func ohne_platz() -> bool:
	return _ergebnis != null and _ergebnis.code in [&"L2", &"L6", &"L10"]


## true bei L3 (leer, im Tab): der Einstieg führt zur Installationsanleitung und nie zur Gründung
## (GDD Einstieg Regel 2). [method neue_welt_bestaetigen] wirkt dabei nicht.
func zur_anleitung() -> bool:
	return _ergebnis != null and _ergebnis.code == &"L3"


## true, wenn das Laden scheiterte (L4 bis L9, L11, L12). Der Kern bleibt in Laden; die Quellen erhielten
## keinen Wert, die Plätze blieben unberührt, und dieser Ablauf schreibt nichts (Regel 26, AC-46).
## Das gilt für eine neuere Schema-Version (L4), einen scheiternden Abschnitt oder eine entfallene
## Ereignisart ohne Migration (L5) und Regeldaten mit Phase 255 (die Meldung des Laders, L7).
## L11 `woanders_geoeffnet` (Platz in einem anderen Tab geöffnet) und L12 `lesen_gescheitert`
## (Lesen des Speichers scheiterte) gehören ebenfalls dazu (Story 045).
func gescheitert() -> bool:
	if _ergebnis == null:
		return false
	return _ergebnis.code in [&"L4", &"L5", &"L6", &"L7", &"L8", &"L9", &"L11", &"L12"]


## Der Grund des gescheiterten Ladens; &"" ohne Ergebnis.
func grund() -> StringName:
	return _ergebnis.grund if _ergebnis != null else &""


## Der Nutzer bestätigt ausdrücklich eine neue Welt. Wirkt nur bei [method ohne_platz]; gibt dann true.
func neue_welt_bestaetigen() -> bool:
	if not ohne_platz():
		return false
	_neue_welt_bestaetigt = true
	return true


## true nur nach [method neue_welt_bestaetigen]; ohne Bestätigung entsteht keine neue Welt.
func neue_welt_erlaubt() -> bool:
	return _neue_welt_bestaetigt


## true seit einem gescheiterten Schreibvorgang, bis der nächste Platz bestätigt ist.
func nicht_gesichert() -> bool:
	return _nicht_gesichert


## Bis hierher (ausschließlich) hat der Kern das Journal gekürzt; 0, wenn noch nie.
func gekuerzt_bis() -> int:
	return _gekuerzt_bis


## Schreibt einen Platz. [param log_ende] ist der erste Log-Index, den der Platz nicht mehr enthält:
## Einträge darunter sind in den Zustand eingearbeitet. Der Platz darf nur am Ereignisrand und ohne
## offenen Journal-Eintrag geschrieben werden; das sichert der Aufrufer zu. Mit [param c_max_us] größer 0 (Klasse B)
## kodiert der Speicher in Scheiben ([method SpeicherPort.platz_schreiben_in_scheiben], Story spielstand/048);
## sonst in einem Zug.
func platz_sichern(abschnitte: Dictionary, kopf: PlatzKopf, log_ende: int, c_max_us: int = 0) -> void:
	_vorab.clear()
	_im_aufruf = true
	# Auch in einem Zug braucht der Spielstand das Log-Ende: Ohne es kürzt er das Journal nie (Regel 9).
	var id: int = _speicher.platz_schreiben_in_scheiben(abschnitte, kopf, c_max_us, log_ende)
	_im_aufruf = false
	if id < 0:
		# Der Speicher nahm den Auftrag nicht an (fracht/026 AC-B5): wie `gescheitert`, nichts bleibt offen.
		_vorab.clear()
		platz_beantwortet.emit(false)
		_nicht_gesichert = true
		return
	_offen[id] = log_ende
	var antworten: Array[Array] = _vorab.duplicate()
	_vorab.clear()
	for antwort: Array in antworten:
		_verarbeiten(antwort[0], antwort[1])


func _auf_geladen(ergebnis: LadeErgebnis) -> void:
	_ergebnis = ergebnis
	if bereit() and _uebernahme.is_valid():
		_uebernahme.call()
	abgeschlossen.emit(bereit())


func _auf_geschrieben(auftrag_id: int, ergebnis: StringName) -> void:
	if _im_aufruf:
		_vorab.append([auftrag_id, ergebnis])
	else:
		_verarbeiten(auftrag_id, ergebnis)


func _verarbeiten(auftrag_id: int, ergebnis: StringName) -> void:
	if not _offen.has(auftrag_id):
		return
	var log_ende: int = _offen[auftrag_id]
	_offen.erase(auftrag_id)
	platz_beantwortet.emit(ergebnis == &"ok")
	if ergebnis != &"ok":
		_nicht_gesichert = true
		return
	_nicht_gesichert = false
	_bestaetigt.append(log_ende)
	if _bestaetigt.size() > 2:
		_bestaetigt.pop_front()
	if _bestaetigt.size() < 2:
		return
	var gemeinsam: int = mini(_bestaetigt[0], _bestaetigt[1])
	if gemeinsam > _gekuerzt_bis:
		_gekuerzt_bis = gemeinsam
		_speicher.journal_kuerzen(gemeinsam)
