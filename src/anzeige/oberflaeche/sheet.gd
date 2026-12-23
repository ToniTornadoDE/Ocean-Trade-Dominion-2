## Hülle einer Oberfläche aus Regel 8 im Sheet-Stapel (EO Story 004; GDD Regeln 1, 5, 8; Formeln `daumen_oben`,
## `bedien_h`, `sheet_oben`; TR-oberflaeche-006).
##
## Ein Sheet ist reiner Darstellungszustand: Art, Kennungen, Aufbau (Kopf, Listenbereich, Felder, Knopfzeile) und ein
## optionaler Unterablauf (Regel 5: Bestätigungsstreifen, Linie anlegen mit Hafenwahl). Lage und Bedienelemente rechnet
## es aus [OberflaecheMasse] und dem Bild; es hält keine Spielwerte. Den Inhalt bauen die Stories 008 bis 018.
class_name Sheet
extends RefCounted

## Bedienelement: Griff (Ziehen wirkt auf Griff und Titelzeile; Ausnahme über `daumen_oben`, Regel 1).
const ELEMENT_GRIFF: StringName = &"griff"
## Bedienelement: „‹ Zurück“ im Kopf (nur Ebene 2; Ausnahme über `daumen_oben`, Regel 1).
const ELEMENT_ZURUECK: StringName = &"zurueck"
## Bedienelement: Reiter (Grundsätze-Blatt, eigene Zeile direkt unter `daumen_oben`).
const ELEMENT_REITER: StringName = &"reiter"
## Bedienelement: Eintrag im Listenbereich.
const ELEMENT_EINTRAG: StringName = &"eintrag"
## Bedienelement: Maßnahmen-Feld.
const ELEMENT_FELD: StringName = &"feld"
## Bedienelement: Knopf der Knopfzeile (links Verweis, rechts Primärknopf).
const ELEMENT_KNOPF: StringName = &"knopf"

## Unterablauf: keiner.
const UNTERABLAUF_KEINER: StringName = &""
## Unterablauf: Hafenwahl (Linie anlegen, Regel 19); sein Ende ruft die Karte.
const UNTERABLAUF_HAFENWAHL: StringName = &"hafenwahl"
## Unterablauf: Bestätigungsstreifen (Regel 7, Story 009); ersetzt Listenbereich und Felder, keine Stapel-Ebene.
const UNTERABLAUF_BESTAETIGUNG: StringName = &"bestaetigung"

## Art der Oberfläche (Konstanten von [Oberflaeche]).
var art: StringName = &""
## Kennungen, für die die Oberfläche gilt; leer ohne.
var kennungen: PackedInt64Array = PackedInt64Array()
## Brennpunkt-Sheet: genau dieser Eintrag der Brennpunktliste; `null`, wenn nur die Kennung bekannt ist (Kartentreffer).
var brennpunkt: Brennpunkt = null
## Höhen der Lesezeilen im Kopf unter der Titelzeile (Regel 10, Reihenfolge).
var kopf_lesezeilen: PackedFloat64Array = PackedFloat64Array()
## Anzahl der Maßnahmen-Felder (höchstens 3, Regel 3).
var n_felder: int = 0
## Höhe eines Felds (`zeile_h`, Regel 16).
var zeile_h: float = 0.0
## Höhen der Felder von oben nach unten, wenn sie verschieden hoch sind (Linien-Panel: Takt 96, Schiffszahl 116); leer
## gilt für jedes Feld [member zeile_h].
var feld_hoehen: PackedFloat64Array = PackedFloat64Array()
## Ob die Oberfläche eine Knopfzeile hat.
var mit_knopfzeile: bool = false
## Anzahl der Knöpfe in der Knopfzeile: 1 volle Breite, 2 halbe Breite.
var knoepfe: int = 0
## Ob die Oberkante fest bei `bogen_oben` liegt statt dem Inhalt zu folgen (Abrechnungsbogen, GDD Formel `bogen_oben`).
var oben_fest: bool = false
## Höhen der Listeneinträge von oben nach unten.
var liste_eintraege: PackedFloat64Array = PackedFloat64Array()
## Anzahl der Reiter (Grundsätze-Blatt); 0 ohne Reiterzeile.
var reiter: int = 0
## Höhe der Reiterzeile.
var reiter_h: float = 0.0
## Ob „‹ Zurück“ im Kopf steht (Ebene 2); setzt [SheetStapel].
var ebene_2: bool = false
## Laufender Unterablauf ([constant UNTERABLAUF_KEINER] ohne).
var unterablauf: StringName = UNTERABLAUF_KEINER
## Index des aktiven Reiters (Grundsätze-Blatt); 0 ohne Reiter (Story 009, KZ3).
var reiter_aktiv: int = 0
## Laufender Bestätigungsstreifen; null ohne (Story 009, Regel 7).
var streifen: Bestaetigungsstreifen = null
## Nachweis-Hinweis (N18) als unterste Lesezeile des Kopfs über `daumen_oben`; leer ohne (Story 009, TR-nachweis-017).
var kopf_hinweis: String = ""
## Höhe der Lesezeile [member kopf_hinweis].
var kopf_hinweis_h: float = 0.0

