## Darstellungszustand des Zeitraffers ohne Knoten (GDD `zeitraffer-rueckkehr-logbuch.md`, Regeln 1, 2 und 9, States and
## Transitions, Edge Cases „Kern bleibt in Laden“, „Uhr vor der Spielzeit“, „reduzierte Bewegung im Lauf“,
## „Live → Nachholen im Besuch“; Zeitraffer-Story 004, TR-zeitraffer-001; ADR-0007 §3).
##
## Die Maschine hält nur Darstellungszustand. Das Kern-Signal „Öffnen“ liest sie aus
## [method LesesichtPort.kern_status] ([member KernStatus.oeffnen_seit]); eine Fassade „Besuchsdienst“ gibt es nicht.
## Ein „Öffnen“ ist ein neuer Wert von `oeffnen_seit` ungleich -1 gegenüber dem zuletzt gesehenen. Beim Öffnen gilt
## `abw_s` = Uhr − Spielzeit des geladenen Stands (die Zielzeit des Kerns ist `max(Spielzeit, Uhr)`); Lauf nur bei
## [method ZeitrafferRegeln.hat_lauf] und ohne reduzierte Bewegung, sonst Aufholen (Kern nicht Live) oder Einsetzen
## (Kern Live). Den Snapshot reicht der besitzende Knoten je Bild herein ([method bild]); die Maschine ruft
## [method LesesichtPort.snapshot] nie selbst, damit der Knoten in einem Bild nur aus einem Snapshot liest.
## Den wirksamen Wert „Bewegung reduzieren“ erhält sie über [method bewegung_reduziert_setzen] (Story 012).
##
## Die Übergänge, die andere Stories auslösen (Tipp, Scheibe, Ende, Folge, Halbblatt, Logbuch), stehen als Ereignisse in
## [constant UEBERGAENGE]; ein Ereignis, das im aktuellen Zustand nicht vorgesehen ist, bleibt ohne Wirkung. Das neue
## „Öffnen“ wirkt aus jedem Zustand: Lauf, Halbblatt und Logbuch schließen ohne Übergang, ohne „Ende der Rückkehr“.
class_name ZeitrafferZustand
extends RefCounted

## Wechsel des Darstellungszustands von [param alt] nach [param neu]; nur bei echtem Wechsel.
signal zustand_geaendert(alt: Zustand, neu: Zustand)

## Die Zustände der GDD-Tabelle States and Transitions.
enum Zustand {
	## Nichts von diesem System zu sehen.
	RUHE,
	## Streifen, Karte im Lauf.
	LAUF,
	## Läufer steht, die Scheibe fehlt.
	WARTEN,
	## Gedämpfter Stand mit Fortschrittszeile, kein Streifen.
	AUFHOLEN,
	## Einsetz-Folge der Karte.
	EINSETZEN,
	## Rückkehr-Halbblatt.
	RUECKKEHR,
	## Vollblatt mit Filter.
	LOGBUCH,
}

## Wert von [member KernStatus.oeffnen_seit], wenn kein Öffnen läuft.
const KEIN_OEFFNEN: int = -1
## Kern-Zustand Live ([member KernStatus.zustand]).
const KERN_LIVE: StringName = &"live"
## Kern-Zustand Nachholen ([member KernStatus.zustand]).
const KERN_NACHHOLEN: StringName = &"nachholen"
## Kern-Zustand Laden ([member KernStatus.zustand]).
const KERN_LADEN: StringName = &"laden"
## Kern-Zustand Pausiert ([member KernStatus.zustand]): Tab versteckt (ADR-0003 §6, Zeitraffer-Story 006).
const KERN_PAUSIERT: StringName = &"pausiert"

