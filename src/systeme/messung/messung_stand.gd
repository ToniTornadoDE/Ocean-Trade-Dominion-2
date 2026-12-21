## Datenmodell des Abschnitts `messung`, Version 1 (GDD `test-messung.md` Regeln 3 bis 10, Formel `messung_groesse`;
## ADR-0002 §15).
##
## Der Wert im Platz ist ein einziger Byte-Block (Wertbaum-Art Bytes), Little Endian, ohne `bool` und `float`:
## [codeblock]
## Kopf, fest (40 B):
##   0..7   start_utc_s            s64
##   8..9   start_offset_min       s16
##   10..13 person                 u32 (8 Hex-Zeichen)
##   14..17 letzte_id              u32
##   18..21 besuche_verworfen      u32
##   22..25 eingriffe_verworfen    u32
##   26..29 builds_verworfen       u32
##   30..33 weltwechsel_verworfen  u32
##   34     Zahl der Builds        u8
##   35     Zahl der Weltwechsel   u8
##   36..37 Zahl der Besuche       u16
##   38..39 Zahl der Eingriffe     u16
## Builds: je Länge u8 und bis zu 32 B UTF-8
## Weltwechsel: je 12 B
## Besuche: je 14 B; Eingriffe: je 12 B
## [/codeblock]
## Der Kopf ist bei vollen Listen `40 + builds_max · 33 + weltwechsel_max · 12` Byte, mit den Startwerten 760; der Block
## dann `760 + besuche_max · 14 + eingriffe_max · 12` = 14 072 Byte (Formel `messung_groesse`). Der Wertbaum-Rahmen
## (Typmarke und Länge, 9 B) gehört zum Kodieren des Platzes, nicht zu diesem Wert.
##
## Weltwechsel (12 B): wand_utc_s als u64 in 8 B, Position in der Besuchsliste u16, Position in der Eingriffsliste u16.
## Besuch (14 B): wand_utc_s s64, offset_min s16, build u8, hub_pm u16, regionen u8.
## Eingriff (12 B): eingriffs_id u32, art u8, status u8, sp s8, se s8, vergleich s8, abstand s8, vollstaendig u8,
## build u8. Bei Status 1 und 2 stehen `sp`, `se`, `vergleich` und `abstand` auf [constant FEHLT].
##
## Der Start gilt als gesetzt, sobald ein Besuchssatz steht: Die Besuchsliste schrumpft nie (Regel 10), und ein
## Weltwechsel behält sie.
class_name MessungStand
extends RefCounted

## Bytes des festen Kopfes.
const KOPF_FEST_BYTES: int = 40
## Größte Bytes einer Build-Kennung (Regel 9).
const KENNUNG_BYTES_MAX: int = 32
## Bytes eines Build-Eintrags höchstens: Länge und Kennung.
const BUILD_EINTRAG_MAX: int = 1 + KENNUNG_BYTES_MAX
## Bytes eines Weltwechsels.
const WELTWECHSEL_BYTES: int = 12
## Bytes eines Besuchssatzes (Formel `messung_groesse`, `besuch_byte`).
const BESUCH_BYTES: int = 14
## Bytes eines Eingriffssatzes (Formel `messung_groesse`, `eingriff_byte`).
const EINGRIFF_BYTES: int = 12
## Status 0: bewertet (Regel 5).
const STATUS_BEWERTET: int = 0
## Status 1: ohne Prognose (Regel 7).
const STATUS_OHNE_PROGNOSE: int = 1
## Status 2: nicht ermittelt (Regel 7).
const STATUS_NICHT_ERMITTELT: int = 2
## Status 3: bewertet, aber mit Kauf im Fenster (Regel 7).
const STATUS_MIT_KAUF: int = 3
## Platzhalter für `sp`, `se`, `vergleich` und `abstand` bei Status 1 und 2 (`LWME` schreibt dort `null`).
const FEHLT: int = -128
## Feste Liste der Eingriffs-Arten; `art` ist der Index (Regel 5). Eine neue Art braucht eine neue `LWME`-Version.
## Kennung für einen Build ohne Versionstext (Edge Case „Build-Kennung leer“).
const BUILD_UNBEKANNT: String = "unbekannt"
## Kennung des reservierten letzten Platzes der Build-Liste (Regel 9).
const BUILD_UEBERZAEHLIG: String = "überzählig"
const ARTEN: Array[StringName] = [&"takt_setzen", &"schiffszahl_setzen", &"grundsatz_setzen", &"linie_kaufen",
		&"kai_kaufen", &"linie_aufloesen"]

const _U16_MAX: int = 0xFFFF
const _U32_MAX: int = 0xFFFFFFFF