# Aufbau vor dem Bestätigungsstreifen, den [method streifen_schliessen] wiederherstellt.
var _vor_streifen: Dictionary = {}


## Neue Hülle der Oberfläche [param art_wert] für [param kennungen_wert].
func _init(art_wert: StringName = &"", kennungen_wert: PackedInt64Array = PackedInt64Array()) -> void:
	art = art_wert
	kennungen = kennungen_wert


## Erste Kennung; -1 ohne.
func kennung() -> int:
	return kennungen[0] if not kennungen.is_empty() else -1


## `liste_min`: mit Feldern und Listeneinträgen die Höhe des ersten Eintrags (UR17, etwa „Hafen ansehen“), sonst 0.
## Mit Reiterzeile mindestens `reiter_h`, damit die Reiter über den Feldern unter `daumen_oben` Platz haben und
## [method bedienelemente] sie nicht wegschneidet (Story 015, Grundsätze-Blatt, R B).
func liste_min() -> float:
	var basis: float = 0.0
	if streifen_aktiv():
		basis = liste_eintraege[0] if not liste_eintraege.is_empty() else 0.0
	elif n_felder > 0 and not liste_eintraege.is_empty():
		basis = liste_eintraege[0]
	if reiter > 0:
		return maxf(basis, reiter_h)
	return basis


## `bedien_h` dieser Oberfläche.
func bedien_h(masse: OberflaecheMasse) -> float:
	return masse.bedien_h(1, felder_h(), mit_knopfzeile)


## Höhe aller Felder zusammen; 0 ohne Felder.
func felder_h() -> float:
	var summe: float = 0.0
	for i: int in n_felder:
		summe += _feld_h(i)
	return summe


func _feld_h(i: int) -> float:
	return feld_hoehen[i] if i < feld_hoehen.size() else zeile_h


## `daumen_oben` dieser Oberfläche im Bild [param bild] (`h`, `safe_o`, `safe_u`).
func daumen_oben(masse: OberflaecheMasse, bild: Dictionary) -> float:
	return masse.daumen_oben(bild["h"], bild["safe_o"], bild["safe_u"], bedien_h(masse), liste_min())


## Oberkante des ersten Felds beziehungsweise der Knopfzeile (`bedien_oben`).
func bedien_oben(masse: OberflaecheMasse, bild: Dictionary) -> float:
	return masse.bedien_oben(bild["h"], bild["safe_u"], bedien_h(masse))


## Oberkante `sheet_oben` im Bild [param bild], bei [member oben_fest] `bogen_oben`; [param kf_oben] ist die Oberkante
## der Kartenfläche.
func oberkante(masse: OberflaecheMasse, bild: Dictionary, kf_oben: float) -> float:
	if oben_fest:
		return masse.bogen_oben(kf_oben)
	var h: float = bild["h"]
	var safe_u: float = bild["safe_u"]
	var inhalt: float = masse.inhalt_h(masse.kopf_h(kopf_zeilen()), unten_h(masse, bild))
	return masse.sheet_oben(h, safe_u, inhalt, kf_oben, daumen_oben(masse, bild))