## Ereignis: die Scheibe zu `t_lauf` fehlt (Story 002).
const E_SCHEIBE_FEHLT: StringName = &"scheibe_fehlt"
## Ereignis: die fehlende Scheibe ist fertig (Story 002).
const E_SCHEIBE_FERTIG: StringName = &"scheibe_fertig"
## Ereignis: Tipp (oder reduzierte Bewegung), solange der Kern nicht Live ist (Story 005).
const E_TIPP_VOR_LIVE: StringName = &"tipp_vor_live"
## Ereignis: Tipp (oder reduzierte Bewegung) bei Kern Live (Story 005).
const E_TIPP_LIVE: StringName = &"tipp_live"
## Ereignis: `t_lauf` hat die Zielzeit erreicht und der Kern ist Live (Story 013).
const E_ENDE: StringName = &"ende"
## Ereignis: `t_lauf` hat die Zielzeit erreicht, der Kern steht aber in Nachholen (Regel 10, AC-12).
const E_ZIEL_VOR_LIVE: StringName = &"ziel_vor_live"
## Ereignis: der Kern meldet Live, während Aufholen läuft.
const E_LIVE: StringName = &"live"
## Ereignis: die Einsetz-Folge der Karte endet (Story 013).
const E_FOLGE_ENDET: StringName = &"folge_endet"
## Ereignis: „Weiter“ oder Wischen nach unten im Halbblatt, Schließen des Logbuchs (Stories 015, 016).
const E_SCHLIESSEN: StringName = &"schliessen"
## Ereignis: Hochziehen des Halbblatts zum Logbuch mit Merker `aus_rueckkehr` (Story 014).
const E_HOCHZIEHEN: StringName = &"hochziehen"
## Ereignis: Ruf „Logbuch öffnen“ der Entscheidungs-Oberfläche (Story 016).
const E_LOGBUCH_OEFFNEN: StringName = &"logbuch_oeffnen"

## Übergangstabelle: Zustand zu {Ereignis: Zielzustand} (GDD States and Transitions). Das „Öffnen“ steht nicht darin,
## weil es aus jedem Zustand wirkt und sein Ziel aus `abw_s`, reduzierter Bewegung und Kern-Zustand folgt.
const UEBERGAENGE: Dictionary = {
	Zustand.RUHE: {
		E_LOGBUCH_OEFFNEN: Zustand.LOGBUCH,
	},
	Zustand.LAUF: {
		E_SCHEIBE_FEHLT: Zustand.WARTEN,
		E_TIPP_VOR_LIVE: Zustand.AUFHOLEN,
		E_TIPP_LIVE: Zustand.EINSETZEN,
		E_ENDE: Zustand.EINSETZEN,
		E_ZIEL_VOR_LIVE: Zustand.AUFHOLEN,
	},
	Zustand.WARTEN: {
		E_SCHEIBE_FERTIG: Zustand.LAUF,
		E_TIPP_VOR_LIVE: Zustand.AUFHOLEN,
		E_TIPP_LIVE: Zustand.EINSETZEN,
	},
	Zustand.AUFHOLEN: {
		E_LIVE: Zustand.EINSETZEN,
	},
	Zustand.EINSETZEN: {
		E_FOLGE_ENDET: Zustand.RUECKKEHR,
		E_TIPP_VOR_LIVE: Zustand.RUECKKEHR,
		E_TIPP_LIVE: Zustand.RUECKKEHR,
	},
	Zustand.RUECKKEHR: {
		E_SCHLIESSEN: Zustand.RUHE,
		E_HOCHZIEHEN: Zustand.LOGBUCH,
	},
	Zustand.LOGBUCH: {
		E_SCHLIESSEN: Zustand.RUHE,
	},
}

## Abwesenheit in s beim letzten ausgewerteten Öffnen; 0 vor dem ersten.
var abw_s: int = 0
## Spielzeit des geladenen Stands in s beim letzten ausgewerteten Öffnen (Beginn von `t_lauf`).
var geladen_s: int = 0
## Zielzeit in s beim letzten ausgewerteten Öffnen: `max(geladen_s, Uhr)`.
var zielzeit_s: int = 0
## true, solange das Logbuch aus dem Halbblatt hochgezogen wurde (nur im Speicher, GDD Regel 14).
var aus_rueckkehr: bool = false

