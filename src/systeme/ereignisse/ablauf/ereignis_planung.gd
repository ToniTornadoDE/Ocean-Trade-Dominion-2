## Weltplan, erste Planung und `ereignis_planen` als reine Rechenlogik (Ereignisse Story 007, GDD Regeln 1, 3, 4
## und 9, Edge Case "kein Hafen frei", TR-ereignisse-001 und -003).
##
## Ohne Kern und ohne Zustand außer dem übergebenen [EreignisseZustand]. Die Funktionen ändern diesen Zustand
## und geben die zu planenden Termine als [EreignisPlanung.Termin] zurück; das Einreihen in den Terminkalender ist
## Sache des Kerns. `quelle` des Weltplans und die Zufallsquelle kommen vom Aufrufer. Nur Ganzzahlen.
## Das Aufräumen alter Ereignisse (Story 008) läuft in [method planen] vor den Ziehungen ([method aufraeumen]).
class_name EreignisPlanung
extends RefCounted

## Wert von `naechste_planung` nach der Planung mit k = [constant EreignisFormeln.K_MAX]: Es folgt keine Planung mehr.
## Die größte planbare Zeit steht dafür: Der Abschnitt nimmt sie beim Laden an (negative Zahlen nicht), und die
## Spielzeit erreicht sie nie. [method Ereignisse.geplante_ereignisse] reiht dann keine Planung mehr ein.
const KEINE_PLANUNG: int = EreignisSchluessel.ZEIT_MAX


## Ein zu planendes Ereignis: Art, Zeit in Sekunden, Planungsnummer k (steht in `werte[0]`) und `quelle` des Weltplans.
class Termin:
	extends RefCounted
	## Ereignisart als Name.
	var art: StringName = &""
	## Weltzeit in Sekunden.
	var zeit: int = 0
	## Planungsnummer k, mit dem Weltplan die Kennung des Ereignisses.
	var k: int = 0
	## `quelle` des Weltplans.
	var quelle: int = 0

	func _init(art_: StringName, zeit_: int, k_: int, quelle_: int) -> void:
		art = art_
		zeit = zeit_
		k = k_
		quelle = quelle_


## Legt den Weltplan an: [param quelle_w] ist die `quelle` des Stammobjekts (Besitzer 0, Bereich 1, nach den
## Häfen), k ist 0, die Liste leer. Liefert das erste `ereignis_planen` zur Zeit [param jetzt].
static func anlegen(zustand: EreignisseZustand, quelle_w: int, jetzt: int) -> Array[Termin]:
	zustand.quelle = quelle_w
	zustand.k = 0
	zustand.naechste_planung = jetzt
	zustand.eintraege_ersetzen([] as Array[EreignisEintrag])
	return [Termin.new(Ereignisse.EREIGNIS_PLANEN, jetzt, 0, quelle_w)]


## Führt `ereignis_planen` mit der Planungsnummer `zustand.k` aus. Reihenfolge: fünf Ziehungen über [param zufall]
## (`(quelle, art, index) -> int`, Art [param art_id]), Hafenwahl unter den Häfen aus [param haefen] ohne
## angekündigtes oder aktives Ereignis, Anlegen von (W, k) als Angekündigt, k + 1. Ohne freien Hafen entsteht kein
## Ereignis, die Ziehungen gelten trotzdem. Liefert `ereignis_beginn` (falls ein Ereignis entstand) und die
## nächste Planung. Fehler der Formeln zählt [param fehler].
static func planen(zustand: EreignisseZustand, regeln: EreignisRegeln, haefen: Array[int], jetzt: int, art_id: int,
		zufall: Callable, fehler: Fehlerzaehler) -> Array[Termin]:
	aufraeumen(zustand, regeln.nachlauf_s, jetzt)
	var k: int = zustand.k
	var w: Array[int] = []
	for i: int in EreignisFormeln.ZIEHUNGEN:
		w.append(zufall.call(zustand.quelle, art_id, EreignisFormeln.index(k, i)) as int)
	var w_h: int = w.pop_front()
	var w_a: int = w.pop_front()
	var w_f: int = w.pop_front()
	var w_d: int = w.pop_front()
	var w_t: int = w.pop_front()
	var termine: Array[Termin] = []
	var hafen: int = EreignisFormeln.hafen_wahl(w_h, freie_haefen(zustand, haefen), fehler)
	var anlass_index: int = EreignisFormeln.anlass_wahl(w_a, regeln, fehler)
	if hafen != EreignisFormeln.KEIN_HAFEN and anlass_index != EreignisFormeln.KEIN_ANLASS:
		var anlass: Dictionary = regeln.anlass(anlass_index)
		var e: EreignisEintrag = EreignisEintrag.new()
		e.kennung = k
		e.hafen = hafen
		e.anlass = StringName(anlass[&"schluessel"] as String)
		e.faktor = EreignisFormeln.faktor_pm(w_f, anlass, fehler)
		e.dauer = EreignisFormeln.dauer_s(w_d, anlass, fehler)
		e.beginn = jetzt + regeln.vorlauf_s
		e.zustand = EreignisEintrag.ANGEKUENDIGT
		zustand.eintrag_setzen(e)
		termine.append(Termin.new(Ereignisse.EREIGNIS_BEGINN, e.beginn, k, zustand.quelle))
	if k >= EreignisFormeln.K_MAX:
		# GDD Edge Case "k = 2^29 - 1": kein weiteres `ereignis_planen`, k bleibt, der Fehlerzähler steigt um 1.
		fehler.erhoehen()
		zustand.naechste_planung = KEINE_PLANUNG
		return termine
	var abstand: int = EreignisFormeln.abstand_s(w_t, regeln.ereignis_takt_s, regeln.streu_pm, fehler)
	zustand.k = k + 1
	zustand.naechste_planung = jetzt + abstand
	termine.append(Termin.new(Ereignisse.EREIGNIS_PLANEN, zustand.naechste_planung, zustand.k, zustand.quelle))
	return termine


