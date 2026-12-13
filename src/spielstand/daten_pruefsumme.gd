## Datenprüfsumme eines Blocks (`LWSS`, `LWEX`) nach GDD Spielstand, Formel `daten_pruefsumme`
## und ADR-0002 §7.
##
## `daten_pruefsumme = pruefsumme(w)` mit `w = [laenge_lo, laenge_hi] ++ vierbyte_woerter(bytes)`:
## Bytelänge als zwei 32-Bit-Wörter (niederwertiges zuerst), dann je vier Byte ein Wort in
## Little Endian, das letzte mit Nullbytes aufgefüllt. Die Rechnung steckt in
## [method Pruefsumme.ueber_woerter] (kein zweiter Algorithmus); der Wert ist aber nicht die
## Prüfsumme des Simulationszustands, weil er auch `verwaltung`, `messung` und die Kopffelder
## deckt. Nur Ganzzahlen; Ergebnis unter 2^62.
class_name DatenPruefsumme
extends RefCounted

## Länge des Prüfsummenfelds im Kopf in Byte.
const FELD_BYTES: int = 8


## Prüfsumme über [param bytes], so wie sie sind. Für Blöcke ohne eingebettetes Prüfsummenfeld.
static func ueber_bytes(bytes: PackedByteArray) -> int:
	return Pruefsumme.ueber_woerter(woerter(bytes))


## Prüfsumme eines Platzes: die 8 Bytes des Prüfsummenfelds (Versatz
## [constant PlatzFormat.OFFSET_PRUEFSUMME]) zählen als Nullen, ein gefülltes Feld ändert
## den Wert also nicht. Ist der Block kürzer als der Kopf, rechnet sie über die Bytes unverändert.
static func fuer_platz(block: PackedByteArray) -> int:
	if block.size() < PlatzFormat.KOPF_BYTES:
		return ueber_bytes(block)
	var kopie: PackedByteArray = block.duplicate()
	for i: int in FELD_BYTES:
		kopie[PlatzFormat.OFFSET_PRUEFSUMME + i] = 0
	return ueber_bytes(kopie)


## Die Wortfolge `w`: Länge (niederwertig zuerst) und die Vierbyte-Wörter.
static func woerter(bytes: PackedByteArray) -> PackedInt64Array:
	var n: int = bytes.size()
	var w: PackedInt64Array = PackedInt64Array()
	w.append(n & 0xFFFFFFFF)
	w.append((n >> 32) & 0xFFFFFFFF)
	var i: int = 0
	while i < n:
		var wort: int = 0
		for k: int in 4:
			if i + k < n:
				wort |= bytes[i + k] << (8 * k)
		w.append(wort)
		i += 4
	return w
