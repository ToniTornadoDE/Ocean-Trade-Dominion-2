## Zeichenknoten des Brennpunkt-Sheets (EO Story 023 Teil C; GDD Entscheidungs-Oberfläche Regeln 8 und 10, Edge Cases).
##
## Einfacher Knoten über der Logik [BrennpunktSheet], von oben (UX `design/ux/brennpunkt.md`, Component Inventory): Titel
## „Ort · Art · Fach“ mit Raute bei einem Engpass; die Lesezeilen Beleg, Hinweis („Hier klemmt nichts mehr.“), Satz zur
## Folge, N18-Warnung und „Ohne eigenen Nachweis“, die scrollen, wenn der Platz nicht reicht; bei einem Brennpunkt mit
## Hafen „Hafen ansehen“ direkt über dem ersten Feld (Regel 8); je Maßnahme ein [EoMassnahmenFeld]; die Knopfzeile. Der
## Knoten besitzt keinen Zustand: Er reicht Tipps an das Sheet und zeichnet, was dessen Abfragen liefern. Die Wurzel ruft
## [method aktualisieren] je Bild.
##
## Knotennamen: `Titel`, `Rolle` mit `Beleg`, `Hinweis`, `Folge`, `Warnung`, `OhneNachweis`; `HafenAnsehen`, `Feld0` …,
## `Bestaetigen`, `Verweis`.
class_name EoBrennpunktSheetKnoten
extends VBoxContainer

## Sprachschlüssel des Listeneintrags „Hafen ansehen“ (GDD Entscheidungs-Oberfläche Regel 8).
const S_HAFEN_ANSEHEN: StringName = &"eo_hafen_ansehen"
## Schlüssel der Standardbeschriftung des Primärknopfs („Maßnahme bestätigen“).
const S_BESTAETIGEN: StringName = &"bm_bestaetigen"
## Schlüssel des Satzes ohne annehmbare Maßnahme (UX `brennpunkt.md`, Zustand 10).
const S_KEINE_MASSNAHME: StringName = &"bm_keine_massnahme"
## Beschriftung des Verweis-Knopfs: ein Verweis mit seinem Text, sonst „Investieren ›“ (GDD Formel `bedien_h`).
const S_VERWEIS: Dictionary[StringName, StringName] = {
	BrennpunktKatalog.VERWEIS_KAI_BAUEN: &"eo_vw_kai_bauen",
	BrennpunktKatalog.VERWEIS_SCHIFF_KAUFEN: &"eo_vw_schiff_kaufen",
}
const S_INVESTIEREN: StringName = &"eo_vw_investieren"
## Schlüssel des Pfeils rechts in einem Listeneintrag.
const S_PFEIL: StringName = &"eo_liste_pfeil"
## Abstand der Hervorhebung zur Prognose-Zeile in dp (`design/ux/einstieg.md`, EI-UX-AC-9).
const UMRISS_ABSTAND: float = 4.0

## „Hafen ansehen“ wurde getippt; [param hafen] ist die Kennung des Hafens des Brennpunkts.
signal hafen_ansehen(hafen: int)
## Der Verweis-Knopf wurde getippt; [param arten] sind die Kennungen seiner Verweise, [param hafen] der Hafen des
## Brennpunkts (0 ohne).
signal verweise_getippt(arten: Array[StringName], hafen: int)
## Die gewählte, noch nicht bestätigte Prognose hat sich geändert ([method BrennpunktSheet.prognose_wahl]); die Wurzel
## reicht sie an [method Karte.prognose_wahl]. Feuert nur bei Änderung des Tripels, nicht je Bild.
signal prognose_wahl_geaendert(art: StringName, kennung: int, stufe_idx: int)

