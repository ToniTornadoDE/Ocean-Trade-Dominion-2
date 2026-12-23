## Karte Story 020, Fracht AC-64: ein Spieltag mit echtem Kern bei 10-facher Geschwindigkeit. Die Uhren von Kern und Karte sind
## injiziert (1 s Weltzeit = 100 ms Bildzeit); verglichen werden die Zeichenlisten benachbarter Bilder. An den Häfen darf
## sich nur die Stufe der Frachtpunkte (Zahl der Punkte, Umriss, Zahl dahinter) ändern, wegfallende Punkte schwinden in
## `schwinden_ms`. Kein Punkt bewegt sich, kein weiteres Zeichen entsteht. Die Bildschirmaufnahme liegt bei den Belegen.
extends GdUnitTestSuite

const WELTKARTE: String = "res://assets/data/darstellung/weltkarte.json"
const BILD: Vector2 = Vector2(390, 844)
const TAG_S: int = 86_400
## Fenster des Standardlaufs: Darin entstehen die ersten Punkte, und an Hafen 3 fallen und steigen sie wieder. Den ganzen Tag
## (rund 5 min) rechnet der Test mit der Umgebungsvariablen [constant GANZER_TAG].
const FENSTER_AB_S: int = 15_000
const FENSTER_BIS_S: int = 30_000
const GANZER_TAG: String = "KARTE_GANZER_TAG"
const VORLAUF_SCHRITT_S: int = 600
## 10-fache Geschwindigkeit: Millisekunden Bildzeit je Sekunde Weltzeit.
const MS_JE_S: int = 100
## Abstand der Bilder in Sekunden Weltzeit; nach einem Stufenwechsel [constant FEIN_S], damit das Schwinden im Bild ist.
const GROB_S: int = 9
const FEIN_S: int = 1
const FEINE_BILDER: int = 4
## Ebenen, die sich an diesem Tag nie ändern dürfen: ohne Schiffe, ohne Frachtpunkte.
const RUHIGE_EBENEN: Array[int] = [Zeichenliste.EBENE_LAND, Zeichenliste.EBENE_FREMDE_LINIEN, Zeichenliste.EBENE_EIGENE_ROUTEN,
		Zeichenliste.EBENE_HAFEN, Zeichenliste.EBENE_BAHNEN, Zeichenliste.EBENE_BESCHRIFTUNG, Zeichenliste.EBENE_ENGPASS,
		Zeichenliste.EBENE_FUEHRUNGSRING]

var _karte_ms: int = 0


func _karte(a: EchterKernAufbau) -> Karte:
	var feld: SubViewport = auto_free(SubViewport.new())
	feld.size = Vector2i(BILD)
	add_child(feld)
	var karte: Karte = Karte.new()
	karte.size = BILD
	feld.add_child(karte)
	karte.set_process(false)
	karte.zeit_quelle_setzen(func() -> int: return _karte_ms)
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0})
	var port: LesesichtPort = a.kern.lesesicht_port()
	port.sichten_anmelden(Host.sichten_der_darstellung())
	karte.einrichten(port, func() -> PlattformLage: return lage,
			NachweisSchliesszeiten.new(400, 1000, 1600), func() -> bool: return false, KarteSeams.new(), KarteHostPort.new(),
			KarteFakes.werte())
	karte.leiste_h_setzen(72.0)
	var welt: WeltLeser = a.befund.regeln.welt
	var d: Darstellung = Darstellung.aus_text(FileAccess.get_file_as_string(WELTKARTE), welt)
	karte.weltdaten_setzen(KarteWeltdaten.neu(welt.haefen(),
			func(h: int) -> Variant: return Vector2(d.lage(h)) if d.hat_lage(h) else null, d.boegen, d.namen_seite,
			func(h: int) -> String: return "H%d" % h, 1))
	return karte


# Zeichen der Ebene 10 je Hafen: [Punkte voller Deckkraft, schwindende Punkte (Ort -> Deckkraft), Zahl, Umriss-Zahl].
func _fracht(karte: Karte) -> Dictionary:
	var aus: Dictionary = {}
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene != Zeichenliste.EBENE_FRACHTPUNKTE:
			continue
		if not aus.has(e.quelle):
			aus[e.quelle] = {"voll": [], "schwindend": {}, "zahl": "", "umriss": 0, "fremd": 0}
		var h: Dictionary = aus[e.quelle]
		if e.form == Zeichenliste.FORM_TEXT:
			h["zahl"] = e.text
		elif e.form != Zeichenliste.FORM_KREIS:
			h["fremd"] += 1
		elif e.farbe.a < 0.999:
			h["schwindend"][e.punkte[0]] = e.farbe.a
		else:
			(h["voll"] as Array).append(e.punkte[0])
			h["umriss"] += 1 if e.umriss else 0
	return aus


