## Ordnungen des Grundsatzes Am Kai (Engpass Story 013; GDD Regeln 7 und 8): wählt aus der
## Warteschlange das Schiff, das als nächstes einen Kai bekommt. Die Warteschlange speichert keine
## Reihenfolge; jede Wahl rechnet mit den Werten im Moment der Zuweisung neu. Der Schlüssel ist ein
## Tupel aus ganzen Zahlen und endet immer mit `quelle`, damit das Ergebnis weder vom Zufall noch von
## der Einfügefolge abhängt.
##
## - `zuerst_da`: `anfrage_t`, dann `quelle`.
## - `dichter_takt`: `takt_h` der Linie des Schiffs, dann `anfrage_t`, dann `quelle`.
## - `wenig_arbeit`: Lösch-Menge am Hafen, dann `anfrage_t`, dann `quelle` (die Lademenge zählt nicht).
##
## Ein unbekannter Takt (kleiner als 0) sortiert hinter jeden bekannten.
class_name EngpassOrdnung
extends RefCounted

## Schlüsselwert für einen unbekannten Takt: hinter jedem bekannten.
const TAKT_UNBEKANNT: int = 9223372036854775807


## Woher die Ordnungen `takt_h` und Lösch-Menge lesen (Lesesichten Liniennetz und Schiffe, ADR-0005 §3).
## Im Spiel ist es [Engpass.RegisterOrdnung] (Story 038). Dieser Standard kennt keine Werte (alles 0); dann entscheiden `anfrage_t` und `quelle`.
class Quelle extends RefCounted:
	## `takt_h` der Linie des Schiffs; ein Wert unter 0 heißt unbekannt.
	func takt_h_von(_schiff: int) -> int:
		return 0


	## Lösch-Menge des Schiffs in TEU an [param hafen]: Summe der Posten mit Ausstiegshafen dort.
	func loesch_menge_von(_schiff: int, _hafen: int) -> int:
		return 0


## Der Schlüssel von [param anfrage] unter [param wahl] als Tupel ganzer Zahlen. Eine unbekannte
## Wahl ordnet wie `zuerst_da`. [param quelle] darf null sein.
static func schluessel(wahl: StringName, anfrage: EngpassZustand.EngpassAnfrage, hafen: int,
		quelle: Quelle) -> Array[int]:
	var q: Quelle = quelle if quelle != null else Quelle.new()
	match wahl:
		&"dichter_takt":
			var takt: int = q.takt_h_von(anfrage.schiff)
			return [TAKT_UNBEKANNT if takt < 0 else takt, anfrage.anfrage_t, anfrage.quelle]
		&"wenig_arbeit":
			return [q.loesch_menge_von(anfrage.schiff, hafen), anfrage.anfrage_t, anfrage.quelle]
		_:
			return [anfrage.anfrage_t, anfrage.quelle]


## Das Schiff mit dem kleinsten Schlüssel; null bei leerer Warteschlange. Gleiche Schlüssel kommen
## nicht vor, weil `quelle` letzter Schlüssel ist und je Schiff eindeutig.
static func waehlen(wahl: StringName, warteschlange: Array[EngpassZustand.EngpassAnfrage], hafen: int,
		quelle: Quelle) -> EngpassZustand.EngpassAnfrage:
	var beste: EngpassZustand.EngpassAnfrage = null
	var bester: Array[int] = []
	for a: EngpassZustand.EngpassAnfrage in warteschlange:
		var s: Array[int] = schluessel(wahl, a, hafen, quelle)
		if beste == null or _kleiner(s, bester):
			beste = a
			bester = s
	return beste


## Alterssicherung (Story 014; GDD Regel 8): die Schiffe mit Wartezeit `jetzt − anfrage_t` von
## mindestens [param stau_dauer_s] (die Schwelle gehört dazu), früheste `anfrage_t` zuerst, dann
## kleinere `quelle`. Liest nur; die Menge wird nie gespeichert.
static func ueber_alter(warteschlange: Array[EngpassZustand.EngpassAnfrage], jetzt: int,
		stau_dauer_s: int) -> Array[EngpassZustand.EngpassAnfrage]:
	var alte: Array[EngpassZustand.EngpassAnfrage] = []
	for a: EngpassZustand.EngpassAnfrage in warteschlange:
		if jetzt - a.anfrage_t >= stau_dauer_s:
			alte.append(a)
	alte.sort_custom(func(a: EngpassZustand.EngpassAnfrage, b: EngpassZustand.EngpassAnfrage) -> bool:
		return a.anfrage_t < b.anfrage_t if a.anfrage_t != b.anfrage_t else a.quelle < b.quelle)
	return alte


static func _kleiner(a: Array[int], b: Array[int]) -> bool:
	for i: int in mini(a.size(), b.size()):
		if a[i] != b[i]:
			return a[i] < b[i]
	return false
