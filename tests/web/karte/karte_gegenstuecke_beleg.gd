## Belege, die Karte und Entscheidungs-Oberfläche in einem Bild brauchen (Karte-Stories 016, 017, 022, 025): die echte
## [Oberflaeche] über der echten [Karte], im Web-Testbau über `?szene=karte_zeichenliste&fall=<fall>`. Leser und Quellen sind,
## soweit es sie gibt, die des Hosts ([HostOberflaeche]). Fälle:
## [br]- `g_ki`: Zustand nach KI-Reederei AC-15 aus dem echten Kern (`KI-Kette` bis +18 000 s: KI-Linien [5, 6] und [5, 7]) auf
##   der echten Weltkarte (KI AC-46). `g_ki_info`: dasselbe, danach ein Tipp auf die KI-Linie [5, 7] (KI AC-47). Meldet
##   `KARTE_MESSPUNKTE` für `karte_bild_messung.gd`.
## [br]- `g_panel_beide`, `g_panel_umstieg`: Lage aus `r25_beide` und `r25_umstieg`, Tipp auf Lissabon öffnet das Hafen-Panel
##   (Engpass AC-33, AC-34). `g_liste`: Lage aus `r25_drei`, Tipp auf die Leiste öffnet die Brennpunktliste (Engpass AC-35).
## [br]- `g_kerbe21`, `g_kerbe23`: Lage aus `r22_treffer`, echter Tipp 21 oder 23 dp neben die Kerbe über einem Rumpf (Nachweis
##   AC-72). `g_kaikauf`: Ergebniskarte eines Kaikaufs über 3 000 000 (Nachweis AC-65).
## [br]- `g_fuenf`: je eine Ergebniskarte Plus, Minus, kaum Wirkung, Rest und nicht ermittelt (Nachweis AC-70; Graustufen
##   legt der Beleg-Lauf als CSS-Filter an).
## [br]- `g_reihe_<Abfahrten>_<Schiffe>`, `g_kette_<Abfahrten>_<Schiffe>`, `g_beide_<Abfahrten>_<Schiffe>`: Linie Hamburg–Rotterdam auf der echten Weltkarte mit
##   so vielen Abfahrten am Tag; so viele Küstenfrachter warten in Hamburg auf Abfahrt, auf einen Kai oder je so
##   viele auf beides, dann liegt dort auch ein Schiff am Kai, 600 TEU
##   warten, und an der Route liegen drei bestätigte und eine gewählte Prognose-Bahn (Karte AC-46).
## [br]- `g_ruhe`: echter Kern bei 10-facher Geschwindigkeit (1 s Weltzeit je 100 ms) ab [constant RUHE_AB_S] nach der Gründung für
##   [constant RUHE_DAUER_S]; darin entsteht nichts Neues, und an Hafen 3 schwindet ein Punkt (Fracht AC-64, Ausschnitt zur
##   Aufnahme). `g_ruhe_tag`: dasselbe über den ganzen Spieltag ab der Gründung (2,4 h Aufnahme). Beide schreiben ein
##   Protokoll `KARTE_PROTOKOLL`: je Sekunde mit Änderung die wartenden und abgelieferten TEU aus der Lesesicht des Kerns und je
##   Bild mit Änderung die Frachtpunkte der Karte; „VERSTOSS“ meldet jedes andere geänderte Zeichen außer den Schiffen.
## Konsolenzeilen `KARTE_BELEG_G`. Nur Testgerüst.
extends RefCounted

