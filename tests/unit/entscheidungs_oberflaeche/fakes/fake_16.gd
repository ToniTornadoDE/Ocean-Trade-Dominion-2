## FAKE_16 (EO Story 010): Zeitraffer, Rückkehr, Logbuch. Meldet „Ende der Rückkehr“ und protokolliert Rufe der EO.
## Steht für das Signal aus Zeitraffer Story 015, solange es das nicht gibt.
class_name EoFake16
extends RefCounted

## Ruf „Logbuch öffnen“ im Protokoll.
const LOGBUCH_OEFFNEN: StringName = &"logbuch_oeffnen"

## Ende von Lauf und Rückkehr-Ansicht (Knopf, Wischen oder Schließen des hochgezogenen Logbuchs).
signal ende_der_rueckkehr

## Protokoll der Rufe der EO an 16, in Reihenfolge.
var protokoll: Array[StringName] = []
## Wahr, solange das Blatt von 16 offen ist.
var blatt_offen: bool = false


## Meldet „Ende der Rückkehr“.
func melden_ende() -> void:
	ende_der_rueckkehr.emit()


## Ruf der EO aus dem Kontor: öffnet das Blatt von 16 mit Filter „Alle“.
func logbuch_oeffnen() -> void:
	protokoll.append(LOGBUCH_OEFFNEN)
	blatt_offen = true
