## Unicode-Funktionen des Namensvergleichs (ADR-0011, TR-identitaet-006): NFC nach UAX #15 und volles Casefolding
## (Status C und F, ohne türkische Regeln), beschränkt auf den Vorrat der Namen. Reines Modul: nur statische
## Funktionen, keine Knoten, keine Plattform-APIs, kein Dateizugriff. Nie `TextServer.string_to_lower`
## (Kleinschreibung, kein Casefolding).
## Die Tabellen kommen aus [UnicodeTabellen]. Jede Funktion nimmt sie als letzten Parameter; ohne Angabe gilt die
## Standardtabelle, die der Start mit [method laden] setzt. Der Aufrufer von [method laden] bekommt die Prüfung zurück
## und bricht den Start bei einem Fehler ab (Klasse A, ADR-0004). Es gibt nie einen leeren Vorrat als Ersatz: Ohne
## gültige Tabellen meldet jede Funktion `push_error` und liefert einen Wert, den keine Namensprüfung besteht
## (`erlaubt` falsch, `laenge` -1, Text-Funktionen leer).
class_name UnicodeNamen
extends RefCounted

## Pfad der erzeugten Tabellen; der Host liest die Datei und gibt den Text an [method laden].
const PFAD_TABELLEN: String = "res://assets/data/text/unicode_namen.json"
const APOSTROPH: int = 0x27
const APOSTROPH_TYPOGRAFISCH: int = 0x2019

static var _standard: UnicodeTabellen = null


## Prüft [param text] ([constant PFAD_TABELLEN]) und setzt bei Erfolg die Standardtabellen. Bei einem Fehler bleiben
## sie unverändert (vorher `null`, wenn nie ein Aufruf glückte); die Prüfung nennt die verletzten Schlüssel.
static func laden(text: String) -> UnicodeTabellen.Pruefung:
	var p: UnicodeTabellen.Pruefung = UnicodeTabellen.aus_text(text)
	if p.ok():
		_standard = p.tabellen
	return p


## Setzt die Standardtabellen von Hand (Tests, Host); `null` löscht sie.
static func standard_setzen(tabellen: UnicodeTabellen) -> void:
	_standard = tabellen


## Ist [param cp] im Vorrat der Namen erlaubt? Buchstaben aus U+0000 bis U+017F, Ziffern, Leerzeichen, `. - & ' ’`
## und kombinierende Akzente U+0300 bis U+036F (GDD Reederei-Identität, Formel `erlaubt`).
static func erlaubt(cp: int, tabellen: UnicodeTabellen = null) -> bool:
	var t: UnicodeTabellen = _tabellen(tabellen)
	if t == null:
		return false
	for i: int in t.erlaubt_von.size():
		if cp < t.erlaubt_von[i]:
			return false
		if cp <= t.erlaubt_bis[i]:
			return true
	return false


## Kanonische Zerlegung (NFD) mit stabil nach `ccc` sortierten kombinierenden Zeichen.
static func nfd(text: String, tabellen: UnicodeTabellen = null) -> String:
	var t: UnicodeTabellen = _tabellen(tabellen)
	return "" if t == null else _als_text(_zerlegt(text, t))


## Normalform C nach UAX #15: zerlegen, sortieren, kanonisch zusammensetzen.
static func nfc(text: String, tabellen: UnicodeTabellen = null) -> String:
	var t: UnicodeTabellen = _tabellen(tabellen)
	return "" if t == null else _als_text(_zusammengesetzt(_zerlegt(text, t), t))


## Volles Casefolding (Status C und F) je Codepunkt, ohne Normalisierung. Die Tabelle deckt den Vorrat der Namen ab
## und jedes Zeichen, das daraus nach NFC entstehen kann (ADR-0011 §3); jedes andere Zeichen bleibt unverändert.
static func casefold(text: String, tabellen: UnicodeTabellen = null) -> String:
	var t: UnicodeTabellen = _tabellen(tabellen)
	return "" if t == null else _als_text(_gefaltet(_codepunkte(text), t))


