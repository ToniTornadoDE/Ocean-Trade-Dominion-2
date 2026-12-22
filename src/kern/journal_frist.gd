## Frist auf die Bestätigung eines Schreibens und „Sichern hängt“ (GDD Regeln 11 und 17, Edge Cases
## „Bestätigung eines Journal-Eintrags bleibt aus“; ADR-0002 §3 und §9, ADR-0003 §6; Story 028).
##
## Der Kern liest keine Uhr. Der Host meldet je Iteration den Stand seiner sichtbaren Zeit in
## Millisekunden über [method zeit_setzen] (in [Kern] als [code]sichtbare_zeit_setzen[/code]). Die Frist
## zählt nur Zeit, in der der Tab sichtbar ist: Zwischen [method sichtbarkeit_melden] mit false und dem
## nächsten Wert nach dem Wiedersichtbarwerden vergeht keine Frist. Je Meldung zählen höchstens
## [code]frist_bild_max_ms[/code] ([method bild_max_setzen]), damit lange Bilder nicht als Ausfall des Speichers
## gelten: Der Browser stellt die Schritte einer Transaktion nur zwischen den Bildern zu.
##
## Gewartet wird auf zwei Arten von Schreiben: den Journal-Eintrag eines Spielerkommandos
## ([JournalWeg]) und einen kleinen Eintrag ([method klein_schreiben], etwa die Zielzeit eines Öffnens).
## Läuft die Frist ab oder scheitert der kleine Eintrag, geht der Kern über
## [method KernZustand.sichern_haengt] nach Pausiert und verlässt es nur durch Neuladen. Der Weg schreibt
## dann nichts mehr; ob ein offenes Kommando gilt, zeigt beim Laden das Journal.
##
## Übergänge nach Pausiert warten auf die Bestätigung: [method sichtbarkeit_melden] hält ein Verstecken
## bei offenem Eintrag zurück und gibt es nach der Antwort frei; wird der Tab vorher wieder sichtbar,
## verfällt es. Nach einer bestätigten Antwort ruft die Frist den Nachlauf (in [Kern] die Zeitprüfung),
## damit ein Rückstand über [code]live_rueckstand_max_s[/code] erst danach nach Nachholen führt.
## Die Frist muss nach dem [KommandoDienst] an den [JournalWeg] gebunden werden, damit das Kommando
## vor dem Nachlauf wirkt.
class_name JournalFrist
extends RefCounted

## Die Frist ist abgelaufen oder ein kleiner Eintrag ist gescheitert; der Kern ist in Pausiert.
signal haengt_gemeldet
## Der kleine Eintrag ist bestätigt.
signal klein_bestaetigt(schluessel: StringName)

var _frist_ms: int
# Höchstwert je Meldung in ms; unter 1 zählt jede Meldung voll.
var _bild_max_ms: int = -1
var _zustand: KernZustand
var _weg: JournalWeg
var _speicher: SpeicherPort
var _nachlauf: Callable
var _sichtbar: bool = true
var _letzte_ms: int = -1
var _neu_sichtbar: bool = false
var _verbraucht_ms: int = 0
var _wartend: int = 0
var _verstecken_vorgemerkt: bool = false
var _anwenden: Callable
var _wiedergabe: bool = false
var _klein_offen: bool = false
var _klein_schluessel: StringName = &""
var _klein_id: int = 0
var _klein_id_da: bool = false
var _klein_vorab: Array[Array] = []


## [param frist_ms] ist [code]journal_frist_ms[/code] (Klasse B). [param weg] und [param speicher] dürfen null sein,
## wenn die jeweilige Art nicht gebraucht wird. [param nachlauf] läuft nach einer bestätigten Antwort.
func _init(frist_ms: int, zustand: KernZustand, weg: JournalWeg = null, speicher: SpeicherPort = null,
		nachlauf: Callable = Callable()) -> void:
	_frist_ms = frist_ms
	_zustand = zustand
	_weg = weg
	_speicher = speicher
	_nachlauf = nachlauf
	if _weg != null:
		_weg.offen_geworden.connect(_warten_beginnen)
		_weg.abgeschlossen.connect(_auf_weg_abgeschlossen)
	if _speicher != null:
		_speicher.geschrieben.connect(_auf_geschrieben)


## true, solange ein Schreiben auf seine Bestätigung wartet und die Frist läuft.
func offen() -> bool:
	return _wartend > 0


## true, nachdem die Frist ablief oder ein kleiner Eintrag scheiterte („Sichern hängt“).
func haengt() -> bool:
	return _zustand.haengt()


## Setzt [code]frist_bild_max_ms[/code] (Klasse B; ADR-0003 §6, Nachtrag „Lange Bilder“): So viele ms zählt eine Meldung
## höchstens. Ohne Aufruf oder mit einem Wert unter 1 zählt jede Meldung voll.
func bild_max_setzen(ms: int) -> void:
	_bild_max_ms = ms


