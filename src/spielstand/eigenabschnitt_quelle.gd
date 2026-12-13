## Schnittstelle für die drei Abschnitte, die nie über den Kern gehen (ADR-0002 §15).
##
## Der Spielstand definiert sie (Abhängigkeitsumkehr); Einstieg (`einstieg`),
## Zeitraffer/Rückkehr/Logbuch (`logbuch`) und Test-Messung (`messung`) implementieren sie.
## Der Spielstand zieht die Werte am Ereignisrand (Ziehen statt Schieben).
@abstract
class_name EigenabschnittQuelle
extends RefCounted


## Liefert `&"einstieg"`, `&"logbuch"` oder `&"messung"`.
@abstract func schluessel() -> StringName


## Aktuelle Version des Abschnitts im Build.
@abstract func version() -> int


## Aktueller Wert als Wertbaum (§7); der Spielstand ruft das am Ereignisrand beim Bauen eines Platzes.
@abstract func wert_lesen() -> Variant


## Ein Migrationsschritt von_version auf von_version+1 an einer Kopie, ohne eigenen Zustand
## zu ändern; null bei Scheitern.
@abstract func migrieren(von_version: int, wert: Variant) -> Variant


## Wert, wenn der Abschnitt im Platz fehlt (Einstieg: false/false; Logbuch: keine Zeile; Messung: leer).
@abstract func leer() -> Variant


## Wert für den ersten Platz einer neuen Welt. Ändert keinen Zustand der Quelle (§15).
@abstract func neue_welt_wert() -> Variant


## Übernimmt den geprüften Wert und ersetzt den Speicher der Quelle; nur nach gelungenem Laden,
## vor dem Signal `geladen`, und nach der Gründung vor dem Signal `welt_angelegt` (§15, §16).
@abstract func laden(wert: Variant) -> void
