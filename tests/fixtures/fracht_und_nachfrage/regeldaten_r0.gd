## Fixture `R0`: die Startwerte der Regeldaten von Fracht und Nachfrage (Fracht Story 005, GDD
## "Testvoraussetzungen"). Fabrikfunktionen, jeder Aufruf baut neu. `teu_je_punkt` steht nicht in der
## GDD-Zeile von `R0`; 120 ist der Startwert aus den Tuning Knobs (Küstenfrachter-Kapazität).
class_name RegeldatenR0
extends RefCounted

## Wellenpaare als Vector4i(hafen_a, hafen_b, amp, periode): Rotterdam-Dakar, Hamburg-Perth,
## New York-Buenos Aires, Savannah-Durban, Singapur-Santos, Schanghai-Sydney.
const PAARE: Array[Vector4i] = [Vector4i(2, 7, 15, 24), Vector4i(1, 12, 15, 26),
	Vector4i(3, 6, 20, 28), Vector4i(4, 8, 20, 30), Vector4i(9, 5, 25, 32),
	Vector4i(10, 11, 25, 34)]


## Skalare Stellschrauben von `R0`.
static func skalare() -> Dictionary[StringName, int]:
	return {&"region_faktor": 4, &"deckel_teu": 600, &"menge_min": 10, &"menge_max": 60,
		&"schritt": 10, &"streu_pm": 500, &"T_min_s": 1800, &"T_max_s": 172800,
		&"wachstum_pm": 50, &"anz_min": 25, &"teu_je_punkt": 120}


## Die sechs Start-Paare. `alle_amp_null` setzt jedes `amp` auf 0 ("alle Wellen bei 0").
static func paare(alle_amp_null: bool = false) -> Array[FrachtRegeln.Paar]:
	var r: Array[FrachtRegeln.Paar] = []
	for v: Vector4i in PAARE:
		r.append(FrachtRegeln.Paar.neu(v.x, v.y, 0 if alle_amp_null else v.z, v.w))
	return r


## Startwerte je Hafenkennung; `aufkommen_max` ist das Doppelte des Startwerts.
static func startwerte() -> Dictionary[int, FrachtRegeln.Start]:
	var r: Dictionary[int, FrachtRegeln.Start] = {}
	for h: int in FnWelt12.haefen():
		r[h] = FrachtRegeln.Start.neu(FnWelt12.aufkommen(h), FnWelt12.basis(h), 2 * FnWelt12.aufkommen(h))
	return r


## Geprüfte Regeldaten; `null`, wenn die Prüfung fehlschlägt.
static func regeldaten(alle_amp_null: bool = false) -> FrachtRegeln:
	return FrachtRegeln.pruefen(skalare(), paare(alle_amp_null), startwerte(), FnWelt12.haefen()).regeldaten
