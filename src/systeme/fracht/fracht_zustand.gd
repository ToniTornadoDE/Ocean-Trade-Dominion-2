## Zustandsbehälter von Fracht und Nachfrage (Fracht Story 001, GDD Regeln 12 und 13, ADR-0005 §2).
##
## Hält die Ladungen (immer nach Kennung geordnet), Kennungszähler und Index n je Hafen,
## die Gewichte `aufkommen` und `anziehung` je Hafen. Fehlaufrufe gehen über den [FehlerPort]
## des Verlaufs an den Kern (ADR-0005 §8 und §13, Fracht Story 030); es gibt keinen eigenen Zähler.
## Nur ganze Zahlen. Wegpläne gehören nicht hierher (Regel 13).
class_name FrachtZustand
extends RefCounted

var _ladungen: Array[Ladung] = []
var _kennungszaehler: Dictionary[int, int] = {}
var _index_n: Dictionary[int, int] = {}
var _aufkommen: Dictionary[int, int] = {}
var _anziehung: Dictionary[int, int] = {}
## Fehler-Port des Verlaufs; die Kopie erhält keinen, den setzt der Fork für seinen Verlauf.
var _fehler_port: FehlerPort = null


## Nimmt `ladung` geordnet nach Kennung auf. Eine Ladung gleicher Kennung wird ersetzt.
func ladung_einfuegen(ladung: Ladung) -> void:
	var i: int = _suchen(ladung.kennung_quelle, ladung.kennung_zaehler)
	if i >= 0:
		_ladungen[i] = ladung
		return
	_ladungen.insert(_einfuegestelle(ladung), ladung)


## NUR TESTBAU (Test-Seam des GDD, Testvoraussetzungen): legt eine Ladung an, ohne Regel 7
## anzuwenden. Kennung: `quelle` = `herkunft`, Zähler = nächster Kennungszähler des Hafens.
## Gibt die neue Ladung zurück. Das Spiel legt Ladung nur über `fracht_entsteht` an (Story 012).
func ladung_anlegen(herkunft: int, ziel: int, menge: int, besitzer: int, hafen: int,
		warten_seit: int) -> Ladung:
	var zaehler: int = naechster_kennungszaehler(herkunft)
	_kennungszaehler[herkunft] = zaehler + 1
	var l: Ladung = Ladung.neu(herkunft, zaehler, herkunft, ziel, menge, besitzer, hafen, warten_seit)
	ladung_einfuegen(l)
	return l


## Entfernt die Ladung mit Kennung; wahr, wenn sie bestand.
func ladung_entfernen(quelle: int, zaehler: int) -> bool:
	var i: int = _suchen(quelle, zaehler)
	if i < 0:
		return false
	_ladungen.remove_at(i)
	return true


## Die Ladung mit Kennung, sonst `null`.
func ladung_mit_kennung(quelle: int, zaehler: int) -> Ladung:
	var i: int = _suchen(quelle, zaehler)
	return _ladungen[i] if i >= 0 else null


## Zahl aller Ladungen.
func ladungen_anzahl() -> int:
	return _ladungen.size()


## Ladung an Index `n` der nach Kennung geordneten Liste, sonst `null`.
func ladung_an(n: int) -> Ladung:
	return _ladungen[n] if n >= 0 and n < _ladungen.size() else null


## Alle Ladungen, nach Kennung geordnet (flache Liste, gleiche Objekte).
func ladungen() -> Array[Ladung]:
	return _ladungen.duplicate()


## Wartende Ladungen (`hafen` != 0), nach Kennung geordnet.
func wartende() -> Array[Ladung]:
	var r: Array[Ladung] = []
	for l: Ladung in _ladungen:
		if l.hafen != 0:
			r.append(l)
	return r


## Fahrende Ladungen (`hafen` == 0), nach Kennung geordnet.
func fahrende() -> Array[Ladung]:
	var r: Array[Ladung] = []
	for l: Ladung in _ladungen:
		if l.hafen == 0:
			r.append(l)
	return r


## Kennungszähler des Hafens: der Zähler, den die nächste Ladung bekommt (Start 0).
func naechster_kennungszaehler(hafen: int) -> int:
	return _kennungszaehler.get(hafen, 0)


## Setzt den Kennungszähler des Hafens.
func kennungszaehler_setzen(hafen: int, wert: int) -> void:
	_kennungszaehler[hafen] = wert


## Index n des Hafens für `zufall_wert` (Start 0).
func index_n(hafen: int) -> int:
	return _index_n.get(hafen, 0)


## Setzt den Index n des Hafens.
func index_n_setzen(hafen: int, wert: int) -> void:
	_index_n[hafen] = wert


## `aufkommen` (TEU je Spieltag) des Hafens, 0 wenn unbekannt.
func aufkommen(hafen: int) -> int:
	return _aufkommen.get(hafen, 0)


## Setzt `aufkommen` des Hafens.
func aufkommen_setzen(hafen: int, wert: int) -> void:
	_aufkommen[hafen] = wert


## `anziehung` des Hafens, 0 wenn unbekannt.
func anziehung(hafen: int) -> int:
	return _anziehung.get(hafen, 0)


## Setzt `anziehung` des Hafens.
func anziehung_setzen(hafen: int, wert: int) -> void:
	_anziehung[hafen] = wert


## Häfen mit Gewichten, aufsteigend.
func gewichts_haefen() -> Array[int]:
	var r: Array[int] = []
	for h: int in _aufkommen.keys():
		r.append(h)
	for h: int in _anziehung.keys():
		if not _aufkommen.has(h):
			r.append(h)
	r.sort()
	return r


## Setzt den Fehler-Port des Verlaufs (wie [method Fachsystem.fehler_port_setzen]).
func fehler_port_setzen(port: FehlerPort) -> void:
	_fehler_port = port


## Meldet einen Fehlaufruf über den Kern ([method FehlerPort.melden]): E des Verlaufs steigt um 1,
## die Fracht-Daten bleiben unberührt. Ohne Port geschieht nichts.
func fehler_melden(art: StringName, schluessel: int) -> void:
	if _fehler_port != null:
		_fehler_port.melden(art, schluessel)


## Tiefe, unabhängige Kopie für den Fork.
func kopieren() -> FrachtZustand:
	var k: FrachtZustand = FrachtZustand.new()
	for l: Ladung in _ladungen:
		k._ladungen.append(l.kopieren())
	k._kennungszaehler = _kennungszaehler.duplicate()
	k._index_n = _index_n.duplicate()
	k._aufkommen = _aufkommen.duplicate()
	k._anziehung = _anziehung.duplicate()
	return k


func _suchen(quelle: int, zaehler: int) -> int:
	var lo: int = 0
	var hi: int = _ladungen.size() - 1
	while lo <= hi:
		var mitte: int = (lo + hi) / 2
		var m: Ladung = _ladungen[mitte]
		if m.kennung_quelle == quelle and m.kennung_zaehler == zaehler:
			return mitte
		if m.kennung_quelle < quelle or (m.kennung_quelle == quelle and m.kennung_zaehler < zaehler):
			lo = mitte + 1
		else:
			hi = mitte - 1
	return -1


func _einfuegestelle(ladung: Ladung) -> int:
	var lo: int = 0
	var hi: int = _ladungen.size()
	while lo < hi:
		var mitte: int = (lo + hi) / 2
		if Ladung.kennung_vergleichen(_ladungen[mitte], ladung) < 0:
			lo = mitte + 1
		else:
			hi = mitte
	return lo
