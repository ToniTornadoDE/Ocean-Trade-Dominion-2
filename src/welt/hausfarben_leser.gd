## Schmale Teilsicht auf die Hausfarben für den Kern (ADR-0004 Abschnitt 4, Ausnahme Hausfarben).
## Nur `hex` ist öffentlich lesbar: kein Setter, kein Container nach außen. Der Hex-Wert geht nie
## in Zustand, Prüfsumme oder Abdruck ein. Den Rückfall Minze hält das System `identitaet`.
## Format von `hausfarben.json`: `{"hausfarben": {"<schluessel>": "#RRGGBB"}}`.
class_name HausfarbenLeser
extends RefCounted

const _STUFE: int = 6
const _ABSCHNITT: StringName = &"darstellung"
const _FELD: StringName = &"hausfarben"
const _LAENGE: int = 7

var _hex: Dictionary = {}


## Liest `roh` (Text von `hausfarben.json`). Ein ungültiger Eintrag wird verworfen und als
## `Darstellung.ART_FEHLERHAFT` in `protokoll` eingetragen (Kennung = Schlüssel). Fehlt der Text
## (leer), ist er kein JSON-Objekt oder fehlt `hausfarben`, bleibt der Leser leer und `protokoll`
## erhält einen Eintrag `Darstellung.ART_FEHLT`. Nie blockierend.
static func aus_text(roh: String, protokoll: Array[Verstoss]) -> HausfarbenLeser:
	var leser: HausfarbenLeser = HausfarbenLeser.new()
	var json: JSON = JSON.new()
	var wurzel: Variant = json.data if (not roh.is_empty() and json.parse(roh) == OK) else null
	var tabelle: Variant = (wurzel as Dictionary).get("hausfarben") if wurzel is Dictionary else null
	if not (tabelle is Dictionary):
		protokoll.append(Verstoss.neu(_STUFE, Darstellung.ART_FEHLT, _ABSCHNITT, _FELD, "hausfarben"))
		return leser
	for schluessel: Variant in (tabelle as Dictionary).keys():
		var wert: Variant = (tabelle as Dictionary)[schluessel]
		if schluessel is String and wert is String and _ist_hex(wert as String):
			leser._hex[StringName(schluessel as String)] = wert
		else:
			protokoll.append(Verstoss.neu(_STUFE, Darstellung.ART_FEHLERHAFT, _ABSCHNITT, _FELD, str(schluessel)))
	return leser


## Hex-Wert der Hausfarbe, etwa `"#B884F0"`; `""` für einen unbekannten Schlüssel oder einen
## verworfenen Eintrag.
func hex(schluessel: StringName) -> String:
	return _hex.get(schluessel, "")


## Gleicht die Schlüsselliste `hausfarben` der Regeldaten (Klasse A, Abschnitt `identitaet`) mit den Einträgen ab: Zu jedem
## Schlüssel ohne lesbaren Hex-Wert erhält [param protokoll] einen Eintrag der Stufe 6 (`Darstellung.ART_FEHLT`,
## Feld `hausfarben`, Kennung = Schlüssel). Nie blockierend; der Rückfall Minze greift im System `identitaet`.
func abgleichen(schluessel: Array[StringName], protokoll: Array[Verstoss]) -> void:
	for k: StringName in schluessel:
		if hex(k) == "":
			protokoll.append(Verstoss.neu(_STUFE, Darstellung.ART_FEHLT, _ABSCHNITT, _FELD, String(k)))


static func _ist_hex(text: String) -> bool:
	if text.length() != _LAENGE or text[0] != "#":
		return false
	for i: int in range(1, _LAENGE):
		var c: int = text.unicode_at(i)
		var ziffer: bool = c >= 48 and c <= 57
		var klein: bool = c >= 97 and c <= 102
		var gross: bool = c >= 65 and c <= 70
		if not (ziffer or klein or gross):
			return false
	return true
