## Wurzelknoten des Zeitraffers: Ende des Laufs und Einsetz-Folge (Zeitraffer-Story 013, TR-zeitraffer-001,
## TR-zeitraffer-006; GDD `zeitraffer-rueckkehr-logbuch.md` Regeln 10 und 11, Zustand Einsetzen, Game Feel, Edge Case
## „Fenster wird bei offenem Halbblatt Bereit“; ADR-0007 §2 und §3).
##
## Der Knoten verbindet die vorhandenen Teile, ohne Singletons: [ZeitrafferZustand], [ZeitrafferAbnehmer], [LaufUhr],
## [Besuchsgrenze], [Logstreifen], [RueckkehrHalbblatt] und die Karte. Alle Abhängigkeiten kommen über [method einrichten];
## der Host legt den Knoten an und reicht je Bild den Snapshot herein ([method bild_schritt]).
## [br]- Ende: Erreicht `t_lauf` im Lauf die Zielzeit bei Kern Live, löst der Knoten [constant ZeitrafferZustand.E_ENDE]
##   aus. Jeder Eintritt in EINSETZEN (Ende, Tipp bei Live, Aufholen mit Live, Öffnen bei Live ohne Lauf) ruft genau
##   einmal `karte.ende()`. Kam der Eintritt aus Lauf oder Warten, fährt der Streifen hinaus
##   ([method Logstreifen.hinausfahren], `streifen_aus_ms`), sonst ist er sofort aus.
## [br]- Danach wartet der Knoten auf das Karten-Signal `einsetz_folge_beendet`; erst dann erscheint das Halbblatt. Ein
##   Tipp auf die Karte während der Folge (Signal `tipp_im_lauf`) zeigt das Schlussbild (Sache der Karte), das Halbblatt
##   folgt direkt. Ohne Einträge erscheint kein Halbblatt: Die Rückkehr-Ansicht gilt als erschienen
##   ([method Besuchsgrenze.rueckkehr_ansicht_erschienen]) und der Zustand geht nach RUHE (Story 015 sendet dort später
##   „Ende der Rückkehr“).
## [br]- Solange das Halbblatt offen ist, geht seine Oberkante an `karte.halbblatt_oberkante(dp)`; beim Schließen die
##   Bildhöhe (für die Karte: Halbblatt zu).
## [br]- AC-30: Ein Fenster, das bei offenem Halbblatt Bereit wird ([method fenster_bereit]), hält der Knoten als
##   Kennung zurück. Beim Schließen meldet er zuerst „Halbblatt zu“ an die Karte, gibt dann die Folgen frei und erst
##   danach geht es zur Entscheidungs-Oberfläche weiter. Ein neues „Öffnen“ verwirft die zurückgehaltenen Kennungen.
##
## Der Knoten hält keine Referenz auf den Nachweis und sendet kein Kommando (Control Manifest, ADR-0007 §3).
class_name Zeitraffer
extends Node

## „Ende der Rückkehr“ an die Entscheidungs-Oberfläche (`oberflaeche.zeitraffer_verbinden(zeitraffer)`). Deklariert
## für die EO; gesendet wird es erst mit Story 015.
@warning_ignore("unused_signal")
signal ende_der_rueckkehr()

const _Z := ZeitrafferZustand.Zustand

var _lesesicht: LesesichtPort
var _zustand: ZeitrafferZustand
var _abnehmer: ZeitrafferAbnehmer
var _lauf_uhr: LaufUhr
var _besuchsgrenze: Besuchsgrenze
var _streifen: Logstreifen
var _halbblatt: RueckkehrHalbblatt
var _karte: Object
var _bild_h: int = 0
var _uhr_ms: Callable = Callable()
var _hat_eintraege: Callable = Callable()
var _folge_freigeben: Callable = Callable()
var _halbblatt_offen: bool = false
# Kennungen der Fenster, deren Kartenfolge bis zum Schließen des Halbblatts wartet (AC-30), in Bereit-Reihenfolge.
var _zurueckgehalten: Array[int] = []
var _ende_ms: int = -1
var _halbblatt_ms: int = -1


