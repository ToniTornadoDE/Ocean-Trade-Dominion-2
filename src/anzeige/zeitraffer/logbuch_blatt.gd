## Logbuch-Blatt (Zeitraffer-Story 016; GDD `zeitraffer-rueckkehr-logbuch.md` Regeln 16, 17 und 19, Zustand Logbuch,
## Edge Case „neues Öffnen bei offenem Logbuch“; KI-Reederei AC-48; UX-Spec `design/ux/zeitraffer.md`, Layout Zones
## „Logbuch“, States & Variants, Interaction Map). Vollblatt der Ebene 1 mit Kopf „Logbuch“ / „letzte 7 Tage“ und dem
## Segment-Schalter „Neu | Alle“. „Alle“ gruppiert nach Tagen (Tagesköpfe), chronologisch, und öffnet beim neuesten
## Eintrag; Nachweis-Fenster stehen als Ergebniskarte an ihrem Fensterbeginn. Eintragsarten: Nachweis-Fenster,
## Abrechnung, Ereignis, KI; eigene Eingriffe erscheinen nur über ihren Nachweis.
##
## Das Blatt bekommt nur reine Daten (kein Port, kein Snapshot, nie `KommandoPort`); kein Eintrag ist ein Befehl.
## Abrechnungs-, Ereignis- und KI-Zeilen sind nicht antippbar (kein Knopf, kein Druckzustand). Eine Ergebniskarte mit
## Kerbe meldet den Tipp über [signal bahn_zeigen_verlangt]; die Bahn zeigt die Karte (Weg der Karte, keine Referenz
## auf den Nachweis). Die Meldung „Ende der Rückkehr“ (Story 015) und Hinweisband/Graustufen (Story 017) gehören nicht
## hierher; das Blatt reicht nur den Merker `aus_rueckkehr` in [signal geschlossen] weiter.
##
## Knotennamen für Tests: `Kopf`, `Unterzeile`, `Filter` mit `Neu` und `Alle`, `Liste` (ScrollContainer) mit `Inhalt`,
## darin `Hinweis`, `Tag0` … `TagN`, `Zeile0` … `ZeileN` (je mit `Glyphe`, `Zeit`, `Text`), `Fenster0` … `FensterN`
## und `Ruhe`. Jedes Kind von `Inhalt` trägt die Meta `art` (&"hinweis", &"tag", &"abrechnung", &"ereignis", &"ki",
## &"fenster", &"ruhe").
class_name LogbuchBlatt
extends Control

## Eine Ergebniskarte mit Kerbe wurde angetippt: die Karte soll die Bahn zeigen (Regel 19, Nachweis, Game Feel).
## [param bezug] ist der Wert `bezug` des Fensters aus [method inhalt_setzen].
signal bahn_zeigen_verlangt(bezug: Variant)
## Das Blatt wechselte auf halbe Höhe ([param an]) oder zurück auf volle Höhe (Nachweis, Game Feel „Liste → Karte“).
signal halb_gewechselt(an: bool)
## Der Filter wechselte auf [param filter] ([enum Filter]).
signal filter_gewechselt(filter: int)
## Das Blatt schloss; [param aus_rueckkehr] ist der Merker aus [method oeffnen] (Story 015 entscheidet über die Meldung).
signal geschlossen(aus_rueckkehr: bool)

## Filter des Logbuchs (Segment-Schalter „Neu | Alle“).
enum Filter {
	## Nur Einträge nach `neu_ab_s`.
	NEU,
	## Alle gehaltenen Einträge, nach Tagen gruppiert.
	ALLE,
}

