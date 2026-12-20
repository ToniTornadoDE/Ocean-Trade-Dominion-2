## Modulhülle des Nachweises (Nachweis Story 003, ADR-0006 §3, ADR-0005 §7): setzt den [NachweisPort] um, den der Kern
## als einzigen Weg zum Nachweis ruft. Der Nachweis ist kein registriertes Fachsystem ([Fachsystem]) und hat keinen
## Zustandsabschnitt; er sendet und prüft keine Kommandos und schreibt nie in Simulationszustand, Log oder Prüfsumme.
## Der Host meldet ihn vor dem Laden mit `Kern.nachweis_anmelden` an, höchstens einmal. Die Fensterdaten holt der Kern
## mit [method fensterdaten_lesen] und gibt sie nach dem Laden mit [method zuruecksetzen] zurück (nach der Gründung: null).
## Fachlogik folgt in den Stories 006 bis 018; Eingaben, die der Nachweis später braucht, kommen über den Konstruktor.
class_name Nachweis
extends NachweisPort

## Schlüssel der Liste offener Aufträge in den Fensterdaten (Port-Doku, simulationskern/054 AC-B15).
const SCHLUESSEL_AUFTRAEGE: StringName = &"auftraege"
## Rückgabe von [method naechste_grenze_s], wenn kein Fenster offen ist.
const KEINE_GRENZE: int = -1

## Die Fensterdaten als Wertbaum; `auftraege` ist eine Liste von Paaren `[t_z, eingriff_id]`.
var _fensterdaten: Dictionary = {}


func _init() -> void:
	_leeren()


## Ohne offenes Fenster -1 (Story 008 liefert das Fensterende).
func naechste_grenze_s() -> int:
	return KEINE_GRENZE


## Story 008.
func fensterende_erreicht(_t_ende: int, _vor_log_index: int, _sichten: LesesichtRegister) -> void:
	return


## Story 008.
func zielzeit_bestaetigt(_t_ziel: int) -> void:
	return


## Story 008.
func zwischenstand_angelegt(_t_z: int, _eingriff_log_index: int, _sichten: LesesichtRegister) -> void:
	return


## Liefert die neuen oder geänderten Kontrollaufträge; die Hülle kennt noch keine (Story 006).
func kommando_angenommen(_kommando: Kommando, _log_index: int, _zeit: int, _wirkung: Wirkung,
		_sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
	var leer: Array[KontrollAuftrag] = []
	return leer


## Story 010 ff.
func kontrolle_gestartet(_t_z: int, _ohne_eingriff: int, _versuch: int) -> void:
	return


## Story 018 (Einträge auf Gesehen werden Im Logbuch).
func besuch_begonnen(_spielzeit_s: int) -> void:
	return


## Story 010 ff.
func kontrolle_am_halt(_t_z: int, _ohne_eingriff: int, _t_ende: int, _sichten: LesesichtRegister) -> void:
	return


## Story 010 ff.
func kontrolle_nicht_ermittelt(_t_z: int, _ohne_eingriff: int, _grund: StringName) -> void:
	return


## Setzt die Fensterdaten nach dem Laden oder leert sie nach der Gründung ([param fensterdaten] = null). Ein Wert, der
## kein Wertbaum im Format von [method fensterdaten_lesen] ist, leert ebenfalls; unbrauchbare Paare in `auftraege` entfallen.
func zuruecksetzen(fensterdaten: Variant) -> void:
	_leeren()
	if not fensterdaten is Dictionary:
		return
	var roh: Dictionary = fensterdaten as Dictionary
	var kopie: Dictionary = roh.duplicate(true)
	var auftraege: Array = []
	var liste: Variant = kopie.get(SCHLUESSEL_AUFTRAEGE, null)
	if liste is Array:
		for paar: Variant in (liste as Array):
			if _ist_paar(paar):
				auftraege.append([(paar as Array)[0], (paar as Array)[1]])
	kopie[SCHLUESSEL_AUFTRAEGE] = auftraege
	_fensterdaten = kopie


## Liefert eine Kopie der Fensterdaten; ändert nichts. Solange kein Auftrag und kein weiterer Schlüssel vorliegt, liefert
## sie `null` („keine Fensterdaten“): Der Kern schreibt den Platz-Abschnitt `fenster` nur bei einem Dictionary und
## lässt ihn sonst weg (`Kern._fenster_abschnitt_anhaengen`).
func fensterdaten_lesen() -> Variant:
	if _ist_leer():
		return null
	return _fensterdaten.duplicate(true)


func _ist_leer() -> bool:
	return _fensterdaten.size() == 1 and (_fensterdaten[SCHLUESSEL_AUFTRAEGE] as Array).is_empty()


func _leeren() -> void:
	_fensterdaten = {SCHLUESSEL_AUFTRAEGE: []}


func _ist_paar(paar: Variant) -> bool:
	if not paar is Array:
		return false
	var a: Array = paar as Array
	return a.size() == 2 and typeof(a[0]) == TYPE_INT and typeof(a[1]) == TYPE_INT
