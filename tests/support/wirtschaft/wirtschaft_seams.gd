## Test-Seams von Wirtschaft (Story 007, ADR-0008). Sie wirken nur im Testbau (Feature-Tag
## `testbau`); im Produktionsbau lehnt jeder Aufruf ab und ändert nichts. Die Klasse liegt unter
## `tests/` und wird von `src/` nie geladen. Keine Fachlogik: sie schreibt Felder des Kontos
## und reicht Aufrufe durch.
class_name WirtschaftSeams
extends RefCounted

var _testbau: bool


## [param testbau] ist der Wert des Feature-Tags; Tests dürfen ihn vorgeben.
func _init(testbau: bool = OS.has_feature("testbau")) -> void:
	_testbau = testbau


## Wahr, wenn die Seams wirken.
func verfuegbar() -> bool:
	return _testbau


## Setzt `kasse` direkt.
func kasse_setzen(konto: Konto, wert: int) -> bool:
	if not _testbau or konto == null:
		return false
	konto.kasse = wert
	return true


## Setzt `schuld` direkt.
func schuld_setzen(konto: Konto, wert: int) -> bool:
	if not _testbau or konto == null:
		return false
	konto.schuld = wert
	return true


## Setzt Betrag und TEU der Summe seit Spielbeginn für [param art] direkt.
func summe_setzen(konto: Konto, art: int, betrag: int, teu: int) -> bool:
	if not _testbau or konto == null or not HauptbuchZeile.art_gueltig(art):
		return false
	konto.summe.betraege[art] = betrag
	konto.summe.teu = teu
	return true


## Ersetzt die Kaufmarken durch eine Kopie von [param marken].
func kaufmarken_setzen(konto: Konto, marken: Array[Kaufmarke]) -> bool:
	if not _testbau or konto == null:
		return false
	var neu: Array[Kaufmarke] = []
	for m: Kaufmarke in marken:
		neu.append(m.kopie())
	konto.kaufmarken = neu
	return true


## Ruft [param kauf_buchen] (Callable der Wirtschaft) ohne vorherige Prüfung und liefert dessen
## Ergebnis. Im Produktionsbau ruft es nicht und liefert `null`.
func kauf_buchen_ohne_pruefung(kauf_buchen: Callable, argumente: Array = []) -> Variant:
	if not _testbau:
		return null
	return kauf_buchen.callv(argumente)


## Stellt die Bestätigung des Journals ein: [constant FakeSpeicher.Modus.VERSPAETET] verzögert,
## [constant FakeSpeicher.Modus.SCHEITERN] lässt scheitern, NORMAL stellt zurück.
func journal_modus_setzen(speicher: FakeSpeicher, modus: FakeSpeicher.Modus) -> bool:
	if not _testbau or speicher == null:
		return false
	speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, modus)
	return true


## Liest E, den Fehlerzähler des Kerns.
func fehler_lesen(kern: Kern) -> int:
	return kern.fehler_wert()


## Liest P, die Zustandsprüfsumme über die zählenden Abschnitte; -1, wenn die Kodierung scheitert.
func pruefsumme_lesen(kern: Kern) -> int:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(kern.abschnitte_schreiben())
	return e.wert if e.ok else -1