## Richtet den Knoten ein. [param lesesicht] liefert den Kern-Status (Live), [param zustand] ist die Darstellungsmaschine,
## [param abnehmer] und [param lauf_uhr] gehören zu ihr (Story 005), [param besuchsgrenze] schreibt die Grenze (Story 008),
## [param streifen] und [param halbblatt] sind die Knoten von Story 011 und 014. [param karte] ist die Karte (oder ein
## Double) mit den Methoden `ende()` und `halbblatt_oberkante(dp: float)` und den Signalen `einsetz_folge_beendet()` und
## `tipp_im_lauf()`. [param bild_h] ist die Bildhöhe in dp (Halbblatt zu). [param uhr_ms] ist die Wanduhr
## `func() -> int` in ms (ungültig: `Time.get_ticks_msec`), auch für den Streifen. [param hat_eintraege] ist
## `func() -> bool`: ob das Halbblatt Einträge hat (ungültig: true; Story 014/015). [param folge_freigeben] ist
## `func(kennung: int) -> void` und startet die zurückgehaltene Kartenfolge eines Fensters (AC-30).
func einrichten(lesesicht: LesesichtPort, zustand: ZeitrafferZustand, abnehmer: ZeitrafferAbnehmer, lauf_uhr: LaufUhr,
		besuchsgrenze: Besuchsgrenze, streifen: Logstreifen, halbblatt: RueckkehrHalbblatt, karte: Object, bild_h: int,
		uhr_ms: Callable = Callable(), hat_eintraege: Callable = Callable(),
		folge_freigeben: Callable = Callable()) -> void:
	if _zustand != null and _zustand.zustand_geaendert.is_connected(_bei_wechsel):
		_zustand.zustand_geaendert.disconnect(_bei_wechsel)
	if _karte != null:
		if _karte.is_connected(&"einsetz_folge_beendet", _bei_folge_beendet):
			_karte.disconnect(&"einsetz_folge_beendet", _bei_folge_beendet)
		if _karte.is_connected(&"tipp_im_lauf", _bei_tipp_im_lauf):
			_karte.disconnect(&"tipp_im_lauf", _bei_tipp_im_lauf)
	if _halbblatt != null and _halbblatt.oberkante_geaendert.is_connected(_bei_oberkante):
		_halbblatt.oberkante_geaendert.disconnect(_bei_oberkante)
	_lesesicht = lesesicht
	_zustand = zustand
	_abnehmer = abnehmer
	_lauf_uhr = lauf_uhr
	_besuchsgrenze = besuchsgrenze
	_streifen = streifen
	_halbblatt = halbblatt
	_karte = karte
	_bild_h = bild_h
	_uhr_ms = uhr_ms
	_hat_eintraege = hat_eintraege
	_folge_freigeben = folge_freigeben
	_zurueckgehalten.clear()
	_halbblatt_offen = false
	_zustand.zustand_geaendert.connect(_bei_wechsel)
	_karte.connect(&"einsetz_folge_beendet", _bei_folge_beendet)
	_karte.connect(&"tipp_im_lauf", _bei_tipp_im_lauf)
	_halbblatt.oberkante_geaendert.connect(_bei_oberkante)
	_halbblatt.visible = false
	_streifen.uhr_setzen(uhr_ms)


## Je Bild mit dem [param snapshot], den der Host in diesem Bild gelesen hat. Reihenfolge: Besuchsgrenze, Abnehmer (darin
## Zustand und Lauf-Uhr), Prüfung „Ende“, Hinausfahren des Streifens.
func bild_schritt(snapshot: Snapshot) -> void:
	if snapshot == null:
		push_error("Zeitraffer.bild_schritt: kein Snapshot")
		return
	_besuchsgrenze.bild(snapshot)
	_abnehmer.bild(snapshot)
	if _zustand.zustand() == _Z.LAUF and _kern_live() and _lauf_uhr.t_lauf() >= _zustand.zielzeit_s:
		_zustand.ereignis(ZeitrafferZustand.E_ENDE)
	_streifen.hinaus_fortschreiben()