## `unten_h`: Felder, Reiterzeile, Listeneinträge und Knopfzone, höchstens `daumen_h` (Formel `sheet_oben`).
func unten_h(masse: OberflaecheMasse, bild: Dictionary) -> float:
	var daumen_h: float = masse.daumen_h(bild["h"], bild["safe_o"], bild["safe_u"], bedien_h(masse), liste_min())
	if streifen_aktiv():
		return daumen_h
	return masse.unten_h(felder_h(), _liste_h(), mit_knopfzeile, daumen_h)


func _liste_h() -> float:
	var summe: float = reiter_h if reiter > 0 else 0.0
	for e: float in liste_eintraege:
		summe += e
	return summe


## Listenbereich als `Vector2(oben, unten)`: oben direkt unter dem Kopf bei `H − safe_u − unten_h`, nie über
## `daumen_oben` (Regel 1; ein zu hoher Kopf scrollt in sich, Edge Case Kopf), unten die Oberkante der Felder
## beziehungsweise der Knopfzeile. [param _kf_oben] bleibt für eine gleichförmige Signatur.
func liste_bereich(masse: OberflaecheMasse, bild: Dictionary, _kf_oben: float) -> Vector2:
	if streifen_aktiv():
		return Vector2(daumen_oben(masse, bild), bedien_oben(masse, bild))
	var oben: float = float(bild["h"]) - float(bild["safe_u"]) - unten_h(masse, bild)
	return Vector2(maxf(daumen_oben(masse, bild), oben), bedien_oben(masse, bild))


## Größte Scrollweite des Listenbereichs; 0, wenn alle Einträge hineinpassen.
func scroll_max(masse: OberflaecheMasse, bild: Dictionary, kf_oben: float) -> float:
	var bereich: Vector2 = liste_bereich(masse, bild, kf_oben)
	return maxf(0.0, _liste_h() - (bereich.y - bereich.x))


## Alle Bedienelemente bei Scrollweite [param scroll] (auf 0 bis [method scroll_max] begrenzt), je ein Dictionary:
## `name` (StringName), `rect` (ganze Fläche), `sichtbar` (auf den Listenbereich geschnitten; Einträge außerhalb
## fehlen), `ausnahme` (Griff und „‹ Zurück“ dürfen über `daumen_oben` liegen, Regel 1).
func bedienelemente(masse: OberflaecheMasse, bild: Dictionary, kf_oben: float, scroll: float = 0.0) -> Array[Dictionary]:
	var b: float = bild["b"]
	var oben: float = oberkante(masse, bild, kf_oben)
	var innen_b: float = b - 2.0 * masse.rand_ui
	var liste: Array[Dictionary] = []
	liste.append(_element(ELEMENT_GRIFF, Rect2(0.0, oben, b, masse.griff_h + masse.titel_h), true))
	if ebene_2:
		var zurueck := Rect2(masse.rand_ui, oben + (0.0 if oben_fest else masse.griff_h), masse.bedien_min, masse.titel_h)
		liste.append(_element(ELEMENT_ZURUECK, zurueck, true))
	var bereich: Vector2 = liste_bereich(masse, bild, kf_oben)
	var y: float = bereich.x - clampf(scroll, 0.0, scroll_max(masse, bild, kf_oben))
	if reiter > 0:
		var reiter_b: float = (innen_b - float(reiter - 1) * masse.luecke) / float(reiter)
		for i: int in reiter:
			var r := Rect2(masse.rand_ui + float(i) * (reiter_b + masse.luecke), y, reiter_b, reiter_h)
			_listen_element(liste, ELEMENT_REITER, r, bereich)
		y += reiter_h
	for e: float in liste_eintraege:
		_listen_element(liste, ELEMENT_EINTRAG, Rect2(masse.rand_ui, y, innen_b, e), bereich)
		y += e
	var feld_y: float = bereich.y
	for i: int in n_felder:
		liste.append(_element(ELEMENT_FELD, Rect2(masse.rand_ui, feld_y, innen_b, _feld_h(i)), false))
		feld_y += _feld_h(i)
	if mit_knopfzeile:
		if knoepfe >= 2:
			var halb: float = masse.knopf_halb_b(b)
			liste.append(_element(ELEMENT_KNOPF, Rect2(masse.rand_ui, feld_y, halb, masse.knopf_h), false))
			var rechts := Rect2(masse.rand_ui + halb + masse.luecke, feld_y, halb, masse.knopf_h)
			liste.append(_element(ELEMENT_KNOPF, rechts, false))
		else:
			liste.append(_element(ELEMENT_KNOPF, Rect2(masse.rand_ui, feld_y, innen_b, masse.knopf_h), false))
	return liste


