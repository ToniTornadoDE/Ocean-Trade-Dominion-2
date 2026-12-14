## Zähler `wartezeit_kai_s` eines Besitzers (Schiffe und Reisen Story 009, GDD Regel 20, Formel
## `wartezeit_kai_s`, TR-schiffe-005).
##
## Drei ganze Zahlen: `summe` (`wz_summe`), `n` (`wz_n`, eigene Schiffe in Wartet auf Kai) und `t`
## (`wz_t`, Sekunde der letzten Änderung). Der Zähler liegt im Abschnitt `schiffe` und geht in die
## Prüfsumme ein. Die einzige Fortschreibung ist [method wechsel]; [method wert] liest nur.
## Kein Fließkomma, kein Klemmen von `summe`.
class_name WartezeitZaehler
extends RefCounted

## Aufgelaufene Schiffssekunden bis `t`.
var summe: int = 0
## Eigene Schiffe im Zustand Wartet auf Kai.
var n: int = 0
## Sekunde der letzten Änderung von `n`.
var t: int = 0


## Baut einen Zähler mit den drei Werten.
static func neu(p_summe: int, p_n: int, p_t: int) -> WartezeitZaehler:
	var z: WartezeitZaehler = WartezeitZaehler.new()
	z.summe = p_summe
	z.n = p_n
	z.t = p_t
	return z


## Liest `summe + n * (zeit - t)`; ändert nichts. Liegt [param zeit] vor `t`, ist der Wert `summe`,
## damit die Folge der Werte nie sinkt.
func wert(zeit: int) -> int:
	return summe + n * maxi(zeit - t, 0)


## Fortschreibung beim Ein- (+1) oder Austritt (-1) eines Schiffs zur Sekunde [param zeit]:
## zuerst `summe += n * (zeit - t)` und `t = zeit`, danach `n += richtung`. Liefert false und ändert
## nichts, wenn [param richtung] nicht +1 oder -1 ist, [param zeit] vor `t` liegt oder `n` unter 0
## fiele.
func wechsel(zeit: int, richtung: int) -> bool:
	if (richtung != 1 and richtung != -1) or zeit < t or n + richtung < 0:
		return false
	summe += n * (zeit - t)
	t = zeit
	n += richtung
	return true


## Eintritt eines Schiffs von [param besitzer] in Wartet auf Kai zur Sekunde [param zeit]; legt den
## Zähler bei Bedarf an (Anlegen mit `t` = [param zeit]). false bei Fehlaufruf, ohne Wirkung.
static func eintritt(abschnitt: SchiffeAbschnitt, besitzer: int, zeit: int) -> bool:
	return _zaehler_fuer(abschnitt, besitzer, zeit).wechsel(zeit, 1)


## Austritt eines Schiffs von [param besitzer] aus Wartet auf Kai zur Sekunde [param zeit].
## false bei Fehlaufruf (kein Zähler, `n` 0, Zeit zu früh), ohne Wirkung.
static func austritt(abschnitt: SchiffeAbschnitt, besitzer: int, zeit: int) -> bool:
	var z: WartezeitZaehler = abschnitt.zaehler(besitzer)
	return z != null and z.wechsel(zeit, -1)


## `wartezeit_kai_s(besitzer, zeit)`; 0 ohne Zähler. Liest nur.
static func wartezeit_kai_s(abschnitt: SchiffeAbschnitt, besitzer: int, zeit: int) -> int:
	var z: WartezeitZaehler = abschnitt.zaehler(besitzer)
	return 0 if z == null else z.wert(zeit)


static func _zaehler_fuer(abschnitt: SchiffeAbschnitt, besitzer: int, zeit: int) -> WartezeitZaehler:
	var z: WartezeitZaehler = abschnitt.zaehler(besitzer)
	if z == null:
		z = WartezeitZaehler.neu(0, 0, zeit)
		abschnitt.zaehler_setzen(besitzer, z)
	return z
