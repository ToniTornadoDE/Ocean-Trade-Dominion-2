## Kommando-Schnittstelle des Kerns (GDD Regeln 11 bis 14, ADR-0001 Entscheidung 2, ADR-0005 §4).
##
## Spieler und KI senden über dieselbe Schnittstelle. [method kommando_pruefen] ist ohne Wirkung:
## kein Zähler, kein Log, kein Fehlerzähler, nichts wird vorgemerkt oder eingereiht.
## [method kommando_senden] prüft, merkt Log-Index, Eingriffs-ID und IDs neuer Stammobjekte vor,
## trägt sie in eine Kopie des Kommandos ein, reiht diese in Phase 255 ein, erhöht danach die
## Zähler und hängt die Kopie an das [KommandoLog]. Das Kommando des Aufrufers bleibt unverändert.
##
## Prüfreihenfolge (ADR-0005 §4): (1) Kern-Zustand ([code]nicht_live[/code], Story 019), danach der
## offene Journal-Eintrag ([code]wartet_auf_sicherung[/code], Story 027); (2) Grund des
## Zielsystems; (3) [constant GRUND_QUELLE_ERSCHOEPFT]. Ungültige Besitzer, unbekannte Arten
## und erschöpfte Zähler kommen als eigene Gründe, vor (2) bzw. nach (3).
## Zustand (Story 019): Mit einer [KernZustand]-Maschine nimmt der Dienst Spielerkommandos nur in Live
## an, KI-Kommandos in Nachholen und Live; sonst [constant GRUND_NICHT_LIVE] vor jeder Vormerkung. Mit
## Uhr gilt in Live außerdem: Rückstand bis [code]rueckstand_max_s[/code] läuft erst die fälligen
## Ereignisse bis zur Uhr, größerer Rückstand wechselt nach Nachholen und lehnt ab. Ohne Maschine
## (Standard, auch im Fork) gilt keine Zustandsprüfung. Mit Uhr laufen in Live vor jedem Spielerkommando die offenen
## Ereignisse der laufenden Sekunde, auch ohne Rückstand: Der Log-Index gilt ab der Vergabe, danach darf bis zur
## Annahme kein KI-Kommando mehr entstehen.
## Journal (Story 027): Mit einem [JournalWeg] geht ein Spielerkommando nach der Vormerkung in das
## Journal; erst die Bestätigung nimmt es an (einreihen, Zähler, Log). Bis dahin lehnt der Dienst
## jedes weitere Kommando (auch der KI: sonst bekäme es denselben Log-Index) mit [constant GRUND_WARTET] ab, ohne etwas vorzumerken, und läuft
## die fälligen Ereignisse nicht weiter. Scheitert das Schreiben, lautet die Ablehnung
## [constant GRUND_NICHT_GESICHERT] und nichts bleibt vorgemerkt. Kommt die Antwort erst später,
## trägt das Ergebnis von [method kommando_senden] [member PruefErgebnis.offen], und
## [signal kommando_entschieden] liefert das endgültige. KI-Kommandos gehen ohne Journal, warten aber
## auf einen offenen Eintrag.
##
## Nutzdaten-Schlüssel (Text, damit der Wertbaum sie trägt): [constant NUTZ_STAMM_NEU] (Anzahl neuer
## Stammobjekte, vom Sender gesetzt), [constant NUTZ_NEUE_QUELLEN] (vorgemerkte IDs, vom Kern
## gesetzt), [constant NUTZ_EINGRIFF] (Spieler fordert eine Eingriffs-ID an).
class_name KommandoDienst
extends KommandoPort

