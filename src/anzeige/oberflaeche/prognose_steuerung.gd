## Prognose-Steuerung der Entscheidungs-Oberfläche (EO Story 007; GDD Entscheidungs-Oberfläche Regeln 3, 14, 15; AC-10,
## AC-19; TR-oberflaeche-005; ADR-0006 §2). Nur die EO hält den [PrognosePort]: Die Steuerung liefert höchstens N Kandidaten
## und meldet Öffnen, Schließen, Überdecken, „‹ Zurück“, Wahl und „Katalog neu lesen“. Sie merkt sich die letzte
## Anforderungsnummer und lässt keine ältere Prognose-Lesesicht durch.
##
## Die Kandidatenlisten reicht der Aufrufer herein, für das Brennpunkt-Sheet [method KommandoWeg.offene_kandidaten]
## (geprüft, frei, nicht gesetzt). Zwei Listen gelten als gleich, wenn sie je Position dieselbe Art und dieselben
## Nutzdaten tragen (Regel 15: andere Kommandos, andere Ziele oder andere Reihenfolge ändern die Liste); Zeitstempel und
## Eingriffs-ID zählen nicht, weil jeder Snapshot neue Objekte baut.
class_name PrognoseSteuerung
extends RefCounted

## Anlässe von [method PrognosePort.lauf_anfordern] und [method PrognosePort.lauf_verwerfen].
const ANLASS_OEFFNEN: StringName = &"oeffnen"
const ANLASS_WAHL: StringName = &"wahl"
const ANLASS_ZURUECK: StringName = &"zurueck"
const ANLASS_KATALOG_NEU: StringName = &"katalog_neu"
const ANLASS_SCHLIESSEN: StringName = &"schliessen"
const ANLASS_UEBERDECKT: StringName = &"ueberdeckt"
## Quelle des Brennpunkt-Sheets (die anderen Quellen nennt [PrognosePort]).
const QUELLE_BRENNPUNKT: StringName = &"brennpunkt"
## Anforderungsnummer, solange noch kein Lauf angefordert wurde.
const KEINE_NUMMER: int = 0

var _port: PrognosePort
var _n: int = 0
var _quelle: StringName = &""
## Kandidatenliste des laufenden Laufs (bei einem Bestätigen die von der Prognose selbst gefilterte Liste).
var _liste: Array[Kommando] = []
var _offen: bool = false
var _ueberdeckt: bool = false
var _lauf_aktiv: bool = false
var _nummer: int = KEINE_NUMMER


## [param port]: Steuerweg in die Prognose. [param n_felder]: höchstens so viele Kandidaten (Regel 3; Stellschraube
## `massnahmen_je_brennpunkt`, vom Aufrufer gelesen), größer 0.
func _init(port: PrognosePort, n_felder: int) -> void:
	assert(n_felder > 0, "n_felder muss größer 0 sein")
	_port = port
	_n = n_felder


## Die ersten [param n] Einträge von [param katalog] in Lieferreihenfolge: die Maßnahmen-Felder eines Screens (Regel 3).
static func felder(katalog: Array[Kommando], n: int) -> Array[Kommando]:
	var aus: Array[Kommando] = []
	aus.assign(katalog.slice(0, maxi(n, 0)))
	return aus


## Wahr, wenn [param a] und [param b] gleich lang sind und je Position Art und Nutzdaten übereinstimmen.
static func listen_gleich(a: Array[Kommando], b: Array[Kommando]) -> bool:
	if a.size() != b.size():
		return false
	for i: int in a.size():
		if a[i].art != b[i].art or a[i].nutzdaten != b[i].nutzdaten:
			return false
	return true


## Öffnet die Oberfläche [param quelle] mit den offenen Kandidaten [param offene] (Regel 15: Lauf beim Öffnen). Ohne
## Kandidaten startet kein Lauf.
func oeffnen(quelle: StringName, offene: Array[Kommando]) -> void:
	_quelle = quelle
	_offen = true
	_ueberdeckt = false
	_anfordern(felder(offene, _n), ANLASS_OEFFNEN)


## Neue Wahl in Grundsätze-Blatt, Linien-Panel oder „Nach dem Schiffskauf“ (Regel 14): genau [param kommando] ist der
## Kandidat. Ohne offene, unverdeckte Oberfläche geschieht nichts.
func waehlen(kommando: Kommando) -> void:
	if not _offen or _ueberdeckt:
		return
	var liste: Array[Kommando] = [kommando]
	_anfordern(liste, ANLASS_WAHL)


