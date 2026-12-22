## Belege der Karte mit den Fixtures `KN_M` und `KN_S1` im Web-Testbau (Story karte/017 und folgende). Echte [Karte] in der
## Größe des Viewports, `leiste_h` 72, reduzierte Bewegung an (Schlussbild sofort). Erreichbar über
## `?szene=karte_zeichenliste&fall=<fall>`. Fälle:
## [br]- `kn_klein`: `KN_M` mit Safe Area 20/0 (im Viewport 320 × 568: Maßstab 0,536); Hamburg und Rotterdam zeigen je einen
##   Ring und die Ziffer (KN AC-31).
## [br]- `kn_ringe`: `KN_M` mit Safe Area 47/34 (im Viewport 390 × 844: volle Ringstapel und Stundenmarken).
## [br]- `kn_stufe1`: `KN_S1` mit 3 Engpässen, Safe Area 47/34 (KN AC-32).
## [br]- `kn_dichte1` bis `kn_dichte3`: `KN_M`, in Dakar (Wendehafen der Linie 102) 2 eigene Schiffe am Kai, 5 in der Kette,
##   4 eigene und 2 fremde in der Abfahrtsreihe, 4 eigene unzugeteilt; Dichte-Stufe per Seam `stufe_erzwungen` 1 bis 3
##   (Schiffe AC-50).
## [br]- `kn_gesten`: `KN_M`; jede Meldung der Karte (alle Signale) schreibt eine Konsolenzeile `KARTE_MELDUNG <signal>` und
##   zählt in `window.__karteMeldungen` (Story 024, AC-35: Pinch, Doppeltipp, Ziehen vom oberen und vom linken Rand).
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
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	var seams: KarteSeams = KarteSeams.new()
	if fall.begins_with("kn_dichte"):
		seams.stufe_erzwungen = int(fall.substr(9))
		_dakar(schiffe)
	port.sichten = {Karte.SICHT_LINIENNETZ: KN.netz(KN.LINIEN_S1 if s1 else KN.LINIEN_M), Karte.SICHT_SCHIFFE: schiffe}
	if s1:
		port.sichten[Karte.SICHT_ENGPASS] = KN.engpass()
	var safe: Dictionary = {&"safe_o": 20.0, &"safe_u": 0.0} if fall == "kn_klein" else {&"safe_o": 47.0, &"safe_u": 34.0}
	var lage: PlattformLage = PlattformLage.new(safe)
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return true, seams, KarteHostPort.new(), werte)
	karte.leiste_h_setzen(72.0)
	karte.weltdaten_setzen(KN.weltdaten(lagen))
	if fall == "kn_gesten":
		_spion(karte)
	await wurzel.get_tree().create_timer(0.8).timeout
	print("KARTE_BELEG_KN fall=%s %s" % [fall, JSON.stringify(_pruefwerte(karte))])


# Meldet jedes Signal der Karte in der Konsole und zählt es im Fenster (Story 024).
static func _spion(karte: Karte) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.__karteMeldungen = 0;", true)
	for sig: Dictionary in karte.get_signal_list():
		var name: String = str(sig["name"])
		if not name in ["treffer", "ausschnitt_zustand", "element_rechtecke", "tipp_im_lauf", "einsetz_folge_beendet"]:
			continue
		karte.connect(name, func(...args: Array) -> void:
			print("KARTE_MELDUNG %s %s" % [name, str(args)])
			if OS.has_feature("web"):
				JavaScriptBridge.eval("window.__karteMeldungen = (window.__karteMeldungen || 0) + 1;", true))


# Stehende Schiffe in Dakar (11) auf Linie 102 (Rotterdam–Dakar): angekommen in Hin-Richtung, abgehend zurück.
static func _dakar(schiffe: KarteFakes.FakeSchiffe) -> void:
	var q: int = 1
	for satz: Array in [[2, KN.SPIELER, SchiffeLesesicht.ZUSTAND_AM_KAI, Linie.Richtung.HIN, 102],
			[5, KN.SPIELER, SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI, Linie.Richtung.HIN, 102],
			[4, KN.SPIELER, SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT, Linie.Richtung.ZURUECK, 102],
			[2, 2, SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT, Linie.Richtung.ZURUECK, 102],
			[4, KN.SPIELER, SchiffeLesesicht.ZUSTAND_UNZUGETEILT, Linie.Richtung.HIN, 0]]:
		for i: int in int(satz[0]):
			var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
			s.quelle = q
			s.besitzer = int(satz[1])
			s.zustand = int(satz[2]) as SchiffZustand.Wert
			s.richtung = satz[3] as Linie.Richtung
			s.linie = int(satz[4])
			s.hafen = 11
			s.klasse = &"1" if q % 2 == 1 else &"2"
			schiffe.liste.append(s)
			q += 1


static func _pruefwerte(karte: Karte) -> Dictionary:
	var ringe: Dictionary = {}
	var ziffern: Dictionary = {}
	var marken: Array = []
	var stehende: Array = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_STEHENDE_RUEMPFE and e.form == Zeichenliste.FORM_RUMPF:
			stehende.append(e.quelle & (EbeneRumpf.EIGENE_OBEN - 1))
		if e.ebene == Zeichenliste.EBENE_HAFEN and e.form == Zeichenliste.FORM_RING:
			ringe[str(e.quelle)] = int(ringe.get(str(e.quelle), 0)) + 1
		elif e.ebene == Zeichenliste.EBENE_BESCHRIFTUNG and e.form == Zeichenliste.FORM_TEXT and e.text.is_valid_int():
			ziffern[str(e.quelle)] = (str(ziffern[str(e.quelle)]) + "," if ziffern.has(str(e.quelle)) else "") + e.text
		elif e.ebene == Zeichenliste.EBENE_ENGPASS:
			marken.append(e.quelle)
	var gekuerzt: Array = []
	if karte.platzwahl() != null:
		for h: int in karte.platzwahl().gekuerzt:
			gekuerzt.append("%d %s" % [h, KN.NAMEN.get(h, "")])
	return {"bild": karte.size, "massstab": snappedf(karte.bild().massstab, 0.001), "ringe": ringe, "ziffern": ziffern,
			"marken": marken, "gekuerzt": gekuerzt, "stehende": stehende,
			"stufe_dakar": karte.platzwahl().ergebnisse[11].stufe if karte.platzwahl() != null else 0}
