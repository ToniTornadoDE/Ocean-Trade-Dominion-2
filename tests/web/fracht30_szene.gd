## Testgeruest-Szene der Ereigniskosten (Story fracht/029 AC-B1; nur im Preset `testbau`, Start ueber
## `?szene=fracht30`). Rechnet [Fracht30Lauf] (30 Tage, echter Kern, echte Systeme, Messbau-Sonde) tageweise,
## zeigt Anzahl, Summe und Maximum je Ereignisart auf der Seite und schickt das Ergebnis per POST an `/protokoll`.
## Zwischen den Tagen gibt die Szene Bilder frei, damit der Safari-Tab nicht am Stueck blockiert.
extends Control

const GoldenSzene := preload("res://tests/web/golden_run_szene.gd")

## Umgebungsname im Ergebnis; im Web-Build folgt er dem User-Agent.
@export var umgebung: StringName = &"headless"

@onready var _anzeige: Label = %Anzeige


func _ready() -> void:
	_anzeige.text = "Ereigniskosten: Aufbau ..."
	await get_tree().process_frame
	await get_tree().process_frame
	if OS.has_feature("web"):
		umgebung = GoldenSzene.umgebung_aus_user_agent(str(JavaScriptBridge.eval("navigator.userAgent", true)))
	var lauf: Fracht30Lauf = Fracht30Lauf.new()
	if lauf.aufbauen():
		for tag: int in Fracht30Lauf.TAGE:
			_anzeige.text = "Ereigniskosten: Tag %d von %d ..." % [tag + 1, Fracht30Lauf.TAGE]
			await get_tree().process_frame
			lauf.tag_laufen()
	var ergebnis: Dictionary = lauf.ergebnis(umgebung)
	print("FRACHT30_JSON ", JSON.stringify(ergebnis))
	_anzeige.text = "Ereigniskosten fertig (%s)\n%s" % [umgebung, Fracht30Lauf.zusammenfassung(ergebnis)]
	if OS.has_feature("web"):
		_hochladen(ergebnis)


## Schickt das Ergebnis per fetch an `/protokoll`; das Urteil erscheint in der Anzeige.
func _hochladen(ergebnis: Dictionary) -> void:
	var zeile: Dictionary = Fracht30Lauf.protokollzeile(ergebnis, int(Time.get_unix_time_from_system()))
	JavaScriptBridge.eval("window.__fracht30Post=null; fetch('/protokoll',{method:'POST',headers:{'Content-Type':'application/json'},body:%s}).then(r=>r.json().then(j=>{window.__fracht30Post='OK '+j.datei})).catch(e=>{window.__fracht30Post='FEHLER '+e})" % JSON.stringify(JSON.stringify(zeile)), true)
	for _i: int in 100:
		await get_tree().create_timer(0.1).timeout
		var stand: Variant = JavaScriptBridge.eval("window.__fracht30Post", true)
		if stand != null:
			_anzeige.text += "\n\nUpload: %s" % str(stand)
			print("FRACHT30_UPLOAD ", str(stand))
			return
	_anzeige.text += "\n\nUpload: KEINE ANTWORT"
	print("FRACHT30_UPLOAD KEINE ANTWORT")
