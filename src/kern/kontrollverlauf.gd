## Kontrollverlauf nach GDD Regel 17 (ADR-0001 Entscheidung 3 und 4, ADR-0006 §3).
##
## Rechnet auf einem [KernFork], der den Zwischenstand vor dem ersten Eingriff eines Besuchs trägt,
## bis zur [HaltMarke] und lässt dabei genau einen Eingriff weg. Der Fork zieht mit dem Welt-Seed
## (Ersatz-Seed [constant KernFork.KEIN_ERSATZ]). KI-Kommandos entstehen im Fork neu, weil die
## KI-Systeme des Forks auf dessen Port verdrahtet sind; aus dem Log des Hauptverlaufs kommen nur
## Spielerkommandos. In jeder Sekunde laufen zuerst die KI-Kommandos, dann die Spielerkommandos in
## Log-Reihenfolge; jedes sieht die Wirkung der vorigen (AC-21). Der Fork zählt eigene Log-Indizes.
## Ein Spielerkommando, das im Fork ungültig ist,
## wird abgelehnt: E bleibt gleich, die Wirkung fließt in das Ergebnis ein.
##
## Die IDs neuer Stammobjekte eines Spielerkommandos übernimmt er aus dessen Nutzdaten (Regel 16): Der
## Zähler des Forks springt auf sie vor, die IDs weggelassener Kommandos bleiben frei.
##
## Der Kontrollverlauf ruft [method NachweisPort.kontrolle_am_halt] am Halt; der Fork ruft den
## Nachweis nie selbst. Kontrollverläufe laufen nacheinander, nie parallel (Aufruf des Planers).
class_name Kontrollverlauf
extends RefCounted

var _fork: KernFork
var _haupt_log: KommandoLog
var _ohne_eingriff: int
var _nachweis: NachweisPort
var _t_z: int
# Nächster zu prüfender Log-Index des Hauptverlaufs; der Fork-Log trägt alles davor.
var _naechster: int
var _abgelehnt: Array[int] = []
var _angenommen: int = 0
var _fertig: bool = false


## [param fork] trägt den Zwischenstand: Die Zahl seiner Log-Einträge ist der erste Log-Index des
## Hauptverlaufs, der abzuspielen ist. [param haupt_log] ist das Log des Hauptverlaufs (nur gelesen).
## [param ohne_eingriff] ist die Eingriffs-ID des weggelassenen Eingriffs, 0 für den Verlauf ohne
## alle Eingriffe. [param nachweis] darf null sein (Tests ohne Nachweis).
func _init(fork: KernFork, haupt_log: KommandoLog, ohne_eingriff: int, nachweis: NachweisPort) -> void:
	_fork = fork
	_haupt_log = haupt_log
	_ohne_eingriff = ohne_eingriff
	_nachweis = nachweis
	_t_z = fork.spielzeit_s()
	_naechster = fork.log_groesse()


## Der Fork, auf dem der Kontrollverlauf rechnet.
func fork() -> KernFork:
	return _fork


## Rechnet bis [param halt] und ruft danach [method NachweisPort.kontrolle_am_halt] mit dem Register
## des Forks. Form (a) ([code]vor_log_index[/code] -1): alle Spielerkommandos mit Zeit bis [code]t_s[/code].
## Form (b): nur die mit kleinerem Log-Index als [code]vor_log_index[/code]. Gibt false zurück und
## rechnet nicht, wenn der Lauf schon fertig ist oder [code]t_s[/code] vor dem Zwischenstand liegt.
func rechnen(halt: HaltMarke) -> bool:
	if _fertig or halt.t_s < _t_z:
		return false
	_fork.halt_setzen(halt)
	while true:
		var kommando: Kommando = _naechstes_spielerkommando(halt)
		if kommando == null:
			break
		# Zuerst die Sekunde zu Ende, wie live in [method KommandoDienst.kommando_senden]: KI-Kommandos und frühere
		# Spielerkommandos derselben Sekunde wirken, bevor der Fork dieses prüft.
		_fork.bis_mit_kommandos(kommando.zeitstempel)
		_kennungen_uebernehmen(kommando)
		var ergebnis: PruefErgebnis = _fork.kommandos.kommando_senden(kommando)
		if ergebnis.angenommen:
			_angenommen += 1
		else:
			_abgelehnt.append(_naechster)
		_naechster += 1
	_fork.bis_halt()
	_fertig = true
	if _nachweis != null:
		_nachweis.kontrolle_am_halt(_t_z, _ohne_eingriff, halt.t_s, _fork.register)
	return true


## Log-Indizes des Hauptverlaufs, deren Kommando im Kontrollverlauf abgelehnt wurde.
func abgelehnte_indizes() -> Array[int]:
	return _abgelehnt


## Zahl der übernommenen und im Fork angenommenen Spielerkommandos.
func angenommen_anzahl() -> int:
	return _angenommen


## Wahr, wenn [method rechnen] den Halt erreicht und gemeldet hat.
func ist_fertig() -> bool:
	return _fertig


# Nächstes Spielerkommando des Hauptverlaufs im Fenster, ohne den weggelassenen Eingriff; überspringt
# KI-Kommandos (die entstehen im Fork neu). null, wenn keines mehr im Fenster liegt.
func _naechstes_spielerkommando(halt: HaltMarke) -> Kommando:
	while _naechster < _haupt_log.groesse():
		if halt.vor_log_index >= 0 and _naechster >= halt.vor_log_index:
			return null
		var kommando: Kommando = _haupt_log.eintrag(_naechster)
		if kommando.zeitstempel > halt.t_s:
			return null
		if _wird_uebernommen(kommando):
			return KommandoLog.kopiere_kommando(kommando)
		_naechster += 1
	return null


# Übernimmt die IDs der neuen Stammobjekte aus den Nutzdaten des Spielerkommandos (GDD Regel 16): Der
# Zähler des Forks springt auf die erste ID des Kommandos, wenn er dahinter steht, nie zurück. So
# bleiben die IDs weggelassener Kommandos frei, und spätere Kommandos behalten ihre IDs.
func _kennungen_uebernehmen(kommando: Kommando) -> void:
	var quellen: Variant = kommando.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])
	if not (quellen is Array) or (quellen as Array).is_empty():
		return
	var erste: int = int((quellen as Array)[0])
	if not Kennungen.quelle_gueltig(erste):
		return
	var besitzer: int = Kennungen.besitzer_von(erste)
	var laufnummer: int = Kennungen.laufnummer_von(erste)
	var bereich: int = Kennungen.bereich_von(laufnummer)
	var aktuell: int = _fork.besitz().naechste_laufnummer(besitzer, bereich)
	if laufnummer > aktuell:
		_fork.besitz().zaehler_laden(besitzer, bereich, laufnummer)


func _wird_uebernommen(kommando: Kommando) -> bool:
	if kommando.platzhalter or kommando.besitzer != KommandoDienst.BESITZER_SPIELER:
		return false
	if _ohne_eingriff == Kennungen.KEIN_EINGRIFF:
		return kommando.eingriff_id == Kennungen.KEIN_EINGRIFF
	return kommando.eingriff_id != _ohne_eingriff
