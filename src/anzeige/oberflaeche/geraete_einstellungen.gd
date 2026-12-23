## Geräte-Einstellungen der Entscheidungs-Oberfläche (EO Story 020; GDD Regeln 24 und 25, AC-46, AC-48;
## TR-oberflaeche-013; ADR-0009 §7, §8, Schriftskalierung).
##
## Hält „Bewegung reduzieren“ (System / An / Aus) und die Textgröße als Stufe aus `textgroesse_stufen`. Beide liegen im
## Geräte-Speicher des [PlattformPort] ([method PlattformPort.geraet_lesen], [method PlattformPort.geraet_schreiben]),
## nie im Spielstand: Diese Klasse ist keine Abschnittsquelle des Spielstands, darum stehen die Werte weder im Export
## noch in der Welt-Datei und überleben „Neue Welt“ und Import.
##
## Scheitert das Schreiben, gilt die Wahl trotzdem sofort bis zum Neuladen; [method nur_bis_neuladen] meldet das für
## die Lesezeile. Karte, Zeitraffer und Oberfläche lesen nur den wirksamen Wert [method bewegung_reduziert] und den
## Schriftfaktor [method schrift_faktor_pm]; Änderungen melden [signal bewegung_geaendert] und
## [signal schrift_geaendert] synchron, damit sie im nächsten Bild wirken. Kein `Node`, kein Kommando an den Kern.
class_name GeraeteEinstellungen
extends RefCounted

## Der wirksame Wert von „Bewegung reduzieren“ hat sich geändert (Wahl oder Systemwert).
signal bewegung_geaendert(reduziert: bool)
## Der wirksame Schriftfaktor (Promille, 1000 = 100 %) hat sich geändert.
signal schrift_geaendert(faktor_pm: int)
## Die Lesezeile wechselt auf „Gilt nur bis zum Neuladen.“ (ein Schreiben ist gescheitert).
signal speicherort_geaendert(nur_bis_neuladen: bool)

## Einziger Schlüssel im Geräte-Speicher (ADR-0009 §8, Ausnahme im Control-Manifest; Quelle [WebPlattform]).
## Inhalt ist ein JSON-Objekt mit Version, als Ganzes ersetzt, z. B.
## `{"v":1,"bewegung_reduzieren":"system","textgroesse":100,"neu_gesehen":"0.1.0"}`.
const SCHLUESSEL: String = WebPlattform.GERAET_SCHLUESSEL
## Version des gespeicherten Objekts.
const VERSION: int = 1
## Feld für „Bewegung reduzieren“ (`system`, `an` oder `aus`).
const FELD_BEWEGUNG: String = "bewegung_reduzieren"
## Feld für die Textgröße (Prozent als ganze Zahl); steht nur da, wenn das Feld „Textgröße“ existiert (ADR-0009 §11).
const FELD_TEXTGROESSE: String = "textgroesse"
## Feld für die zuletzt in „Was ist neu“ gesehene Version des Spiels (Einstieg Regel 14); fehlt, solange nichts gemerkt ist.
const FELD_NEU_GESEHEN: String = "neu_gesehen"
## Wahl „System“ (Vorgabe): folgt `PlattformLage.reduzierte_bewegung_system`.
const SYSTEM: StringName = &"system"
## Wahl „An“: Bewegung immer reduziert.
const AN: StringName = &"an"
## Wahl „Aus“: Bewegung nie reduziert.
const AUS: StringName = &"aus"
## Die drei Wahlen in Reihenfolge der Segmente (E9).
const WAHLEN: Array[StringName] = [SYSTEM, AN, AUS]

var _plattform: PlattformPort = null
var _stufen: PackedInt32Array = PackedInt32Array()
var _bewegung: StringName = SYSTEM
# Gewählte Stufe in Prozent; 0 = keine gültige Wahl, es gilt der Startwert.
var _textgroesse: int = 0
# Gemerkte Version; leer ohne gültigen Eintrag.
var _neu_gesehen: String = ""
var _nur_bis_neuladen: bool = false
var _letzt_reduziert: bool = false
var _letzt_faktor_pm: int = 0