## Textschlüssel des Titels.
const TEXT_TITEL: StringName = &"zr.lb_titel"
## Textschlüssel der Unterzeile.
const TEXT_UNTERZEILE: StringName = &"zr.lb_unterzeile"
## Textschlüssel des Segments „Neu“.
const TEXT_NEU: StringName = &"zr.lb_neu"
## Textschlüssel des Segments „Alle“.
const TEXT_ALLE: StringName = &"zr.lb_alle"
## Textschlüssel des Tageskopfs „HEUTE“.
const TEXT_HEUTE: StringName = &"zr.lb_heute"
## Textschlüssel des Tageskopfs „GESTERN“.
const TEXT_GESTERN: StringName = &"zr.lb_gestern"
## Textschlüssel eines älteren Tageskopfs („{tag}“).
const TEXT_TAG: StringName = &"zr.lb_tag"
## Textschlüssel der Abrechnungszeile („{betrag}“).
const TEXT_ABRECHNUNG: StringName = &"zr.lb_abrechnung"
## Textschlüssel der Ereigniszeilen je Phase (Angekündigt, Begonnen, Beendet; „{ereignis}“).
const TEXT_PHASEN: Array[StringName] = [&"zr.lb_angekuendigt", &"zr.lb_begonnen", &"zr.lb_beendet"]
## Textschlüssel der KI-Zeile `linie_kaufen` („{reederei}“, „{hub}“, „{ziel}“).
const TEXT_KI_LINIE: StringName = &"zr.lb_ki_linie"
## Textschlüssel der KI-Zeile `region_erschliessen` („{reederei}“, „{region}“).
const TEXT_KI_REGION: StringName = &"zr.lb_ki_region"
## Textschlüssel der Ruhezeile unter „Neu“ ohne Einträge („{zeit}“).
const TEXT_RUHIG: StringName = &"zr.lb_ruhig"
## Textschlüssel einer Zeile unbekannter Art („{art}“, „{a}“).
const TEXT_UNBEKANNT: StringName = &"zr.lb_unbekannt"
## Namensart für [param namen] in [method zeilen_text]: Reederei (Besitzer).
const NAME_REEDEREI: StringName = &"reederei"
## Namensart: Hafen (Hub oder Ziel).
const NAME_HAFEN: StringName = &"hafen"
## Namensart: Region.
const NAME_REGION: StringName = &"region"
## Namensart: Ereignis (ganzer Bezug B der Ereigniszeile; liefert den fertigen Ereignistext).
const NAME_EREIGNIS: StringName = &"ereignis"

const _MASKE_24: int = 0xFFFFFF

var _werte: ZeitrafferBildWerte
var _karte_werte: ErgebniskarteWerte
# Werte der Ergebniskarte in der geltenden Textgröße.
var _karte_skaliert: ErgebniskarteWerte
# Schriftfaktor in Promille (EO Regel 25).
var _schrift_pm: int = EoSchrift.NORMAL_PM
var _bild: Vector2i = Vector2i.ZERO
var _verlauf: Array[LogbuchListe.Eintrag] = []
var _fenster: Array = []
var _neu_ab_s: int = 0
var _jetzt_s: int = 0
var _namen: Callable = Callable()
var _filter: Filter = Filter.ALLE
var _aus_rueckkehr: bool = false
# true, wenn das letzte Schließen über [method oeffnen_kam] kam (Story 015: keine Meldung „Ende der Rückkehr“).
var _durch_oeffnen: bool = false
var _ende_ausstehend: bool = false
var _kopf: Label
var _unterzeile: Label
var _schalter: HBoxContainer
var _knopf_neu: Button
var _knopf_alle: Button
var _liste: ScrollContainer
var _inhalt: VBoxContainer
var _zug: BlattZug
# Fängt über dem halb hohen Blatt jeden Zeiger ab: Ein Tipp dort stellt die volle Höhe her und erreicht die Karte nicht.
var _rueckfang: Control
var _halb: bool = false
# Höhe des halben Blatts in Prozent der Bildhöhe; 0: keine halbe Höhe.
var _halb_pct: int = 0
# Die zuletzt angetippte Ergebniskarte; sie bleibt beim Wechsel auf halbe Höhe sichtbar.
var _angetippt: Control = null


## Glyphe einer Zeile in der 26-dp-Spalte (UX-Spec Component Inventory „Logbuch-Zeile“): Hinweis drei Lochungspunkte,
## Abrechnung Bogen, Ereignis Winkel, KI halbe Scheibe.
class GlyphenFeld:
	extends Control
	## Art der Zeile (Meta-Wert, siehe Klassenbeschreibung).
	var art: StringName = &""
	## Strichfarbe.
	var farbe: Color = Color.WHITE
	## Kantenlänge der Glyphe in dp.
	var d: float = 14.0

	## Form der Glyphe je Art (ZR AC-36, Story 017): `typ` (`punkte`, `bogen`, `winkel`, `scheibe`) und die Stützpunkte
	## relativ zur Mitte bei Kantenlänge [param kante]. Die Arten unterscheiden sich in der Form, nicht nur in der Farbe.
	static func form(art: StringName, kante: float) -> Dictionary:
		var h: float = kante / 2.0
		var punkte: PackedVector2Array = []
		match art:
			&"hinweis":
				for i: int in 3:
					punkte.append(Vector2((i - 1) * h * 0.8, 0.0))
				return {"typ": &"punkte", "punkte": punkte}
			&"abrechnung":
				for i: int in 16:
					var w: float = PI + PI * i / 15.0
					punkte.append(Vector2(0.0, h * 0.4) + Vector2(cos(w), sin(w)) * h)
				return {"typ": &"bogen", "punkte": punkte}
			&"ereignis":
				punkte = PackedVector2Array([Vector2(-h, h * 0.6), Vector2(-h * 0.6, -h * 0.5), Vector2(h, -h * 0.5)])
				return {"typ": &"winkel", "punkte": punkte}
			&"ki":
				for i: int in 13:
					var w: float = PI * i / 12.0
					punkte.append(Vector2(cos(w) * h, sin(w) * h * 0.5 - h * 0.15))
				return {"typ": &"scheibe", "punkte": punkte}
		return {"typ": &"", "punkte": punkte}

	func _draw() -> void:
		var f: Dictionary = form(art, d)
		var punkte: PackedVector2Array = f["punkte"]
		for i: int in punkte.size():
			punkte[i] += size / 2.0
		match f["typ"]:
			&"punkte":
				for p: Vector2 in punkte:
					draw_circle(p, 1.5, farbe)
			&"bogen":
				draw_polyline(punkte, farbe, 1.5, true)
			&"winkel":
				draw_polyline(punkte, farbe, 2.0, true)
			&"scheibe":
				draw_colored_polygon(punkte, farbe)