var _sheet: BrennpunktSheet
var _prognose: Callable
var _zeit_ms: Callable
var _texte: Callable
var _farben: ErgebniskarteWerte
var _werte: EoFeldWerte = EoFeldWerte.laden()
var _titel: EoTitelLabel
var _rolle: RollBereich
var _beleg: Label
var _hinweis: Label
var _folge: Label
var _warnung: EoHinweisZeile
var _nachweis: EoHinweisZeile = null
var _hafen: EoZweiZeilenEintrag = null
var _felder: Array[EoMassnahmenFeld] = []
var _knopf: EoPille
var _verweis: EoPille = null
var _kopf_quelle: Callable = Callable()
var _kopf_id: int = -1
var _warnung_quelle: Callable = Callable()
var _folge_quelle: Callable = Callable()
var _liste_h: float = 0.0
var _snapshot: Snapshot = null
var _heimathafen: Callable = Callable()
var _gemeldete_wahl: Array = [Karte.WAHL_KEINE, -1, 0]


## [param sheet]: geöffnete Logik. [param prognose]: `func(snapshot: Snapshot) -> PrognoseLesesicht` (darf `null`
## liefern). [param zeit_ms]: `func() -> int`. [param texte]: `func(schluessel: StringName) -> String`. [param farben]:
## Schriftfarben und -größen; `null` nimmt das Theme.
func _init(sheet: BrennpunktSheet, prognose: Callable, zeit_ms: Callable, texte: Callable,
		farben: ErgebniskarteWerte = null) -> void:
	name = "BrennpunktSheet"
	_sheet = sheet
	_prognose = prognose
	_zeit_ms = zeit_ms
	_texte = texte
	_farben = farben
	add_theme_constant_override(&"separation", 0)
	_titel = EoTitelLabel.new()
	_titel.name = "Titel"
	_titel.visible = false
	_titel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_titel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if farben != null:
		_titel.add_theme_font_size_override(&"font_size", farben.groesse_satz)
		_titel.add_theme_color_override(&"font_color", farben.schrift)
	add_child(_titel)
	_rolle = RollBereich.new(0)
	add_child(_rolle)
	_beleg = _lesezeile("Beleg")
	_hinweis = _lesezeile("Hinweis")
	_folge = _lesezeile("Folge")
	_warnung = EoHinweisZeile.new(farben.schrift if farben != null else Color.WHITE, _werte.marke_abstand,
			farben.groesse_klein if farben != null else 0)
	_warnung.name = "Warnung"
	_warnung.nachweis = true
	_warnung.text_setzen("")
	_rolle.inhalt().add_child(_warnung)
	var bp: Brennpunkt = sheet.brennpunkt()
	if bp != null and bp.hafen != 0:
		_hafen = EoZweiZeilenEintrag.new(0.0, farben)
		_hafen.name = "HafenAnsehen"
		_hafen.listenform_setzen(_werte, _text(S_PFEIL), farben.schrift_leise if farben != null else Color.WHITE)
		_hafen.setzen(_text(S_HAFEN_ANSEHEN), "")
		var h: int = bp.hafen
		_hafen.pressed.connect(func() -> void: hafen_ansehen.emit(h))
		add_child(_hafen)
	for i: int in sheet.feld_zahl():
		var f := EoMassnahmenFeld.new(_werte, farben)
		f.name = "Feld%d" % i
		f.pressed.connect(_feld_getippt.bind(i))
		add_child(f)
		_felder.append(f)
	# AC-44: „Maßnahme bestätigen“ darf zweizeilig umbrechen; die Schriftgröße bleibt die des Themes (K9).
	_knopf = EoPille.new(_werte, farben, true)
	_knopf.name = "Bestaetigen"
	_knopf.pressed.connect(_bestaetigen)
	add_child(_knopf)
	sheet.geaendert.connect(zeichnen)


## Stellt links in die Knopfzeile den Verweis-Knopf für [param arten] ([BrennpunktKatalog], `VERWEIS_*`), halb so breit
## wie die Zeile; [param luecke] ist der Abstand zum Primärknopf in dp. Ohne Verweise bleibt der Primärknopf allein.
func verweise_setzen(arten: Array[StringName], luecke: float) -> void:
	if arten.is_empty() or _verweis != null:
		return
	var reihe := HBoxContainer.new()
	reihe.name = "Knopfzeile"
	reihe.add_theme_constant_override(&"separation", int(luecke))
	_verweis = EoPille.new(_werte, _farben, false)
	_verweis.name = "Verweis"
	_verweis.custom_minimum_size.y = _knopf.custom_minimum_size.y
	var schluessel: StringName = S_VERWEIS.get(arten[0], S_INVESTIEREN) if arten.size() == 1 else S_INVESTIEREN
	_verweis.text = _text(schluessel)
	var bp: Brennpunkt = _sheet.brennpunkt()
	var hafen: int = bp.hafen if bp != null else 0
	_verweis.pressed.connect(func() -> void: verweise_getippt.emit(arten, hafen))
	remove_child(_knopf)
	add_child(reihe)
	for b: Button in [_verweis, _knopf]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		reihe.add_child(b)
	zeichnen()


