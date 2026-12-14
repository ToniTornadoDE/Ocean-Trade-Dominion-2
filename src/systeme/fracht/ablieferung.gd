## Ablieferung und Warten bei `ladung_abgeben` (Fracht Story 020, GDD Regel 7 und 10, TR-fracht-007,
## TR-fracht-008, ADR-0005 §8).
##
## Maßgeblich ist der tatsächliche Hafen, nicht der Ausstieg des Postens. Am Zielhafen entfernt
## [method abgeben] die Ladung, bucht die TEU und meldet `fracht_abgeliefert` an Wirtschaft (ohne Tags,
## nur über die [WirtschaftApi]). Sonst wartet sie am Hafen mit `warten_seit` = jetzt; hat der Besitzer
## von dort keinen Weg zum Ziel, wird sie Welt-Ladung (`besitzer` 0, `herkunft` = Hafen). Kein Zufall,
## keine Zeitrechnung, keine Ereignisse.
class_name FrachtAblieferung
extends RefCounted


## Ladung der Kennung eines Postens, sofern sie auf einem Schiff fährt (`hafen` 0); sonst `null`.
static func fahrende(zustand: FrachtZustand, kennung: int) -> Ladung:
	var l: Ladung = zustand.ladung_mit_kennung(kennung >> 32, kennung & 0xFFFFFFFF)
	if l == null or l.hafen != 0:
		return null
	return l


## Gibt die fahrende [param ladung] am [param hafen] ab. [param plan] ist der aktuelle Wegplan von
## `ladung.besitzer`; [param wirtschaft] darf `null` sein (nur in Tests ohne Wirtschaft). Wahr bei Ablieferung.
## Mit [param zurueck] (`ladung_zurueck`, Story 021, Regel 11) behält die Ladung ihr `warten_seit`, wenn
## [param hafen] ihr `lade_hafen` ist; sonst und bei `ladung_abgeben` gilt jetzt.
static func abgeben(zustand: FrachtZustand, wirtschaft: WirtschaftApi, hafen: int, ladung: Ladung,
		jetzt_s: int, plan: Wegplan, zurueck: bool = false) -> bool:
	if hafen == ladung.ziel:
		zustand.ladung_entfernen(ladung.kennung_quelle, ladung.kennung_zaehler)
		zustand.abgeliefert_buchen(ladung.besitzer, ladung.ziel, ladung.menge)
		if wirtschaft != null:
			wirtschaft.fracht_abgeliefert(ladung.besitzer, ladung.herkunft, ladung.ziel, ladung.menge)
		return true
	var behalten: bool = zurueck and ladung.lade_hafen == hafen
	ladung.hafen = hafen
	ladung.lade_hafen = 0
	if not behalten:
		ladung.warten_seit = jetzt_s
	if ladung.besitzer != 0 and plan.erste_linie(hafen, ladung.ziel) == null:
		ladung.besitzer = 0
		ladung.herkunft = hafen
	return false
