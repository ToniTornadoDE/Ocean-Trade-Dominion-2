## Messszene der Karte im Messbau (Story karte/023; KN AC-33, KN OQ-1, Schiffe AC-62; ADR-0003 §1, ADR-0008 §7).
## Startet den Host wie im Spiel: Die Karte entsteht aus den Produktionsdaten (Weltdaten, Darstellungswerte
## `assets/data/darstellung/karte.json`, Startwelt des Kerns), ohne Fakes und ohne Fixture. Erreichbar im
## Messbau-Export über `?szene=karte&fall=<fall>`, optional `&dauer=<s>` (Vorgabe 60) und `&laeufe=<n>` (Vorgabe 5).
## Fälle:
## [br]- `platzwahl`: Dauer von 10 ganzen Platzwahl-Läufen über die Häfen der Startwelt (OQ-1).
## [br]- `ac33`: Zeichen-Anforderungen je Sekunde im Leerlauf und beim Ziehen in der Nahsicht (je `dauer` s).
## [br]- `ac62`: erzwungenes Zeichnen über [MessbauSteuerung] (einziger Aufrufer des Seams), ein Warmlauf und `laeufe`
##   Läufe mit und ohne Heckwelle (ohne: reduzierte Bewegung); gezählt werden Bilder, Intervalle ab 33 ms und
##   Draw-Calls je Bild (Median).
## Die Szene meldet Beobachtungen, kein Urteil (die Schwellen von AC-62 setzen 150 eigene fahrende Rümpfe voraus; die
## Startwelt hat weniger, die Zahl steht im Bericht). Ausgabe als Konsolenzeile `MESSBAU_KARTE {json}` und im Bild.
## Nur im Messbau sinnvoll; ohne Tag `messbau` gibt es keine Steuerung, und `ac62` meldet `steuerung=false`.
extends Control

## Der Host, das Spiel.
const HOST_SZENE: String = "res://src/host/host.tscn"
## Grenze eines langsamen Bildintervalls in ms (Schiffe AC-62).
const LANGSAM_MS: float = 33.0
## Vorgaben der Messdauer je Lauf in s und der Läufe je Bedingung (Schiffe AC-62).
const DAUER_S: int = 60
const LAEUFE: int = 5
## Läufe der Platzwahl (OQ-1).
const PLATZWAHL_LAEUFE: int = 10

var _anzeige: Label


func _ready() -> void:
	_anzeige = Label.new()
	_anzeige.position = Vector2(8, 8)
	_anzeige.size = Vector2(380, 400)
	_anzeige.autowrap_mode = TextServer.AUTOWRAP_WORD
	_anzeige.add_theme_color_override("font_color", Color.LIME)
	_anzeige.add_theme_color_override("font_outline_color", Color.BLACK)
	_anzeige.add_theme_constant_override("outline_size", 4)
	_anzeige.z_index = 100
	var host: Host = (load(HOST_SZENE) as PackedScene).instantiate()
	add_child(host)
	add_child(_anzeige)
	var suche: String = ""
	if OS.has_feature("web"):
		suche = str(JavaScriptBridge.eval("location.search", true))
	_messen.call_deferred(host, suche)


## Wert des Parameters [param name] in [param suche] (`?a=1&b=2`); leer, wenn er fehlt.
static func parameter(suche: String, name: String) -> String:
	for teil: String in suche.trim_prefix("?").split("&", false):
		if teil.begins_with(name + "="):
			return teil.substr(name.length() + 1)
	return ""


## Ganzzahl des Parameters [param name] in [param suche]; [param vorgabe], wenn er fehlt oder nicht positiv ist.
static func zahl(suche: String, name: String, vorgabe: int) -> int:
	var t: String = parameter(suche, name)
	return int(t) if t.is_valid_int() and int(t) > 0 else vorgabe


