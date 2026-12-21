## Spielstand-Abschnitt `logbuch` als [EigenabschnittQuelle] (Zeitraffer-Story 007; GDD
## `zeitraffer-rueckkehr-logbuch.md` Regeln 18 und 18a, F7, Edge Case „Spielstand ohne Schlüssel `logbuch`“;
## ADR-0002 §15, §16 Schritt 4; ADR-0005 §7).
##
## Der Abschnitt ist der einzige eigene Zustand des Systems. Er ist Darstellung, kein Simulationszustand: Er geht nie
## über den Kern, zählt nicht zur Prüfsumme des Simulationszustands, wohl aber zur Datenprüfsumme des Platzes. Werte
## setzt die Quelle sofort im eigenen Speicher; gesichert werden sie mit dem nächsten Platz (der Spielstand zieht
## [method wert_lesen]). Headless und im Golden-Run meldet der Host keine Quelle an.
##
## Wert (Wertbaum, ein einziger Byte-Block, Little Endian):
## [codeblock]
## Byte  0..7   gesehen_bis_s  (s64)
## Byte  8..15  neu_ab_s       (s64)
## Byte 16..23  kasse_gesehen  (s64)
## Byte 24..31  kasse_neu_ab   (s64)
## Byte 32      Kennzeichen    (Bits, siehe KZ_*)
## Byte 33..    Zeilen, je ZEILE_BYTES, älteste zuerst
## [/codeblock]
## „Fehlt“ steht als Bit im Kennzeichen, nie als 0: Kassenstände dürfen 0 oder negativ sein, und `t0` (Spielzeit des
## geladenen Stands, Regel 18a) kennt die Quelle nicht. Wer die Zeiten liest, setzt bei [method zeiten_fehlen] `t0` ein.
##
## Zeile (16 B, F7 `zeile_bytes`): Byte 0..4 Weltzeit (u40, Sekunden), Byte 5 Art (u8), Byte 6..7 Bezug A (u16),
## Byte 8..15 Bezug B (s64). Vorläufige Belegung je Art (Story 010 legt die Arten fest): Abrechnung A = Besitzer,
## B = Saldo; Ereignis A = Phase, B = W · 2^32 + k; KI A = Besitzer, B = KI-Art · 2^48 + Region bzw. Hub · 2^24 + Ziel.
##
## Haltung F7 (`logbuch_zeilen_max`, `logbuch_alter_s`) und das Setzen von „verworfen“ sind Story 009, das
## Fortschreiben der Besuchsgrenze Story 008; diese Klasse speichert und kodiert nur.
class_name LogbuchQuelle
extends EigenabschnittQuelle

## Unmittelbar vor jeder Abgabe des Werts ([method wert_lesen], der Spielstand zieht ihn beim Platzschreiben). Wer
## verbunden ist, darf im Handler die Werte der Quelle setzen; sie gehen in diesen Wert ein (Story 008: Sichern rückt
## die Besuchsgrenze vor, Regel 18a).
signal vor_abgabe()

## Unmittelbar nach [method laden], wenn der Speicher den geladenen Wert hält (Story 010: die Übernahme der
## Zusammenfassungen setzt ihre gemerkte Folgenummer neu, damit nach dem Laden keine Zeile doppelt entsteht).
signal geladen()

## Schlüssel des Abschnitts im Platz.
const SCHLUESSEL: StringName = &"logbuch"
## Aktuelle Version des Abschnitts.
const VERSION: int = 1
## Bytes je Zeile (F7 `zeile_bytes`, Konstante).
const ZEILE_BYTES: int = 16
## Bytes der vier Grenzwerte `gesehen_bis_s`, `neu_ab_s`, `kasse_gesehen`, `kasse_neu_ab` (F7).
const GRENZE_BYTES: int = 32
## Bytes des Kennzeichens.
const KENNZEICHEN_BYTES: int = 1
## Bytes vor der ersten Zeile.
const KOPF_BYTES: int = GRENZE_BYTES + KENNZEICHEN_BYTES
## Kennzeichen-Bit: Seit dem letzten Besuch fiel eine Zeile (Edge Case „Ältere Einträge nicht gehalten“).
const KZ_VERWORFEN: int = 1
## Kennzeichen-Bit: `gesehen_bis_s` und `neu_ab_s` fehlen und gelten als `t0` (Regel 18a).
const KZ_ZEITEN_FEHLEN: int = 2
## Kennzeichen-Bit: `kasse_gesehen` fehlt (Regel 18a).
const KZ_KASSE_GESEHEN_FEHLT: int = 4
## Kennzeichen-Bit: `kasse_neu_ab` fehlt; die Saldo-Angabe entfällt (Regel 18a).
const KZ_KASSE_NEU_AB_FEHLT: int = 8
## Kennzeichen eines leeren Abschnitts: Zeiten und beide Kassenstände fehlen, nichts verworfen.
const KZ_LEER: int = KZ_ZEITEN_FEHLEN | KZ_KASSE_GESEHEN_FEHLT | KZ_KASSE_NEU_AB_FEHLT
## Größte Weltzeit einer Zeile (u40).
const ZEIT_MAX: int = (1 << 40) - 1
## Größter Wert von Art (u8).
const ART_MAX: int = 0xFF
## Größter Wert von Bezug A (u16).
const BEZUG_A_MAX: int = 0xFFFF

