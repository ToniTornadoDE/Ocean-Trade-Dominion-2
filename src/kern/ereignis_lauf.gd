## Terminkalender-Lauf des Kerns (GDD Regeln 4 bis 6, Edge Case „Höchstzahl an Ereignissen
## je Spielsekunde“, ADR-0001 Entscheidung 1).
##
## Der Lauf arbeitet die [EreignisWarteschlange] in Schlüsselreihenfolge ab. Der Zustand ändert
## sich nur durch Ereignisse und Kommandos; dazwischen geschieht nichts. Die Spielzeit steht
## beim Abarbeiten auf der Sekunde des Eintrags, bei einer leeren Warteschlange springt sie zur
## Zielzeit (nie rückwärts, nie auf eine andere Zeit als Ereigniszeit oder Zielzeit).
##
## Je Spielsekunde laufen höchstens [code]max_je_sekunde[/code] Ereignisse (Klasse A, kommt
## aus den Regeldaten; hier steht keine Konstante). Ein überzähliges Ereignis wandert mit
## unveränderter Phase, Quelle und Nummer nach t + 1; der Fehlerzähler steigt je Verschiebung
## um 1. Es wandern die in Schlüsselreihenfolge letzten. Kommandos (Phase 255) zählen nicht mit,
## laufen als Letztes ihrer Sekunde, und ihre Folgeereignisse liegen frühestens bei t + 1,
## weil die Warteschlange keinen Schlüssel kleiner oder gleich dem laufenden plant.
##
## Folgeplan: Nach jedem Ereignis und jedem angewendeten Kommando reiht der Lauf die Einträge aus
## `geplante_ereignisse()` aller angemeldeten Systeme ein (Story 056 und 058, ADR-0005 §1).
##
## Der Sekundenzähler ([method sekunde_zaehler], [method ereignisse_in_sekunde]) gehört zum
## Zustand. Seinen Abschnitt in Spielstand und Prüfsumme legt eine spätere Story an.
class_name EreignisLauf
extends RefCounted

## Quelle eines Journal-Kommandos unter geänderten Regeldaten: nach allen Kommandos mit Quelle 0.
const QUELLE_JOURNAL: int = 1
## Ergebnis von [method schritt]: kein fälliger Eintrag.
const SCHRITT_NICHTS: int = -1
## Ergebnis von [method schritt]: ein Eintrag wurde verschoben oder verworfen, kein Ereignis lief.
const SCHRITT_VERSCHOBEN: int = 0
## Ergebnis von [method schritt]: ein Ereignis oder Kommando lief.
const SCHRITT_GELAUFEN: int = 1
## Obergrenze der Diagnosemeldungen `folgeplan_verlegung_verworfen` je Lauf (Story 064). Danach schweigt der Lauf,
## damit Speicher und Meldeliste im Testbau nicht ohne Grenze wachsen.
const DIAGNOSE_MAX: int = 256

var _schlange: EreignisWarteschlange
var _spielzeit: Spielzeit
var _fehler: Fehlerzaehler
var _systeme: Array[Fachsystem] = []
var _max_je_sekunde: int
# Ereignisart -> Fachsystem, nur nachgeschlagen, nie durchlaufen.
var _besitzer_ereignis: Dictionary = {}
# Kommandoart -> Fachsystem.
var _besitzer_kommando: Dictionary = {}
# Log-Index -> Kommando; die Warteschlange trägt nur den Schlüssel mit dem Log-Index als Nummer.
var _kommandos: Dictionary = {}
# Sekunde, auf die sich der Zähler bezieht, und Zahl der darin gelaufenen Ereignisse.
var _zaehl_sekunde: int = -1
var _zaehl_anzahl: int = 0
# Ereignisstrom des Hauptverlaufs; null bei Forks und im Lauf ohne Strom.
var _strom: Ereignisstrom = null
# Ring der Logbuch-Zusammenfassungen (ADR-0007 §3a); nur im Hauptverlauf, null bei Forks.
var _zusammenfassungen: LogbuchZusammenfassungen = null
# Kostensonde des Messbaus (Story 047); null im Spielerbetrieb, im Testbau und bei Forks.
var _sonde: EreignisKostenSonde = null
# Haken nach jedem gelaufenen Kommando (Story 052); ungültig im Lauf ohne Nachweis und bei Forks.
var _kommando_haken: Callable = Callable()
# Vorprüfung eines Journal-Kommandos zum Zeitpunkt seines Laufs (Story 054, AC-B14); ungültig im Lauf ohne sie.
var _journal_pruefung: Callable = Callable()
# Schlüssel der Systeme, deren nächstes Ereignis gleicher Art und Quelle der Lauf nach jedem Ereignis einreiht
# (fracht/026 AC-B2); leer im Lauf ohne Folgeplan. Der Kern setzt es, ein Fork erbt es.
var _folgeplan: Array[StringName] = []
var _phasen: Dictionary = {}
var _phase_fehlt: Callable = Callable()
# Diagnose des Testbaus (Story 064); ungültig im Spieler- und Messbau.
var _verlegung_diagnose: Callable = Callable()
# Schon gemeldete Verlegungen (Identität und Plan-Zeit), damit ein stehender Eintrag nur einmal gemeldet wird.
# Wächst höchstens bis [constant DIAGNOSE_MAX]; lebt so lang wie dieser Lauf.
var _verlegung_gemeldet: Dictionary = {}
# Wahr im Lauf eines Forks (Story 064): Die Meldung trägt dann den Zusatz `fork`.
var _ist_fork: bool = false