const ENGPASS: GDScript = preload("res://tests/web/karte/karte_engpass_beleg.gd")
const BAHNEN: GDScript = preload("res://tests/web/karte/karte_bahnen_beleg.gd")
const KI_SZENARIEN: GDScript = preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")
const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const WELTKARTE: String = "res://assets/data/darstellung/weltkarte.json"
const KUESTEN: String = "res://assets/data/darstellung/kuesten.json"
const WELT_NAMEN: String = "res://assets/data/darstellung/welt_namen.json"
const NACHWEIS_TEXTE: String = "res://assets/data/darstellung/nachweis_texte.json"
const OBERFLAECHE_TEXTE: String = "res://assets/data/darstellung/oberflaeche_texte.json"
const LAGE: Dictionary = {"b": 390.0, "h": 844.0, "safe_o": 47.0, "safe_u": 34.0}
const SPIELER: int = 1
const KI: int = 2
## Zeitpunkt nach dem letzten Zug aus KI-Reederei AC-15.
const KI_KETTE_S: int = 18_000
const LISSABON: int = 3
# Namen wie in der Lage des Engpass-Belegs.
const ENGPASS_NAMEN: Dictionary = {1: "Hamburg", 2: "Rotterdam", 3: "Lissabon", 4: "Dakar", 5: "Santos", 6: "Kapstadt"}
const RUHE_AB_S: int = 28_400
const RUHE_DAUER_S: int = 450
const TAG_S: int = 86_400
## Name der Häfen der Fixture `KI-Welt` nach ihrer Kennung (KI-Reederei-GDD, „Namen aus den Weltdaten“).
const KI_WELT_NAMEN: Dictionary = {"1": "hamburg", "2": "rotterdam", "3": "new_york", "4": "savannah", "5": "santos",
		"6": "buenos_aires", "7": "dakar", "8": "durban", "9": "singapur", "10": "schanghai", "11": "sydney", "12": "perth"}
const SKALA: int = 100
const KAI_PREIS: int = 3_000_000
const ACHT_H_S: int = 28_800
const EINGRIFF: int = 5


## Kommando-Port, der alles annimmt; die Belege senden nichts.
class StilleKommandos extends KommandoPort:
	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		var e: PruefErgebnis = PruefErgebnis.new()
		e.angenommen = true
		return e

	func kommando_senden(kommando: Kommando) -> PruefErgebnis:
		return kommando_pruefen(kommando)


## Prognose-Port ohne Läufe.
class StillePrognose extends PrognosePort:
	func lauf_anfordern(_quelle: StringName, _kandidaten: Array[Kommando], _anlass: StringName) -> int:
		return 0

	func lauf_verwerfen(_anlass: StringName) -> void:
		pass


## Zeigt den Fall [param fall] in [param wurzel].
static func zeigen(wurzel: Control, fall: String) -> void:
	var teile: PackedStringArray = fall.split("_")
	if teile.size() == 4 and teile[1] in ["reihe", "kette", "beide"]:
		var zustaende: Array[int] = []
		if teile[1] == "beide":
			zustaende.append(SchiffeLesesicht.ZUSTAND_AM_KAI)
		for i: int in int(teile[3]):
			if teile[1] != "reihe":
				zustaende.append(SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI)
			if teile[1] != "kette":
				zustaende.append(SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT)
		_wartende(wurzel, int(teile[2]), zustaende, teile[1] == "beide")
	match fall:
		"g_ki", "g_ki_info":
			await _ki(wurzel, fall)
		"g_panel_beide", "g_panel_umstieg", "g_liste":
			await _engpass(wurzel, fall)
		"g_kerbe21", "g_kerbe23":
			await _kerbe(wurzel, fall)
		"g_ruhe":
			await _ruhe(wurzel, RUHE_AB_S, RUHE_DAUER_S)
		"g_ruhe_tag":
			await _ruhe(wurzel, 0, TAG_S)
		"g_kaikauf":
			_karten(wurzel, [_kaikauf()])
		"g_fuenf":
			_karten(wurzel, _fuenf())
	await wurzel.get_tree().create_timer(0.6).timeout
	print("KARTE_BELEG_G fall=%s texte=%s knoepfe_im_inhalt=%d" % [fall, JSON.stringify(_texte_sichtbar(wurzel)),
			_knoepfe(wurzel)])


# --- KI-Reederei AC-46, AC-47 --------------------------------------------------------------------------------------

