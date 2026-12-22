## Fake der [PlattformBruecke] für headless Tests (ADR-0008 §3).
##
## Merkt sich die Aufrufe in Reihenfolge und speist Meldungen des Skripts ein. Auf Wunsch spielt er bei `feld_schliessen`
## und bei `feld_oeffnen` synchron ein `blur` des alten Felds zurück, wie Chromium es beim Entfernen eines fokussierten
## Felds tut.
class_name FakePlattformBruecke
extends PlattformBruecke

## Aufruf von `feld_oeffnen`.
const OEFFNEN: StringName = &"oeffnen"
## Aufruf von `feld_setzen`.
const SETZEN: StringName = &"setzen"
## Aufruf von `feld_schliessen`.
const SCHLIESSEN: StringName = &"schliessen"
## Aufruf von `tippflaeche_entfernen`.
const TIPP_ENTFERNEN: StringName = &"tipp_entfernen"

## Was `verfuegbar()` liefert.
var verfuegbar_wert: bool = true
## Die Fensterbreite in CSS-Pixeln.
var fensterbreite: float = 390.0
## Wenn gesetzt, sendet der Fake beim Schließen oder Ersetzen ein `verlassen` des alten Felds.
var blur_beim_entfernen: bool = false

## Wenn gesetzt, verhält sich der Geräte-Speicher wie ein werfendes `localStorage`: Lesen liefert `""`, Schreiben `false`
## und ändert nichts (privater Modus, Speicher voll oder gesperrt).
var speicher_wirft: bool = false

## Was `tippflaeche_setzen` liefert; `false` heißt, das Skript konnte keine Fläche anlegen.
var tippflaeche_erlaubt: bool = true

var _tippflaechen: Dictionary = {}
var _ziel: Callable = Callable()
var _speicher: Dictionary = {}
var _aufrufe: Array[Dictionary] = []
var _aktuelles_feld: int = -1


func verfuegbar() -> bool:
	return verfuegbar_wert


func rueckruf_anmelden(ziel: Callable) -> void:
	_ziel = ziel


func feld_oeffnen(feld: int, art: StringName, vorgabe: String, rechteck_css: Rect2) -> void:
	_aufrufe.append({&"name": OEFFNEN, &"feld": feld, &"art": art, &"vorgabe": vorgabe, &"rechteck": rechteck_css})
	var alt: int = _aktuelles_feld
	_aktuelles_feld = feld
	if blur_beim_entfernen and alt >= 0:
		einspeisen(&"beendet", &"verlassen", alt)


func feld_setzen(text: String) -> void:
	_aufrufe.append({&"name": SETZEN, &"text": text})


func feld_schliessen() -> void:
	_aufrufe.append({&"name": SCHLIESSEN})
	var alt: int = _aktuelles_feld
	_aktuelles_feld = -1
	if blur_beim_entfernen and alt >= 0:
		einspeisen(&"beendet", &"verlassen", alt)


func fenster_breite_css() -> float:
	return fensterbreite


func geraet_lesen_roh(schluessel: String) -> String:
	return "" if speicher_wirft else str(_speicher.get(schluessel, ""))


func geraet_schreiben_roh(schluessel: String, wert: String) -> bool:
	if speicher_wirft:
		return false
	_speicher[schluessel] = wert
	return true


func tippflaeche_setzen(kennung: int, art: StringName, rechteck_css: Rect2, beschriftung: String,
		inhalt: PackedByteArray, grenze: int) -> bool:
	_tippflaechen.erase(kennung)
	if tippflaeche_erlaubt:
		_tippflaechen[kennung] = {&"art": art, &"rechteck": rechteck_css, &"beschriftung": beschriftung,
				&"inhalt": inhalt, &"grenze": grenze}
	return tippflaeche_erlaubt


func tippflaeche_bewegen(kennung: int, rechteck_css: Rect2) -> void:
	_tippflaechen[kennung][&"rechteck"] = rechteck_css


func tippflaeche_entfernen(kennung: int) -> void:
	_aufrufe.append({&"name": TIPP_ENTFERNEN, &"kennung": kennung})
	_tippflaechen.erase(kennung)


## Die liegenden Tippflächen je Kennung: `art`, `rechteck` (CSS), `beschriftung`, `inhalt`, `grenze`.
func tippflaechen() -> Dictionary:
	return _tippflaechen


## Speist eine Meldung des Skripts ein; [param feld] ist standardmäßig das zuletzt geöffnete Feld.
func einspeisen(art: StringName, wert: Variant, feld: int = -2) -> void:
	if _ziel.is_valid():
		_ziel.call(art, wert, _aktuelles_feld if feld == -2 else feld)


## Alle Aufrufe in Reihenfolge (Kopie).
func aufrufe() -> Array[Dictionary]:
	return _aufrufe.duplicate()


## Die Nummer des zuletzt geöffneten Felds, -1 nach dem Schließen.
func aktuelles_feld() -> int:
	return _aktuelles_feld