## [param systeme] in Systemordnung (für den Hook nach jedem Aufruf); [param max_je_sekunde]
## ist [code]ereignisse_je_sekunde_max[/code] aus den Regeldaten, mindestens 1 (kleinere Werte
## gelten als 1). Spielzeit, Warteschlange und Fehlerzähler gehören dem Aufrufer (dem Zustand).
func _init(schlange: EreignisWarteschlange, spielzeit: Spielzeit, fehler: Fehlerzaehler,
		systeme: Array[Fachsystem], max_je_sekunde: int) -> void:
	_schlange = schlange
	_spielzeit = spielzeit
	_fehler = fehler
	_systeme = systeme.duplicate()
	_max_je_sekunde = maxi(1, max_je_sekunde)
	for system: Fachsystem in _systeme:
		for art: StringName in system.ereignisarten():
			if not _besitzer_ereignis.has(art):
				_besitzer_ereignis[art] = system
		for art: StringName in system.kommandoarten():
			if not _besitzer_kommando.has(art):
				_besitzer_kommando[art] = system


## Setzt die Schlüssel der Systeme mit Folgeplan: Nach jedem Ereignis und jedem angewendeten Kommando reiht der
## Lauf jeden Eintrag aus `geplante_ereignisse()` aller solchen Systeme ein (in Systemordnung, auch wenn ein anderes
## System als der Besitzer des Ereignisses neu geplant hat; Story 058), dessen Identität `(art, quelle, nummer)` nicht in der
## Warteschlange steht und dessen Schlüssel über dem des laufenden liegt
## (Story 056, ADR-0005 §1). Die Phase kommt je Art aus [method phasen_setzen]. Das System liefert alle künftig
## geplanten Einträge, die Identität ist je System eindeutig.
func folgeplan_setzen(schluessel: Array[StringName]) -> void:
	_folgeplan = schluessel.duplicate()


## Setzt die Tabelle Art auf Phase für den Folgeplan (vom Kern, aus den Regeldaten). Fehlt die Phase einer Art,
## ruft der Lauf [param fehlt] mit `(art: StringName, quelle: int)` und reiht den Eintrag nicht ein; ohne
## [param fehlt] steigt E um 1. Ein [method duplizieren]ter Lauf erbt die Tabelle, aber nicht [param fehlt].
func phasen_setzen(phasen: Dictionary, fehlt: Callable = Callable()) -> void:
	_phasen = phasen.duplicate()
	_phase_fehlt = fehlt


## Hängt den Ereignisstrom des Hauptverlaufs an (Regel 24): Jedes gelaufene Ereignis und jedes
## gelaufene Kommando geht danach an den Strom, der selbst filtert. Ein Lauf ohne Strom, etwa der
## eines Forks, schreibt nie hinein.
func strom_setzen(strom: Ereignisstrom) -> void:
	_strom = strom


