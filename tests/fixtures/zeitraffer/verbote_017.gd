## Verbotsliste der Zeitraffer-Screens (Zeitraffer-Story 017, ZR AC-33; GDD `zeitraffer-rueckkehr-logbuch.md` UI
## Requirements „Verbote“; Test-Messung AC-23): kein Prozentzeichen, kein Tageszähler, keine Quote, keine Serie.
## Erlaubt bleiben Dauern („{n} Tage“), Mengen („{n} Fenster“) und zwei Weltzeiten („Do 22:00 von Sa 09:00“).
## Nur Testgerüst, kein Spielcode.
extends RefCounted

## Je Verbot die Muster (PCRE2, über [RegEx]).
const MUSTER: Dictionary = {
	"prozent": ["%", "(?i)prozent"],
	"tageszaehler": ["(?i)\\btag\\s*(\\d|\\{)", "(?i)\\b\\d+\\.\\s*tag\\b"],
	"quote": ["\\d+\\s*/\\s*\\d+", "\\}\\s*/\\s*\\{", "(?i)quote", "\\b\\d+\\s+(von|aus)\\s+\\d+\\b"],
	"serie": ["(?i)serie", "(?i)in\\s+folge", "(?i)streak", "(?i)hintereinander", "(?i)rekord"],
}


## Namen der Verbote, die [param text] verletzt; leer, wenn der Text sauber ist.
static func treffer(text: String) -> PackedStringArray:
	var aus: PackedStringArray = []
	for verbot: String in MUSTER:
		for muster: String in MUSTER[verbot]:
			var re: RegEx = RegEx.create_from_string(muster)
			if re.search(text) != null:
				aus.append(verbot)
				break
	return aus


## Alle Textwerte (nicht die Schlüssel) aus [param daten], rekursiv.
static func texte_aus(daten: Variant, aus: PackedStringArray = PackedStringArray()) -> PackedStringArray:
	if daten is Dictionary:
		for wert: Variant in (daten as Dictionary).values():
			texte_aus(wert, aus)
	elif daten is Array:
		for wert: Variant in daten:
			texte_aus(wert, aus)
	elif daten is String:
		aus.append(daten)
	return aus


## Alle sichtbaren Texte von [Label] und [Button] unter [param knoten], rekursiv.
static func label_texte(knoten: Node, aus: PackedStringArray = PackedStringArray()) -> PackedStringArray:
	if knoten is Label and (knoten as Label).text != "":
		aus.append((knoten as Label).text)
	elif knoten is Button and (knoten as Button).text != "":
		aus.append((knoten as Button).text)
	for kind: Node in knoten.get_children():
		label_texte(kind, aus)
	return aus
