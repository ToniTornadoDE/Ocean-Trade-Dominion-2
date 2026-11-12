# PROTOTYPE - NOT FOR PRODUCTION
# Misst Budgets fuer AC-51, AC-52, AC-54. Warmlauf, dann 5 Laeufe, Median und Maximum.
extends Control

const Last := preload("res://last.gd")
const START := 1794096000
const DAUER := 172800
const FENSTER_BEGRENZT := 14400
const HORIZONT := 2880
const BUDGET_48H_US := 2000000
const ERSTANZEIGE_US := 100000
const RENDER_US := 6000
const RESERVE_US := 2000
const BUDGET_MIN := 2000
const BUDGET_MAX := 10000
const C_MAX_US := 2000
const MIN_SUMME_US := 50000
# Bezugsdichte zuerst; Schiffe sind so gewaehlt, dass rund 26000/8700/2900 je Tag entstehen.
const DICHTEN := [[405, "26 000"], [132, "8 700"], [41, "2 900"]]
const GOLD := Color("#D4A848")
const ROT := Color("#EC4C20")
const CREME := Color("#ECE4D4")
const GRAU := Color("#C8C0B0")
const TIEF := Color("#0C3440")
const MITTEL := Color("#184C58")

var liste: VBoxContainer
var summe: Label
var status: Label
var werte := {}
var aufloesung := 1
var ist_web := false


func _ready() -> void:
	ist_web = OS.has_feature("web")
	_baue_ui()
	await get_tree().process_frame
	await get_tree().process_frame
	_timer()
	await _nachholen_alle()
	await _kopien()
	if ist_web:
		await _bilder()
	await _kontrolle()
	_zeige()
	var text := JSON.stringify({"ua": _ua(), "ziel": "web" if ist_web else "headless", "aufloesung_us": str(aufloesung), "werte": werte}, "", true)
	print("ERGEBNIS ", text)
	if ist_web:
		await _senden(text)
	elif DisplayServer.get_name() == "headless":
		get_tree().quit(0)


func _ua() -> String:
	return str(JavaScriptBridge.eval("navigator.userAgent", true)) if ist_web else "headless"


func _median(a: Array) -> int:
	var s := a.duplicate()
	s.sort()
	return s[s.size() / 2]


func _setze(id: String, wert: Variant) -> void:
	werte[id] = str(wert)


func _gemessen(us: int) -> bool:
	return us >= 10 * aufloesung


func _timer() -> void:
	var kleinste := 0
	var letzte := Time.get_ticks_usec()
	for i in 300000:
		var jetzt := Time.get_ticks_usec()
		if jetzt != letzte:
			if kleinste == 0 or jetzt - letzte < kleinste:
				kleinste = jetzt - letzte
			letzte = jetzt
	aufloesung = maxi(kleinste, 1)


func _nachholen_alle() -> void:
	for d: Array in DICHTEN:
		status.text = "Nachholen, %s je Tag ..." % d[1]
		await get_tree().process_frame
		var zeiten: Array = []
		var erster := 0
		var ev := 0
		for i in 6:
			var l := Last.new()
			l.aufbau(d[0])
			var t0 := Time.get_ticks_usec()
			l.rechne_bis(START + DAUER)
			var dt := Time.get_ticks_usec() - t0
			ev = l.ereignisse
			if i == 0:
				erster = dt
			else:
				zeiten.append(dt)
			await get_tree().process_frame
		var med := _median(zeiten)
		var kosten_ns := med * 1000 / ev
		var budget_ns := BUDGET_48H_US * 1000 / ev
		var k: String = d[1]
		_setze("n_%s_ereignisse_tag" % k, ev / 2)
		_setze("n_%s_erster_us" % k, erster)
		_setze("n_%s_median_us" % k, med)
		_setze("n_%s_max_us" % k, zeiten.max())
		_setze("n_%s_gemessen" % k, "JA" if _gemessen(med) else "NICHT GEMESSEN")
		_setze("n_%s_kosten_ns" % k, kosten_ns)
		_setze("n_%s_budget_ns" % k, budget_ns)
		_setze("n_%s_spielraum_ns" % k, budget_ns - kosten_ns)


func _wdh(c: Callable) -> int:
	var t0 := Time.get_ticks_usec()
	var n := 0
	while Time.get_ticks_usec() - t0 < MIN_SUMME_US or n < 3:
		c.call()
		n += 1
	return (Time.get_ticks_usec() - t0) / n


func _basis(schiffe: int) -> RefCounted:
	var b := Last.new()
	b.aufbau(schiffe)
	b.rechne_bis(START + 3600)
	return b


func _kopien() -> void:
	status.text = "Zustandskopie ..."
	await get_tree().process_frame
	var b := _basis(DICHTEN[0][0])
	var bytes := var_to_bytes(b.zustand())
	_setze("zustand_kb", bytes.size() / 1024)
	var dup := _wdh(func(): b.kopie())
	await get_tree().process_frame
	var ser := _wdh(func(): bytes_to_var(var_to_bytes(b.zustand())))
	await get_tree().process_frame
	var p: PackedInt64Array = b.flach()
	var fl := _wdh(func():
		var q := p.duplicate()
		q[0] = 1)
	_setze("kopie_dup_us", dup)
	_setze("kopie_bytes_us", ser)
	_setze("kopie_flach_us", fl)
	_setze("kopie_dup_us_je_kb", dup / maxi(bytes.size() / 1024, 1))


