## Modulhülle von Fracht und Nachfrage (Fracht Story 002, ADR-0005 §1, §5, §8 und §13,
## TR-fracht-001, TR-fracht-007).
##
## Sitzt an der Stelle `fracht` der Systemordnung. Die Hülle hält den [FrachtZustand], nennt die
## vier Ereignisarten nur als Namen (IDs und Phasen stehen in den Regeldaten) und besitzt keine
## Kommandoart. Fehlaufrufe gehen über [method Fachsystem.fehler_melden] an E des Kerns; Fracht
## führt keinen eigenen Fehlerzähler F (ADR-0005 §13, Fracht Story 030). Das GDD nennt noch F.
##
## Die APIs anderer Systeme holt die Hülle später im Hook `apis_verdrahten` (ADR-0005 §1,
## Nachtrag 2026-12-12), nicht per Konstruktor. Rümpfe: Abschnitt (Story 003), Ereignisse
## (Stories 011 und 012), Einplanung (013), Wegplan (015, 017), API-Methoden (018 bis 021).
class_name Fracht
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"fracht"
## Version des Abschnitts `fracht`.
const VERSION: int = 1
## Ereignisart: Nachfrage wächst und wandert, einmal je Spieltag.
const EREIGNIS_NACHFRAGE_WANDEL: StringName = &"nachfrage_wandel"
## Ereignisart: an einem Hafen entsteht Fracht.
const EREIGNIS_FRACHT_ENTSTEHT: StringName = &"fracht_entsteht"
## Ereignisart: erste Einplanung von `fracht_entsteht` (Quelle der Zufallsziehung beim Start).
const EREIGNIS_FRACHT_START: StringName = &"fracht_start"
## Ereignisart: Phase der Nachfragewellen (Quelle der Zufallsziehung).
const EREIGNIS_NACHFRAGE_PHASE: StringName = &"nachfrage_phase"
## Grund der Ablehnung: Fracht besitzt keine Kommandoart.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"
## Fehlerart: ein Kommando wird angewendet, obwohl Fracht keines besitzt.
const FEHLER_KOMMANDO: StringName = &"fracht_kommando_ohne_besitz"
## Fehlerart: ein Ereignis erreicht die Hülle, bevor die Behandlung steht (Stories 011, 012).
const FEHLER_EREIGNIS: StringName = &"fracht_ereignis_nicht_behandelt"

var _einstellungen: KernEinstellungen
var _regeln: FrachtRegeln
var _zustand: FrachtZustand = FrachtZustand.new()
var _api: FrachtApi
## Lesesichten des Verlaufs; liefert die Laufzeit für `nachfrage_faktor`. Story 013 setzt sie in
## `startzustand_anlegen` und `nach_laden_ableiten` über [method lesesichten_setzen].
var _lesesichten: LesesichtRegister = null
## Phase je Paar der Regeldaten (Reihenfolge von [method FrachtRegeln.paare]); Story 013 zieht sie
## bei der Gründung und setzt sie über [method phasen_setzen]. Abgeleitet, nicht im Abschnitt.
var _phasen: Array[int] = []
## Weltzeit des nächsten `nachfrage_wandel`; 0, solange keines geplant ist (Story 013 plant das erste).
var _wandel_s: int = 0
## Weltzeit des nächsten `fracht_entsteht` je Hafen; fehlt der Hafen, ist keines geplant (Story 013).
var _entsteht_s: Dictionary[int, int] = {}
## Region je Hafenkennung für die Zielwahl; Story 013 setzt sie aus den Weltdaten.
var _regionen: Dictionary[int, int] = {}
## Zufallsquelle `Callable(quelle, art, index) -> int`; Story 013 bindet sie an den Kern.
var _zufall: Callable = Callable()


## [param einstellungen] wird nur gelesen, [param regeln] sind die geprüften Regeldaten.
func _init(einstellungen: KernEinstellungen, regeln: FrachtRegeln) -> void:
	_einstellungen = einstellungen
	_regeln = regeln
	_api = Aufrufe.new(self)


