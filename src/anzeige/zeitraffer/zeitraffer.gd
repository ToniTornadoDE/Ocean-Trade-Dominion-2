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
## [br]- Steht der Kern am Ziel in Nachholen (im Lauf von Live zurückgefallen), löst der Knoten
##   [constant ZeitrafferZustand.E_ZIEL_VOR_LIVE] aus: Aufholen wie nach einem Tipp, der Abnehmer meldet sich ab.
## [br]- Danach wartet der Knoten auf das Karten-Signal `einsetz_folge_beendet`; erst dann erscheint das Halbblatt. Ein
##   Tipp auf die Karte während der Folge (Signal `tipp_im_lauf`) zeigt das Schlussbild (Sache der Karte), das Halbblatt
##   folgt direkt. Ohne Einträge erscheint kein Halbblatt: Die Rückkehr-Ansicht gilt als erschienen
##   ([method Besuchsgrenze.rueckkehr_ansicht_erschienen]), der Zustand geht nach RUHE und „Ende der Rückkehr“ geht
##   direkt hinaus (Story 015, AC-19).
## [br]- Solange das Halbblatt offen ist, geht seine Oberkante an `karte.halbblatt_oberkante(dp)`; beim Schließen die
##   Bildhöhe (für die Karte: Halbblatt zu).
## [br]- AC-30: Ein Fenster, das bei offenem Halbblatt Bereit wird ([method fenster_bereit]), hält der Knoten als
##   Kennung zurück. Beim Schließen meldet er zuerst „Halbblatt zu“ an die Karte, gibt dann die Folgen frei und erst
##   danach geht es zur Entscheidungs-Oberfläche weiter. Ein neues „Öffnen“ verwirft die zurückgehaltenen Kennungen.
##
## [br]- Story 015 (Regeln 13 und 14, AC-20, AC-37): „Weiter“ und Wischen nach unten
##   ([signal RueckkehrHalbblatt.schliessen_verlangt]) schließen das Halbblatt und senden [signal ende_der_rueckkehr]
##   im selben Aufruf. Hochziehen öffnet das Logbuch mit „Neu“ und Merker `aus_rueckkehr`; erst sein Schließen meldet.
##   Ein Logbuch über [method logbuch_oeffnen] meldet beim Schließen nichts, ebenso ein Schließen durch ein neues
##   „Öffnen“ ([method LogbuchBlatt.oeffnen_kam]). Der Merker „Ende gemeldet“ lässt je Besuch höchstens eine Meldung
##   hinaus; ein neues „Öffnen“ setzt ihn zurück.
##
## Der Knoten hält keine Referenz auf den Nachweis und sendet kein Kommando (Control Manifest, ADR-0007 §3).
class_name Zeitraffer
extends Node

## „Ende der Rückkehr“ an die Entscheidungs-Oberfläche (Story 015; die EO verbindet sich über
## `oberflaeche.zeitraffer_verbinden(zeitraffer)`, ihre Folge legt EO Regel 18 fest). Höchstens einmal je Besuch:
## nach „Weiter“ oder Wischen nach unten, beim Schließen eines hochgezogenen Logbuchs, oder ohne Halbblatt direkt nach
## dem Ende der Einsetz-Folge. Der Zeitraffer ruft keine Oberfläche der EO selbst (ADR-0007 §2).
signal ende_der_rueckkehr()

const _Z := ZeitrafferZustand.Zustand
## So lange nach dem Tipp auf eine Ergebniskarte meldet der Knoten die Oberkante je Bild neu (ms); deckt den Wechsel der
## Karte aus der Nahsicht (`ausschnitt_ms`) ab.
const BAHN_NACHFUEHREN_MS: int = 1000