static func _ki(wurzel: Control, fall: String) -> void:
	var s: KI_SZENARIEN.Szenario = KI_SZENARIEN.ki_kette()
	var l: KI_SZENARIEN.Lauf = KI_SZENARIEN.aufbauen(s)
	(l.a.system(&"ki") as KiReederei).kommando_port_setzen(l.a.kern.kommando_dienst())
	KI_SZENARIEN.laufen(l, s, KI_KETTE_S)
	# Der Kern gehört dem Lauf: Er bleibt am Knoten hängen, solange die Szene steht.
	wurzel.set_meta(&"lauf", l)
	var port: BildLesesichtPort = BildLesesichtPort.new(l.a.kern.lesesicht_port())
	port.sichten_anmelden(Host.sichten_der_darstellung())
	var karte: Karte = _karte(wurzel, port)
	_weltkarte(karte, l.a)
	var o: Oberflaeche = _oberflaeche(wurzel, karte, port)
	o.karte_zweig_quellen_setzen(Callable(), Callable(), Callable(), Callable(),
			HostOberflaeche.fremde_linie_leser(l.a.kern.lesesicht_register(), l.a.befund,
					_hafenname))
	await wurzel.get_tree().create_timer(0.6).timeout
	var linien: Array[String] = []
	var ziel: Vector2 = Vector2.ZERO
	var messpunkte: Array = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.form != Zeichenliste.FORM_LINIE or not e.ebene in [Zeichenliste.EBENE_FREMDE_LINIEN, Zeichenliste.EBENE_EIGENE_ROUTEN]:
			continue
		var i: int = maxi(1, e.punkte.size() / 2)
		var mitte: Vector2 = (e.punkte[i - 1] + e.punkte[i]) * 0.5
		var n: Vector2 = (e.punkte[i] - e.punkte[i - 1]).normalized().orthogonal()
		messpunkte.append({"quelle": e.quelle, "ebene": e.ebene, "x": mitte.x, "y": mitte.y, "nx": n.x, "ny": n.y,
				"strich": e.strich})
		linien.append("%d:%s strich=%.1f farbe=%s" % [e.quelle, "fremd" if e.ebene == Zeichenliste.EBENE_FREMDE_LINIEN else "eigen",
				e.strich, e.farbe.to_html(false)])
		if e.ebene == Zeichenliste.EBENE_FREMDE_LINIEN:
			ziel = mitte
	var ruempfe: Array[String] = []
	var kerben_ki: int = 0
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.form == Zeichenliste.FORM_RUMPF:
			ruempfe.append("ebene=%d farbe=%s" % [e.ebene, e.farbe.to_html(false)])
		elif e.ebene in [Zeichenliste.EBENE_BAHNEN, Zeichenliste.EBENE_ENGPASS]:
			kerben_ki += 1
	print("KARTE_BELEG_G fall=%s linien=%s ruempfe=%s bahnen_und_marken=%d" % [fall, str(linien), str(ruempfe), kerben_ki])
	print("KARTE_MESSPUNKTE ", JSON.stringify(messpunkte))
	if fall == "g_ki_info":
		karte._tipp(ziel)


# Lagen, Bögen, Küsten und Hafennamen wie der Host.
static func _weltkarte(karte: Karte, a: EchterKernAufbau) -> void:
	var welt: WeltLeser = a.befund.regeln.welt
	var d: Darstellung = Darstellung.aus_text(FileAccess.get_file_as_string(WELTKARTE), welt, "",
			FileAccess.get_file_as_string(KUESTEN))
	karte.weltdaten_setzen(KarteWeltdaten.neu(welt.haefen(),
			func(h: int) -> Variant: return Vector2(d.lage(h)) if d.hat_lage(h) else null, d.boegen, d.namen_seite,
			func(h: int) -> String: return _hafenname(welt.text_schluessel(WeltLeser.ART_HAFEN, h)),
			SPIELER, d.kuesten))