## Liest beide Werte aus dem Geräte-Speicher von [param plattform]; fehlt ein Eintrag oder ist er ungültig, gilt
## „System“ beziehungsweise der Startwert. [param stufen] ist `textgroesse_stufen` (siehe [method stufen_gueltig]).
func _init(plattform: PlattformPort, stufen: PackedInt32Array) -> void:
	assert(stufen_gueltig(stufen), "textgroesse_stufen ungültig")
	_plattform = plattform
	_stufen = stufen
	var gespeichert: Dictionary = _gespeichert_lesen()
	var roh_b: Variant = gespeichert.get(FELD_BEWEGUNG)
	if roh_b is String and WAHLEN.has(StringName(roh_b)):
		_bewegung = StringName(roh_b)
	var roh_t: Variant = gespeichert.get(FELD_TEXTGROESSE)
	if roh_t is float and is_equal_approx(roh_t, roundf(roh_t)) and _stufen.has(int(roh_t)):
		_textgroesse = int(roh_t)
	_neu_gesehen = _version_aus(gespeichert)
	_letzt_reduziert = bewegung_reduziert()
	_letzt_faktor_pm = schrift_faktor_pm()
	_plattform.lage_geaendert.connect(_lage_neu)


## Wahr, wenn [param stufen] die sichere Spanne von `textgroesse_stufen` einhält: 4 bis 7 Stufen, streng aufsteigend,
## erste 100, letzte 200 (GDD Regel 25, Tuning Knob).
static func stufen_gueltig(stufen: PackedInt32Array) -> bool:
	if stufen.size() < 4 or stufen.size() > 7 or stufen[0] != 100 or stufen[stufen.size() - 1] != 200:
		return false
	for i: int in range(1, stufen.size()):
		if stufen[i] <= stufen[i - 1]:
			return false
	return true


## Die gewählte Stufe von „Bewegung reduzieren“ ([constant SYSTEM], [constant AN] oder [constant AUS]).
func bewegung_wahl() -> StringName:
	return _bewegung


## Der wirksame Wert: bei „System“ der Wert der Plattform, sonst die Wahl. Karte und Zeitraffer lesen nur diesen.
func bewegung_reduziert() -> bool:
	if _bewegung == AN:
		return true
	if _bewegung == AUS:
		return false
	return _plattform.lage().reduzierte_bewegung_system


## Wählt [param wahl] und schreibt sie in den Geräte-Speicher. Die Wahl wirkt sofort, auch wenn das Schreiben scheitert;
## dann gilt sie bis zum Neuladen. `false`, wenn [param wahl] unbekannt ist oder nicht gespeichert wurde.
func bewegung_waehlen(wahl: StringName) -> bool:
	if not WAHLEN.has(wahl):
		return false
	_bewegung = wahl
	var gespeichert: bool = _speichern()
	_nach_wahl(gespeichert)
	return gespeichert


## Die Stufen von `textgroesse_stufen` in Prozent.
func textgroesse_stufen() -> PackedInt32Array:
	return _stufen


## Wahr, wenn das Sheet das Feld „Textgröße“ zeigt: nur, wenn die Plattform die Textgröße des Systems nicht liefert.
func textgroesse_feld_sichtbar() -> bool:
	return not _plattform.lage().schrift_system_lesbar


## Startwert in Prozent: die lesbare Systemgröße, abgerundet auf eine Stufe, mindestens die erste und höchstens die
## letzte Stufe; ohne lesbare Systemgröße die erste Stufe (Regel 25, Edge Cases Textgröße).
func textgroesse_startwert() -> int:
	var lage: PlattformLage = _plattform.lage()
	if not lage.schrift_system_lesbar:
		return _stufen[0]
	var prozent: int = lage.schrift_faktor_pm / 10
	var wert: int = _stufen[0]
	for s: int in _stufen:
		if s <= prozent:
			wert = s
	return wert


## Die geltende Textgröße in Prozent: ohne Feld der Startwert aus dem System, mit Feld die gewählte Stufe oder der
## Startwert.
func textgroesse_prozent() -> int:
	if not textgroesse_feld_sichtbar() or _textgroesse == 0:
		return textgroesse_startwert()
	return _textgroesse


