## Zeichenliste des Logstreifens aus reinen Daten (Zeitraffer-Story 011; GDD `zeitraffer-rueckkehr-logbuch.md`,
## Regeln 3, 5, 6 und 7, Formulas F3, F4, F8, Edge Case „Bildmaß ändert sich“; UX-Spec `design/ux/zeitraffer.md`,
## Layout Zones und States & Variants).
##
## Ohne Knoten und ohne Schrift: [method rechnen] gibt eine Liste von Zeichen-Befehlen zurück, die [Logstreifen] in
## `_draw()` nur abarbeitet. Lagen kommen aus [StreifenGeometrie] und werden je Aufruf mit der aktuellen Bildhöhe neu
## gerechnet (Drehung ohne Übergang). Jedes Zeichen erscheint erst, wenn `t_lauf` seine Zeit erreicht hat.
## Befehle sind Dictionaries mit `art` ([constant ART_RECHTECK], [constant ART_KREIS], [constant ART_TEXT],
## [constant ART_PILLE]), `rolle` (z. B. `&"punkt"`), `farbe` und `kanal` (Blende, siehe [constant KANAL_PILLE]).
class_name LogstreifenZeichen
extends RefCounted

## Bildzustand des Streifens.
enum Bild { AUS, LAUF, WARTEN, AUFHOLEN }

## Befehl Rechteck: `rect` (Rect2).
const ART_RECHTECK: StringName = &"rechteck"
## Befehl Kreis: `mitte` (Vector2), `radius` (float).
const ART_KREIS: StringName = &"kreis"
## Befehl Text: `text`, `schluessel`, `pos` (Oberkante links), `groesse`.
const ART_TEXT: StringName = &"text"
## Befehl Pille: `text`, `anker_x`, `mittig` (bool; sonst linke Kante), `y`, `hoehe`, `innen`, `groesse`, `schrift`.
const ART_PILLE: StringName = &"pille"
## Kanal ohne Blende.
const KANAL_VOLL: StringName = &"voll"
## Kanal der Warte-Pille (Blende `pille_ein_ms`).
const KANAL_PILLE: StringName = &"pille"
## Kanal von Decke und Aufholen-Pille (Blende `decke_ein_ms`).
const KANAL_DECKE: StringName = &"decke"

## Aktueller Bildzustand.
var bild: Bild = Bild.AUS
## Abfahrt (geladener Stand) in s Weltzeit.
var t0: int = 0
## Abwesenheit in s.
var abw_s: int = 0
## Gezeigte Zeit des Läufers in s Weltzeit ([method LaufUhr.t_lauf]).
var t_lauf: int = 0
## Warte-Hinweis sichtbar ([method LaufUhr.hinweis_sichtbar]).
var hinweis: bool = false
## Ankunftszeiten eigener Schiffe, aufsteigend (s Weltzeit).
var ankuenfte: PackedInt64Array = PackedInt64Array()
## Beginn je Ereignis (s Weltzeit), gleich lang wie [member klammer_enden].
var klammer_beginne: PackedInt64Array = PackedInt64Array()
## Ende je Ereignis (s Weltzeit); offenes Ereignis: `t0 + abw_s`.
var klammer_enden: PackedInt64Array = PackedInt64Array()
## Stichtage (s Weltzeit).
var stichtage: PackedInt64Array = PackedInt64Array()
## Gerechnete Weltzeit der Aufholen-Pille ([method ZeitrafferAbnehmer.pille_gerechnet_s]).
var gerechnet_s: int = 0
## Zielzeit der Aufholen-Pille ([method ZeitrafferAbnehmer.pille_zielzeit_s]).
var ziel_s: int = 0


## Rechnet die Befehle für ein Bild von [param breite] × [param hoehe] dp mit [param werte] und dem F4-Abstand
## [param punkt_abstand_dp]. Leer im Zustand [constant Bild.AUS].
func rechnen(werte: ZeitrafferBildWerte, punkt_abstand_dp: int, breite: int, hoehe: int,
		fehler: Fehlerzaehler) -> Array[Dictionary]:
	var befehle: Array[Dictionary] = []
	match bild:
		Bild.LAUF, Bild.WARTEN:
			_streifen(befehle, werte, punkt_abstand_dp, breite, hoehe, fehler)
		Bild.AUFHOLEN:
			_aufholen(befehle, werte, breite, hoehe)
	return befehle