const _ALLE_BITS: int = KZ_VERWORFEN | KZ_ZEITEN_FEHLEN | KZ_KASSE_GESEHEN_FEHLT | KZ_KASSE_NEU_AB_FEHLT


## Eine Logbuch-Zeile in lesbarer Form (16 B im Wert).
class Zeile:
	extends RefCounted
	## Weltzeit des Ereignisses in Sekunden (`t_zeile`, F7); 0 bis [constant ZEIT_MAX].
	var zeit: int = 0
	## Art der Zeile; 0 bis [constant ART_MAX].
	var art: int = 0
	## Bezug A; 0 bis [constant BEZUG_A_MAX].
	var a: int = 0
	## Bezug B (s64).
	var b: int = 0

	## Neue Zeile mit allen Feldern.
	func _init(zeit_: int = 0, art_: int = 0, a_: int = 0, b_: int = 0) -> void:
		zeit = zeit_
		art = art_
		a = a_
		b = b_

	## true, wenn alle Felder im Bereich ihrer Byte-Breite liegen.
	func gueltig() -> bool:
		return zeit >= 0 and zeit <= ZEIT_MAX and art >= 0 and art <= ART_MAX and a >= 0 and a <= BEZUG_A_MAX


var _zeilen: PackedByteArray = PackedByteArray()
var _gesehen_bis_s: int = 0
var _neu_ab_s: int = 0
var _kasse_gesehen: int = 0
var _kasse_neu_ab: int = 0
var _kennzeichen: int = KZ_LEER


## Schlüssel des Abschnitts: `&"logbuch"`.
func schluessel() -> StringName:
	return SCHLUESSEL


## Version des Abschnitts im Build: 1.
func version() -> int:
	return VERSION


## Der aktuelle Wert als Byte-Block (Aufbau siehe Klassenbeschreibung); eine Kopie. Sendet vorher [signal vor_abgabe];
## ohne verbundene Handler ändert das Lesen die Quelle nicht.
func wert_lesen() -> Variant:
	vor_abgabe.emit()
	return _kodieren(_gesehen_bis_s, _neu_ab_s, _kasse_gesehen, _kasse_neu_ab, _kennzeichen, _zeilen)


## Version 1 ist die erste; es gibt keinen Schritt davor. `null` heißt Scheitern.
func migrieren(_von_version: int, _wert_alt: Variant) -> Variant:
	return null


## Wert eines Platzes ohne Abschnitt: keine Zeile, Zeiten gelten als `t0`, beide Kassenstände fehlen (Regel 18a,
## Edge Case „Spielstand ohne Schlüssel `logbuch`“).
func leer() -> Variant:
	return _kodieren(0, 0, 0, 0, KZ_LEER, PackedByteArray())


## Wert des ersten Platzes einer neuen Welt: der leere Wert (Regel 18, ADR-0002 §15). Ändert keinen Zustand.
func neue_welt_wert() -> Variant:
	return leer()


## Übernimmt den geprüften Wert und ersetzt den Speicher vollständig (ADR-0002 §15); sendet danach
## [signal geladen]. Ein Wert, der kein gültiger Block ist (falscher Typ, zu kurz, Zeilenlänge kein Vielfaches von
## [constant ZEILE_BYTES], unbekannte Bits), gilt als [method leer].
func laden(wert: Variant) -> void:
	var block: PackedByteArray = wert if wert is PackedByteArray else PackedByteArray()
	if not _block_gueltig(block):
		block = leer() as PackedByteArray
	_gesehen_bis_s = block.decode_s64(0)
	_neu_ab_s = block.decode_s64(8)
	_kasse_gesehen = block.decode_s64(16)
	_kasse_neu_ab = block.decode_s64(24)
	_kennzeichen = block.decode_u8(GRENZE_BYTES)
	_zeilen = block.slice(KOPF_BYTES)
	geladen.emit()


## Zahl der gehaltenen Zeilen.
func zeilen_anzahl() -> int:
	return _zeilen.size() / ZEILE_BYTES


## Zeile [param index] (0 = älteste); `null` außerhalb des Bereichs.
func zeile(index: int) -> Zeile:
	if index < 0 or index >= zeilen_anzahl():
		return null
	var p: int = index * ZEILE_BYTES
	var zeit: int = _zeilen.decode_u32(p) | (_zeilen.decode_u8(p + 4) << 32)
	return Zeile.new(zeit, _zeilen.decode_u8(p + 5), _zeilen.decode_u16(p + 6), _zeilen.decode_s64(p + 8))


