## Startbedingung von Teil 2 (einstieg/009; GDD Einstieg Regel 9, AC-9, AC-10; ADR-0013 Entscheidungen 4 und 5).
##
## Rein lesend, ohne Knoten und ohne Kommandos. Die vier Prüfzeitpunkte aus Regel 9 sind [method ruhe_betreten],
## [method brennpunktliste_geaendert], [method teil1_beendet] und [method tick] (Ende des Schließens eines Nachweises).
## Wer sie aufruft (Darstellung, Host-Adapter für [Teil2Quellen]), ist Folgearbeit. Ein zweiter Wechsel nach Gesehen
## während der laufenden Wartezeit startet sie nicht neu; die erste gilt. Gelten alle Bedingungen, meldet [signal teil2_beginnt] den ersten
## passenden Brennpunkt der Liste, je Besuch einmal (bis [method zuruecksetzen]). Die Schritte T2-1 und T2-2 gehören
## nicht hierher.
class_name Teil2Bedingung
extends RefCounted

## Teil 2 beginnt; [param brennpunkt_index] ist der Index des gezeigten Brennpunkts in der Liste.
signal teil2_beginnt(brennpunkt_index: int)

var _fortschritt: EinstiegFortschritt = null
var _schliesszeiten: NachweisSchliesszeiten = null
var _quellen: Teil2Quellen = null
var _einstieg_bereit: Callable = Callable()
var _wartet_bis_ms: int = -1
var _begonnen: bool = false
var _wiederholt: bool = false


## [param fortschritt]: Eigenabschnitt mit `teil1_fertig` und `teil2_fertig`. [param schliesszeiten]: das vom Host
## übergebene, unveränderliche Objekt. [param quellen]: lesende Quellen. [param einstieg_bereit]: `func() -> bool`,
## `true`, wenn der Einstieg in Bereit steht (also nicht in Teil 1).
func _init(fortschritt: EinstiegFortschritt, schliesszeiten: NachweisSchliesszeiten, quellen: Teil2Quellen,
		einstieg_bereit: Callable) -> void:
	_fortschritt = fortschritt
	_schliesszeiten = schliesszeiten
	_quellen = quellen
	_einstieg_bereit = einstieg_bereit


## Wartezeit nach dem Wechsel eines Nachweises nach Gesehen in Millisekunden: Haltezeit plus Höchstzeit für zwei
## Fenster; bei [param bewegung_reduziert] 0 (ADR-0013 Entscheidung 5). Kein Datenschlüssel, nur die Summe.
func warten_ms(bewegung_reduziert: bool) -> int:
	if bewegung_reduziert:
		return 0
	return _schliesszeiten.halten_ms() + _schliesszeiten.max_zwei_fenster_ms()


## Der Nachweis ist nach Gesehen gewechselt: Das Schließen läuft ab jetzt für [method warten_ms]. Bei reduzierter
## Bewegung gilt die Bedingung sofort.
func nachweis_gesehen() -> void:
	if _wartet_bis_ms >= 0:
		return
	var wartezeit: int = warten_ms(_quellen.bewegung_reduziert())
	if wartezeit <= 0:
		_wartet_bis_ms = -1
		_pruefen()
		return
	_wartet_bis_ms = _quellen.jetzt_ms() + wartezeit


## Prüfzeitpunkt: 17 ist in Ruhe eingetreten.
func ruhe_betreten() -> void:
	_pruefen()


## Prüfzeitpunkt: Die Brennpunktliste hat sich in Ruhe geändert.
func brennpunktliste_geaendert() -> void:
	_pruefen()


## Prüfzeitpunkt: Teil 1 ist zu Ende (auch nach „Einstieg wiederholen“).
func teil1_beendet() -> void:
	_pruefen()


## Prüfzeitpunkt: Die Darstellung ruft es je Bild. Endet die Wartezeit eines Nachweises, ist das Schließen beendet
## und die Bedingung wird ohne neuen Eintritt in Ruhe geprüft.
func tick() -> void:
	if _wartet_bis_ms >= 0 and _quellen.jetzt_ms() >= _wartet_bis_ms:
		_wartet_bis_ms = -1
		_pruefen()


## `true`, wenn ein Nachweis gerade im Schließen gilt (Wartezeit läuft).
func ist_schliessen_aktiv() -> bool:
	return _wartet_bis_ms >= 0


## `true`, sobald Teil 2 begonnen hat.
func ist_begonnen() -> bool:
	return _begonnen


## Erlaubt einen neuen Beginn (nach dem Ende von Teil 2 oder „Einstieg wiederholen“).
func zuruecksetzen() -> void:
	_begonnen = false


## „Einstieg wiederholen“ (Regel 13): Mit [param an] zählen `teil1_fertig` und `teil2_fertig` nicht, und Teil 2 darf in diesem
## Besuch noch einmal beginnen.
func wiederholen_setzen(an: bool) -> void:
	_wiederholt = an
	if an:
		zuruecksetzen()


## Index des ersten nicht bearbeiteten Brennpunkts mit annehmbarer Maßnahme in Listenreihenfolge; -1 ohne.
func ersten_passenden_brennpunkt() -> int:
	for i: int in _quellen.brennpunkte_anzahl():
		if not _quellen.ist_bearbeitet(i) and _quellen.hat_annehmbare_massnahme(i):
			return i
	return -1


## `true`, solange Teil 2 in diesem Besuch noch beginnen kann (Fortschritt oder Wiederholung); reine Vorprüfung.
func steht_an() -> bool:
	return not _begonnen and (_wiederholt or (_fortschritt.teil1_fertig() and not _fortschritt.teil2_fertig()))


## `true`, wenn alle Bedingungen aus Regel 9 jetzt gelten (ohne den Merker „begonnen“).
func bedingung_gilt() -> bool:
	if _fortschritt == null:
		return false
	if not _wiederholt and (not _fortschritt.teil1_fertig() or _fortschritt.teil2_fertig()):
		return false
	if not _einstieg_bereit.is_valid() or not (_einstieg_bereit.call() as bool):
		return false
	if not _quellen.entscheidung_in_ruhe() or _quellen.lauf_aktiv():
		return false
	if _quellen.nachweis_bereit() or _wartet_bis_ms >= 0:
		return false
	if not _quellen.kern_ist_live():
		return false
	return ersten_passenden_brennpunkt() >= 0


func _pruefen() -> void:
	if _begonnen or not bedingung_gilt():
		return
	_begonnen = true
	teil2_beginnt.emit(ersten_passenden_brennpunkt())
