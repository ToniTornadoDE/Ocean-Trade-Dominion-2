## Listenmodell der Blöcke VERLAUF und NACHWEIS aus Logbuch-Zeilen und Nachweis-Fenstern (Zeitraffer-Story 009;
## GDD `zeitraffer-rueckkehr-logbuch.md` Regeln 12, 18, Edge Cases „mehr Zeilen als `logbuch_zeilen_max`“ und
## „Spielstand ohne `logbuch`“; ADR-0007 §3). Gezeichnet wird in Story 014 und 016; hier stehen nur Werte.
##
## VERLAUF: Ist „verworfen“ gesetzt, steht zuerst der Hinweis [constant HINWEIS_NICHT_GEHALTEN]; danach die Zeilen
## mit `t_zeile > neu_ab_s`, chronologisch. NACHWEIS: alle Fenster der Lesesicht des Nachweises in deren Reihenfolge
## (älteres zuerst). Das Logbuch kopiert sie nie, es liest sie bei jedem Bauen aus dem Nachweis; deshalb stehen sie
## auch bei leerem `logbuch`. Welche Fenster „seit dem letzten Besuch“ zählen, entscheidet Story 014.
class_name LogbuchListe
extends RefCounted

## Textschlüssel der ersten VERLAUF-Zeile „Ältere Einträge nicht gehalten“.
const HINWEIS_NICHT_GEHALTEN: StringName = &"zr.aeltere_nicht_gehalten"


## Ein Eintrag im Block VERLAUF: entweder ein Hinweis (Textschlüssel) oder eine Logbuch-Zeile.
class Eintrag:
	extends RefCounted
	## Textschlüssel eines Hinweises; leer bei einer Zeile.
	var text_schluessel: StringName = &""
	## Die Logbuch-Zeile; null bei einem Hinweis.
	var zeile: LogbuchQuelle.Zeile = null

	## true, wenn der Eintrag ein Hinweis ist.
	func ist_hinweis() -> bool:
		return zeile == null


## Block VERLAUF, oben zuerst.
var verlauf: Array[Eintrag] = []
## Block NACHWEIS: Fenster nach Beginn, das ältere zuerst; leer ohne Nachweis.
var nachweis_fenster: Array[NachweisLesesicht.FensterSicht] = []
## Skala der Geldwerte der Nachweis-Lesesicht ([member NachweisLesesicht.skala_geld]); 0 ohne Nachweis.
var nachweis_skala_geld: int = 0


## Baut das Modell aus [param quelle] und der Lesesicht des Nachweises im Snapshot [param snapshot] über
## [param port] ([method LesesichtPort.nachweis_lesen]). [param snapshot] ist der eine Snapshot des Bilds; das Modell
## holt selbst keinen. [param neu_ab_s] ist die Grenze „seit dem letzten Besuch“ ([method LogbuchHaltung.grenze_s]).
static func bauen(quelle: LogbuchQuelle, port: LesesichtPort, snapshot: Snapshot, neu_ab_s: int) -> LogbuchListe:
	var liste: LogbuchListe = LogbuchListe.new()
	if quelle.verworfen():
		var hinweis: Eintrag = Eintrag.new()
		hinweis.text_schluessel = HINWEIS_NICHT_GEHALTEN
		liste.verlauf.append(hinweis)
	for z: LogbuchQuelle.Zeile in quelle.zeilen():
		if z.zeit > neu_ab_s:
			var eintrag: Eintrag = Eintrag.new()
			eintrag.zeile = z
			liste.verlauf.append(eintrag)
	if port != null:
		var sicht: NachweisLesesicht = port.nachweis_lesen(snapshot) as NachweisLesesicht
		if sicht != null:
			liste.nachweis_fenster.assign(sicht.fenster)
			liste.nachweis_skala_geld = sicht.skala_geld
	return liste


## Zahl der Logbuch-Zeilen in VERLAUF, ohne Hinweis.
func verlauf_zeilen_anzahl() -> int:
	var n: int = 0
	for e: Eintrag in verlauf:
		if not e.ist_hinweis():
			n += 1
	return n