## Satz einer Abrechnung aus der Rohzahl [param saldo] (Wirtschaft-Rohzahl), z. B. „+ 94 400“ oder „− 12 300“: ganzes
## Geld über den Geldformatierer der EO ([method StufenChips.betrag_text], `rund_div(saldo, skala)`, Halbe von null weg),
## [param trenner] je drei Stellen, echtes Minuszeichen; null trägt das Plus.
static func betrag_text(saldo: int, skala: int, trenner: String = " ") -> String:
	var wert: int = StufenChips.anzeige(saldo, skala)
	var ziffern: String = StufenChips.betrag_text(absi(saldo), skala, trenner)
	return ("− " if wert < 0 else "+ ") + ziffern


## Text einer [LogbuchQuelle.Zeile] je Art und Phase (Implementation Notes, Satzbausteine). [param namen] löst Bezüge
## zu Namen auf: `namen.call(art: StringName, wert: int) -> String` mit [constant NAME_REEDEREI], [constant NAME_HAFEN],
## [constant NAME_REGION] oder [constant NAME_EREIGNIS]; ohne gültiges Callable oder bei leerem Ergebnis steht „#{wert}“.
static func zeilen_text(werte: ZeitrafferBildWerte, z: LogbuchQuelle.Zeile, namen: Callable = Callable()) -> String:
	match z.art:
		LogbuchUebernahme.ART_ABRECHNUNG:
			return werte.text(TEXT_ABRECHNUNG).replace("{betrag}", betrag_text(z.b, werte.lb_geld_skala))
		LogbuchUebernahme.ART_EREIGNIS:
			if z.a >= 0 and z.a < TEXT_PHASEN.size():
				return werte.text(TEXT_PHASEN[z.a]).replace("{ereignis}", _name(namen, NAME_EREIGNIS, z.b))
		LogbuchUebernahme.ART_KI:
			var ki_art: int = z.b >> 48
			var reederei: String = _name(namen, NAME_REEDEREI, z.a)
			if ki_art == LogbuchUebernahme.KI_LINIE_KAUFEN:
				return werte.text(TEXT_KI_LINIE).replace("{reederei}", reederei) \
						.replace("{hub}", _name(namen, NAME_HAFEN, (z.b >> 24) & _MASKE_24)) \
						.replace("{ziel}", _name(namen, NAME_HAFEN, z.b & _MASKE_24))
			if ki_art == LogbuchUebernahme.KI_REGION_ERSCHLIESSEN:
				return werte.text(TEXT_KI_REGION).replace("{reederei}", reederei) \
						.replace("{region}", _name(namen, NAME_REGION, z.b & _MASKE_24))
	return werte.text(TEXT_UNBEKANNT).replace("{art}", str(z.art)).replace("{a}", str(z.a))


## Meta-Art einer Zeile: &"abrechnung", &"ereignis", &"ki" oder &"unbekannt".
static func zeilen_art(z: LogbuchQuelle.Zeile) -> StringName:
	match z.art:
		LogbuchUebernahme.ART_ABRECHNUNG:
			return &"abrechnung"
		LogbuchUebernahme.ART_EREIGNIS:
			return &"ereignis"
		LogbuchUebernahme.ART_KI:
			return &"ki"
	return &"unbekannt"


## Kopf eines Tages [param t_s] relativ zu [param jetzt_s]: „HEUTE“, „GESTERN“, sonst der Wochentag in Großbuchstaben.
static func tag_text(werte: ZeitrafferBildWerte, t_s: int, jetzt_s: int) -> String:
	var tag: int = werte.tag_nr(t_s)
	var heute: int = werte.tag_nr(jetzt_s)
	if tag == heute:
		return werte.text(TEXT_HEUTE)
	if tag == heute - 1:
		return werte.text(TEXT_GESTERN)
	return werte.text(TEXT_TAG).replace("{tag}", werte.wochentag(tag).to_upper())


