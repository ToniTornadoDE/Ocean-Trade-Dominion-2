## Listenmodell der Blöcke VERLAUF und NACHWEIS aus Logbuch-Zeilen und Nachweis-Fenstern (Zeitraffer-Story 009;
## GDD `zeitraffer-rueckkehr-logbuch.md` Regeln 12, 18, Edge Cases „mehr Zeilen als `logbuch_zeilen_max`“ und
## „Spielstand ohne `logbuch`“; ADR-0007 §3). Gezeichnet wird in Story 014 und 016; hier stehen nur Werte.
##
## VERLAUF: Ist „verworfen“ gesetzt, steht zuerst der Hinweis [constant HINWEIS_NICHT_GEHALTEN]; danach die Zeilen
## mit `t_zeile > neu_ab_s`, chronologisch. NACHWEIS: die Fenster der Lesesicht des Nachweises, die nach [method fenster_neu]
## seit dem letzten Besuch fertig wurden oder noch rechnen, in deren Reihenfolge (älteres zuerst). Das Logbuch kopiert
## sie nie, es liest sie bei jedem Bauen aus dem Nachweis; deshalb stehen sie auch bei leerem `logbuch`.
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
## Block NACHWEIS: neue Fenster nach Beginn, das ältere zuerst; leer ohne Nachweis.
var nachweis_fenster: Array[NachweisLesesicht.FensterSicht] = []
## Alle gehaltenen Fenster in derselben Reihenfolge, für den Filter „Alle“ des Logbuchs.
var nachweis_alle: Array[NachweisLesesicht.FensterSicht] = []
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
			liste.nachweis_alle.assign(sicht.fenster)
			for f: NachweisLesesicht.FensterSicht in sicht.fenster:
				if fenster_neu(f, neu_ab_s):
					liste.nachweis_fenster.append(f)
			liste.nachweis_skala_geld = sicht.skala_geld
	return liste


## true, wenn [param f] zu „seit dem letzten Besuch“ gehört (Regeln 12 und 18a): Es rechnet noch, es endete nach
## [param neu_ab_s], oder der Nachweis führt es noch nicht als „Im Logbuch“. Das Letzte deckt ein Fenster, das vor der
## Grenze endete und erst danach fertig gerechnet wurde; „Im Logbuch“ wird es mit dem nächsten Besuch nach dem Zeigen.
static func fenster_neu(f: NachweisLesesicht.FensterSicht, neu_ab_s: int) -> bool:
	return not f.ergebnisse_da or f.zustand < NachweisZustand.Wert.IM_LOGBUCH or f.beginn_s + f.laenge_s > neu_ab_s


## Zahl der Logbuch-Zeilen in VERLAUF, ohne Hinweis.
func verlauf_zeilen_anzahl() -> int:
	var n: int = 0
	for e: Eintrag in verlauf:
		if not e.ist_hinweis():
			n += 1
	return n