# Wortlaut aus `welt_namen.json`; die Häfen der KI-Testwelt (`hafen.ki_5`) heißen wie die der echten Welt mit derselben Kennung.
static func _hafenname(schluessel: StringName) -> String:
	var texte: Variant = HostOberflaeche.texte_aus(FileAccess.get_file_as_string(WELT_NAMEN))
	var name: String = String(schluessel)
	if name.begins_with("hafen.ki_"):
		name = "hafen." + String(KI_WELT_NAMEN.get(name.trim_prefix("hafen.ki_"), ""))
	return String((texte as Dictionary).get(name, name)) if texte is Dictionary else name


# --- Karte AC-46 ---------------------------------------------------------------------------------------------------

static func _wartende(wurzel: Control, abfahrten: int, zustaende: Array[int], voll: bool) -> void:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	wurzel.set_meta(&"lauf", a)
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 2] as Array[int], abfahrten)
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	for i: int in zustaende.size():
		var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
		s.quelle = i + 1
		s.besitzer = SPIELER
		s.hafen = 1
		s.klasse = &"1"
		s.linie = 10
		s.richtung = Linie.Richtung.HIN if zustaende[i] == SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT else Linie.Richtung.ZURUECK
		s.zustand = zustaende[i] as SchiffZustand.Wert
		schiffe.liste.append(s)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	if voll:
		var fracht: KarteFakes.FakeFracht = KarteFakes.FakeFracht.new()
		fracht.je_ziel = {1: {2: 600}}
		fracht.wege = {Vector2i(1, 2): true}
		port.sichten[Karte.SICHT_FRACHT] = fracht
		var striche: Array[PrognoseLesesicht.Strich] = []
		for id: int in [5, 6, 7]:
			port.log_dazu(id, &"takt_setzen", {"linie": 10})
			striche.append(PrognoseLesesicht.Strich.neu(id, 2, 2))
		port.prognose = PrognoseLesesicht.mit_strichen(PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, 0), striche)
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	var klein: bool = wurzel.size.x < 350.0
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 20.0 if klein else 47.0, &"safe_u": 0.0 if klein else 34.0})
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return true, KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.leiste_h_setzen(72.0)
	_weltkarte(karte, a)
	if voll:
		karte.prognose_wahl(Karte.WAHL_LINIE, 10, 3)


# --- Fracht AC-64 --------------------------------------------------------------------------------------------------

static func _ruhe(wurzel: Control, ab_s: int, dauer_s: int) -> void:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	a.gruenden()
	a.bestuecken()
	if ab_s > 0:
		a.live(ab_s, 600)
	wurzel.set_meta(&"lauf", a)
	var port: BildLesesichtPort = BildLesesichtPort.new(a.kern.lesesicht_port())
	port.sichten_anmelden(Host.sichten_der_darstellung())
	var karte: Karte = _karte(wurzel, port, false)
	_weltkarte(karte, a)
	await wurzel.get_tree().create_timer(1.0).timeout
	print("KARTE_BELEG_G fall=ruhe beginn t=%d" % ab_s)
	var beginn: int = Time.get_ticks_msec()
	var t: int = 0
	var teu: String = _teu(a)
	var punkte: String = _frachtpunkte(karte)
	var ruhig: int = _ruhige_zeichen(karte)
	print("KARTE_PROTOKOLL t=%d kern %s | karte %s" % [ab_s, teu, punkte])
	while t < dauer_s:
		await wurzel.get_tree().process_frame
		var soll: int = mini(dauer_s, (Time.get_ticks_msec() - beginn) / 100)
		while t < soll:
			a.live(1, 1)
			t += 1
			var teu_neu: String = _teu(a)
			if teu_neu != teu:
				print("KARTE_PROTOKOLL t=%d kern %s" % [ab_s + t, teu_neu])
				teu = teu_neu
		var punkte_neu: String = _frachtpunkte(karte)
		if punkte_neu != punkte:
			print("KARTE_PROTOKOLL t=%d karte %s" % [ab_s + t, punkte_neu])
			punkte = punkte_neu
		var ruhig_neu: int = _ruhige_zeichen(karte)
		if ruhig_neu != ruhig:
			print("KARTE_PROTOKOLL t=%d VERSTOSS: Zeichen außerhalb von Frachtpunkten und Schiffen geändert" % (ab_s + t))
			ruhig = ruhig_neu
	print("KARTE_BELEG_G fall=ruhe ende t=%d ms=%d" % [ab_s + t, Time.get_ticks_msec() - beginn])