## Ordnet die Einträge für [param filter] (Regel 16): Ergebnis je Eintrag ein Dictionary `{t: int, art: StringName,
## wert: Variant}`. Unter „Alle“ steht ein Hinweis aus [param verlauf] zuerst; danach Zeilen und Fenster nach Zeit
## (Fenster nach `beginn_s`), bei gleicher Zeit das Fenster zuerst, sonst in der Eingangsreihenfolge. Unter „Neu“ nur
## Zeilen mit `zeit > neu_ab_s` und Fenster mit `neu` (ohne dieses Feld solche mit `beginn_s > neu_ab_s`), ohne Hinweis.
static func ordnen(verlauf: Array[LogbuchListe.Eintrag], fenster: Array, filter: Filter, neu_ab_s: int) -> Array:
	var kopf: Array = []
	var rest: Array = []
	for e: LogbuchListe.Eintrag in verlauf:
		if e.ist_hinweis():
			if filter == Filter.ALLE and kopf.is_empty():
				kopf.append({"t": -1, "art": &"hinweis", "wert": e, "rang": 0, "i": 0})
		elif filter == Filter.ALLE or e.zeile.zeit > neu_ab_s:
			rest.append({"t": e.zeile.zeit, "art": zeilen_art(e.zeile), "wert": e, "rang": 1, "i": rest.size()})
	for f: Variant in fenster:
		if not (f is Dictionary):
			continue
		var beginn: int = int((f as Dictionary).get("beginn_s", 0))
		if filter == Filter.ALLE or bool((f as Dictionary).get("neu", beginn > neu_ab_s)):
			rest.append({"t": beginn, "art": &"fenster", "wert": f, "rang": 0, "i": rest.size()})
	rest.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		if x["t"] != y["t"]:
			return x["t"] < y["t"]
		if x["rang"] != y["rang"]:
			return x["rang"] < y["rang"]
		return x["i"] < y["i"])
	return kopf + rest


## Richtet das Blatt ein: Darstellungswerte, Werte der Ergebniskarte und das Bildmaß [param bild] in dp.
## [param halb_pct] ist die Höhe des halben Blatts in Prozent der Bildhöhe (`blatt_hoehe_max`, wie das Halbblatt);
## 0: [method halb_setzen] bleibt ohne Wirkung.
func einrichten(werte: ZeitrafferBildWerte, karte_werte: ErgebniskarteWerte, bild: Vector2i, halb_pct: int = 0) -> void:
	_halb_pct = halb_pct
	_werte = werte
	_karte_werte = karte_werte
	_karte_skaliert = EoSchrift.skaliert(karte_werte, EoSchrift.FELDER_KARTE, _schrift_pm)
	var breite_neu: bool = bild.x != _bild.x
	_bild = bild
	if _kopf == null:
		_bauen()
	elif breite_neu:
		_liste_bauen()
	_anordnen()


## Setzt die Textgröße [param faktor_pm] in Promille (EO Regel 25, AC-48); nach [method einrichten]. Kopf und Schalter
## wachsen, die Liste beginnt entsprechend tiefer; die Oberkante des Blatts bleibt. Vergrößert entfällt auf halber Höhe die
## Unterzeile, damit die Liste Platz behält.
func schrift_setzen(faktor_pm: int) -> void:
	if faktor_pm == _schrift_pm:
		return
	_schrift_pm = faktor_pm
	_karte_skaliert = EoSchrift.skaliert(_karte_werte, EoSchrift.FELDER_KARTE, faktor_pm)
	_kopf.add_theme_font_size_override(&"font_size", _dp(_werte.hb_groesse_titel))
	_unterzeile.add_theme_font_size_override(&"font_size", _dp(_werte.hb_groesse_text))
	for k: Button in [_knopf_neu, _knopf_alle]:
		k.add_theme_font_size_override(&"font_size", _dp(_werte.lb_groesse_segment))
	_schalter_faerben()
	_liste_bauen()
	_anordnen()


## Setzt den Inhalt und baut die Liste für den aktuellen Filter neu. [param verlauf] hält die Logbuch-Einträge
## chronologisch (Hinweis zuerst, wie [member LogbuchListe.verlauf] mit `neu_ab_s = −1`); [param fenster] je
## Nachweis-Fenster ein Dictionary `{daten: Ergebniskarte.Daten, beginn_s: int, bezug: Variant, neu: bool}` je Karte (die erste Karte
## eines Fensters kann `kopf: String` tragen, dann steht der Fensterkopf als eigene Zeile davor); [param neu_ab_s] die
## Grenze für „Neu“; [param jetzt_s] die Weltzeit für HEUTE/GESTERN; [param namen] siehe [method zeilen_text].
func inhalt_setzen(verlauf: Array[LogbuchListe.Eintrag], fenster: Array, neu_ab_s: int, jetzt_s: int,
		namen: Callable = Callable()) -> void:
	_verlauf = verlauf
	_fenster = fenster
	_neu_ab_s = neu_ab_s
	_jetzt_s = jetzt_s
	_namen = namen
	_liste_bauen()


