## Testblock und Versuchsprotokoll für den Abbruchtest am iPhone (ADR-0002,
## Klausel "WebKit-Rollback-Test"; Spielstand-Story 001). Nur für den Spike unter
## `tests/web/`: Der Block ahmt den Kopf des Platzes `LWSS` nach (Kennung, Feld der
## Datenprüfsumme), bis Spielstand-Story 008 die echte Formel liefert. Wird nicht
## ins Spiel übernommen.
extends RefCounted

## Kennung am Anfang des Blocks (4 Byte, wie beim Platz `LWSS`).
const KENNUNG: PackedByteArray = [0x4C, 0x57, 0x53, 0x53]
## Kopf: Kennung (4 Byte) plus Feld der Datenprüfsumme (int64, Little Endian).
const KOPF_BYTES: int = 12
## Lage des Prüfsummenfelds im Kopf.
const PRUEFSUMME_OFFSET: int = 4

# Konstanten der Formel `pruefsumme` des Simulationskerns (GDD simulationskern).
const P_1: int = 2147483647
const P_2: int = 2147483629
const B_1: int = 1000003
const B_2: int = 1000033


## Datenprüfsumme (GDD spielstand, Formel `daten_pruefsumme`) über `bytes`: das
## Längenwort (niederwertiges 32-Bit-Wort zuerst), dann je vier Byte Little Endian
## ein Wort, das letzte mit Nullen aufgefüllt. Ergebnis liegt unter 2^62.
static func daten_pruefsumme(bytes: PackedByteArray) -> int:
	var laenge: int = bytes.size()
	var h1: int = 1
	var h2: int = 1
	var woerter: Array[int] = [laenge & 0xFFFFFFFF, laenge >> 32]
	var aufgefuellt: PackedByteArray = bytes.duplicate()
	while aufgefuellt.size() % 4 != 0:
		aufgefuellt.append(0)
	for i: int in range(0, aufgefuellt.size(), 4):
		woerter.append(aufgefuellt.decode_u32(i))
	for w: int in woerter:
		h1 = (h1 * B_1 + w) % P_1
		h2 = (h2 * B_2 + w) % P_2
	return h1 * 2147483648 + h2


## Baut einen Block aus Kopf und `nutzlast_bytes` Nutzlast. Die Nutzlast ist aus
## `muster` abgeleitet und damit wiederholbar; zwei Muster ergeben zwei
## unterscheidbare Blöcke. Das Prüfsummenfeld ist gesetzt.
static func baue_block(nutzlast_bytes: int, muster: int) -> PackedByteArray:
	var block: PackedByteArray = PackedByteArray()
	block.resize(KOPF_BYTES + nutzlast_bytes)
	for i: int in KENNUNG.size():
		block[i] = KENNUNG[i]
	for i: int in nutzlast_bytes:
		block[KOPF_BYTES + i] = (i * 31 + muster * 17 + (i >> 8)) & 0xFF
	block.encode_s64(PRUEFSUMME_OFFSET, daten_pruefsumme(block))
	return block


## Prüfsumme, die im Kopf des Blocks steht, oder -1, wenn der Block zu kurz ist.
static func gespeicherte_pruefsumme(block: PackedByteArray) -> int:
	if block.size() < KOPF_BYTES:
		return -1
	return block.decode_s64(PRUEFSUMME_OFFSET)


## Wahr, wenn Kennung und Länge stimmen und die Datenprüfsumme (Feld als Nullen
## gerechnet) dem gespeicherten Wert gleicht.
static func ist_gueltig(block: PackedByteArray) -> bool:
	if block.size() < KOPF_BYTES:
		return false
	if block.slice(0, KENNUNG.size()) != KENNUNG:
		return false
	var gerechnet: PackedByteArray = block.duplicate()
	gerechnet.encode_s64(PRUEFSUMME_OFFSET, 0)
	return daten_pruefsumme(gerechnet) == gespeicherte_pruefsumme(block)


## Eine Zeile des Versuchsprotokolls. `versuch` ist die ID dieses Laufs (der Server
## schreibt je ID eine Datei), `zaehler` der in IndexedDB bestätigte Lauf-Zähler.
## Fehlt der Zähler später, aber die Datei ist da, ging der Zähler verloren; fehlt
## die Datei, ging der Eintrag verloren.
static func protokollzeile(versuch: String, art: String, zaehler: int, platz_a: PackedByteArray, user_agent: String) -> Dictionary:
	return {
		"versuch": versuch,
		"art": art,
		"zaehler": zaehler,
		"platz_a_gueltig": ist_gueltig(platz_a),
		"platz_a_bytes": platz_a.size(),
		"platz_a_pruefsumme": gespeicherte_pruefsumme(platz_a),
		"user_agent": user_agent,
	}
