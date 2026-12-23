## Fälle des Ergebnisvergleichs der Platzwahl (Story karte/023, Laufzeit): `KN_S1`, `KN_M` und die Häfen der Weltkarte mit
## Land-Umrissen, eigenen und fremden Linien (`weltkarte`; `ruhebild` mit den Linien von `kn-ruhe.png`), je in drei Bildmaßen. Baut die echte [Karte] und schreibt je Hafen eine
## Zeile mit allen Feldern des Ergebnisses. `platzwahl_soll.json` hält die Zeilen des Stands mit der Namensregel
## (Regel 10, 2026-12-22) und dem kürzeren Korridor auf kurzen Strecken (Regel 10, AC-46, 2026-12-23) und
## den Frachtpunkten neben jeder Linie (Regel 10, Story 019, 2026-12-23). Ändert eine Entscheidung die Regeln der Platzwahl, schreibt [method schreiben] sie neu.
extends RefCounted

const KN: GDScript = preload("res://tests/fixtures/karte/kn_s1.gd")
const SOLL: String = "res://tests/fixtures/karte/platzwahl_soll.json"
const KI: int = 2
const MASSE: Array[Vector2] = [Vector2(390, 844), Vector2(320, 568), Vector2(430, 932)]
const FAELLE: Array[String] = ["kn_s1", "kn_m", "weltkarte", "ruhebild"]
const NEW_YORK: int = 3
const NAMEN_WELT: Dictionary = {1: "Hamburg", 2: "Rotterdam", 3: "New York", 4: "Savannah", 5: "Santos", 6: "Buenos Aires",
		7: "Dakar", 8: "Durban", 9: "Singapur", 10: "Schanghai", 11: "Sydney", 12: "Perth"}


## Karte des Falls [param fall] im Bildmaß [param mass]; [param mit_leisten]: Safe Area 47/34 und Leiste 72 wie in den
## Belegbildern. Der Aufrufer gibt sie frei.
static func karte(fall: String, mass: Vector2, w: KarteWerte, mit_leisten: bool = false) -> Karte:
	var netz: KarteFakes.FakeLinien
	var daten: KarteWeltdaten
	match fall:
		"kn_s1":
			netz = KN.netz(KN.LINIEN_S1)
			daten = KN.weltdaten(KN.lagen_s1())
		"kn_m":
			netz = KN.netz(KN.LINIEN_M)
			daten = KN.weltdaten(KN.LAGEN_M)
		_:
			var welt: WeltLeser = RegeldatenLader.new().laden(_lesen("res://assets/data/regeldaten/regeldaten.json"),
					"", "", "").regeln.welt
			var d: Darstellung = Darstellung.aus_text(_lesen("res://assets/data/darstellung/weltkarte.json"), welt, "",
					_lesen("res://assets/data/darstellung/kuesten.json"))
			daten = KarteWeltdaten.neu(welt.haefen(),
					func(h: int) -> Variant: return Vector2(d.lage(h)) if d.hat_lage(h) else null, d.boegen, d.namen_seite,
					func(h: int) -> String: return NAMEN_WELT.get(h, "Hafen %d" % h), KN.SPIELER, d.kuesten)
			netz = KarteFakes.FakeLinien.new()
			if fall == "ruhebild":
				# Linien des Belegs `kn-ruhe.png` (`karte_ruhebild_beleg.gd`).
				netz.linie_dazu(10, KN.SPIELER, [1, 2, 7] as Array[int])
				netz.linie_dazu(11, KN.SPIELER, [2, NEW_YORK] as Array[int])
				netz.linie_dazu(20, KI, [5, 6] as Array[int])
				netz.linie_dazu(21, KI, [5, 7] as Array[int])
			elif fall == "tipplauf":
				# Linien des Tipplaufs `eo-lauf3-kai-kaufen.png` (Befund 7: „Savannah“ stand am Punkt von Dakar).
				netz.linie_dazu(10, KN.SPIELER, [1, 2] as Array[int])
				netz.linie_dazu(11, KN.SPIELER, [1, NEW_YORK] as Array[int])
				netz.linie_dazu(12, KN.SPIELER, [1, 4] as Array[int])
				netz.linie_dazu(13, KN.SPIELER, [2, NEW_YORK] as Array[int])
				netz.linie_dazu(20, KI, [5, 6] as Array[int])
			elif fall == "ohne":
				pass
			elif fall.begins_with("fremd_"):
				# `fremd_<a>_<b>`: nur eine fremde Linie zwischen zwei Häfen.
				var teile: PackedStringArray = fall.split("_")
				netz.linie_dazu(20, KI, [int(teile[1]), int(teile[2])] as Array[int])
			else:
				netz.linie_dazu(101, KN.SPIELER, [1, 2, 3] as Array[int], 2, 4)
				netz.linie_dazu(102, KN.SPIELER, [2, 5, 8] as Array[int], 2, 4)
				netz.linie_dazu(201, KI, [4, 2, 6] as Array[int], 1, 2)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new()}
	if fall.begins_with("kn_"):
		port.sichten[Karte.SICHT_ENGPASS] = KN.engpass()
	elif fall == "ruhebild":
		var enge: KarteFakes.FakeEngpass = KarteFakes.FakeEngpass.new()
		enge.je_besitzer = {KN.SPIELER: [NEW_YORK]}
		port.sichten[Karte.SICHT_ENGPASS] = enge
	var k: Karte = Karte.new()
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0})
	k.einrichten(port, (func() -> PlattformLage: return lage) if mit_leisten else Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
			KarteHostPort.new(), w)
	k.size = mass
	if mit_leisten:
		k.leiste_h_setzen(72.0)
	k.weltdaten_setzen(daten)
	k.platzwahl_bild_us_setzen(1000000000)
	k._process(0.0)
	return k


## Schreibt [constant SOLL] mit den Ergebnissen des aktuellen Codes neu (von Hand aufrufen, nie aus einem Test).
static func schreiben(w: KarteWerte) -> void:
	var aus: Dictionary = {}
	for fall: String in FAELLE:
		for mass: Vector2 in MASSE:
			var k: Karte = karte(fall, mass, w)
			var p: Platzwahl = Platzwahl.lauf(k.platzwahl_eingaben(), w)
			var zeilen: Array[String] = []
			for h: int in p.ergebnisse:
				zeilen.append(zeile(p.ergebnisse[h]))
			aus["%s %dx%d" % [fall, int(mass.x), int(mass.y)]] = zeilen
			k.free()
	FileAccess.open(SOLL, FileAccess.WRITE).store_string(JSON.stringify(aus, "\t") + "\n")


## Zeile zu [param erg]: alle Felder in der Reihenfolge der Klasse außer den daraus abgeleiteten `plaetze`, Zahlen auf 0,001 gerundet.
static func zeile(erg: PlatzwahlHafen.Ergebnis) -> String:
	var teile: PackedStringArray = PackedStringArray()
	for p: Dictionary in erg.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE and p["name"] != "plaetze":
			var v: Variant = erg.get(p["name"])
			if v is float:
				teile.append("%.3f" % v)
			elif v is Vector2:
				teile.append("%.3f/%.3f" % [v.x, v.y])
			else:
				teile.append(str(v))
	return " ".join(teile)


static func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)
