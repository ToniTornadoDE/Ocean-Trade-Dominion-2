## Abschluss der Prognose (Story 013, GDD prognose.md Regel 12, ADR-0006 §2): Nimmt der Kern einen bestätigten Kandidaten an
## und hat die Maßnahme einen eigenen Nachweis, rechnen dessen Kandidaten-Fork und der Basis-Fork weiter bis zum Horizont,
## unter der Eingriffs-ID der Annahme. Der Abschluss misst an den Messpunkten des Laufs, aus dem er entstand (Kopie bei
## der Annahme), und hängt jeden Messpunkt an den Eintrag der [PrognoseAblage]. Er rechnet nur in der Scheibe, die der
## [PrognoseRechnerVerbund] ihm zuteilt, vor dem sichtbaren Lauf. Zustände: Läuft, Abgelegt vollständig (alle Messpunkte),
## Abgelegt unvollständig (Pausiert, Rückfall, Stillstand; die Messpunkte bis dahin bleiben). Ein beendeter Abschluss gibt
## seine Forks frei, löst den Verweis auf die Prognose und meldet sich bei ihr ab. Die Ablage liest er stets über
## [method Prognose.ablage], damit [method Prognose.ablage_ersetzen] auch für laufende Abschlüsse gilt. Er schreibt nie in Log, Journal oder Ereignisstrom.
class_name PrognoseAbschluss
extends RechenPlaner.PrognoseRechner

## Zustand „Läuft“.
const LAEUFT: StringName = &"laeuft"
## Zustand „Abgelegt vollständig“.
const ABGELEGT_VOLLSTAENDIG: StringName = &"abgelegt_vollstaendig"
## Zustand „Abgelegt unvollständig“.
const ABGELEGT_UNVOLLSTAENDIG: StringName = &"abgelegt_unvollstaendig"

## Eingriffs-ID der angenommenen Maßnahme.
var eingriffs_id: int = 0

var _prognose: Prognose
var _basis: KernFork
var _kandidat: KernFork
var _basis_quelle: PrognoseWertQuelle
var _kandidat_quelle: PrognoseWertQuelle
var _start_s: int = 0
var _messpunkte_s: Array[int] = []
var _stufe_klein_pm: int = 0
var _stufe_mittel_pm: int = 0
var _stufe_gross_pm: int = 0
var _bk_min: int = 0
var _stufen: Array[int] = []
var _erreicht: int = 0
var _zustand: StringName = LAEUFT
var _fehler: Fehlerzaehler = Fehlerzaehler.new()


## Legt den Ablage-Eintrag zu [param eingriffs_id] an und überträgt die Messpunkte, die Kandidat [param index] des Laufs
## [param lauf] schon erreicht hat (Ablage-Sicht von „Messpunkte bis zum Bestätigen“). [param art_nummer] ist die Nummer der
## Kommandoart. Gibt falsch zurück, wenn die Ablage den Eintrag nicht anlegt (doppelte oder nicht kodierbare ID).
static func eintrag_aus_lauf(ablage: PrognoseAblage, lauf: Prognose.Lauf, index: int, eingriffs_id_: int,
		art_nummer: int, eigener_nachweis: bool) -> bool:
	if not ablage.anlegen(eingriffs_id_, art_nummer, eigener_nachweis):
		return false
	var stufen: Array[int] = []
	for j: int in lauf.erreicht:
		stufen.append(lauf.stufen[index][j] as int)
		var lohnt: PrognoseLohntAb.Ergebnis = PrognoseLohntAb.rechnen(stufen, lauf.messpunkte_s)
		ablage.messpunkt_anfuegen(eingriffs_id_, lauf.deltas[index][j] as int, lauf.erl_basis[j],
				lauf.stufen[index][j] as int, lohnt.messpunkt_idx)
	if lauf.ungueltig:
		ablage.ungueltig_setzen(eingriffs_id_, true)
	return true


