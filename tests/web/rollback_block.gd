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


# --- Fall A (Spielstand-Story 002): ausdrücklicher Abbruch ------------------

## Sollzahl der Versuche je Lauf (ADR-0002, Testskizze Fall A).
const VERSUCHE_STANDARD: int = 50
## Obergrenze für `versuche=` im Startparameter.
const VERSUCHE_MAX: int = 500
## Sollzahl der unterbrochenen Versuche in Fall B (ADR-0002, Testskizze Fall B).
const FALL_B_VERSUCHE_STANDARD: int = 20
## Standarddauer in ms, die die Schreibtransaktion in Fall B offen bleibt (Zeit zum Wegwischen).
const HALTEN_STANDARD_MS: int = 10000
## Obergrenze für `halten=` in ms.
const HALTEN_MAX_MS: int = 120000
## Rückgabe von `waechter_als_ganzzahl` für einen fehlenden Wächter.
const WAECHTER_FEHLT: int = -1


## Liest die Startparameter aus `location.search`. `fall` ist "a", "b" oder "" (kein
## bekannter Fall). `versuche` fällt bei fehlender, ungültiger oder nicht positiver
## Angabe auf `VERSUCHE_STANDARD` (Fall A) bzw. `FALL_B_VERSUCHE_STANDARD` (Fall B),
## größere Werte auf `VERSUCHE_MAX`. Nur Fall B: `ersatz=neuladen` (Chromium-Ersatz
## für das Wegwischen), `neu=1` (neuen Lauf beginnen), `tab=zwei` (Messung im zweiten
## Tab), `halten=<ms>` (Dauer der offenen Schreibtransaktion, höchstens `HALTEN_MAX_MS`).
static func fall_parameter(suche: String) -> Dictionary:
	var ergebnis: Dictionary = {"fall": "", "versuche": VERSUCHE_STANDARD, "ersatz": false, "neu": false, "tab": "", "halten": HALTEN_STANDARD_MS}
	var versuche: int = 0
	for teil: String in suche.trim_prefix("?").split("&", false):
		if teil == "fall=a":
			ergebnis["fall"] = "a"
		elif teil == "fall=b":
			ergebnis["fall"] = "b"
		elif teil == "ersatz=neuladen":
			ergebnis["ersatz"] = true
		elif teil == "neu=1":
			ergebnis["neu"] = true
		elif teil == "tab=zwei":
			ergebnis["tab"] = "zwei"
		elif teil.begins_with("versuche=") and teil.trim_prefix("versuche=").is_valid_int():
			versuche = maxi(teil.trim_prefix("versuche=").to_int(), 0)
		elif teil.begins_with("halten=") and teil.trim_prefix("halten=").is_valid_int():
			var ms: int = teil.trim_prefix("halten=").to_int()
			if ms >= 1:
				ergebnis["halten"] = mini(ms, HALTEN_MAX_MS)
	if versuche >= 1:
		ergebnis["versuche"] = mini(versuche, VERSUCHE_MAX)
	elif ergebnis["fall"] == "b":
		ergebnis["versuche"] = FALL_B_VERSUCHE_STANDARD
	return ergebnis


## Wächter aus der Brücke als Ganzzahl: JS-Zahlen kommen als float an (`1.0`).
## `null` (Eintrag fehlt) ergibt `WAECHTER_FEHLT`.
static func waechter_als_ganzzahl(wert: Variant) -> int:
	if wert == null:
		return WAECHTER_FEHLT
	return int(wert)


## Bewertet einen Versuch von Fall A: `abgebrochen` sagt, ob `onabort` kam;
## `alt` ist der abgelegte Block, `gelesen` Platz A nach dem Abbruch. Bestanden
## heißt: Abbruch bestätigt, Block bytegleich, Wächter unverändert. Alles andere
## ist ein Befund mit Text.
static func bewerte_fall_a(alt: PackedByteArray, gelesen: PackedByteArray, waechter_vorher: Variant, waechter_nachher: Variant, abgebrochen: bool) -> Dictionary:
	var gleich: bool = not gelesen.is_empty() and gelesen == alt
	var vorher: int = waechter_als_ganzzahl(waechter_vorher)
	var unveraendert: bool = vorher != WAECHTER_FEHLT and vorher == waechter_als_ganzzahl(waechter_nachher)
	var befunde: PackedStringArray = []
	if not abgebrochen:
		befunde.append("Abbruch nicht bestätigt (kein onabort)")
	if not gleich:
		befunde.append("Block nicht bytegleich (%d statt %d Byte)" % [gelesen.size(), alt.size()])
	if not unveraendert:
		befunde.append("Wächter verändert oder fehlt (%d, vorher %d)" % [waechter_als_ganzzahl(waechter_nachher), vorher])
	return {
		"bestanden": befunde.is_empty(),
		"abgebrochen": abgebrochen,
		"alt_bytegleich": gleich,
		"waechter_unveraendert": unveraendert,
		"platz_a_bytes": gelesen.size(),
		"befund": "; ".join(befunde),
	}