## Lage des Läufers in dp für [param hoehe] (F3 `y(t_lauf)`).
func laeufer_y(hoehe: int, fehler: Fehlerzaehler) -> int:
	return StreifenGeometrie.y_von(t_lauf, t0, abw_s, hoehe, fehler)


## Nur die Befehle mit der [param rolle] aus [param befehle].
static func mit_rolle(befehle: Array[Dictionary], rolle: StringName) -> Array[Dictionary]:
	return befehle.filter(func(b: Dictionary) -> bool: return b.rolle == rolle)


func _streifen(befehle: Array[Dictionary], w: ZeitrafferBildWerte, punkt_abstand_dp: int, breite: int, hoehe: int,
		f: Fehlerzaehler) -> void:
	var b: int = ZeitrafferRegeln.STREIFEN_B
	var y_l: int = laeufer_y(hoehe, f)
	_rechteck(befehle, &"streifen", Rect2(0, 0, b, hoehe), w.knochenweiss)
	_rechteck(befehle, &"toenung_lauf", Rect2(0, 0, b, y_l), _ton(w.petrol, w.lauf_toenung_pct))
	if bild == Bild.WARTEN:
		_rechteck(befehle, &"toenung_warten", Rect2(0, y_l, b, hoehe - y_l), _ton(w.petrol_tief, w.warte_toenung_pct))
	var y_loch: int = w.lochung_y0
	while y_loch < hoehe:
		_kreis(befehle, &"lochung", Vector2(w.lochung_x, y_loch), w.lochung_d / 2.0, w.petrol_tief)
		y_loch += w.lochung_abstand
	for paar: Array in StreifenGeometrie.strich_liste(t0, abw_s, f, w.ortszeit.versatz_s):
		if int(paar[0]) > t_lauf:
			break
		var y_s: int = StreifenGeometrie.y_von(paar[0], t0, abw_s, hoehe, f)
		var laenge: int = w.strich_lang if paar[1] else w.strich_kurz
		_rechteck(befehle, &"strich", Rect2(0, y_s - w.strich_dicke / 2.0, laenge, w.strich_dicke), w.petrol)
	for y_m: int in StreifenGeometrie.marken_lagen(_erreicht(stichtage), t0, abw_s, hoehe, f):
		_rechteck(befehle, &"marke", Rect2(0, y_m - w.marke_hoehe / 2.0, w.marke_breite, w.marke_hoehe), w.petrol)
	var lagen: PackedInt64Array = StreifenGeometrie.punkt_lagen(_erreicht(ankuenfte), t0, abw_s, hoehe,
			punkt_abstand_dp, f)
	for i: int in lagen.size():
		var x: int = w.punkt_x_a if i % 2 == 0 else w.punkt_x_b
		_kreis(befehle, &"punkt", Vector2(x, lagen[i]), w.punkt_d / 2.0, w.petrol)
	_klammern(befehle, w, hoehe, f)
	var kurz: Array = StreifenGeometrie.gesamtzeit_kurz(abw_s, f)
	befehle.append({art = ART_TEXT, rolle = &"gesamt", schluessel = kurz[0],
			text = w.text(kurz[0]).replace("{n}", str(kurz[1])), pos = Vector2(w.gesamt_x, w.gesamt_y),
			groesse = w.gesamt_groesse, farbe = w.petrol, kanal = KANAL_VOLL})
	_rechteck(befehle, &"laeufer", Rect2(0, y_l - w.laeufer_dicke / 2.0, b, w.laeufer_dicke), w.petrol)
	_rechteck(befehle, &"zunge", Rect2(b, y_l - w.zunge / 2.0, w.zunge, w.zunge), w.knochenweiss)
	_pille(befehle, &"etikett", w.zeit_text(t_lauf), b + w.zunge, false, y_l - w.etikett_hoehe / 2.0,
			w.etikett_hoehe, w.etikett_innen, w.etikett_groesse, w, KANAL_VOLL)
	if bild == Bild.WARTEN and hinweis:
		var unten: int = hoehe - w.safe_u - w.pille_abstand_unten - w.pille_hoehe
		_pille(befehle, &"warte_pille", w.text(ZeitrafferBildWerte.TEXT_NETZ_HOLT_AUF), (b + breite) / 2.0, true,
				unten, w.pille_hoehe, w.pille_innen, w.pille_groesse, w, KANAL_PILLE)


