## Das offene Fenster eines Eingriffs auf der Seite des Kerns (GDD Regel 17, Story 037).
##
## Das Fenster beginnt mit dem Zwischenstand des ersten Eingriffs eines Besuchs. Es endet beim ersten
## Öffnen mindestens `fenster_min_s` nach dem letzten Eingriff des Besuchs, spätestens `fenster_max_s`
## nach dem Zwischenstand, oder sofort bei einem neuen Eingriff eines späteren Besuchs. Der Wert
## `fenster_max_s` wird beim Anlegen festgeschrieben (er steht in der Marke `zwischenstand_hier`);
## eine geänderte Klasse-B-Datei verschiebt das laufende Fenster nicht. Das Sichern des Hauptwerts
## ist Sache des Nachweises (Story 038, 040); diese Klasse sagt nur, wann ein Fenster endet.
class_name Fenster
extends RefCounted

## Schlüssel des kleinen Eintrags für die bestätigte Zielzeit eines endenden Fensters.
const SCHLUESSEL_ZIELZEIT: StringName = &"zielzeit"

var _speicher: SpeicherPort
var _nachweis: NachweisPort
var _min_s: int
var _offen: bool = false
var _t_z: int = 0
var _max_s: int = 0
var _letzter_eingriff_s: int = -1
# Festes Ende (Zielzeit eines Öffnens); -1, solange keines feststeht.
var _t_ende: int = -1
var _zielzeit_ids: Dictionary = {}
var _oeffnen_aufrufe: int = 0
var _frist: JournalFrist = null
var _sofort_id: int = -1
var _sofort_ergebnis: StringName = &""


## [param fenster_min_s] ist der Klasse-B-Wert (Sekunden). [param nachweis] darf null sein.
func _init(speicher: SpeicherPort, nachweis: NachweisPort, fenster_min_s: int) -> void:
	_speicher = speicher
	_nachweis = nachweis
	_min_s = fenster_min_s
	_speicher.geschrieben.connect(_auf_geschrieben)


## Bindet die Frist auf kleine Einträge (Story 028): Die Zielzeit geht dann über
## [method JournalFrist.klein_schreiben]. Bis zur Bestätigung rechnet der Aufrufer nicht; bleibt sie aus oder
## scheitert das Schreiben, geht der Kern nach Pausiert („Sichern hängt“). Gemeldet wird die Zielzeit erst
## nach der Bestätigung.
func frist_anbinden(frist: JournalFrist) -> void:
	_frist = frist
	_frist.klein_bestaetigt.connect(_auf_klein_bestaetigt)


## Übernimmt beim Laden die bestätigte Zielzeit aus dem kleinen Eintrag ([member LadeErgebnis.zielzeit], -1 ohne).
## Ein offenes Fenster endet dann an derselben Zielzeit wie vor dem Schließen; der Kern meldet sie dem
## Nachweis (ADR-0001 Entscheidung 3). Ohne offenes Fenster oder ohne Zielzeit geschieht nichts.
func zielzeit_uebernehmen(ziel_s: int) -> void:
	if not _offen or ziel_s < 0:
		return
	_t_ende = ziel_s
	if _nachweis != null:
		_nachweis.zielzeit_bestaetigt(ziel_s)


## Öffnet ein Fenster ab dem Zwischenstand [param t_z_s] mit dem festgeschriebenen [param max_s].
## Ein noch offenes Fenster wird ersetzt; der Aufrufer schließt es vorher.
func anlegen(t_z_s: int, max_s: int) -> void:
	_offen = true
	_t_z = t_z_s
	_max_s = max_s
	_letzter_eingriff_s = t_z_s
	_t_ende = -1


## Der Fensterzustand für den Platz (Abschnitt `fenster` Version 2, Eintrag `kern`): `[t_z, max_s,
## letzter_eingriff_s, t_ende]`; ohne offenes Fenster leer.
func zustand_lesen() -> Array:
	if not _offen:
		return []
	return [_t_z, _max_s, _letzter_eingriff_s, _t_ende]


## true, wenn [param werte] ein lesbarer Eintrag `kern` ist: leer oder vier ganze Zahlen mit `t_z` und `max_s`
## ab 0. Der Kern prüft das vor dem Laden, damit ein beschädigter Eintrag nichts halb verändert.
static func zustand_gueltig(werte: Array) -> bool:
	if werte.is_empty():
		return true
	if werte.size() != 4:
		return false
	for wert: Variant in werte:
		if typeof(wert) != TYPE_INT:
			return false
	return (werte[0] as int) >= 0 and (werte[1] as int) >= 0