## ID eines Versuchs von Fall A; der Server legt je ID eine Datei an.
static func versuchskennung_fall_a(lauf: String, nr: int) -> String:
	return "falla-%s-%02d" % [lauf, nr]


## Protokollzeile eines Versuchs von Fall A. `zaehler` ist der in IndexedDB
## bestätigte Lauf-Zähler, `ergebnis` die Rückgabe von `bewerte_fall_a`.
static func protokollzeile_fall_a(lauf: String, nr: int, zaehler: int, ergebnis: Dictionary, user_agent: String) -> Dictionary:
	return {
		"versuch": versuchskennung_fall_a(lauf, nr),
		"art": "fall_a",
		"lauf": lauf,
		"nr": nr,
		"zaehler": zaehler,
		"bestanden": ergebnis.get("bestanden", false),
		"abgebrochen": ergebnis.get("abgebrochen", false),
		"alt_bytegleich": ergebnis.get("alt_bytegleich", false),
		"waechter_unveraendert": ergebnis.get("waechter_unveraendert", false),
		"platz_a_bytes": ergebnis.get("platz_a_bytes", 0),
		"befund": ergebnis.get("befund", ""),
		"user_agent": user_agent,
	}


## Wertet die Protokollzeilen eines Laufs aus (nur `art == "fall_a"` und `lauf`).
## Urteil: BEFUND bei mindestens einem nicht bestandenen Versuch, sonst
## UNVOLLSTAENDIG, wenn Nummern 1..`soll` fehlen, sonst BESTANDEN. Doppelte
## Nummern zählen einmal.
static func werte_fall_a_aus(zeilen: Array, lauf: String, soll: int) -> Dictionary:
	var je_nr: Dictionary = {}
	for z: Variant in zeilen:
		if z is Dictionary and z.get("art", "") == "fall_a" and z.get("lauf", "") == lauf:
			je_nr[int(z.get("nr", 0))] = bool(z.get("bestanden", false))
	var bestanden: int = 0
	var fehlend: Array[int] = []
	for nr: int in range(1, soll + 1):
		if not je_nr.has(nr):
			fehlend.append(nr)
		elif je_nr[nr]:
			bestanden += 1
	var befunde: int = je_nr.size() - bestanden
	var urteil: String = "BESTANDEN"
	if befunde > 0:
		urteil = "BEFUND"
	elif not fehlend.is_empty():
		urteil = "UNVOLLSTAENDIG"
	return {"urteil": urteil, "soll": soll, "bestanden": bestanden, "befunde": befunde, "fehlend": fehlend}


# --- Fall B (Spielstand-Story 003): hartes Wegwischen -------------------------

## Bewertet Platz A nach dem Neustart in Fall B. `alt` und `neu` sind die beiden
## erlaubten Blöcke, `gelesen` Platz A, `waechter` der gelesene Wächter (alt: 1, neu: 2).
## `zustand` ist der Zustand der Marke aus IndexedDB: "offen" (Schreiben unterbrochen oder
## Seite beendet, bevor es bestätigt wurde) oder "fertig" (die Seite hat das Schreiben
## bestätigt, es wurde also nicht unterbrochen). Bestanden heißt: Block bytegleich alt mit
## Wächter 1 oder bytegleich neu mit Wächter 2. Alles andere (auch ein Block mit gültiger
## Datenprüfsumme, der weder alt noch neu ist) ist ein Befund. `zaehlt` ist nur bei
## "offen" wahr: ein durchgelaufenes Schreiben ist kein Abbruchversuch.
static func bewerte_fall_b(alt: PackedByteArray, neu: PackedByteArray, gelesen: PackedByteArray, waechter: Variant, zustand: String) -> Dictionary:
	var w: int = waechter_als_ganzzahl(waechter)
	var ergebnis: String = "mischung"
	var erwartet: int = WAECHTER_FEHLT
	if gelesen.is_empty():
		ergebnis = "leer"
	elif gelesen == alt:
		ergebnis = "alt"
		erwartet = 1
	elif gelesen == neu:
		ergebnis = "neu"
		erwartet = 2
	var befunde: PackedStringArray = []
	if ergebnis == "mischung":
		befunde.append("Mischung: Platz A weder alter noch neuer Block (%d Byte, Datenprüfsumme %s)" % [gelesen.size(), "gültig" if ist_gueltig(gelesen) else "ungültig"])
	elif ergebnis == "leer":
		befunde.append("Platz A leer")
	elif w != erwartet:
		befunde.append("Wächter %d passt nicht zum %s Block (erwartet %d)" % [w, "alten" if ergebnis == "alt" else "neuen", erwartet])
	return {
		"bestanden": befunde.is_empty(),
		"ergebnis": ergebnis,
		"zaehlt": zustand == "offen",
		"zustand": zustand,
		"waechter": w,
		"platz_a_gueltig": ist_gueltig(gelesen),
		"platz_a_bytes": gelesen.size(),
		"befund": "; ".join(befunde),
	}