## Hängt den Ring der Logbuch-Zusammenfassungen des Hauptverlaufs an (ADR-0007 §3a, zeitraffer/018): Nach jedem
## gelaufenen Ereignis und Kommando füllt der Lauf ihn an derselben Stelle wie den Strom, aber unabhängig von Strom,
## Abnehmer und Puffer. Bei einem Ereignis, das in den Ring gehört, fragt er vorher den Hook
## [method Fachsystem.logbuch_werte] des besitzenden Systems ab. Ein [method duplizieren]ter Lauf (Fork) erbt den Ring
## nicht; [param ring] null schaltet das Füllen ab.
## [codeblock]
## lauf.zusammenfassungen_setzen(LogbuchZusammenfassungen.new(ids, nummern, 256))
## [/codeblock]
func zusammenfassungen_setzen(ring: LogbuchZusammenfassungen) -> void:
	_zusammenfassungen = ring


## Hängt die Kostensonde des Messbaus an (Story 047). Ohne Sonde, mit ausgeschaltetem Messbau und
## in einem Fork liest der Lauf die Uhr nie. Die Sonde ändert keinen Zustand.
func sonde_setzen(sonde: EreignisKostenSonde) -> void:
	_sonde = sonde


## Hängt die Diagnose `folgeplan_verlegung_verworfen` an (Story 064, ADR-0005 §1 Nachtrag 2026-12-16): Nur der Testbau
## setzt sie. Der Rückruf wird gerufen, wenn ein Folgeplan-Eintrag eine Identität trägt,
## die schon in der Schlange steht, und seine Zeit von der geplanten Zeit des eingereihten Eintrags abweicht (der
## Kern verwirft ihn, die neue Zeit geht verloren). Eine Verschiebung durch die Höchstzahl je Sekunde zählt nicht
## als Abweichung; Einträge mit unbekannter geplanter Zeit (aus dem Zustand geladen) bleiben außen vor. Die Diagnose
## ändert weder E noch Schlange noch Prüfsumme. Ohne gültigen Rückruf gibt es keinen Vergleich.
## Der Rückruf hat die Form `diagnose(art: StringName, quelle: int, fork: bool)`. Jede Verlegung (Identität und
## Zeit des Plan-Eintrags) wird je Lauf nur einmal gemeldet, höchstens [constant DIAGNOSE_MAX] Meldungen. Ein
## [method duplizieren]ter Lauf (Fork) erbt den Rückruf und meldet mit `fork` gleich wahr; sein Meldungsgedächtnis
## beginnt leer.
func verlegung_diagnose_setzen(diagnose: Callable) -> void:
	_verlegung_diagnose = diagnose


## Hängt den Haken an, den der Lauf nach der Wirkung jedes gelaufenen Kommandos ruft (Story 052, ADR-0001
## Nachweis-Schritt 5): `haken(kommando: Kommando, log_index: int, zeit_s: int, wirkung: Wirkung)`. Der Haken
## gilt für Live und Wiedergabe, weil beide Wege Kommandos hier ausführen. Ein [method duplizieren]ter Lauf
## (Fork) erbt ihn nicht.
func kommando_haken_setzen(haken: Callable) -> void:
	_kommando_haken = haken


## Hängt die Vorprüfung für Journal-Kommandos an (Story 054, AC-B14):
## `pruefung(kommando: Kommando, log_index: int) -> bool`. Der Lauf ruft sie unmittelbar vor der Wirkung jedes
## Kommandos mit [constant QUELLE_JOURNAL]. Bei false wirkt das Kommando nicht: Der Lauf setzt
## [member Kommando.verworfen] am Kommando (der Aufrufer trägt es im Log nach), erhöht E nicht und ruft den
## Haken nach der Wirkung nicht. Die Prüfung ist die Stelle, an der ein Verwurf dem Nachweis gemeldet wird.
## Ein [method duplizieren]ter Lauf erbt sie nicht.
func journal_pruefung_setzen(pruefung: Callable) -> void:
	_journal_pruefung = pruefung


## Plant ein Ereignis; Regeln wie [method EreignisWarteschlange.planen]. Gibt false zurück
## und erhöht E, wenn es nicht geplant wird.
func ereignis_planen(ereignis: Ereignis, phase: int) -> bool:
	return _schlange.planen(ereignis, phase, _fehler)


