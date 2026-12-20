## Leseprotokoll der KI-Tests (Story ki/002, TR-ki-008): zeichnet jeden Lesesicht-Zugriff der KI mit Sicht, Methode und
## Besitzer-Parameter auf. [method lesen] reicht den Wert unverändert durch, sodass ein Aufrufer den Zugriff einwickeln kann.
extends RefCounted

## Ein Zugriff.
class Zugriff:
	extends RefCounted
	var sicht: StringName = &""
	var methode: StringName = &""
	## Besitzer-Parameter des Zugriffs; 0 bei einem Zugriff ohne Besitzer.
	var besitzer: int = 0
	var argumente: Array = []

var zugriffe: Array[Zugriff] = []


## Zeichnet den Zugriff auf und gibt [param wert] zurück.
func lesen(sicht: StringName, methode: StringName, besitzer: int, wert: Variant = null, argumente: Array = []) -> Variant:
	var z: Zugriff = Zugriff.new()
	z.sicht = sicht
	z.methode = methode
	z.besitzer = besitzer
	z.argumente = argumente.duplicate(true)
	zugriffe.append(z)
	return wert


## Zahl der Zugriffe auf [param sicht] und [param methode]; [param besitzer] -1 zählt alle Besitzer.
func anzahl(sicht: StringName, methode: StringName, besitzer: int = -1) -> int:
	var n: int = 0
	for z: Zugriff in zugriffe:
		if z.sicht == sicht and z.methode == methode and (besitzer < 0 or z.besitzer == besitzer):
			n += 1
	return n


## Die Sichten, die gelesen wurden, ohne Doppelte, aufsteigend nach Namen.
func sichten() -> Array[StringName]:
	var liste: Array[StringName] = []
	for z: Zugriff in zugriffe:
		if not liste.has(z.sicht):
			liste.append(z.sicht)
	# StringName-Sortierung ist nicht nach Text geordnet: nach dem Text sortieren.
	liste.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return liste
