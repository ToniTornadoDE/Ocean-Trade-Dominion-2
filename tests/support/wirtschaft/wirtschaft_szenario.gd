## Hilfsszenario von Wirtschaft (Story 015, geteilt mit Story 020): baut Wirtschaft mit einem
## Konto und rechnet das Szenario aus GDD AC-30 und AC-35. Ohne Kern: die Ablieferungen und die
## Stichtage ruft das Szenario selbst auf, in der Reihenfolge Stichtag vor Ablieferung derselben
## Sekunde. Sekunden sind absolut; `T_W` ist die Weltsekunde "+0" der GDD-Szenarien.
class_name WirtschaftSzenario
extends RefCounted

## Weltsekunde "+0" (Mitternacht, Periode 41 531 endet bei T_W + 21 600).
const T_W: int = 1_794_096_000
## Abstand der Ablieferungen im Szenario AC-30.
const ABLIEFERUNG_ABSTAND_S: int = 3_600
## Anzahl der Ablieferungen bis zum Stichtag +626 400.
const ABLIEFERUNGEN_BIS_626400: int = 174


## LesesichtRegister mit einstellbarer Weltsekunde.
class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


## Wirtschaft mit Besitzer 1, [param k_schiffe] Schiffen der Klasse 1 und dem Start zur
## Sekunde [param start_s].
static func wirtschaft_bauen(port: FehlerPort, k_schiffe: int, start_s: int) -> Wirtschaft:
	var besitzer: Array[int] = [1]
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	if k_schiffe > 0:
		flotte.flotte_setzen(1, 1, k_schiffe)
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), flotte, besitzer)
	w.fehler_port_setzen(port)
	var zeit: ZeitRegister = ZeitRegister.new()
	zeit.sekunde = start_s
	w.startzustand_anlegen(Gruendung.new(), zeit)
	return w


## Rechnet AC-30 ab `T_W`: je volle Stunde eine Ablieferung (1, 1, 2, 20) zu 140 000, dazu jeden
## Stichtag bis einschließlich [param bis_stichtag_s]. Liefert die Zahl der Stichtage. Ein gültiges
## [param nach_stichtag] (`func(w: Wirtschaft) -> void`) läuft nach jedem Stichtag (Story 016).
static func bis_stichtag_rechnen(w: Wirtschaft, bis_stichtag_s: int,
		nach_stichtag: Callable = Callable()) -> int:
	var naechste_stunde: int = 0
	var stichtage: int = 0
	while w.naechster_stichtag_s() <= bis_stichtag_s:
		var stichtag: int = w.naechster_stichtag_s()
		while naechste_stunde < ABLIEFERUNGEN_BIS_626400 \
				and T_W + naechste_stunde * ABLIEFERUNG_ABSTAND_S < stichtag:
			w.fracht_abgeliefert(1, 1, 2, 20)
			naechste_stunde += 1
		w.stichtag_rechnen(w.konto(1), stichtag)
		stichtage += 1
		if nach_stichtag.is_valid():
			nach_stichtag.call(w)
	return stichtage
