## Test-Doubles der Karte (Story karte/001): Fake-Snapshot mit Lesesichten und Fake-Port mit Zähler.
class_name KarteFakes
extends RefCounted


## Snapshot mit der Methode `sicht(schluessel)` aus ADR-0007 Key Interfaces (der echte Snapshot hat sie noch nicht).
class FakeSnapshot extends Snapshot:
	var sichten: Dictionary = {}

	func sicht(schluessel: StringName) -> Lesesicht:
		return sichten.get(schluessel) as Lesesicht


## [LesesichtPort], der je Aufruf von `snapshot()` die nächste Kennung aus [member ids] liefert (die letzte bleibt).
class FakePort extends LesesichtPort:
	var ids: Array[int] = [1]
	var aufrufe: int = 0
	var sichten: Dictionary = {}
	## `false`: liefert den Basis-[Snapshot] ohne `sicht`.
	var mit_sicht: bool = true

	func snapshot() -> Snapshot:
		var s: Snapshot = FakeSnapshot.new() if mit_sicht else Snapshot.new()
		s.snapshot_id = ids[mini(aufrufe, ids.size() - 1)]
		if mit_sicht:
			(s as FakeSnapshot).sichten = sichten
		aufrufe += 1
		return s

	func kern_status() -> KernStatus:
		return KernStatus.new()

	func log_lesen(_ab_index: int, _max_n: int) -> Array[LogEintrag]:
		return []

	func zusammenfassungen_lesen(_ab_folge: int, _max_n: int) -> PackedInt64Array:
		return PackedInt64Array()

	func zusammenfassungen_ende() -> int:
		return 0

	func zusammenfassungen_verworfen() -> int:
		return 0


static func werte() -> KarteWerte:
	return KarteWerte.aus_text(FileAccess.get_file_as_string("res://assets/data/darstellung/karte.json"))


static func identitaet(hex: String) -> IdentitaetLesesicht:
	var sicht: IdentitaetLesesicht = IdentitaetLesesicht.new()
	sicht.hausfarbe_hex = hex
	return sicht


## Karte, deren Zeichenelemente ein Test setzt (Story karte/002): ersetzt nur `_elemente_lesen`.
class KarteMitElementen extends Karte:
	var elemente: Array[Zeichenliste.Element] = []

	func _elemente_lesen(_b: KarteBild) -> Array[Zeichenliste.Element]:
		return elemente
