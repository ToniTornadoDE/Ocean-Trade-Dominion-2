## Zufallsquelle der Fracht, die ihr Fork als eigene, gleich geseedete Kopie führt (Story 026 AC-B1).
##
## Ein `Callable` auf ein RefCounted hält sein Ziel nicht am Leben und zeigt nach einem Fork auf die
## Quelle des Hauptverlaufs. [Fracht] hält deshalb diese Quelle als Objekt und lässt sie in
## [method Fracht.kopieren] über [method kopieren] duplizieren. Der Kern leitet eine Klasse ab, die
## an seinen Zufallszustand gebunden ist; Tests binden den ZW-Stub.
class_name FrachtZufallsQuelle
extends RefCounted


## Wert für (`quelle`, `art`, `index`), gezählt wie die Quelle des Verlaufs es verlangt. Die Basis
## liefert 0 und meldet damit nichts; Ableitungen überschreiben sie.
func wert(_quelle: int, _art: int, _index: int) -> int:
	return 0


## Reine Variante ohne Indexzähler für Werte mit festem Index (Phasen); Standard ist [method wert].
func wert_rein(quelle: int, art: int, index: int) -> int:
	return wert(quelle, art, index)


## Eigene, gleich geseedete Kopie mit demselben Stand der Indexfolge. Ableitungen müssen sie
## überschreiben und dürfen keine veränderliche Referenz der Quelle teilen.
func kopieren() -> FrachtZufallsQuelle:
	return FrachtZufallsQuelle.new()
