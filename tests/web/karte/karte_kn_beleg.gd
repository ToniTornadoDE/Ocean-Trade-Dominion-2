## Belege der Karte mit den Fixtures `KN_M` und `KN_S1` im Web-Testbau (Story karte/017 und folgende). Echte [Karte] in der
## Größe des Viewports, `leiste_h` 72, reduzierte Bewegung an (Schlussbild sofort). Erreichbar über
## `?szene=karte_zeichenliste&fall=<fall>`. Fälle:
## [br]- `kn_klein`: `KN_M` mit Safe Area 20/0 (im Viewport 320 × 568: Maßstab 0,536); Hamburg und Rotterdam zeigen je einen
##   Ring und die Ziffer (KN AC-31).
## [br]- `kn_ringe`: `KN_M` mit Safe Area 47/34 (im Viewport 390 × 844: volle Ringstapel und Stundenmarken).
## [br]- `kn_stufe1`: `KN_S1` mit 3 Engpässen, Safe Area 47/34 (KN AC-32).
## Nach dem Bild meldet die Szene eine Konsolenzeile `KARTE_BELEG_KN` mit Maßstab, Ringen und Ziffern je Hafen, Marken und
## gekürzten Namen. Nur Testgerüst.
extends RefCounted

const KN: GDScript = preload("res://tests/fixtures/karte/kn_s1.gd")


## Baut die Karte in [param wurzel], ruft den Fall [param fall] und meldet nach dem Bild die Prüfwerte.
static func zeigen(wurzel: Control, fall: String) -> void:
	var werte: KarteWerte = KarteFakes.werte()
	var s1: bool = fall.begins_with("kn_stufe1")
	var lagen: Dictionary = KN.lagen_s1() if s1 else KN.LAGEN_M
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: KN.netz(KN.LINIEN_S1 if s1 else KN.LINIEN_M),
			Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new()}
	if s1:
		port.sichten[Karte.SICHT_ENGPASS] = KN.engpass()
	var safe: Dictionary = {&"safe_o": 20.0, &"safe_u": 0.0} if fall == "kn_klein" else {&"safe_o": 47.0, &"safe_u": 34.0}
	var lage: PlattformLage = PlattformLage.new(safe)
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return true, KarteSeams.new(), KarteHostPort.new(), werte)
	karte.leiste_h_setzen(72.0)
	karte.weltdaten_setzen(KN.weltdaten(lagen))
	await wurzel.get_tree().create_timer(0.8).timeout
	print("KARTE_BELEG_KN fall=%s %s" % [fall, JSON.stringify(_pruefwerte(karte))])


static func _pruefwerte(karte: Karte) -> Dictionary:
	var ringe: Dictionary = {}
	var ziffern: Dictionary = {}
	var marken: Array = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_HAFEN and e.form == Zeichenliste.FORM_RING:
			ringe[str(e.quelle)] = int(ringe.get(str(e.quelle), 0)) + 1
		elif e.ebene == Zeichenliste.EBENE_BESCHRIFTUNG and e.form == Zeichenliste.FORM_TEXT and e.text.is_valid_int():
			ziffern[str(e.quelle)] = e.text
		elif e.ebene == Zeichenliste.EBENE_ENGPASS:
			marken.append(e.quelle)
	var gekuerzt: Array = []
	if karte.platzwahl() != null:
		for h: int in karte.platzwahl().gekuerzt:
			gekuerzt.append("%d %s" % [h, KN.NAMEN.get(h, "")])
	return {"bild": karte.size, "massstab": snappedf(karte.bild().massstab, 0.001), "ringe": ringe, "ziffern": ziffern,
			"marken": marken, "gekuerzt": gekuerzt}
