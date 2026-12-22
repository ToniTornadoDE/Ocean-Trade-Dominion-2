## Leistungsmessung der Karte im Web-Testbau (Story karte/023; KN AC-33, Schiffe AC-62, KN OQ-1). Echte [Karte] mit `KN_S1`
## und 150 eigenen fahrenden Rümpfen. Aufruf `?szene=karte_zeichenliste&fall=<fall>`, optional `&dauer=<s>` (Messdauer je
## Lauf, Vorgabe 60), `&laeufe=<n>` (Läufe je Bedingung, Vorgabe 5) und `&welle=0` (ohne Heckwelle, für `kn-akku.md`). Fälle:
## [br]- `kl_platzwahl`: Dauer eines ganzen Platzwahl-Laufs über `KN_S1` (10 Läufe, OQ-1) und Bilder je Lauf in Schritten
##   bei `platzwahl_bild_us` 4000 und 8000 (je 6 Läufe aus dem Wechsel Nahsicht/Übersicht).
## [br]- `kl_ac33`: Bildrate der Karte (Zeichen-Anforderungen je Sekunde) im Leerlauf mit und ohne fahrende eigene Rümpfe und
##   beim Ziehen in der Nahsicht (je `dauer` s; das Ziehen schiebt je Bild ein `InputEventScreenDrag` ein).
## [br]- `kl_ac62`: erzwungenes Zeichnen (`KarteSeams.zeichnen_erzwingen`), je Bedingung (Ruhe; Prognose als belegte Scheibe
##   von `GeraetebudgetMessung.SCHEIBE_US` je Bild) ein Warmlauf und `laeufe` Läufe mit und ohne Heckwelle; gezählt werden
##   Bildintervalle und Draw-Calls je Bild. Kein simuliertes Ziehen.
## Die Szene setzt `KarteSeams.messbau` selbst: Das Preset `Messbau` schließt `tests/` aus, darum misst die Karte im Testbau
## (Abweichung von ADR-0008 §7, im Beleg vermerkt). Ergebnis als Konsolenzeile `KARTE_LEISTUNG_JSON`, als Anzeige im Bild
## (Gerät ohne Konsole) und per POST an `/protokoll` (Versuchsprotokoll-Server), wenn einer läuft. Nur Testgerüst.
extends RefCounted

const KN: GDScript = preload("res://tests/fixtures/karte/kn_s1.gd")
const TESTGERUEST: GDScript = preload("res://tests/web/testgeruest_web.gd")
const RUEMPFE: int = 150


