## Planungsformeln der Klasse B (GDD "Klasse B: Planungsformeln", Story 022).
##
## Reine Funktionen auf Ganzzahlen. Ergebnisse planen Rechenzeit und Speicher und
## fließen nie in den Zustand oder die Prüfsumme ein. Alle `*_us`-Werte sind
## Wanduhr-Mikrosekunden des Hauptthreads (ADR-0001 Entscheidung 3).
##
## Alle Werte der Klasse B (`reserve_us`, `budget_min_us`, `budget_max_us`,
## `nachhol_bild_teiler`, `nachhol_bild_max_us`,
## `puffer_max`, `zwischenstand_us`, `fork_us`, `q_ns_deckel`) übergibt der Aufrufer
## aus der Klasse-B-Datei; hier steht keine Konstante dafür.
##
## Division schneidet ab (Eingaben nicht negativ), so wie die Beispiele der Formeln
## rechnen; `rund_div` käme in `prognose_rechenzeit` auf 93333 statt 93332.
## Eingabebereiche laut GDD halten alle Zwischenprodukte unter 2^63.
class_name Planung
extends RefCounted

## Sekunden je Spieltag.
const SEKUNDEN_JE_TAG: int = 86400


## Rechenbudget einer Scheibe: `clamp(frame_us − render_us − reserve_us, budget_min_us, budget_max_us)`.
## Ist `budget_max_us` kleiner als `budget_min_us`, gewinnt `budget_min_us`.
static func scheiben_budget(frame_us: int, render_us: int, reserve_us: int, budget_min_us: int, budget_max_us: int) -> int:
	var roh: int = frame_us - render_us - reserve_us
	return maxi(budget_min_us, mini(roh, budget_max_us))


## Rechenbudget einer Scheibe im Zustand Nachholen (GDD `scheiben_budget`, AC-85):
## `max(budget_us, min(frame_us / nachhol_bild_teiler, nachhol_bild_max_us))`. [param budget_us] ist das
## gewöhnliche Budget. Ein Teiler unter 1 gilt als 1.
static func scheiben_budget_nachholen(budget_us: int, frame_us: int, nachhol_bild_teiler: int, nachhol_bild_max_us: int) -> int:
	return maxi(budget_us, mini(frame_us / maxi(1, nachhol_bild_teiler), nachhol_bild_max_us))


## Anzahl der Scheiben: 0 bei Abwesenheit 0, sonst mindestens 1 und
## `ceil(rechenzeit_us / scheiben_budget_us)`. Ein Budget unter 1 gilt als 1.
static func scheiben_anzahl(abwesenheit_s: int, rechenzeit_us: int, scheiben_budget_us: int) -> int:
	if abwesenheit_s <= 0:
		return 0
	var budget: int = maxi(1, scheiben_budget_us)
	var rechenzeit: int = maxi(0, rechenzeit_us)
	return maxi(1, (rechenzeit + budget - 1) / budget)


## Rechendichte in ns je Spielsekunde: `min(q_ns_deckel, ereignisse_pro_tag · c_e_us · 1000 / 86400)`.
static func q_ns(ereignisse_pro_tag: int, c_e_us: int, q_ns_deckel: int) -> int:
	return mini(q_ns_deckel, ereignisse_pro_tag * c_e_us * 1000 / SEKUNDEN_JE_TAG)


## Rechenzeit des Nachholens in µs: `abwesenheit_s · q_ns / 1000`.
static func nachhol_rechenzeit(abwesenheit_s: int, q_ns_wert: int) -> int:
	return maxi(0, abwesenheit_s) * maxi(0, q_ns_wert) / 1000


## Größe des Ereignispuffers: 0 bei `zeitraffer_us` = 0 (Überspringen), sonst
## `min(abwesenheit_s · ereignisse_pro_tag / 86400, puffer_max)`.
static func ereignis_puffer(zeitraffer_us: int, abwesenheit_s: int, ereignisse_pro_tag: int, puffer_max: int) -> int:
	if zeitraffer_us <= 0:
		return 0
	var n_e: int = maxi(0, abwesenheit_s) * maxi(0, ereignisse_pro_tag) / SEKUNDEN_JE_TAG
	return mini(n_e, puffer_max)


## Wanduhrzeit des Nachholens in µs: `scheiben_anzahl · bildzeit_us(...)`.
static func nachhol_wandzeit(anzahl: int, frame_us: int, render_us: int, scheiben_budget_us: int, reserve_us: int) -> int:
	return anzahl * bildzeit_us(frame_us, render_us, scheiben_budget_us, reserve_us)


## Spielsekunden je Wanduhrsekunde: `budget · 10^9 / (bildzeit · max(1, q_ns))`.
## Live wird nur bei einem Tempo über 1 erreicht.
static func nachhol_tempo(frame_us: int, render_us: int, scheiben_budget_us: int, reserve_us: int, q_ns_wert: int) -> int:
	var nenner: int = bildzeit_us(frame_us, render_us, scheiben_budget_us, reserve_us) * maxi(1, q_ns_wert)
	return scheiben_budget_us * 1000000000 / nenner


## Rechenzeit der Kontrollverläufe in µs. `fenster_s[j]` ist das Fenster des
## Verlaufs j + 1; es zählen `l` Einträge mit `l = k` für k < 2, sonst `k + 1`.
## Fehlende Einträge zählen als 0. Bei k = 0 oder Abwesenheit 0 ist das Ergebnis 0.
static func kontroll_rechenzeit(k: int, fenster_s: Array[int], abwesenheit_s: int, zwischenstand_us: int, q_ns_wert: int) -> int:
	if k <= 0 or abwesenheit_s <= 0:
		return 0
	var l: int = k if k < 2 else k + 1
	var summe: int = 0
	for j: int in mini(l, fenster_s.size()):
		if fenster_s[j] > 0:
			summe += zwischenstand_us + fenster_s[j] * maxi(0, q_ns_wert) / 1000
	return summe


## Rechenzeit einer Prognose in µs: `fork_us + horizont_s · q_ns / 1000`.
static func prognose_rechenzeit(fork_us: int, horizont_s: int, q_ns_wert: int) -> int:
	return fork_us + maxi(0, horizont_s) * maxi(0, q_ns_wert) / 1000


## Bildzeit eines Nachhol-Bildes: `max(frame_us, render_us + scheiben_budget_us + reserve_us)`.
## Nie 0, solange `frame_us` über 0 liegt.
static func bildzeit_us(frame_us: int, render_us: int, scheiben_budget_us: int, reserve_us: int) -> int:
	return maxi(1, maxi(frame_us, render_us + scheiben_budget_us + reserve_us))
