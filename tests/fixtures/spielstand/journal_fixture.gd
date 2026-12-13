## Fixture des Journals (Spielstand-Story 013): Stub-Kommandos mit Namen als Kommandoart
## (Befund K1) und ein Stub-Zustand, dessen Prüfsumme das Kürzen des Logs nicht ändern darf.
class_name JournalFixture
extends RefCounted

## Kommandoarten der Stubs, nie Nummern.
const ARTEN: Array[StringName] = [&"takt_setzen", &"linie_kaufen", &"schiff_umsetzen"]


## Stub-Kommando Nummer [param i] des Logs; `wert` trägt i + 1.
static func kommando(i: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ARTEN[i % ARTEN.size()]
	k.besitzer = 1
	k.zeitstempel = 10 * i
	k.eingriff_id = i + 1
	k.nutzdaten = {"wert": i + 1}
	return k


## Das Log aus [param n] Stub-Kommandos (Log-Index 0 bis n - 1).
static func log_bauen(n: int) -> Array:
	var aus: Array = []
	for i: int in n:
		aus.append(kommando(i))
	return aus


## Stub-Zustand nach den ersten [param n] Kommandos: Summe der `wert` und Anzahl.
static func zustand(n: int) -> Dictionary:
	return zustand_weiter({"summe": 0, "anzahl": 0}, log_bauen(n))


## Wendet [param kommandos] auf eine Kopie von [param start] an.
static func zustand_weiter(start: Dictionary, kommandos: Array) -> Dictionary:
	var z: Dictionary = start.duplicate()
	for k: Kommando in kommandos:
		z["summe"] = (z["summe"] as int) + (k.nutzdaten["wert"] as int)
		z["anzahl"] = (z["anzahl"] as int) + 1
	return z


## Prüfsumme des Stub-Zustands.
static func pruefsumme(z: Dictionary) -> int:
	return Pruefsumme.ueber_woerter(PackedInt64Array([z["summe"] as int, z["anzahl"] as int]))