## Ein Fenster mit der Kennung [param kennung] ist Bereit geworden (AC-30). Bei offenem Halbblatt wartet seine Kartenfolge
## bis zum Schließen; sonst gibt der Knoten sie sofort frei. Die Zeile im Halbblatt setzt der Inhalt (Story 014,
## [method RueckkehrHalbblatt.inhalt_setzen]) ohne Animation.
func fenster_bereit(kennung: int) -> void:
	if _halbblatt_offen:
		if not _zurueckgehalten.has(kennung):
			_zurueckgehalten.append(kennung)
		return
	_freigeben(kennung)


## Zurückgehaltene Fenster-Kennungen in Bereit-Reihenfolge (Kopie).
func zurueckgehalten() -> Array[int]:
	return _zurueckgehalten.duplicate()


## true, solange das Halbblatt offen ist.
func halbblatt_offen() -> bool:
	return _halbblatt_offen


## Uhrstand in ms beim letzten Ruf `karte.ende()`; −1 davor (Zeitstempel für AC-17).
func ende_ms() -> int:
	return _ende_ms


## Uhrstand in ms beim letzten Erscheinen des Halbblatts; −1 davor (Zeitstempel für AC-17).
func halbblatt_ms() -> int:
	return _halbblatt_ms


func _bei_wechsel(alt: ZeitrafferZustand.Zustand, neu: ZeitrafferZustand.Zustand) -> void:
	if neu == _Z.EINSETZEN:
		if alt == _Z.LAUF or alt == _Z.WARTEN:
			_streifen.hinausfahren()
		else:
			_streifen.aus()
		_ende_ms = _jetzt_ms()
		_karte.call(&"ende")
	elif neu == _Z.RUHE:
		# Ein neues „Öffnen“ schließt ohne Übergang: zurückgehaltene Folgen gehören nicht in den neuen Besuch.
		var neues_oeffnen: bool = _zustand.oeffnen_wartet()
		_halbblatt_schliessen()
		if neues_oeffnen:
			_zurueckgehalten.clear()
		else:
			var kennungen: Array[int] = _zurueckgehalten.duplicate()
			_zurueckgehalten.clear()
			for k: int in kennungen:
				_freigeben(k)
	elif neu == _Z.LAUF or neu == _Z.AUFHOLEN:
		_halbblatt_schliessen()
		_zurueckgehalten.clear()


func _bei_folge_beendet() -> void:
	if _zustand.zustand() != _Z.EINSETZEN:
		return
	if not _eintraege_da():
		_besuchsgrenze.rueckkehr_ansicht_erschienen()
		_zustand.ereignis(ZeitrafferZustand.E_FOLGE_ENDET)
		_zustand.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
		return
	if _zustand.ereignis(ZeitrafferZustand.E_FOLGE_ENDET):
		_halbblatt_zeigen()


# Tipp während der Einsetz-Folge: die Karte zeigt das Schlussbild, das Halbblatt folgt direkt (Regel 11).
func _bei_tipp_im_lauf() -> void:
	if _zustand.zustand() != _Z.EINSETZEN:
		return
	if not _eintraege_da():
		_bei_folge_beendet()
		return
	if _zustand.tipp():
		_halbblatt_zeigen()


func _bei_oberkante(y: int) -> void:
	if _halbblatt_offen:
		_karte.call(&"halbblatt_oberkante", float(y))


func _halbblatt_zeigen() -> void:
	_halbblatt_offen = true
	_halbblatt.visible = true
	_halbblatt_ms = _jetzt_ms()
	var y: int = _halbblatt.oberkante()
	if y >= 0:
		_karte.call(&"halbblatt_oberkante", float(y))


func _halbblatt_schliessen() -> void:
	if not _halbblatt_offen:
		return
	_halbblatt_offen = false
	_halbblatt.visible = false
	_karte.call(&"halbblatt_oberkante", float(_bild_h))


func _freigeben(kennung: int) -> void:
	if _folge_freigeben.is_valid():
		_folge_freigeben.call(kennung)


func _eintraege_da() -> bool:
	return not _hat_eintraege.is_valid() or bool(_hat_eintraege.call())


func _kern_live() -> bool:
	return _lesesicht.kern_status().zustand == ZeitrafferZustand.KERN_LIVE


func _jetzt_ms() -> int:
	return int(_uhr_ms.call()) if _uhr_ms.is_valid() else Time.get_ticks_msec()
