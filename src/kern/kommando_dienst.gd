## Kommando-Schnittstelle des Kerns (GDD Regeln 11 bis 14, ADR-0001 Entscheidung 2, ADR-0005 §4).
##
## Spieler und KI senden über dieselbe Schnittstelle. [method kommando_pruefen] ist ohne Wirkung:
## kein Zähler, kein Log, kein Fehlerzähler, nichts wird vorgemerkt oder eingereiht.
## [method kommando_senden] prüft, merkt Log-Index, Eingriffs-ID und IDs neuer Stammobjekte vor,
## trägt sie in eine Kopie des Kommandos ein, reiht diese in Phase 255 ein, erhöht danach die
## Zähler und hängt die Kopie an das [KommandoLog]. Das Kommando des Aufrufers bleibt unverändert.
##
## Prüfreihenfolge (ADR-0005 §4): (1) Kern-Zustand ([code]nicht_live[/code], Story 019; Story 027:
## [code]wartet_auf_sicherung[/code] fehlt noch); (2) Grund des
## Zielsystems; (3) [constant GRUND_QUELLE_ERSCHOEPFT]. Ungültige Besitzer, unbekannte Arten
## und erschöpfte Zähler kommen als eigene Gründe, vor (2) bzw. nach (3).
## Zustand (Story 019): Mit einer [KernZustand]-Maschine nimmt der Dienst Spielerkommandos nur in Live
## an, KI-Kommandos in Nachholen und Live; sonst [constant GRUND_NICHT_LIVE] vor jeder Vormerkung. Mit
## Uhr gilt in Live außerdem: Rückstand bis [code]rueckstand_max_s[/code] läuft erst die fälligen
## Ereignisse bis zur Uhr, größerer Rückstand wechselt nach Nachholen und lehnt ab. Ohne Maschine
## (Standard) gilt keine Zustandsprüfung.
## Das Journal vor der Wirkung ist Story 027: Die Annahme hat dafür die Stelle [method _journal].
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
## Ablehnung: Kein System besitzt die Kommandoart.
const GRUND_ART_UNBEKANNT: StringName = &"kommandoart_unbekannt"
## Ablehnung: Eingriffs-ID angefordert, Zähler erschöpft.
const GRUND_EINGRIFF_ERSCHOEPFT: StringName = &"eingriff_erschoepft"
## Ablehnung: Log-Index erschöpft.
const GRUND_LOG_ERSCHOEPFT: StringName = &"log_erschoepft"
## Ablehnung: Der Terminkalender kann das Kommando nicht einreihen.
const GRUND_NICHT_PLANBAR: StringName = &"nicht_planbar"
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
# Kommandoart -> Fachsystem; nur nachgeschlagen, nie durchlaufen.
var _besitzer_kommando: Dictionary = {}


## [param systeme] in Systemordnung; die übrigen Teile gehören dem Zustand des Aufrufers.
## [param zustand], [param uhr] und [param rueckstand_max_s] ([code]live_rueckstand_max_s[/code],
## Klasse B) schalten die Zustandsprüfung zu; null bedeutet ohne Prüfung (Story 018).
func _init(systeme: Array[Fachsystem], lauf: EreignisLauf, spielzeit: Spielzeit, besitz: Besitz,
		log: KommandoLog, fehler: Fehlerzaehler, zustand: KernZustand = null, uhr: UhrPort = null,
		rueckstand_max_s: int = 0) -> void:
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
	_live_nachfuehren(kommando)
	var ergebnis: PruefErgebnis = kommando_pruefen(kommando)
	if not ergebnis.angenommen:
		return ergebnis
	# Vormerken: nichts am Zähler ändern, alles in eine Kopie eintragen (Regel 11).
	var kopie: Kommando = KommandoLog.kopiere_kommando(kommando)
	kopie.zeitstempel = _spielzeit.sekunden()
	var quellen: Array[int] = _quellen_vormerken(kommando)
	var neu: int = _stamm_neu(kommando)
	if neu > 0:
		var liste: Array = []
		for i: int in neu:
			liste.append(quellen[i])
		kopie.nutzdaten[NUTZ_NEUE_QUELLEN] = liste
	var log_index: int = _log.naechster_index()
	var eingriff_id: int = Kennungen.KEIN_EINGRIFF
	if _eingriff_angefordert(kommando):
		eingriff_id = _besitz.eingriff_vormerken()
	kopie.eingriff_id = eingriff_id
	_journal(kopie, log_index)
	# Annahme: Einreihen zuerst, damit ein Scheitern nichts verbraucht.
	if not _lauf.kommando_einreihen(kopie, log_index):
		ergebnis.angenommen = false
		ergebnis.grund = GRUND_NICHT_PLANBAR
		return ergebnis
	if eingriff_id != Kennungen.KEIN_EINGRIFF:
		_besitz.eingriff_vergeben(_fehler)
	for i: int in neu:
		_besitz.stammobjekt_vergeben(kopie.besitzer, _bereich(kopie.besitzer), _fehler)
	_log.anhaengen(kopie)
	ergebnis.log_index = log_index
	ergebnis.eingriff_id = eingriff_id
	return ergebnis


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
func _zustandsgrund(kommando: Kommando) -> StringName:
	if _zustand == null:
		return &""
	if kommando.besitzer != BESITZER_SPIELER:
		return &"" if _zustand.ki_erlaubt() else GRUND_NICHT_LIVE
	if not _zustand.spieler_erlaubt():
		return GRUND_NICHT_LIVE
	if _uhr != null:
		var uhr_s: int = _uhr.jetzt_s()
		if not Spielzeit.ist_gueltig(uhr_s) or uhr_s - _spielzeit.sekunden() > _rueckstand_max_s:
			return GRUND_NICHT_LIVE
	return &""


# Spielerkommando in Live (GDD Edge Cases „Live, Spielzeit nicht Uhr“): bis zum Grenzwert laufen erst
# die fälligen Ereignisse, darüber fällt der Kern nach Nachholen zurück; die Prüfung lehnt dann ab.
func _live_nachfuehren(kommando: Kommando) -> void:
	if _zustand == null or _uhr == null or kommando.besitzer != BESITZER_SPIELER:
		return
	if not _zustand.spieler_erlaubt():
		return
	var uhr_s: int = _uhr.jetzt_s()
	if not Spielzeit.ist_gueltig(uhr_s):
		return
	var rueckstand: int = uhr_s - _spielzeit.sekunden()
	if rueckstand > _rueckstand_max_s:
		_zustand.rueckstand_ueberschritten()
	elif rueckstand > 0:
		_lauf.bis(uhr_s)


# Platz für das Journal vor der Wirkung (Story 027); bis dahin ohne Wirkung.
func _journal(_kopie: Kommando, _log_index: int) -> void:
	return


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
