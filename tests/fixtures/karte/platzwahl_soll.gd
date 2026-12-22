## Fälle des Ergebnisvergleichs der Platzwahl (Story karte/023, Laufzeit): `KN_S1`, `KN_M` und die Häfen der Weltkarte mit
## Land-Umrissen, eigenen und fremden Linien, je in drei Bildmaßen. Baut die echte [Karte] und schreibt je Hafen eine
## Zeile mit allen Feldern des Ergebnisses. `platzwahl_soll.json` hält die Zeilen des Stands vor der Beschleunigung
## (Commit 15520ad1 mit 6086cbf3). Ändert eine Entscheidung die Regeln der Platzwahl, werden die Sollwerte neu erzeugt.
extends RefCounted

const KN: GDScript = preload("res://tests/fixtures/karte/kn_s1.gd")
const SOLL: String = "res://tests/fixtures/karte/platzwahl_soll.json"
const KI: int = 2
const MASSE: Array[Vector2] = [Vector2(390, 844), Vector2(320, 568), Vector2(430, 932)]
const FAELLE: Array[String] = ["kn_s1", "kn_m", "weltkarte"]


## Karte des Falls [param fall] im Bildmaß [param mass]; der Aufrufer gibt sie frei.
static func karte(fall: String, mass: Vector2, w: KarteWerte) -> Karte:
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
					func(h: int) -> String: return "Hafen %d" % h, KN.SPIELER, d.kuesten)
			netz = KarteFakes.FakeLinien.new()
			var h: PackedInt64Array = welt.haefen()
			netz.linie_dazu(101, KN.SPIELER, [h[0], h[1], h[2]] as Array[int], 2, 4)
			netz.linie_dazu(102, KN.SPIELER, [h[1], h[4], h[7]] as Array[int], 2, 4)
			netz.linie_dazu(201, KI, [h[3], h[1], h[5]] as Array[int], 1, 2)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new()}
	if fall != "weltkarte":
		port.sichten[Karte.SICHT_ENGPASS] = KN.engpass()
	var k: Karte = Karte.new()
	k.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
			KarteHostPort.new(), w)
	k.size = mass
	k.weltdaten_setzen(daten)
	k.platzwahl_bild_us_setzen(1000000000)
	k._process(0.0)
	return k


## Zeile zu [param erg]: alle Felder in der Reihenfolge der Klasse, Zahlen auf 0,001 gerundet.
static func zeile(erg: PlatzwahlHafen.Ergebnis) -> String:
	var teile: PackedStringArray = PackedStringArray()
	for p: Dictionary in erg.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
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