# Wartende TEU je Hafen und abgelieferte TEU gesamt (Spieler, KI-Reederei) aus der Lesesicht des Kerns.
static func _teu(a: EchterKernAufbau) -> String:
	var sicht: FrachtLesesicht = a.kern.lesesicht_port().snapshot().sicht(Karte.SICHT_FRACHT) as FrachtLesesicht
	if sicht == null:
		return "ohne Fracht"
	var teile: PackedStringArray = PackedStringArray()
	for h: int in sicht.haefen():
		if sicht.wartend_gesamt(h) > 0:
			teile.append("%d:%d" % [h, sicht.wartend_gesamt(h)])
	return "wartend={%s} abgeliefert=%d/%d" % [", ".join(teile), sicht.abgeliefert_gesamt(SPIELER), sicht.abgeliefert_gesamt(KI)]


# Frachtpunkte im Bild je Hafen: volle Punkte, „-n“ schwindende.
static func _frachtpunkte(karte: Karte) -> String:
	var voll: Dictionary = {}
	var weg: Dictionary = {}
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FRACHTPUNKTE and e.form == Zeichenliste.FORM_KREIS:
			var ziel: Dictionary = voll if e.farbe.a >= 0.999 else weg
			ziel[e.quelle] = int(ziel.get(e.quelle, 0)) + 1
	var teile: PackedStringArray = PackedStringArray()
	var hs: Array = voll.keys() + weg.keys().filter(func(h: int) -> bool: return not voll.has(h))
	hs.sort()
	for h: int in hs:
		teile.append("%d:%d%s" % [h, voll.get(h, 0), "-%d" % weg[h] if weg.has(h) else ""])
	return "punkte={%s}" % ", ".join(teile)


# Abdruck aller Zeichen außer Frachtpunkten und Schiffen (mit ihren Ziffern): Er darf sich im Lauf nie ändern.
static func _ruhige_zeichen(karte: Karte) -> int:
	var teile: Array = []
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if not e.ebene in [Zeichenliste.EBENE_FRACHTPUNKTE, Zeichenliste.EBENE_STEHENDE_RUEMPFE,
				Zeichenliste.EBENE_FAHRENDE_FREMDE, Zeichenliste.EBENE_FAHRENDE_EIGENE]:
			teile.append([e.ebene, e.quelle, e.form, e.punkte, e.strich, e.groesse, e.farbe, e.text])
	return hash(teile)


# --- Engpass AC-33 bis AC-35 ---------------------------------------------------------------------------------------