## Baut den Abschluss aus Basis-Fork und Kandidaten-Fork [param index] des Laufs [param lauf]; der Eintrag der Ablage muss
## schon liegen ([method eintrag_aus_lauf]). Die Forks gehen in den Besitz des Abschlusses über; die Wert-Quellen des Laufs
## (falls schon gebaut) werden übernommen.
static func aus_lauf(prognose: Prognose, lauf: Prognose.Lauf, index: int, eingriffs_id_: int) -> PrognoseAbschluss:
	var a: PrognoseAbschluss = PrognoseAbschluss.new()
	a.eingriffs_id = eingriffs_id_
	a._prognose = prognose
	a._basis = lauf.fork
	a._kandidat = lauf.kandidaten_forks[index]
	a._basis_quelle = lauf.basis_quelle
	if index < lauf.kandidaten_quellen.size():
		a._kandidat_quelle = lauf.kandidaten_quellen[index]
	a._start_s = lauf.start_s
	a._messpunkte_s = lauf.messpunkte_s.duplicate()
	a._stufe_klein_pm = lauf.stufe_klein_pm
	a._stufe_mittel_pm = lauf.stufe_mittel_pm
	a._stufe_gross_pm = lauf.stufe_gross_pm
	a._bk_min = lauf.bk_min
	a._erreicht = lauf.erreicht
	for j: int in lauf.erreicht:
		a._stufen.append(lauf.stufen[index][j] as int)
	if lauf.ungueltig:
		# Der Lauf stand an einem ungültigen Messpunkt: Der Abschluss misst dort nicht weiter (Eintrag trägt „ungültig“).
		a._enden(ABGELEGT_UNVOLLSTAENDIG)
	elif a._erreicht >= a._messpunkte_s.size():
		a._enden(ABGELEGT_VOLLSTAENDIG)
	return a


## Wahr, wenn der Abschluss zu [param prognose] gehört und noch an ihr hängt (nach dem Ende gilt das nicht mehr).
func gehoert_zu(prognose: Prognose) -> bool:
	return _prognose != null and _prognose == prognose


## Der Zustand: [constant LAEUFT], [constant ABGELEGT_VOLLSTAENDIG] oder [constant ABGELEGT_UNVOLLSTAENDIG].
func zustand() -> StringName:
	return _zustand


## Zahl der erreichten Messpunkte.
func erreicht() -> int:
	return _erreicht


## Zahl der lebenden Forks des Abschlusses (2 solange er läuft, danach 0).
func forks() -> int:
	return (1 if _basis != null else 0) + (1 if _kandidat != null else 0)


## Wahr, solange der Abschluss läuft.
func hat_arbeit() -> bool:
	return _zustand == LAEUFT


## Beendet den Abschluss als „Abgelegt unvollständig“ (Pausiert, Rückfall, Überlauf von `abschluesse_max`); die Messpunkte
## bis dahin bleiben in der Ablage. Wiederholt rufbar und ohne Wirkung nach dem Ende.
func verwerfen() -> void:
	_enden(ABGELEGT_UNVOLLSTAENDIG)


## Rechnet Scheiben, bis das Budget verbraucht ist oder der Abschluss endet. Gibt die verbrauchten Mikrosekunden zurück; das
## Budget wird höchstens um eine Scheibe überschritten.
func rechnen(budget_us: int) -> int:
	# Die Prognose lokal halten: Endet der Abschluss im Schritt, löst er seinen Verweis (kein Zyklus).
	var prognose: Prognose = _prognose
	if prognose == null:
		return 0
	var anfang_us: int = prognose.uhr_us()
	var verbraucht_us: int = 0
	while hat_arbeit() and verbraucht_us < budget_us:
		_schritt()
		verbraucht_us = maxi(0, prognose.uhr_us() - anfang_us)
	return verbraucht_us