## Ablehnung: Kommando würde ein Stammobjekt in einem erschöpften Bereich anlegen.
const GRUND_QUELLE_ERSCHOEPFT: StringName = &"quelle_erschoepft"
## Ablehnung: Der Kern-Zustand erlaubt das Kommando nicht (GDD Regel 13).
const GRUND_NICHT_LIVE: StringName = KernZustand.GRUND_NICHT_LIVE
## Ablehnung: Besitzer außerhalb 1 bis 255 (Besitzer 0 ist die Welt).
const GRUND_BESITZER_UNGUELTIG: StringName = &"besitzer_ungueltig"
## Ablehnung: Ein Journal-Eintrag ist offen (Story 027).
const GRUND_WARTET: StringName = JournalWeg.GRUND_WARTET
## Ablehnung: Das Journal-Schreiben scheiterte (Story 027).
const GRUND_NICHT_GESICHERT: StringName = JournalWeg.GRUND_NICHT_GESICHERT
## Ablehnung: Die Journal-Frist lief ab; ob das Kommando gilt, zeigt das Neuladen (Story 028).
const GRUND_SICHERN_HAENGT: StringName = JournalWeg.GRUND_HAENGT
## Ablehnung: Kein System besitzt die Kommandoart.
const GRUND_ART_UNBEKANNT: StringName = &"kommandoart_unbekannt"
## Ablehnung: Eingriffs-ID angefordert, Zähler erschöpft.
const GRUND_EINGRIFF_ERSCHOEPFT: StringName = &"eingriff_erschoepft"
## Ablehnung: Log-Index erschöpft.
const GRUND_LOG_ERSCHOEPFT: StringName = &"log_erschoepft"
## Ablehnung: Der Terminkalender kann das Kommando nicht einreihen.
const GRUND_NICHT_PLANBAR: StringName = &"nicht_planbar"
## Das Kommando war bei der Rückkehr von [method kommando_senden] noch offen (Journal-Antwort
## später); [param ergebnis] ist die Annahme oder die Ablehnung.
signal kommando_entschieden(ergebnis: PruefErgebnis)

## Besitzer des Spielers; seine Stammobjekte liegen in Bereich 0, alle anderen in Bereich 1.
const BESITZER_SPIELER: int = 1
## Nutzdaten: Anzahl neuer Stammobjekte (Ganzzahl, Standard 0).
const NUTZ_STAMM_NEU: String = "stammobjekte_neu"
## Nutzdaten: vom Kern vorgemerkte IDs (Liste von Ganzzahlen).
const NUTZ_NEUE_QUELLEN: String = "neue_quellen"
## Nutzdaten: true, wenn der Spieler eine Eingriffs-ID anfordert.
const NUTZ_EINGRIFF: String = "eingriff_anfordern"

var _lauf: EreignisLauf
var _spielzeit: Spielzeit
var _besitz: Besitz
var _log: KommandoLog
var _fehler: Fehlerzaehler
var _zustand: KernZustand
var _uhr: UhrPort
var _rueckstand_max_s: int
var _journal_weg: JournalWeg
# Vorgemerktes Kommando, das auf die Bestätigung des Journals wartet; null ohne offenen Eintrag.
var _ausstehend: Vormerkung = null
# `func(kommando: Kommando, log_index: int) -> void`, gerufen unmittelbar vor der Annahme.
var _vor_annahme: Callable = Callable()
# Kommandoart -> Fachsystem; nur nachgeschlagen, nie durchlaufen.
var _besitzer_kommando: Dictionary = {}


## [param systeme] in Systemordnung; die übrigen Teile gehören dem Zustand des Aufrufers.
## [param zustand], [param uhr] und [param rueckstand_max_s] ([code]live_rueckstand_max_s[/code],
## Klasse B) schalten die Zustandsprüfung zu; null bedeutet ohne Prüfung (Story 018).
## [param journal] schaltet das Journal vor der Wirkung zu; null bedeutet ohne Journal (Story 027).
func _init(systeme: Array[Fachsystem], lauf: EreignisLauf, spielzeit: Spielzeit, besitz: Besitz,
		log: KommandoLog, fehler: Fehlerzaehler, zustand: KernZustand = null, uhr: UhrPort = null,
		rueckstand_max_s: int = 0, journal: JournalWeg = null) -> void:
	_journal_weg = journal
	if _journal_weg != null:
		_journal_weg.abgeschlossen.connect(_auf_journal_abgeschlossen)
		_journal_weg.haengt_geworden.connect(_auf_journal_haengt)
	_zustand = zustand
	_uhr = uhr
	_rueckstand_max_s = rueckstand_max_s
	_lauf = lauf
	_spielzeit = spielzeit
	_besitz = besitz
	_log = log
	_fehler = fehler
	for system: Fachsystem in systeme:
		for art: StringName in system.kommandoarten():
			if not _besitzer_kommando.has(art):
				_besitzer_kommando[art] = system