## Beobachtung eines Laufs aus den Bildintervallen [param intervalle_ms] und den Draw-Calls je Bild [param calls]:
## Bilder, Intervalle ab [constant LANGSAM_MS] ms, Median der Draw-Calls.
static func lauf_bericht(intervalle_ms: Array[float], calls: Array[int]) -> Dictionary:
	var langsam: int = 0
	for i: float in intervalle_ms:
		if i >= LANGSAM_MS:
			langsam += 1
	var c: Array[float] = []
	for x: int in calls:
		c.append(float(x))
	return {"bilder": intervalle_ms.size(), "langsam": langsam, "draw_calls_median": median(c)}


## Median von [param werte]; 0 bei leerer Liste.
static func median(werte: Array[float]) -> float:
	if werte.is_empty():
		return 0.0
	var s: Array[float] = werte.duplicate()
	s.sort()
	var n: int = s.size()
	return s[n / 2] if n % 2 == 1 else (s[n / 2 - 1] + s[n / 2]) * 0.5


## Zahl der Rümpfe und Heckwellen-Marken im letzten Bild der Karte [param karte]: eigene fahrende, alle fahrenden.
static func ruempfe_zaehlen(karte: Karte) -> Dictionary:
	var eigen: int = 0
	var alle: int = 0
	var marken: int = 0
	if karte.bild() != null and karte.bild().zeichenliste != null:
		for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
			if KarteWellen.ist_welle(e.form):
				marken += 1
			elif e.form == Zeichenliste.FORM_RUMPF:
				if e.ebene == Zeichenliste.EBENE_FAHRENDE_EIGENE:
					eigen += 1
					alle += 1
				elif e.ebene == Zeichenliste.EBENE_FAHRENDE_FREMDE:
					alle += 1
	return {"eigene_fahrende": eigen, "fahrende": alle, "wellen_marken": marken}