## Reiht ein bereits angenommenes Kommando in seiner Sekunde ein (Phase 255, Quelle 0, Nummer =
## [param log_index]). Mit [param journal] trägt es [constant QUELLE_JOURNAL] und läuft dadurch nach jedem
## Kommando derselben Sekunde mit Quelle 0, auch nach einem mit höherem Log-Index (Story 041 AC-69, nur beim
## Einspielen unter geänderten Regeldaten; ADR-0001 nennt sonst Quelle 0 für alle Kommandos). Annahme und Log sind Story 018.
## Ein Kommando trägt seine Quelle selbst ([member Kommando.quelle]); [param journal] setzt sie auf
## [constant QUELLE_JOURNAL], und das Log führt sie weiter, sodass ein Replay aus dem Log dieselbe Reihenfolge
## einhält (Story 054, AC-B16). Gibt false zurück und erhöht E, wenn
## keine Kommandoart eines Systems passt, der Index schon belegt ist oder der Schlüssel nicht
## planbar ist.
func kommando_einreihen(kommando: Kommando, log_index: int, journal: bool = false) -> bool:
	if not _besitzer_kommando.has(kommando.art) or _kommandos.has(log_index):
		_fehler.erhoehen()
		return false
	if journal:
		kommando.quelle = QUELLE_JOURNAL
	var ereignis: Ereignis = Ereignis.new()
	ereignis.zeit = kommando.zeitstempel
	ereignis.art = kommando.art
	ereignis.quelle = kommando.quelle
	ereignis.nummer = log_index
	if not _schlange.planen(ereignis, EreignisSchluessel.PHASE_KOMMANDO, _fehler):
		return false
	_kommandos[log_index] = kommando
	return true


## Das Kommando, das für den Eintrag mit der Nummer [param log_index] noch wartet; null ohne.
func wartendes_kommando(log_index: int) -> Kommando:
	return _kommandos.get(log_index) as Kommando


## Legt das Kommando für den schon geplanten Eintrag mit der Nummer [param log_index] bereit, ohne ihn erneut einzureihen
## (Fork aus einem geladenen Zwischenstand: die Warteschlange stammt aus dem Datensatz, ADR-0015 Lücke 4).
func kommando_bereithalten(kommando: Kommando, log_index: int) -> void:
	_kommandos[log_index] = kommando


## Sekunde, auf die sich [method ereignisse_in_sekunde] bezieht; −1 vor dem ersten Lauf.
func sekunde_zaehler() -> int:
	return _zaehl_sekunde


## Zahl der Ereignisse (ohne Kommandos), die in [method sekunde_zaehler] gelaufen sind.
func ereignisse_in_sekunde() -> int:
	return _zaehl_anzahl


## Arbeitet alle Einträge mit Zeit bis einschließlich [param zielzeit_s] ab und rückt danach die
## Spielzeit auf die Zielzeit vor (nie rückwärts). Gibt die Zahl der gelaufenen Ereignisse und
## Kommandos zurück; verschobene zählen nicht. Eine Sekunde ist abgeschlossen, wenn ihre
## zugelassenen Ereignisse und ihre Kommandos gelaufen sind.
func bis(zielzeit_s: int) -> int:
	var gelaufen: int = 0
	while true:
		var ergebnis: int = schritt(zielzeit_s)
		if ergebnis == SCHRITT_NICHTS:
			break
		gelaufen += ergebnis
	_spielzeit.vorruecken_auf(zielzeit_s)
	return gelaufen


## Arbeitet höchstens einen Eintrag mit Zeit bis einschließlich [param zielzeit_s] ab und lässt
## die Spielzeit sonst unberührt (Story 023: Das Nachholen endet Scheiben zwischen zwei Einträgen).
## Gibt [constant SCHRITT_NICHTS] zurück, wenn kein Eintrag fällig ist, [constant SCHRITT_VERSCHOBEN]
## bei Verschiebung oder Verwurf und [constant SCHRITT_GELAUFEN], wenn ein Ereignis oder Kommando lief.
func schritt(zielzeit_s: int) -> int:
	var vorschau: Ereignis = _schlange.vorschau()
	if vorschau == null or vorschau.zeit > zielzeit_s:
		return SCHRITT_NICHTS
	return 1 if _eintrag_abarbeiten() else 0


# Nimmt den ersten Eintrag; gibt true zurück, wenn er lief, false bei Verschiebung oder Verwurf.
func _eintrag_abarbeiten() -> bool:
	var schluessel: EreignisSchluessel = _schlange.naechster_schluessel()
	var phase: int = schluessel.hoch & 255
	var ereignis: Ereignis = _schlange.entnehmen()
	# Ein Eintrag aus der Vergangenheit läuft in der aktuellen Sekunde.
	var sekunde: int = maxi(ereignis.zeit, _spielzeit.sekunden())
	_spielzeit.vorruecken_auf(sekunde)
	if sekunde != _zaehl_sekunde:
		_zaehl_sekunde = sekunde
		_zaehl_anzahl = 0
	var gelaufen: bool = false
	if phase == EreignisSchluessel.PHASE_KOMMANDO:
		gelaufen = _kommando_ausfuehren(ereignis) != null
	elif _zaehl_anzahl >= _max_je_sekunde:
		_nach_naechster_sekunde_verschieben(ereignis, phase, sekunde)
	else:
		_zaehl_anzahl += 1
		gelaufen = _ereignis_ausfuehren(ereignis, phase)
	_schlange.laufendes_beenden()
	return gelaufen