var _lesesicht: LesesichtPort
var _zustand: ZeitrafferZustand
var _abnehmer: ZeitrafferAbnehmer
var _lauf_uhr: LaufUhr
var _besuchsgrenze: Besuchsgrenze
var _streifen: Logstreifen
# Ereignisart-IDs für die Zeichen des Streifens ([method zeichen_ids_setzen]); leer heißt: keine Zeichen.
var _zeichen_ids: Dictionary = {}
var _halbblatt: RueckkehrHalbblatt
var _karte: Object
var _bild_h: int = 0
var _uhr_ms: Callable = Callable()
var _hat_eintraege: Callable = Callable()
var _folge_freigeben: Callable = Callable()
# Bahnen zu einer Ergebniskarte: `func(snapshot: Snapshot, bezug: Variant) -> Array[PackedVector2Array]` (AC-26).
var _bahn_quelle: Callable = Callable()
var _bahn_gezeigt: bool = false
var _bahn_ms: int = 0
# Nahsicht vor dem Zeigen einer Bahn: Mitte (Referenzraum) und Versatz; sie steht danach wieder.
var _nah_vorher: bool = false
var _nah_mitte: Vector2 = Vector2.ZERO
var _nah_versatz: Vector2 = Vector2.ZERO
# true, solange die Karte die leere Bahnen-Quelle des vollen Logbuchs trägt.
var _gedeckt: bool = false
var _halbblatt_offen: bool = false
# Kennungen der Fenster, deren Kartenfolge bis zum Schließen des Halbblatts wartet (AC-30), in Bereit-Reihenfolge.
var _zurueckgehalten: Array[int] = []
var _ende_ms: int = -1
var _halbblatt_ms: int = -1
var _logbuch: LogbuchBlatt
# Merker „Ende gemeldet“ je Besuch (Story 015). true ohne laufenden Besuch, damit vor dem ersten „Öffnen“ nichts hinausgeht.
var _ende_gemeldet: bool = true
var _melde_ms: int = -1


## Richtet den Knoten ein. [param lesesicht] liefert den Kern-Status (Live), [param zustand] ist die Darstellungsmaschine,
## [param abnehmer] und [param lauf_uhr] gehören zu ihr (Story 005), [param besuchsgrenze] schreibt die Grenze (Story 008),
## [param streifen] und [param halbblatt] sind die Knoten von Story 011 und 014. [param karte] ist die Karte (oder ein
## Double) mit den Methoden `lauf(an: bool)`, `t_lauf(t: int)`, `ende()` und `halbblatt_oberkante(dp: float)` und den
## Signalen `einsetz_folge_beendet()` und
## `tipp_im_lauf()`. [param bild_h] ist die Bildhöhe in dp (Halbblatt zu). [param uhr_ms] ist die Wanduhr
## `func() -> int` in ms (ungültig: `Time.get_ticks_msec`), auch für den Streifen. [param hat_eintraege] ist
## `func() -> bool`: ob das Halbblatt Einträge hat (ungültig: true; Story 014/015). [param folge_freigeben] ist
## `func(kennung: int) -> void` und startet die zurückgehaltene Kartenfolge eines Fensters (AC-30). [param logbuch] ist
## das Logbuch-Blatt (Story 016); ohne es gibt es kein Hochziehen und kein [method logbuch_oeffnen] (Story 015).
func einrichten(lesesicht: LesesichtPort, zustand: ZeitrafferZustand, abnehmer: ZeitrafferAbnehmer, lauf_uhr: LaufUhr,
		besuchsgrenze: Besuchsgrenze, streifen: Logstreifen, halbblatt: RueckkehrHalbblatt, karte: Object, bild_h: int,
		uhr_ms: Callable = Callable(), hat_eintraege: Callable = Callable(),
		folge_freigeben: Callable = Callable(), logbuch: LogbuchBlatt = null) -> void:
	if _zustand != null and _zustand.zustand_geaendert.is_connected(_bei_wechsel):
		_zustand.zustand_geaendert.disconnect(_bei_wechsel)
	if _karte != null:
		if _karte.is_connected(&"einsetz_folge_beendet", _bei_folge_beendet):
			_karte.disconnect(&"einsetz_folge_beendet", _bei_folge_beendet)
		if _karte.is_connected(&"tipp_im_lauf", _bei_tipp_im_lauf):
			_karte.disconnect(&"tipp_im_lauf", _bei_tipp_im_lauf)
	if _halbblatt != null:
		if _halbblatt.oberkante_geaendert.is_connected(_bei_oberkante):
			_halbblatt.oberkante_geaendert.disconnect(_bei_oberkante)
		if _halbblatt.schliessen_verlangt.is_connected(_bei_schliessen_verlangt):
			_halbblatt.schliessen_verlangt.disconnect(_bei_schliessen_verlangt)
		if _halbblatt.logbuch_neu_verlangt.is_connected(_bei_logbuch_neu_verlangt):
			_halbblatt.logbuch_neu_verlangt.disconnect(_bei_logbuch_neu_verlangt)
		if _halbblatt.bahn_zeigen_verlangt.is_connected(_bei_bahn_zeigen):
			_halbblatt.bahn_zeigen_verlangt.disconnect(_bei_bahn_zeigen)
	if _logbuch != null and _logbuch.geschlossen.is_connected(_bei_logbuch_geschlossen):
		_logbuch.geschlossen.disconnect(_bei_logbuch_geschlossen)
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
	_logbuch = logbuch
	_zurueckgehalten.clear()
	_halbblatt_offen = false
	_ende_gemeldet = true
	_melde_ms = -1
	_zustand.zustand_geaendert.connect(_bei_wechsel)
	_karte.connect(&"einsetz_folge_beendet", _bei_folge_beendet)
	_karte.connect(&"tipp_im_lauf", _bei_tipp_im_lauf)
	_halbblatt.oberkante_geaendert.connect(_bei_oberkante)
	_halbblatt.schliessen_verlangt.connect(_bei_schliessen_verlangt)
	_halbblatt.logbuch_neu_verlangt.connect(_bei_logbuch_neu_verlangt)
	_halbblatt.bahn_zeigen_verlangt.connect(_bei_bahn_zeigen)
	if _logbuch != null:
		_logbuch.geschlossen.connect(_bei_logbuch_geschlossen)
		_logbuch.bahn_zeigen_verlangt.connect(_bei_bahn_zeigen)
		_logbuch.halb_gewechselt.connect(_bei_logbuch_halb)
	_halbblatt.visible = false
	_streifen.uhr_setzen(uhr_ms)


