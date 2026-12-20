## Eingabe der stehenden Strichelung (Prognose Story 017, GDD Regel 14, Formel `strich_m`): die Spielzeit und je Maßnahme mit
## eigenem Nachweis die Annahmezeit `t_i` und das Fensterende `t_ende`. Beides gehört dem Nachweis (GDD, Interactions with
## Other Systems); bis zum Nachweis-Epic liefert der Test eine Ableitung. Die Prognose liest hier nur; ein Aufruf ändert nichts.
## Die Grundfassung kennt keine Maßnahme: Es gibt keinen Strich.
class_name PrognoseStrichQuelle
extends RefCounted


## Aktuelle Spielzeit in Sekunden.
func spielzeit_s() -> int:
	return 0


## Eingriffs-IDs der Maßnahmen, die im Nachweis-Fenster stehen und eine Strichelung haben können.
func eingriffs_ids() -> Array[int]:
	var leer: Array[int] = []
	return leer


## Annahmezeit `t_i` der Maßnahme in Sekunden.
func annahme_s(_eingriffs_id: int) -> int:
	return 0


## Fensterende `t_ende` der Maßnahme in Sekunden; [constant PrognoseStrichM.FENSTER_OFFEN], solange das Fenster läuft.
func fensterende_s(_eingriffs_id: int) -> int:
	return PrognoseStrichM.FENSTER_OFFEN