## Sichtbare Zeit in ms, vom Host je Iteration gemeldet; sie läuft nur vorwärts. Verbraucht Frist, solange
## ein Schreiben wartet und der Tab sichtbar ist, je Meldung höchstens den Wert aus [method bild_max_setzen]; mehr als die Frist lässt den Kern nach Pausiert gehen.
func zeit_setzen(ms: int) -> void:
	if _letzte_ms >= 0 and _sichtbar and not _neu_sichtbar and _wartend > 0:
		var zuwachs_ms: int = maxi(0, ms - _letzte_ms)
		_verbraucht_ms += mini(zuwachs_ms, _bild_max_ms) if _bild_max_ms > 0 else zuwachs_ms
	_neu_sichtbar = false
	_letzte_ms = ms
	if _wartend > 0 and _verbraucht_ms > _frist_ms:
		_ablaufen()


## Meldet die Sichtbarkeit. Gibt true zurück, wenn die Frist die Meldung übernimmt: ein Verstecken bei
## offenem Eintrag (es wartet auf die Antwort) oder das Wiedersichtbarwerden, das ein solches Verstecken
## verwirft. Der Aufrufer wendet die Meldung dann nicht an. [param anwenden] ist der Aufruf, der sie
## später nachholt (in [Kern] [code]sichtbarkeit_setzen[/code]).
func sichtbarkeit_melden(sichtbar: bool, anwenden: Callable) -> bool:
	if _wiedergabe:
		return false
	if sichtbar:
		if not _sichtbar:
			_neu_sichtbar = true
		_sichtbar = true
		if _verstecken_vorgemerkt:
			_verstecken_vorgemerkt = false
			return true
		return false
	_sichtbar = false
	if _wartend > 0:
		_verstecken_vorgemerkt = true
		_anwenden = anwenden
		return true
	return false


## Schreibt [param wert] unter [param schluessel] in den Store klein und wartet auf die Bestätigung. Bis dahin
## gilt [method offen]; der Aufrufer rechnet nicht. Scheitert das Schreiben, geht der Kern nach „Sichern hängt“.
## Ein zweiter Aufruf bei offenem kleinen Eintrag ist ein Programmfehler und tut nichts.
func klein_schreiben(schluessel: StringName, wert: int) -> void:
	if _speicher == null or _klein_offen or _zustand.haengt():
		return
	_klein_offen = true
	_klein_schluessel = schluessel
	_klein_id_da = false
	_klein_vorab.clear()
	var id: int = _speicher.klein_schreiben(schluessel, wert)
	_klein_id = id
	_klein_id_da = true
	var antworten: Array[Array] = _klein_vorab.duplicate()
	_klein_vorab.clear()
	for antwort: Array in antworten:
		if antwort[0] == id:
			_klein_fertig(antwort[1] == &"ok")
			return
	_warten_beginnen()


## Löst die Frist von Weg und Speicher (Gründung einer neuen Welt, Story 051); eine späte Antwort zählt danach nicht.
func loesen() -> void:
	_wartend = 0
	_klein_offen = false
	_verstecken_vorgemerkt = false
	if _weg != null:
		if _weg.offen_geworden.is_connected(_warten_beginnen):
			_weg.offen_geworden.disconnect(_warten_beginnen)
		if _weg.abgeschlossen.is_connected(_auf_weg_abgeschlossen):
			_weg.abgeschlossen.disconnect(_auf_weg_abgeschlossen)
	if _speicher != null and _speicher.geschrieben.is_connected(_auf_geschrieben):
		_speicher.geschrieben.disconnect(_auf_geschrieben)


func _auf_geschrieben(auftrag_id: int, ergebnis: StringName) -> void:
	if not _klein_offen:
		return
	if not _klein_id_da:
		_klein_vorab.append([auftrag_id, ergebnis])
	elif auftrag_id == _klein_id:
		_klein_fertig(ergebnis == &"ok")


func _klein_fertig(gesichert: bool) -> void:
	if not _klein_offen:
		return
	_klein_offen = false
	if _zustand.haengt():
		return
	if _wartend > 0:
		_warten_beenden()
	if gesichert:
		klein_bestaetigt.emit(_klein_schluessel)
		_freigeben(true)
	else:
		_ablaufen()


func _auf_weg_abgeschlossen(gesichert: bool) -> void:
	if _wartend > 0:
		_warten_beenden()
	_freigeben(gesichert)


# Nach der Antwort: ein zurückgehaltenes Verstecken läuft jetzt; sonst nach einer Bestätigung der Nachlauf.
func _freigeben(gesichert: bool) -> void:
	if _wartend > 0:
		return
	if _verstecken_vorgemerkt:
		_verstecken_vorgemerkt = false
		_wiedergabe = true
		_anwenden.call(false)
		_wiedergabe = false
	elif gesichert and _nachlauf.is_valid():
		_nachlauf.call()


func _warten_beginnen() -> void:
	if _wartend == 0:
		_verbraucht_ms = 0
	_wartend += 1


func _warten_beenden() -> void:
	_wartend = maxi(0, _wartend - 1)


func _ablaufen() -> void:
	_wartend = 0
	_verstecken_vorgemerkt = false
	_klein_offen = false
	if _weg != null:
		_weg.haengt_setzen()
	if _zustand.sichern_haengt():
		haengt_gemeldet.emit()