## Hängt [param haken] (`func(kommando: Kommando, log_index: int) -> void`) vor die Annahme: Er läuft genau einmal je
## angenommenem Kommando, nach der Bestätigung des Journals und bevor es eingereiht wird. Der [ZwischenstandAblauf] legt
## darin den Zwischenstand an. Bei einer Ablehnung oder einem gescheiterten Sichern läuft er nicht.
func vor_annahme_setzen(haken: Callable) -> void:
	_vor_annahme = haken


## Die Uhr des Dienstes in Sekunden; ohne Uhr die Spielzeit.
func uhr_s() -> int:
	return _uhr.jetzt_s() if _uhr != null else _spielzeit.sekunden()


## Prüft [param kommando] ohne jede Wirkung (Reihenfolge siehe Klassenkopf). Abgelehnt:
## [member PruefErgebnis.grund] nennt den Grund; angenommen: [member PruefErgebnis.angenommen].
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	var zustandsgrund: StringName = _zustandsgrund(kommando)
	if zustandsgrund != &"":
		ergebnis.grund = zustandsgrund
		return ergebnis
	if not Kennungen.besitzer_gueltig(kommando.besitzer) or kommando.besitzer == Kennungen.BESITZER_WELT:
		ergebnis.grund = GRUND_BESITZER_UNGUELTIG
		return ergebnis
	if not _besitzer_kommando.has(kommando.art):
		ergebnis.grund = GRUND_ART_UNBEKANNT
		return ergebnis
	var system: Fachsystem = _besitzer_kommando[kommando.art]
	var vom_system: PruefErgebnis = system.kommando_pruefen(kommando)
	if not vom_system.angenommen:
		ergebnis.grund = vom_system.grund
		return ergebnis
	if _quellen_vormerken(kommando).size() < _stamm_neu(kommando):
		ergebnis.grund = GRUND_QUELLE_ERSCHOEPFT
		return ergebnis
	if _eingriff_angefordert(kommando) and _besitz.eingriff_vormerken() == Kennungen.KEIN_EINGRIFF:
		ergebnis.grund = GRUND_EINGRIFF_ERSCHOEPFT
		return ergebnis
	if _log.erschoepft():
		ergebnis.grund = GRUND_LOG_ERSCHOEPFT
		return ergebnis
	ergebnis.angenommen = true
	return ergebnis


## Prüft und nimmt [param kommando] an: reiht eine Kopie in Phase 255 ein, erhöht die Zähler und
## hängt die Kopie an das Log. Das Ergebnis trägt Log-Index und Eingriffs-ID; bei Ablehnung bleibt
## alles unverändert.
func kommando_senden(kommando: Kommando) -> PruefErgebnis:
	if _journal_weg == null or not _journal_weg.wartet():
		_live_nachfuehren(kommando)
	var ergebnis: PruefErgebnis = kommando_pruefen(kommando)
	if not ergebnis.angenommen:
		return ergebnis
	# Vormerken: nichts am Zähler ändern, alles in eine Kopie eintragen (Regel 11).
	var vormerkung: Vormerkung = Vormerkung.new()
	var kopie: Kommando = KommandoLog.kopiere_kommando(kommando)
	kopie.zeitstempel = _spielzeit.sekunden()
	var quellen: Array[int] = _quellen_vormerken(kommando)
	vormerkung.neu = _stamm_neu(kommando)
	if vormerkung.neu > 0:
		var liste: Array = []
		for i: int in vormerkung.neu:
			liste.append(quellen[i])
		kopie.nutzdaten[NUTZ_NEUE_QUELLEN] = liste
	vormerkung.log_index = _log.naechster_index()
	vormerkung.eingriff_id = Kennungen.KEIN_EINGRIFF
	if _eingriff_angefordert(kommando):
		vormerkung.eingriff_id = _besitz.eingriff_vormerken()
	kopie.eingriff_id = vormerkung.eingriff_id
	vormerkung.kopie = kopie
	if _journal_weg != null and kommando.besitzer == BESITZER_SPIELER:
		_journal_weg.anhaengen(vormerkung.log_index, kopie)
		if _journal_weg.wartet():
			# Antwort steht aus: Annahme erst mit der Bestätigung (Regel 11).
			_ausstehend = vormerkung
			ergebnis.angenommen = false
			ergebnis.offen = true
			return ergebnis
		if not _journal_weg.gesichert():
			ergebnis.angenommen = false
			ergebnis.grund = GRUND_NICHT_GESICHERT
			return ergebnis
	return _annehmen(vormerkung, ergebnis)


