## Zustandsabschnitt `schiffe`: halten, schreiben, lesen, kopieren (Schiffe Story 008, ADR-0005 §2,
## ADR-0002, TR-schiffe-005, GDD „Vertrag mit dem Simulationskern“, Regeln 20 und 26).
##
## Der Abschnitt liegt unter dem Schlüssel `schiffe`, Version 1. Derselbe Code speist Prüfsumme und
## Wertbaum. Er schreibt nur gespeicherten Zustand, nichts Abgeleitetes (Caches, Lesesicht) und
## kennt keine Zufallsziehung.
##
## Feldreihenfolge, einzige Quelle (alle Werte Ganzzahlen, außer `klasse`):
## 1. Ganzzahl: Zahl der Schiffe.
## 2. Je Schiff, aufsteigend nach `quelle`: `quelle`, `besitzer`, `klasse` (Text), `linie`, `hafen`,
##    `richtung` (0 hin, 1 zurück), `abschnitt`, `zustand` (Wert von [SchiffZustand]), `t_start`,
##    `t_ankunft`, `t_abfahrt`, `planungsnummer`, `ausscheidend` (0 oder 1), Zahl der Posten, je Posten
##    `kennung`, `menge_teu`, `ausstieg_hafen` (in Bordreihenfolge), zuletzt `reisezaehler`.
## 3. Ganzzahl: Zahl der Besitzer mit Zähler `wartezeit_kai_s`.
## 4. Je Besitzer, aufsteigend nach `besitzer`: `besitzer`, `wz_summe`, `wz_n`, `wz_t`.
class_name SchiffeAbschnitt
extends RefCounted

## Zustandsschlüssel des Abschnitts.
const SCHLUESSEL: StringName = &"schiffe"
## Aktuelle Version des Abschnitts.
const VERSION: int = 1
## Größte Zahl Zustände im Abschnitt: [enum SchiffZustand.Wert] hat sechs Werte.
const ZUSTAENDE: int = 6

# quelle -> Schiff
var _schiffe: Dictionary = {}
# besitzer -> WartezeitZaehler
var _zaehler: Dictionary = {}


## Zähler `wartezeit_kai_s` eines Besitzers (Regel 20); die Rechenregeln liefert Story 009.
class WartezeitZaehler:
	extends RefCounted
	## Aufgelaufene Schiffssekunden bis `wz_t`.
	var summe: int = 0
	## Eigene Schiffe im Zustand Wartet auf Kai.
	var n: int = 0
	## Sekunde der letzten Änderung von `n`.
	var t: int = 0


	## Baut einen Zähler.
	static func neu(p_summe: int, p_n: int, p_t: int) -> WartezeitZaehler:
		var z: WartezeitZaehler = WartezeitZaehler.new()
		z.summe = p_summe
		z.n = p_n
		z.t = p_t
		return z


## Trägt [param schiff] unter seiner `quelle` ein und ersetzt ein vorhandenes.
func schiff_setzen(schiff: Schiff) -> void:
	_schiffe[schiff.quelle] = schiff


## Das Schiff mit dieser `quelle`, sonst null.
func schiff(quelle: int) -> Schiff:
	return _schiffe.get(quelle, null) as Schiff


## Zahl der Schiffe.
func schiffe_anzahl() -> int:
	return _schiffe.size()


## Alle Schiffe aufsteigend nach `quelle`.
func schiffe() -> Array[Schiff]:
	var r: Array[Schiff] = []
	for q: int in _quellen_sortiert():
		r.append(_schiffe[q] as Schiff)
	return r


## Setzt den Zähler eines Besitzers.
func zaehler_setzen(besitzer: int, zaehler: WartezeitZaehler) -> void:
	_zaehler[besitzer] = zaehler


## Zähler des Besitzers, sonst null.
func zaehler(besitzer: int) -> WartezeitZaehler:
	return _zaehler.get(besitzer, null) as WartezeitZaehler


## Schreibt den Abschnitt in der Reihenfolge des Klassenkommentars.
func schreiben(schreiber: AbschnittSchreiber) -> void:
	schreiber.ganzzahl(_schiffe.size())
	for q: int in _quellen_sortiert():
		_schiff_schreiben(schreiber, _schiffe[q] as Schiff)
	var besitzer: Array = _zaehler.keys()
	besitzer.sort()
	schreiber.ganzzahl(besitzer.size())
	for b: int in besitzer:
		var z: WartezeitZaehler = _zaehler[b] as WartezeitZaehler
		schreiber.ganzzahl(b)
		schreiber.ganzzahl(z.summe)
		schreiber.ganzzahl(z.n)
		schreiber.ganzzahl(z.t)


## Liest den Abschnitt auf einer Kopie; der eigene Zustand ändert sich nur bei Erfolg.
## Scheitert (false) bei unbekannter Version, abgeschnittenem oder überlangem Abschnitt, negativer Zahl,
## `quelle` oder `besitzer` außerhalb des Bereichs oder nicht aufsteigend, `zustand` oder `richtung`
## außerhalb der Werte, `ausscheidend` ungleich 0 oder 1, `reisezaehler` über 2^32−1.
func lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var schiffe_neu: Dictionary = {}
	var zaehler_neu: Dictionary = {}
	var anzahl: int = leser.ganzzahl()
	if anzahl < 0:
		return false
	var vorige: int = -1
	for i: int in anzahl:
		var s: Schiff = _schiff_lesen(leser)
		if s == null or s.quelle <= vorige:
			return false
		vorige = s.quelle
		schiffe_neu[s.quelle] = s
	var anzahl_besitzer: int = leser.ganzzahl()
	if anzahl_besitzer < 0 or not leser.ok():
		return false
	var vorigen_besitzer: int = -1
	for i: int in anzahl_besitzer:
		var b: int = leser.ganzzahl()
		var z: WartezeitZaehler = WartezeitZaehler.neu(leser.ganzzahl(), leser.ganzzahl(), leser.ganzzahl())
		if not leser.ok() or not Kennungen.besitzer_gueltig(b) or b <= vorigen_besitzer:
			return false
		if z.summe < 0 or z.n < 0 or z.t < 0:
			return false
		vorigen_besitzer = b
		zaehler_neu[b] = z
	if not leser.ok() or not leser.am_ende():
		return false
	_schiffe = schiffe_neu
	_zaehler = zaehler_neu
	return true


