## Ergebnis der Lesung je Besitzer (Brennpunkte Story 006, 008): [member eintraege] sind die Brennpunkte, aus
## `lesen` in Erkennungsreihenfolge, aus `liste_lesen` geordnet und auf `brennpunkt_max` begrenzt.
class_name BrennpunktListe
extends RefCounted

var eintraege: Array[Brennpunkt] = []

## Zahl aller erkannten Brennpunkte, auch der nicht gemeldeten. Die Oberfläche rechnet „und N weitere“
## als `gesamt` minus `eintraege.size()`. 0, solange die Liste nicht über `liste_lesen` entstand.
var gesamt: int = 0
