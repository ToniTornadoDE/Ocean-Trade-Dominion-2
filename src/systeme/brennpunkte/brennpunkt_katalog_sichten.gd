## Lesesichten, die der [BrennpunktKatalog] braucht (Brennpunkte Story 009; ADR-0005 §3 und §7, Lesewege).
## Alles gilt für den Spieler (Besitzer 1) und besteht aus Werten oder Kopien. Die Bindung an das
## `LesesichtRegister` folgt wie bei [BrennpunkteQuellen]; bis dahin liefern Tests ein Double.
@abstract
class_name BrennpunktKatalogSichten
extends RefCounted


## `takt_stufen_s` der Liniennetz-Regeldaten: Index 0 ist der längste Takt, der letzte der dichteste.
@abstract func takt_stufen_s() -> Array[int]

## Stufen-Index des Takts der Linie.
@abstract func stufe(linie: int) -> int

## Zahl der zugeteilten Schiffe der Linie (Schiffe und Reisen, `schiffe_zugeteilt`).
@abstract func schiffe_zugeteilt(linie: int) -> int

## `schiffe_bedarf` der Linie aus der Liniennetz-Lesesicht.
@abstract func schiffe_bedarf(linie: int) -> int

## Eigene Linien, die den Hafen anlaufen, aufsteigend nach `quelle`.
@abstract func linien_am_hafen(hafen: int) -> Array[int]

## `wartend_hl` der Linie am Hafen (Formulas `wartend_hl`).
@abstract func wartend_hl(hafen: int, linie: int) -> int

## Zahl der Schiffe der Linie in der Kai-Warteschlange des Hafens.
@abstract func kai_wartende(linie: int, hafen: int) -> int

## Schwere des Engpass-Grunds (`kai` oder `umstieg`) am Hafen; 0, wenn der Grund nicht vorliegt.
@abstract func grund_schwere(hafen: int, grund: StringName) -> int

## Geltende Wahl des Grundsatz-Fachs (`bei_stau`, `beim_laden`).
@abstract func grundsatz(fach: StringName) -> StringName
