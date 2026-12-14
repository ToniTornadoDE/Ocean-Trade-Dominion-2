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

var _besitz: Besitz = null
var _fehler: Fehlerzaehler = null


## Vergibt während `startzustand_anlegen` und `nach_laden_ableiten` die nächste `quelle` eines Stammobjekts von
## [param besitzer] im [param bereich] aus dem [Besitz] der neuen Welt (Story 056). Außerhalb dieser Hooks liefert
## sie [constant Kennungen.KEINE_QUELLE] und erhöht E um 1; ebenso bei ungültigem Besitzer oder Bereich und bei
## erschöpftem Bereich ([method Besitz.stammobjekt_vergeben]).
func stammobjekt_vergeben(besitzer: int, bereich: int) -> int:
	if _besitz == null:
		if _fehler != null:
			_fehler.erhoehen()
		return Kennungen.KEINE_QUELLE
	return _besitz.stammobjekt_vergeben(besitzer, bereich, _fehler)


## Bindet [method stammobjekt_vergeben] an [param besitz] und [param fehler] der neuen Welt. Nur der
## [GruendungAblauf] ruft das, nach dem Verwerfen der alten Welt und vor dem Startzustand.
func binden(besitz: Besitz, fehler: Fehlerzaehler) -> void:
	_besitz = besitz
	_fehler = fehler


## Löst die Bindung an den [Besitz] nach den Hooks. Der Fehlerzähler bleibt, damit ein späterer Aufruf E erhöht.
func loesen() -> void:
	_besitz = null
