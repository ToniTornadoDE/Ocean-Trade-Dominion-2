## Brennpunktliste der Entscheidungs-Oberfläche (EO Story 008; GDD Entscheidungs-Oberfläche Regel 8, Edge Cases, AC-43;
## Brennpunkte und Maßnahmen Regel 7, AC-34; TR-brennpunkte-009; ADR-0007 §2).
##
## Die Lesesicht von Brennpunkte und Maßnahmen ist immer aktuell; die Liste hält eine eigene, übernommene Kopie und
## übernimmt eine neue nur bei drei Auslösern: beim Öffnen ([method oeffnen]), beim Schließen eines Sheets
## ([method sheet_geschlossen]) und nach jeder angenommenen Maßnahme ([method massnahme_angenommen]). Jeder andere
## Snapshot ändert die angezeigte Liste nicht.
##
## Die Liste sortiert nie selbst (Control Manifest, Forbidden): Reihenfolge, Begrenzung auf `brennpunkt_max` und die
## Gesamtzahl kommen unverändert aus [BrennpunktListe]. „und N weitere“ ist `gesamt` minus Zahl der Einträge; eine leere
## Liste zeigt „Alles bearbeitet. Das Netz läuft.“. Reine Logik ohne Knoten; die Wurzel zeichnet.
##
## Klassenname mit Präfix `Eo`, damit er nicht mit [BrennpunktListe] (Ergebnis der Lesung) verwechselt wird.
class_name EoBrennpunktliste
extends RefCounted

## Sprachschlüssel „und N weitere“ (Brennpunkte und Maßnahmen, Texte); der Platzhalter `{n}` trägt die Zahl.
const S_WEITERE: StringName = &"bm_weitere"
## Sprachschlüssel „Alles bearbeitet. Das Netz läuft.“ (GDD Entscheidungs-Oberfläche, Edge Cases).
const S_ALLES_BEARBEITET: StringName = &"bm_alles_bearbeitet"
## Platzhalter der Zahl in [constant S_WEITERE].
const PLATZHALTER_N: String = "{n}"

## Die angezeigte Liste hat eine neue Kopie übernommen; die Wurzel zeichnet neu.
signal uebernommen

var _quelle: Callable
var _texte: Callable
var _eintraege: Array[Brennpunkt] = []
var _gesamt: int = 0
var _offen: bool = false
var _snapshot_id: int = -1


## [param quelle]: `func(snapshot: Snapshot) -> BrennpunktListe` liest die Liste des Spielers aus einem Snapshot (nur
## lesend, Control Manifest). [param texte]: `func(schluessel: StringName) -> String` löst Sprachschlüssel auf.
func _init(quelle: Callable, texte: Callable) -> void:
	_quelle = quelle
	_texte = texte


## Öffnet die Liste und übernimmt die Liste aus [param snapshot] (Auslöser 1).
func oeffnen(snapshot: Snapshot) -> void:
	_offen = true
	_uebernehmen(snapshot)


## Schließt die Liste; die Kopie bleibt bis zum nächsten Öffnen stehen, wird aber nicht mehr übernommen.
func schliessen() -> void:
	_offen = false


## Ein Sheet über der Liste hat geschlossen (Auslöser 2): übernimmt die Liste aus [param snapshot], falls die Liste offen
## ist.
func sheet_geschlossen(snapshot: Snapshot) -> void:
	if _offen:
		_uebernehmen(snapshot)


## Eine Maßnahme wurde angenommen (Auslöser 3): übernimmt die Liste aus [param snapshot], falls die Liste offen ist.
func massnahme_angenommen(snapshot: Snapshot) -> void:
	if _offen:
		_uebernehmen(snapshot)


## Ein neuer Snapshot ohne Auslöser: Die angezeigte Liste bleibt unverändert (AC-43, Brennpunkte AC-34). Die Methode
## besteht, damit die Wurzel jeden Snapshot an jedes Bauteil reichen kann, ohne den Auslöser zu kennen.
func snapshot(_snapshot: Snapshot) -> void:
	pass


## Wahr, solange die Liste offen ist.
func offen() -> bool:
	return _offen


## Die übernommenen Einträge in der Reihenfolge von Brennpunkte und Maßnahmen (Kopie).
func eintraege() -> Array[Brennpunkt]:
	return _eintraege.duplicate()


## Kennung des Snapshots der letzten Übernahme; -1 vor der ersten.
func uebernommen_aus() -> int:
	return _snapshot_id


## Zahl der nicht gemeldeten Brennpunkte für „und N weitere“: `gesamt` minus Einträge, nie unter 0.
func weitere() -> int:
	return maxi(_gesamt - _eintraege.size(), 0)


## Text „und N weitere“; leer, wenn es keine weiteren gibt.
func weitere_text() -> String:
	var n: int = weitere()
	if n <= 0:
		return ""
	return String(_texte.call(S_WEITERE)).replace(PLATZHALTER_N, str(n))


## Wahr, wenn die übernommene Liste keine gemeldeten Brennpunkte enthält.
func leer() -> bool:
	return _eintraege.is_empty()


## Text „Alles bearbeitet. Das Netz läuft.“ bei leerer Liste, sonst leer.
func leer_text() -> String:
	return String(_texte.call(S_ALLES_BEARBEITET)) if leer() else ""


func _uebernehmen(snapshot: Snapshot) -> void:
	var liste: BrennpunktListe = _quelle.call(snapshot)
	_eintraege.clear()
	_gesamt = 0
	if liste != null:
		_eintraege.assign(liste.eintraege)
		_gesamt = liste.gesamt
	_snapshot_id = snapshot.snapshot_id if snapshot != null else -1
	uebernommen.emit()