func _ruhig(karte: Karte) -> int:
	var teile: Array = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene in RUHIGE_EBENEN:
			teile.append([e.ebene, e.quelle, e.form, e.punkte, e.strich, e.groesse, e.farbe, e.text])
	return hash(teile)


func test_ac64_ein_spieltag_bei_zehnfacher_geschwindigkeit_ohne_akzent() -> void:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_bool(a.gruenden()).is_true()
	a.bestuecken()
	var ganz: bool = OS.get_environment(GANZER_TAG) == "1"
	var t: int = 0 if ganz else FENSTER_AB_S
	var ende: int = TAG_S if ganz else FENSTER_BIS_S
	if t > 0:
		a.live(t, VORLAUF_SCHRITT_S)
	var karte: Karte = _karte(a)
	for _i: int in 5:
		karte._process(0.1)
	var vorher: Dictionary = _fracht(karte)
	var ruhig: int = _ruhig(karte)
	# Plätze der Punkte je Hafen: Jeder Punkt des Tages liegt auf einem der höchstens fünf festen Plätze.
	var plaetze: Dictionary = {}
	var fehler: Array[String] = []
	var protokoll: Array[String] = []
	var fein: int = 0
	var bilder: int = 0
	while t < ende:
		var s: int = FEIN_S if fein > 0 else GROB_S
		fein = maxi(0, fein - 1)
		a.live(s, s)
		t += s
		_karte_ms += s * MS_JE_S
		karte._process(float(s * MS_JE_S) / 1000.0)
		bilder += 1
		var jetzt: Dictionary = _fracht(karte)
		if _ruhig(karte) != ruhig:
			fehler.append("t=%d: Zeichen außerhalb der Frachtpunkte geändert" % t)
			ruhig = _ruhig(karte)
		for h: int in jetzt:
			var n: Dictionary = jetzt[h]
			if int(n["fremd"]) > 0:
				fehler.append("t=%d Hafen %d: fremdes Zeichen in der Ebene der Frachtpunkte" % [t, h])
			if not plaetze.has(h):
				plaetze[h] = {}
			for p: Vector2 in (n["voll"] as Array) + (n["schwindend"] as Dictionary).keys():
				plaetze[h][p.snappedf(0.01)] = true
		if jetzt != vorher:
			protokoll.append("t=%d %s" % [t, _wechsel(vorher, jetzt)])
			fein = FEINE_BILDER
		elif fein == 0:
			for h: int in jetzt:
				if not (jetzt[h]["schwindend"] as Dictionary).is_empty():
					fehler.append("t=%d Hafen %d: Schwinden dauert über %d ms" % [t, h, FEINE_BILDER * MS_JE_S])
		vorher = jetzt
	for h: int in plaetze:
		if (plaetze[h] as Dictionary).size() > EbeneFracht.PUNKTE_MAX:
			fehler.append("Hafen %d: %d Plätze, ein Punkt hat sich bewegt" % [h, (plaetze[h] as Dictionary).size()])
	print("KARTE_BELEG_020 bilder=%d wechsel=%d haefen=%d" % [bilder, protokoll.size(), plaetze.size()])
	for zeile: String in protokoll:
		print("KARTE_BELEG_020 ", zeile)
	assert_array(fehler).is_empty()
	# Ohne Stufenwechsel und ohne Schwinden hätte der Lauf nichts gezeigt.
	assert_int(protokoll.size()).is_greater(0)
	assert_bool(protokoll.any(func(z: String) -> bool: return z.contains("1 schwindend"))).is_true()
	assert_bool(plaetze.values().any(func(d: Dictionary) -> bool: return not d.is_empty())).is_true()


func _wechsel(vorher: Dictionary, jetzt: Dictionary) -> String:
	var teile: Array[String] = []
	for h: int in jetzt.keys() + vorher.keys().filter(func(k: int) -> bool: return not jetzt.has(k)):
		var alt: Dictionary = vorher.get(h, {})
		var neu: Dictionary = jetzt.get(h, {})
		if alt != neu:
			teile.append("Hafen %d: %s -> %s" % [h, _kurz(alt), _kurz(neu)])
	return ", ".join(teile)


func _kurz(d: Dictionary) -> String:
	if d.is_empty():
		return "leer"
	return "%d Punkte (%d Umriss, %d schwindend) %s" % [(d["voll"] as Array).size(), d["umriss"],
			(d["schwindend"] as Dictionary).size(), d["zahl"]]