## Öffnet das Blatt mit [param filter]; [param aus_rueckkehr] ist der Merker für Story 015 („Neu“ aus dem Halbblatt).
func oeffnen(filter: Filter = Filter.ALLE, aus_rueckkehr: bool = false) -> void:
	_aus_rueckkehr = aus_rueckkehr
	_durch_oeffnen = false
	halb_setzen(false)
	visible = true
	_filter = filter
	_schalter_faerben()
	_liste_bauen()


## Wechselt den Filter ohne Animation und baut die Liste neu (Antwort im selben Bild).
func filter_setzen(filter: Filter) -> void:
	if filter == _filter:
		return
	_filter = filter
	_schalter_faerben()
	_liste_bauen()
	filter_gewechselt.emit(filter)


## Der aktuelle Filter.
func filter() -> Filter:
	return _filter


## „Öffnen“ kam (AC-31, Edge Case „neues Öffnen bei offenem Logbuch“): Ein offenes Blatt schließt ohne Übergang und
## sendet [signal geschlossen]; true, wenn es offen war. Den Lauf startet der Aufrufer. Während des Signals und danach
## liefert [method zuletzt_durch_oeffnen] true (Story 015: ein Schließen durch „Öffnen“ meldet nichts).
func oeffnen_kam() -> bool:
	_durch_oeffnen = true
	return schliessen()


## true, wenn das letzte Schließen über [method oeffnen_kam] kam; [method oeffnen] setzt es zurück (Story 015).
func zuletzt_durch_oeffnen() -> bool:
	return _durch_oeffnen


## Schließt das Blatt sofort (Escape, Griff oder Kopf nach unten); true, wenn es offen war.
func schliessen() -> bool:
	if not visible:
		return false
	visible = false
	halb_setzen(false)
	geschlossen.emit(_aus_rueckkehr)
	return true


## Stellt das Blatt auf halbe Höhe ([param an]) oder auf volle Höhe, damit die Karte darüber die Bahn zeigen kann
## (Nachweis, Game Feel „Liste → Karte“). Die angetippte Ergebniskarte bleibt sichtbar. Halb hoch führt ein Tipp über dem
## Blatt oder Ziehen nach oben zur vollen Höhe zurück; nach unten schließt das Blatt wie sonst.
func halb_setzen(an: bool) -> void:
	if an == _halb or (an and _halb_pct <= 0):
		return
	_halb = an
	_zug.hoch_setzen(an)
	_anordnen()
	if an:
		_ende_ausstehend = false
		_angetippt_zeigen.call_deferred()
	halb_gewechselt.emit(an)


## true, solange das Blatt halb hoch steht.
func ist_halb() -> bool:
	return _halb


## Oberkante des Blatts in dp ohne laufenden Zug.
func oberkante() -> int:
	return _bild.y - floori(_bild.y * _halb_pct / 100.0) if _halb else _werte.lb_oberkante


## Ersetzt die Uhr (`func() -> int`, ms) für das Tempo beim Wischen; nach [method einrichten]. Für Tests.
func uhr_setzen(uhr: Callable) -> void:
	_zug.uhr_setzen(uhr)


## Setzt den wirksamen Wert „Bewegung reduzieren“; nach [method einrichten]. Dann federt das Blatt ohne Fahrt zurück.
func bewegung_reduziert_setzen(an: bool) -> void:
	_zug.reduziert = an


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		schliessen()


static func _name(namen: Callable, art: StringName, wert: int) -> String:
	var n: String = String(namen.call(art, wert)) if namen.is_valid() else ""
	return n if not n.is_empty() else "#%d" % wert


func _bauen() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_kopf = _label(_werte.text(TEXT_TITEL), _werte.knochenweiss, _dp(_werte.hb_groesse_titel))
	_kopf.name = &"Kopf"
	add_child(_kopf)
	_unterzeile = _label(_werte.text(TEXT_UNTERZEILE), _werte.hb_knochen_zwei, _dp(_werte.hb_groesse_text))
	_unterzeile.name = &"Unterzeile"
	add_child(_unterzeile)
	_schalter = HBoxContainer.new()
	_schalter.name = &"Filter"
	_schalter.add_theme_constant_override(&"separation", 0)
	add_child(_schalter)
	_knopf_neu = _segment(&"Neu", TEXT_NEU, Filter.NEU)
	_knopf_alle = _segment(&"Alle", TEXT_ALLE, Filter.ALLE)
	_liste = ScrollContainer.new()
	_liste.name = &"Liste"
	_liste.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_liste.gui_input.connect(_liste_eingabe)
	_liste.get_v_scroll_bar().changed.connect(_ans_ende)
	add_child(_liste)
	_inhalt = VBoxContainer.new()
	_inhalt.name = &"Inhalt"
	_inhalt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inhalt.add_theme_constant_override(&"separation", _werte.lb_abstand)
	_liste.add_child(_inhalt)
	_zug = BlattZug.new(self, _werte, func() -> float: return _liste.position.y, false)
	_zug.versatz_geaendert.connect(func(_dy: float) -> void: _lage_setzen())
	_zug.ausgeloest.connect(func(nach_unten: bool) -> void:
		if nach_unten:
			schliessen()
		else:
			halb_setzen(false))
	add_child(_zug)
	_schalter_faerben()


