# PROTOTYPE - NOT FOR PRODUCTION
# Klasse-A-Formeln aus design/gdd/simulationskern.md, in Spike 1 als bitgleich belegt.
extends RefCounted

const MASK32 := 0xFFFFFFFF
const MAXI := 9223372036854775807


static func mul32(a: int, b: int) -> int:
	return (a * (b & 0xFFFF) + (((a * (b >> 16)) & 0xFFFF) << 16)) & MASK32


static func rotl32(x: int, r: int) -> int:
	return ((x << r) | (x >> (32 - r))) & MASK32


static func mix(h: int, k: int) -> int:
	k = mul32(rotl32(mul32(k, 0xCC9E2D51), 15), 0x1B873593)
	h = rotl32(h ^ k, 13)
	return (mul32(h, 5) + 0xE6546B64) & MASK32


static func fmix32(h: int) -> int:
	h = h ^ (h >> 16)
	h = mul32(h, 0x85EBCA6B)
	h = h ^ (h >> 13)
	h = mul32(h, 0xC2B2AE35)
	return h ^ (h >> 16)


static func zufall_wert(welt_seed: int, quelle: int, art: int, index: int) -> int:
	return fmix32(mix(mix(mix(welt_seed, quelle), art), index) ^ 12)


static func zufall_bereich(wert: int, n: int) -> int:
	return (wert * n) >> 32


static func vz(x: int) -> int:
	return 1 if x > 0 else (-1 if x < 0 else 0)


static func rund_div(p: int, d: int) -> int:
	if d == 0:
		return 0
	@warning_ignore("integer_division")
	var t: int = p / d
	var rest: int = absi(p - t * d)
	return t + vz(p) * vz(d) * (1 if 2 * rest >= absi(d) else 0)


static func fest_mul(a: int, b: int, skala: int) -> int:
	if a == 0 or b == 0:
		return 0
	@warning_ignore("integer_division")
	if absi(a) > MAXI / absi(b):
		return MAXI * vz(a) * vz(b)
	return rund_div(a * b, skala)
