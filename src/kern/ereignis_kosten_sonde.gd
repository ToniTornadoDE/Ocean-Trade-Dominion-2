## Kostensonde des Messbaus: erfasst je Ereignisart Anzahl, Summe und Maximum der Kosten in µs
## (Story 047, ADR-0005 §11 und §12, ADR-0008 §7).
##
## Die Uhr ist der [ScheibenPort]; die Sonde liest sie nur, wenn [member KernEinstellungen.messbau]
## gesetzt ist. Im Spielerbetrieb und im Testbau liefert sie keine Werte und fasst die Uhr nie an.
## Sie liegt außerhalb des Zustands: nicht in der Prüfsumme, nicht im Spielstand, und sie ändert
## keinen Zustand. Der [EreignisLauf] ruft [method beginnen] und [method beenden] um den Aufruf
## [code]ereignis_behandeln[/code] (samt Strom und [code]abschluss_nach_aufruf[/code]).
##
## Zwei getrennte Aussagen:
## [br]- [method durchgefallen]: rohes Maximum über [code]c_max_us[/code] (Klasse B), gilt auch
## unter der Messschwelle.
## [br]- [method gemessen]: die Summe der Art erreicht die Messschwelle (Klasse B, im Safari-Tab das
## Zehnfache der Auflösung); erst dann gibt [method mittel_us] einen Mittelwert, sonst
## [constant NICHT_GEMESSEN]. Ob ein Durchfallen unter der Schwelle ein Befund ist, entscheidet
## der technical-director.
class_name EreignisKostenSonde
extends RefCounted

## Rückgabe von [method beginnen] ohne Messung.
const KEIN_START: int = -1
## Rückgabe von [method mittel_us] für eine Art, deren Summe unter der Messschwelle bleibt.
const NICHT_GEMESSEN: int = -1

var _einstellungen: KernEinstellungen
var _scheibe: ScheibenPort
var _messschwelle_us: int
var _c_max_us: int
var _fehler: Fehlerzaehler = Fehlerzaehler.new()
# Art -> [Anzahl, Summe_us, Maximum_us]; nur nachgeschlagen, Durchlauf über _arten.
var _werte: Dictionary = {}
var _arten: Array[StringName] = []


## [param messschwelle_us] und [param c_max_us] sind Klasse-B-Werte der Datei, keine Konstanten.
func _init(einstellungen: KernEinstellungen, scheibe: ScheibenPort, messschwelle_us: int,
		c_max_us: int) -> void:
	_einstellungen = einstellungen
	_scheibe = scheibe
	_messschwelle_us = messschwelle_us
	_c_max_us = c_max_us


## Gibt true zurück, wenn der Messbau läuft.
func aktiv() -> bool:
	return _einstellungen.messbau


## Liest die Uhr und gibt den Startwert zurück; ohne Messbau [constant KEIN_START] und keine Uhrlesung.
func beginnen() -> int:
	if not aktiv():
		return KEIN_START
	return _scheibe.messen_us()


## Liest die Uhr und bucht die Dauer seit [param start_us] auf [param art]. Ohne Messbau oder
## mit [constant KEIN_START] geschieht nichts.
func beenden(art: StringName, start_us: int) -> void:
	if start_us == KEIN_START or not aktiv():
		return
	erfassen(art, _scheibe.messen_us() - start_us)


## Bucht eine Dauer in µs auf [param art]; ohne Messbau wirkungslos.
func erfassen(art: StringName, dauer_us: int) -> void:
	if not aktiv():
		return
	if not _werte.has(art):
		_werte[art] = [0, 0, 0]
		_arten.append(art)
	var eintrag: Array = _werte[art]
	eintrag[0] += 1
	eintrag[1] += dauer_us
	eintrag[2] = maxi(eintrag[2], dauer_us)


## Erfasste Ereignisarten in der Reihenfolge ihres ersten Auftretens; leer ohne Messbau.
func arten() -> Array[StringName]:
	return _arten.duplicate() if aktiv() else []


## Zahl der erfassten Ereignisse der Art; 0 ohne Messbau oder ohne Erfassung.
func anzahl(art: StringName) -> int:
	return _wert(art, 0)


## Summe der Kosten der Art in µs.
func summe_us(art: StringName) -> int:
	return _wert(art, 1)


## Größte Einzelkosten der Art in µs (rohes Maximum, auch unter der Messschwelle).
func maximum_us(art: StringName) -> int:
	return _wert(art, 2)


## Gibt true zurück, wenn die Summe der Art die Messschwelle erreicht.
func gemessen(art: StringName) -> bool:
	return aktiv() and _werte.has(art) and summe_us(art) >= _messschwelle_us


## Mittelwert je Ereignis in µs (abgerundet), oder [constant NICHT_GEMESSEN] unter der Schwelle.
func mittel_us(art: StringName) -> int:
	if not gemessen(art):
		return NICHT_GEMESSEN
	return Festkomma.ab_div(summe_us(art), anzahl(art), _fehler)


## Arten, deren rohes Maximum über [code]c_max_us[/code] liegt (Befund des Messbaus).
func durchgefallen() -> Array[StringName]:
	var liste: Array[StringName] = []
	for art: StringName in arten():
		if maximum_us(art) > _c_max_us:
			liste.append(art)
	return liste


# Spalte der Art; 0 ohne Messbau oder ohne Eintrag.
func _wert(art: StringName, spalte: int) -> int:
	if not aktiv() or not _werte.has(art):
		return 0
	return (_werte[art] as Array)[spalte]
