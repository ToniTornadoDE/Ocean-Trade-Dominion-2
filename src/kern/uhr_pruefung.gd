## Plausibilitätsprüfung der Uhr (Story 020; GDD Edge Cases „Uhr“, Tuning Knob `uhr_plausibel_s`).
##
## Liegt die Uhr mehr als [code]uhr_plausibel_s[/code] nach der Spielzeit, darf der Kern nicht
## rechnen und fragt, ob das angezeigte Datum stimmt. „Ja“ ([method antworten] mit true) gilt, bis
## der Rückstand wieder innerhalb der Schwelle liegt; er wird dann nicht gedeckelt. „Nein“ ändert
## nichts: die Frage bleibt offen, und es wird nichts gespeichert, ein neuer Start fragt erneut.
## Reine Regeln ohne Ports; die Zustandswechsel macht [Kern].
class_name UhrPruefung
extends RefCounted

## Grund im [KernStatus], solange die Rückfrage offen ist.
const GRUND: StringName = &"uhr_unplausibel"

# Klasse-B-Wert uhr_plausibel_s; -1, solange er nicht gesetzt ist (dann gibt es keine Prüfung).
var _schwelle_s: int = -1
var _offen: bool = false
var _bestaetigt: bool = false


## Setzt [code]uhr_plausibel_s[/code] (Klasse B, Sekunden). Ein negativer Wert schaltet die Prüfung ab.
func schwelle_setzen(sekunden: int) -> void:
	_schwelle_s = sekunden


## Wertet den Rückstand (Uhr minus Spielzeit, mindestens 0) aus. Gibt true zurück, wenn der Kern
## rechnen darf: Rückstand höchstens gleich der Schwelle (genau die Schwelle ist plausibel) oder
## schon bestätigt. Sonst false, und die Rückfrage ist offen.
func auswerten(rueckstand_s: int) -> bool:
	if _schwelle_s < 0 or rueckstand_s <= _schwelle_s:
		_offen = false
		_bestaetigt = false
		return true
	if _bestaetigt:
		return true
	_offen = true
	return false


## true, solange die Rückfrage unbeantwortet oder mit „Nein“ beantwortet ist.
func rueckfrage_offen() -> bool:
	return _offen


## Antwort auf die Rückfrage: [param stimmt] true ist „Ja“, false „Nein“. Gibt false zurück und
## ändert nichts, wenn keine Rückfrage offen ist. „Nein“ lässt alles unverändert.
func antworten(stimmt: bool) -> bool:
	if not _offen:
		return false
	if stimmt:
		_bestaetigt = true
		_offen = false
	return true
