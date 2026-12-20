## Kommando-Log des Hauptverlaufs (GDD Regeln 11 bis 13, ADR-0001 Entscheidung 2).
##
## Hängt angenommene Kommandos unverändert an; der Log-Index ist die Position und zugleich die
## Nummer im Ereignisschlüssel. Spieler- und KI-Kommandos stehen im selben Log. Ein Eintrag wird
## nie geändert oder entfernt. Die Kommandoart steht in der Serialisierung als Name (Text),
## nie als Nummer (Befund K1). Das Log gehört einem Verlauf; ein Fork nutzt [method duplizieren].
class_name KommandoLog
extends RefCounted

# Angenommene Kommandos in Annahmereihenfolge.
var _eintraege: Array[Kommando] = []
# Nächster Log-Index; größer als EreignisSchluessel.NUMMER_MAX heißt erschöpft.
var _naechster: int = 0


## Nächster Log-Index, den [method anhaengen] vergeben würde. Ändert nichts.
func naechster_index() -> int:
	return _naechster


## true, wenn kein Log-Index mehr frei ist.
func erschoepft() -> bool:
	return _naechster > EreignisSchluessel.NUMMER_MAX


## Anzahl der Einträge.
func groesse() -> int:
	return _eintraege.size()


## Eintrag an [param log_index]; null außerhalb von 0 bis groesse()-1. Nur lesen.
func eintrag(log_index: int) -> Kommando:
	if log_index < 0 or log_index >= _eintraege.size():
		return null
	return _eintraege[log_index]


## Kopien der Einträge ab [param ab_index], höchstens [param max_n]. Platzhalter unter dem Log-Beginn sind keine
## Einträge (ADR-0001 Entscheidung 2, Nachtrag 2026-12-14); sie zählen nicht mit. Außerhalb des Logs oder bei
## [param max_n] unter 1 ist das Ergebnis leer. Ändert nichts.
func lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
	var liste: Array[LogEintrag] = []
	var i: int = maxi(0, ab_index)
	while i < _eintraege.size() and liste.size() < max_n:
		var kommando: Kommando = _eintraege[i]
		if not kommando.platzhalter:
			liste.append(LogEintrag.aus_kommando(kommando, i))
		i += 1
	return liste


## Log-Index des ersten Eintrags des Besuchs, der nach einem Laden ohne Öffnen fortsetzt (ADR-0005 §7, Nachtrag
## 2026-12-15). Zum Besuch gehört die längste Folge von Spielerkommandos am Ende des Logs, in der der Abstand
## zweier Kommandos und der des letzten zu [param zuletzt_aktiv_s] jeweils unter [param pause_s] liegen. KI-Kommandos
## und Platzhalter zählen nicht: sie verlängerten den Besuch fälschlich. Ohne solche Folge ist das Ergebnis
## [method groesse]. Ändert nichts.
func besuch_beginn_ableiten(zuletzt_aktiv_s: int, pause_s: int, spieler: int) -> int:
	var beginn: int = _eintraege.size()
	var spaeter_s: int = zuletzt_aktiv_s
	for i: int in range(_eintraege.size() - 1, -1, -1):
		var kommando: Kommando = _eintraege[i]
		if kommando.platzhalter or kommando.besitzer != spieler:
			continue
		if spaeter_s < 0 or spaeter_s - kommando.zeitstempel >= pause_s:
			break
		beginn = i
		spaeter_s = kommando.zeitstempel
	return beginn


## Hängt [param kommando] unverändert an und gibt seinen Log-Index zurück; −1 bei erschöpftem Index.
func anhaengen(kommando: Kommando) -> int:
	if erschoepft():
		return -1
	_eintraege.append(kommando)
	_naechster = _eintraege.size()
	return _naechster - 1


## Unabhängige Kopie (tiefe Kopie der Einträge) für einen Fork oder Kontrollverlauf.
func duplizieren() -> KommandoLog:
	var kopie: KommandoLog = KommandoLog.new()
	for kommando: Kommando in _eintraege:
		kopie._eintraege.append(kopiere_kommando(kommando))
	kopie._naechster = _naechster
	return kopie


