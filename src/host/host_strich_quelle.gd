## Quelle der stehenden Strichelung (Prognose Story 024, GDD prognose.md Regel 14, nachweis.md Regel 13): die Spielzeit des
## Kerns und je Maßnahme mit eigenem Nachweis Annahmezeit und Fensterende aus dem [Nachweis]. Eine Maßnahme fällt heraus,
## sobald ihr Fenster Bereit ist; ab da zeichnet der Nachweis selbst. Die Prognose hält diese Quelle stark, der Kern hält die
## Prognose: Die Quelle hält beide deshalb nur schwach, sonst entstünde ein Referenzzyklus. Sie liest nur.
class_name HostStrichQuelle
extends PrognoseStrichQuelle

var _kern: WeakRef
var _nachweis: WeakRef


## [param kern] liefert die Spielzeit, [param nachweis] die Fenster des Hauptverlaufs.
func _init(kern: Kern, nachweis: Nachweis) -> void:
	_kern = weakref(kern)
	_nachweis = weakref(nachweis)


## Aktuelle Spielzeit des Kerns in Sekunden; 0 ohne Kern.
func spielzeit_s() -> int:
	var kern: Kern = _kern.get_ref() as Kern
	return kern.spielzeit_s() if kern != null else 0


## Eingriffs-IDs mit eigenem Nachweis, deren Ergebnis noch nicht bereit ist.
func eingriffs_ids() -> Array[int]:
	var ids: Array[int] = []
	var nachweis: Nachweis = _nachweis.get_ref() as Nachweis
	if nachweis == null:
		return ids
	for e: NachweisEintrag in nachweis.eintraege():
		if e.platz and nachweis.eintrag_zustand(e.eingriff_id) < NachweisZustand.Wert.BEREIT:
			ids.append(e.eingriff_id)
	return ids


## Annahmezeit `t_i` der Maßnahme in Sekunden; 0 ohne Eintrag.
func annahme_s(eingriffs_id: int) -> int:
	var nachweis: Nachweis = _nachweis.get_ref() as Nachweis
	var e: NachweisEintrag = nachweis.eintrag_finden(eingriffs_id) if nachweis != null else null
	return e.t_i if e != null else 0


## Fensterende `t_ende` der Maßnahme in Sekunden: das feste Ende, sonst die Höchstdauer ab dem Zwischenstand;
## [constant PrognoseStrichM.FENSTER_OFFEN] ohne bekanntes Ende.
func fensterende_s(eingriffs_id: int) -> int:
	var nachweis: Nachweis = _nachweis.get_ref() as Nachweis
	var e: NachweisEintrag = nachweis.eintrag_finden(eingriffs_id) if nachweis != null else null
	var fenster: NachweisFenster = nachweis.fenster_zu(e.t_z) if e != null else null
	if fenster == null or fenster.grenze_s() == NachweisFenster.KEINE_GRENZE:
		return PrognoseStrichM.FENSTER_OFFEN
	return fenster.grenze_s()