var _lesesicht: LesesichtPort
var _uhr: UhrPort
var _regeln: ZeitrafferRegeln
var _zustand: Zustand = Zustand.RUHE
var _bewegung_reduziert: bool = false
# Zuletzt gesehener Wert von `oeffnen_seit` ungleich -1 (als Kopie; der Kern liefert dieselbe Status-Instanz).
var _zuletzt_gesehen: int = KEIN_OEFFNEN
# Ein Öffnen, das noch nicht ausgewertet ist, weil der Kern in Laden steht.
var _oeffnen_offen: bool = false
# Zuletzt gemeldetes `t_lauf` des laufenden Laufs ([method lauf_stand_melden]); -1, solange in diesem Lauf keins kam.
var _lauf_t_s: int = -1
# Spielzeit vor der Kern-Scheibe dieses Bilds ([method stand_vor_scheibe_setzen]); -1 ohne Meldung.
var _vor_scheibe_s: int = -1
# `t0` für ein Öffnen, das einen Lauf abbricht (letztes `t_lauf`); -1 sonst (Zeitraffer-Story 006).
var _t0_abbruch: int = -1


## [param lesesicht] liefert den Kern-Status, [param uhr] die Wanduhr, [param regeln] `lauf_min_s` (Story 001).
func _init(lesesicht: LesesichtPort, uhr: UhrPort, regeln: ZeitrafferRegeln) -> void:
	_lesesicht = lesesicht
	_uhr = uhr
	_regeln = regeln


## Der aktuelle Darstellungszustand.
func zustand() -> Zustand:
	return _zustand


## true, solange der Kern Pausiert meldet (Tab versteckt; GDD Edge Case „Tab im Lauf versteckt“, Zeitraffer-Story 006).
## Dann ruht die Lauf-Uhr. Die Maschine erfährt Pause und neues „Öffnen“ nur über [method LesesichtPort.kern_status].
func kern_pausiert() -> bool:
	return _lesesicht.kern_status().zustand == KERN_PAUSIERT


## true, solange der Kern in Laden steht. Ein Snapshot aus dieser Zeit zeigt noch nicht den geladenen Stand.
func kern_laedt() -> bool:
	return _lesesicht.kern_status().zustand == KERN_LADEN


## Meldet je Bild im Lauf das gezeigte [param t_lauf_s] (vom Abnehmer, nach der Lauf-Uhr). Bricht ein neues „Öffnen“
## den Lauf ab, beginnt der neue Lauf bei diesem Wert (GDD Edge Case „Tab im Lauf versteckt, nach `besuch_pause_s`“:
## `t0` = letztes `t_lauf`), nicht bei der Spielzeit des Snapshots, die der Kern über die Grenze hinaus gerechnet hat.
func lauf_stand_melden(t_lauf_s: int) -> void:
	_lauf_t_s = t_lauf_s


## Meldet die Spielzeit [param spielzeit_s] vor der Kern-Scheibe des Bilds; -1, wenn es keinen geladenen Stand gab. Im Bild
## des „Öffnens“ rechnet der Kern vor [method bild] schon eine Scheibe; ohne die Meldung begänne `abw_s` (F1) erst danach.
func stand_vor_scheibe_setzen(spielzeit_s: int) -> void:
	_vor_scheibe_s = spielzeit_s


## Ob gerade ein Öffnen auf das Ende von Laden wartet (Edge Case „Kern bleibt in Laden“).
func oeffnen_wartet() -> bool:
	return _oeffnen_offen