## Setzt die Quellen des Kopfs: [param kopf] ist `func(snapshot: Snapshot) -> EoBrennpunktText`, gelesen je neuem Snapshot;
## [param warnung] `func() -> String` liefert den N18-Hinweis und wird nur mit einer Wahl gefragt; [param folge]
## `func(kommando: Kommando) -> String` den Satz zur Folge der gewählten Maßnahme (UR9). [param marke] gibt dem Titel eines
## Engpasses die Raute.
func kopf_setzen(kopf: Callable, warnung: Callable, folge: Callable, marke: KarteWerte) -> void:
	_kopf_quelle = kopf
	_titel.visible = kopf.is_valid()
	_warnung_quelle = warnung
	_folge_quelle = folge
	var bp: Brennpunkt = _sheet.brennpunkt()
	_titel.marke = marke if bp != null and bp.art == Brennpunkt.Art.ENGPASS else null
	_kopf_id = -1


## Hängt [param zeile] („Ohne eigenen Nachweis“) als unterste Lesezeile über Liste und Felder ein (UX `brennpunkt.md`, K5).
func nachweis_hinweis_setzen(zeile: EoHinweisZeile) -> void:
	_nachweis = zeile
	_nachweis.name = "OhneNachweis"
	_rolle.inhalt().add_child(_nachweis)


## Die Zeile „Ohne eigenen Nachweis“; `null`, wenn keine eingehängt ist.
func nachweis_hinweis() -> EoHinweisZeile:
	return _nachweis


## Legt „Hafen ansehen“ und die Felder in den Scrollbereich unter die Lesezeilen (GDD Regel 25, AC-48). Bei vergrößerter
## Schrift können drei Felder höher sein als das Bild; Titel und Knopfzeile bleiben stehen.
func felder_rollen() -> void:
	var teile: Array[Control] = []
	teile.assign(_felder)
	if _hafen != null:
		teile.push_front(_hafen)
	for c: Control in teile:
		c.reparent(_rolle.inhalt(), false)


## Setzt die Maße (GDD Formel `bedien_h`, `liste_min`): Felder [param zeile_h] hoch, „Hafen ansehen“ als Listeneintrag
## [param liste_h] hoch, der Primärknopf [param knopf_h] hoch, die Titelzeile [param titel_h]; der Inhalt steht unten im
## Sheet (Knopfzeile zuletzt).
func masse_setzen(knopf_h: float, zeile_h: float, liste_h: float, titel_h: float = 0.0) -> void:
	alignment = BoxContainer.ALIGNMENT_END
	_titel.custom_minimum_size.y = titel_h
	for f: EoMassnahmenFeld in _felder:
		f.hoehe_setzen(zeile_h)
	_liste_h = liste_h
	if _hafen != null:
		_hafen.mindesthoehe_setzen(liste_h)
	_knopf.custom_minimum_size.y = knopf_h
	if _verweis != null:
		_verweis.custom_minimum_size.y = knopf_h


# Beschriftung des Primärknopfs: der Ersatztext des Kommandowegs (etwa „Netz holt auf“), sonst „Maßnahme bestätigen“;
# leer bei gelöstem Brennpunkt (wie LinienPanel `_knopf_beschriftung`).
func _knopf_beschriftung() -> String:
	var ersatz: String = _sheet.knopf_text()
	if not ersatz.is_empty():
		return ersatz
	# Druckzustand: Der Text bleibt bis „Wird gesichert“ stehen.
	return _text(S_BESTAETIGEN)