## Der wirksame Schriftfaktor in Promille (1000 = 100 %); alle Schriftrollen skalieren mit ihm.
func schrift_faktor_pm() -> int:
	return textgroesse_prozent() * 10


## Wählt die Stufe [param prozent] und schreibt sie in den Geräte-Speicher; wirkt sofort, ohne Bestätigen. `false`,
## wenn [param prozent] keine Stufe ist oder nicht gespeichert wurde.
func textgroesse_waehlen(prozent: int) -> bool:
	if not _stufen.has(prozent):
		return false
	_textgroesse = prozent
	var gespeichert: bool = _speichern()
	_nach_wahl(gespeichert)
	return gespeichert


## Die zuletzt in „Was ist neu“ gesehene Version (Einstieg Regel 14); leer, wenn nichts Gültiges gemerkt ist.
func neu_gesehen() -> String:
	return _neu_gesehen


## Merkt [param version] als gesehen; eine ältere als die gemerkte ändert nichts. `false`, wenn das Schreiben scheitert:
## Dann bleibt der bisherige Wert, und die Lesezeile zum Speicherort ändert sich nicht.
func neu_gesehen_merken(version: String) -> bool:
	if Neuigkeiten.vergleichen(version, _neu_gesehen) <= 0:
		return true
	var vorher: String = _neu_gesehen
	_neu_gesehen = version
	if _speichern():
		return true
	_neu_gesehen = vorher
	return false


## Wahr, sobald in dieser Sitzung ein Schreiben gescheitert ist: Die Lesezeile lautet dann „Gilt nur bis zum
## Neuladen.“ statt „Gilt nur auf diesem Gerät.“ (Regel 24, UR4).
func nur_bis_neuladen() -> bool:
	return _nur_bis_neuladen


# Liest das Objekt unter [constant SCHLUESSEL]; leer, wenn es fehlt, kein Objekt ist oder eine andere Version trägt.
func _gespeichert_lesen() -> Dictionary:
	var roh: String = _plattform.geraet_lesen(SCHLUESSEL)
	if roh.is_empty():
		return {}
	var d: Variant = JSON.parse_string(roh)
	if not d is Dictionary or d.get("v") != float(VERSION):
		return {}
	return d


# Ersetzt das Objekt unter [constant SCHLUESSEL] als Ganzes; `textgroesse` nur, wenn das Feld existiert und gewählt ist.
func _speichern() -> bool:
	var d: Dictionary = {"v": VERSION, FELD_BEWEGUNG: String(_bewegung)}
	if textgroesse_feld_sichtbar() and _textgroesse != 0:
		d[FELD_TEXTGROESSE] = _textgroesse
	# Ein anderer Tab kann inzwischen eine neuere Version gemerkt haben; das Ersetzen darf sie nicht zurücknehmen.
	var dort: String = _version_aus(_gespeichert_lesen())
	if Neuigkeiten.vergleichen(dort, _neu_gesehen) > 0:
		_neu_gesehen = dort
	if not _neu_gesehen.is_empty():
		d[FELD_NEU_GESEHEN] = _neu_gesehen
	return _plattform.geraet_schreiben(SCHLUESSEL, JSON.stringify(d))


static func _version_aus(gespeichert: Dictionary) -> String:
	var roh: Variant = gespeichert.get(FELD_NEU_GESEHEN)
	return roh if roh is String and Neuigkeiten.ist_nummer(roh) else ""


func _nach_wahl(gespeichert: bool) -> void:
	if not gespeichert and not _nur_bis_neuladen:
		_nur_bis_neuladen = true
		speicherort_geaendert.emit(true)
	_melden()


func _lage_neu(_lage: PlattformLage) -> void:
	_melden()


func _melden() -> void:
	var reduziert: bool = bewegung_reduziert()
	if reduziert != _letzt_reduziert:
		_letzt_reduziert = reduziert
		bewegung_geaendert.emit(reduziert)
	var faktor: int = schrift_faktor_pm()
	if faktor != _letzt_faktor_pm:
		_letzt_faktor_pm = faktor
		schrift_geaendert.emit(faktor)