static func _engpass(wurzel: Control, fall: String) -> void:
	var basis: String = {"g_panel_beide": "r25_beide", "g_panel_umstieg": "r25_umstieg", "g_liste": "r25_drei"}[fall]
	var karte: Karte = await ENGPASS.zeigen(wurzel, basis)
	var port: KarteFakes.FakePort = karte._lesesicht as KarteFakes.FakePort
	var sicht: EngpassBesitzerSicht = (port.sichten[Karte.SICHT_ENGPASS] as KarteFakes.FakeEngpass).besitzer_sicht(SPIELER)
	var liste: Callable = func(_s: Snapshot) -> BrennpunktListe:
		var bl: BrennpunktListe = BrennpunktListe.new()
		for e: EngpassBesitzerSicht.Eintrag in sicht.engpaesse:
			bl.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.ENGPASS, e.hafen, 0, e.schwere_pm, [] as Array[StringName]))
		bl.gesamt = sicht.gesamtzahl
		return bl
	var o: Oberflaeche = _oberflaeche(wurzel, karte, port, func(s: Snapshot) -> Array[bool]:
			var offen: Array[bool] = []
			offen.resize((liste.call(s) as BrennpunktListe).eintraege.size())
			return offen)
	o.karte_zweig_quellen_setzen(liste, Callable(), Callable(),
			func(_s: Snapshot, h: int) -> HafenPanel.Daten: return _hafen(sicht, h, port), Callable())
	var q: HostBrennpunktTexte.Quellen = HostBrennpunktTexte.Quellen.new()
	q.hafen = func(_s: Snapshot, h: int) -> HafenPanel.Daten: return _hafen(sicht, h, port)
	q.hafen_texte = HafenPanel.Texte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_HAFEN_PANEL))
	q.texte = _text
	o.brennpunkt_texte_quellen_setzen(
			func(bp: Brennpunkt, s: Snapshot) -> EoBrennpunktText: return HostBrennpunktTexte.lesen(bp, s, q),
			Callable(), Callable())
	await wurzel.get_tree().create_timer(0.4).timeout
	if fall == "g_liste":
		o._oeffnen(Sheet.new(Oberflaeche.BRENNPUNKTLISTE))
	else:
		o._oeffnen(Sheet.new(Oberflaeche.HAFEN, PackedInt64Array([LISSABON])), Oberflaeche.HAFEN)


# Daten des Hafen-Panels aus demselben Eintrag, den die Karte zeichnet.
static func _hafen(sicht: EngpassBesitzerSicht, h: int, port: KarteFakes.FakePort) -> HafenPanel.Daten:
	var d: HafenPanel.Daten = HafenPanel.Daten.new()
	d.hafen = String(ENGPASS_NAMEN.get(h, ""))
	d.kais = 1
	d.belegt = 1
	d.eigene_linie = true
	d.kais_noetig = 1
	d.grenze_b = 600
	for e: EngpassBesitzerSicht.Eintrag in sicht.engpaesse:
		if e.hafen == h:
			for g: int in e.gruende:
				d.gruende.append(HafenPanel.Grund.KAI if g == EngpassBesitzerSicht.Grund.KAI else HafenPanel.Grund.UMSTIEG)
	d.wartend_b = (port.sichten[Karte.SICHT_FRACHT] as KarteFakes.FakeFracht).wartend_gesamt(h)
	d.wartend_eigen = d.wartend_b
	d.wartend_gesamt = d.wartend_b
	d.bremse_greift = d.wartend_b >= d.grenze_b
	if HafenPanel.Grund.KAI in d.gruende:
		d.stau = true
		d.stau_dauer_s = 21_600
		d.jetzt = 32_400
	return d


# --- Nachweis AC-65, AC-70, AC-72 ----------------------------------------------------------------------------------

static func _kerbe(wurzel: Control, fall: String) -> void:
	var karte: Karte = await BAHNEN.zeigen(wurzel, "r22_treffer")
	var port: KarteFakes.FakePort = karte._lesesicht as KarteFakes.FakePort
	var f: NachweisLesesicht.FensterSicht = (port.nachweis as NachweisLesesicht).fenster[0]
	(port.nachweis as NachweisLesesicht).skala_geld = SKALA
	f.laenge_s = ACHT_H_S
	var z: NachweisLesesicht.Zeile = f.zeilen[0]
	z.art = NachweisSatz.ART_TAKT
	z.alter_wert = 86_400
	z.neuer_wert = 43_200
	z.se = 2
	z.betrag = 630_000
	z.vergleich = 1
	z.kerbe = true
	var o: Oberflaeche = _oberflaeche(wurzel, karte, port)
	o.ergebniskarten_quelle_setzen(_quelle(port, "Rotterdam – Dakar"))
	await wurzel.get_tree().create_timer(0.4).timeout
	var d: float = 21.0 if fall == "g_kerbe21" else 23.0
	var p: Vector2 = karte.kerben()[0].mitte + Vector2(230 - 110, 520 - 260).normalized() * d
	karte._tipp(p)
	print("KARTE_BELEG_G fall=%s kerbe=%s tipp=%s sheet=%s" % [fall, str(karte.kerben()[0].mitte), str(p),
			str(o.stapel().oben().art) if o.stapel().oben() != null else "keins"])


