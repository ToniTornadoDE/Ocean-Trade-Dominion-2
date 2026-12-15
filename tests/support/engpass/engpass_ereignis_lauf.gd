## Ereignis-Scheduler der Engpass-Integrationstests ohne Kern (Engpass Stories 030 und 031). Er lässt die
## geplanten Ereignisse der echten Schiffe in der Reihenfolge Zeit, Ereignisphase, Quelle laufen und setzt dabei
## [member EngpassSchiffeAufbau.Register.zeit]. Ein optionaler Treiber läuft im festen Abstand und vor einem
## Ereignis gleicher Zeit; Echtzeit-Warten gibt es nicht.
class_name EngpassEreignisLauf
extends RefCounted

## Obergrenze der Schritte (Ereignisse plus Treiberläufe), gegen Endlosschleifen.
const SCHRITTE_MAX: int = 200000


## Das nächste geplante Ereignis nach Zeit, Ereignisphase aus [param phasen] und Quelle; `null` ohne Ereignis.
static func naechstes(a: EngpassSchiffeAufbau, phasen: Dictionary) -> Ereignis:
	var best: Ereignis = null
	for e: Ereignis in a.schiffe.geplante_ereignisse():
		if best == null or e.zeit < best.zeit \
				or (e.zeit == best.zeit and (phasen[e.art] as int) < (phasen[best.art] as int)) \
				or (e.zeit == best.zeit and phasen[e.art] == phasen[best.art] and e.quelle < best.quelle):
			best = e
	return best


## Läuft bis [param ende] (Sekunden). Nach jedem Ereignis ruft es [param nach_ereignis] mit dem Ereignis auf.
## Mit [param treiber_abstand] > 0 ruft es [param treiber] ab [constant EngpassSchiffeAufbau.T] alle
## [param treiber_abstand] Sekunden mit der Zeit auf. Mit [param von] > [constant EngpassSchiffeAufbau.T]
## setzt der Lauf nach einem früheren Abschnitt fort: der Treiber läuft dann ab dem ersten Takt ab [param von].
## Liefert die Zahl der Schritte.
static func laufen(a: EngpassSchiffeAufbau, phasen: Dictionary, ende: int, nach_ereignis: Callable,
		treiber: Callable = Callable(), treiber_abstand: int = 0, von: int = 0) -> int:
	var schritte: int = 0
	var treiber_zeit: int = EngpassSchiffeAufbau.T
	if von > treiber_zeit and treiber_abstand > 0:
		treiber_zeit += ((von - treiber_zeit + treiber_abstand - 1) / treiber_abstand) * treiber_abstand
	while schritte < SCHRITTE_MAX:
		var e: Ereignis = naechstes(a, phasen)
		var treiber_dran: bool = treiber.is_valid() and treiber_abstand > 0 and treiber_zeit <= ende \
				and (e == null or treiber_zeit <= e.zeit)
		if treiber_dran:
			a.register.zeit = treiber_zeit
			treiber.call(treiber_zeit)
			treiber_zeit += treiber_abstand
			schritte += 1
			continue
		if e == null or e.zeit > ende:
			break
		a.register.zeit = e.zeit
		a.schiffe.ereignis_behandeln(e)
		nach_ereignis.call(e)
		schritte += 1
	return schritte