# Rechnet den Fork, der am weitesten zurückliegt, höchstens eine Scheibe, nie über den nächsten Messpunkt; stehen beide am
# Messpunkt, wird gemessen.
func _schritt() -> void:
	var ziel_s: int = _start_s + _messpunkte_s[_erreicht]
	var zurueck: KernFork = null
	for fork: KernFork in [_basis, _kandidat]:
		if fork.spielzeit_s() < ziel_s and (zurueck == null or fork.spielzeit_s() < zurueck.spielzeit_s()):
			zurueck = fork
	if zurueck == null:
		_messen()
		return
	var vorher_s: int = zurueck.spielzeit_s()
	zurueck.bis(mini(ziel_s, vorher_s + _prognose.scheibe_s))
	if zurueck.spielzeit_s() <= vorher_s:
		# Kein Fortschritt (zum Beispiel am Halt): Der Abschluss endet unvollständig, statt ewig zu laufen.
		_enden(ABGELEGT_UNVOLLSTAENDIG)


# Misst am erreichten Messpunkt und hängt ihn an den Eintrag der Ablage; nach dem letzten Messpunkt endet der Abschluss.
func _messen() -> void:
	var m: int = _messpunkte_s[_erreicht]
	# Die Quellen baut der Lauf in der Startsekunde (Prognose._lauf_anlegen); jetzt stünden die Forks schon darüber und die
	# Quelle läse den Startwert nie. Fehlt eine, endet der Abschluss unvollständig, statt falsch zu messen.
	if _basis_quelle == null or _kandidat_quelle == null:
		_enden(ABGELEGT_UNVOLLSTAENDIG)
		return
	# Ungültiger Wert (gesättigte Summe): Dieser und alle späteren Messpunkte gelten als nicht erreicht; der Eintrag trägt
	# „ungültig“ und endet „Abgelegt unvollständig“ (die Stufe bleibt die des letzten gültigen Messpunkts).
	if not PrognoseMessung.messpunkt_gueltig(_kandidat_quelle, _basis_quelle, _start_s, m):
		_prognose.ablage().ungueltig_setzen(eingriffs_id, true)
		_enden(ABGELEGT_UNVOLLSTAENDIG)
		return
	var erl_basis: int = PrognoseMessung.erl(_basis_quelle, _start_s, m)
	var bezug: int = PrognoseMessung.basis_m(m, erl_basis, _bk_min, _fehler)
	var delta: int = PrognoseMessung.delta(_kandidat_quelle, _basis_quelle, _start_s, m)
	var stufe: int = PrognoseStufe.stufe_idx(delta, bezug, _stufe_klein_pm, _stufe_mittel_pm, _stufe_gross_pm)
	_stufen.append(stufe)
	_erreicht += 1
	var lohnt: PrognoseLohntAb.Ergebnis = PrognoseLohntAb.rechnen(_stufen, _messpunkte_s)
	_prognose.ablage().messpunkt_anfuegen(eingriffs_id, delta, erl_basis, stufe, lohnt.messpunkt_idx)
	if _erreicht >= _messpunkte_s.size():
		_enden(ABGELEGT_VOLLSTAENDIG)


# Setzt den Endzustand, gibt die Forks frei und meldet den Abschluss ab. Nach dem ersten Ende ohne Wirkung.
func _enden(endzustand: StringName) -> void:
	if _zustand != LAEUFT:
		return
	_zustand = endzustand
	var prognose: Prognose = _prognose
	prognose.ablage().vollstaendig_setzen(eingriffs_id, endzustand == ABGELEGT_VOLLSTAENDIG)
	_basis = null
	_kandidat = null
	_basis_quelle = null
	_kandidat_quelle = null
	# Den Verweis auf die Prognose lösen: Die Prognose hält den Abschluss, der Abschluss sie nicht länger (RefCounted-Zyklus).
	_prognose = null
	prognose.abschluss_beendet(self)
