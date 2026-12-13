## Planungsgröße `schiffe_bedarf` und Vorschau `bedarf_vorschau` (Liniennetz Story 021,
## GDD Formulas `schiffe_bedarf`, TR-liniennetz-008, ADR-0005 §3 und §7).
##
## `schiffe_bedarf = max(1, (umlauf_s + takt_s − 1) / takt_s)`, aufgerundet über die
## Ganzzahlformel. Reine Planungsgröße für die Anzeige: kein Zustand, kein Schreiben, kein
## Fließkomma. Den Umlauf liefert der Port [UmlaufQuelle]; diese Klasse hält nur die Stufen
## und den Port und ändert nichts an ihnen. Fehler: [constant KEINE] oder ein leeres Feld.
class_name SchiffeBedarf
extends RefCounted

## Fehlerwert (gleich `KEINE` des Kerns).
const KEINE: int = -1

var _stufen: Taktstufen
var _quelle: UmlaufQuelle


## Baut die Rechnung über die Taktstufen und die Umlaufquelle von Schiffe und Reisen.
func _init(stufen: Taktstufen, quelle: UmlaufQuelle) -> void:
	_stufen = stufen
	_quelle = quelle


## Bedarf bei [param umlauf_s] und [param takt_s]; [constant KEINE] bei `takt_s <= 0` oder
## negativem Umlauf. Der Umlauf 0 ergibt 1.
static func bedarf(umlauf_s: int, takt_s: int) -> int:
	if takt_s <= 0 or umlauf_s < 0:
		return KEINE
	@warning_ignore("integer_division")
	return maxi(1, (umlauf_s + takt_s - 1) / takt_s)


## Bedarf je Stufe in der Reihenfolge von `takt_stufen_s`; leer bei negativem Umlauf.
func schiffe_bedarf_je_stufe(umlauf_s: int) -> Array[int]:
	var werte: Array[int] = []
	if umlauf_s < 0:
		return werte
	for i: int in _stufen.stufenzahl():
		werte.append(bedarf(umlauf_s, _stufen.takt_s(i).wert))
	return werte


## Vier Werte für eine noch nicht angelegte Hafenfolge [param haefen]; [param bezugsklasse]
## ist [constant UmlaufQuelle.OHNE_KLASSE], wenn keine Schiffe zugeteilt sind. Leer, wenn die
## Quelle einen Fehler meldet (zu wenige oder unbekannte Häfen). Ändert keinen Zustand.
func bedarf_vorschau(haefen: Array[int], bezugsklasse: int = UmlaufQuelle.OHNE_KLASSE) -> Array[int]:
	var umlauf: int = _quelle.umlauf_s(haefen.duplicate(), bezugsklasse)
	if umlauf == UmlaufQuelle.KEINE:
		var leer: Array[int] = []
		return leer
	return schiffe_bedarf_je_stufe(umlauf)