## Je Bild mit dem [param snapshot], den der besitzende Knoten in diesem Bild gelesen hat. Erkennt ein neues „Öffnen“,
## wertet es aus, sobald der Kern nicht mehr in Laden steht, und führt Aufholen bei Kern Live nach Einsetzen.
func bild(snapshot: Snapshot) -> void:
	if snapshot == null:
		push_error("ZeitrafferZustand.bild: kein Snapshot")
		return
	var status: KernStatus = _lesesicht.kern_status()
	var seit: int = status.oeffnen_seit
	if seit != KEIN_OEFFNEN and seit != _zuletzt_gesehen:
		_zuletzt_gesehen = seit
		_oeffnen_offen = true
		var im_lauf: bool = _zustand == Zustand.LAUF or _zustand == Zustand.WARTEN
		# Ohne gemeldetes `t_lauf` (kein Abnehmer) bleibt `t0` die Spielzeit des Snapshots.
		_t0_abbruch = _lauf_t_s if im_lauf else -1
		aus_rueckkehr = false
		# Lauf, Halbblatt und Logbuch schließen ohne Übergang und ohne „Ende der Rückkehr“.
		_wechseln(Zustand.RUHE)
	if _oeffnen_offen and status.zustand != KERN_LADEN:
		_oeffnen_offen = false
		_oeffnen_auswerten(_vor_scheibe_s if _vor_scheibe_s >= 0 else snapshot.spielzeit_s, status.zustand)
	if _zustand == Zustand.AUFHOLEN and status.zustand == KERN_LIVE:
		ereignis(E_LIVE)


## Setzt den wirksamen Wert „Bewegung reduzieren“ (System / An / Aus aufgelöst, Story 012). Wird er in Lauf oder Warten
## eingeschaltet, endet der Lauf wie bei einem Tipp (GDD Edge Case, Regel 7).
func bewegung_reduziert_setzen(an: bool) -> void:
	_bewegung_reduziert = an
	if an and (_zustand == Zustand.LAUF or _zustand == Zustand.WARTEN):
		tipp()


## Tipp im Lauf oder auf den Streifen (Story 005) und Tipp während der Einsetz-Folge (Story 013). Das Ziel hängt davon ab,
## ob der Kern Live ist. true, wenn ein Übergang stattfand.
func tipp() -> bool:
	var live: bool = _lesesicht.kern_status().zustand == KERN_LIVE
	return ereignis(E_TIPP_LIVE if live else E_TIPP_VOR_LIVE)


## Führt [param name] nach [constant UEBERGAENGE] aus. true, wenn ein Übergang stattfand; ein im aktuellen Zustand
## nicht vorgesehenes Ereignis ändert nichts.
func ereignis(name: StringName) -> bool:
	var zeile: Dictionary = UEBERGAENGE.get(_zustand, {})
	if not zeile.has(name):
		return false
	var ziel: Zustand = zeile[name]
	if name == E_HOCHZIEHEN:
		aus_rueckkehr = true
	elif name == E_LOGBUCH_OEFFNEN:
		aus_rueckkehr = false
	_wechseln(ziel)
	# Erst nach dem Signal löschen: Wer auf das Schließen des Logbuchs hört, liest den Merker noch (GDD Regel 14).
	if ziel == Zustand.RUHE:
		aus_rueckkehr = false
	return true


# Regel 2 und 9: Lauf bei `abw_s` ≥ `lauf_min_s` ohne reduzierte Bewegung; sonst Aufholen oder Einsetzen.
# `abw_s` ≤ 0 (Uhr vor der Spielzeit) liegt immer unter `lauf_min_s`.
func _oeffnen_auswerten(spielzeit_s: int, kern_zustand: StringName) -> void:
	var uhr_s: int = _uhr.jetzt_s()
	# Bricht das Öffnen einen Lauf ab, gilt `t0` = letztes `t_lauf` (Zeitraffer-Story 006, AC-28).
	var t0: int = _t0_abbruch if _t0_abbruch >= 0 else spielzeit_s
	_t0_abbruch = -1
	geladen_s = t0
	abw_s = uhr_s - t0
	zielzeit_s = maxi(t0, uhr_s)
	_lauf_t_s = -1
	if _regeln.hat_lauf(abw_s) and not _bewegung_reduziert:
		_wechseln(Zustand.LAUF)
	elif kern_zustand == KERN_LIVE:
		_wechseln(Zustand.EINSETZEN)
	else:
		_wechseln(Zustand.AUFHOLEN)


func _wechseln(neu: Zustand) -> void:
	if neu == _zustand:
		return
	var alt: Zustand = _zustand
	_zustand = neu
	zustand_geaendert.emit(alt, neu)