## Vergleichsform eines Namens: U+2019 wird zu U+0027, dann `nfc(casefold(nfd(text)))` (ADR-0011 §1 und §6).
## Gespeichert und angezeigt wird der Name unverändert; nur der Vergleich nutzt diese Form.
static func vergleichsform(text: String, tabellen: UnicodeTabellen = null) -> String:
	var t: UnicodeTabellen = _tabellen(tabellen)
	if t == null:
		return ""
	var cps: PackedInt32Array = _codepunkte(text)
	for i: int in cps.size():
		if cps[i] == APOSTROPH_TYPOGRAFISCH:
			cps[i] = APOSTROPH
	return _als_text(_zusammengesetzt(_gefaltet(_zerlegt_cps(cps, t), t), t))


## Länge eines Namens: Anzahl der Codepunkte von `nfc(text)`.
static func laenge(text: String, tabellen: UnicodeTabellen = null) -> int:
	var t: UnicodeTabellen = _tabellen(tabellen)
	return -1 if t == null else _zusammengesetzt(_zerlegt(text, t), t).size()


# Die angegebenen Tabellen oder die Standardtabellen; `null` (mit `push_error`), wenn es keine gültigen gibt.
static func _tabellen(angegeben: UnicodeTabellen) -> UnicodeTabellen:
	var t: UnicodeTabellen = angegeben if angegeben != null else _standard
	if t == null:
		push_error("UnicodeNamen: keine gültigen Tabellen geladen; der Start muss UnicodeNamen.laden prüfen.")
	return t


static func _codepunkte(text: String) -> PackedInt32Array:
	var cps: PackedInt32Array = PackedInt32Array()
	for i: int in text.length():
		cps.append(text.unicode_at(i))
	return cps


# Baut den Text aus Codepunkten (jeder Codepunkt ein Zeichen).
static func _als_text(cps: PackedInt32Array) -> String:
	var text: String = ""
	for cp: int in cps:
		text += String.chr(cp)
	return text


static func _zerlegt(text: String, t: UnicodeTabellen) -> PackedInt32Array:
	return _zerlegt_cps(_codepunkte(text), t)


# Zerlegt jeden Codepunkt (die Tabelle trägt die volle Zerlegung) und sortiert Folgen mit `ccc` > 0 stabil.
static func _zerlegt_cps(cps: PackedInt32Array, t: UnicodeTabellen) -> PackedInt32Array:
	var aus: PackedInt32Array = PackedInt32Array()
	for cp: int in cps:
		if t.zerlegung.has(cp):
			aus.append_array(t.zerlegung[cp])
		else:
			aus.append(cp)
	# Einfügesortierung je Lauf kombinierender Zeichen; stabil, weil nur bei echt kleinerer Klasse getauscht wird.
	for i: int in range(1, aus.size()):
		var cp: int = aus[i]
		var klasse: int = t.ccc.get(cp, 0)
		if klasse == 0:
			continue
		var j: int = i - 1
		while j >= 0 and t.ccc.get(aus[j], 0) > klasse:
			aus[j + 1] = aus[j]
			j -= 1
		aus[j + 1] = cp
	return aus


static func _gefaltet(cps: PackedInt32Array, t: UnicodeTabellen) -> PackedInt32Array:
	var aus: PackedInt32Array = PackedInt32Array()
	for cp: int in cps:
		if t.casefold.has(cp):
			aus.append_array(t.casefold[cp])
		else:
			aus.append(cp)
	return aus


# Kanonische Zusammensetzung nach UAX #15 (die Eingabe ist zerlegt und sortiert).
static func _zusammengesetzt(cps: PackedInt32Array, t: UnicodeTabellen) -> PackedInt32Array:
	var aus: PackedInt32Array = PackedInt32Array()
	var starter: int = -1
	var letzte_klasse: int = 0
	for cp: int in cps:
		var klasse: int = t.ccc.get(cp, 0)
		if starter >= 0 and (aus.size() - 1 == starter or letzte_klasse < klasse):
			var paar: int = (aus[starter] << UnicodeTabellen.PAAR_SHIFT) | cp
			if t.zusammensetzung.has(paar):
				aus[starter] = t.zusammensetzung[paar]
				continue
		if klasse == 0:
			starter = aus.size()
		aus.append(cp)
		letzte_klasse = klasse
	return aus
