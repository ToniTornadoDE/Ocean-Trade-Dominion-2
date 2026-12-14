## Lesequelle von Brennpunkte und Maßnahmen (Brennpunkte Story 006; ADR-0005 §7, Lesewege).
## Fasst die Lesesichten von Engpass, Liniennetz, Schiffe, Fracht und Weltdaten in genau den Werten,
## die die Befunde brauchen. Alle Rückgaben sind Werte oder Kopien. Die Bindung an das
## `LesesichtRegister` (ADR-0005 §3) folgt, sobald es gefüllt ist; bis dahin liefern Tests ein Double.
@abstract
class_name BrennpunkteQuellen
extends RefCounted


## Engpassliste des Besitzers in Listenreihenfolge: je Eintrag `hafen`, `grund` (StringName), `schwere_pm`.
@abstract func engpaesse(besitzer: int) -> Array[Dictionary]

## Quellen der Linien des Besitzers, aufsteigend. Eine aufgelöste Linie fehlt.
@abstract func linien_von(besitzer: int) -> Array[int]

## Hafenfolge der Linie; leer für eine unbekannte Linie.
@abstract func haefen_der_linie(linie: int) -> Array[int]

## Lage der Linie (`hinkt`, `unterbesetzt`, `wird_gemessen`, `im_takt`, ...).
@abstract func lage(linie: int) -> StringName

## Teile der Schwere „Linie aus dem Takt“ (beide Richtungen, je drei Teile); leer, wenn keine bekannt.
@abstract func takt_teile(linie: int) -> Array[int]

## `kapazitaet` der Bezugsklasse der Linie (TEU).
@abstract func bezugskapazitaet(linie: int) -> int

## Alle Häfen als mögliche Ziele wartender Ladung.
@abstract func ziele() -> Array[int]

## Wartende TEU am Hafen mit dem Ziel.
@abstract func wartend(hafen: int, ziel: int) -> int

## Quelle der ersten Linie des Wegplans für (Besitzer, Hafen, Ziel); 0 bei „kein Weg“.
@abstract func erste_linie(besitzer: int, hafen: int, ziel: int) -> int

## `ladung_teu` je Schiff der Linie in Fahrt (ohne Überführung, ohne `ausscheidend`).
@abstract func fahrt_ladung(linie: int) -> Array[int]

## `kapazitaet` je Schiff der Linie in Fahrt, in derselben Reihenfolge wie [method fahrt_ladung].
@abstract func fahrt_kapazitaet(linie: int) -> Array[int]

## Zahl der Schiffe der Linie, die am Hafen in der Kai-Warteschlange stehen (Engpass Regel 15,
## Warteschlange je Hafen mit der Linie des Schiffs); 0 ohne wartendes Schiff.
@abstract func kai_wartende(linie: int, hafen: int) -> int
