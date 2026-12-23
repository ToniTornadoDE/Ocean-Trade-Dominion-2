## Titel eines Sheets mit der Engpass-Raute davor, wenn [member marke] gesetzt ist (UX `design/ux/brennpunkt.md`,
## Titelzeile: Raute nur bei der Art Engpass). Der Text beginnt dann rechts der Raute, auch in der zweiten Zeile.
class_name EoTitelLabel
extends Label

## Aussehen der Karten-Marke; `null` ohne Raute.
var marke: KarteWerte = null:
	set(wert):
		if marke == wert:
			return
		marke = wert
		_einruecken()

var _werte: EoFeldWerte = EoFeldWerte.laden()


func _einruecken() -> void:
	var stil := StyleBoxEmpty.new()
	stil.content_margin_left = _werte.marke + _werte.marke_abstand if marke != null and _werte != null else 0.0
	add_theme_stylebox_override(&"normal", stil)
	queue_redraw()


func _draw() -> void:
	if marke != null and _werte != null:
		EoUmriss.raute(self, Vector2(_werte.marke * 0.5, size.y * 0.5), _werte, marke)
