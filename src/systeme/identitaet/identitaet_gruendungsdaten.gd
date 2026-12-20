## Geprüfte Daten des Gründungsblatts (ADR-0014; Reederei-Identität Story 008, TR-identitaet-007): Palette mit fertigen
## Hex-Werten, `name_max`, KI-Vergleichsformen und Heimathafen. Unveränderlich: nur Getter, Kopien als Rückgabe. Das
## Objekt trägt keine Texte und nicht den Fall „mit oder ohne Abbrechen“. Nur das Gründungsblatt erhält es (ADR-0014
## Entscheidung 5); der Kern, die Fachsysteme und der Spielstand halten es nie, und es geht in keinen Zustand und keine
## Prüfsumme ein. [method bauen] ist rein: ohne Kern, ohne Zustand, ohne Datei-I/O.
class_name IdentitaetGruendungsdaten
extends RefCounted

var _schluessel: Array[StringName] = []
var _hex: Dictionary = {}
var _name_max: int = 0
var _ki_vergleichsformen: PackedStringArray = PackedStringArray()
var _heimathafen: int = 0
var _heimathafen_name_key: StringName = &""


## Baut das Objekt aus geprüften Daten. [param regeldaten] liefert Schlüsselliste und `spieler_heimathafen`,
## [param welt] den `name_key` des Hafens, [param hausfarben] die Hex-Werte (`null` wie ein leerer Leser). Liefert der
## Leser zu einem Schlüssel nichts, gilt Minze [constant Identitaet.HAUSFARBE_RUECKFALL_HEX], dieselbe Konstante wie in
## der Lesesicht. [param ki_vergleichsformen] steht schon in Vergleichsform (ADR-0011 Entscheidung 5); leer ist zulässig.
static func bauen(regeldaten: IdentitaetRegeldaten, welt: WeltLeser, hausfarben: HausfarbenLeser, name_max: int,
		ki_vergleichsformen: PackedStringArray) -> IdentitaetGruendungsdaten:
	var d: IdentitaetGruendungsdaten = IdentitaetGruendungsdaten.new()
	d._schluessel = regeldaten.hausfarben
	for k: StringName in d._schluessel:
		var hex: String = hausfarben.hex(k) if hausfarben != null else ""
		d._hex[k] = hex if not hex.is_empty() else Identitaet.HAUSFARBE_RUECKFALL_HEX
	d._name_max = name_max
	d._ki_vergleichsformen = ki_vergleichsformen.duplicate()
	d._heimathafen = regeldaten.spieler_heimathafen
	d._heimathafen_name_key = welt.text_schluessel(WeltLeser.ART_HAFEN, d._heimathafen)
	return d


## Schlüsselliste `hausfarben` in der Reihenfolge der Tupfen (Kopie).
func hausfarben_schluessel() -> Array[StringName]:
	return _schluessel.duplicate()


## Vorausgewählter Tupfen: Minze (GDD Regel 2), dieselbe Konstante des Moduls wie der Rückfall.
func vorwahl_schluessel() -> StringName:
	return Identitaet.HAUSFARBE_RUECKFALL_SCHLUESSEL


## Hex-Wert des Schlüssels, mit dem Rückfall Minze schon angewandt; Minze auch für einen Schlüssel außerhalb der Liste.
func hausfarbe_hex(schluessel: StringName) -> String:
	return _hex.get(schluessel, Identitaet.HAUSFARBE_RUECKFALL_HEX)


## Höchstlänge des Namens.
func name_max() -> int:
	return _name_max


## KI-Namen in Vergleichsform (Kopie); leer, solange `ki_name` fehlt.
func ki_vergleichsformen() -> PackedStringArray:
	return _ki_vergleichsformen.duplicate()


## `spieler_heimathafen`, unverändert für `Host.gruendung_bestaetigen`.
func heimathafen() -> int:
	return _heimathafen


## `name_key` des Heimathafens; leer, wenn der Hafen in den Weltdaten fehlt (das Blatt zeigt dann „—“).
func heimathafen_name_key() -> StringName:
	return _heimathafen_name_key