static func _quelle(port: LesesichtPort, ziel: String) -> Callable:
	var b: ErgebniskarteDatenAusFenster.Bausteine = ErgebniskarteDatenAusFenster.Bausteine.new()
	b.namen = func(_z: NachweisLesesicht.Zeile) -> PackedStringArray: return PackedStringArray([ziel, "", ""])
	return HostOberflaeche.ergebniskarten_quelle(port, NachweisSatz.aus_text(FileAccess.get_file_as_string(NACHWEIS_TEXTE)),
			_text, -1, b)


# Karte eines `kai_kaufen` über `kai_preis` auf dem Weg des Hosts (Lesesicht, Satz, Daten).
static func _kaikauf() -> Ergebniskarte.Daten:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.log_dazu(EINGRIFF, NachweisSatz.ART_KAI_KAUFEN)
	var sicht: NachweisLesesicht = NachweisLesesicht.new()
	sicht.skala_geld = SKALA
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.zustand = NachweisZustand.Wert.GESEHEN
	f.ergebnisse_da = true
	f.laenge_s = ACHT_H_S
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.eingriff_id = EINGRIFF
	z.art = NachweisSatz.ART_KAI_KAUFEN
	z.ziel = LISSABON
	z.alter_wert = 1
	z.neuer_wert = 2
	z.zustand = NachweisZustand.Wert.GESEHEN
	z.ermittelt = true
	z.se = 1
	z.betrag = 120_000
	z.einmalig_gezahlt = true
	z.gezahlt = KAI_PREIS
	f.zeilen.append(z)
	sicht.fenster.append(f)
	port.nachweis = sicht
	return (_quelle(port, "Lissabon").call(port.snapshot(), PackedInt64Array([0])) as Array)[0]


static func _fuenf() -> Array:
	var plus: Ergebniskarte.Daten = _daten(Ergebniskarte.Art.EINGRIFF, 2, "Plus · mittel",
			"Takt Rotterdam – Dakar von 24 h auf 12 h: 120 TEU mehr abgeliefert.", "+6 300,00 Geld in 8 h")
	plus.vergleich_text = "stärker als prognostiziert"
	var minus: Ergebniskarte.Daten = _daten(Ergebniskarte.Art.EINGRIFF, -2, "Minus · mittel",
			"Schiffe auf Hamburg – Lissabon von 3 auf 2: 60 TEU weniger abgeliefert.", "−1 200,00 Geld in 8 h")
	minus.vergleich_text = "anders als prognostiziert"
	var kaum: Ergebniskarte.Daten = _daten(Ergebniskarte.Art.EINGRIFF, 0, "kaum Wirkung",
			"Takt Lissabon – New York von 12 h auf 10 h.", "+40,00 Geld in 8 h")
	var rest: Ergebniskarte.Daten = _daten(Ergebniskarte.Art.REST, 1, "Plus · klein",
			"Was nach den einzelnen Eingriffen übrig bleibt: Markt, KI-Reederei und das Zusammenwirken.", "+190,00 Geld in 8 h")
	rest.zusammen_text = "zusammen:"
	rest.zusammen_stufe = 2
	rest.zusammen_stufe_text = "Plus · mittel"
	rest.zusammen_betrag_text = "+5 330,00 Geld"
	var ohne: Ergebniskarte.Daten = _daten(Ergebniskarte.Art.NICHT_ERMITTELT, 0, "",
			"Schiffe auf Hamburg – Lissabon von 2 auf 3: In diesem Fenster hatten schon 3 Maßnahmen einen Nachweis.", "")
	ohne.nicht_ermittelt_text = "nicht ermittelt"
	return [plus, minus, kaum, rest, ohne]


