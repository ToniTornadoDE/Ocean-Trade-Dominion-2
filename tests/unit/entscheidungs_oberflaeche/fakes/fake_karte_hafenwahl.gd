## `FAKE_KARTE` mit Hafenwahl-Formen (EO Story 011): protokolliert zusätzlich zu [EoFakeKarte] jeden Ruf der [Hafenwahl]
## als `[form, folge, hohl]` in [member formen]. Der Ruf aus [method ruf] reicht die Folge wie der Standard-Ruf an
## [method Karte.hafenwahl] weiter.
class_name EoFakeKarteHafenwahl
extends EoFakeKarte

## Protokoll der Hafenwahl-Rufe: `[form: StringName, folge: PackedInt64Array, hohl: PackedInt64Array]`.
var formen: Array[Array] = []


## Karten-Ruf für [method Hafenwahl._init].
func ruf() -> Callable:
	var standard: Callable = Hafenwahl.karten_ruf_zu(self)
	return func(form: StringName, folge: PackedInt64Array, hohl: PackedInt64Array) -> void:
		formen.append([form, folge, hohl])
		standard.call(form, folge, hohl)


## Folgen aller Hafenwahl-Rufe an die Karte in Reihenfolge.
func hafenwahl_folgen() -> Array[PackedInt64Array]:
	var liste: Array[PackedInt64Array] = []
	for r: Array in rufe:
		if r[0] == RUF_HAFENWAHL:
			liste.append(r[1] as PackedInt64Array)
	return liste
