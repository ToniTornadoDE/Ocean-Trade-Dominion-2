## Lesesicht von Ereignisse (klein) (Ereignisse Story 009, GDD Regel 13, AC-20, TR-ereignisse-008,
## ADR-0005 §3 und §7).
##
## Zeigt die Ereignisse, die Angekündigt oder Aktiv sind oder deren `ende + nachlauf_s` größer ist als `jetzt`
## (`ende` = Beginn + Dauer). Je Ereignis: Kennung (`quelle` des Weltplans und Planungsnummer k), Hafen, Sprachschlüssel
## des Anlasses, Richtung, Faktor, Beginn, Ende und Zustand; dazu je Hafen das angekündigte oder aktive Ereignis.
## Die Richtung folgt aus dem Faktor (über 1000 Schub, sonst Flaute). Fehlt der Anlass in den Regeldaten, nennt die
## Sicht den Sprachschlüssel der Richtung. Die KI liest diese Sicht nicht (Regel 13).
##
## Die Sicht besteht nur aus Ganzzahlen, Schlüsseln und Aufzählungswerten und hält keine Referenz auf Zustandsobjekte;
## jeder Zugriff liefert Kopien. Der Bau liest nur: kein Schreiben, kein Fehlerzähler, kein Zufallsindex. Sie zeigt
## keine Planungszeit, also auch nie die Marke [constant EreignisPlanung.KEINE_PLANUNG] (Auflage ereignisse/010).
## Eine Sicht aus dem [LesesichtRegister] trägt `snapshot_id` −1 und gilt nur bis zum Ende des Aufrufs; der Aufrufer
## legt sie nicht ab. Das Register baut sie über den Hook [method Ereignisse.lesesicht] (ADR-0005 §3, §8).
class_name EreignisseLesesicht
extends Lesesicht

## Faktor in Promille, ab dem ein Ereignis Schub ist: über diesem Wert Schub, sonst Flaute (GDD Regel 5).
const NEUTRALER_FAKTOR_PM: int = 1000
## Sprachschlüssel der Richtung Schub.
const RICHTUNG_SCHUB_KEY: String = "ereignis.richtung.schub"
## Sprachschlüssel der Richtung Flaute.
const RICHTUNG_FLAUTE_KEY: String = "ereignis.richtung.flaute"

## Richtung eines Ereignisses, aus dem Faktor gelesen.
enum Richtung { SCHUB, FLAUTE }


## Ein Ereignis der Sicht; nur Werte.
class EreignisSicht:
	extends RefCounted

	## Planungsnummer k.
	var kennung: int = 0
	## `quelle` des Weltplans; mit [member kennung] die Kennung des Ereignisses.
	var quelle: int = 0
	## Hafenkennung.
	var hafen: int = 0
	## Sprachschlüssel des Anlasses; bei fehlendem Anlass der Schlüssel der Richtung.
	var anlass_key: String = ""
	## Richtung aus dem Faktor.
	var richtung: Richtung = Richtung.FLAUTE
	## Sprachschlüssel der Richtung.
	var richtung_key: String = ""
	## Faktor in Promille.
	var faktor: int = 0
	## Beginn in Sekunden.
	var beginn: int = 0
	## Ende in Sekunden (Beginn + Dauer).
	var ende: int = 0
	## [constant EreignisEintrag.ANGEKUENDIGT], [constant EreignisEintrag.AKTIV] oder [constant EreignisEintrag.BEENDET].
	var zustand: int = EreignisEintrag.ANGEKUENDIGT


	## Tiefe Kopie.
	func kopieren() -> EreignisSicht:
		var k: EreignisSicht = EreignisSicht.new()
		k.kennung = kennung
		k.quelle = quelle
		k.hafen = hafen
		k.anlass_key = anlass_key
		k.richtung = richtung
		k.richtung_key = richtung_key
		k.faktor = faktor
		k.beginn = beginn
		k.ende = ende
		k.zustand = zustand
		return k


var _ereignisse: Array[EreignisSicht] = []
var _je_hafen: Dictionary[int, EreignisSicht] = {}


## Baut die Sicht zur Zeit [param jetzt] aus [param zustand] und [param regeln] (darf null sein: dann gilt `nachlauf_s`
## 0 und jeder Anlass gilt als fehlend). Der Zustand wird nur gelesen.
static func aufbauen(zustand: EreignisseZustand, regeln: EreignisRegeln, jetzt: int) -> EreignisseLesesicht:
	var sicht: EreignisseLesesicht = EreignisseLesesicht.new()
	sicht.gueltig_ab_s = jetzt
	var nachlauf: int = regeln.nachlauf_s if regeln != null else 0
	for eintrag: EreignisEintrag in zustand.eintraege():
		var ende: int = eintrag.beginn + eintrag.dauer
		var offen: bool = eintrag.zustand != EreignisEintrag.BEENDET
		if not offen and ende + nachlauf <= jetzt:
			continue
		var e: EreignisSicht = _ereignis_bauen(eintrag, zustand.quelle, ende, regeln)
		sicht._ereignisse.append(e)
		if offen and not sicht._je_hafen.has(e.hafen):
			sicht._je_hafen[e.hafen] = e
	return sicht


## Die Ereignisse nach Kennung aufsteigend, als frische Kopien.
func ereignisse() -> Array[EreignisSicht]:
	var liste: Array[EreignisSicht] = []
	for e: EreignisSicht in _ereignisse:
		liste.append(e.kopieren())
	return liste


## Das angekündigte oder aktive Ereignis am Hafen [param hafen] als Kopie; `null` ist der leere Wert.
func ereignis_je_hafen(hafen: int) -> EreignisSicht:
	var e: EreignisSicht = _je_hafen.get(hafen) as EreignisSicht
	return e.kopieren() if e != null else null


static func _ereignis_bauen(eintrag: EreignisEintrag, quelle: int, ende: int, regeln: EreignisRegeln) -> EreignisSicht:
	var e: EreignisSicht = EreignisSicht.new()
	e.kennung = eintrag.kennung
	e.quelle = quelle
	e.hafen = eintrag.hafen
	e.faktor = eintrag.faktor
	e.beginn = eintrag.beginn
	e.ende = ende
	e.zustand = eintrag.zustand
	e.richtung = Richtung.SCHUB if eintrag.faktor > NEUTRALER_FAKTOR_PM else Richtung.FLAUTE
	e.richtung_key = RICHTUNG_SCHUB_KEY if e.richtung == Richtung.SCHUB else RICHTUNG_FLAUTE_KEY
	e.anlass_key = _anlass_key(eintrag.anlass, regeln, e.richtung_key)
	return e


static func _anlass_key(anlass: StringName, regeln: EreignisRegeln, ersatz: String) -> String:
	if regeln == null:
		return ersatz
	for i: int in regeln.anlass_zahl():
		var a: Dictionary = regeln.anlass(i)
		if StringName(a["schluessel"] as String) == anlass:
			return a["name_key"] as String
	return ersatz
