## Beleg-Skript: misst das Startbudget der Regeldaten-Prüfung (Weltdaten Story 011, GDD AC-28,
## ADR-0004 Abschnitt 8). Summe über 100 Läufe geteilt durch 100. Der Ladeweg entspricht dem des Hosts
## (`Host.starten`): `RegeldatenLader.laden` mit Vorgaben und Stellschrauben aus `assets/data/` (Stufen 1
## bis 5), danach `Darstellung.aus_text` (Stufe 6, Hausfarben-Leser mit dem Text von `hausfarben.json`,
## falls die Datei existiert). Posten: Stufen 1 bis 3 (Lader ohne Klasse B), Stufen 4 und 5 (Unterschied
## des Laders mit und ohne Vorgaben und Stellschrauben), Stufe 6. Die Schranke gilt für die Summe.
## Zusätzlich gemessen und nicht Teil der Schranke: die echten Dateien aus `assets/data/`.
## Läuft nicht in der Unit-Suite: eine Wanduhr-Messung ist nicht deterministisch (Coding Standards).
## Aufruf: `.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . -s tools/ci/weltdaten_startbudget.gd`
## Exit 0, wenn beide Summen unter der Schwelle liegen, sonst 1. Das Budget gilt für das iPhone;
## dieser Lauf ist nur ein Richtwert vom Entwicklungsrechner (Beleg: production/qa/evidence/weltdaten-startbudget.md).
extends SceneTree

const _LAEUFE: int = 100
## Schwelle MVP-Umfang in ms (vorläufig, ADR-0004 Abschnitt 8).
const _SCHWELLE_MVP_MS: float = 100.0
## Schwelle bei 25 Häfen und 300 Distanzen in ms (vorläufig).
const _SCHWELLE_GROSS_MS: float = 250.0
const _PFAD_REGELDATEN: String = "res://assets/data/regeldaten/regeldaten.json"
const _PFAD_VORGABEN: String = "res://assets/data/stellschrauben/vorgaben.json"
const _PFAD_STELLSCHRAUBEN: String = "res://assets/data/stellschrauben/stellschrauben.json"
const _PFAD_DARSTELLUNG: String = "res://assets/data/darstellung/weltkarte.json"
const _PFAD_HAUSFARBEN: String = "res://assets/data/darstellung/hausfarben.json"


func _init() -> void:
	var vorgaben: String = _datei(_PFAD_VORGABEN)
	var schrauben: String = _datei(_PFAD_STELLSCHRAUBEN)
	var hausfarben: String = _datei(_PFAD_HAUSFARBEN)
	print("STARTBUDGET laeufe=%d hausfarben_datei=%s" % [_LAEUFE, "ja" if hausfarben != "" else "nein"])
	var mvp: Dictionary = _posten(WeltKatalogFabrik.regeldaten_roh(6, 12, 2), vorgaben, schrauben,
			_darstellung_roh(12), hausfarben)
	var gross: Dictionary = _posten(WeltKatalogFabrik.regeldaten_roh(8, 25, 2), vorgaben, schrauben,
			_darstellung_roh(25), hausfarben)
	var echt: Dictionary = _posten(_datei(_PFAD_REGELDATEN), vorgaben, schrauben,
			_datei(_PFAD_DARSTELLUNG), hausfarben)
	_ausgeben("mvp", mvp, _SCHWELLE_MVP_MS)
	_ausgeben("gross", gross, _SCHWELLE_GROSS_MS)
	_ausgeben("echt", echt, -1.0)
	var ueber: bool = float(mvp["summe"]) > _SCHWELLE_MVP_MS or float(gross["summe"]) > _SCHWELLE_GROSS_MS \
			or not (mvp["ok"] and gross["ok"] and echt["ok"])
	if ueber:
		printerr("STARTBUDGET ueberschritten oder Ladeweg nicht gueltig")
	quit(1 if ueber else 0)


func _ausgeben(name: String, p: Dictionary, schwelle: float) -> void:
	print("STARTBUDGET %s_stufe1bis3_ms=%.3f stufe4und5_ms=%.3f stufe6_ms=%.3f summe_ms=%.3f schwelle=%.0f gueltig=%s" % [
		name, p["s123"], p["s45"], p["s6"], p["summe"], schwelle, p["ok"]])


# Posten in ms (Mittel über `_LAEUFE` Läufe im selben Aufruf, Timer-Auflösung in Safari 1 ms).
# `s45` ist der Unterschied zweier Mittelwerte und kann bei Rauschen klein oder negativ ausfallen.
func _posten(roh: String, vorgaben: String, schrauben: String, darstellung: String, hausfarben: String) -> Dictionary:
	var lader: RegeldatenLader = RegeldatenLader.new()
	var voll: LadeBefund = lader.laden(roh, vorgaben, schrauben, darstellung)
	var ok: bool = voll.ist_gueltig() and voll.brennpunkte_regeln != null and voll.protokoll.is_empty()
	var welt: WeltLeser = voll.regeln.welt if voll.regeln != null else null
	var t_ohne: float = _mittel_ms(func() -> void: lader.laden(roh, "", "", ""))
	var t_voll: float = _mittel_ms(func() -> void: lader.laden(roh, vorgaben, schrauben, darstellung))
	var t_darst: float = 0.0
	if welt != null:
		t_darst = _mittel_ms(func() -> void: Darstellung.aus_text(darstellung, welt, hausfarben))
	return {"s123": t_ohne, "s45": t_voll - t_ohne, "s6": t_darst, "summe": t_voll + t_darst, "ok": ok}


func _mittel_ms(arbeit: Callable) -> float:
	arbeit.call()
	var start: int = Time.get_ticks_usec()
	for i: int in _LAEUFE:
		arbeit.call()
	return float(Time.get_ticks_usec() - start) / 1000.0 / float(_LAEUFE)


func _datei(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad) if FileAccess.file_exists(pfad) else ""


# Darstellungsdaten zum Fabrik-Katalog: Lage je Hafen, ein gerader Bogen je Paar.
func _darstellung_roh(haefen: int) -> String:
	var h: Array = []
	var d: Array = []
	for i: int in range(1, haefen + 1):
		h.append({"id": str(i), "karte_x": str(10 + (i * 37) % 360), "karte_y": str(20 + (i * 71) % 800),
				"namen_seite": "land" if i % 2 == 0 else "see"})
	for a: int in range(1, haefen + 1):
		for b: int in range(a + 1, haefen + 1):
			var p: Dictionary = {"x": "100", "y": "100"}
			d.append({"hafen_a": str(a), "hafen_b": str(b), "boegen": [{"a": p, "k": p, "b": p}]})
	return JSON.stringify({"haefen": h, "distanzen": d})
