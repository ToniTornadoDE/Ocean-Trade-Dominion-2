## Zufall des Kerns als reine Funktion (GDD Regel 9, Formeln `zufall_wert` und
## `zufall_bereich`, Story 003).
##
## MurmurHash3 x86 32 über Welt-Seed, Quelle, Ereignisart und Index. Nur
## Ganzzahlen, kein Zustand, kein freier Zufall. Jede 32-Bit-Multiplikation läuft
## über `mul32` in 64-Bit-`int`; das größte Zwischenprodukt liegt unter
## 2^48 + 2^32, ein Überlauf ist ausgeschlossen. Den strengen Index und den
## letzten Index je (Quelle, Ereignisart) prüft Story 004, nicht diese Klasse.
class_name Zufall
extends RefCounted

## Mischkonstante c1 von MurmurHash3.
const C1: int = 0xCC9E2D51
## Mischkonstante c2 von MurmurHash3.
const C2: int = 0x1B873593
## Maske für 32-Bit-Wörter.
const MASKE_32: int = 0xFFFFFFFF
## Größtes n von `zufall_bereich`, 2^31.
const N_MAX: int = 2147483648
## Länge der gehashten Daten in Byte (drei 32-Bit-Wörter), geht in die Endmischung ein.
const LAENGE_BYTES: int = 12


## Zufallswert 0 bis 2^32−1 aus den vier Eingaben.
## `welt_seed`, `quelle`, `ereignisart` und `index` werden auf 32 Bit maskiert;
## ein Index über 2^32−1 wird so maskiert (GDD Edge Cases). Das Zählen des
## Verstoßes ist Sache des Aufrufers (Story 004).
static func zufall_wert(welt_seed: int, quelle: int, ereignisart: int, index: int) -> int:
	var h: int = welt_seed & MASKE_32
	h = mix(h, quelle & MASKE_32)
	h = mix(h, ereignisart & MASKE_32)
	h = mix(h, index & MASKE_32)
	return fmix32(h ^ LAENGE_BYTES)


## Bildet `wert` (0 bis 2^32−1) auf 0 bis n−1 ab: `(wert · n) >> 32`.
## n liegt zwischen 1 und 2^31. Ein n außerhalb davon (auch 0) ist unzulässig:
## Ergebnis 0 und `fehler` steigt um 1. Das größte Produkt ist 2^63 − 2^31.
static func zufall_bereich(wert: int, n: int, fehler: Fehlerzaehler) -> int:
	if n < 1 or n > N_MAX:
		fehler.erhoehen()
		return 0
	return ((wert & MASKE_32) * n) >> 32


## Multipliziert zwei 32-Bit-Wörter modulo 2^32, ohne Überlauf von `int`.
## Beide Eingaben liegen zwischen 0 und 2^32−1.
static func mul32(a: int, b: int) -> int:
	return (a * (b & 0xFFFF) + (((a * (b >> 16)) & 0xFFFF) << 16)) & MASKE_32


## Dreht ein 32-Bit-Wort um `r` Bit (1 bis 31) nach links.
static func rotl32(x: int, r: int) -> int:
	return ((x << r) | (x >> (32 - r))) & MASKE_32


## Ein Mischschritt von MurmurHash3: nimmt das Datenwort `k` in den Zustand `h` auf.
static func mix(h: int, k: int) -> int:
	var k2: int = mul32(rotl32(mul32(k, C1), 15), C2)
	var h2: int = rotl32(h ^ k2, 13)
	return (mul32(h2, 5) + 0xE6546B64) & MASKE_32


## Endmischung von MurmurHash3 (Lawinenwirkung auf alle Bit).
static func fmix32(h: int) -> int:
	var x: int = h ^ (h >> 16)
	x = mul32(x, 0x85EBCA6B)
	x = x ^ (x >> 13)
	x = mul32(x, 0xC2B2AE35)
	return x ^ (x >> 16)