func _budget(frame_us: int) -> int:
	return clampi(frame_us - RENDER_US - RESERVE_US, BUDGET_MIN, BUDGET_MAX)


func _bilder() -> void:
	status.text = "Bildzeit ..."
	await get_tree().process_frame
	var t0 := Time.get_ticks_usec()
	for i in 120:
		await get_tree().process_frame
	var frame_us := (Time.get_ticks_usec() - t0) / 120
	var budget := _budget(frame_us)
	_setze("frame_us", frame_us)
	_setze("scheiben_budget_us", budget)
	status.text = "Nachholen in Scheiben ..."
	await get_tree().process_frame
	var wand: Array = []
	var max_scheibe := 0
	var gesamt_s := 0
	var ueber_s := 0
	var anzahl := 0
	var gleich := true
	var soll := Last.new()
	soll.aufbau(DICHTEN[0][0])
	soll.rechne_bis(START + DAUER)
	for lauf_nr in 4:
		var l := Last.new()
		l.aufbau(DICHTEN[0][0])
		var w0 := Time.get_ticks_usec()
		anzahl = 0
		while true:
			var s0 := Time.get_ticks_usec()
			var fertig: bool = l.rechne_scheibe(START + DAUER, budget)
			var dauer_s := Time.get_ticks_usec() - s0
			if lauf_nr > 0:
				max_scheibe = maxi(max_scheibe, dauer_s)
				gesamt_s += 1
				if dauer_s > budget + C_MAX_US:
					ueber_s += 1
			anzahl += 1
			if fertig:
				break
			await get_tree().process_frame
		if lauf_nr > 0:
			wand.append(Time.get_ticks_usec() - w0)
		gleich = gleich and l.kasse == soll.kasse and l.ereignisse == soll.ereignisse
		await get_tree().process_frame
	var med := _median(wand)
	_setze("scheiben_anzahl", anzahl)
	_setze("wand_us", med)
	_setze("tempo", DAUER * 1000000 / med)
	_setze("scheibe_max_us", max_scheibe)
	_setze("scheiben_ueber_grenze", "%d von %d" % [ueber_s, gesamt_s])
	_setze("scheibe_grenze_us", budget + C_MAX_US)
	_setze("scheiben_gleich", "JA" if gleich else "NEIN")
	status.text = "Prognose ..."
	await get_tree().process_frame
	var b := _basis(DICHTEN[0][0])
	var dauern: Array = []
	for i in 6:
		var p0 := Time.get_ticks_usec()
		var f: RefCounted = b.kopie()
		var ziel: int = f.zeit + HORIZONT
		while not f.rechne_scheibe(ziel, budget):
			await get_tree().process_frame
		if i > 0:
			dauern.append(Time.get_ticks_usec() - p0)
		await get_tree().process_frame
	_setze("prognose_median_us", _median(dauern))
	_setze("prognose_max_us", dauern.max())


func _kontrolle() -> void:
	status.text = "Kontrollverlaeufe ..."
	await get_tree().process_frame
	var b := _basis(DICHTEN[0][0])
	var t0: int = b.zeit
	for f: Array in [["voll", DAUER], ["begrenzt", FENSTER_BEGRENZT]]:
		var ende: int = t0 + f[1]
		var h: RefCounted = b.kopie()
		h.eingriffe(t0, -1)
		h.rechne_bis(ende)
		var haupt: int = h.kasse[1]
		var zeiten: Array = []
		var diffs: PackedStringArray = []
		for r in 4:
			var q0 := Time.get_ticks_usec()
			diffs.clear()
			for ohne in [0, 1, 2, -2]:
				var k: RefCounted = b.kopie()
				k.eingriffe(t0, ohne)
				k.rechne_bis(ende)
				diffs.append(str(haupt - k.kasse[1]))
			if r > 0:
				zeiten.append(Time.get_ticks_usec() - q0)
			await get_tree().process_frame
		_setze("kontrolle_%s_us" % f[0], _median(zeiten))
		_setze("kontrolle_%s_max_us" % f[0], zeiten.max())
		_setze("kontrolle_%s_diffs" % f[0], ",".join(diffs))


func _senden(text: String) -> void:
	status.text = "Sende Ergebnis ..."
	JavaScriptBridge.eval("window.spikeOk=null;fetch('/ergebnis',{method:'POST',body:%s}).then(r=>{window.spikeOk=r.ok}).catch(()=>{window.spikeOk=false});" % JSON.stringify(text), true)
	for i in 900:
		await get_tree().process_frame
		var ok: Variant = JavaScriptBridge.eval("window.spikeOk", true)
		if ok != null:
			status.text = "Ergebnis gesendet" if ok else "Senden fehlgeschlagen, bitte Screenshot schicken"
			status.add_theme_color_override("font_color", GOLD if ok else ROT)
			return
	status.text = "Keine Antwort, bitte Screenshot schicken"
	status.add_theme_color_override("font_color", ROT)