## Setzt die Tabelle [param ereignisart_ids] (Art als [StringName] auf ID, aus [method Regeldaten.ereignisart_ids]),
## mit der [method bild_schritt] die Einträge des Abnehmers in Zeichen des Streifens umrechnet (Regel 6). Ohne Tabelle
## (Standard) bekommt der Streifen keine Zeichen.
func zeichen_ids_setzen(ereignisart_ids: Dictionary) -> void:
	_zeichen_ids = ereignisart_ids.duplicate()


## Setzt die Bildhöhe in dp neu (Resize). Sie gilt für „Halbblatt zu“ an die Karte; ein offenes Halbblatt meldet seine
## Oberkante selbst beim nächsten Messen.
func bild_hoehe_setzen(bild_h: int) -> void:
	_bild_h = bild_h
	_bahn_oberkante_melden()


## Setzt die Quelle der Bahnen zu einer Ergebniskarte: `func(snapshot: Snapshot, bezug: Variant) ->
## Array[PackedVector2Array]` im Referenzraum der Karte. Ein Tipp auf eine Ergebniskarte mit Kerbe stellt das Logbuch auf
## halbe Höhe, holt die Karte in die Übersicht und richtet ihren Auto-Versatz nach dieser Bahn (Regel 19, AC-26). Ohne
## Quelle bleibt der Tipp ohne Wirkung.
func bahn_quelle_setzen(quelle: Callable) -> void:
	_bahn_quelle = quelle


## Je Bild mit dem [param snapshot], den der Host in diesem Bild gelesen hat. Reihenfolge: Besuchsgrenze, Abnehmer (darin
## Zustand und Lauf-Uhr), Zeichen des Bilds an den Streifen ([method zeichen_ids_setzen]), Prüfung „Ende“, Hinausfahren
## des Streifens.
func bild_schritt(snapshot: Snapshot) -> void:
	if snapshot == null:
		push_error("Zeitraffer.bild_schritt: kein Snapshot")
		return
	_besuchsgrenze.bild(snapshot)
	var neu: PackedInt64Array = _abnehmer.bild(snapshot)
	if _zustand.zustand() == _Z.LAUF or _zustand.zustand() == _Z.WARTEN:
		_karte.call(&"t_lauf", _lauf_uhr.t_lauf())
	if not neu.is_empty() and not _zeichen_ids.is_empty():
		_streifen.zeichen_anhaengen(StreifenZeichenQuelle.teilen(neu, _zeichen_ids))
	if _zustand.zustand() == _Z.LAUF and _lauf_uhr.t_lauf() >= _zustand.zielzeit_s:
		_ziel_erreicht()
	_streifen.hinaus_fortschreiben()
	# Fährt die Karte noch aus der Nahsicht in die Übersicht, folgt der Versatz ihrer neuen Lage.
	if _bahn_gezeigt and _jetzt_ms() - _bahn_ms <= BAHN_NACHFUEHREN_MS:
		_bahn_oberkante_melden()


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


## Öffnet das Logbuch über „Logbuch öffnen“ (Filter „Alle“, Merker `aus_rueckkehr` aus): Sein Schließen meldet nichts
## (AC-37). Nur in RUHE; true, wenn das Logbuch aufging.
func logbuch_oeffnen() -> bool:
	if _logbuch == null or not _zustand.ereignis(ZeitrafferZustand.E_LOGBUCH_OEFFNEN):
		return false
	_logbuch.oeffnen(LogbuchBlatt.Filter.ALLE, false)
	_oberkante_melden()
	return true