func _klammern(befehle: Array[Dictionary], w: ZeitrafferBildWerte, hoehe: int, f: Fehlerzaehler) -> void:
	var spuren: PackedInt32Array = StreifenGeometrie.klammer_spuren(klammer_beginne, klammer_enden)
	for i: int in spuren.size():
		if spuren[i] == StreifenGeometrie.NUR_LISTE or klammer_beginne[i] > t_lauf:
			continue
		var x: int = w.klammer_x0 if spuren[i] == 0 else w.klammer_x1
		var y_a: int = StreifenGeometrie.y_von(klammer_beginne[i], t0, abw_s, hoehe, f)
		var y_e: int = StreifenGeometrie.y_von(mini(klammer_enden[i], t_lauf), t0, abw_s, hoehe, f)
		_rechteck(befehle, &"klammer", Rect2(x, y_a, w.klammer_dicke, maxi(y_e - y_a, w.klammer_dicke)), w.petrol)
		_rechteck(befehle, &"klammer_fuss", Rect2(x, y_a, w.klammer_fuss, w.klammer_dicke), w.petrol)
		if klammer_enden[i] <= t_lauf:
			_rechteck(befehle, &"klammer_fuss", Rect2(x, y_e - w.klammer_dicke, w.klammer_fuss, w.klammer_dicke),
					w.petrol)


func _aufholen(befehle: Array[Dictionary], w: ZeitrafferBildWerte, breite: int, hoehe: int) -> void:
	befehle.append({art = ART_RECHTECK, rolle = &"decke", rect = Rect2(0, 0, breite, hoehe),
			farbe = _ton(w.petrol_tief, w.decke_pct), kanal = KANAL_DECKE})
	var text: String = w.text(ZeitrafferBildWerte.TEXT_AUFHOLEN).replace("{gerechnet}", w.zeit_text(gerechnet_s)) \
			.replace("{ziel}", w.zeit_text(ziel_s))
	_pille(befehle, &"aufholen_pille", text, breite / 2.0, true, (hoehe - w.pille_hoehe) / 2.0, w.pille_hoehe,
			w.pille_innen, w.pille_groesse, w, KANAL_DECKE)


func _erreicht(zeiten: PackedInt64Array) -> PackedInt64Array:
	var ergebnis: PackedInt64Array = PackedInt64Array()
	for t: int in zeiten:
		if t <= t_lauf:
			ergebnis.append(t)
	return ergebnis


static func _ton(farbe: Color, pct: int) -> Color:
	return Color(farbe, pct / 100.0)


static func _rechteck(befehle: Array[Dictionary], rolle: StringName, rect: Rect2, farbe: Color) -> void:
	befehle.append({art = ART_RECHTECK, rolle = rolle, rect = rect, farbe = farbe, kanal = KANAL_VOLL})


static func _kreis(befehle: Array[Dictionary], rolle: StringName, mitte: Vector2, radius: float, farbe: Color) -> void:
	befehle.append({art = ART_KREIS, rolle = rolle, mitte = mitte, radius = radius, farbe = farbe, kanal = KANAL_VOLL})


static func _pille(befehle: Array[Dictionary], rolle: StringName, text: String, anker_x: float, mittig: bool, y: float,
		hoehe: int, innen: int, groesse: int, w: ZeitrafferBildWerte, kanal: StringName) -> void:
	befehle.append({art = ART_PILLE, rolle = rolle, text = text, anker_x = anker_x, mittig = mittig, y = y,
			hoehe = hoehe, innen = innen, groesse = groesse, farbe = w.knochenweiss, schrift = w.petrol, kanal = kanal})