## Neuer Snapshot [param snapshot] (je Bild): reicht ihn mit der Zeit an das Sheet und zeichnet neu.
func aktualisieren(snapshot: Snapshot) -> void:
	_snapshot = snapshot
	var jetzt: int = _zeit_ms.call()
	if snapshot != null:
		_sheet.snapshot(snapshot, jetzt)
	_sheet.aktualisieren(jetzt)
	zeichnen()


## Zeichnet Hinweis, Felder (Name und Prognose-Zeile), „Hafen ansehen“ und den Primärknopf aus dem Sheet.
func zeichnen() -> void:
	var jetzt: int = _zeit_ms.call()
	var sicht: PrognoseLesesicht = null
	if _prognose.is_valid() and _snapshot != null:
		sicht = _prognose.call(_snapshot) as PrognoseLesesicht
	_kopf_zeichnen()
	var geloest: bool = _sheet.geloest()
	if _verweis != null:
		_verweis.sperren(_sheet.verweise_gesperrt(), geloest)
	if _hafen != null:
		_hafen.disabled = _sheet.verweise_gesperrt()
		_hafen.modulate.a = _werte.gesperrt_alpha if geloest else 1.0
	for i: int in _felder.size():
		var feld: EoMassnahmenFeld = _felder[i]
		var gesetzt: bool = _sheet.feld_gesetzt(i)
		var gesperrt: bool = _sheet.feld_gesperrt(i) and not geloest
		# Zeile 1 ist immer der Name (Regel 16); Zeile 2 trägt „Maßnahme gesetzt“, Grund, Ablehnung oder Prognose.
		feld.name_setzen(_sheet.feld_name(i), gesperrt and not gesetzt)
		if gesetzt:
			feld.zeile2().kerbe_zeigen(_sheet.feld_text(i))
		elif gesperrt:
			feld.zeile2().satz_zeigen(_sheet.feld_text(i), true)
		elif not _sheet.ablehnung(i).is_empty():
			feld.zeile2().satz_zeigen(_sheet.ablehnung(i), false)
		else:
			feld.zeile2().prognose_zeigen(_sheet.prognose_inhalt(i, sicht, jetzt))
		feld.modulate.a = _werte.gesperrt_alpha if geloest else 1.0
		feld.zustand_setzen(_sheet.gewaehlt(i), _sheet.feld_gesperrt(i))
	_knopf_zeichnen()
	_wahl_melden(sicht)


# Titel und Lesezeilen; was nicht gilt, entfällt ohne Lücke (UR9).
func _kopf_zeichnen() -> void:
	var id: int = _snapshot.snapshot_id if _snapshot != null else -1
	if _kopf_quelle.is_valid() and id != _kopf_id:
		_kopf_id = id
		# Ein gelöster Brennpunkt hat keine Lage mehr; sein letzter Titel bleibt stehen.
		if not _sheet.geloest():
			var t: EoBrennpunktText = _kopf_quelle.call(_snapshot) as EoBrennpunktText
			if t != null:
				_titel.text = t.titel
				_beleg.text = t.beleg
	_beleg.visible = _beleg.text != "" and not _sheet.geloest()
	_hinweis.text = _sheet.hinweis_text()
	if not _sheet.geloest() and _felder.is_empty():
		_hinweis.text = _text(S_KEINE_MASSNAHME)
	_hinweis.visible = _hinweis.text != ""
	var k: Kommando = _sheet.gewaehltes_kommando()
	_folge.text = String(_folge_quelle.call(k)) if k != null and _folge_quelle.is_valid() else ""
	_folge.visible = _folge.text != ""
	var vorher: String = _warnung.text()
	_warnung.text_setzen(String(_warnung_quelle.call()) if k != null and _warnung_quelle.is_valid() else "")
	if _warnung.text() != "" and vorher == "":
		_warnung_zeigen.call_deferred()
	elif _warnung.text() == "" and vorher != "" and _hafen != null:
		_hafen.mindesthoehe_setzen(_liste_h)