## ID einer Protokolldatei von Fall B; `art` ist "start" oder "ergebnis".
static func versuchskennung_fall_b(lauf: String, nr: int, art: String) -> String:
	return "fallb-%s-%02d-%s" % [lauf, nr, art]


## Startzeile eines Versuchs von Fall B; wird bestätigt, bevor das Schreiben beginnt.
## `start_ms` ist der Startzeitpunkt (Date.now()), `ersatz` kennzeichnet den Chromium-Ersatz.
static func protokollzeile_fall_b_start(lauf: String, nr: int, zaehler: int, start_ms: int, ersatz: bool, user_agent: String) -> Dictionary:
	return {
		"versuch": versuchskennung_fall_b(lauf, nr, "start"),
		"art": "fall_b_start",
		"lauf": lauf,
		"nr": nr,
		"zaehler": zaehler,
		"start_ms": start_ms,
		"ersatz": ersatz,
		"user_agent": user_agent,
	}


## Ergebniszeile eines Versuchs von Fall B nach dem Neustart; `ergebnis` ist die
## Rückgabe von `bewerte_fall_b`.
static func protokollzeile_fall_b(lauf: String, nr: int, zaehler: int, start_ms: int, ergebnis: Dictionary, user_agent: String, ersatz: bool) -> Dictionary:
	return {
		"versuch": versuchskennung_fall_b(lauf, nr, "ergebnis"),
		"art": "fall_b",
		"lauf": lauf,
		"nr": nr,
		"zaehler": zaehler,
		"start_ms": start_ms,
		"ersatz": ersatz,
		"bestanden": ergebnis.get("bestanden", false),
		"zaehlt": ergebnis.get("zaehlt", false),
		"ergebnis": ergebnis.get("ergebnis", ""),
		"zustand": ergebnis.get("zustand", ""),
		"waechter": ergebnis.get("waechter", WAECHTER_FEHLT),
		"platz_a_gueltig": ergebnis.get("platz_a_gueltig", false),
		"platz_a_bytes": ergebnis.get("platz_a_bytes", 0),
		"befund": ergebnis.get("befund", ""),
		"user_agent": user_agent,
	}


## Zeile der Messung im zweiten Tab: `dauer_ms` ist die Zeit bis das Beanspruchen
## (Transaktion über `klein` und `plaetze`) fertig war; `abgeschlossen` falsch heißt,
## es war nach der Wartegrenze noch nicht fertig. `kennung` macht die Datei eindeutig.
static func protokollzeile_tab_zwei(kennung: int, dauer_ms: int, abgeschlossen: bool, user_agent: String) -> Dictionary:
	return {
		"versuch": "fallb-tab2-%d" % kennung,
		"art": "fall_b_tab2",
		"dauer_ms": dauer_ms,
		"abgeschlossen": abgeschlossen,
		"user_agent": user_agent,
	}


## Wertet die Ergebniszeilen eines Laufs von Fall B aus (nur `art == "fall_b"`, `lauf`
## und `ersatz`). Urteil: BEFUND bei mindestens einem nicht bestandenen Versuch (auch
## wenn er nicht zählt), sonst UNVOLLSTAENDIG, wenn weniger als `soll` bestandene und
## zählende (unterbrochene) Versuche vorliegen, sonst BESTANDEN. Doppelte Nummern
## zählen einmal.
static func werte_fall_b_aus(zeilen: Array, lauf: String, soll: int, ersatz: bool) -> Dictionary:
	var je_nr: Dictionary = {}
	for z: Variant in zeilen:
		if z is Dictionary and z.get("art", "") == "fall_b" and z.get("lauf", "") == lauf and bool(z.get("ersatz", false)) == ersatz:
			je_nr[int(z.get("nr", 0))] = z
	var gezaehlt: int = 0
	var befunde: int = 0
	var nicht_unterbrochen: int = 0
	for z: Dictionary in je_nr.values():
		if not bool(z.get("bestanden", false)):
			befunde += 1
		elif bool(z.get("zaehlt", false)):
			gezaehlt += 1
		else:
			nicht_unterbrochen += 1
	var urteil: String = "BESTANDEN"
	if befunde > 0:
		urteil = "BEFUND"
	elif gezaehlt < soll:
		urteil = "UNVOLLSTAENDIG"
	return {"urteil": urteil, "soll": soll, "gezaehlt": gezaehlt, "befunde": befunde, "nicht_unterbrochen": nicht_unterbrochen}


## Gesamturteil beider Fälle aus den Urteilen von `werte_fall_a_aus` und
## `werte_fall_b_aus`: "Befund" bei einem Befund, "bestanden" nur wenn beide BESTANDEN
## sind, sonst "offen". Das ist eine Ableitung für den Beleg; den Rollback-Entscheid
## (ADR-Klausel) trifft der Nutzer.
static func gesamturteil(urteil_a: String, urteil_b: String) -> String:
	if urteil_a == "BEFUND" or urteil_b == "BEFUND":
		return "Befund"
	if urteil_a == "BESTANDEN" and urteil_b == "BESTANDEN":
		return "bestanden"
	return "offen"
