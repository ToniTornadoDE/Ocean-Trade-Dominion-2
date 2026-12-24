## Angaben für die Gründung einer neuen Welt, vom Host gefüllt (ADR-0001 Entscheidung 7).
class_name Gruendung
extends RefCounted

## Name der Reederei.
var name: String = ""
## Hausfarbe als Name.
var hausfarbe: StringName = &""
## Heimathafen als Hafen-Nummer.
var heimathafen: int = 0
## Welt-Seed, 0 bis 2^32 - 1.
var welt_seed: int = 0
## Vorlauf in Sekunden (ADR-0001 Entscheidung 7, Nachtrag 2026-12-24): Um so viel liegt die Gründungssekunde vor der
## Bestätigung; der Kern rechnet diese Zeit vor Live. Ist er nicht möglich (Uhr ungültig, Wert negativ, Gründungssekunde
## unter 0), schreibt der Kern vor den Hooks 0 hinein, damit alle Systeme den wirksamen Wert lesen.
var vorlauf_s: int = 0

## Art des Fehlaufrufs, den [method stammobjekt_vergeben] an den [FehlerPort] meldet (Schlüssel: der Besitzer).
const FEHLER_STAMMOBJEKT: StringName = &"gruendung_stammobjekt_nicht_vergeben"

var _besitz: Besitz = null
var _fehler: FehlerPort = null


## Vergibt während `startzustand_anlegen` und `nach_laden_ableiten` die nächste `quelle` eines Stammobjekts von
## [param besitzer] im [param bereich] aus dem [Besitz] der neuen Welt (Story 056). Außerhalb dieser Hooks liefert
## sie [constant Kennungen.KEINE_QUELLE] und meldet [constant FEHLER_STAMMOBJEKT] mit dem Besitzer als Schlüssel an
## den [FehlerPort] (E steigt um 1, der erste Fehlertyp wird festgehalten); ebenso bei ungültigem Besitzer oder
## Bereich und bei erschöpftem Bereich ([method Besitz.stammobjekt_vergeben]).
func stammobjekt_vergeben(besitzer: int, bereich: int) -> int:
	if _besitz == null:
		_fehler_melden(besitzer)
		return Kennungen.KEINE_QUELLE
	var quelle: int = _besitz.stammobjekt_vormerken(besitzer, bereich)
	if quelle == Kennungen.KEINE_QUELLE:
		_fehler_melden(besitzer)
		return Kennungen.KEINE_QUELLE
	return _besitz.stammobjekt_vergeben(besitzer, bereich, Fehlerzaehler.new())


## Bindet [method stammobjekt_vergeben] an [param besitz] und den [param fehler]-Port der neuen Welt. Nur der
## [GruendungAblauf] ruft das, nach dem Verwerfen der alten Welt und vor dem Startzustand.
func binden(besitz: Besitz, fehler: FehlerPort) -> void:
	_besitz = besitz
	_fehler = fehler


## Löst die Bindung an den [Besitz] nach den Hooks. Der Port bleibt, damit ein späterer Aufruf E erhöht.
func loesen() -> void:
	_besitz = null


func _fehler_melden(besitzer: int) -> void:
	if _fehler != null:
		_fehler.melden(FEHLER_STAMMOBJEKT, besitzer)
