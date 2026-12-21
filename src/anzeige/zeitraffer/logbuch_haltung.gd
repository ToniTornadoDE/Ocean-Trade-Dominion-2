## Haltung der Logbuch-Zeilen nach F7 und Kennzeichen „verworfen“ (Zeitraffer-Story 009; GDD
## `zeitraffer-rueckkehr-logbuch.md` Regel 18, Formulas F7, Edge Cases „mehr Zeilen als `logbuch_zeilen_max`“,
## „Ereigniszeile nach `nachlauf_s`“, „Spielstand ohne `logbuch`“; TR-zeitraffer-007, TR-zeitraffer-008).
##
## Reine Logik ohne Knoten: Sie liest und schreibt nur die [LogbuchQuelle] und die Werte aus [ZeitrafferRegeln].
## F7: Eine Zeile bleibt, wenn `t_zeile ≥ jetzt − logbuch_alter_s` gilt und sie zu den neuesten `logbuch_zeilen_max`
## gehört; die älteste fällt zuerst. Fällt eine Zeile mit `t_zeile > neu_ab_s`, setzt die Haltung das Kennzeichen
## „verworfen“. Sie löscht es nie: Das Zurücksetzen gehört zur Besuchsgrenze (Regel 18a, Story 008).
##
## Eingang: [method eintraege_aufnehmen] nimmt fertige [LogbuchQuelle.Zeile] entgegen. Story 010 bildet sie nur aus
## `LesesichtPort.zusammenfassungen_lesen` (nie aus dem Ereignisstrom, unabhängig vom Puffer; ADR-0007 §3) und
## reicht sie hier herein. Eine Ereigniszeile bleibt deshalb auch, wenn das Ereignis aus der Lesesicht von
## Ereignisse (klein) gefallen ist (`nachlauf_s` vorbei): Die Haltung liest diese Lesesicht nie.
class_name LogbuchHaltung
extends RefCounted

## Rückgabe von [method eintraege_aufnehmen], wenn eine neue Zeile ungültig ist; dann ändert sich nichts.
const UNGUELTIG: int = -1

var _quelle: LogbuchQuelle
var _regeln: ZeitrafferRegeln


## Neue Haltung über [param quelle] (Abschnitt `logbuch`) mit `logbuch_alter_s` und `logbuch_zeilen_max` aus
## [param regeln] (Regeldatei, Story 001).
func _init(quelle: LogbuchQuelle, regeln: ZeitrafferRegeln) -> void:
	_quelle = quelle
	_regeln = regeln


## Grenze „seit dem letzten Besuch“: `neu_ab_s` der [param quelle]; fehlen ihre Zeiten (Spielstand ohne `logbuch`),
## gilt [param t0_s], die Spielzeit des geladenen Stands (Regel 18a).
static func grenze_s(quelle: LogbuchQuelle, t0_s: int) -> int:
	return t0_s if quelle.zeiten_fehlen() else quelle.neu_ab_s()


## F7 für eine Folge von Weltzeiten [param zeiten] (älteste zuerst): true je Zeile, die bleibt. Gezählt werden die
## neuesten [param zeilen_max] nach Position; jede davon bleibt nur, wenn sie höchstens [param alter_s] vor
## [param jetzt_s] liegt (`t ≥ jetzt − alter`, Grenze eingeschlossen).
static func halten_maske(zeiten: PackedInt64Array, jetzt_s: int, alter_s: int, zeilen_max: int) -> Array[bool]:
	var maske: Array[bool] = []
	maske.resize(zeiten.size())
	maske.fill(false)
	var erste_neueste: int = maxi(0, zeiten.size() - zeilen_max)
	var aeltest_s: int = jetzt_s - alter_s
	for i: int in range(erste_neueste, zeiten.size()):
		maske[i] = zeiten[i] >= aeltest_s
	return maske


## Eingangsschnittstelle (auch für Story 010): hängt [param neue] an die gehaltenen Zeilen und wendet F7 mit
## `jetzt` = [param jetzt_s] an (Spielzeit beim Laden oder Schreiben des Schlüssels). [param neue] steht in
## chronologischer Reihenfolge (Folgenummer der Zusammenfassungen) und ist nicht älter als die letzte gehaltene Zeile.
## [param t0_s] gilt als `neu_ab_s`, wenn die Zeiten der Quelle fehlen ([method grenze_s]). Setzt „verworfen“, wenn
## eine gefallene Zeile nach `neu_ab_s` liegt. Liefert die Zahl der gefallenen Zeilen; [constant UNGUELTIG] und keine
## Änderung, wenn eine neue Zeile `null` ist oder ein Feld außerhalb seiner Byte-Breite liegt.
func eintraege_aufnehmen(neue: Array[LogbuchQuelle.Zeile], jetzt_s: int, t0_s: int) -> int:
	for z: LogbuchQuelle.Zeile in neue:
		if z == null or not z.gueltig():
			push_error("LogbuchHaltung.eintraege_aufnehmen: ungültige Zeile, nichts übernommen")
			return UNGUELTIG
	var alle: Array[LogbuchQuelle.Zeile] = _quelle.zeilen()
	alle.append_array(neue)
	var zeiten: PackedInt64Array = PackedInt64Array()
	zeiten.resize(alle.size())
	for i: int in alle.size():
		zeiten[i] = alle[i].zeit
	var maske: Array[bool] = halten_maske(zeiten, jetzt_s, _regeln.logbuch_alter_s, _regeln.logbuch_zeilen_max)
	var grenze: int = grenze_s(_quelle, t0_s)
	var gehalten: Array[LogbuchQuelle.Zeile] = []
	var gefallen: int = 0
	var nach_grenze_gefallen: bool = false
	for i: int in alle.size():
		if maske[i]:
			gehalten.append(alle[i])
		else:
			gefallen += 1
			if alle[i].zeit > grenze:
				nach_grenze_gefallen = true
	if gefallen == 0 and neue.is_empty():
		return 0
	_quelle.zeilen_setzen(gehalten)
	if nach_grenze_gefallen:
		_quelle.verworfen_setzen(true)
	return gefallen


## F7 ohne neue Zeilen, etwa beim Laden des Abschnitts; sonst wie [method eintraege_aufnehmen].
func halten(jetzt_s: int, t0_s: int) -> int:
	var keine: Array[LogbuchQuelle.Zeile] = []
	return eintraege_aufnehmen(keine, jetzt_s, t0_s)
