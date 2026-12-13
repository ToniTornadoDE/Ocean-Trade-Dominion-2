## Beleg-Skript: misst das Startbudget der Regeldaten-Prüfung (Weltdaten Story 011, GDD AC-28,
## ADR-0004 Abschnitt 8). Summe über 100 Läufe von `RegeldatenLader.laden` geteilt durch 100.
## Läuft nicht in der Unit-Suite: eine Wanduhr-Messung ist nicht deterministisch (Coding Standards).
## Aufruf: `.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . -s tools/ci/weltdaten_startbudget.gd`
## Exit 0, wenn beide Mittelwerte unter der Schwelle liegen, sonst 1. Das Budget gilt für das iPhone;
## dieser Lauf ist nur ein Richtwert vom Entwicklungsrechner (Beleg: production/qa/evidence/weltdaten-startbudget.md).
extends SceneTree

const _LAEUFE: int = 100
## Schwelle MVP-Umfang in ms (vorläufig, ADR-0004 Abschnitt 8).
const _SCHWELLE_MVP_MS: float = 100.0
## Schwelle bei 25 Häfen und 300 Distanzen in ms (vorläufig).
const _SCHWELLE_GROSS_MS: float = 250.0


func _init() -> void:
	var mvp: float = _mittelwert_ms(WeltKatalogFabrik.regeldaten_roh(6, 12, 2))
	var gross: float = _mittelwert_ms(WeltKatalogFabrik.regeldaten_roh(8, 25, 2))
	print("STARTBUDGET mvp_ms=%.3f schwelle=%.0f" % [mvp, _SCHWELLE_MVP_MS])
	print("STARTBUDGET gross_ms=%.3f schwelle=%.0f" % [gross, _SCHWELLE_GROSS_MS])
	var ueber: bool = mvp > _SCHWELLE_MVP_MS or gross > _SCHWELLE_GROSS_MS
	if ueber:
		printerr("STARTBUDGET ueberschritten")
	quit(1 if ueber else 0)


# Mittelwert in ms über `_LAEUFE` Läufe im selben Aufruf (Timer-Auflösung in Safari 1 ms).
func _mittelwert_ms(roh: String) -> float:
	var lader: RegeldatenLader = RegeldatenLader.new()
	var start: int = Time.get_ticks_usec()
	for i: int in _LAEUFE:
		lader.laden(roh, "", "", "")
	return float(Time.get_ticks_usec() - start) / 1000.0 / float(_LAEUFE)