func _segment(knoten: StringName, schluessel: StringName, f: Filter) -> Button:
	var k: Button = Button.new()
	k.name = knoten
	k.text = _werte.text(schluessel)
	k.add_theme_font_size_override(&"font_size", _dp(_werte.lb_groesse_segment))
	k.pressed.connect(filter_setzen.bind(f))
	_schalter.add_child(k)
	return k


func _schalter_faerben() -> void:
	if _knopf_neu == null:
		return
	var r: int = roundi(_segment_h() / 2.0)
	for k: Button in [_knopf_neu, _knopf_alle]:
		var an: bool = (k == _knopf_neu) == (_filter == Filter.NEU)
		var stil: StyleBoxFlat = StyleBoxFlat.new()
		stil.bg_color = _werte.knochenweiss if an else Color(_werte.knochenweiss, 0.0)
		stil.border_color = _werte.knochenweiss
		stil.set_border_width_all(1)
		if k == _knopf_neu:
			stil.corner_radius_top_left = r
			stil.corner_radius_bottom_left = r
		else:
			stil.corner_radius_top_right = r
			stil.corner_radius_bottom_right = r
		for zustand: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled", &"hover_pressed"]:
			k.add_theme_stylebox_override(zustand, stil)
		var schrift: Color = _werte.petrol if an else _werte.knochenweiss
		for farbe: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color",
				&"font_hover_pressed_color"]:
			k.add_theme_color_override(farbe, schrift)


func _fest_oben() -> int:
	return _werte.hb_rand + _titel_h() + (_unterzeile_h() if _unterzeile.visible else 0)


func _titel_h() -> int:
	return _zeile_h(_werte.hb_titel_h, _werte.hb_groesse_titel)


func _unterzeile_h() -> int:
	return _zeile_h(_werte.hb_unterzeile_h, _werte.hb_groesse_text)


func _segment_h() -> int:
	return _zeile_h(_werte.lb_segment_h, _werte.lb_groesse_segment)


# Oberkante der Liste im Blatt: der Grundwert, bei größerer Schrift um das Wachstum von Kopf und Schalter tiefer.
func _liste_y() -> int:
	var grund: int = _werte.lb_liste_y - _werte.lb_oberkante
	var luft: int = grund - _werte.hb_rand - _werte.hb_titel_h - _werte.hb_unterzeile_h - _werte.lb_segment_h
	return maxi(grund, _fest_oben() + _segment_h() + luft)


func _anordnen() -> void:
	var b: float = float(_bild.x)
	var r: float = float(_werte.hb_rand)
	_unterzeile.visible = not _halb or _schrift_pm == EoSchrift.NORMAL_PM
	var liste_y: int = _liste_y()
	var segment_h: int = _segment_h()
	_kopf.position = Vector2(r, r)
	_kopf.size = Vector2(b - 2.0 * r, _titel_h())
	_unterzeile.position = Vector2(r, r + _titel_h())
	_unterzeile.size = Vector2(b - 2.0 * r, _unterzeile_h())
	_schalter.position = Vector2(r, roundi((_fest_oben() + liste_y - segment_h) / 2.0))
	_schalter.size = Vector2(_werte.lb_segment_b, segment_h)
	for k: Button in [_knopf_neu, _knopf_alle]:
		k.custom_minimum_size = Vector2(_werte.lb_segment_b / 2.0, segment_h)
	_liste.position = Vector2(r, liste_y)
	_liste.size = Vector2(b - 2.0 * r, maxi(0, _bild.y - _werte.safe_u - oberkante() - liste_y))
	_rueckfang_setzen()
	_lage_setzen()


# Der Fänger über dem Blatt besteht nur, solange es halb hoch steht.
func _rueckfang_setzen() -> void:
	if not _halb:
		if _rueckfang != null:
			remove_child(_rueckfang)
			_rueckfang.queue_free()
			_rueckfang = null
		return
	if _rueckfang == null:
		_rueckfang = Control.new()
		_rueckfang.name = &"Rueckfang"
		_rueckfang.mouse_filter = Control.MOUSE_FILTER_STOP
		_rueckfang.gui_input.connect(func(event: InputEvent) -> void:
			if _zug.ist_tipp(event):
				halb_setzen.call_deferred(false))
		add_child(_rueckfang)
	_rueckfang.position = Vector2(0.0, -oberkante())
	_rueckfang.size = Vector2(_bild.x, oberkante())


