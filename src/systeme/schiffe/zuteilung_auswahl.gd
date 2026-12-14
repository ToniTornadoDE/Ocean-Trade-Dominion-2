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
const DISTANZ_UNBEKANNT: int = WeltLeser.DISTANZ_UNBEKANNT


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
	if not welt.hat_distanz(hafen, erster):
		a = DISTANZ_UNBEKANNT
	if not welt.hat_distanz(hafen, letzter):
		b = DISTANZ_UNBEKANNT
	return mini(a, b)


## Gruppenrang beim Senken (GDD Regel 6): kleiner scheidet früher aus. Zustände ohne Eintrag
## (unzugeteilt) kommen auf einer Linie nicht vor und werden übergangen.
const SENKEN_RANG: Dictionary[SchiffZustand.Wert, int] = {
	SchiffZustand.Wert.WARTET_AUF_ABFAHRT: 0,
	SchiffZustand.Wert.WARTET_AUF_KAI: 1,
	SchiffZustand.Wert.AM_KAI: 2,
	SchiffZustand.Wert.UEBERFUEHRUNG: 3,
	SchiffZustand.Wert.FAEHRT: 4,
}


## Die Schiffe, die ein Kommando mit [param soll] der [param linie] abgibt, in der Reihenfolge des
## Ausscheidens: Wartet auf Abfahrt (späteste reservierte Zeit zuerst), Wartet auf Kai, Am Kai,
## Überführung, Fährt; innerhalb einer Gruppe die größte `quelle` zuerst. Genau `zugeteilte − soll`
## Schiffe; ausscheidende zählen nicht. Leer, wenn `soll` die Zahl der zugeteilten nicht unterschreitet;
## ein `soll` unter 0 wirkt wie 0 (die Regelprüfung bleibt bei [SchiffszahlPruefung]).
## Wirkungsfrei: Wirkung der Auswahl liefern die Stories 022 und 023.
static func senken(abschnitt: SchiffeAbschnitt, linie: int, soll: int) -> Array[Schiff]:
	var kandidaten: Array[Schiff] = []
	for s: Schiff in abschnitt.schiffe():
		if s.linie == linie and not s.ausscheidend and SENKEN_RANG.has(s.zustand):
			kandidaten.append(s)
	var anzahl: int = kandidaten.size() - maxi(soll, 0)
	if anzahl <= 0:
		return []
	kandidaten.sort_custom(_scheidet_frueher_aus)
	return kandidaten.slice(0, anzahl)


# Totaler Vergleich: Rang, dann bei Wartet auf Abfahrt die spätere reservierte Zeit, dann größere quelle.
static func _scheidet_frueher_aus(a: Schiff, b: Schiff) -> bool:
	var ra: int = SENKEN_RANG[a.zustand]
	var rb: int = SENKEN_RANG[b.zustand]
	if ra != rb:
		return ra < rb
	if a.zustand == SchiffZustand.Wert.WARTET_AUF_ABFAHRT and a.t_abfahrt != b.t_abfahrt:
		return a.t_abfahrt > b.t_abfahrt
	return a.quelle > b.quelle