## Der Zustand, zum Lesen für Tests und Lesesichten.
func zustand() -> FrachtZustand:
	return _zustand


## Setzt die Lesesichten, aus denen Fracht die Laufzeit liest (Fracht Story 010).
func lesesichten_setzen(lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten


## Setzt die Phase je Paar für die Anziehung des Tages (Story 013 beim Gründen und Laden).
func phasen_setzen(phasen: Array[int]) -> void:
	_phasen = phasen.duplicate()


## Weltzeit des nächsten geplanten `nachfrage_wandel`; 0, solange keines geplant ist.
func naechster_wandel_s() -> int:
	return _wandel_s


## Merkt die Weltzeit des nächsten `nachfrage_wandel` (Story 013 beim Anlegen der Welt).
func wandel_planen(zeit_s: int) -> void:
	_wandel_s = zeit_s


## Setzt die Region je Hafenkennung für die Zielwahl (Story 013 beim Gründen und Laden).
func regionen_setzen(regionen: Dictionary[int, int]) -> void:
	_regionen = regionen.duplicate()


## Setzt die Zufallsquelle `Callable(quelle: int, art: int, index: int) -> int` (Story 013 bindet
## sie an `zufall_wert` des Kerns mit dem Seed der Welt; Tests binden den ZW-Stub). Ein Callable hält
## ein RefCounted-Ziel nicht am Leben: der Aufrufer behält das Objekt der Quelle.
func zufall_setzen(zufall: Callable) -> void:
	_zufall = zufall


## Merkt die Weltzeit des nächsten `fracht_entsteht` von [param hafen]; 0 oder weniger löscht sie.
func entsteht_planen(hafen: int, zeit_s: int) -> void:
	if zeit_s > 0:
		_entsteht_s[hafen] = zeit_s
	else:
		_entsteht_s.erase(hafen)


## Weltzeit des nächsten `fracht_entsteht` von [param hafen]; 0, solange keines geplant ist.
func naechstes_entsteht_s(hafen: int) -> int:
	return _entsteht_s.get(hafen, 0)


## Die geplanten Ereignisse, die der Host einreiht: `nachfrage_wandel`, dann `fracht_entsteht` je
## Hafen aufsteigend nach Kennung (Quelle = Hafen); leer, solange keines geplant ist.
func geplante_ereignisse() -> Array[Ereignis]:
	var liste: Array[Ereignis] = []
	if _wandel_s > 0:
		var ereignis: Ereignis = Ereignis.new()
		ereignis.zeit = _wandel_s
		ereignis.art = EREIGNIS_NACHFRAGE_WANDEL
		liste.append(ereignis)
	var haefen: Array[int] = _entsteht_s.keys()
	haefen.sort()
	for h: int in haefen:
		var e: Ereignis = Ereignis.new()
		e.zeit = _entsteht_s[h]
		e.art = EREIGNIS_FRACHT_ENTSTEHT
		e.quelle = h
		liste.append(e)
	return liste


## Die API, die der Host unter `fracht` und der Rolle `FrachtApi` beim Kern anmeldet.
func api() -> FrachtApi:
	return _api


func schluessel() -> StringName:
	return SCHLUESSEL


func version() -> int:
	return VERSION


## Schreibt den Abschnitt `fracht` Version 1 in fester Feldreihenfolge, nur Ganzzahlen. Jede
## Gruppe beginnt mit ihrer Länge; alle Gruppen laufen aufsteigend nach dem genannten Schlüssel.
## Der Wegplan gehört nicht hinein (GDD Regel 13), er wird nach dem Laden neu gerechnet.
## 1. Gewichte: n, je Hafen (aufsteigend): hafen, aufkommen, anziehung.
## 2. Faktoren: n, je Hafen (aufsteigend): hafen, faktor_pm, ende_s.
## 3. Kennungszähler: n, je Hafen (aufsteigend): hafen, zähler.
## 4. Index n: n, je Hafen (aufsteigend): hafen, wert.
## 5. Ladungen (wartende und fahrende, `hafen` 0 = fahrend), aufsteigend nach Kennung: n, je Ladung
##    kennung_quelle, kennung_zaehler, herkunft, ziel, menge, besitzer, hafen, warten_seit, lade_hafen.
## 6. Bediente Linien: n, je Linie (aufsteigend): quelle.
## 7. Abgeliefert gesamt: n, je Besitzer (aufsteigend): besitzer, teu.
## 8. Abgeliefert heute: n, je Paar (Besitzer, dann Zielhafen, aufsteigend): besitzer, ziel, teu.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	var z: FrachtZustand = _zustand
	var gewichte: Array[int] = z.gewichts_haefen()
	schreiber.ganzzahl(gewichte.size())
	for h: int in gewichte:
		schreiber.ganzzahl(h)
		schreiber.ganzzahl(z.aufkommen(h))
		schreiber.ganzzahl(z.anziehung(h))
	var faktoren: Array[int] = z.faktor_haefen()
	schreiber.ganzzahl(faktoren.size())
	for h: int in faktoren:
		schreiber.ganzzahl(h)
		schreiber.ganzzahl(z.faktor_pm(h))
		schreiber.ganzzahl(z.faktor_ende_s(h))
	var zaehler: Array[int] = z.kennungszaehler_haefen()
	schreiber.ganzzahl(zaehler.size())
	for h: int in zaehler:
		schreiber.ganzzahl(h)
		schreiber.ganzzahl(z.naechster_kennungszaehler(h))
	var indizes: Array[int] = z.index_haefen()
	schreiber.ganzzahl(indizes.size())
	for h: int in indizes:
		schreiber.ganzzahl(h)
		schreiber.ganzzahl(z.index_n(h))
	var ladungen: Array[Ladung] = z.ladungen()
	schreiber.ganzzahl(ladungen.size())
	for l: Ladung in ladungen:
		schreiber.ganzzahl(l.kennung_quelle)
		schreiber.ganzzahl(l.kennung_zaehler)
		schreiber.ganzzahl(l.herkunft)
		schreiber.ganzzahl(l.ziel)
		schreiber.ganzzahl(l.menge)
		schreiber.ganzzahl(l.besitzer)
		schreiber.ganzzahl(l.hafen)
		schreiber.ganzzahl(l.warten_seit)
		schreiber.ganzzahl(l.lade_hafen)
	var linien: Array[int] = z.bediente_linien()
	schreiber.ganzzahl(linien.size())
	for linie: int in linien:
		schreiber.ganzzahl(linie)
	var besitzer: Array[int] = z.abgeliefert_besitzer()
	schreiber.ganzzahl(besitzer.size())
	for b: int in besitzer:
		schreiber.ganzzahl(b)
		schreiber.ganzzahl(z.abgeliefert_gesamt(b))
	var paare: int = 0
	for b: int in z.abgeliefert_heute_besitzer():
		paare += z.abgeliefert_heute_ziele(b).size()
	schreiber.ganzzahl(paare)
	for b: int in z.abgeliefert_heute_besitzer():
		for ziel: int in z.abgeliefert_heute_ziele(b):
			schreiber.ganzzahl(b)
			schreiber.ganzzahl(ziel)
			schreiber.ganzzahl(z.abgeliefert_heute(b, ziel))


## Liest Abschnitt `fracht` Version 1 in die Reihenfolge von [method abschnitt_schreiben] in einen
## neuen Zustand; der eigene Zustand ändert sich nur bei Erfolg. Gibt false zurück bei jeder
## anderen Version (Regel 12 des Spielstands entscheidet der Spielstand, nicht Fracht), falscher
## Form, Resten am Ende, nicht aufsteigenden Schlüsseln oder negativen Werten, wo keine gelten.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var neu: FrachtZustand = FrachtZustand.new()
	if not _gruppen_lesen(leser, neu) or not leser.ok() or not leser.am_ende():
		return false
	neu.fehler_port_setzen(_fehler_port)
	_zustand = neu
	return true


## Unverdrahtete Kopie mit tiefer Kopie des Zustands; den Fehler-Port setzt der Fork.
func kopieren() -> Fachsystem:
	var kopie: Fracht = Fracht.new(_einstellungen, _regeln)
	kopie._zustand = _zustand.kopieren()
	kopie._phasen = _phasen.duplicate()
	kopie._wandel_s = _wandel_s
	kopie._entsteht_s = _entsteht_s.duplicate()
	kopie._regionen = _regionen.duplicate()
	kopie._zufall = _zufall
	return kopie


## Genau die vier Namen, ohne IDs und Phasen.
func ereignisarten() -> Array[StringName]:
	return [EREIGNIS_NACHFRAGE_WANDEL, EREIGNIS_FRACHT_ENTSTEHT, EREIGNIS_FRACHT_START,
			EREIGNIS_NACHFRAGE_PHASE]


## Fracht besitzt keine Kommandoart.
func kommandoarten() -> Array[StringName]:
	return []


## Wirkungsfrei: lehnt jede Art ab, der Kern ordnet Kommandos über `kommandoarten()` zu.
func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.angenommen = false
	ergebnis.grund = GRUND_UNBEKANNTE_ART
	return ergebnis


## Ein Kommando erreicht Fracht nie; der Aufruf ist ein Programmfehler, der Zustand bleibt.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	fehler_melden(FEHLER_KOMMANDO, kommando.besitzer)
	return Wirkung.new()


## `nachfrage_wandel` (Story 011) und `fracht_entsteht` (Story 012) wirken und merken ihr nächstes
## Ereignis; jede andere Art ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	if ereignis.art == EREIGNIS_FRACHT_ENTSTEHT:
		_entsteht_behandeln(ereignis)
		return
	if ereignis.art != EREIGNIS_NACHFRAGE_WANDEL:
		fehler_melden(FEHLER_EREIGNIS, ereignis.quelle)
		return
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	_wandel_s = NachfrageWandel.behandeln(_zustand, _regeln, _phasen, ereignis.zeit, zaehler)


# Ohne Zufallsquelle oder für einen Hafen ohne Gewichte geschieht nichts außer dem Fehler in E.
func _entsteht_behandeln(ereignis: Ereignis) -> void:
	if not _zufall.is_valid() or not _zustand.gewichts_haefen().has(ereignis.quelle):
		fehler_melden(FEHLER_EREIGNIS, ereignis.quelle)
		return
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	var naechstes: int = FrachtEntsteht.behandeln(_zustand, _regeln, _regionen, ereignis.quelle,
			ereignis.zeit, _zufall, zaehler)
	entsteht_planen(ereignis.quelle, naechstes)


## Setzt den Port am System und am Zustand, damit beide an E des Verlaufs melden.
func fehler_port_setzen(port: FehlerPort) -> void:
	super.fehler_port_setzen(port)
	_zustand.fehler_port_setzen(port)


# Liest die Gruppen 1 bis 8 in `z`; false bei Formfehler oder Verstoß gegen die Ordnung.
func _gruppen_lesen(leser: AbschnittLeser, z: FrachtZustand) -> bool:
	var vorher: int = -1
	var n: int = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var h: int = leser.ganzzahl()
		var auf: int = leser.ganzzahl()
		var anz: int = leser.ganzzahl()
		if not leser.ok() or h <= vorher or h < 1 or auf < 0 or anz < 0:
			return false
		vorher = h
		z.aufkommen_setzen(h, auf)
		z.anziehung_setzen(h, anz)
	if n < 0:
		return false
	vorher = -1
	n = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var h: int = leser.ganzzahl()
		var pm: int = leser.ganzzahl()
		var ende: int = leser.ganzzahl()
		if not leser.ok() or h <= vorher or h < 1 or pm < 0 or ende < 0:
			return false
		vorher = h
		z.faktor_setzen(h, pm, ende)
	if n < 0:
		return false
	vorher = -1
	n = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var h: int = leser.ganzzahl()
		var w: int = leser.ganzzahl()
		if not leser.ok() or h <= vorher or h < 1 or w < 0:
			return false
		vorher = h
		z.kennungszaehler_setzen(h, w)
	if n < 0:
		return false
	vorher = -1
	n = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var h: int = leser.ganzzahl()
		var w: int = leser.ganzzahl()
		if not leser.ok() or h <= vorher or h < 1 or w < 0:
			return false
		vorher = h
		z.index_n_setzen(h, w)
	if n < 0:
		return false
	if not _ladungen_lesen(leser, z):
		return false
	vorher = -1
	n = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var linie: int = leser.ganzzahl()
		if not leser.ok() or linie <= vorher or linie < 1:
			return false
		vorher = linie
		z.bedient_setzen(linie, true)
	if n < 0:
		return false
	vorher = -1
	n = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var b: int = leser.ganzzahl()
		var teu: int = leser.ganzzahl()
		if not leser.ok() or b <= vorher or b < 0 or teu < 0:
			return false
		vorher = b
		z.abgeliefert_gesamt_setzen(b, teu)
	if n < 0:
		return false
	n = leser.ganzzahl()
	var letzter_b: int = -1
	var letztes_z: int = -1
	for i: int in range(maxi(n, 0)):
		var b: int = leser.ganzzahl()
		var ziel: int = leser.ganzzahl()
		var teu: int = leser.ganzzahl()
		if not leser.ok() or b < 0 or ziel < 1 or teu < 0:
			return false
		if b < letzter_b or (b == letzter_b and ziel <= letztes_z):
			return false
		letzter_b = b
		letztes_z = ziel
		z.abgeliefert_heute_setzen(b, ziel, teu)
	return n >= 0


# Gruppe 5: Ladungen, strikt aufsteigend nach Kennung, Menge mindestens 1.
func _ladungen_lesen(leser: AbschnittLeser, z: FrachtZustand) -> bool:
	var n: int = leser.ganzzahl()
	var vorige: Ladung = null
	for i: int in range(maxi(n, 0)):
		var quelle: int = leser.ganzzahl()
		var zaehler: int = leser.ganzzahl()
		var herkunft: int = leser.ganzzahl()
		var ziel: int = leser.ganzzahl()
		var menge: int = leser.ganzzahl()
		var besitzer: int = leser.ganzzahl()
		var hafen: int = leser.ganzzahl()
		var warten_seit: int = leser.ganzzahl()
		var l: Ladung = Ladung.neu(quelle, zaehler, herkunft, ziel, menge, besitzer, hafen, warten_seit)
		l.lade_hafen = leser.ganzzahl()
		if not leser.ok() or menge < 1 or hafen < 0 or l.lade_hafen < 0 or besitzer < 0 \
				or (vorige != null and Ladung.kennung_vergleichen(vorige, l) >= 0):
			return false
		vorige = l
		z.ladung_einfuegen(l)
	return n >= 0


## Rümpfe der [FrachtApi]; die Fachlogik folgt in den Stories 018 bis 021.
class Aufrufe:
	extends FrachtApi

	var _haus: Fracht


	func _init(haus: Fracht) -> void:
		_haus = haus


	func ladung_holen(_hafen: int, _linie: int, _richtung: Linie.Richtung, _frei: int) -> Array[Posten]:
		var leer: Array[Posten] = []
		return leer


	func ladung_abgeben(_hafen: int, _posten: Array[Posten]) -> void:
		return


	func ladung_zurueck(_hafen: int, _posten: Array[Posten]) -> void:
		return


	func linie_bedient(_linie: int, _bedient: bool) -> void:
		return


	func linie_angelegt(_linie: int) -> void:
		return


	func linie_aufgeloest(_linie: int) -> void:
		return


	## Ablehnung (dauer_s unter 1, unbekannter Hafen) lässt den Zustand unverändert (Story 010);
	## sie zählt nicht in E, damit die Prüfsumme gleich bleibt (GDD AC-22, ADR-0005 §13).
	func nachfrage_faktor(hafen: int, faktor_pm: int, dauer_s: int) -> bool:
		var jetzt: int = _haus._lesesichten.laufzeit_s() if _haus._lesesichten != null else 0
		return NachfrageFaktor.setzen(_haus._zustand, hafen, faktor_pm, dauer_s, jetzt)