# Lage und Größe samt laufendem Zug; nach oben gezogen wächst das Blatt, damit unten keine Lücke entsteht.
func _lage_setzen() -> void:
	var dy: float = _zug.versatz()
	position = Vector2(0.0, oberkante() + dy)
	size = Vector2(_bild.x, _bild.y - oberkante() - minf(dy, 0.0))
	queue_redraw()


func _angetippt_zeigen() -> void:
	if _halb and is_instance_valid(_angetippt) and _liste.is_ancestor_of(_angetippt):
		_liste.ensure_control_visible(_angetippt)


func _liste_bauen() -> void:
	if _inhalt == null:
		return
	for kind: Node in _inhalt.get_children():
		_inhalt.remove_child(kind)
		kind.queue_free()
	var eintraege: Array = ordnen(_verlauf, _fenster, _filter, _neu_ab_s)
	var tag_vorher: int = -2147483648
	var n_tag: int = 0
	var n_zeile: int = 0
	var n_fenster: int = 0
	var n_fensterkopf: int = 0
	for e: Dictionary in eintraege:
		if e["art"] == &"hinweis":
			_inhalt.add_child(_zeile(&"Hinweis", &"hinweis", "", _werte.text(LogbuchListe.HINWEIS_NICHT_GEHALTEN),
					_werte.hb_knochen_zwei))
			continue
		var tag: int = _werte.tag_nr(int(e["t"]))
		if tag != tag_vorher:
			tag_vorher = tag
			var kopf: Label = _label(tag_text(_werte, int(e["t"]), _jetzt_s), _werte.hb_knochen_zwei,
					_dp(_werte.lb_groesse_tagkopf))
			kopf.name = StringName("Tag%d" % n_tag)
			kopf.set_meta(&"art", &"tag")
			kopf.custom_minimum_size.y = _werte.lb_tagkopf_h
			kopf.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			_inhalt.add_child(kopf)
			n_tag += 1
		if e["art"] == &"fenster":
			var kopf_text: String = String((e["wert"] as Dictionary).get("kopf", ""))
			if kopf_text != "":
				var fk: Label = _label(kopf_text, _werte.hb_knochen_zwei, _dp(_werte.lb_groesse_text))
				fk.name = StringName("FensterKopf%d" % n_fensterkopf)
				fk.set_meta(&"art", &"fensterkopf")
				_umbrechen(fk)
				fk.custom_minimum_size.y = _werte.lb_zeile_h
				_inhalt.add_child(fk)
				n_fensterkopf += 1
			_inhalt.add_child(_fenster_karte(n_fenster, e["wert"]))
			n_fenster += 1
		else:
			var z: LogbuchQuelle.Zeile = (e["wert"] as LogbuchListe.Eintrag).zeile
			_inhalt.add_child(_zeile(StringName("Zeile%d" % n_zeile), e["art"], _werte.uhr_text(z.zeit),
					zeilen_text(_werte, z, _namen), _werte.knochenweiss))
			n_zeile += 1
	if eintraege.is_empty() and _filter == Filter.NEU:
		var ruhe: Label = _label(_werte.text(TEXT_RUHIG).replace("{zeit}", _werte.zeit_text(_neu_ab_s)),
				_werte.hb_knochen_zwei, _dp(_werte.lb_groesse_text))
		ruhe.name = &"Ruhe"
		ruhe.set_meta(&"art", &"ruhe")
		_umbrechen(ruhe)
		ruhe.custom_minimum_size.y = _werte.lb_zeile_h
		_inhalt.add_child(ruhe)
	# „Alle“ öffnet am Ende beim neuesten Eintrag (Regel 16); gesetzt wird, sobald die Liste gemessen ist.
	_ende_ausstehend = true
	_liste.scroll_vertical = 0
	_ans_ende.call_deferred()


func _ans_ende() -> void:
	if not _ende_ausstehend or _liste == null:
		return
	_liste.scroll_vertical = ceili(_liste.get_v_scroll_bar().max_value)


func _liste_eingabe(event: InputEvent) -> void:
	# Sobald der Spieler selbst scrollt, hält das Blatt die Lage nicht mehr am Ende.
	if event is InputEventMouseButton or event is InputEventScreenDrag or event is InputEventPanGesture:
		_ende_ausstehend = false


func _fenster_karte(i: int, f: Dictionary) -> Control:
	var daten: Variant = f.get("daten")
	var karte: Control
	if daten is Ergebniskarte.Daten:
		karte = Ergebniskarte.new(_karte_skaliert, daten)
		if (daten as Ergebniskarte.Daten).kerbe:
			karte.gui_input.connect(_karte_eingabe.bind(karte, f.get("bezug")))
	else:
		karte = _label(_werte.text(ZeitrafferBildWerte.TEXT_WIRD_GERECHNET), _werte.hb_knochen_zwei,
				_dp(_werte.lb_groesse_text))
		_umbrechen(karte as Label)
		karte.custom_minimum_size.y = _werte.lb_zeile_h
	karte.name = StringName("Fenster%d" % i)
	karte.set_meta(&"art", &"fenster")
	return karte


