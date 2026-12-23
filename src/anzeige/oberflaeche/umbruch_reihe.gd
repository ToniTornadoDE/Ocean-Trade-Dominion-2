## Reihe gleich breiter Knöpfe, die bei großer Schrift umbricht (EO Story 020; GDD Regel 25: Die Schrift schrumpft nie, lange
## Texte brechen um). Solange die Mindestbreiten nebeneinander passen, liegt sie wie ein [HBoxContainer] mit füllenden Kindern:
## gleiche Breiten, nur ein zu langes Kind bekommt mehr. Sonst stehen die Kinder in Zeilen aus gleich breiten Spalten.
class_name EoUmbruchReihe
extends Container

## Abstand zwischen Spalten und Zeilen in dp.
var luecke: float = 0.0:
	set(wert):
		if not is_equal_approx(luecke, wert):
			luecke = wert
			update_minimum_size()
			queue_sort()


## Zahl der Zeilen bei der jetzigen Breite.
func zeilen() -> int:
	return ceili(float(_kinder().size()) / float(_spalten()))


func _notification(was: int) -> void:
	if was == NOTIFICATION_SORT_CHILDREN:
		_anordnen()
	elif was == NOTIFICATION_RESIZED:
		update_minimum_size()


func _get_minimum_size() -> Vector2:
	var g: Vector2 = _groesstes()
	var n: int = zeilen() if not _kinder().is_empty() else 0
	return Vector2(g.x, n * g.y + maxf(n - 1, 0.0) * luecke)


func _kinder() -> Array[Control]:
	var aus: Array[Control] = []
	for k: Node in get_children():
		if k is Control and (k as Control).visible:
			aus.append(k as Control)
	return aus


func _groesstes() -> Vector2:
	var g := Vector2.ZERO
	for k: Control in _kinder():
		g = g.max(k.get_combined_minimum_size())
	return g


# Alle nebeneinander, wenn ihre Mindestbreiten passen; sonst so viele gleich breite Spalten, wie das breiteste Kind erlaubt.
func _spalten() -> int:
	var kinder: Array[Control] = _kinder()
	var n: int = maxi(kinder.size(), 1)
	var summe: float = (n - 1) * luecke
	for k: Control in kinder:
		summe += k.get_combined_minimum_size().x
	if size.x <= 0.0 or summe <= size.x:
		return n
	return clampi(floori((size.x + luecke) / (_groesstes().x + luecke)), 1, n)


func _anordnen() -> void:
	var kinder: Array[Control] = _kinder()
	if kinder.is_empty():
		return
	var spalten: int = _spalten()
	var h: float = _groesstes().y
	var breiten: PackedFloat64Array = _breiten(kinder) if spalten == kinder.size() else PackedFloat64Array()
	var x: float = 0.0
	for i: int in kinder.size():
		if i % spalten == 0:
			x = 0.0
		var b: float = breiten[i] if not breiten.is_empty() else (size.x - (spalten - 1) * luecke) / float(spalten)
		@warning_ignore("integer_division")
		fit_child_in_rect(kinder[i], Rect2(x, (i / spalten) * (h + luecke), b, h))
		x += b + luecke


# Breiten einer einzigen Zeile: gleich, außer wo ein Kind mehr braucht; das geht den übrigen zu gleichen Teilen ab.
func _breiten(kinder: Array[Control]) -> PackedFloat64Array:
	var aus := PackedFloat64Array()
	aus.resize(kinder.size())
	var frei: float = size.x - (kinder.size() - 1) * luecke
	var offen: Array[int] = []
	offen.assign(range(kinder.size()))
	var geaendert: bool = true
	while geaendert and not offen.is_empty():
		geaendert = false
		var anteil: float = frei / float(offen.size())
		for i: int in offen.duplicate():
			var m: float = kinder[i].get_combined_minimum_size().x
			if m > anteil:
				aus[i] = m
				frei -= m
				offen.erase(i)
				geaendert = true
				break
	for i: int in offen:
		aus[i] = frei / float(offen.size())
	return aus
