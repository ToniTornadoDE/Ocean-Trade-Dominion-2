## Namensformeln des Gründungsblatts (Reederei-Identität Story 007, GDD Formeln `name_live`, `name_normalisiert`,
## `name_gueltig`; ADR-0011 Entscheidungen 1, 5, 6; TR-identitaet-006). Reine, statische Funktionen über
## [UnicodeNamen]: kein Zustand, keine Knoten, kein globaler Zustand. Die Tabellen übergibt der Aufrufer; `null`
## ergibt den Fehlerpfad von [UnicodeNamen]. `name_max` und die Vergleichsformen der KI-Namen sind Eingaben. Das
## Ergebnis ist immer der Name, wie eingegeben; die Vergleichsform landet nie im Zustand.
class_name Namensregeln
extends RefCounted

## Hinweisgrund: Der Name ist leer (Regel 4, erster Hinweis).
const GRUND_LEER: StringName = &"leer"
## Hinweisgrund: Der Name enthält keinen Buchstaben und keine Ziffer (zweiter Hinweis).
const GRUND_OHNE_BUCHSTABE_ODER_ZIFFER: StringName = &"ohne_buchstabe_oder_ziffer"
## Hinweisgrund: Der Name gleicht einem KI-Namen (dritter Hinweis).
const GRUND_GLEICH_KI_NAME: StringName = &"gleich_ki_name"
## Hinweisgrund: Der Name ist länger als `name_max` (kommt beim Tippen nicht vor, Daten von außen schon).
const GRUND_ZU_LANG: StringName = &"zu_lang"

const _LEERZEICHEN: int = 0x20
const _PUNKT: int = 0x2E
const _BINDESTRICH: int = 0x2D
const _UND: int = 0x26
const _APOSTROPH: int = 0x27
const _APOSTROPH_TYPOGRAFISCH: int = 0x2019
const _AKZENT_VON: int = 0x300
const _AKZENT_BIS: int = 0x36F


## `name_live(alt, z)`: [param alt] plus [param z] (ein Codepunkt), wenn `erlaubt(z)`, nicht ein Leerzeichen
## nach leerem oder auf Leerzeichen endendem [param alt] und `laenge(alt) < name_max`; sonst [param alt].
static func name_live(alt: String, z: int, name_max: int, tabellen: UnicodeTabellen) -> String:
	if not UnicodeNamen.erlaubt(z, tabellen):
		return alt
	if z == _LEERZEICHEN and (alt.is_empty() or alt.unicode_at(alt.length() - 1) == _LEERZEICHEN):
		return alt
	var laenge: int = UnicodeNamen.laenge(alt, tabellen)
	if laenge < 0 or laenge >= name_max:
		return alt
	return alt + String.chr(z)


## `name_normalisiert(e)`: NFC, dann rechts kürzen (Leerzeichen am Ende entfallen).
static func name_normalisiert(e: String, tabellen: UnicodeTabellen) -> String:
	var n: String = UnicodeNamen.nfc(e, tabellen)
	while not n.is_empty() and n.unicode_at(n.length() - 1) == _LEERZEICHEN:
		n = n.substr(0, n.length() - 1)
	return n


## Vergleichsform der normalisierten [param ki_namen] (ADR-0011 §5: einmal beim Laden). Nur für Vergleiche.
static func ki_vergleichsformen(ki_namen: Array[String], tabellen: UnicodeTabellen) -> PackedStringArray:
	var formen: PackedStringArray = PackedStringArray()
	for k: String in ki_namen:
		formen.append(UnicodeNamen.vergleichsform(name_normalisiert(k, tabellen), tabellen))
	return formen


## true, wenn jeder KI-Name schon in NFC steht (ADR-0011 §5: Daten außerhalb NFC weist der Lader ab).
static func ki_namen_in_nfc(ki_namen: Array[String], tabellen: UnicodeTabellen) -> bool:
	for k: String in ki_namen:
		if UnicodeNamen.nfc(k, tabellen) != k:
			return false
	return true


## `name_gueltig(n)`: 1 bis [param name_max] Zeichen, mindestens ein Buchstabe oder eine Ziffer und keine
## Gleichheit mit einer Vergleichsform aus [param ki_formen] (leer: die Gleichheitsprüfung entfällt).
static func name_gueltig(n: String, name_max: int, ki_formen: PackedStringArray,
		tabellen: UnicodeTabellen) -> bool:
	return hinweis_grund(n, name_max, ki_formen, tabellen) == &"" and not n.is_empty()


## Der eine Grund, warum [param n] ungültig ist, in der Reihenfolge von Regel 4: leer, ohne Buchstabe oder Ziffer,
## gleich KI-Name, zu lang. Für einen gültigen Namen `&""`.
static func hinweis_grund(n: String, name_max: int, ki_formen: PackedStringArray,
		tabellen: UnicodeTabellen) -> StringName:
	if n.is_empty():
		return GRUND_LEER
	if not _hat_buchstabe_oder_ziffer(n, tabellen):
		return GRUND_OHNE_BUCHSTABE_ODER_ZIFFER
	var form: String = UnicodeNamen.vergleichsform(n, tabellen)
	if ki_formen.has(form):
		return GRUND_GLEICH_KI_NAME
	var laenge: int = UnicodeNamen.laenge(n, tabellen)
	if laenge < 1 or laenge > name_max:
		return GRUND_ZU_LANG
	return &""


# Ein Buchstabe oder eine Ziffer im Sinne des Vorrats: erlaubt, aber weder Leerzeichen, Satzzeichen noch Akzent.
static func _hat_buchstabe_oder_ziffer(n: String, tabellen: UnicodeTabellen) -> bool:
	for i: int in n.length():
		var cp: int = n.unicode_at(i)
		if not UnicodeNamen.erlaubt(cp, tabellen):
			continue
		if cp == _LEERZEICHEN or cp == _PUNKT or cp == _BINDESTRICH or cp == _UND \
				or cp == _APOSTROPH or cp == _APOSTROPH_TYPOGRAFISCH:
			continue
		if cp >= _AKZENT_VON and cp <= _AKZENT_BIS:
			continue
		return true
	return false
