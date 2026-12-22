## Beleg der Karte-Stories 010 bis 013 im Web-Testbau: echte [Karte] mit einer kleinen Fake-Welt (Häfen, zwei eigene Linien,
## eine fremde, ein fahrender und ein stehender Rumpf) in 390 × 844 mit Safe Area 47/34 und `leiste_h` 72. Erreichbar über
## `?szene=karte_zeichenliste&fall=<fall>`; Fälle: `uebersicht`, `nah` (Tipp auf Rotterdam, dann „Nah“), `fokus` (Brennpunkt
## Rotterdam, Sheet ab 520), `versatz` (Brennpunkt Dakar, Sheet ab 420: Auto-Versatz), `hafenauswahl` (Rotterdam, Sheet ab 520), `hafenwahl` (Wählen: Dakar, Hamburg; Santos hohl),
## `einstieg` (Hafen Hamburg mit Führungsring). Reduzierte Bewegung an: Es steht sofort das Schlussbild. Nur Testgerüst.
extends RefCounted

const HAMBURG: int = 1
const ROTTERDAM: int = 2
const LISSABON: int = 3
const DAKAR: int = 4
const SANTOS: int = 5
const NEW_YORK: int = 6
const SHEET_OBEN: float = 520.0
const VERSATZ_SHEET_OBEN: float = 420.0

const LAGEN: Dictionary = {HAMBURG: Vector2(205, 110), ROTTERDAM: Vector2(170, 160), LISSABON: Vector2(120, 320),
		DAKAR: Vector2(105, 520), SANTOS: Vector2(250, 700), NEW_YORK: Vector2(40, 170)}
const NAMEN: Dictionary = {HAMBURG: "Hamburg", ROTTERDAM: "Rotterdam", LISSABON: "Lissabon", DAKAR: "Dakar",
		SANTOS: "Santos", NEW_YORK: "New York"}


## Baut die Karte in [param wurzel], ruft den Fall [param fall] und meldet nach dem Schlussbild eine Konsolenzeile.
static func zeigen(wurzel: Control, fall: String) -> void:
	var werte: KarteWerte = KarteFakes.werte()
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, 1, [HAMBURG, ROTTERDAM, LISSABON])
	netz.linie_dazu(11, 1, [ROTTERDAM, DAKAR])
	netz.linie_dazu(20, 2, [LISSABON, SANTOS])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(5, 1, ROTTERDAM, LISSABON)
	schiffe.liste[0].linie = 10
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0})
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return true, KarteSeams.new(), KarteHostPort.new(), werte)
	karte.leiste_h_setzen(72.0)
	var haefen: PackedInt64Array = PackedInt64Array(LAGEN.keys())
	karte.weltdaten_setzen(KarteWeltdaten.neu(haefen, func(h: int) -> Variant: return LAGEN.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return NAMEN.get(h, ""), 1))
	karte.brennpunkte_quelle_setzen(func(_s: Snapshot) -> Dictionary:
		return {"haefen": PackedInt64Array([ROTTERDAM]), "linien": PackedInt64Array()})
	await wurzel.get_tree().create_timer(0.4).timeout
	match fall:
		"nah":
			karte._tipp(karte.bild().transform.nach_bild(LAGEN[ROTTERDAM]))
			karte.nah()
		"fokus":
			karte.sheet_oberkante(SHEET_OBEN)
			karte.fokus([PackedInt64Array([ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN])])
			_sheet(wurzel, SHEET_OBEN)
		"versatz":
			karte.sheet_oberkante(VERSATZ_SHEET_OBEN)
			karte.fokus([PackedInt64Array([DAKAR, Karte.BRENNPUNKT_ORT_HAFEN])])
			_sheet(wurzel, VERSATZ_SHEET_OBEN)
		"hafenauswahl":
			karte.sheet_oberkante(SHEET_OBEN)
			karte.hafenauswahl(ROTTERDAM)
			_sheet(wurzel, SHEET_OBEN)
		"hafenwahl":
			karte.hafenwahl(PackedInt64Array([DAKAR, HAMBURG]), &"waehlen", PackedInt64Array([SANTOS]))
		"einstieg":
			karte.einstieg({"art": Karte.EINSTIEG_HAFEN, "kennung": HAMBURG})
	await wurzel.get_tree().create_timer(0.6).timeout
	print("KARTE_BELEG fall=%s art=%s nah=%s dy=%.1f rechteck=%s" % [fall, karte.abdeckung().art, karte.ausschnitt().nah,
			karte.bild().versatz_dy, karte.einstieg_rechteck()])


# Platzhalter des Sheets von 17 ab [param oben] (Knochenweiß), damit der Auto-Versatz sichtbar ist.
static func _sheet(wurzel: Control, oben: float) -> void:
	var sheet: ColorRect = ColorRect.new()
	sheet.color = Color("#ECE4D4")
	sheet.position = Vector2(0, oben)
	sheet.size = Vector2(390, 844 - oben)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wurzel.add_child(sheet)
