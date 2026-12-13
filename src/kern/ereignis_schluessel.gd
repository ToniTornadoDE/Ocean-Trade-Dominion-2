## Ordnungsschlüssel eines Ereignisses (GDD Regel 5, Formel `reihenfolge_schluessel`).
##
## Der Schlüssel besteht aus zwei Ganzzahlen: `hoch = zeit · 2^8 + phase` und
## `tief = quelle · 2^32 + nummer`. Ein einzelner gepackter Wert bräuchte 104 Bit
## und passt nicht in eine Ganzzahl. Die Ordnung ist lexikografisch: erst `hoch`,
## dann `tief`. Kommandos haben Phase 255, Quelle 0 und als Nummer ihren Log-Index.
class_name EreignisSchluessel
extends RefCounted

## Größte Zeit, die geplant werden darf, 2^33−1.
const ZEIT_MAX: int = Spielzeit.MAX_S
## Größte Phase; 255 ist für Kommandos reserviert.
const PHASE_MAX: int = 255
## Phase der Kommandos.
const PHASE_KOMMANDO: int = 255
## Größte Quelle; die Quell-ID (Besitzer · 2^23 + Laufnummer) bleibt unter 2^31.
const QUELLE_MAX: int = 2147483647
## Größte Nummer, 2^32−1.
const NUMMER_MAX: int = 4294967295

## `zeit · 2^8 + phase`.
var hoch: int = 0
## `quelle · 2^32 + nummer`.
var tief: int = 0


## Bildet den Schlüssel. Liegt ein Wert außerhalb seines Bereichs, ist das Ergebnis `null`.
static func bilden(zeit: int, phase: int, quelle: int, nummer: int) -> EreignisSchluessel:
	if not ist_gueltig(zeit, phase, quelle, nummer):
		return null
	var s: EreignisSchluessel = EreignisSchluessel.new()
	s.hoch = (zeit << 8) + phase
	s.tief = (quelle << 32) + nummer
	return s


## Schlüssel eines Kommandos: Phase 255, Quelle 0, Nummer = Log-Index.
static func fuer_kommando(zeit: int, log_index: int) -> EreignisSchluessel:
	return bilden(zeit, PHASE_KOMMANDO, 0, log_index)


## Wahr, wenn alle vier Werte in ihrem Bereich liegen.
static func ist_gueltig(zeit: int, phase: int, quelle: int, nummer: int) -> bool:
	return (
		zeit >= 0 and zeit <= ZEIT_MAX
		and phase >= 0 and phase <= PHASE_MAX
		and quelle >= 0 and quelle <= QUELLE_MAX
		and nummer >= 0 and nummer <= NUMMER_MAX
	)


## Lexikografischer Vergleich: −1 wenn `a` vor `b` liegt, 0 bei Gleichheit, sonst 1.
static func vergleichen(a: EreignisSchluessel, b: EreignisSchluessel) -> int:
	if a.hoch != b.hoch:
		return -1 if a.hoch < b.hoch else 1
	if a.tief != b.tief:
		return -1 if a.tief < b.tief else 1
	return 0