## Ein Weltwechsel im Kopf (Edge Case „neue Welt“).
class Weltwechsel:
	extends RefCounted
	## Wanduhr in Sekunden seit der UTC-Epoche.
	var wand_utc_s: int = 0
	## Zahl der Besuchssätze beim Wechsel.
	var position_besuche: int = 0
	## Zahl der Eingriffssätze beim Wechsel.
	var position_eingriffe: int = 0

	## Neuer Weltwechsel.
	func _init(wand_utc_s_: int = 0, position_besuche_: int = 0, position_eingriffe_: int = 0) -> void:
		wand_utc_s = wand_utc_s_
		position_besuche = position_besuche_
		position_eingriffe = position_eingriffe_


## Ein Besuchssatz (Regel 3).
class BesuchsSatz:
	extends RefCounted
	## Wanduhr in Sekunden seit der UTC-Epoche.
	var wand_utc_s: int = 0
	## Zeitzonen-Offset in Minuten.
	var offset_min: int = 0
	## Index in die Build-Liste.
	var build: int = 0
	## Stilmaß in Promille.
	var hub_pm: int = 0
	## Zahl der erschlossenen Regionen.
	var regionen: int = 0

	## Neuer Besuchssatz.
	func _init(wand_utc_s_: int = 0, offset_min_: int = 0, build_: int = 0, hub_pm_: int = 0,
			regionen_: int = 0) -> void:
		wand_utc_s = wand_utc_s_
		offset_min = offset_min_
		build = build_
		hub_pm = hub_pm_
		regionen = regionen_


## Ein Eingriffssatz (Regel 5).
class EingriffsSatz:
	extends RefCounted
	## Eingriffs-ID des Kerns.
	var eingriffs_id: int = 0
	## Index in [constant ARTEN].
	var art: int = 0
	## Status 0 bis 3.
	var status: int = 0
	## Prognose-Stufe des Spielers oder [constant FEHLT].
	var sp: int = FEHLT
	## Stufe der Entwicklung oder [constant FEHLT].
	var se: int = FEHLT
	## Vergleich des Nachweises oder [constant FEHLT].
	var vergleich: int = FEHLT
	## Abstand des Nachweises oder [constant FEHLT].
	var abstand: int = FEHLT
	## Flag „vollständig“ der Prognose-Ablage als 0 oder 1.
	var vollstaendig: int = 0
	## Index in die Build-Liste.
	var build: int = 0

	## Neuer Eingriffssatz.
	func _init(eingriffs_id_: int = 0, art_: int = 0, status_: int = 0, sp_: int = FEHLT, se_: int = FEHLT,
			vergleich_: int = FEHLT, abstand_: int = FEHLT, vollstaendig_: int = 0, build_: int = 0) -> void:
		eingriffs_id = eingriffs_id_
		art = art_
		status = status_
		sp = sp_
		se = se_
		vergleich = vergleich_
		abstand = abstand_
		vollstaendig = vollstaendig_
		build = build_


## Wanduhr des ersten Besuchssatzes.
var start_utc_s: int = 0
## Offset des ersten Besuchssatzes.
var start_offset_min: int = 0
## Pseudonym der Testperson (32 Bit, 8 Hex-Zeichen).
var person: int = 0
## Höchste behandelte Eingriffs-ID dieser Welt (Regel 6).
var letzte_id: int = 0
## Verworfene Besuchssätze (Regel 10).
var besuche_verworfen: int = 0
## Verworfene Eingriffssätze (Regel 10).
var eingriffe_verworfen: int = 0
## Builds, die „überzählig“ bekamen (Regel 9).
var builds_verworfen: int = 0
## Weltwechsel ohne Eintrag (Edge Cases).
var weltwechsel_verworfen: int = 0
## Build-Kennungen, Index = Stelle.
var builds: PackedStringArray = PackedStringArray()
## Weltwechsel, ältester zuerst.
var weltwechsel: Array[Weltwechsel] = []

var _besuche: PackedByteArray = PackedByteArray()
var _eingriffe: PackedByteArray = PackedByteArray()


## Kopf bei vollen Listen in Byte (Formel `messung_groesse`, `kopf_byte`).
static func kopf_max(g: MessungGrenzen) -> int:
	return KOPF_FEST_BYTES + g.builds_max * BUILD_EINTRAG_MAX + g.weltwechsel_max * WELTWECHSEL_BYTES


## Größter Block in Byte (Formel `messung_groesse`).
static func groesse_max(g: MessungGrenzen) -> int:
	return kopf_max(g) + g.besuche_max * BESUCH_BYTES + g.eingriffe_max * EINGRIFF_BYTES