## Setzt den Zähler (nur für Laden und Tests): erlaubt sind groesse() bis NUMMER_MAX + 1.
## Sonst false und nichts geändert.
func zaehler_laden(naechster: int) -> bool:
	if naechster < _eintraege.size() or naechster > EreignisSchluessel.NUMMER_MAX + 1:
		return false
	_naechster = naechster
	return true


## Das Log als Wertbaum (Liste von Tabellen mit Text-Schlüsseln, bereit für [WertbaumKodierer]).
## Die Kommandoart steht als Text unter "art", nie als Nummer (Befund K1); die Zeit steht unter
## "zeitstempel", wie im Journal. Nutzdaten werden tief kopiert; Namen darin werden zu Text.
## Platzhalter ([member Kommando.platzhalter]) fehlen; die übrigen behalten ihren Log-Index. Die Schlüssel "quelle"
## und "verworfen" stehen nur bei Kommandos, die davon abweichen ([member Kommando.quelle], [member Kommando.verworfen]);
## "verworfen" ist dann die Ganzzahl 1.
func als_wertbaum() -> Array:
	return ab(0, _eintraege.size())


## Wie [method als_wertbaum], nur für die Log-Indizes von [param beginn] bis [param ende] (ausschließlich).
## Endet an der ersten Lücke: außerhalb des Logs oder an einem Platzhalter.
func ab(beginn: int, ende: int) -> Array:
	var liste: Array = []
	for i: int in range(maxi(beginn, 0), mini(ende, _eintraege.size())):
		var kommando: Kommando = _eintraege[i]
		if kommando.platzhalter:
			if liste.is_empty():
				continue
			break
		liste.append(zeile_von(kommando, i))
	return liste


## Die Wertbaum-Zeile eines Kommandos mit dem Log-Index [param index] (Form wie in [method ab]; auch für wartende
## Kommandos im Zwischenstand-Datensatz, ADR-0015 Regel 9).
static func zeile_von(kommando: Kommando, index: int) -> Dictionary:
	var zeile: Dictionary = {
		"index": index,
		"zeitstempel": kommando.zeitstempel,
		"art": String(kommando.art),
		"besitzer": kommando.besitzer,
		"eingriff_id": kommando.eingriff_id,
		"nutzdaten": _als_text(kommando.nutzdaten),
	}
	# Nur gesetzt, wenn abweichend: Logs ohne Journal-Kommando unter geänderten Regeldaten bleiben unverändert.
	if kommando.quelle != 0:
		zeile["quelle"] = kommando.quelle
	# Der Wertbaum kennt keinen Wahrheitswert: Die Marke steht als Ganzzahl 1 (ein `true` ließe das Kodieren scheitern).
	if kommando.verworfen:
		zeile["verworfen"] = 1
	return zeile


## Tiefe Kopie eines Kommandos.
static func kopiere_kommando(kommando: Kommando) -> Kommando:
	var kopie: Kommando = Kommando.new()
	kopie.zeitstempel = kommando.zeitstempel
	kopie.besitzer = kommando.besitzer
	kopie.art = kommando.art
	kopie.nutzdaten = kommando.nutzdaten.duplicate(true)
	kopie.eingriff_id = kommando.eingriff_id
	kopie.platzhalter = kommando.platzhalter
	kopie.quelle = kommando.quelle
	kopie.verworfen = kommando.verworfen
	return kopie


# Ersetzt Namen (StringName) in Schlüsseln und Werten durch Text; Listen und Tabellen tief.
static func _als_text(wert: Variant) -> Variant:
	if wert is Dictionary:
		var tabelle: Dictionary = {}
		for schluessel: Variant in (wert as Dictionary):
			tabelle[String(schluessel) if schluessel is StringName else schluessel] = \
					_als_text((wert as Dictionary)[schluessel])
		return tabelle
	if wert is Array:
		var liste: Array = []
		for element: Variant in (wert as Array):
			liste.append(_als_text(element))
		return liste
	if wert is StringName:
		return String(wert)
	return wert