## Wiedergabe eines Eintrags aus Journal oder Log: setzt Eingriffs-Zähler und Stammobjekt-Zähler
## auf das Maximum aus ihrem Wert und der im Kommando eingetragenen ID plus 1 und hängt den
## Eintrag unverändert an das Log. Gibt false zurück und ändert nichts, wenn
## [param log_index] nicht der nächste freie Index ist.
func kommando_wiedergeben(kommando: Kommando, log_index: int) -> bool:
	if log_index != _log.naechster_index():
		return false
	if kommando.eingriff_id != Kennungen.KEIN_EINGRIFF:
		_besitz.eingriff_laden(maxi(_besitz.naechster_eingriff(), kommando.eingriff_id + 1))
	var quellen: Variant = kommando.nutzdaten.get(NUTZ_NEUE_QUELLEN, [])
	if quellen is Array:
		for quelle: Variant in (quellen as Array):
			var id: int = int(quelle)
			if not Kennungen.quelle_gueltig(id):
				continue
			var besitzer: int = Kennungen.besitzer_von(id)
			var laufnummer: int = Kennungen.laufnummer_von(id)
			var bereich: int = Kennungen.bereich_von(laufnummer)
			var aktuell: int = _besitz.naechste_laufnummer(besitzer, bereich)
			_besitz.zaehler_laden(besitzer, bereich, maxi(aktuell, laufnummer + 1))
	_log.anhaengen(KommandoLog.kopiere_kommando(kommando))
	return true


# Grund des Kern-Zustands (Prüfschritt 1); &"" wenn erlaubt oder ohne Zustandsmaschine. Ohne Wirkung.
# Nach dem Zustand kommt der offene Journal-Eintrag (jedes Kommando: der Log-Index ist vorgemerkt).
func _zustandsgrund(kommando: Kommando) -> StringName:
	if _zustand != null:
		if kommando.besitzer != BESITZER_SPIELER:
			return &"" if _zustand.ki_erlaubt() else GRUND_NICHT_LIVE
		if not _zustand.spieler_erlaubt():
			return GRUND_NICHT_LIVE
		if _uhr != null:
			var uhr_s: int = _uhr.jetzt_s()
			if not Spielzeit.ist_gueltig(uhr_s) or uhr_s - _spielzeit.sekunden() > _rueckstand_max_s:
				return GRUND_NICHT_LIVE
	if _journal_weg != null and _journal_weg.wartet():
		return GRUND_WARTET
	return &""


# Spielerkommando in Live (GDD Edge Cases „Live, Spielzeit nicht Uhr“): bis zum Grenzwert laufen erst
# die fälligen Ereignisse, darüber fällt der Kern nach Nachholen zurück; die Prüfung lehnt dann ab.
# Auch ohne Rückstand läuft die laufende Sekunde zu Ende: Eine Scheibe kann mitten in ihr geendet haben, und ein offener
# KI-Zug bekäme sonst nach der Vergabe denselben Log-Index wie dieses Kommando (Story 077). Ein Fork hat keine
# Zustandsmaschine und rechnet hier nichts voraus.
func _live_nachfuehren(kommando: Kommando) -> void:
	if _zustand == null or _uhr == null or kommando.besitzer != BESITZER_SPIELER:
		return
	if not _zustand.spieler_erlaubt():
		return
	var uhr_s: int = _uhr.jetzt_s()
	if not Spielzeit.ist_gueltig(uhr_s):
		return
	if uhr_s - _spielzeit.sekunden() > _rueckstand_max_s:
		_zustand.rueckstand_ueberschritten()
	else:
		_lauf.bis(maxi(uhr_s, _spielzeit.sekunden()))


