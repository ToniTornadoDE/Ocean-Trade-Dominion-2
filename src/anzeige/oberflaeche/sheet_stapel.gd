## Sheet-Stapel der Entscheidungs-Oberfläche mit höchstens zwei Ebenen (EO Story 004; GDD Regeln 5, 6, 20;
## ADR-0007 §1; TR-oberflaeche-006).
##
## Reiner Darstellungszustand. Jede Operation liefert die neue Oberkante: `sheet_oben` des obersten [Sheet] oder die
## Bildhöhe H, wenn der Stapel leer ist (Regel 6). Melden an die Karte ist Sache von [Oberflaeche].
class_name SheetStapel
extends RefCounted

var _masse: OberflaecheMasse
var _bild: Dictionary
var _kf_oben: float
var _ebenen: Array[Sheet] = []


## Neuer leerer Stapel; [param bild] hat `b`, `h`, `safe_o`, `safe_u`; [param kf_oben] ist die Oberkante der
## Kartenfläche.
func _init(masse: OberflaecheMasse, bild: Dictionary, kf_oben: float) -> void:
	_masse = masse
	_bild = bild
	_kf_oben = kf_oben


## Setzt Bild und Kartenoberkante neu (Drehen, Hinweisband) und liefert die Oberkante.
func bild_setzen(bild: Dictionary, kf_oben: float) -> float:
	_bild = bild
	_kf_oben = kf_oben
	return oberkante()


## Öffnet [param sheet] als Ebene 1 und ersetzt den ganzen Stapel (Leiste, Kartentreffer, Folge; Regel 5).
func oeffnen(sheet: Sheet) -> float:
	sheet.ebene_2 = false
	_ebenen = [sheet]
	return oberkante()


## Öffnet [param sheet] als Ebene 2 aus der obersten Ebene. Ist schon Ebene 2 offen, rückt der Stapel nach: die
## bisherige Ebene 2 wird Ebene 1, die alte Ebene 1 schließt (Regel 5). Bei leerem Stapel wirkt es wie [method oeffnen].
func aufsetzen(sheet: Sheet) -> float:
	if _ebenen.is_empty():
		return oeffnen(sheet)
	if _ebenen.size() >= 2:
		var neu_unten: Sheet = _ebenen[1]
		neu_unten.ebene_2 = false
		_ebenen = [neu_unten]
	sheet.ebene_2 = true
	_ebenen.append(sheet)
	return oberkante()


## „‹ Zurück“: schließt Ebene 2 und zeigt die Oberfläche, aus der sie geöffnet wurde. Ohne Ebene 2 bleibt der Stapel.
func zurueck() -> float:
	if _ebenen.size() >= 2:
		_ebenen.pop_back()
	return oberkante()


## Schließt den ganzen Stapel; liefert H.
func schliessen() -> float:
	_ebenen.clear()
	return oberkante()


## Ersetzt die oberste Ebene durch [param sheet] auf derselben Ebene (etwa „Nach dem Schiffskauf“, Regel 8).
func ersetzen(sheet: Sheet) -> float:
	if _ebenen.is_empty():
		return oeffnen(sheet)
	sheet.ebene_2 = _ebenen.size() >= 2
	_ebenen[_ebenen.size() - 1] = sheet
	return oberkante()


## `sheet_oben` des obersten Sheets; H bei leerem Stapel.
func oberkante() -> float:
	if _ebenen.is_empty():
		return float(_bild["h"])
	return _ebenen.back().oberkante(_masse, _bild, _kf_oben)


## Größte Höhe des obersten Sheets (`x`) und seines Teils unter `daumen_oben` (`y`) in dp über `safe_u`; ohne Sheet 0.
func grenzen() -> Vector2:
	if _ebenen.is_empty():
		return Vector2.ZERO
	var unten: float = float(_bild["h"]) - float(_bild["safe_u"])
	var daumen_oben: float = _ebenen.back().daumen_oben(_masse, _bild)
	if _ebenen.back().oben_fest:
		return Vector2(unten - oberkante(), unten - daumen_oben)
	return Vector2(unten - _masse.sheet_oben_min(_kf_oben, daumen_oben), unten - daumen_oben)


## Feldhöhe des obersten Sheets in dp, höchstens so groß, dass über ihm `karte_rest` von der Karte sichtbar bleibt
## (GDD `sheet_oben`); für Felder, die bei vergrößerter Schrift scrollen (Regel 25). Ohne Sheet oder Felder 0.
func feld_h_im_bild() -> float:
	if _ebenen.is_empty() or _ebenen.back().n_felder <= 0:
		return 0.0
	var sheet: Sheet = _ebenen.back()
	var frei: float = _kf_oben + _masse.karte_rest
	var zu_hoch: float = frei - _masse.sheet_oben_min(_kf_oben, sheet.daumen_oben(_masse, _bild))
	return maxf(sheet.zeile_h - maxf(zu_hoch, 0.0) / float(sheet.n_felder), 0.0)


## Das oberste Sheet; `null` bei leerem Stapel.
func oben() -> Sheet:
	return null if _ebenen.is_empty() else _ebenen.back()


## Die Ebenen von unten (Ebene 1) nach oben.
func ebenen() -> Array[Sheet]:
	return _ebenen.duplicate()


## Anzahl offener Ebenen (0 bis 2).
func tiefe() -> int:
	return _ebenen.size()


## Ob der Stapel leer ist.
func leer() -> bool:
	return _ebenen.is_empty()
