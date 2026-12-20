## Lauf-Rechner der Prognose (Story 009, GDD prognose.md Regel 6, ADR-0006 §2): rechnet die n + 1 Forks des jüngsten Laufs
## reihum, Messpunkt für Messpunkt. Kein Fork rechnet über den nächsten Messpunkt hinaus, solange ein anderer ihn nicht
## erreicht hat. Am Messpunkt, wenn alle Forks in der Messsekunde stehen (nach allen ihren Ereignissen, `KernFork.bis`
## schließt die Zielsekunde ein), hält der Rechner je Kandidat `delta` und `stufe_idx` und `erl(Basis)` fest.
## Er rechnet in Scheiben von [constant SCHEIBE_S] Spielsekunden und endet damit an einem Sekundenrand (einem
## Ereignisrand). Das Budget misst er mit der Uhr der Prognose ([method Prognose.messung_verdrahten], im Test eine
## Zählung); die Verteilung des Budgets zwischen Lauf, Abschlüssen und Kontrollverläufen ist Story 012.
## Ohne Quelle-Fabrik hat er keine Arbeit (die Quellen entstehen beim Anlegen des Laufs); im Host liefert sie [PrognoseWirtschaftQuelle] (Story 020).
class_name PrognoseLaufRechner
extends RechenPlaner.PrognoseRechner

## Spielsekunden, die ein Fork je Schritt höchstens rechnet (Vorgabe von [member Prognose.scheibe_s]). Vorläufig: Story 012
## legt ihn nicht fest; er bleibt offen als datengetriebener Wert, gemessen mit Story 021.
const SCHEIBE_S: int = 60

# Schwacher Rückverweis: Die Prognose hält den Rechner; ein starker Verweis zurück wäre ein RefCounted-Zyklus, der die
# Prognose (samt Ablage und Abschlüssen) nie freigäbe (Story 022).
var _prognose_ref: WeakRef
var _verloren_gewarnt: bool = false
# Nur für die Division in `basis_m` (der Nenner ist nie 0); gemeldet wird daraus nichts.
var _fehler: Fehlerzaehler = Fehlerzaehler.new()
## Zahl der Schritte ohne Fortschritt ([member Prognose.Lauf.fehlerhaft]). Kein Fehlerzähler des Kerns: Die Prognose hat
## keinen Fehler-Port (ADR-0008), und Forks und Läufe schreiben nie in E des Hauptverlaufs.
var stillstaende: int = 0


func _init(prognose: Prognose) -> void:
	_prognose_ref = weakref(prognose)


func hat_arbeit() -> bool:
	var prognose: Prognose = _prognose()
	if prognose == null:
		return false
	var lauf: Prognose.Lauf = prognose.juengster_lauf()
	return lauf != null and prognose.messung_bereit() and lauf.hat_arbeit()


## Wahr ab dem ersten erreichten Messpunkt des jüngsten Laufs (Zustand Reift, GDD Regel 11).
func erstanzeige() -> bool:
	var prognose: Prognose = _prognose()
	if prognose == null:
		return false
	var lauf: Prognose.Lauf = prognose.juengster_lauf()
	return lauf != null and lauf.erreicht >= 1


## Rückfall nach Nachholen: Die Forks fallen weg, der Lauf geht nach Wartet und startet beim nächsten Wechsel auf Live
## neu (ADR-0006 §2, W-A; [method Prognose.rueckfall]). Danach hat der Rechner keine Arbeit mehr.
func verwerfen() -> void:
	var prognose: Prognose = _prognose()
	if prognose != null:
		prognose.rueckfall()


## Rechnet Scheiben, bis das Budget verbraucht ist oder die Arbeit endet. Gibt die verbrauchten Mikrosekunden zurück;
## das Budget wird höchstens um eine Scheibe überschritten.
func rechnen(budget_us: int) -> int:
	var prognose: Prognose = _prognose()
	if prognose == null:
		return 0
	var anfang_us: int = prognose.uhr_us()
	var verbraucht_us: int = 0
	while hat_arbeit() and verbraucht_us < budget_us:
		_schritt(prognose, prognose.juengster_lauf())
		verbraucht_us = maxi(0, prognose.uhr_us() - anfang_us)
	return verbraucht_us


# Die Prognose, solange sie lebt; sonst null.
func _prognose() -> Prognose:
	var prognose: Prognose = _prognose_ref.get_ref() as Prognose
	if prognose == null and not _verloren_gewarnt:
		_verloren_gewarnt = true
		push_warning("PrognoseLaufRechner: Die Prognose ist freigegeben, der Rechner hat keine Arbeit")
	return prognose


# Rechnet den Fork, der am weitesten zurückliegt, höchstens eine Scheibe, nie über den nächsten Messpunkt. Stehen alle
# Forks am Messpunkt, wird gemessen.
func _schritt(prognose: Prognose, lauf: Prognose.Lauf) -> void:
	var ziel_s: int = lauf.start_s + lauf.messpunkte_s[lauf.erreicht]
	var zurueck: KernFork = null
	for fork: KernFork in lauf.aktive_forks():
		if fork.spielzeit_s() < ziel_s and (zurueck == null or fork.spielzeit_s() < zurueck.spielzeit_s()):
			zurueck = fork
	if zurueck == null:
		_messen(lauf)
		return
	var vorher_s: int = zurueck.spielzeit_s()
	zurueck.bis(mini(ziel_s, vorher_s + prognose.scheibe_s))
	if zurueck.spielzeit_s() <= vorher_s:
		# Kein Fortschritt (zum Beispiel am Halt): Der Lauf endet fehlerhaft, statt ewig zu laufen.
		lauf.fehlerhaft = true
		stillstaende += 1


# Misst am erreichten Messpunkt (alle Forks stehen in der Messsekunde, nach allen ihren Ereignissen).
func _messen(lauf: Prognose.Lauf) -> void:
	var m: int = lauf.messpunkte_s[lauf.erreicht]
	var erl_basis: int = PrognoseMessung.erl(lauf.basis_quelle, lauf.start_s, m)
	var bezug: int = PrognoseMessung.basis_m(m, erl_basis, lauf.bk_min, _fehler)
	# Ungültiger Wert bei Basis oder einem Kandidaten: Dieser und alle späteren Messpunkte gelten als nicht erreicht.
	for i: int in lauf.kandidaten_forks.size():
		if lauf.kandidaten_forks[i] != null \
				and not PrognoseMessung.messpunkt_gueltig(lauf.kandidaten_quellen[i], lauf.basis_quelle, lauf.start_s, m):
			lauf.ungueltig = true
			return
	lauf.erl_basis.append(erl_basis)
	for i: int in lauf.kandidaten_forks.size():
		if lauf.kandidaten_forks[i] == null:
			continue
		var delta: int = PrognoseMessung.delta(lauf.kandidaten_quellen[i], lauf.basis_quelle, lauf.start_s, m)
		lauf.deltas[i].append(delta)
		lauf.stufen[i].append(PrognoseStufe.stufe_idx(delta, bezug, lauf.stufe_klein_pm,
				lauf.stufe_mittel_pm, lauf.stufe_gross_pm))
	lauf.erreicht += 1

