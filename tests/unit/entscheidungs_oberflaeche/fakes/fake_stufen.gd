## `Stufen-Double` für den Kommandoweg (EO Story 005; GDD Entscheidungs-Oberfläche AC-16; Prognose Regel 10): wie
## [EoFakePrognose], gleicht aber eine gemeldete Annahme gegen die Kandidaten des letzten Laufs ab und protokolliert bei
## offenen Kandidaten einen neuen Lauf mit Anlass `bestaetigt`.
class_name EoFakeStufen
extends EoFakePrognose


func kommando_angenommen(kommando: Kommando) -> void:
	if anforderungen.is_empty():
		return
	var letzte: Array = anforderungen[-1]
	var rest: Array[Kommando] = []
	for k: Kommando in letzte[1]:
		if not _trifft(k, kommando):
			rest.append(k)
	if not rest.is_empty():
		lauf_anfordern(letzte[0], rest, &"bestaetigt")


# Wie [Prognose]: gleiche Art, und jeder Wert des Kandidaten steht im angenommenen Kommando (der Kern meldet eine Kopie mit
# weiteren Schlüsseln).
static func _trifft(kandidat: Kommando, angenommen: Kommando) -> bool:
	if kandidat.art != angenommen.art:
		return false
	for schluessel: Variant in kandidat.nutzdaten:
		if angenommen.nutzdaten.get(schluessel) != kandidat.nutzdaten[schluessel]:
			return false
	return true
