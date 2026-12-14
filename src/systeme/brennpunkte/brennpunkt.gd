## Wertobjekt eines Brennpunkts (Brennpunkte Story 006; GDD Regel 5): Art, Hafen (0 = keiner),
## Linie (`quelle`, 0 = keine), Schwere (1000 = an der Schwelle) und Gründe. Kein Zustand.
class_name Brennpunkt
extends RefCounted

## Die vier Arten. Die Reihenfolge ist die Gleichstandsordnung des GDD (Regel 7), Engpass zuerst.
enum Art { ENGPASS, FRACHTBERG, TAKT, LEER }

var art: Art = Art.ENGPASS
var hafen: int = 0
var linie: int = 0
var schwere: int = 0
var gruende: Array[StringName] = []


## Baut einen Brennpunkt aus seinen Werten.
static func neu(p_art: Art, p_hafen: int, p_linie: int, p_schwere: int,
		p_gruende: Array[StringName]) -> Brennpunkt:
	var b: Brennpunkt = Brennpunkt.new()
	b.art = p_art
	b.hafen = p_hafen
	b.linie = p_linie
	b.schwere = p_schwere
	b.gruende = p_gruende.duplicate()
	return b
