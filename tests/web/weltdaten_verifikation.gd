## Prüfszene der Web-Verifikation der Datenschicht (Weltdaten Story 005, ADR-0004 Engine
## Compatibility (2) und (3)). Sie rechnet den Abdruck der festen Eingabe aus Story 004 und
## vergleicht ihn mit dem headless-Referenzwert. Dazu misst sie Größe und SHA-256 einer
## Beispieldatei unter `assets/data/`, so wie sie im Paket liegt, und prüft, dass keine
## `.import`-Datei daneben liegt. Erreichbar im Preset `testbau` über `?szene=weltdaten`;
## Konsolenzeilen `WELTDATEN_WEB: ...`. Den Quellwert der Datei vergleicht der Beleg.
extends Control

## Beispieldatei unter `assets/data/`, deren Bytes im Paket gemessen werden.
const BEISPIELDATEI: String = "res://assets/data/spielstand/spielstand_werte.json"
## Präfix jeder Konsolenzeile.
const PRAEFIX: String = "WELTDATEN_WEB: "

@onready var _anzeige: Label = %Anzeige


func _ready() -> void:
	var zeilen: PackedStringArray = zeilen(messen())
	_anzeige.text = "Web-Verifikation Weltdaten (Story 005)\n" + "\n".join(zeilen)
	for zeile: String in zeilen:
		print(zeile)


## Misst Abdruck und Beispieldatei. Schlüssel: `abdruck`, `referenz`, `abdruck_gleich`,
## `datei_lesbar`, `groesse`, `sha256`, `import_datei`, `plattform`.
static func messen() -> Dictionary:
	var abdruck: String = Abdruck.rechnen(AbdruckReferenz.eingabe())
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(BEISPIELDATEI)
	return {
		"abdruck": abdruck,
		"referenz": AbdruckReferenz.ABDRUCK,
		"abdruck_gleich": abdruck == AbdruckReferenz.ABDRUCK,
		"datei_lesbar": not bytes.is_empty(),
		"groesse": bytes.size(),
		"sha256": sha256(bytes),
		"import_datei": FileAccess.file_exists(BEISPIELDATEI + ".import"),
		"plattform": "web" if OS.has_feature("web") else "headless",
	}


## Die Konsolenzeilen zu einer Messung; die letzte trägt das Urteil.
static func zeilen(messung: Dictionary) -> PackedStringArray:
	var datei_ok: bool = messung["datei_lesbar"] as bool and not messung["import_datei"] as bool
	var gesamt: bool = messung["abdruck_gleich"] as bool and datei_ok
	return PackedStringArray([
		PRAEFIX + "PLATTFORM %s" % messung["plattform"],
		PRAEFIX + "ABDRUCK abdruck=%s referenz=%s gleich=%s" % [
				messung["abdruck"], messung["referenz"], str(messung["abdruck_gleich"]).to_lower()],
		PRAEFIX + "DATEI %s groesse=%d sha256=%s import_datei=%s" % [
				BEISPIELDATEI, messung["groesse"] as int, messung["sha256"],
				str(messung["import_datei"]).to_lower()],
		PRAEFIX + "ENDE urteil=%s" % ("BESTANDEN" if gesamt else "BEFUND"),
	])


## SHA-256 einer Bytefolge als 64 Hex-Zeichen klein.
static func sha256(bytes: PackedByteArray) -> String:
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	if not bytes.is_empty():
		ctx.update(bytes)
	return ctx.finish().hex_encode()