## `person` als 8 Hex-Zeichen in Kleinbuchstaben (Regel 4).
static func person_text(wert: int) -> String:
	return "%08x" % (wert & _U32_MAX)


## Kürzt [param kennung] auf höchstens [constant KENNUNG_BYTES_MAX] Byte UTF-8 an der letzten vollständigen
## Zeichengrenze; eine leere Kennung wird [constant BUILD_UNBEKANNT] (Regel 9, Edge Case „Build-Kennung leer“).
static func kennung_kuerzen(kennung: String) -> String:
	if kennung.is_empty():
		return BUILD_UNBEKANNT
	var aus: String = ""
	var bytes: int = 0
	for i: int in kennung.length():
		var zeichen: String = kennung.substr(i, 1)
		var n: int = zeichen.to_utf8_buffer().size()
		if bytes + n > KENNUNG_BYTES_MAX:
			break
		aus += zeichen
		bytes += n
	return aus


## Index der Build-Kennung [param kennung] in der Build-Liste (Regel 9). Eine neue Kennung belegt einen freien Platz;
## echte Kennungen belegen höchstens [param builds_max] − 1 Plätze. Jeder weitere Build bekommt den Index des
## letzten Platzes „überzählig“ und erhöht `builds_verworfen` (je Besuchssatz).
func build_index(kennung: String, builds_max: int) -> int:
	var k: String = kennung_kuerzen(kennung)
	var ueber: int = builds.find(BUILD_UEBERZAEHLIG)
	var i: int = builds.find(k)
	if i >= 0 and i != ueber:
		return i
	if ueber < 0 and builds.size() < builds_max - 1:
		builds.append(k)
		return builds.size() - 1
	if ueber < 0:
		builds.append(BUILD_UEBERZAEHLIG)
		ueber = builds.size() - 1
	builds_verworfen += 1
	return ueber


## Hängt [param b] an, solange die Besuchsliste unter `besuche_max` liegt; sonst steigt nur `besuche_verworfen`
## (Regel 10). true, wenn angehängt.
func besuch_aufnehmen(b: BesuchsSatz, g: MessungGrenzen) -> bool:
	if besuche_anzahl() >= g.besuche_max:
		besuche_verworfen += 1
		return false
	besuch_anhaengen(b)
	return true


## Hängt [param e] an, solange die Eingriffsliste unter `eingriffe_max` liegt; sonst steigt nur
## `eingriffe_verworfen` (Regel 10). true, wenn angehängt.
func eingriff_aufnehmen(e: EingriffsSatz, g: MessungGrenzen) -> bool:
	if eingriffe_anzahl() >= g.eingriffe_max:
		eingriffe_verworfen += 1
		return false
	eingriff_anhaengen(e)
	return true


## true, sobald ein Besuchssatz steht (Regel 4).
func start_gesetzt() -> bool:
	return besuche_anzahl() > 0


## Zahl der Besuchssätze.
func besuche_anzahl() -> int:
	return _besuche.size() / BESUCH_BYTES


## Zahl der Eingriffssätze.
func eingriffe_anzahl() -> int:
	return _eingriffe.size() / EINGRIFF_BYTES


## Hängt einen Besuchssatz ohne Grenzprüfung an (die Grenzen prüft der Aufrufer, Regel 10).
func besuch_anhaengen(b: BesuchsSatz) -> void:
	var p: int = _besuche.size()
	_besuche.resize(p + BESUCH_BYTES)
	_besuche.encode_s64(p, b.wand_utc_s)
	_besuche.encode_s16(p + 8, b.offset_min)
	_besuche.encode_u8(p + 10, b.build)
	_besuche.encode_u16(p + 11, b.hub_pm)
	_besuche.encode_u8(p + 13, b.regionen)


## Hängt einen Eingriffssatz ohne Grenzprüfung an.
func eingriff_anhaengen(e: EingriffsSatz) -> void:
	var p: int = _eingriffe.size()
	_eingriffe.resize(p + EINGRIFF_BYTES)
	_eingriffe.encode_u32(p, e.eingriffs_id)
	_eingriffe.encode_u8(p + 4, e.art)
	_eingriffe.encode_u8(p + 5, e.status)
	_eingriffe.encode_s8(p + 6, e.sp)
	_eingriffe.encode_s8(p + 7, e.se)
	_eingriffe.encode_s8(p + 8, e.vergleich)
	_eingriffe.encode_s8(p + 9, e.abstand)
	_eingriffe.encode_u8(p + 10, e.vollstaendig)
	_eingriffe.encode_u8(p + 11, e.build)