## Baut die Karte in [param wurzel] und misst den Fall [param fall].
static func zeigen(wurzel: Control, fall: String) -> void:
	var dauer_s: int = _zahl("dauer", KarteLeistungMessung.AC62_DAUER_S)
	var laeufe: int = _zahl("laeufe", KarteLeistungMessung.AC62_LAEUFE)
	var werte: KarteWerte = KarteFakes.werte()
	if _zahl("welle", 1) == 0 or (OS.has_feature("web") and TESTGERUEST.parameter(TESTGERUEST.startsuche, "welle") == "0"):
		werte.welle_marken = 0.0
	var welle_marken: float = werte.welle_marken
	var schiffe: KarteFakes.FakeSchiffe = _schiffe()
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: KN.netz(KN.LINIEN_S1), Karte.SICHT_SCHIFFE: schiffe,
			Karte.SICHT_ENGPASS: KN.engpass()}
	var seams: KarteSeams = KarteSeams.new()
	seams.messbau = true
	var lage: PlattformLage = PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0})
	var karte: Karte = Karte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wurzel.add_child(karte)
	karte.einrichten(port, func() -> PlattformLage: return lage, NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return false, seams, KarteHostPort.new(), werte)
	karte.leiste_h_setzen(72.0)
	karte.weltdaten_setzen(KN.weltdaten(KN.lagen_s1()))
	var anzeige: Label = Label.new()
	anzeige.position = Vector2(8, 8)
	anzeige.add_theme_color_override("font_color", Color.LIME)
	anzeige.add_theme_color_override("font_outline_color", Color.BLACK)
	anzeige.add_theme_constant_override("outline_size", 4)
	wurzel.add_child(anzeige)
	var umgebung: String = "headless"
	if OS.has_feature("web"):
		umgebung = GeraeteBericht.umgebung_aus_user_agent(str(JavaScriptBridge.eval("navigator.userAgent", true)))
	anzeige.text = "Karte-Leistung %s (%s): Aufbau ..." % [fall, umgebung]
	var baum: SceneTree = wurzel.get_tree()
	await baum.create_timer(1.0).timeout
	var ergebnis: Dictionary = {"fall": fall, "umgebung": umgebung, "dauer_s": dauer_s, "ruempfe": RUEMPFE,
			"vorwert": umgebung != "safari", "messbau_seam_im_testbau": true}
	match fall:
		"kl_platzwahl":
			var laeufe_us: Array[float] = []
			for i: int in 10:
				var eingaben: Array[PlatzwahlHafen.Eingabe] = karte._platzwahl_eingaben(karte.bild())
				var t0: int = Time.get_ticks_usec()
				Platzwahl.lauf(eingaben, werte)
				laeufe_us.append(float(Time.get_ticks_usec() - t0))
				await baum.process_frame
			ergebnis["oq1"] = KarteLeistungMessung.oq1(laeufe_us)
			ergebnis["laeufe_us"] = laeufe_us
			ergebnis["haefen"] = KN.lagen_s1().size()
			# Bilder je Lauf in Schritten bei `platzwahl_bild_us` 4000 (Platzhalter) und 8000 (Nutzerentscheid 8c).
			var bilder: Dictionary = {}
			for budget: int in [4000, 8000]:
				karte.platzwahl_bild_us_setzen(budget)
				var je: Array[int] = []
				for k: int in 6:
					var vorher: int = karte.platzwahl_laeufe()
					if k % 2 == 0:
						karte.nah()
					else:
						karte.welt()
					var warten: int = 0
					while karte.platzwahl_laeufe() == vorher and warten < 300:
						await baum.process_frame
						warten += 1
					var n: int = 0
					while karte.platzwahl_laeuft() and n < 1000:
						await baum.process_frame
						n += 1
					je.append(n + 1)
					await baum.create_timer(0.5).timeout
				bilder[str(budget)] = je
			ergebnis["bilder_je_lauf"] = bilder
		"kl_ac33":
			anzeige.text = "Karte-Leistung AC-33: Ruhe mit Rümpfen (%d s) ..." % dauer_s
			var mit: float = await _karte_fps(karte, baum, dauer_s, Callable())
			var liste: Array = schiffe.liste.duplicate()
			schiffe.liste.clear()
			anzeige.text = "Karte-Leistung AC-33: Ruhe ohne Rümpfe (%d s) ..." % dauer_s
			await baum.create_timer(0.5).timeout
			var ohne: float = await _karte_fps(karte, baum, dauer_s, Callable())
			schiffe.liste.assign(liste)
			karte.nah()
			await baum.create_timer(1.0).timeout
			anzeige.text = "Karte-Leistung AC-33: Ziehen in der Nahsicht (%d s) ..." % dauer_s
			var start: Vector2 = karte.kartenflaeche().get_center()
			var druck: InputEventScreenTouch = InputEventScreenTouch.new()
			druck.position = start
			druck.pressed = true
			wurzel.get_viewport().push_input(druck)
			var schritt: Array[int] = [0]
			var ziehen: float = await _karte_fps(karte, baum, dauer_s, func() -> void:
				schritt[0] += 1
				var d: InputEventScreenDrag = InputEventScreenDrag.new()
				d.position = start + Vector2(sin(float(schritt[0]) * 0.05) * 60.0, cos(float(schritt[0]) * 0.05) * 60.0)
				wurzel.get_viewport().push_input(d))
			var los: InputEventScreenTouch = InputEventScreenTouch.new()
			los.position = start
			los.canceled = true
			wurzel.get_viewport().push_input(los)
			ergebnis["ac33"] = KarteLeistungMessung.ac33_urteil(mit, ohne, ziehen)
			ergebnis["bildrate_milli_formel"] = karte.bildrate_milli()
		"kl_ac62":
			seams.zeichnen_erzwingen(true)
			var bedingungen: Dictionary = {}
			for prognose: bool in [false, true]:
				var mit: Array[Dictionary] = []
				var ohne: Array[Dictionary] = []
				for welle: bool in [true, false]:
					werte.welle_marken = welle_marken if welle else 0.0
					for n: int in laeufe + 1:
						anzeige.text = "Karte-Leistung AC-62: %s, %s Welle, %s (%d s)" % [
								"Prognose" if prognose else "Ruhe", "mit" if welle else "ohne",
								"Warmlauf" if n == 0 else "Lauf %d/%d" % [n, laeufe], dauer_s]
						var l: Dictionary = await _lauf62(baum, dauer_s, n, welle, prognose)
						if n > 0:
							(mit if welle else ohne).append(l)
							print("KARTE_LEISTUNG_LAUF ", JSON.stringify(l))
				bedingungen["prognose" if prognose else "ruhe"] = {
						"urteil": KarteLeistungMessung.ac62_urteil(mit, ohne, dauer_s), "mit": mit, "ohne": ohne}
			werte.welle_marken = welle_marken
			seams.zeichnen_erzwingen(false)
			ergebnis["ac62"] = bedingungen
	print("KARTE_LEISTUNG_JSON ", JSON.stringify(ergebnis))
	anzeige.text = "Karte-Leistung fertig (%s)\n%s" % [umgebung, JSON.stringify(ergebnis, " ").substr(0, 1500)]
	if OS.has_feature("web"):
		var zeile: Dictionary = GeraeteBericht.protokollzeile("karte-" + fall.replace("_", "-"), umgebung, ergebnis,
				int(Time.get_unix_time_from_system()))
		var stand: String = await GeraeteBericht.hochladen(baum, zeile)
		anzeige.text += "\nUpload: %s" % stand
		print("KARTE_LEISTUNG_UPLOAD ", stand)


