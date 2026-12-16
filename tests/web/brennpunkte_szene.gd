## Testgeruest-Szene des Determinismus von Brennpunkte und Massnahmen (Story brennpunkte/018, AC-23 Web; nur im
## Preset `testbau`, Start ueber `?szene=brennpunkte`). Rechnet [BmDeterminismusLauf] zweimal (normale und
## umgekehrte Einfuegefolge, 1000 Lesungen nach jedem 50. Ereignis, sonst eine) und gibt je Lauf eine Zeile
## `BRENNPUNKTE_DET_JSON {...}` aus, danach `BRENNPUNKTE_DET_URTEIL GLEICH|ABWEICHEND`. Die Werte sind Text und
## Ganzzahlen (Pruefsummen SHA-256 ueber Listen, Kataloge, Log, P), der Vergleich mit dem Headless-Lauf geschieht ueber das JSON.
extends Control

const GoldenSzene := preload("res://tests/web/golden_run_szene.gd")
const LESUNGEN: int = 1000
const VOLL_JEDE: int = 50

@onready var _anzeige: Label = %Anzeige


func _ready() -> void:
	_anzeige.text = "Brennpunkte-Determinismus rechnet ..."
	await get_tree().process_frame
	await get_tree().process_frame
	var umgebung: String = "headless"
	if OS.has_feature("web"):
		umgebung = String(GoldenSzene.umgebung_aus_user_agent(str(JavaScriptBridge.eval("navigator.userAgent", true))))
	var normal: BmDeterminismusLauf.Ergebnis = BmDeterminismusLauf.laufen(false, LESUNGEN, VOLL_JEDE)
	print("BRENNPUNKTE_DET_JSON ", JSON.stringify(normal.als_wert(umgebung)))
	_anzeige.text = "Normaler Lauf fertig, umgekehrter Lauf rechnet ..."
	await get_tree().process_frame
	var umgekehrt: BmDeterminismusLauf.Ergebnis = BmDeterminismusLauf.laufen(true, LESUNGEN, VOLL_JEDE)
	var wert_u: Dictionary = umgekehrt.als_wert(umgebung)
	print("BRENNPUNKTE_DET_JSON_UMGEKEHRT ", JSON.stringify(wert_u))
	var gleich: bool = (normal.listen == umgekehrt.listen and normal.kataloge == umgekehrt.kataloge
			and normal.log == umgekehrt.log and normal.p == umgekehrt.p)
	var urteil: String = "GLEICH" if gleich else "ABWEICHEND"
	print("BRENNPUNKTE_DET_URTEIL ", urteil)
	_anzeige.text = "Brennpunkte-Determinismus fertig (%s): %s, E=%d, Zufall=%d, teil_still=%s" % [umgebung, urteil,
			normal.fehler, normal.zufallswerte, normal.teil_still_grenze]