## Wahr, solange der Bestätigungsstreifen läuft (Regel 7).
func streifen_aktiv() -> bool:
	return unterablauf == UNTERABLAUF_BESTAETIGUNG and streifen != null


## Höhen aller Lesezeilen des Kopfs in Reihenfolge: [member kopf_lesezeilen], dann ohne Streifen der Nachweis-Hinweis als
## unterste Zeile über `daumen_oben` (Control Manifest, Presentation), mit Streifen statt dessen die Zeilen seines Texts
## (der Hinweis steht dann dort, nicht doppelt).
func kopf_zeilen() -> PackedFloat64Array:
	var zeilen: PackedFloat64Array = kopf_lesezeilen.duplicate()
	if streifen_aktiv():
		zeilen.append_array(streifen.zeilen_hoehen())
	elif not kopf_hinweis.is_empty():
		zeilen.append(kopf_hinweis_h)
	return zeilen


## Setzt den Nachweis-Hinweis im Kopf auf [param text] mit der Höhe [param h]; leerer Text nimmt die Zeile heraus, ohne
## Lücke. Sperrt nichts (TR-nachweis-017).
func kopf_hinweis_setzen(text: String, h: float) -> void:
	kopf_hinweis = text
	kopf_hinweis_h = h if not text.is_empty() else 0.0


## Öffnet den Bestätigungsstreifen [param s] in diesem Sheet (Regel 7): Listenbereich, Felder und Reiterzeile weichen;
## braucht der Streifen einen Eintrag, steht er mit [member Bestaetigungsstreifen.eintrag_h] direkt unter `daumen_oben`;
## die Knopfzeile hat zwei Knöpfe (links „Abbrechen“, rechts Ausführen). Der Stapel ändert sich nicht.
func streifen_oeffnen(s: Bestaetigungsstreifen) -> void:
	if not streifen_aktiv():
		_vor_streifen = {"n_felder": n_felder, "liste_eintraege": liste_eintraege.duplicate(), "reiter": reiter,
				"mit_knopfzeile": mit_knopfzeile, "knoepfe": knoepfe}
	streifen = s
	unterablauf = UNTERABLAUF_BESTAETIGUNG
	n_felder = 0
	reiter = 0
	liste_eintraege = PackedFloat64Array([s.eintrag_h]) if s.hat_eintrag() else PackedFloat64Array()
	mit_knopfzeile = true
	knoepfe = 2


## Beendet den Bestätigungsstreifen und zeigt das Sheet wie vor dem Öffnen (Regel 5; die verworfene Wahl bleibt
## verworfen). Ohne laufenden Streifen geschieht nichts außer dem Zurücksetzen eines verwaisten Zustands.
func streifen_schliessen() -> void:
	if not _vor_streifen.is_empty():
		n_felder = _vor_streifen["n_felder"]
		liste_eintraege = _vor_streifen["liste_eintraege"]
		reiter = _vor_streifen["reiter"]
		mit_knopfzeile = _vor_streifen["mit_knopfzeile"]
		knoepfe = _vor_streifen["knoepfe"]
	_vor_streifen = {}
	streifen = null
	if unterablauf == UNTERABLAUF_BESTAETIGUNG:
		unterablauf = UNTERABLAUF_KEINER


func _element(name: StringName, rect: Rect2, ausnahme: bool) -> Dictionary:
	return {"name": name, "rect": rect, "sichtbar": rect, "ausnahme": ausnahme}


func _listen_element(liste: Array[Dictionary], name: StringName, rect: Rect2, bereich: Vector2) -> void:
	var oben: float = maxf(rect.position.y, bereich.x)
	var unten: float = minf(rect.end.y, bereich.y)
	if unten <= oben:
		return
	var d: Dictionary = _element(name, rect, false)
	d["sichtbar"] = Rect2(rect.position.x, oben, rect.size.x, unten - oben)
	liste.append(d)