func _label(t: String, groesse: int, farbe := CREME) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	return l


func _baue_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = TIEF
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var rand := MarginContainer.new()
	rand.set_anchors_preset(Control.PRESET_FULL_RECT)
	rand.add_theme_constant_override("margin_left", 18)
	rand.add_theme_constant_override("margin_right", 18)
	rand.add_theme_constant_override("margin_top", 56)
	rand.add_theme_constant_override("margin_bottom", 36)
	add_child(rand)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	rand.add_child(v)
	v.add_child(_label("Spike 2: Budgets", 20))
	v.add_child(_label("Warmlauf, dann Median · Bezug 26 000 je Tag", 12, GRAU))
	var box := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = MITTEL
	st.set_corner_radius_all(8)
	st.set_content_margin_all(12)
	box.add_theme_stylebox_override("panel", st)
	var h := HBoxContainer.new()
	box.add_child(h)
	summe = _label("misst ...", 26, GOLD)
	summe.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(summe)
	var r := _label("bleiben je Ereignis\nfuer die Fachsysteme", 12, GRAU)
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(r)
	v.add_child(box)
	liste = VBoxContainer.new()
	liste.add_theme_constant_override("separation", 5)
	v.add_child(liste)
	var raum := Control.new()
	raum.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(raum)
	status = _label("", 15, GOLD)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(status)


func _gruppe(t: String) -> void:
	liste.add_child(_label(t, 13, GOLD))


func _zeile(t: String, wert: String, gut := -1) -> void:
	var h := HBoxContainer.new()
	var l := _label(t, 13)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(_label(wert, 13, GRAU if gut < 0 else (GOLD if gut == 1 else ROT)))
	liste.add_child(h)


func _ms(id: String) -> String:
	return "%.1f ms" % (int(werte[id]) / 1000.0) if werte.has(id) else "NICHT GEMESSEN"


func _ja(b: bool) -> String:
	return "JA" if b else "NEIN"


func _zeige() -> void:
	var k: String = DICHTEN[0][1]
	var med := int(werte["n_%s_median_us" % k])
	var spiel := int(werte["n_%s_spielraum_ns" % k])
	summe.text = "%d µs" % (spiel / 1000)
	if spiel <= 0:
		summe.add_theme_color_override("font_color", ROT)
	var ok := _gemessen(med)
	_setze("ac51_rechenzeit", _ja(med < BUDGET_48H_US) if ok else "NICHT GEMESSEN")
	_gruppe("Nachholen, 48 Stunden")
	_zeile("Reine Rechenzeit, Median", _ms("n_%s_median_us" % k))
	_zeile("Erster Lauf, kalt", _ms("n_%s_erster_us" % k))
	_zeile("Unter 2 Sekunden", werte["ac51_rechenzeit"], 1 if werte["ac51_rechenzeit"] == "JA" else 0)
	if ist_web:
		_setze("ac51_tempo", _ja(int(werte["tempo"]) > 1))
		_zeile("Nachholtempo", "%s fach" % werte["tempo"], 1 if werte["ac51_tempo"] == "JA" else 0)
		_zeile("Bildzeit gemessen", _ms("frame_us"))
		_zeile("Scheiben ändern nichts", werte["scheiben_gleich"], 1 if werte["scheiben_gleich"] == "JA" else 0)
	else:
		_setze("ac51_tempo", "NICHT GEMESSEN")
	_gruppe("Prognose")
	_zeile("Kopie Tabellen (%s KB)" % werte["zustand_kb"], _ms("kopie_dup_us"))
	_zeile("Kopie flach", _ms("kopie_flach_us"))
	if ist_web:
		var p := int(werte["prognose_median_us"])
		_setze("ac52_erstanzeige", _ja(p < ERSTANZEIGE_US) if _gemessen(p) else "NICHT GEMESSEN")
		_zeile("Erste Anzeige, Median", _ms("prognose_median_us"))
		_zeile("Unter 100 ms", werte["ac52_erstanzeige"], 1 if werte["ac52_erstanzeige"] == "JA" else 0)
		var s := int(werte["scheibe_max_us"])
		_setze("ac52_scheibe", (_ja(s <= int(werte["scheibe_grenze_us"]))) if _gemessen(s) else "NICHT GEMESSEN")
		_zeile("Längste Scheibe", werte["ac52_scheibe"] if werte["ac52_scheibe"] == "NICHT GEMESSEN" else _ms("scheibe_max_us"))
	else:
		_setze("ac52_erstanzeige", "NICHT GEMESSEN")
		_setze("ac52_scheibe", "NICHT GEMESSEN")
	_gruppe("Kontrollverlauf, 4 Verläufe")
	_zeile("Voll, 48 Stunden", _ms("kontrolle_voll_us"))
	_zeile("Begrenzt, 4 Stunden", _ms("kontrolle_begrenzt_us"))
	status.text = "Fertig"