static func _daten(art: Ergebniskarte.Art, stufe: int, stufe_text: String, satz: String, betrag: String) -> Ergebniskarte.Daten:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.art = art
	d.stufe = stufe
	d.stufe_text = stufe_text
	d.satz = satz
	d.betrag_text = betrag
	return d


static func _karten(wurzel: Control, daten: Array) -> void:
	var werte: ErgebniskarteWerte = _ek_werte()
	var grund: ColorRect = ColorRect.new()
	grund.color = werte.schrift_auf_pille
	grund.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(grund)
	var liste: VBoxContainer = VBoxContainer.new()
	liste.name = "Karten"
	liste.position = Vector2(16, 16)
	liste.size = Vector2(float(LAGE["b"]) - 32.0, 0)
	liste.add_theme_constant_override(&"separation", 12)
	wurzel.add_child(liste)
	for d: Ergebniskarte.Daten in daten:
		liste.add_child(Ergebniskarte.new(werte, d))


# --- Aufbau --------------------------------------------------------------------------------------------------------

static func _karte(wurzel: Control, port: LesesichtPort, reduziert: bool = true) -> Karte:
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	var lage: PlattformLage = PlattformLage.new({&"safe_o": LAGE["safe_o"], &"safe_u": LAGE["safe_u"]})
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return reduziert, KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.leiste_h_setzen(72.0)
	return karte


static func _oberflaeche(wurzel: Control, karte: Karte, port: LesesichtPort,
		brennpunkte: Callable = func(_s: Snapshot) -> Array[bool]: return [] as Array[bool]) -> Oberflaeche:
	var o: Oberflaeche = load(SZENE).instantiate() as Oberflaeche
	wurzel.add_child(o)
	var roh: Dictionary = HostOberflaeche.dateien_lesen()
	var schiffs_roh: String = String(roh[HostOberflaeche.PFAD_SCHIFFS_PANEL])
	o.einrichten(port, StilleKommandos.new(), StillePrognose.new(), karte, _text, brennpunkte,
			OberflaecheMasse.aus_text(String(roh[HostOberflaeche.PFAD_MASSE])))
	o.bild_setzen(LAGE, float(LAGE["safe_o"]))
	o.karte_zweig_werte_setzen(_ek_werte(), LinienPanel.Texte.aus_text(String(roh[HostOberflaeche.PFAD_LINIEN_PANEL])),
			SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(String(roh[HostOberflaeche.PFAD_HAFEN_PANEL])),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(String(roh[HostOberflaeche.PFAD_PROGNOSE_ZEILE])))
	return o


static func _ek_werte() -> ErgebniskarteWerte:
	return ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_ERGEBNISKARTE))


static func _text(schluessel: StringName) -> String:
	for pfad: String in [OBERFLAECHE_TEXTE, NACHWEIS_TEXTE]:
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pfad))
		for t: Variant in [d] + d.values():
			if t is Dictionary and (t as Dictionary).has(String(schluessel)):
				return String((t as Dictionary)[String(schluessel)])
	return String(schluessel)


# Knoten mit dem Inhalt des Sheets, sonst die Wurzel.
static func _inhalt(wurzel: Control) -> Node:
	for k: Node in wurzel.get_children():
		if k is Oberflaeche and (k as Oberflaeche).sheet() != null:
			return (k as Oberflaeche).sheet()
	return wurzel


static func _texte_sichtbar(wurzel: Control) -> Array[String]:
	var aus: Array[String] = []
	for l: Node in _inhalt(wurzel).find_children("*", "Label", true, false):
		if (l as Label).is_visible_in_tree():
			aus.append("%s [%s]" % [(l as Label).text, (l as Label).get_theme_color(&"font_color").to_html(false)])
	return aus


static func _knoepfe(wurzel: Control) -> int:
	var n: int = 0
	for b: Node in _inhalt(wurzel).find_children("*", "BaseButton", true, false):
		n += 1 if (b as BaseButton).is_visible_in_tree() else 0
	return n
