## Text des Heimathafens für Leser (Story 004; GDD Edge Case „Hafen entfernt“, AC-12; Weltdaten Regel 7).
##
## Eine reine Ableitung aus `heimathafen` und den Weltdaten, kein Feld des Abschnitts: der Name steht über den
## `name_key` des Hafens in der Texttabelle, nie im Zustand. Fehlt der Hafen in den Weltdaten, gilt „—“.
class_name IdentitaetHeimathafen
extends RefCounted

## Text für einen Heimathafen, den die Weltdaten nicht mehr kennen (oder vor der Anlage).
const KEIN_HAFEN_TEXT: String = "—"


## Text des Hafens [param heimathafen]: der Eintrag der Texttabelle [param texte] (Schlüssel als String -> Text) zum
## `name_key` des Hafens in [param welt]. „—“, wenn der Hafen in den Weltdaten fehlt oder die Tabelle keinen
## Text zum Schlüssel hat (ein fehlender Text bricht schon den Build, siehe Weltdaten Regel 7).
static func text(heimathafen: int, welt: WeltLeser, texte: Dictionary) -> String:
	var schluessel: StringName = welt.text_schluessel(WeltLeser.ART_HAFEN, heimathafen)
	if schluessel == &"":
		return KEIN_HAFEN_TEXT
	var gefunden: Variant = texte.get(String(schluessel))
	if gefunden is String and not (gefunden as String).is_empty():
		return gefunden as String
	return KEIN_HAFEN_TEXT
