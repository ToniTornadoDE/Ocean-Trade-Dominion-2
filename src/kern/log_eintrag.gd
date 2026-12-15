## Kopie eines angenommenen Spielerkommandos im Kommando-Log (ADR-0005 Abschnitt 7, Log-Lesesicht).
##
## Die Art steht als Name (Befund K1), nie als Nummer.
class_name LogEintrag
extends RefCounted

## Position im Kommando-Log.
var log_index: int = 0
## Spielzeit in Sekunden.
var zeit: int = 0
## Kommandoart als Name.
var art: StringName = &""
var besitzer: int = 0
var eingriff_id: int = 0
## Gezahlter Betrag.
var betrag: int = 0
## Tiefe Kopie der Nutzdaten des angenommenen Kommandos, ohne den vom Kern eingetragenen Schlüssel
## [constant KommandoDienst.NUTZ_NEUE_QUELLEN]. Sagt, worauf das Kommando wirkt (ADR-0005 §7, Nachtrag
## 2026-12-15); die Eingriffs-ID steht im eigenen Feld.
var nutzdaten: Dictionary = {}


## Baut den Eintrag für [param kommando] an [param index] im Log. Die Nutzdaten entstehen als tiefe Kopie,
## damit eine Änderung am Eintrag weder das Log noch einen anderen Eintrag berührt.
static func aus_kommando(kommando: Kommando, index: int) -> LogEintrag:
	var eintrag: LogEintrag = LogEintrag.new()
	eintrag.log_index = index
	eintrag.zeit = kommando.zeitstempel
	eintrag.art = kommando.art
	eintrag.besitzer = kommando.besitzer
	eintrag.eingriff_id = kommando.eingriff_id
	eintrag.nutzdaten = kommando.nutzdaten.duplicate(true)
	eintrag.nutzdaten.erase(KommandoDienst.NUTZ_NEUE_QUELLEN)
	return eintrag
