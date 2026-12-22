## Neutrale Plattform für Editor und Nicht-Web-Builds (ADR-0009 §2).
##
## Safe Area 0, keine Tastatur, kein iOS, keine App, keine reduzierte Bewegung, Schriftfaktor 1000, Systemschrift
## nicht lesbar, keine Ansage über den Host, Hochformat. Die Lage bleibt dieselbe Instanz, bis [method groesse_melden]
## das Querformat umschaltet (web-plattform/009). Geräte-Speicher liefert
## nichts und speichert nichts; Texteingabe und Ansage wirken nicht und senden keine Signale.
class_name DesktopPlattform
extends PlattformPort

var _lage: PlattformLage = PlattformLage.new()


## Die Lage; dieselbe Instanz, solange sich `querformat` nicht ändert.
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


## Übernimmt die sichtbare Größe des Bildes [param groesse] (Godot-Einheiten, aus `get_visible_rect().size`) als
## `querformat` in die Lage (ADR-0009 §12; web-plattform/009). Sendet [signal lage_geaendert] genau dann, wenn sich
## `querformat` ändert. Der Host ruft das beim Start und bei jedem `size_changed` des Viewports.
func groesse_melden(groesse: Vector2) -> void:
	var quer: bool = PlattformLage.ist_querformat(groesse)
	if quer == _lage.querformat:
		return
	_lage = _lage.mit({&"querformat": quer})
	lage_geaendert.emit(_lage)


## Liefert immer `false`: Ohne Browser gibt es keine Tippflächen (ADR-0009 §13).
func tippflaeche_setzen(_kennung: int, _art: StringName, _rechteck: Rect2, _name: String, _inhalt: PackedByteArray) -> bool:
	return false


## Ohne Wirkung.
func tippflaeche_bewegen(_kennung: int, _rechteck: Rect2) -> void:
	pass


## Ohne Wirkung.
func tippflaeche_entfernen(_kennung: int) -> void:
	pass
