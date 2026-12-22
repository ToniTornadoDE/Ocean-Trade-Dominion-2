## Ablauf von Teil 1 der Führung (einstieg/012; GDD Einstieg Regeln 5 bis 8, UX-Spec `einstieg.md`, Schrittanzeige).
##
## Ohne Knoten: Welche Schritte es gibt und was sie sagen, steht hier; Hervorhebung und Sperre macht der [Teil1Anschluss],
## gezeichnet wird [signal schritt_gezeigt] von der [Textkarte]. Es gibt keinen Zeitgeber, ein Schritt steht bis zum Tipp.
class_name EinstiegTeil1
extends RefCounted

## Der Heimathafen.
const ART_HEIMATHAFEN: StringName = &"heimathafen"
## Die eigene Linie mit der kleinsten `quelle`.
const ART_STARTLINIE: StringName = &"startlinie"
## Der Rumpf des Startschiffs.
const ART_STARTSCHIFF: StringName = &"startschiff"
## Die Frachtpunkte am Heimathafen; ohne Punkte hebt der Schritt den Heimathafen hervor (Regel 7).
const ART_FRACHTPUNKTE: StringName = &"frachtpunkte"
## Die Pillenreihe der Leiste.
const ART_LEISTE: StringName = &"leiste"
## Das Band „Probe im Browser“; nur im Tab mit Speicher vorhanden.
const ART_HINWEISBAND: StringName = &"hinweisband"
## Alle Schritte in ihrer Reihenfolge.
const ARTEN: Array[StringName] = [ART_HEIMATHAFEN, ART_STARTLINIE, ART_STARTSCHIFF, ART_FRACHTPUNKTE, ART_LEISTE,
	ART_HINWEISBAND]

## Ein Schritt steht; die Textkarte zeigt ihn.
signal schritt_gezeigt(schritt: Schritt)
## Der Teil ist zu Ende, die Textkarte geht weg.
signal beendet


## Inhalt der Textkarte für einen Schritt.
class Schritt extends RefCounted:
	## Art des Schritts, einer der Werte `ART_*`.
	var art: StringName = &""
	## Titel der Karte.
	var titel: String = ""
	## Text mit eingesetzten Werten.
	var text: String = ""
	## Schrittanzeige, etwa „1 / 5“.
	var zaehler: String = ""
	## Aufschrift des linken Knopfs; leer heißt: kein Knopf.
	var links: String = ""
	## Aufschrift des rechten Knopfs.
	var rechts: String = ""


var _einstieg: Einstieg
var _anschluss: Teil1Anschluss
var _werte: TextkarteWerte
var _schritte: Array[StringName] = []
var _index: int = -1
var _schritt: Schritt = null


## [param einstieg] erhält das Ende des Teils, [param anschluss] die Rufe an Karte und Oberfläche.
func _init(einstieg: Einstieg, anschluss: Teil1Anschluss, werte: TextkarteWerte) -> void:
	_einstieg = einstieg
	_anschluss = anschluss
	_werte = werte


## Beginnt bei Schritt 1. Die Zahl der Schritte steht jetzt fest: Ein Element ohne Rechteck zählt nicht mit. Der Aufrufer
## wartet, bis die Karte die Welt in der Übersicht gezeichnet hat. Läuft der Teil schon, ohne Wirkung.
func beginnen() -> void:
	if laeuft() or not _einstieg.teil1_beginnen():
		return
	_anschluss.welt_zeigen()
	_schritte = ARTEN.filter(func(art: StringName) -> bool: return _anschluss.vorhanden(_element(art)))
	_index = -1
	_naechster()


## „Weiter ›“ oder das Schlusswort.
func weiter() -> void:
	if laeuft():
		_naechster()


## „Überspringen“: beendet den Teil wie das Schlusswort (Regel 8).
func ueberspringen() -> void:
	if laeuft():
		_beenden()


## Eine Unterbrechung beendet den Schritt (Lauf, Uhr-Rückfrage, „woanders geöffnet“); `teil1_fertig` bleibt, und der Teil
## beginnt später wieder bei Schritt 1.
func abbrechen() -> void:
	if laeuft():
		_schliessen()
		_einstieg.teil1_abbrechen()


## `true`, solange ein Schritt steht.
func laeuft() -> bool:
	return _schritt != null


## Der stehende Schritt oder `null`.
func schritt() -> Schritt:
	return _schritt


# Ein Element, das seit dem Beginn verschwunden ist, wird übersprungen; war es das letzte, endet der Teil (Edge Cases).
func _naechster() -> void:
	_index += 1
	while _index < _schritte.size() and not _anschluss.vorhanden(_element(_schritte[_index])):
		_index += 1
	if _index >= _schritte.size():
		_beenden()
		return
	_schritt = _bauen(_schritte[_index])
	_anschluss.zeigen(_element(_schritt.art))
	schritt_gezeigt.emit(_schritt)


func _beenden() -> void:
	_schliessen()
	_einstieg.teil1_beenden()


func _schliessen() -> void:
	_schritt = null
	_anschluss.beenden()
	beendet.emit()


# Das Element, das der Schritt hervorhebt: ohne Frachtpunkte zeigt Schritt 4 den Heimathafen wie Schritt 1.
func _element(art: StringName) -> StringName:
	return ART_HEIMATHAFEN if _ohne_punkte(art, _anschluss.werte()) else art


func _ohne_punkte(art: StringName, w: Teil1Anschluss.Werte) -> bool:
	return art == ART_FRACHTPUNKTE and EbeneFracht.punkte(w.wartend, w.teu_je_punkt) == 0


func _bauen(art: StringName) -> Schritt:
	var w: Teil1Anschluss.Werte = _anschluss.werte()
	var text_art: StringName = TextkarteWerte.FRACHTPUNKTE_LEER if _ohne_punkte(art, w) else art
	var s: Schritt = Schritt.new()
	s.art = art
	s.titel = _werte.titel(text_art)
	s.text = _werte.text(text_art, {"hafen": w.hafen, "name": w.reederei, "hafen_a": w.hafen_a, "hafen_b": w.hafen_b,
			"teu_je_punkt": w.teu_je_punkt,
			"kasse": StufenChips.betrag_text(w.kasse_roh, int(_werte.geld_skala), _werte.tausender_trenner)})
	s.zaehler = _werte.zaehler.format({"n": _index + 1, "anzahl": _schritte.size()})
	s.links = _werte.ueberspringen
	s.rechts = _werte.schlusswort if _index == _schritte.size() - 1 else _werte.weiter
	return s
