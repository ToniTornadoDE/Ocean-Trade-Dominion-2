## Festkomma-Arithmetik des Kerns (GDD Regel 7 und Formel rund_div, Story 002).
##
## Nur Ganzzahlen, kein Fließkomma. Halbe runden von null weg. Überlauf sättigt
## auf ±GRENZE, Division durch null ergibt 0; beides erhöht den übergebenen
## Fehlerzähler um 1. Der Zähler wird injiziert, damit Forks eigenständig zählen.
## Alle Eingaben liegen im Bereich ±GRENZE (die Ganzzahl −2^63 ist ausgeschlossen).
## `skala` kommt vom aufrufenden System aus den Regeldaten.
class_name Festkomma
extends RefCounted

## Größte Ganzzahl des Kerns, 2^63−1; Sättigungswert bei Überlauf.
const GRENZE: int = Fehlerzaehler.GRENZE


## Dividiert p durch d und rundet Halbe von null weg: rund_div(−7, 2) = −4.
## Bei d = 0 ist das Ergebnis 0 und `fehler` steigt um 1.
static func rund_div(p: int, d: int, fehler: Fehlerzaehler) -> int:
	if d == 0:
		fehler.erhoehen()
		return 0
	var q: int = p / d
	# Rest über Multiplikation, nie über den Rest-Operator bei negativen Werten.
	var rest_betrag: int = absi(p - q * d)
	var d_betrag: int = absi(d)
	# 2 · |rest| ≥ |d|, umgeformt, damit nichts überläuft.
	if rest_betrag >= d_betrag - rest_betrag:
		q += _vorzeichen(p) * _vorzeichen(d)
	return q


## Dividiert a durch d und rundet immer ab (zur kleineren Ganzzahl): ab_div(7, 2) = 3,
## ab_div(-7, 2) = -4. Nur dort einsetzen, wo das GDD es ausdrücklich verlangt
## (z. B. `kais_noetig`); sonst gilt `rund_div`. Bei d = 0 ist das Ergebnis 0 und
## `fehler` steigt um 1.
static func ab_div(a: int, d: int, fehler: Fehlerzaehler) -> int:
	if d == 0:
		fehler.erhoehen()
		return 0
	var q: int = a / d
	var rest: int = a - q * d
	# GDScript teilt zur Null hin; bei Rest und Divisor mit verschiedenem Vorzeichen eins abziehen.
	if rest != 0 and (rest < 0) != (d < 0):
		q -= 1
	return q


## Multipliziert zwei Festkommawerte (Rohzahlen) und teilt durch `skala`.
## Ist a oder b gleich 0, ist das Ergebnis 0 ohne Zähler. Übersteigt das
## Betragsprodukt GRENZE, ist das Ergebnis ±GRENZE (Vorzeichen von a · b) und
## `fehler` steigt um 1.
static func fest_mul(a: int, b: int, skala: int, fehler: Fehlerzaehler) -> int:
	if a == 0 or b == 0:
		return 0
	if absi(a) > GRENZE / absi(b):
		fehler.erhoehen()
		return _vorzeichen(a) * _vorzeichen(b) * GRENZE
	return rund_div(a * b, skala, fehler)


## Multipliziert a mit `skala` und teilt durch b.
## Bei b = 0 oder skala = 0 ist das Ergebnis 0 und `fehler` steigt um 1.
## Übersteigt |a · skala| GRENZE, ist das Ergebnis ±GRENZE (Vorzeichen von a / b)
## und `fehler` steigt um 1.
static func fest_div(a: int, b: int, skala: int, fehler: Fehlerzaehler) -> int:
	if b == 0 or skala == 0:
		fehler.erhoehen()
		return 0
	if a == 0:
		return 0
	if absi(a) > GRENZE / absi(skala):
		fehler.erhoehen()
		return _vorzeichen(a) * _vorzeichen(b) * GRENZE
	return rund_div(a * skala, b, fehler)


static func _vorzeichen(x: int) -> int:
	return 1 if x > 0 else (-1 if x < 0 else 0)