func _messen(host: Host, suche: String) -> void:
	var fall: String = parameter(suche, "fall")
	var dauer_s: int = zahl(suche, "dauer", DAUER_S)
	var laeufe: int = zahl(suche, "laeufe", LAEUFE)
	var baum: SceneTree = get_tree()
	_anzeige.text = "Messbau Karte %s: Start ..." % fall
	await baum.create_timer(2.0).timeout
	var e: Host.Ergebnis = host.start_ergebnis()
	var b: Dictionary = {"fall": fall, "messbau_tag": OS.has_feature("messbau"), "dauer_s": dauer_s,
			"quelle": "Produktionsdaten (Host-Start, Startwelt), keine Fakes"}
	if OS.has_feature("web"):
		b["user_agent"] = str(JavaScriptBridge.eval("navigator.userAgent", true))
	if e == null or e.karte == null:
		b["fehler"] = "keine Karte" if e == null else "keine Karte (%s)" % String(e.fehler)
		_melden(b)
		return
	var karte: Karte = e.karte
	b["haefen"] = karte.weltdaten().haefen.size() if karte.weltdaten() != null else 0
	b["bild_start"] = ruempfe_zaehlen(karte)
	match fall:
		"platzwahl":
			var werte: KarteWerte = KarteWerte.aus_text(FileAccess.get_file_as_string(Host.PFAD_KARTE))
			var us: Array[float] = []
			for i: int in PLATZWAHL_LAEUFE:
				var eingaben: Array[PlatzwahlHafen.Eingabe] = karte.platzwahl_eingaben()
				var t0: int = Time.get_ticks_usec()
				Platzwahl.lauf(eingaben, werte)
				us.append(float(Time.get_ticks_usec() - t0))
				await baum.process_frame
			b["platzwahl_us"] = us
			b["platzwahl_median_us"] = median(us)
		"ac33":
			_anzeige.text = "Messbau Karte ac33: Ruhe (%d s) ..." % dauer_s
			b["ruhe_fps"] = await _karte_fps(karte, baum, dauer_s, Callable())
			karte.nah()
			await baum.create_timer(1.0).timeout
			_anzeige.text = "Messbau Karte ac33: Ziehen in der Nahsicht (%d s) ..." % dauer_s
			var start: Vector2 = karte.kartenflaeche().get_center()
			var druck: InputEventScreenTouch = InputEventScreenTouch.new()
			druck.position = start
			druck.pressed = true
			get_viewport().push_input(druck)
			var schritt: Array[int] = [0]
			b["ziehen_fps"] = await _karte_fps(karte, baum, dauer_s, func() -> void:
				schritt[0] += 1
				var d: InputEventScreenDrag = InputEventScreenDrag.new()
				d.position = start + Vector2(sin(float(schritt[0]) * 0.05) * 60.0, cos(float(schritt[0]) * 0.05) * 60.0)
				get_viewport().push_input(d))
			var los: InputEventScreenTouch = InputEventScreenTouch.new()
			los.position = start
			los.canceled = true
			get_viewport().push_input(los)
			b["bildrate_milli_formel"] = karte.bildrate_milli()
		"ac62":
			b["steuerung"] = e.messbau_steuerung != null
			if e.messbau_steuerung == null:
				_melden(b)
				return
			e.messbau_steuerung.zeichnen_erzwingen(true)
			var mit: Array[Dictionary] = []
			var ohne: Array[Dictionary] = []
			for welle: bool in [true, false]:
				karte.bewegung_reduziert_setzen(not welle)
				for n: int in laeufe + 1:
					_anzeige.text = "Messbau Karte ac62: %s Welle, %s (%d s)" % ["mit" if welle else "ohne",
							"Warmlauf" if n == 0 else "Lauf %d/%d" % [n, laeufe], dauer_s]
					var l: Dictionary = await _lauf62(baum, dauer_s)
					l["lauf"] = n
					l["welle"] = welle
					l["bild"] = ruempfe_zaehlen(karte)
					l["wellen_aufrufe"] = karte.wellen_aufrufe()
					if n > 0:
						(mit if welle else ohne).append(l)
						print("MESSBAU_KARTE_LAUF ", JSON.stringify(l))
			karte.bewegung_reduziert_setzen(false)
			e.messbau_steuerung.zeichnen_erzwingen(false)
			b["ac62"] = {"mit": mit, "ohne": ohne}
		_:
			b["fehler"] = "unbekannter Fall (platzwahl, ac33, ac62)"
	_melden(b)


func _melden(b: Dictionary) -> void:
	var text: String = "MESSBAU_KARTE " + JSON.stringify(b)
	print(text)
	_anzeige.text = "Messbau Karte fertig\n" + JSON.stringify(b, " ").substr(0, 1500)


# Zeichen-Anforderungen der Karte je Sekunde über [param dauer_s]; [param je_bild] läuft in jedem Bild (Ziehen).
static func _karte_fps(karte: Karte, baum: SceneTree, dauer_s: int, je_bild: Callable) -> float:
	var a0: int = karte.zeichen_anforderungen()
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < dauer_s * 1000:
		if je_bild.is_valid():
			je_bild.call()
		await baum.process_frame
	var ms: float = float(Time.get_ticks_msec() - t0)
	return snappedf(float(karte.zeichen_anforderungen() - a0) * 1000.0 / ms, 0.01) if ms > 0.0 else 0.0


# Ein Lauf von AC-62: Bildintervalle und Draw-Calls je Bild über [param dauer_s].
static func _lauf62(baum: SceneTree, dauer_s: int) -> Dictionary:
	var intervalle: Array[float] = []
	var calls: Array[int] = []
	await baum.process_frame
	var t0: int = Time.get_ticks_usec()
	var vorher: int = t0
	while Time.get_ticks_usec() - t0 < dauer_s * 1000000:
		await baum.process_frame
		var jetzt: int = Time.get_ticks_usec()
		intervalle.append(float(jetzt - vorher) / 1000.0)
		vorher = jetzt
		calls.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	return lauf_bericht(intervalle, calls)
