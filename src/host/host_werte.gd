## Klasse-B-Werte des Hosts aus `assets/data/host/host_werte.json` (ADR-0004 §2: Zahlen als Text).
##
## Die Datei trägt die drei Werte der [Drosselung] (`drossel_*`) und `leerlauf_takt_fps` des
## [HostTakt]. Der Ladeweg liest nur Text; das Öffnen der Datei ist [method laden].
class_name HostWerte
extends RefCounted

## Pfad der Klasse-B-Datei des Hosts.
const PFAD: String = "res://assets/data/host/host_werte.json"
## Sichere Spanne von `leerlauf_takt_fps` über 0 (ADR-0003 §5).
const LEERLAUF_MIN_FPS: int = 10
const LEERLAUF_MAX_FPS: int = 60
const _SCHLUESSEL_LEERLAUF: String = "leerlauf_takt_fps"

## Werte der Drosselung.
var drossel: Drosselung.Werte = null
## `Engine.max_fps` ohne offene Arbeit: 0 (kein Deckel) oder 10 bis 60.
var leerlauf_takt_fps: int = 0


## Liest [constant PFAD]; `null` bei fehlender oder ungültiger Datei.
static func laden() -> HostWerte:
	if not FileAccess.file_exists(PFAD):
		return null
	return aus_text(FileAccess.get_file_as_string(PFAD))


## Baut die Werte aus dem Text der Datei. `null`, wenn der Text kein JSON-Objekt mit `klasse_b` ist, ein
## Wert fehlt, keine Ganzzahl ist, die Drosselwerte nicht über 0 liegen oder `leerlauf_takt_fps` außerhalb
## von 0 und 10 bis 60 liegt.
static func aus_text(roh: String) -> HostWerte:
	var json: JSON = JSON.new()
	if json.parse(roh) != OK:
		return null
	var wurzel: Variant = json.data
	if not (wurzel is Dictionary) or not ((wurzel as Dictionary).get("klasse_b") is Dictionary):
		return null
	var b: Dictionary = (wurzel as Dictionary)["klasse_b"]
	var zahlen: Dictionary = {}
	var schluessel: Array[String] = [_SCHLUESSEL_LEERLAUF]
	for s: StringName in Drosselung.Werte.SCHLUESSEL:
		schluessel.append(String(s))
	for name: String in schluessel:
		var g: GanzzahlErgebnis = Ganzzahl.lesen(b.get(name))
		if not g.ok:
			return null
		zahlen[StringName(name)] = g.wert
	var w: HostWerte = HostWerte.new()
	w.drossel = Drosselung.Werte.aus_dictionary(zahlen)
	w.leerlauf_takt_fps = zahlen[StringName(_SCHLUESSEL_LEERLAUF)]
	if w.drossel == null or not _leerlauf_gueltig(w.leerlauf_takt_fps):
		return null
	return w


static func _leerlauf_gueltig(fps: int) -> bool:
	return fps == 0 or (fps >= LEERLAUF_MIN_FPS and fps <= LEERLAUF_MAX_FPS)
