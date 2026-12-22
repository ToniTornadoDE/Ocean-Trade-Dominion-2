## `FAKE_KARTE` (GDD Entscheidungs-Oberfläche, Acceptance Criteria, Fixtures): Double der [Karte], das Treffer sendet und
## Rufe samt Sheet-Oberkante protokolliert. Jeder Ruf steht in [member rufe] als `[name, wert]`.
class_name EoFakeKarte
extends Karte

## Ruf Nah.
const RUF_NAH: StringName = &"nah"
## Ruf Welt.
const RUF_WELT: StringName = &"welt"
## Ruf Fokus.
const RUF_FOKUS: StringName = &"fokus"
## Ruf Linienfilter.
const RUF_LINIENFILTER: StringName = &"linienfilter"
## Ruf Hafenauswahl.
const RUF_HAFENAUSWAHL: StringName = &"hafenauswahl"
## Ruf Hafenwahl.
## Form und Hohl-Liste je `hafenwahl`-Ruf, parallel zu den Einträgen in [member rufe].
var hafenwahl_formen: Array = []

const RUF_HAFENWAHL: StringName = &"hafenwahl"
## Meldung Sheet-Oberkante.
const RUF_SHEET_OBERKANTE: StringName = &"sheet_oberkante"
## Ruf Hinweisband steht (EO Story 021, Karte Story 003).
const RUF_HINWEISBAND_STEHT: StringName = &"hinweisband_steht"
## Name des Rufs `leiste_h_setzen` (Karte Story 003).
const RUF_LEISTE_H: StringName = &"leiste_h_setzen"
## Name des Rufs „gewählte Prognose“ (Karte Story 021); Wert `[art, kennung, stufe_idx]`.
const RUF_PROGNOSE_WAHL: StringName = &"prognose_wahl"

## Protokoll der Rufe in Reihenfolge: `[name: StringName, wert: Variant]`.
var rufe: Array[Array] = []


## Meldet einen Treffer mit genau einer Kennung wie die echte Karte; [param kennung] < 0 sendet eine leere Liste
## (Art „leer“).
func melden(art: StringName, kennung: int, bildpunkt: Vector2 = Vector2.ZERO) -> void:
	var kennungen := PackedInt64Array() if kennung < 0 else PackedInt64Array([kennung])
	treffer.emit(art, kennungen, bildpunkt)


## Meldet einen Treffer mit mehreren Kennungen (Kerben im selben Radius, Karte Regel 15).
func melden_mehrere(art: StringName, kennungen: PackedInt64Array, bildpunkt: Vector2 = Vector2.ZERO) -> void:
	treffer.emit(art, kennungen, bildpunkt)


## Namen der protokollierten Rufe in Reihenfolge.
func ruf_namen() -> Array[StringName]:
	var namen: Array[StringName] = []
	for r: Array in rufe:
		namen.append(r[0] as StringName)
	return namen


func nah() -> void:
	rufe.append([RUF_NAH, null])


func welt() -> void:
	rufe.append([RUF_WELT, null])


func fokus(elemente: Array) -> void:
	rufe.append([RUF_FOKUS, elemente])


func linienfilter(linie: int) -> void:
	rufe.append([RUF_LINIENFILTER, linie])


func hafenauswahl(hafen: int) -> void:
	rufe.append([RUF_HAFENAUSWAHL, hafen])


func hafenwahl(haefen: PackedInt64Array, form: StringName = &"waehlen", hohl: PackedInt64Array = PackedInt64Array()) -> void:
	rufe.append([RUF_HAFENWAHL, haefen])
	hafenwahl_formen.append([form, hohl])


func sheet_oberkante(dp: float) -> void:
	rufe.append([RUF_SHEET_OBERKANTE, dp])


## Protokolliert, ob das Hinweisband steht (Karte nutzt dann `rand_oben_band`).
func hinweisband_steht(steht: bool) -> void:
	rufe.append([RUF_HINWEISBAND_STEHT, steht])


## Höhe der Leiste in dp (Karte Story 003); protokolliert als [constant RUF_LEISTE_H].
func leiste_h_setzen(dp: float) -> void:
	rufe.append([RUF_LEISTE_H, dp])


## Gewählte, noch nicht bestätigte Prognose (Karte Story 021); protokolliert als [constant RUF_PROGNOSE_WAHL] mit
## `[art, kennung, stufe_idx]`.
func prognose_wahl(art: StringName, kennung: int, stufe_idx: int) -> void:
	rufe.append([RUF_PROGNOSE_WAHL, [art, kennung, stufe_idx]])
