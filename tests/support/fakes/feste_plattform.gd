## Fake-Plattform für headless Tests (ADR-0009 §2, ADR-0008 §3).
##
## Liefert eine vorgegebene [PlattformLage], speist Texteingaben und die Zurück-Geste ein und merkt sich die Aufrufe
## von Texteingabe und Ansage in Reihenfolge. Geräte-Werte liegen im Speicher des Fakes.
class_name FestePlattform
extends PlattformPort

## Aufruf von `texteingabe_oeffnen`.
const OEFFNEN: StringName = &"oeffnen"
## Aufruf von `texteingabe_setzen`.
const SETZEN: StringName = &"setzen"
## Aufruf von `texteingabe_schliessen`.
const SCHLIESSEN: StringName = &"schliessen"
## Aufruf von `live_ansage`.
const ANSAGE: StringName = &"ansage"

var _lage: PlattformLage
var _geraet: Dictionary = {}
var _aufrufe: Array[Dictionary] = []
var _geraet_schreiben_erlaubt: bool = true
var _tippflaechen: Dictionary = {}
var _tippflaechen_erlaubt: bool = true
var _bildfaktor: float = 1.0


## Baut den Fake; ohne [param lage_] gilt die neutrale Lage.
func _init(lage_: PlattformLage = null) -> void:
	_lage = lage_ if lage_ != null else PlattformLage.new()


## Die aktuelle Lage.
func lage() -> PlattformLage:
	return _lage


## Der eingespeiste Bildfaktor, 1 ohne [method bildfaktor_setzen].
func bildfaktor() -> float:
	return _bildfaktor


## Setzt den Bildfaktor und sendet [signal bildfaktor_geaendert] genau einmal.
func bildfaktor_setzen(faktor: float) -> void:
	_bildfaktor = faktor
	bildfaktor_geaendert.emit(faktor)


## Liest aus dem Speicher des Fakes; `""`, wenn der Schlüssel fehlt.
func geraet_lesen(schluessel: String) -> String:
	return _geraet.get(schluessel, "")


## Schreibt in den Speicher des Fakes; `false`, wenn [method geraet_schreiben_erlauben] es verweigert.
func geraet_schreiben(schluessel: String, wert: String) -> bool:
	if not _geraet_schreiben_erlaubt:
		return false
	_geraet[schluessel] = wert
	return true


## Merkt den Aufruf (`art`, `vorgabe`, `rechteck`) in [method aufrufe].
func texteingabe_oeffnen(art: StringName, vorgabe: String, rechteck: Rect2) -> void:
	_aufrufe.append({&"name": OEFFNEN, &"art": art, &"vorgabe": vorgabe, &"rechteck": rechteck})


## Merkt den Aufruf in [method aufrufe]; sendet kein Signal.
func texteingabe_setzen(text: String) -> void:
	_aufrufe.append({&"name": SETZEN, &"text": text})


## Merkt den Aufruf in [method aufrufe].
func texteingabe_schliessen() -> void:
	_aufrufe.append({&"name": SCHLIESSEN})


## Merkt den Aufruf in [method aufrufe].
func live_ansage(text: String) -> void:
	_aufrufe.append({&"name": ANSAGE, &"text": text})


## Merkt die Fläche in [method tippflaechen]; `false`, wenn [method tippflaechen_erlauben] es verweigert.
func tippflaeche_setzen(kennung: int, art: StringName, rechteck: Rect2, name: String, inhalt: PackedByteArray) -> bool:
	_tippflaechen.erase(kennung)
	if _tippflaechen_erlaubt:
		_tippflaechen[kennung] = {&"art": art, &"rechteck": rechteck, &"beschriftung": name, &"inhalt": inhalt}
	return _tippflaechen_erlaubt


## Ändert das Rechteck der gemerkten Fläche.
func tippflaeche_bewegen(kennung: int, rechteck: Rect2) -> void:
	if _tippflaechen.has(kennung):
		_tippflaechen[kennung][&"rechteck"] = rechteck


## Vergisst die Fläche.
func tippflaeche_entfernen(kennung: int) -> void:
	_tippflaechen.erase(kennung)


## Die liegenden Tippflächen je Kennung: `art`, `rechteck`, `beschriftung`, `inhalt`.
func tippflaechen() -> Dictionary:
	return _tippflaechen


## Lässt `tippflaeche_setzen` ab jetzt [param erlaubt] oder scheitern (`false`), wie ein Browser ohne das Skript.
func tippflaechen_erlauben(erlaubt: bool) -> void:
	_tippflaechen_erlaubt = erlaubt


## Speist den Druckzustand ein (sendet [signal tippflaeche_gedrueckt]).
func druck_einspeisen(kennung: int, gedrueckt: bool) -> void:
	tippflaeche_gedrueckt.emit(kennung, gedrueckt)


## Speist das Ergebnis eines Tipps ein (sendet [signal tippflaeche_ergebnis]).
func ergebnis_einspeisen(kennung: int, ergebnis: StringName, daten: PackedByteArray = PackedByteArray()) -> void:
	tippflaeche_ergebnis.emit(kennung, ergebnis, daten)


## Setzt die Lage und sendet [signal lage_geaendert] genau einmal.
func lage_setzen(lage_: PlattformLage) -> void:
	_lage = lage_
	lage_geaendert.emit(_lage)


## Speist eine Texteingabe ein (sendet [signal texteingabe_geaendert]).
func eingabe_einspeisen(text: String) -> void:
	texteingabe_geaendert.emit(text)


## Speist das Ende der Texteingabe ein (sendet [signal texteingabe_beendet] genau einmal); [param grund] ist
## `&"bestaetigt"` oder `&"verlassen"`.
func beendet_einspeisen(grund: StringName) -> void:
	texteingabe_beendet.emit(grund)


## Speist die Zurück-Geste ein (sendet [signal zurueck_geste]).
func zurueck_einspeisen() -> void:
	zurueck_geste.emit()


## Lässt `geraet_schreiben` ab jetzt [param erlaubt] oder verweigern (`false`), etwa für einen vollen Speicher.
func geraet_schreiben_erlauben(erlaubt: bool) -> void:
	_geraet_schreiben_erlaubt = erlaubt


## Alle Aufrufe von Texteingabe und Ansage in Reihenfolge: je ein Dictionary mit `name` (siehe Konstanten) und den
## Argumenten (`art`, `vorgabe`, `rechteck` bei [constant OEFFNEN]; `text` bei [constant SETZEN] und [constant ANSAGE]).
func aufrufe() -> Array[Dictionary]:
	return _aufrufe.duplicate()
