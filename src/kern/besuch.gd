## Besuch und `zuletzt_aktiv` (GDD Regel 17, ADR-0001 Entscheidung 3, Story 037).
##
## Ein Besuch ist die Zeit zwischen zwei Öffnen. Als Öffnen gilt jede Rückkehr nach mindestens
## `besuch_pause_s` ohne Rechnen; maßgeblich ist der Abstand der Uhr zum zuletzt BESTÄTIGTEN
## `zuletzt_aktiv`. Den Wert schreibt nur diese Klasse über [method SpeicherPort.klein_schreiben]:
## nach jedem festgestellten Öffnen, alle `zuletzt_aktiv_takt_s` Sekunden, nach jedem angenommenen
## Spielerkommando und beim Verstecken. Ein gescheitertes Schreiben wird beim nächsten Anlass wiederholt.
## Die Klasse liest nur die ihr übergebene Uhrzeit; der Host schreibt `zuletzt_aktiv` nie.
class_name Besuch
extends RefCounted

## Schlüssel des kleinen Eintrags.
const SCHLUESSEL: StringName = &"zuletzt_aktiv"

var _speicher: SpeicherPort
var _pause_s: int
var _takt_s: int
# Letzter bestätigter Wert; -1, solange keiner bekannt ist.
var _bestaetigt_s: int = -1
# Uhrzeit des letzten Schreibversuchs; -1 nach einem Scheitern oder ohne Versuch.
var _geschrieben_s: int = -1
var _offen: Dictionary = {}
var _sofort_id: int = -1
var _sofort_ergebnis: StringName = &""
var _nummer: int = 0
var _eingriff_im_besuch: bool = false
var _letzter_eingriff_s: int = -1


## [param speicher] nimmt die Schreibaufträge an; [param besuch_pause_s] und [param takt_s] sind
## die Klasse-B-Werte `besuch_pause_s` und `zuletzt_aktiv_takt_s` (Sekunden, aus der Regeldatei).
func _init(speicher: SpeicherPort, besuch_pause_s: int, takt_s: int) -> void:
	_speicher = speicher
	_pause_s = besuch_pause_s
	_takt_s = takt_s
	_speicher.geschrieben.connect(_auf_geschrieben)


## Übernimmt den geladenen Stand ([member LadeErgebnis.zuletzt_aktiv], -1 ohne Wert).
## [param letzter_eingriff_s] ist die Spielzeit des letzten Eingriffs im Log, -1 ohne Eingriff. Er
## gehört zum fortgesetzten Besuch, wenn zwischen ihm und `zuletzt_aktiv` weniger als
## `besuch_pause_s` liegen: jeder Eingriff schreibt `zuletzt_aktiv` mit, ein späteres Öffnen liegt
## mindestens eine Pause danach. Das gilt auch nach einem Neuladen vor dem ersten Takt (AC-67).
func laden(zuletzt_aktiv_s: int, letzter_eingriff_s: int = -1) -> void:
	_bestaetigt_s = zuletzt_aktiv_s
	_geschrieben_s = -1
	_letzter_eingriff_s = letzter_eingriff_s
	_eingriff_im_besuch = letzter_eingriff_s >= 0 and zuletzt_aktiv_s >= 0 \
			and zuletzt_aktiv_s - letzter_eingriff_s < _pause_s


## true, wenn die Uhr [param uhr_s] ein Öffnen ist: kein Wert bekannt oder Abstand mindestens
## `besuch_pause_s`. Ändert nichts.
func ist_oeffnen(uhr_s: int) -> bool:
	return _bestaetigt_s < 0 or uhr_s - _bestaetigt_s >= _pause_s


## Stellt ein Öffnen fest. Bei einem Öffnen beginnt ein neuer Besuch (kein Eingriff in ihm) und
## `zuletzt_aktiv` wird geschrieben; sonst setzt derselbe Besuch fort und nichts geschieht.
## Gibt true bei einem Öffnen zurück. Gilt für jeden Weg: Laden, Rückkehr aus Pausiert und
## Rückstand ohne Sichtbarkeitssignal.
func oeffnen_feststellen(uhr_s: int) -> bool:
	if not ist_oeffnen(uhr_s):
		return false
	_nummer += 1
	_eingriff_im_besuch = false
	_letzter_eingriff_s = -1
	_schreiben(uhr_s)
	return true


## Takt in Nachholen und Live: schreibt, wenn seit dem letzten Versuch `zuletzt_aktiv_takt_s` vergangen sind.
func takt(uhr_s: int) -> void:
	if _geschrieben_s < 0 or uhr_s - _geschrieben_s >= _takt_s:
		_schreiben(uhr_s)


## Beim Verstecken des Tabs.
func verstecken(uhr_s: int) -> void:
	_schreiben(uhr_s)


## Meldet ein angenommenes Spielerkommando; [param eingriff] sagt, ob es ein Eingriff war
## ([param zeit_s] seine Spielzeit). Schreibt `zuletzt_aktiv`.
func kommando_angenommen(uhr_s: int, eingriff: bool, zeit_s: int) -> void:
	if eingriff:
		eingriff_merken(zeit_s)
	_schreiben(uhr_s)


## Merkt einen Eingriff im laufenden Besuch, ohne zu schreiben (Wiedergabe beim Laden).
func eingriff_merken(zeit_s: int) -> void:
	_eingriff_im_besuch = true
	_letzter_eingriff_s = zeit_s


## true, wenn der laufende Besuch schon einen Eingriff trägt.
func hat_eingriff() -> bool:
	return _eingriff_im_besuch


## Spielzeit des letzten Eingriffs des Besuchs, -1 ohne.
func letzter_eingriff_s() -> int:
	return _letzter_eingriff_s


## Zähler der Besuche seit dem Anlegen dieser Instanz.
func nummer() -> int:
	return _nummer


## Zuletzt bestätigter Wert von `zuletzt_aktiv`, -1 ohne.
func bestaetigt_s() -> int:
	return _bestaetigt_s


func _schreiben(uhr_s: int) -> void:
	if not Spielzeit.ist_gueltig(uhr_s):
		return
	_sofort_id = -1
	var id: int = _speicher.klein_schreiben(SCHLUESSEL, uhr_s)
	_offen[id] = uhr_s
	_geschrieben_s = uhr_s
	# Antwortet der Speicher schon innerhalb des Aufrufs, war die ID beim Signal noch unbekannt.
	if _sofort_id == id:
		_auf_geschrieben(id, _sofort_ergebnis)


func _auf_geschrieben(auftrag_id: int, ergebnis: StringName) -> void:
	_sofort_id = auftrag_id
	_sofort_ergebnis = ergebnis
	if not _offen.has(auftrag_id):
		return
	var wert: int = _offen[auftrag_id]
	_offen.erase(auftrag_id)
	if ergebnis == &"ok":
		_bestaetigt_s = maxi(_bestaetigt_s, wert)
	else:
		_geschrieben_s = -1
