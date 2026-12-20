## Formel `lauf_rechenzeit` der Prognose (GDD prognose.md; Story 012, TR-prognose-008, ADR-0006 §1): Rechenzeit eines Laufs mit
## n + 1 Forks bis zum Messpunkt m, und die Bilder, die er dafür mindestens braucht.
## `lauf_us(m) = (n + 1) · (fork_us + rund_div(m · q_ns, 1000))`; `lauf_wand_us(m) = ⌈lauf_us(m) / scheiben_budget_us⌉ · frame_us`.
## Reine Ganzzahl-Funktionen ohne Wirkung. Der Wert ist eine Obergrenze für den Fall, dass die Prognose das ganze
## Scheibenbudget bekommt. `Planung.prognose_rechenzeit` rechnet einen Fork und schneidet ab; hier gilt `rund_div` (Halbe von null
## weg), weil nur so die GDD-Werte von AC-46 herauskommen (1 665 964 µs statt 1 665 960 µs).
class_name PrognoseLaufRechenzeit
extends RefCounted

## Teiler von `q_ns` (Nanosekunden je Spielsekunde) nach Mikrosekunden.
const NS_JE_US: int = 1000


## Rechenzeit in µs aller Forks eines Laufs mit [param n] Kandidaten (n + 1 Forks) bis [param m_s] Spielsekunden. Bei
## [param n] unter 1 oder [param m_s] unter 0 ist das Ergebnis 0. [param fork_us] ist die Zeit einer Zustandskopie, [param q_ns]
## die Rechendichte.
static func lauf_us(n: int, m_s: int, fork_us: int, q_ns: int) -> int:
	if n < 1 or m_s < 0:
		return 0
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var je_fork: int = maxi(0, fork_us) + Festkomma.rund_div(m_s * maxi(0, q_ns), NS_JE_US, fehler)
	return (n + 1) * je_fork


## Zahl der Bilder (Scheiben), die [param rechenzeit_us] bei [param scheiben_budget_us] je Bild braucht, aufgerundet. 0 bei
## Rechenzeit oder Budget von höchstens 0.
static func bilder(rechenzeit_us: int, scheiben_budget_us: int) -> int:
	if rechenzeit_us <= 0 or scheiben_budget_us <= 0:
		return 0
	return (rechenzeit_us + scheiben_budget_us - 1) / scheiben_budget_us


## Wandzeit in µs des Laufs: Bilder mal [param frame_us].
static func lauf_wand_us(n: int, m_s: int, fork_us: int, q_ns: int, scheiben_budget_us: int, frame_us: int) -> int:
	return bilder(lauf_us(n, m_s, fork_us, q_ns), scheiben_budget_us) * maxi(0, frame_us)