func _ereignis_ausfuehren(ereignis: Ereignis, phase: int) -> bool:
	if not _besitzer_ereignis.has(ereignis.art):
		_fehler.erhoehen()
		return false
	var system: Fachsystem = _besitzer_ereignis[ereignis.art]
	var start_us: int = _sonde.beginnen() if _sonde != null else EreignisKostenSonde.KEIN_START
	system.ereignis_behandeln(ereignis)
	_folge_einreihen()
	if _strom != null:
		_strom.ereignis_aufnehmen(ereignis)
	if _zusammenfassungen != null and _zusammenfassungen.ereignis_gehoert(ereignis):
		_zusammenfassungen.ereignis_aufnehmen(ereignis, system.logbuch_werte(ereignis))
	_abschluss_melden()
	if _sonde != null:
		_sonde.beenden(ereignis.art, start_us)
	return true


# Reiht nach jedem Ereignis und jedem angewendeten Kommando die Einträge des Folgeplans aller angemeldeten
# Systeme ein, in Systemordnung (ADR-0005 §1, Story 058): Identität nicht in der Schlange, Schlüssel über dem
# des laufenden (das laufende Ereignis selbst fällt damit weg). Verletzte Bedingungen entfallen ohne E (Story 056).
func _folge_einreihen() -> void:
	if _folgeplan.is_empty():
		return
	# Messpunkt des Messbaus (Story 058, AC-8): ohne Sonde oder ohne Messbau keine Uhrlesung.
	var start_us: int = _sonde.einreihen_beginnen() if _sonde != null else EreignisKostenSonde.KEIN_START
	_folge_einreihen_ausfuehren()
	if _sonde != null:
		_sonde.einreihen_beenden(start_us)


func _folge_einreihen_ausfuehren() -> void:
	var laufend: EreignisSchluessel = _schlange.laufender_schluessel()
	for system: Fachsystem in _systeme:
		if _folgeplan.has(system.schluessel()) and system.has_method(&"geplante_ereignisse"):
			_system_einreihen(system, laufend)


# Reiht die Einträge eines Systems ein; [param laufend] ist der Schlüssel des laufenden Ereignisses oder Kommandos.
func _system_einreihen(system: Fachsystem, laufend: EreignisSchluessel) -> void:
	for geplant: Ereignis in system.call(&"geplante_ereignisse") as Array[Ereignis]:
		# Das laufende Ereignis (b) steht nicht mehr in der Schlange; sein Schlüssel ist nicht größer als der
		# laufende (c). Ein späterer Eintrag derselben Identität ist der Folgetermin (Fracht, nummer 0).
		if _schlange.enthaelt(geplant.art, geplant.quelle, geplant.nummer):
			if _verlegung_diagnose.is_valid():
				_verlegung_pruefen(geplant)
			continue
		if not _phasen.has(geplant.art):
			if _phase_fehlt.is_valid():
				_phase_fehlt.call(geplant.art, geplant.quelle)
			else:
				_fehler.erhoehen()
			continue
		var phase: int = _phasen[geplant.art] as int
		var schluessel: EreignisSchluessel = EreignisSchluessel.bilden(
				geplant.zeit, phase, geplant.quelle, geplant.nummer)
		if schluessel != null and laufend != null and EreignisSchluessel.vergleichen(schluessel, laufend) <= 0:
			continue
		_schlange.planen(geplant, phase, _fehler)