## true, wenn „Ende der Rückkehr“ für den laufenden Besuch schon hinausging (oder kein Besuch läuft).
func ende_gemeldet() -> bool:
	return _ende_gemeldet


## Uhrstand in ms bei der letzten Meldung „Ende der Rückkehr“; −1 davor (Zeitstempel für AC-20).
func ende_gemeldet_ms() -> int:
	return _melde_ms


## Uhrstand in ms beim letzten Ruf `karte.ende()`; −1 davor (Zeitstempel für AC-17).
func ende_ms() -> int:
	return _ende_ms


## Uhrstand in ms beim letzten Erscheinen des Halbblatts; −1 davor (Zeitstempel für AC-17).
func halbblatt_ms() -> int:
	return _halbblatt_ms


func _bei_wechsel(alt: ZeitrafferZustand.Zustand, neu: ZeitrafferZustand.Zustand) -> void:
	# Ein neuer Besuch beginnt (Öffnen aus RUHE): der Merker „Ende gemeldet“ gilt wieder (Story 015).
	if alt == _Z.RUHE and (neu == _Z.LAUF or neu == _Z.AUFHOLEN or neu == _Z.EINSETZEN):
		_ende_gemeldet = false
	# Regel 3: die Karte geht in die Darstellung Lauf und meldet dort jeden Tipp als „Tipp im Lauf“. Warten → Lauf ist
	# derselbe Lauf. Sie verlässt ihn erst mit `ende()`, also auch im Aufholen nicht (der gezeigte Stand bleibt stehen).
	if neu == _Z.LAUF and alt != _Z.WARTEN:
		_karte.call(&"lauf", true)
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
			# Ein offenes Logbuch schließt ohne Meldung (AC-37); erst danach gilt der Merker für den neuen Besuch.
			if _logbuch != null:
				_logbuch.oeffnen_kam()
			_ende_gemeldet = false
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
		_ende_melden()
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


# „Weiter“ oder Wischen nach unten (Regel 13): erst das Halbblatt schließen (RUHE, Karte und Folgen wie AC-30), dann
# melden. Ein zweiter Tipp in RUHE fängt der Merker ab; während ein „Öffnen“ wartet, geht nichts hinaus.
func _bei_schliessen_verlangt() -> void:
	if _zustand.zustand() == _Z.RUECKKEHR:
		_zustand.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	if _zustand.zustand() == _Z.RUHE and not _zustand.oeffnen_wartet():
		_ende_melden()


# Hochziehen über der Schwelle (Regel 14): Logbuch „Neu“ mit Merker; die Meldung kommt erst beim Schließen.
func _bei_logbuch_neu_verlangt(aus_rueckkehr: bool) -> void:
	if _logbuch == null or _zustand.zustand() != _Z.RUECKKEHR:
		return
	if _zustand.ereignis(ZeitrafferZustand.E_HOCHZIEHEN):
		_logbuch.oeffnen(LogbuchBlatt.Filter.NEU, aus_rueckkehr)
		_oberkante_melden()


# Das Logbuch schloss (Escape, Schließen). Ein Schließen durch ein neues „Öffnen“ meldet nie (AC-37).
func _bei_logbuch_geschlossen(aus_rueckkehr: bool) -> void:
	_bahn_beenden()
	_oberkante_melden()
	if _logbuch.zuletzt_durch_oeffnen():
		return
	if _zustand.zustand() == _Z.LOGBUCH:
		_zustand.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	if aus_rueckkehr and _zustand.zustand() == _Z.RUHE and not _zustand.oeffnen_wartet():
		_ende_melden()


# Sendet „Ende der Rückkehr“ höchstens einmal je Besuch (Merker, Story 015).
func _ende_melden() -> void:
	if _ende_gemeldet:
		return
	_ende_gemeldet = true
	_melde_ms = _jetzt_ms()
	ende_der_rueckkehr.emit()


func _bei_oberkante(y: int) -> void:
	if _halbblatt_offen and not (_logbuch != null and _logbuch.visible):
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
	_bahn_beenden()
	_oberkante_melden()


