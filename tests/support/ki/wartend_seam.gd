## Seam `wartend_setzen(linie, richtung, teu)` (KI Story 010, GDD AC-17, Open Question 3): setzt die eigenen wartenden TEU
## einer Linie und Richtung in der Fracht-Lesesicht des Tests, ohne einen Wegplan zu bauen. Die TEU stehen am ersten Hafen
## der Linie; das Lagebild summiert sie über die Häfen. Nur für Unit-Tests (kein Kern, kein Dateizugriff).
extends RefCounted

const Doubles := preload("res://tests/support/ki/ki_lese_doubles.gd")

## Die Fracht-Lesesicht, die der Seam beschreibt; sie gehört ins Register des Tests.
var sicht: Doubles.FrachtSicht = Doubles.FrachtSicht.new()


## Setzt die wartenden TEU von [param linie] in [param richtung] (0 hin, 1 zurück) am Hafen [param hafen].
func wartend_setzen(linie: int, richtung: int, teu: int, hafen: int) -> void:
	sicht.linie_teu["%d:%d:%d" % [linie, richtung, hafen]] = teu
