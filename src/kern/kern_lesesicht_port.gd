## [LesesichtPort] des Hauptverlaufs (ADR-0005 §7, Nachtrag 2026-12-15).
##
## Liest über den [Kern] und das [LesesichtRegister] des Hauptverlaufs; ändert nichts. [method Kern.lesesicht_port]
## liefert eine neue Instanz je Aufruf, damit Kern und Sicht sich nicht gegenseitig halten.
class_name KernLesesichtPort
extends LesesichtPort

var _kern: Kern
var _register: LesesichtRegister
# Angemeldete Zustandsschlüssel; dieselbe Liste wie im Kern, damit die Anmeldung über Port-Instanzen hinweg gilt.
var _angemeldet: Array[StringName]


## [param kern] liefert Status, Zeit und Snapshot-ID; [param register] Log, Besuchsgrenze und Lesesichten;
## [param angemeldet] ist die Liste der angemeldeten Schlüssel, die der Kern hält (als Verweis, nicht kopiert).
func _init(kern: Kern, register: LesesichtRegister, angemeldet: Array[StringName] = []) -> void:
	_kern = kern
	_register = register
	_angemeldet = angemeldet


## Ersetzt die angemeldeten Schlüssel in der Liste des Kerns ([method LesesichtPort.sichten_anmelden]); doppelte zählen einmal.
func sichten_anmelden(schluessel: Array[StringName]) -> void:
	_angemeldet.clear()
	for k: StringName in schluessel:
		if not _angemeldet.has(k):
			_angemeldet.append(k)


## Neuer Snapshot mit streng steigender ID und der Spielzeit des Kerns. Für jeden angemeldeten Schlüssel baut das Register
## die Lesesicht neu; der Port stempelt sie mit `snapshot_id` und `gueltig_ab_s` des Snapshots, und der Snapshot hält sie.
## Ohne Modul oder Hook bleibt der Schlüssel leer. Das Bauen liest nur: Prüfsumme, Fehlerzähler und Zufallsindex bleiben.
func snapshot() -> Snapshot:
	var s: Snapshot = Snapshot.new()
	s.snapshot_id = _kern.snapshot_id_vergeben()
	s.spielzeit_s = _kern.lesesicht_spielzeit_s()
	for k: StringName in _angemeldet:
		var sicht: Lesesicht = _register.sicht(k)
		if sicht == null:
			continue
		sicht.snapshot_id = s.snapshot_id
		sicht.gueltig_ab_s = s.spielzeit_s
		s.sicht_ablegen(k, sicht)
	return s


## Status des Kerns.
func kern_status() -> KernStatus:
	return _kern.kern_status()


## Kopien der Log-Einträge ab [param ab_index], höchstens [param max_n].
func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
	return _register.log_lesen(ab_index, max_n)


## Kopien der Logbuch-Zusammenfassungen des Hauptverlaufs ab [param ab_folge], höchstens [param max_n] Einträge
## ([method LesesichtPort.zusammenfassungen_lesen]). Liest den Ring des Kerns; ändert nichts.
func zusammenfassungen_lesen(ab_folge: int, max_n: int) -> PackedInt64Array:
	return _kern.logbuch_zusammenfassungen().lesen(ab_folge, max_n)


## Folgenummer hinter dem neuesten Eintrag des Rings ([method LesesichtPort.zusammenfassungen_ende]).
func zusammenfassungen_ende() -> int:
	return _kern.logbuch_zusammenfassungen().ende()


## Zahl der überschriebenen Einträge des Rings ([method LesesichtPort.zusammenfassungen_verworfen]).
func zusammenfassungen_verworfen() -> int:
	return _kern.logbuch_zusammenfassungen().verworfen()


## Log-Index des ersten Eintrags des laufenden Besuchs.
func besuch_log_beginn() -> int:
	return _register.besuch_log_beginn()


## Die Lesesicht der Prognose, gestempelt mit Snapshot-ID und Spielzeit von [param snapshot]; null ohne Prognose.
func prognose_lesen(snapshot: Snapshot) -> Lesesicht:
	if _kern.prognose == null:
		return null
	var sicht: Lesesicht = _kern.prognose.lesesicht()
	if sicht != null:
		sicht.snapshot_id = snapshot.snapshot_id
		sicht.gueltig_ab_s = snapshot.spielzeit_s
	return sicht


## Die Lesesicht des Nachweises, gestempelt mit Snapshot-ID und Spielzeit von [param snapshot]; null ohne angemeldeten Nachweis.
## Der Kern hält den Nachweis nur als Port; die Sicht kommt über den Hook `lesesicht`, den der Nachweis anbietet.
## SCHULD: Die Reflexion auf das private Feld `_nachweis` entfällt, sobald `kern.gd` einen Getter `nachweis_angemeldet()` hat (nach
## Abschluss von simulationskern/071); `kern.gd` war bei dieser Story gesperrt.
func nachweis_lesen(snapshot: Snapshot) -> Lesesicht:
	var port: Variant = _kern.get(&"_nachweis")
	if port == null or not (port as Object).has_method(&"lesesicht"):
		return null
	var sicht: Lesesicht = (port as Object).call(&"lesesicht") as Lesesicht
	if sicht != null:
		sicht.snapshot_id = snapshot.snapshot_id
		sicht.gueltig_ab_s = snapshot.spielzeit_s
		# Die Meldung gehört in dieselbe Sicht (ADR-0007: Lesesichten als einziger Leseweg); der Kern kennt die Sicht des
		# Nachweises nicht und reicht den Wert über deren Setzer, wenn sie ihn anbietet.
		if sicht.has_method(&"verdraengung_setzen"):
			sicht.call(&"verdraengung_setzen", verdraengt_bei_naechstem_eingriff())
		else:
			push_error("KernLesesichtPort.nachweis_lesen: die Sicht hat keinen Setzer verdraengung_setzen")
	return sicht


## `t_z` des Fensters, das der nächste Eingriff verdrängen würde, sonst -1 ([method LesesichtPort.verdraengt_bei_naechstem_eingriff]).
## Liest die [KontrollVerwaltung] des Kerns; -1 ohne sie (vor dem Start).
func verdraengt_bei_naechstem_eingriff() -> int:
	var verwaltung: KontrollVerwaltung = _kern.kontroll_verwaltung()
	if verwaltung == null:
		return -1
	return verwaltung.verdraengt_bei_naechstem_eingriff()