# Annahme (nach der Bestätigung oder ohne Journal): Einreihen zuerst, damit ein Scheitern nichts verbraucht.
func _annehmen(vormerkung: Vormerkung, ergebnis: PruefErgebnis) -> PruefErgebnis:
	var kopie: Kommando = vormerkung.kopie
	if _vor_annahme.is_valid():
		_vor_annahme.call(kopie, vormerkung.log_index)
	if not _lauf.kommando_einreihen(kopie, vormerkung.log_index):
		ergebnis.angenommen = false
		ergebnis.grund = GRUND_NICHT_PLANBAR
		return ergebnis
	if vormerkung.eingriff_id != Kennungen.KEIN_EINGRIFF:
		_besitz.eingriff_vergeben(_fehler)
	for i: int in vormerkung.neu:
		_besitz.stammobjekt_vergeben(kopie.besitzer, _bereich(kopie.besitzer), _fehler)
	_log.anhaengen(kopie)
	ergebnis.angenommen = true
	ergebnis.log_index = vormerkung.log_index
	ergebnis.eingriff_id = vormerkung.eingriff_id
	return ergebnis


# Späte Antwort des Journals: Bestätigung nimmt das Kommando an, Scheitern lässt alle Vormerkungen verfallen.
func _auf_journal_abgeschlossen(gesichert: bool) -> void:
	var vormerkung: Vormerkung = _ausstehend
	if vormerkung == null:
		return
	_ausstehend = null
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	if gesichert:
		ergebnis = _annehmen(vormerkung, ergebnis)
	else:
		ergebnis.grund = GRUND_NICHT_GESICHERT
	kommando_entschieden.emit(ergebnis)


# Frist abgelaufen (Story 028): die Vormerkung verfällt ohne Zähler und Log; das Journal entscheidet beim Laden.
func _auf_journal_haengt() -> void:
	if _ausstehend == null:
		return
	_ausstehend = null
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.grund = GRUND_SICHERN_HAENGT
	kommando_entschieden.emit(ergebnis)


func _bereich(besitzer: int) -> int:
	return Kennungen.BEREICH_SPIELER if besitzer == BESITZER_SPIELER else Kennungen.BEREICH_ANDERE


func _stamm_neu(kommando: Kommando) -> int:
	return maxi(0, int(kommando.nutzdaten.get(NUTZ_STAMM_NEU, 0)))


func _eingriff_angefordert(kommando: Kommando) -> bool:
	return kommando.besitzer == BESITZER_SPIELER and bool(kommando.nutzdaten.get(NUTZ_EINGRIFF, false))


# IDs der neuen Stammobjekte, ohne Zähler zu ändern; kürzer als gefordert, wenn der Bereich nicht reicht.
func _quellen_vormerken(kommando: Kommando) -> Array[int]:
	var quellen: Array[int] = []
	var neu: int = _stamm_neu(kommando)
	if neu == 0:
		return quellen
	var bereich: int = _bereich(kommando.besitzer)
	var laufnummer: int = _besitz.naechste_laufnummer(kommando.besitzer, bereich)
	if laufnummer < 0:
		return quellen
	var letzte: int = Kennungen.letzte_laufnummer(kommando.besitzer, bereich)
	# Reicht der Bereich nicht, gar nicht erst zählen: ein riesiges "stammobjekte_neu" kostet nichts.
	if laufnummer + neu - 1 > letzte:
		return quellen
	for i: int in neu:
		quellen.append(Kennungen.quelle_bilden(kommando.besitzer, laufnummer + i))
	return quellen


# Vormerkung eines Spielerkommandos: alles, was bis zur Annahme nur gemerkt, nicht gezählt ist.
class Vormerkung extends RefCounted:
	var kopie: Kommando
	var log_index: int = -1
	var eingriff_id: int = 0
	var neu: int = 0
