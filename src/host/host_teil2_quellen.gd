## Lesende Quellen für die Startbedingung der Führung im Spiel (einstieg/015, 018; GDD Einstieg Regel 9): Ruhe der
## Entscheidungs-Oberfläche, Lauf, Nachweis und Kern-Zustand. Hält nur Knoten der Darstellung und den Lesesicht-Port.
class_name HostTeil2Quellen
extends Teil2Quellen

## `func() -> bool`: „Was ist neu“ steht noch an (Regel 14); dann gilt für die Führung keine Ruhe. Ungültig ohne.
var neuigkeiten_stehen_an: Callable = Callable()

var _oberflaeche: Oberflaeche
var _zeitraffer: ZeitrafferZustand
var _lesesicht: LesesichtPort
var _sperre: HostEinstiegSperre
var _bewegung_reduziert: Callable
var _liste: Callable = Callable()
var _bearbeitet: Callable = Callable()
var _annehmbar: Callable = Callable()
var _gelesen: BrennpunktListe = null
var _gelesen_snapshot: int = -1


## [param bewegung_reduziert] ist `func() -> bool`.
func _init(oberflaeche: Oberflaeche, zeitraffer: ZeitrafferZustand, lesesicht: LesesichtPort, sperre: HostEinstiegSperre,
		bewegung_reduziert: Callable) -> void:
	_oberflaeche = oberflaeche
	_zeitraffer = zeitraffer
	_lesesicht = lesesicht
	_sperre = sperre
	_bewegung_reduziert = bewegung_reduziert


## Setzt die Brennpunktliste [param liste] `func(snapshot: Snapshot) -> BrennpunktListe` und je Brennpunkt die Fragen
## [param bearbeitet] und [param annehmbar] `func(brennpunkt: Brennpunkt) -> bool`. Ohne Aufruf ist die Liste leer.
func brennpunkte_setzen(liste: Callable, bearbeitet: Callable, annehmbar: Callable) -> void:
	_liste = liste
	_bearbeitet = bearbeitet
	_annehmbar = annehmbar
	_gelesen_snapshot = -1


## Der Brennpunkt an [param index] der Liste; `null` außerhalb.
func brennpunkt(index: int) -> Brennpunkt:
	var alle: Array[Brennpunkt] = _eintraege()
	return alle[index] if index >= 0 and index < alle.size() else null


## `true`, wenn die Liste einen Brennpunkt mit Art und Ort von [param bp] führt.
func steht_in_liste(bp: Brennpunkt) -> bool:
	return _eintraege().any(func(b: Brennpunkt) -> bool: return _schluessel(b) == _schluessel(bp))


## Art, Ort und Gründe aller Einträge in ihrer Reihenfolge; ändert sich mit der Liste, nicht mit der Schwere.
func liste_signatur() -> Array:
	return _eintraege().map(func(b: Brennpunkt) -> Array: return _schluessel(b) + [b.gruende])


func brennpunkte_anzahl() -> int:
	return _eintraege().size()


func ist_bearbeitet(index: int) -> bool:
	return _bearbeitet.call(brennpunkt(index))


func hat_annehmbare_massnahme(index: int) -> bool:
	return _annehmbar.call(brennpunkt(index))


static func _schluessel(b: Brennpunkt) -> Array:
	return [b.art, b.hafen, b.linie]


# Einmal je Snapshot gelesen.
func _eintraege() -> Array[Brennpunkt]:
	if not _liste.is_valid():
		return []
	var s: Snapshot = _lesesicht.snapshot()
	if _gelesen == null or s.snapshot_id != _gelesen_snapshot:
		_gelesen = _liste.call(s)
		_gelesen_snapshot = s.snapshot_id
	return _gelesen.eintraege


## Ruhe für die Führung: [method oberflaeche_in_ruhe], und „Was ist neu“ steht nicht mehr an (Regel 9).
func entscheidung_in_ruhe() -> bool:
	return oberflaeche_in_ruhe() and not (neuigkeiten_stehen_an.is_valid() and neuigkeiten_stehen_an.call())


## Kein Sheet, keine Folge nach der Rückkehr, keine Meldung und keine Sperre des Spielstands.
func oberflaeche_in_ruhe() -> bool:
	return _oberflaeche.offene_oberflaeche() == Oberflaeche.KEINE \
			and _oberflaeche.folge().schritt() == FolgeNachZeitraffer.Schritt.RUHE and not verdeckt()


## Meldung oder Sperre des Spielstands steht über der Karte.
func verdeckt() -> bool:
	return _sperre.sperrt(HostEinstiegSperre.MELDUNG) or _oberflaeche.sperre_ueber_der_karte().visible


## Lauf, Rückkehr-Ansicht oder Logbuch, auch ein „Öffnen“, das noch auf den Kern wartet.
func lauf_aktiv() -> bool:
	return _zeitraffer.zustand() != ZeitrafferZustand.Zustand.RUHE or _zeitraffer.oeffnen_wartet()


func nachweis_bereit() -> bool:
	var sicht: NachweisLesesicht = _lesesicht.nachweis_lesen(_lesesicht.snapshot()) as NachweisLesesicht
	return sicht != null and sicht.fenster.any(func(f: NachweisLesesicht.FensterSicht) -> bool:
		return f.zustand == NachweisZustand.Wert.BEREIT)


func kern_ist_live() -> bool:
	return _lesesicht.kern_status().zustand == KernZustand.LIVE


func bewegung_reduziert() -> bool:
	return _bewegung_reduziert.call()


func jetzt_ms() -> int:
	return Time.get_ticks_msec()