# 150 eigene fahrende Rümpfe auf den Abschnitten der eigenen Linien von KN_S1.
static func _schiffe() -> KarteFakes.FakeSchiffe:
	var s: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	var abschnitte: Array[Array] = []
	var ks: Array = KN.LINIEN_S1.keys()
	ks.sort()
	for k: int in ks:
		var folge: Array = KN.LINIEN_S1[k][0]
		for i: int in range(1, folge.size()):
			abschnitte.append([k, int(folge[i - 1]), int(folge[i])])
	for q: int in range(1, RUEMPFE + 1):
		var a: Array = abschnitte[q % abschnitte.size()]
		s.fahrend_dazu(q, KN.SPIELER, int(a[1]), int(a[2]))
		s.liste[q - 1].linie = int(a[0])
		s.liste[q - 1].t_start = -100 - q
		s.liste[q - 1].t_ankunft = 100 + q
	return s


# Zeichen-Anforderungen der Karte je Sekunde über [param dauer_s]; [param je_bild] läuft in jedem Bild (Ziehen).
static func _karte_fps(karte: Karte, baum: SceneTree, dauer_s: int, je_bild: Callable) -> float:
	var a0: int = karte.zeichen_anforderungen()
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < dauer_s * 1000:
		if je_bild.is_valid():
			je_bild.call()
		await baum.process_frame
	return KarteLeistungMessung.fps(karte.zeichen_anforderungen() - a0, float(Time.get_ticks_msec() - t0))


# Ein Lauf von AC-62: Bildintervalle und Draw-Calls je Bild über [param dauer_s]; mit [param prognose] belegt jedes Bild
# eine Scheibe von `GeraetebudgetMessung.SCHEIBE_US` (Ersatz für die laufende Prognose bei vollem Budget).
static func _lauf62(baum: SceneTree, dauer_s: int, nummer: int, welle: bool, prognose: bool) -> Dictionary:
	var intervalle: Array[float] = []
	var calls: Array[int] = []
	await baum.process_frame
	var t0: int = Time.get_ticks_usec()
	var vorher: int = t0
	while Time.get_ticks_usec() - t0 < dauer_s * 1000000:
		if prognose:
			var ende: int = Time.get_ticks_usec() + GeraetebudgetMessung.SCHEIBE_US
			while Time.get_ticks_usec() < ende:
				pass
		await baum.process_frame
		var jetzt: int = Time.get_ticks_usec()
		intervalle.append(float(jetzt - vorher) / 1000.0)
		vorher = jetzt
		calls.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	return KarteLeistungMessung.ac62_lauf(nummer, welle, prognose, intervalle, calls)


static func _zahl(name: String, vorgabe: int) -> int:
	if not OS.has_feature("web"):
		return vorgabe
	var t: String = TESTGERUEST.parameter(TESTGERUEST.startsuche, name)
	return int(t) if t.is_valid_int() and int(t) > 0 else vorgabe
