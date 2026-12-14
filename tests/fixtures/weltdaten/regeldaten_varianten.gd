## Regeldaten-Varianten der Weltdaten-Integrationstests (GDD weltdaten, Fixtures `SZ_M`).
## `R1_M` ist Fixture `M` (Version 1); `R2d` ändert d(1,2) auf 65, `R2h` ergänzt Hafen 5 in Region 1 mit
## vier Distanzen, `R2o` entfernt Hafen 4 samt seinen drei Distanzen (alle Version 2). Jede Variante läuft durch den echten [RegeldatenLader]; die
## Ereignisphasen trägt der Lader noch nicht, sie kommen hier dazu (wie in [SzFabrik]).
## Kein Dateizugriff, jeder Aufruf baut neu.
class_name RegeldatenVarianten
extends RefCounted

## Fixture `M`, Version 1.
const R1_M: StringName = &"r1_m"
## `R1_M` mit d(1,2) = 65, Version 2.
const R2D: StringName = &"r2d"
## `R1_M` mit Hafen 5 in Region 1 und vier Distanzen, Version 2.
const R2H: StringName = &"r2h"
## `R1_M` ohne Hafen 4 und ohne dessen drei Distanzen, Version 2.
const R2O: StringName = &"r2o"
## Der Hafen, den [constant R2O] entfernt.
const ENTFERNTER_HAFEN: int = 4

## d(1,2) in `R1_M`.
const DISTANZ_1_2: int = 60
## d(1,2) in `R2d`.
const DISTANZ_1_2_R2D: int = 65
## Phase der Ereignisart des Leser-Testsystems.
const PHASE_LESER: int = 20

const _PHASEN: Dictionary = {&"ki_zug": 60, &"test_zug": 10, &"leser_zug": PHASE_LESER}
# Distanzen von Hafen 5 zu den Häfen 1 bis 4 in `R2h` (hafen_a = 1 bis 4, hafen_b = 5).
const _R2H_DISTANZEN: Array[String] = ["50", "70", "90", "110"]


## Regeldaten-Version der Variante.
static func version(variante: StringName) -> int:
	return 1 if variante == R1_M else 2


## Abschnitt `welt` der Variante als frische Kopie (ohne `regeldaten_version`, mit gültigem Abdruck).
static func welt_abschnitt(variante: StringName) -> Dictionary:
	var m: Dictionary = WeltMini.daten()
	m.erase("regeldaten_version")
	if variante == R2D:
		for z: Dictionary in m["distanzen"] as Array:
			if z["hafen_a"] == "1" and z["hafen_b"] == "2":
				z["distanz"] = str(DISTANZ_1_2_R2D)
	elif variante == R2H:
		(m["haefen"] as Array).append({"id": "5", "name_key": "hafen.mini_5", "region_id": "1", "start_kais": "1"})
		for i: int in _R2H_DISTANZEN.size():
			(m["distanzen"] as Array).append({"hafen_a": str(i + 1), "hafen_b": "5", "distanz": _R2H_DISTANZEN[i]})
	elif variante == R2O:
		var haefen: Array = (m["haefen"] as Array).filter(
				func(h: Dictionary) -> bool: return h["id"] != str(ENTFERNTER_HAFEN))
		m["haefen"] = haefen
		var distanzen: Array = (m["distanzen"] as Array).filter(func(z: Dictionary) -> bool:
				return z["hafen_a"] != str(ENTFERNTER_HAFEN) and z["hafen_b"] != str(ENTFERNTER_HAFEN))
		m["distanzen"] = distanzen
	return AbdruckHelfer.mit_abdruck(m)


## `regeldaten.json` der Variante als Text.
static func roh(variante: StringName) -> String:
	return JSON.stringify({"regeldaten_version": str(version(variante)), "welt": welt_abschnitt(variante)})


## Befund des echten Laders für die Variante; [member LadeBefund.regeln] ist gesetzt, wenn sie gültig ist.
static func befund(variante: StringName) -> LadeBefund:
	return RegeldatenLader.new().laden(roh(variante), "", "", "")


## Regeldaten der Variante mit Ereignisphasen. Bricht per [code]assert[/code] ab, wenn der Lader sie ablehnt.
static func regeldaten(variante: StringName) -> Regeldaten:
	var b: LadeBefund = befund(variante)
	assert(b.regeln != null, "Variante vom Lader abgelehnt: " + String(variante))
	return Regeldaten.new(b.regeln.version(), b.regeln.welt, _PHASEN)


## Darstellungsdaten (`weltkarte.json`-Text) zu Fixture `M`; [param versatz] verschiebt alle Lagen in x
## (dp), sonst gleich. Gerade Bögen für alle Paare.
static func darstellung_roh(versatz: int = 0) -> String:
	var lagen: Dictionary = {"1": [100, 100], "2": [160, 100], "3": [100, 180], "4": [160, 180]}
	var haefen: Array = []
	for id: String in ["1", "2", "3", "4"]:
		var l: Array = lagen[id]
		haefen.append({"id": id, "karte_x": str(int(l[0]) + versatz), "karte_y": str(l[1]), "namen_seite": "see"})
	var distanzen: Array = []
	for paar: Vector2i in WeltLeser.aus_abschnitt(WeltMini.daten()).distanz_paare():
		var a: Array = lagen[str(paar.x)]
		var b: Array = lagen[str(paar.y)]
		var pa: Dictionary = {"x": str(int(a[0]) + versatz), "y": str(a[1])}
		var pb: Dictionary = {"x": str(int(b[0]) + versatz), "y": str(b[1])}
		distanzen.append({"hafen_a": str(paar.x), "hafen_b": str(paar.y), "boegen": [{"a": pa, "k": pa, "b": pb}]})
	return JSON.stringify({"haefen": haefen, "distanzen": distanzen})
