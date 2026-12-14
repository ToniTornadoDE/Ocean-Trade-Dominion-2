## Kommando an den Kern (ADR-0005 Abschnitt 4, Kern Regel 11).
##
## Reiner Wertträger. Phase 255 und Quelle 0 setzt der Kern bei der Annahme; sie
## stehen nicht im Typ. Die Kommandoart ist ein Name (Befund K1): Journal und
## Kommando-Log speichern den Namen als Text, nie eine Nummer. Die Nummer
## (65 536 + Nummer) gibt es nur im Ereignisstrom, der nie gespeichert wird.
class_name Kommando
extends RefCounted

## Zeitstempel des Kommandos in ganzen Sekunden Spielzeit; der Kern setzt ihn bei der Annahme.
var zeitstempel: int = 0
## Besitzer des Kommandos (1 = Spieler, größere Werte = KI-Reedereien nach ADR-0005).
var besitzer: int = 0
## Kommandoart als Name, zum Beispiel &"linie_kaufen". Nie eine Nummer.
var art: StringName = &""
## Nutzdaten der Art als Wertbaum (nur Werte, keine Objekte), damit Journal und Log sie speichern können.
var nutzdaten: Dictionary = {}
## Eingriffs-ID: 0 für KI-Kommandos und nicht angenommene Kandidaten; die ID eines Spielereingriffs vergibt der Kern.
var eingriff_id: int = 0
## true bei einem Platzhalter (siehe [method platzhalter_neu]). Nie gespeichert, nie ausgeführt.
var platzhalter: bool = false
## Quelle im Schlüssel der Warteschlange: 0 für jedes Kommando, [constant EreignisLauf.QUELLE_JOURNAL] für ein
## Journal-Kommando, das unter geänderten Regeldaten eingespielt wurde (Story 054, AC-B16). Das Log führt die Quelle
## nur, wenn sie nicht 0 ist, damit ein Replay aus dem Log die Reihenfolge der Sekunde wiederholt.
var quelle: int = 0
## true bei einem Journal-Kommando, das zum Zeitpunkt seines Laufs ungültig war (Story 054, AC-B14): Es bleibt mit
## seinem Log-Index im Log, damit die Indizes der übrigen Einträge stehen, und wirkt nie.
var verworfen: bool = false


## Ein Platzhalter hält im Log den Index eines gekürzten Eintrags (unter `log_beginn`) frei, damit Position und
## Log-Index übereinstimmen (ADR-0001 Entscheidung 2, Nachtrag 2026-12-14). Er steht nie im Platz, nie im
## Wertbaum des Logs und nie in einem Wiedergabe-Lauf; jeder Leser des Logs überspringt ihn.
static func platzhalter_neu() -> Kommando:
	var kommando: Kommando = Kommando.new()
	kommando.platzhalter = true
	return kommando