# Testbau (Story 064): Meldet einen Folgeplan-Eintrag, der verworfen wird, obwohl seine Zeit von der geplanten Zeit
# des eingereihten Eintrags abweicht. Liest nur; ändert weder E noch Schlange.
func _verlegung_pruefen(geplant: Ereignis) -> void:
	var eingereiht: Ereignis = _schlange.eintrag_zur_identitaet(geplant.art, geplant.quelle, geplant.nummer)
	if eingereiht == null or not eingereiht.geplante_zeit_bekannt():
		return
	if geplant.zeit == eingereiht.geplante_zeit():
		return
	var kennung: String = "%s/%d/%d/%d" % [geplant.art, geplant.quelle, geplant.nummer, geplant.zeit]
	if _verlegung_gemeldet.has(kennung) or _verlegung_gemeldet.size() >= DIAGNOSE_MAX:
		return
	_verlegung_gemeldet[kennung] = true
	_verlegung_diagnose.call(geplant.art, geplant.quelle, _ist_fork)


# Führt ein Kommando aus und gibt dessen Wirkung zurück; ohne Kommando null (E steigt um 1). Ein verworfenes
# Journal-Kommando (Story 054, AC-B14) gibt ebenfalls null zurück, ohne E zu erhöhen. Liefert das Fachsystem
# keine Wirkung, gilt eine leere.
func _kommando_ausfuehren(ereignis: Ereignis) -> Wirkung:
	var kommando: Kommando = _kommandos.get(ereignis.nummer)
	_kommandos.erase(ereignis.nummer)
	if kommando == null:
		_fehler.erhoehen()
		return null
	if kommando.verworfen:
		return null
	if kommando.quelle == QUELLE_JOURNAL and _journal_pruefung.is_valid() \
			and not bool(_journal_pruefung.call(kommando, ereignis.nummer)):
		kommando.verworfen = true
		return null
	var system: Fachsystem = _besitzer_kommando[kommando.art]
	var wirkung: Wirkung = system.kommando_anwenden(kommando)
	if wirkung == null:
		wirkung = Wirkung.new()
	# Vor Strom, Abschluss und Haken: Der Haken sieht die neuen Einträge schon in der Schlange (Story 058, AC-1).
	_folge_einreihen()
	if _strom != null:
		_strom.kommando_aufnehmen(kommando)
	if _zusammenfassungen != null:
		_zusammenfassungen.kommando_aufnehmen(kommando)
	_abschluss_melden()
	if _kommando_haken.is_valid():
		_kommando_haken.call(kommando, ereignis.nummer, _spielzeit.sekunden(), wirkung)
	return wirkung


# Zeit steigt um 1, Phase, Quelle und Nummer bleiben. E steigt je Verschiebung um 1 (zusätzlich
# zu dem, was die Warteschlange bei einem nicht planbaren Ziel selbst zählt).
func _nach_naechster_sekunde_verschieben(ereignis: Ereignis, phase: int, sekunde: int) -> void:
	# Die erste geplante Zeit bleibt über mehrere Verschiebungen erhalten (nur Beobachtung, nie gespeichert).
	if ereignis.geplant_s == Ereignis.NICHT_VERSCHOBEN:
		ereignis.geplant_s = ereignis.zeit
	ereignis.zeit = sekunde + 1
	if _schlange.planen(ereignis, phase, _fehler):
		_fehler.erhoehen()


## Verwirft alle eingereihten Kommandos (Gründung einer neuen Welt, Story 051): Ein Kommando der alten
## Welt wirkt in der neuen nie. Die Warteschlange leert der Aufrufer selbst.
func kommandos_leeren() -> void:
	_kommandos.clear()


func _abschluss_melden() -> void:
	for system: Fachsystem in _systeme:
		system.abschluss_nach_aufruf()


## Unabhängiger Lauf über [param schlange], [param spielzeit], [param fehler] und [param systeme]
## des Forks; übernimmt Zähler und die Kommandos, die noch in der Warteschlange stehen (Story 026).
func duplizieren(schlange: EreignisWarteschlange, spielzeit: Spielzeit, fehler: Fehlerzaehler,
		systeme: Array[Fachsystem]) -> EreignisLauf:
	var kopie: EreignisLauf = EreignisLauf.new(schlange, spielzeit, fehler, systeme, _max_je_sekunde)
	for log_index: Variant in _kommandos:
		kopie._kommandos[log_index] = KommandoLog.kopiere_kommando(_kommandos[log_index] as Kommando)
	kopie._zaehl_sekunde = _zaehl_sekunde
	kopie._zaehl_anzahl = _zaehl_anzahl
	kopie._folgeplan = _folgeplan.duplicate()
	kopie._phasen = _phasen.duplicate()
	kopie._verlegung_diagnose = _verlegung_diagnose
	kopie._ist_fork = true
	return kopie