## Neuer Snapshot mit den neu gelesenen offenen Kandidaten [param offene] („Katalog neu lesen“, Regel 15): Nur bei
## geänderter Liste fordert die Steuerung einen Lauf an. Verdeckt oder geschlossen merkt sie sich nichts; „‹ Zurück“ liest
## neu.
func snapshot(offene: Array[Kommando]) -> void:
	if not _offen or _ueberdeckt:
		return
	var neu: Array[Kommando] = felder(offene, _n)
	if _lauf_aktiv and listen_gleich(neu, _liste):
		return
	if not _lauf_aktiv and neu.is_empty():
		return
	_anfordern(neu, ANLASS_KATALOG_NEU)


## Der Spieler hat [param kommando] bestätigt und der Kern hat es angenommen: Die Prognose startet den Lauf mit den übrigen
## Kandidaten selbst (Prognose Regel 10). Die Steuerung merkt sich diese Liste, damit ein folgendes „Katalog neu lesen“
## mit gleicher Liste keinen zweiten Lauf startet (ADR-0006 §2, Sonderfall Regel 15).
func bestaetigt(kommando: Kommando) -> void:
	var rest: Array[Kommando] = []
	for k: Kommando in _liste:
		# Nach Inhalt: Der Sender baut sein Kommando neu, es ist nicht dasselbe Objekt wie der Kandidat.
		if kommando == null or k.art != kommando.art or k.nutzdaten != kommando.nutzdaten:
			rest.append(k)
	_liste = rest
	_lauf_aktiv = not rest.is_empty()


## Eine Ebene 2 oder eine andere Oberfläche liegt oben: Der Lauf wird verworfen (Regel 15).
func ueberdecken() -> void:
	if not _offen or _ueberdeckt:
		return
	_ueberdeckt = true
	_verwerfen(ANLASS_UEBERDECKT)


## „‹ Zurück“ auf diese Oberfläche mit den aktuellen offenen Kandidaten [param offene]: Der Lauf startet neu.
func zurueck(offene: Array[Kommando]) -> void:
	if not _offen or not _ueberdeckt:
		return
	_ueberdeckt = false
	_anfordern(felder(offene, _n), ANLASS_ZURUECK)


## Die Oberfläche schließt: Der Lauf wird verworfen (Regel 15).
func schliessen() -> void:
	if not _offen:
		return
	_offen = false
	_ueberdeckt = false
	_verwerfen(ANLASS_SCHLIESSEN)


## Letzte von der Prognose vergebene Anforderungsnummer; [constant KEINE_NUMMER] vor der ersten.
func anforderungsnummer() -> int:
	return _nummer


## Wahr, wenn [param sicht] gezeigt werden darf: vorhanden und nicht älter als die letzte Anforderung (Control Manifest:
## kleinere Lesesichten nicht anzeigen). Eine größere Nummer stammt von einem selbst gestarteten Lauf nach dem Bestätigen.
func sicht_gilt(sicht: PrognoseLesesicht) -> bool:
	return _offen and not _ueberdeckt and sicht != null and _nummer != KEINE_NUMMER \
			and sicht.anforderungsnummer >= _nummer


## Die Angaben der Sicht [param sicht] zu [param kommando] (Abgleich nach Art und Nutzdaten mit der Liste des laufenden
## Laufs); `null`, wenn die Sicht nicht gilt oder das Kommando kein Kandidat ist.
func kandidat_zu(sicht: PrognoseLesesicht, kommando: Kommando) -> PrognoseLesesicht.Kandidat:
	if not sicht_gilt(sicht):
		return null
	var idx: int = -1
	for i: int in _liste.size():
		if _liste[i].art == kommando.art and _liste[i].nutzdaten == kommando.nutzdaten:
			idx = i
			break
	if idx < 0:
		return null
	for k: PrognoseLesesicht.Kandidat in sicht.kandidaten:
		if k.kandidat_idx == idx:
			return k
	return null


## Kandidaten des laufenden Laufs in Anzeigereihenfolge (Kopie).
func kandidaten() -> Array[Kommando]:
	return _liste.duplicate()


func _anfordern(liste: Array[Kommando], anlass: StringName) -> void:
	_liste = liste
	if liste.is_empty():
		# Keine Kandidaten mehr: kein Lauf. [PrognosePort] kennt nur „schliessen“ und „ueberdeckt“ als Anlass.
		if _lauf_aktiv:
			_verwerfen(ANLASS_SCHLIESSEN)
		return
	_nummer = _port.lauf_anfordern(_quelle, liste, anlass)
	_lauf_aktiv = true


func _verwerfen(anlass: StringName) -> void:
	_port.lauf_verwerfen(anlass)
	_lauf_aktiv = false