# Erscheint die N18-Warnung und reicht der Platz der Lesezeilen nicht, wächst er zulasten von „Hafen ansehen“ um höchstens
# eine Lesezeile (UR19), und die Warnung beginnt direkt unter der Titelzeile (UR14, UR16). Beides braucht das Layout.
func _warnung_zeigen() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	var fehlt: float = _warnung.size.y - _rolle.size.y
	if _hafen != null and _warnung.visible and fehlt > 0.0:
		_hafen.mindesthoehe_setzen(_liste_h - minf(fehlt, _werte.lesezeile_h))
		await get_tree().process_frame
	if _warnung.visible:
		_rolle.scroll_vertical = int(_warnung.position.y)


# Primärknopf: gesperrt gedimmt; beim Senden erst Druckzustand, dann Umriss mit „Wird gesichert“ (K2).
func _knopf_zeichnen() -> void:
	var stand: KommandoWeg.Knopf = _sheet.knopf()
	_knopf.voll = stand != KommandoWeg.Knopf.SICHERN
	_knopf.text = _knopf_beschriftung()
	_knopf.sperren(stand != KommandoWeg.Knopf.FREI, stand == KommandoWeg.Knopf.GESPERRT)


func _text(schluessel: StringName) -> String:
	return String(_texte.call(schluessel)) if _texte.is_valid() else String(schluessel)


func _lesezeile(knoten: String) -> Label:
	var l := Label.new()
	l.name = knoten
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.y = _werte.lesezeile_h
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.visible = false
	if _farben != null:
		l.add_theme_font_size_override(&"font_size", _farben.groesse_klein)
		l.add_theme_color_override(&"font_color", _farben.schrift_leise)
	_rolle.inhalt().add_child(l)
	return l


# Meldet die gewählte Prognose, wenn sich Art, Kennung oder Stufe geändert haben.
func _wahl_melden(sicht: PrognoseLesesicht) -> void:
	var heim: int = int(_heimathafen.call(_snapshot)) if _heimathafen.is_valid() and _snapshot != null else 0
	var wahl: Array = _sheet.prognose_wahl(sicht, heim)
	if wahl == _gemeldete_wahl:
		return
	_gemeldete_wahl = wahl
	prognose_wahl_geaendert.emit(wahl[0], wahl[1], wahl[2])


## Setzt die Quelle des Heimathafens `func(snapshot: Snapshot) -> int` für den Grundsatz-Bogen der gewählten Prognose
## (0 ohne Heimathafen).
func heimathafen_quelle_setzen(quelle: Callable) -> void:
	_heimathafen = quelle


## Rechteck von Zeile 2 (Prognose) des ersten Felds, das weder gesperrt noch gesetzt ist, in Bildschirm-dp: so breit wie
## der Inhalt des Felds und bis zur Unterkante der Textzeile. Das Rechteck beginnt [constant UMRISS_ABSTAND] tiefer als
## Zeile 2 (dort steht noch keine Schrift), damit der Umriss Zeile 1 nicht schneidet. Zeile 2 behält ihre Höhe auch, solange
## sie leer ist, damit die Lage nicht springt. Leer ohne solches Feld und vor dem ersten Layout.
func prognose_zeile_rechteck() -> Rect2:
	if _sheet.geloest():
		return Rect2()
	for i: int in _felder.size():
		if _sheet.feld_gesperrt(i) or _sheet.feld_gesetzt(i):
			continue
		var feld: EoMassnahmenFeld = _felder[i]
		var r: Rect2 = feld.zeile2().get_global_rect()
		if not feld.is_visible_in_tree() or r.size.x <= 0.0 or r.size.y <= 0.0:
			return Rect2()
		return Rect2(r.position + Vector2(0.0, UMRISS_ABSTAND), r.size - Vector2(0.0, UMRISS_ABSTAND))
	return Rect2()


## Das Logikobjekt dieses Knotens.
func sheet() -> BrennpunktSheet:
	return _sheet


func _feld_getippt(index: int) -> void:
	_sheet.tippen(index)
	zeichnen()


func _bestaetigen() -> void:
	_sheet.bestaetigen(_zeit_ms.call())
	zeichnen()