# AC-26: Die Karte zeigt die Bahn der angetippten Ergebniskarte im freien Teil über dem Blatt.
func _bei_bahn_zeigen(bezug: Variant) -> void:
	if not _bahn_quelle.is_valid():
		return
	var quelle: Callable = _bahn_quelle
	if not _bahn_gezeigt:
		_nahsicht_merken()
	_gedeckt = false
	_karte.call(&"nachweis_bahnen_quelle_setzen", func(snapshot: Snapshot) -> Array[PackedVector2Array]:
		return quelle.call(snapshot, bezug))
	_bahn_gezeigt = true
	_bahn_ms = _jetzt_ms()
	if _logbuch != null and _logbuch.visible:
		_logbuch.halb_setzen(true)
	_karte.call(&"welt")
	_bahn_oberkante_melden()


func _bei_logbuch_halb(an: bool) -> void:
	if not an:
		_bahn_beenden()


# Die Karte richtet sich wieder nach allen Nachweisen; ohne offenes Blatt fährt sie zurück. Stand vor der Bahn die
# Nahsicht, steht sie danach wieder an derselben Stelle. Ein neues „Öffnen“ beginnt in der Übersicht (Karte Regel 4).
func _bahn_beenden() -> void:
	if not _bahn_gezeigt:
		return
	_bahn_gezeigt = false
	_karte.call(&"nachweis_bahnen_quelle_setzen", Callable())
	_oberkante_melden()
	if _nah_vorher and not _zustand.oeffnen_wartet():
		_karte.call(&"nah")
		var a: KarteAusschnitt = _karte.call(&"ausschnitt") as KarteAusschnitt
		a.mitte = _nah_mitte
		a.versatz_nah = _nah_versatz
	_nah_vorher = false


func _nahsicht_merken() -> void:
	var a: KarteAusschnitt = _karte.call(&"ausschnitt") as KarteAusschnitt if _karte.has_method(&"ausschnitt") else null
	_nah_vorher = a != null and a.nah
	if _nah_vorher:
		_nah_mitte = a.mitte
		_nah_versatz = a.versatz_nah


# Meldet der Karte das oberste offene Blatt, ohne eines die Bildhöhe. Auch das volle Logbuch gilt als offenes Blatt: Ein
# Nachweis, der dahinter Bereit wird, bleibt Bereit, bis es schließt (Nachweis, „Ergebnis wird während eines Besuchs
# fertig“). Es deckt die Karte, deshalb trägt sie so lange eine leere Bahnen-Quelle und verschiebt sich nicht.
func _oberkante_melden() -> void:
	if _bahn_gezeigt:
		_bahn_oberkante_melden()
		return
	var voll: bool = _logbuch != null and _logbuch.visible
	if voll != _gedeckt:
		_gedeckt = voll
		_karte.call(&"nachweis_bahnen_quelle_setzen", _ohne_bahnen if voll else Callable())
	if voll:
		_karte.call(&"halbblatt_oberkante", float(_logbuch.oberkante()))
	else:
		_karte.call(&"halbblatt_oberkante", float(_halbblatt.oberkante() if _halbblatt_offen else _bild_h))


static func _ohne_bahnen(_snapshot: Snapshot) -> Array[PackedVector2Array]:
	return []


func _bahn_oberkante_melden() -> void:
	if not _bahn_gezeigt:
		return
	var im_logbuch: bool = _logbuch != null and _logbuch.visible
	_karte.call(&"halbblatt_oberkante", float(_logbuch.oberkante() if im_logbuch else _halbblatt.oberkante()))


func _freigeben(kennung: int) -> void:
	if _folge_freigeben.is_valid():
		_folge_freigeben.call(kennung)


func _eintraege_da() -> bool:
	return not _hat_eintraege.is_valid() or bool(_hat_eintraege.call())


# Regel 10: `t_lauf` steht am Ziel. In Nachholen rechnet der Kern ab hier nicht weiter, weil `t_lauf` seine Rechengrenze
# ist und nicht mehr wächst; nur das Abmelden (Aufholen) gibt ihn frei. Vor dem Ziel wartet der Läufer dagegen auf den
# Kern (Regel 5): `t_lauf` ist an dessen Spielzeit gekappt und kommt nicht hierher. Pausiert ändert nichts.
func _ziel_erreicht() -> void:
	match _lesesicht.kern_status().zustand:
		ZeitrafferZustand.KERN_LIVE:
			_zustand.ereignis(ZeitrafferZustand.E_ENDE)
		ZeitrafferZustand.KERN_NACHHOLEN:
			_zustand.ereignis(ZeitrafferZustand.E_ZIEL_VOR_LIVE)


func _jetzt_ms() -> int:
	return int(_uhr_ms.call()) if _uhr_ms.is_valid() else Time.get_ticks_msec()