## Baut das Fenster aus dem Eintrag `kern` des Platzes ([method zustand_lesen]) wieder auf. Ein leerer Eintrag
## lässt das Fenster geschlossen. Gibt false zurück, wenn der Eintrag weder leer ist noch vier ganze Zahlen mit
## `t_z` und `max_s` ab 0 trägt; das Fenster bleibt dann unverändert.
func zustand_setzen(werte: Array) -> bool:
	if not zustand_gueltig(werte):
		return false
	if werte.is_empty():
		_offen = false
		return true
	_offen = true
	_t_z = werte[0] as int
	_max_s = werte[1] as int
	_letzter_eingriff_s = werte[2] as int
	_t_ende = werte[3] as int
	return true


## Zahl der Aufrufe von [method oeffnen] seit dem Anlegen dieser Instanz, auch der wirkungslosen (Beobachtung).
func oeffnen_aufrufe() -> int:
	return _oeffnen_aufrufe


## true, solange das Fenster nicht durch einen neuen Eingriff geschlossen wurde.
func ist_offen() -> bool:
	return _offen


## Spielzeit des Zwischenstands.
func t_z() -> int:
	return _t_z


## Festgeschriebener Wert von `fenster_max_s`.
func max_s() -> int:
	return _max_s


## Späteste Spielzeit des Fensters: Zwischenstand plus festgeschriebenes `fenster_max_s`.
func grenze_s() -> int:
	return _t_z + _max_s


## Festes Ende aus einem Öffnen oder einem neuen Eingriff; -1, solange keines feststeht.
func t_ende() -> int:
	return _t_ende


## Meldet einen weiteren Eingriff desselben Besuchs.
func eingriff_melden(zeit_s: int) -> void:
	_letzter_eingriff_s = maxi(_letzter_eingriff_s, zeit_s)


## Ein Öffnen mit der bestätigten Zielzeit [param ziel_s]. Liegt es mindestens `fenster_min_s` nach dem
## letzten Eingriff, endet das Fenster an der Zielzeit (am Rand `grenze_s`, wenn diese früher liegt):
## Die Zielzeit geht in den kleinen Eintrag, und erst nach seiner Bestätigung ruft der Kern
## [method NachweisPort.zielzeit_bestaetigt]. Davor ist das Öffnen ein Blick und das Fenster läuft
## weiter. Gibt true zurück, wenn das Fenster endet.
func oeffnen(ziel_s: int) -> bool:
	_oeffnen_aufrufe += 1
	if not _offen or _t_ende >= 0:
		return false
	var ende: int = mini(ziel_s, grenze_s())
	if ziel_s - _letzter_eingriff_s < _min_s and ziel_s <= grenze_s():
		return false
	_t_ende = ende
	if _frist != null:
		_frist.klein_schreiben(SCHLUESSEL_ZIELZEIT, ende)
		return true
	_sofort_id = -1
	var id: int = _speicher.klein_schreiben(SCHLUESSEL_ZIELZEIT, ende)
	_zielzeit_ids[id] = ende
	# Antwortet der Speicher schon innerhalb des Aufrufs, war die ID beim Signal noch unbekannt.
	if _sofort_id == id:
		_auf_geschrieben(id, _sofort_ergebnis)
	return true


## Ein neuer Eingriff eines späteren Besuchs schließt das Fenster sofort, auch vor `fenster_min_s`.
## Gibt die Spielzeit des Endes zurück: das feste Ende, sonst [param zeit_s]; -1 ohne offenes Fenster.
func schliessen(zeit_s: int) -> int:
	if not _offen:
		return -1
	_offen = false
	if _t_ende < 0:
		_t_ende = zeit_s
	return _t_ende


func _auf_geschrieben(auftrag_id: int, ergebnis: StringName) -> void:
	_sofort_id = auftrag_id
	_sofort_ergebnis = ergebnis
	if not _zielzeit_ids.has(auftrag_id):
		return
	var ziel: int = _zielzeit_ids[auftrag_id]
	_zielzeit_ids.erase(auftrag_id)
	if ergebnis == &"ok" and _nachweis != null:
		_nachweis.zielzeit_bestaetigt(ziel)


func _auf_klein_bestaetigt(schluessel: StringName) -> void:
	if schluessel == SCHLUESSEL_ZIELZEIT and _t_ende >= 0 and _nachweis != null:
		_nachweis.zielzeit_bestaetigt(_t_ende)