## Alle Zeilen, älteste zuerst.
func zeilen() -> Array[Zeile]:
	var liste: Array[Zeile] = []
	for i: int in zeilen_anzahl():
		liste.append(zeile(i))
	return liste


## Ersetzt die Zeilen sofort im Speicher (älteste zuerst). false und keine Änderung, wenn eine Zeile `null` ist oder
## ein Feld außerhalb seiner Byte-Breite liegt. Keine Haltung: Kürzen nach F7 ist Story 009.
func zeilen_setzen(neue: Array[Zeile]) -> bool:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(neue.size() * ZEILE_BYTES)
	for i: int in neue.size():
		var z: Zeile = neue[i]
		if z == null or not z.gueltig():
			return false
		var p: int = i * ZEILE_BYTES
		bytes.encode_u32(p, z.zeit & 0xFFFFFFFF)
		bytes.encode_u8(p + 4, z.zeit >> 32)
		bytes.encode_u8(p + 5, z.art)
		bytes.encode_u16(p + 6, z.a)
		bytes.encode_s64(p + 8, z.b)
	_zeilen = bytes
	return true


## true, wenn `gesehen_bis_s` und `neu_ab_s` fehlen und als `t0` gelten (Regel 18a).
func zeiten_fehlen() -> bool:
	return (_kennzeichen & KZ_ZEITEN_FEHLEN) != 0


## `gesehen_bis_s` in Sekunden; ohne Bedeutung, solange [method zeiten_fehlen] gilt.
func gesehen_bis_s() -> int:
	return _gesehen_bis_s


## `neu_ab_s` in Sekunden; ohne Bedeutung, solange [method zeiten_fehlen] gilt.
func neu_ab_s() -> int:
	return _neu_ab_s


## Setzt beide Spielzeiten sofort im Speicher; danach fehlen sie nicht mehr.
func zeiten_setzen(gesehen_bis_s_: int, neu_ab_s_: int) -> void:
	_gesehen_bis_s = gesehen_bis_s_
	_neu_ab_s = neu_ab_s_
	_kennzeichen &= ~KZ_ZEITEN_FEHLEN


## true, wenn `kasse_gesehen` fehlt.
func kasse_gesehen_fehlt() -> bool:
	return (_kennzeichen & KZ_KASSE_GESEHEN_FEHLT) != 0


## `kasse_gesehen` (Geld, roh); ohne Bedeutung, solange [method kasse_gesehen_fehlt] gilt.
func kasse_gesehen() -> int:
	return _kasse_gesehen


## Setzt `kasse_gesehen` sofort im Speicher; danach fehlt der Wert nicht mehr.
func kasse_gesehen_setzen(kasse: int) -> void:
	_kasse_gesehen = kasse
	_kennzeichen &= ~KZ_KASSE_GESEHEN_FEHLT


## true, wenn `kasse_neu_ab` fehlt; dann entfällt die Saldo-Angabe (Regel 18a).
func kasse_neu_ab_fehlt() -> bool:
	return (_kennzeichen & KZ_KASSE_NEU_AB_FEHLT) != 0


## `kasse_neu_ab` (Geld, roh); ohne Bedeutung, solange [method kasse_neu_ab_fehlt] gilt.
func kasse_neu_ab() -> int:
	return _kasse_neu_ab


## Setzt `kasse_neu_ab` sofort im Speicher; danach fehlt der Wert nicht mehr.
func kasse_neu_ab_setzen(kasse: int) -> void:
	_kasse_neu_ab = kasse
	_kennzeichen &= ~KZ_KASSE_NEU_AB_FEHLT


## Kennzeichen „verworfen“: Seit dem letzten Besuch fiel eine Zeile.
func verworfen() -> bool:
	return (_kennzeichen & KZ_VERWORFEN) != 0


## Setzt das Kennzeichen „verworfen“ sofort im Speicher (die Regel dafür ist Story 009).
func verworfen_setzen(an: bool) -> void:
	if an:
		_kennzeichen |= KZ_VERWORFEN
	else:
		_kennzeichen &= ~KZ_VERWORFEN


static func _kodieren(gesehen: int, neu_ab: int, kasse_g: int, kasse_n: int, kennzeichen: int,
		zeilen_: PackedByteArray) -> PackedByteArray:
	var block: PackedByteArray = PackedByteArray()
	block.resize(KOPF_BYTES)
	block.encode_s64(0, gesehen)
	block.encode_s64(8, neu_ab)
	block.encode_s64(16, kasse_g)
	block.encode_s64(24, kasse_n)
	block.encode_u8(GRENZE_BYTES, kennzeichen)
	block.append_array(zeilen_)
	return block


static func _block_gueltig(block: PackedByteArray) -> bool:
	if block.size() < KOPF_BYTES or (block.size() - KOPF_BYTES) % ZEILE_BYTES != 0:
		return false
	return (block.decode_u8(GRENZE_BYTES) & ~_ALLE_BITS) == 0
