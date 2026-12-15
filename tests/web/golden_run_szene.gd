## Testgeruest-Szene des Golden-Runs (Story simulationskern/043; nur im Preset `testbau`).
## Rechnet [GoldenRun] und gibt das Ergebnis-JSON als eine Zeile mit Praefix GOLDEN_RUN_JSON aus.
## Im Browser holt Playwright die Zeile aus der Konsole; am iPhone zeigt die Seite sie an und
## laedt sie per POST an `/protokoll` des Versuchsprotokoll-Servers hoch.
extends Control

## Umgebungsname im Ergebnis; der Browser-Treiber setzt ihn vor _ready ueber Metadaten,
## im Web-Build folgt er sonst dem User-Agent.
@export var umgebung: StringName = &"headless"

@onready var _anzeige: Label = %Anzeige


func _ready() -> void:
	_anzeige.text = "Golden-Run rechnet ..."
	await get_tree().process_frame
	await get_tree().process_frame
	if get_tree().root.has_meta(&"golden_umgebung"):
		umgebung = StringName(get_tree().root.get_meta(&"golden_umgebung") as String)
	elif OS.has_feature("web"):
		umgebung = umgebung_aus_user_agent(str(JavaScriptBridge.eval("navigator.userAgent", true)))
	var ergebnis: Dictionary = GoldenRun.ergebnis(umgebung)
	var json: String = JSON.stringify(ergebnis)
	print("GOLDEN_RUN_JSON ", json)
	_anzeige.text = "Golden-Run fertig (%s)\n%s" % [umgebung, zusammenfassung(ergebnis)]
	if OS.has_feature("web"):
		_hochladen(ergebnis)


## Umgebungsname nach Schema: "chrome" fuer Chrome/Chromium/Edge, "safari" fuer Safari (auch iOS-Browser,
## die auf WebKit laufen), sonst "chrome" (das Schema kennt nur chrome, safari, headless).
static func umgebung_aus_user_agent(user_agent: String) -> StringName:
	if user_agent.contains("iPhone") or user_agent.contains("iPad"):
		return &"safari"
	if user_agent.contains("Chrome/") or user_agent.contains("Chromium/"):
		return &"chrome"
	if user_agent.contains("Safari/") or user_agent.contains("AppleWebKit/"):
		return &"safari"
	return &"chrome"


## Eine lesbare Kurzfassung fuer die Anzeige: je Seed Pruefsumme und E, dazu die Sonden-Urteile.
static func zusammenfassung(ergebnis: Dictionary) -> String:
	var zeilen: PackedStringArray = []
	var sonden: Dictionary = ergebnis["sonden"]
	zeilen.append("breite_64: %s" % sonden["breite_64"])
	zeilen.append("murmur3 alle gleich: %s" % sonden["murmur3_alle_gleich"])
	for lauf: Dictionary in ergebnis["laeufe"]:
		zeilen.append("Seed %s\n  Summe %s\n  E %s" % [lauf["welt_seed"], lauf["pruefsumme"], lauf["e"]])
	return "\n".join(zeilen)


## Die Protokollzeile fuer den Server: `versuch` ist die ID, das Ergebnis-JSON haengt darunter.
static func protokollzeile(ergebnis: Dictionary, zeitstempel: int) -> Dictionary:
	return {"versuch": "golden-%s-%d" % [ergebnis["umgebung"], zeitstempel], "ergebnis": ergebnis}


## Schickt das Ergebnis per fetch an `/protokoll`; das Urteil erscheint in der Anzeige.
func _hochladen(ergebnis: Dictionary) -> void:
	var zeile: Dictionary = protokollzeile(ergebnis, int(Time.get_unix_time_from_system()))
	JavaScriptBridge.eval("window.__goldenPost=null; fetch('/protokoll',{method:'POST',headers:{'Content-Type':'application/json'},body:%s}).then(r=>r.json().then(j=>{window.__goldenPost='OK '+j.datei})).catch(e=>{window.__goldenPost='FEHLER '+e})" % JSON.stringify(JSON.stringify(zeile)), true)
	for _i: int in 100:
		await get_tree().create_timer(0.1).timeout
		var stand: Variant = JavaScriptBridge.eval("window.__goldenPost", true)
		if stand != null:
			_anzeige.text += "\n\nUpload: %s" % str(stand)
			print("GOLDEN_RUN_UPLOAD ", str(stand))
			return
	_anzeige.text += "\n\nUpload: KEINE ANTWORT"
	print("GOLDEN_RUN_UPLOAD KEINE ANTWORT")
