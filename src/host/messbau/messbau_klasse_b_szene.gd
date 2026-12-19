## Messszene host/027 (AC-3): Startet den Host wie im Spiel und bewertet im Messbau-Export, ob die
## Klasse-B-Datei geladen wurde, die Kostensonde steht, die Messung des Einreihens läuft und `tests/*` fehlt.
## Sie gibt eine Konsolenzeile `MESSBAU_KLASSE_B {json}` aus; `urteil` ist `OK` oder `FEHLER`.
## Nur im Messbau (Feature-Tag `messbau`); sonst meldet sie `FEHLER` mit `messbau_tag=false`.
extends Control

## Eine Datei, die es nur unter `tests/*` gibt (Probe: im Messbau-Export darf sie fehlen).
const TESTS_PROBE: String = "res://tests/web/testgeruest_web.tscn"
const HOST_SZENE: String = "res://src/host/host.tscn"

@onready var _anzeige: Label = %Anzeige


func _ready() -> void:
	var host: Host = (load(HOST_SZENE) as PackedScene).instantiate()
	add_child(host)
	var b: Dictionary = bericht(host.start_ergebnis(), OS.has_feature("messbau"),
			FileAccess.file_exists(HostKlasseB.PFAD), FileAccess.file_exists(TESTS_PROBE))
	var text: String = zeile(b)
	print(text)
	_anzeige.text = text


## Baut den Bericht aus dem Startergebnis [param e] (darf `null` sein), dem Tag [param messbau_tag] und den
## Dateiproben: [param klasse_b_datei] (Klasse-B-Datei vorhanden), [param tests_im_export] (Probe aus `tests/*`).
static func bericht(e: Host.Ergebnis, messbau_tag: bool, klasse_b_datei: bool, tests_im_export: bool) -> Dictionary:
	var sonde: EreignisKostenSonde = e.kern.kosten_sonde() if e != null and e.kern != null else null
	var b: Dictionary = {
		"messbau_tag": messbau_tag,
		"klasse_b_datei": klasse_b_datei,
		"tests_im_export": tests_im_export,
		"startfehler": String(e.fehler) if e != null else "kein Ergebnis",
		"fehler_grund": e.fehler_grund if e != null else "",
		"sonde": sonde != null and sonde.aktiv(),
		"einreihen_messung": sonde != null and sonde.einreihen_beginnen() != EreignisKostenSonde.KEIN_START,
	}
	b["urteil"] = "OK" if ist_ok(b) else "FEHLER"
	return b


## `true`, wenn alle Bedingungen von AC-1 bis AC-3 im Bericht erfüllt sind.
static func ist_ok(b: Dictionary) -> bool:
	return b.get("messbau_tag", false) and b.get("klasse_b_datei", false) and not b.get("tests_im_export", true) \
			and b.get("startfehler", "x") == "" and b.get("sonde", false) and b.get("einreihen_messung", false)


## Konsolenzeile des Berichts.
static func zeile(b: Dictionary) -> String:
	return "MESSBAU_KLASSE_B " + JSON.stringify(b)
