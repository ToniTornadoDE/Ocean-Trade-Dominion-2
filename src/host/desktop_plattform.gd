## Neutrale Plattform für Editor und Nicht-Web-Builds (ADR-0009 §2).
##
## Safe Area 0, keine Tastatur, kein iOS, keine App, keine reduzierte Bewegung, Schriftfaktor 1000, Systemschrift
## nicht lesbar, keine Ansage über den Host, Hochformat. Die Lage ist eine feste Instanz. Geräte-Speicher liefert
## nichts und speichert nichts; Texteingabe und Ansage wirken nicht und senden keine Signale.
class_name DesktopPlattform
extends PlattformPort

var _lage: PlattformLage = PlattformLage.new()


## Die feste Lage; immer dieselbe Instanz.
func lage() -> PlattformLage:
	return _lage


## Liefert immer `""`.
func geraet_lesen(_schluessel: String) -> String:
	return ""


## Speichert nichts und liefert `false`.
func geraet_schreiben(_schluessel: String, _wert: String) -> bool:
	return false


## Ohne Wirkung, sendet kein Signal.
func texteingabe_oeffnen(_art: StringName, _vorgabe: String, _rechteck: Rect2) -> void:
	pass


## Ohne Wirkung, sendet kein Signal.
func texteingabe_setzen(_text: String) -> void:
	pass


## Ohne Wirkung, sendet kein Signal.
func texteingabe_schliessen() -> void:
	pass


## Ohne Wirkung (`ansage_ueber_host` ist falsch).
func live_ansage(_text: String) -> void:
	pass