func _karte_eingabe(event: InputEvent, karte: Control, bezug: Variant) -> void:
	if _zug.ist_tipp(event):
		_angetippt = karte
		bahn_zeigen_verlangt.emit(bezug)


func _zeile(knoten: StringName, art: StringName, zeit: String, inhalt: String, farbe: Color) -> Control:
	var zeile: PanelContainer = PanelContainer.new()
	zeile.name = knoten
	zeile.set_meta(&"art", art)
	zeile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zeile.custom_minimum_size.y = _werte.lb_zeile_h
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	stil.border_color = Color(_werte.hb_knochen_zwei, _werte.lb_trenn_pct / 100.0)
	stil.border_width_bottom = 1
	zeile.add_theme_stylebox_override(&"panel", stil)
	var reihe: HBoxContainer = HBoxContainer.new()
	reihe.name = &"Reihe"
	reihe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reihe.add_theme_constant_override(&"separation", 0)
	zeile.add_child(reihe)
	var glyphe: GlyphenFeld = GlyphenFeld.new()
	glyphe.name = &"Glyphe"
	glyphe.art = art
	glyphe.farbe = _werte.hb_knochen_zwei if art == &"hinweis" else _werte.knochenweiss
	glyphe.d = _werte.lb_glyphe_d
	glyphe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glyphe.custom_minimum_size = Vector2(_werte.lb_glyphe_b, _werte.lb_zeile_h)
	reihe.add_child(glyphe)
	var zeit_b: int = _dp(_werte.lb_zeit_b)
	var gestapelt: bool = EoSchrift.zeit_ueber_text(_bild.x - 2.0 * _werte.hb_rand - _werte.lb_glyphe_b - zeit_b,
			_dp(_werte.lb_groesse_text))
	var spalten: BoxContainer = BoxContainer.new()
	spalten.name = &"Spalten"
	spalten.vertical = gestapelt
	spalten.alignment = BoxContainer.ALIGNMENT_CENTER if gestapelt else BoxContainer.ALIGNMENT_BEGIN
	spalten.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spalten.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spalten.add_theme_constant_override(&"separation", 0)
	reihe.add_child(spalten)
	var zeit_l: Label = _label(zeit, _werte.hb_knochen_zwei, _dp(_werte.lb_groesse_zeit))
	zeit_l.name = &"Zeit"
	zeit_l.custom_minimum_size.x = zeit_b
	zeit_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if gestapelt else HORIZONTAL_ALIGNMENT_CENTER
	zeit_l.visible = not gestapelt or not zeit.is_empty()
	spalten.add_child(zeit_l)
	var text_l: Label = _label(inhalt, farbe, _dp(_werte.lb_groesse_text))
	text_l.name = &"Text"
	text_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Zeilentexte brechen um und werden nicht gekürzt (UX-Spec `zeitraffer.md`, Schriftskalierung).
	_umbrechen(text_l)
	spalten.add_child(text_l)
	return zeile


func _draw() -> void:
	if _werte == null:
		return
	var grund: StyleBoxFlat = StyleBoxFlat.new()
	grund.bg_color = _werte.hb_petrol_hoch
	grund.corner_radius_top_left = _werte.hb_radius
	grund.corner_radius_top_right = _werte.hb_radius
	draw_style_box(grund, Rect2(Vector2.ZERO, size))
	var griff: StyleBoxFlat = StyleBoxFlat.new()
	griff.bg_color = _werte.hb_knochen_zwei
	griff.set_corner_radius_all(roundi(_werte.hb_griff_h / 2.0))
	draw_style_box(griff, Rect2((size.x - _werte.hb_griff_b) / 2.0, _werte.hb_griff_y, _werte.hb_griff_b,
			_werte.hb_griff_h))


func _label(inhalt: String, farbe: Color, groesse: int) -> Label:
	var l: Label = Label.new()
	l.text = inhalt
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override(&"font_color", farbe)
	l.add_theme_font_size_override(&"font_size", groesse)
	return l


func _dp(groesse: int) -> int:
	return EoSchrift.dp(groesse, _schrift_pm)


# Höhe einer einzeiligen Fläche mit der Grundhöhe [param basis] und der Schriftgröße [param groesse].
func _zeile_h(basis: int, groesse: int) -> int:
	return EoSchrift.zeilenhoehe(basis, groesse, _schrift_pm, get_theme_default_font())


func _umbrechen(l: Label) -> Label:
	l.custom_minimum_size.x = 1
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
