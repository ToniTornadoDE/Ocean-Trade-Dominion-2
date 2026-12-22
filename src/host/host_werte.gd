## Klasse-B-Werte des Hosts aus `assets/data/host/host_werte.json` (ADR-0004 §2: Zahlen als Text).
##
## Die Datei trägt die Werte der [Drosselung] (`drossel_fenster_s`, `drossel_faktor_pm`, `drossel_deckel_us`
## sowie optional `drossel_pause_s` und `akku_min_pm`), `leerlauf_takt_fps` des [HostTakt] und optional
## `sichtbar_luecke_ms` der [HostSichtbareZeit]. Fehlt ein optionaler Schlüssel, ist die Funktion aus (Wert 0).
## Ebenfalls optional: `datei_max_bytes`, die größte Datei, die „Datei wählen“ liest (ADR-0009 §13).
## Der Ladeweg liest nur Text; das Öffnen der Datei ist [method laden].
class_name HostWerte
extends RefCounted

## Pfad der Klasse-B-Datei des Hosts.
const PFAD: String = "res://assets/data/host/host_werte.json"
## Sichere Spanne von `leerlauf_takt_fps` über 0 (ADR-0003 §5).
const LEERLAUF_MIN_FPS: int = 10
const LEERLAUF_MAX_FPS: int = 60
## Sichere Spanne von `sichtbar_luecke_ms` in ms (ADR-0003, Tabelle der Stellschrauben).
const LUECKE_MIN_MS: int = 500
const LUECKE_MAX_MS: int = 5000
## Sichere Spanne von `datei_max_bytes` in Byte.
const DATEI_MIN_BYTES: int = 65536
const DATEI_MAX_BYTES: int = 67108864
const _SCHLUESSEL_DATEI: String = "datei_max_bytes"
const _SCHLUESSEL_LEERLAUF: String = "leerlauf_takt_fps"
const _SCHLUESSEL_LUECKE: String = "sichtbar_luecke_ms"
## Optionale Schlüssel der Drosselung ([constant Drosselung.Werte.aus_dictionary]).
const _OPTIONAL_DROSSEL: Array[String] = ["drossel_pause_s", "akku_min_pm"]

## Werte der Drosselung.
var drossel: Drosselung.Werte = null
## `Engine.max_fps` ohne offene Arbeit: 0 (kein Deckel) oder 10 bis 60.
var leerlauf_takt_fps: int = 0
## Lücke zwischen zwei Iterationen in ms, ab der der Host sie als Versteckt und wieder Sichtbar behandelt;
## 0 heißt: keine Lücken-Erkennung.
var sichtbar_luecke_ms: int = 0
## Größte Datei in Byte, die „Datei wählen“ liest; 0 heißt: keine Grenze bekannt, der Weg bleibt zu.
var datei_max_bytes: int = 0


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
	for name: String in _OPTIONAL_DROSSEL + [_SCHLUESSEL_LUECKE, _SCHLUESSEL_DATEI]:
		if not b.has(name):
			continue
		var g: GanzzahlErgebnis = Ganzzahl.lesen(b[name])
		if not g.ok:
			return null
		zahlen[StringName(name)] = g.wert
	var luecke: int = zahlen.get(StringName(_SCHLUESSEL_LUECKE), 0)
	if zahlen.has(StringName(_SCHLUESSEL_LUECKE)) and (luecke < LUECKE_MIN_MS or luecke > LUECKE_MAX_MS):
		return null
	var datei: int = zahlen.get(StringName(_SCHLUESSEL_DATEI), 0)
	if zahlen.has(StringName(_SCHLUESSEL_DATEI)) and (datei < DATEI_MIN_BYTES or datei > DATEI_MAX_BYTES):
		return null
	var w: HostWerte = HostWerte.new()
	w.datei_max_bytes = datei
	w.sichtbar_luecke_ms = luecke
	w.drossel = Drosselung.Werte.aus_dictionary(zahlen)
	w.leerlauf_takt_fps = zahlen[StringName(_SCHLUESSEL_LEERLAUF)]
	if w.drossel == null or not _leerlauf_gueltig(w.leerlauf_takt_fps):
		return null
	return w


static func _leerlauf_gueltig(fps: int) -> bool:
	return fps == 0 or (fps >= LEERLAUF_MIN_FPS and fps <= LEERLAUF_MAX_FPS)
