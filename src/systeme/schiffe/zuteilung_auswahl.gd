## Auswahl der Schiffe beim Erhöhen der Schiffszahl (Schiffe und Reisen Story 012, GDD Regel 4, AC-13,
## ADR-0005 §3 und §4, TR-schiffe-004).
##
## Reine Funktion des Zustands: gleiche Eingabe, gleiche Antwort; kein Schreiben in den Abschnitt,
## kein Zufall, kein Fehlerzähler. Zuerst kommen ausscheidende Schiffe der Linie nach aufsteigender
## `quelle`, dann unzugeteilte Schiffe desselben Besitzers nach der Distanz zum näheren Wendehafen
## (zum eigenen Hafen 0), bei Gleichstand nach aufsteigender `quelle`. Die Reihenfolge entsteht aus
## [method SchiffeAbschnitt.schiffe] (aufsteigend nach `quelle`) und einem Sortieren mit totalem Vergleich,
## nie aus einem Durchlauf über ein [Dictionary].
class_name ZuteilungAuswahl
extends RefCounted

## Distanz für einen Wendehafen ohne Eintrag in den Weltdaten: das Schiff reiht sich hinten ein.
const DISTANZ_UNBEKANNT: int = 0x7FFFFFFF


## Die Schiffe, die ein Kommando mit [param soll] der [param linie] zuteilt: genau
## `soll − zugeteilte` Schiffe (ausscheidende der Linie zählen nicht als zugeteilt), oder alle
## verfügbaren, wenn es weniger gibt. Leer, wenn `soll` die Zahl der zugeteilten Schiffe nicht übersteigt,
## [param sicht] fehlt oder die Linie unbekannt ist. Die Regelprüfung bleibt bei [SchiffszahlPruefung].
static func erhoehen(abschnitt: SchiffeAbschnitt, welt: WeltLeser, sicht: LiniennetzLesesicht,
		besitzer: int, linie: int, soll: int) -> Array[Schiff]:
	var auswahl: Array[Schiff] = []
	var ls: LiniennetzLesesicht.LinienSicht = sicht.linie(linie) if sicht != null else null
	if ls == null or ls.haefen.is_empty():
		return auswahl
	var anzahl: int = soll - SchiffszahlPruefung.zugeteilt(abschnitt, linie)
	if anzahl <= 0:
		return auswahl
	var ausscheidend: Array[Schiff] = []
	var frei: Array[Schiff] = []
	for s: Schiff in abschnitt.schiffe():
		if s.linie == linie and s.ausscheidend:
			ausscheidend.append(s)
		elif s.linie == Schiff.KEINE_LINIE and s.besitzer == besitzer:
			frei.append(s)
	var erster: int = ls.haefen[0]
	var letzter: int = ls.haefen[ls.haefen.size() - 1]
	var distanz: Dictionary[int, int] = {}
	for s: Schiff in frei:
		distanz[s.quelle] = distanz_zum_wendehafen(welt, s.hafen, erster, letzter)
	frei.sort_custom(func(a: Schiff, b: Schiff) -> bool:
		if distanz[a.quelle] != distanz[b.quelle]:
			return distanz[a.quelle] < distanz[b.quelle]
		return a.quelle < b.quelle)
	auswahl.append_array(ausscheidend)
	auswahl.append_array(frei)
	return auswahl.slice(0, mini(anzahl, auswahl.size()))


## Die kleinere der Direktfahrten von [param hafen] zu [param erster] und [param letzter], 0 am eigenen
## Wendehafen, [constant DISTANZ_UNBEKANNT] ohne Eintrag in den Weltdaten.
static func distanz_zum_wendehafen(welt: WeltLeser, hafen: int, erster: int, letzter: int) -> int:
	if hafen == erster or hafen == letzter:
		return 0
	var a: int = welt.distanz(hafen, erster)
	var b: int = welt.distanz(hafen, letzter)
	if a == 0:
		a = DISTANZ_UNBEKANNT
	if b == 0:
		b = DISTANZ_UNBEKANNT
	return mini(a, b)