## Besuchssatz [param i] (0 = ältester); `null` außerhalb.
func besuch(i: int) -> BesuchsSatz:
	if i < 0 or i >= besuche_anzahl():
		return null
	var p: int = i * BESUCH_BYTES
	return BesuchsSatz.new(_besuche.decode_s64(p), _besuche.decode_s16(p + 8), _besuche.decode_u8(p + 10),
			_besuche.decode_u16(p + 11), _besuche.decode_u8(p + 13))


## Eingriffssatz [param i] (0 = ältester); `null` außerhalb.
func eingriff(i: int) -> EingriffsSatz:
	if i < 0 or i >= eingriffe_anzahl():
		return null
	var p: int = i * EINGRIFF_BYTES
	return EingriffsSatz.new(_eingriffe.decode_u32(p), _eingriffe.decode_u8(p + 4), _eingriffe.decode_u8(p + 5),
			_eingriffe.decode_s8(p + 6), _eingriffe.decode_s8(p + 7), _eingriffe.decode_s8(p + 8),
			_eingriffe.decode_s8(p + 9), _eingriffe.decode_u8(p + 10), _eingriffe.decode_u8(p + 11))


## Tiefe Kopie.
func kopie() -> MessungStand:
	return dekodieren(kodieren())


## Der Wert als Byte-Block (Aufbau siehe Klassenbeschreibung).
func kodieren() -> PackedByteArray:
	var b: PackedByteArray = PackedByteArray()
	b.resize(KOPF_FEST_BYTES)
	b.encode_s64(0, start_utc_s)
	b.encode_s16(8, start_offset_min)
	b.encode_u32(10, person & _U32_MAX)
	b.encode_u32(14, letzte_id & _U32_MAX)
	b.encode_u32(18, mini(besuche_verworfen, _U32_MAX))
	b.encode_u32(22, mini(eingriffe_verworfen, _U32_MAX))
	b.encode_u32(26, mini(builds_verworfen, _U32_MAX))
	b.encode_u32(30, mini(weltwechsel_verworfen, _U32_MAX))
	b.encode_u8(34, builds.size())
	b.encode_u8(35, weltwechsel.size())
	b.encode_u16(36, besuche_anzahl())
	b.encode_u16(38, eingriffe_anzahl())
	for k: String in builds:
		var utf8: PackedByteArray = k.to_utf8_buffer()
		b.append(utf8.size())
		b.append_array(utf8)
	for w: Weltwechsel in weltwechsel:
		var p: int = b.size()
		b.resize(p + WELTWECHSEL_BYTES)
		b.encode_s64(p, w.wand_utc_s)
		b.encode_u16(p + 8, w.position_besuche)
		b.encode_u16(p + 10, w.position_eingriffe)
	b.append_array(_besuche)
	b.append_array(_eingriffe)
	return b


## Liest einen Block; `null`, wenn er nicht dem Aufbau entspricht.
static func dekodieren(b: PackedByteArray) -> MessungStand:
	if b.size() < KOPF_FEST_BYTES:
		return null
	var s: MessungStand = MessungStand.new()
	s.start_utc_s = b.decode_s64(0)
	s.start_offset_min = b.decode_s16(8)
	s.person = b.decode_u32(10)
	s.letzte_id = b.decode_u32(14)
	s.besuche_verworfen = b.decode_u32(18)
	s.eingriffe_verworfen = b.decode_u32(22)
	s.builds_verworfen = b.decode_u32(26)
	s.weltwechsel_verworfen = b.decode_u32(30)
	var n_builds: int = b.decode_u8(34)
	var n_welt: int = b.decode_u8(35)
	var n_besuche: int = b.decode_u16(36)
	var n_eingriffe: int = b.decode_u16(38)
	var p: int = KOPF_FEST_BYTES
	for i: int in n_builds:
		if p >= b.size():
			return null
		var laenge: int = b.decode_u8(p)
		if laenge > KENNUNG_BYTES_MAX or p + 1 + laenge > b.size():
			return null
		s.builds.append(b.slice(p + 1, p + 1 + laenge).get_string_from_utf8())
		p += 1 + laenge
	if p + n_welt * WELTWECHSEL_BYTES > b.size():
		return null
	for i: int in n_welt:
		s.weltwechsel.append(Weltwechsel.new(b.decode_s64(p), b.decode_u16(p + 8), b.decode_u16(p + 10)))
		p += WELTWECHSEL_BYTES
	if b.size() != p + n_besuche * BESUCH_BYTES + n_eingriffe * EINGRIFF_BYTES:
		return null
	s._besuche = b.slice(p, p + n_besuche * BESUCH_BYTES)
	p += n_besuche * BESUCH_BYTES
	s._eingriffe = b.slice(p)
	return s