## Spielzeit der Gründung, aus dem Weltplan zurückgerechnet (Story spielstand/054): Die erste Planung liegt auf der
## Gründung, jede weitere um `abstand_s` später. Also ist die Gründung `naechste_planung` minus alle k bisherigen Abstände,
## die [param zufall] (`(quelle, art, index) -> int`, wirkungsfrei) aus dem Welt-Seed wieder liefert. Ändert nichts.
##
## Eindeutig ist das Ergebnis nur, wenn es über 0 und nicht nach [param spielzeit] liegt und der Beginn jedes gespeicherten
## Ereignisses auf seine Planung plus `vorlauf_s` fällt; sonst 0 („unbekannt“). Grenze: Haben sich die Regeln des Abstands
## geändert und sind alle Ereignisse von davor schon aufgeräumt, fällt das nicht auf, und der Wert ist falsch.
static func gruendungszeit(zustand: EreignisseZustand, regeln: EreignisRegeln, spielzeit: int, art_id: int,
		zufall: Callable) -> int:
	if zustand.quelle <= 0 or zustand.naechste_planung == KEINE_PLANUNG:
		return 0
	var zeit: int = zustand.naechste_planung
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var geprueft: int = 0
	for k: int in range(zustand.k - 1, -1, -1):
		var w_t: int = zufall.call(zustand.quelle, art_id, EreignisFormeln.index(k, EreignisFormeln.ZIEHUNGEN - 1)) as int
		zeit -= EreignisFormeln.abstand_s(w_t, regeln.ereignis_takt_s, regeln.streu_pm, fehler)
		if zeit <= 0 or fehler.wert > 0:
			return 0
		var e: EreignisEintrag = zustand.eintrag(k)
		if e != null:
			if e.beginn != zeit + regeln.vorlauf_s:
				return 0
			geprueft += 1
	if zeit <= 0 or zeit > spielzeit or geprueft != zustand.eintraege().size():
		return 0
	return zeit


## Entfernt alle beendeten Ereignisse mit `ende + nachlauf_s <= jetzt` aus dem Zustand (GDD Regel 8). Das Ende eines
## Beendeten ist `beginn + dauer`; bei Ablehnung durch Fracht ist die Dauer 0. Angekündigte und Aktive bleiben.
static func aufraeumen(zustand: EreignisseZustand, nachlauf_s: int, jetzt: int) -> void:
	var bleibt: Array[EreignisEintrag] = []
	for e: EreignisEintrag in zustand.eintraege():
		if e.zustand == EreignisEintrag.BEENDET and e.beginn + e.dauer + nachlauf_s <= jetzt:
			continue
		bleibt.append(e)
	if bleibt.size() != zustand.eintraege().size():
		zustand.eintraege_ersetzen(bleibt)


## Häfen aus [param haefen] ohne angekündigtes oder aktives Ereignis; die Sperre liest nur den eigenen Zustand.
static func freie_haefen(zustand: EreignisseZustand, haefen: Array[int]) -> Array[int]:
	var frei: Array[int] = []
	for h: int in haefen:
		var gesperrt: bool = false
		for e: EreignisEintrag in zustand.eintraege():
			if e.hafen == h and (e.zustand == EreignisEintrag.ANGEKUENDIGT or e.zustand == EreignisEintrag.AKTIV):
				gesperrt = true
				break
		if not gesperrt:
			frei.append(h)
	return frei