## Tiefe Kopie für einen Fork: eigene [Schiff]- und [Posten]-Objekte, eigene Zähler.
func kopieren() -> SchiffeAbschnitt:
	var k: SchiffeAbschnitt = SchiffeAbschnitt.new()
	for q: int in _schiffe:
		k._schiffe[q] = _schiff_kopieren(_schiffe[q] as Schiff)
	for b: int in _zaehler:
		var z: WartezeitZaehler = _zaehler[b] as WartezeitZaehler
		k._zaehler[b] = WartezeitZaehler.neu(z.summe, z.n, z.t)
	return k


func _quellen_sortiert() -> Array:
	var q: Array = _schiffe.keys()
	q.sort()
	return q


func _schiff_schreiben(schreiber: AbschnittSchreiber, s: Schiff) -> void:
	schreiber.ganzzahl(s.quelle)
	schreiber.ganzzahl(s.besitzer)
	schreiber.text(String(s.klasse))
	schreiber.ganzzahl(s.linie)
	schreiber.ganzzahl(s.hafen)
	schreiber.ganzzahl(s.richtung)
	schreiber.ganzzahl(s.abschnitt)
	schreiber.ganzzahl(s.zustand)
	schreiber.ganzzahl(s.t_start)
	schreiber.ganzzahl(s.t_ankunft)
	schreiber.ganzzahl(s.t_abfahrt)
	schreiber.ganzzahl(s.planungsnummer)
	schreiber.ganzzahl(1 if s.ausscheidend else 0)
	schreiber.ganzzahl(s.posten.size())
	for p: Posten in s.posten:
		schreiber.ganzzahl(p.kennung)
		schreiber.ganzzahl(p.menge_teu)
		schreiber.ganzzahl(p.ausstieg_hafen)
	schreiber.ganzzahl(s.reisezaehler)


# Liest ein Schiff; null bei Scheitern.
func _schiff_lesen(leser: AbschnittLeser) -> Schiff:
	var quelle: int = leser.ganzzahl()
	var besitzer: int = leser.ganzzahl()
	var klasse: String = leser.text()
	var linie: int = leser.ganzzahl()
	var hafen: int = leser.ganzzahl()
	var richtung: int = leser.ganzzahl()
	var abschnitt: int = leser.ganzzahl()
	var zustand: int = leser.ganzzahl()
	var t_start: int = leser.ganzzahl()
	var t_ankunft: int = leser.ganzzahl()
	var t_abfahrt: int = leser.ganzzahl()
	var planungsnummer: int = leser.ganzzahl()
	var ausscheidend: int = leser.ganzzahl()
	var anzahl_posten: int = leser.ganzzahl()
	if not leser.ok() or anzahl_posten < 0:
		return null
	var posten: Array[Posten] = []
	for i: int in anzahl_posten:
		var p: Posten = Posten.neu(leser.ganzzahl(), leser.ganzzahl(), leser.ganzzahl())
		if not leser.ok() or p.menge_teu < 0:
			return null
		posten.append(p)
	var reisezaehler: int = leser.ganzzahl()
	if not leser.ok():
		return null
	if not Kennungen.quelle_gueltig(quelle) or not Kennungen.besitzer_gueltig(besitzer):
		return null
	if richtung < 0 or richtung > Linie.Richtung.ZURUECK or zustand < 0 or zustand >= ZUSTAENDE:
		return null
	if ausscheidend < 0 or ausscheidend > 1 or reisezaehler < 0 or reisezaehler > Kennungen.ZAEHLER_MAX:
		return null
	var s: Schiff = Schiff.new(quelle, besitzer, StringName(klasse), hafen, richtung as Linie.Richtung)
	s.linie = linie
	s.abschnitt = abschnitt
	s.zustand = zustand as SchiffZustand.Wert
	s.t_start = t_start
	s.t_ankunft = t_ankunft
	s.t_abfahrt = t_abfahrt
	s.planungsnummer = planungsnummer
	s.ausscheidend = ausscheidend == 1
	s.posten = posten
	s.reisezaehler = reisezaehler
	return s


func _schiff_kopieren(a: Schiff) -> Schiff:
	var s: Schiff = Schiff.new(a.quelle, a.besitzer, a.klasse, a.hafen, a.richtung)
	s.linie = a.linie
	s.abschnitt = a.abschnitt
	s.zustand = a.zustand
	s.t_start = a.t_start
	s.t_ankunft = a.t_ankunft
	s.t_abfahrt = a.t_abfahrt
	s.planungsnummer = a.planungsnummer
	s.ausscheidend = a.ausscheidend
	for p: Posten in a.posten:
		s.posten.append(Posten.neu(p.kennung, p.menge_teu, p.ausstieg_hafen))
	s.reisezaehler = a.reisezaehler
	return s
