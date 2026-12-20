## Gemeinsames Aufrufprotokoll der Ziel-Doubles und der protokollierenden Wirtschaft von Investitionen und
## Netzstile (Story investitionen/004, GDD "Testvoraussetzungen", ADR-0008 §3). Jeder Aufruf steht mit Name und
## Argumenten in der Reihenfolge des Auftretens: Ziel-Prüfung, `kauf_pruefen`, `kauf_buchen`, Ziel-Wirkung.
## Kein geteilter Zustand: jeder Test baut sein eigenes Protokoll. Keine Uhr, kein Zufall.
extends RefCounted

## Ein Aufruf: Name der Api-Methode und ihre Argumente.
class Aufruf:
	extends RefCounted
	## Name der gerufenen Methode, zum Beispiel &"kauf_pruefen".
	var name: StringName = &""
	## Argumente in der Reihenfolge der Signatur.
	var argumente: Array = []

## Fachaufrufe, die Investitionen nach ADR-0005 §8 tätigen darf (Matrix `investitionen>wirtschaft`, `>schiffe`,
## `>liniennetz`, `>engpass`): nur diese Namen der Doubles. Aufrufe des Kerns an das `LT-Double` als besitzendes System
## (`linie_aufloesen*`) gehören nicht dazu.
const ERLAUBT_INVESTITIONEN: Array[StringName] = [
	&"kauf_pruefen", &"kauf_buchen",
	&"schiff_anlegen_pruefen", &"schiff_anlegen", &"startzuteilung_setzen",
	&"linie_anlegen_pruefen", &"linie_anlegen",
	&"kais_setzen_pruefen", &"kais_setzen_zuwachs", &"kais_setzen",
]

## Alle Aufrufe in der Reihenfolge des Auftretens.
var aufrufe: Array[Aufruf] = []


## Hängt einen Aufruf an.
func eintragen(name: StringName, argumente: Array = []) -> void:
	var a: Aufruf = Aufruf.new()
	a.name = name
	a.argumente = argumente.duplicate(true)
	aufrufe.append(a)


## Die Namen aller Aufrufe in Reihenfolge.
func namen() -> Array[StringName]:
	var liste: Array[StringName] = []
	for a: Aufruf in aufrufe:
		liste.append(a.name)
	return liste


## Die Namen aller Aufrufe, die nicht in [param erlaubt] stehen (Vorgabe: [constant ERLAUBT_INVESTITIONEN]); leer heißt
## alle Fachaufrufe liegen innerhalb der Matrix von ADR-0005 §8.
func unerlaubte(erlaubt: Array[StringName] = ERLAUBT_INVESTITIONEN) -> Array[StringName]:
	var liste: Array[StringName] = []
	for a: Aufruf in aufrufe:
		if not erlaubt.has(a.name):
			liste.append(a.name)
	return liste


## Zahl der Aufrufe mit diesem Namen.
func anzahl(name: StringName) -> int:
	var n: int = 0
	for a: Aufruf in aufrufe:
		if a.name == name:
			n += 1
	return n


## Argumente des [param index]-ten Aufrufs mit diesem Namen; leer, wenn es ihn nicht gibt.
func argumente_von(name: StringName, index: int = 0) -> Array:
	var n: int = 0
	for a: Aufruf in aufrufe:
		if a.name == name:
			if n == index:
				return a.argumente
			n += 1
	return []


## Leert das Protokoll.
func leeren() -> void:
	aufrufe.clear()
