## Inhalt des Menüs Spielstand (EO Story 021; GDD Regeln 8 und 21, AC-31; ADR-0007 §2; TR-oberflaeche-004).
##
## Das Menü öffnet als Ebene 1 aus dem [Hinweisband] und als Ebene 2 aus dem Kontor; die Hülle ist ein [Sheet] der
## Art [constant Oberflaeche.SPIELSTAND] ([method sheet]). Grund-Zeile, Einträge und ihre Sperre liest es über die
## [SpielstandLesesicht], nie über den Kern; Wortlaute, Farben und Maße kommen aus [SpielstandMeldungenWerte].
## Der Kopf nennt den Grund nur, wenn das Menü aus dem Band geöffnet wurde (oder ohne Speicher immer, UR15).
##
## Das Menü löst selbst nichts aus: Ein Tipp auf einen Eintrag meldet [signal eintrag_gewaehlt]; „Neue Welt“ meldet
## stattdessen [signal bestaetigung_gewuenscht], weil davor der Bestätigungsstreifen steht (Regel 7, Story 009). Den
## Ablauf von Export, Import und Neue Welt führt das Epic Spielstand.
class_name MenueSpielstand
extends VBoxContainer

## Tipp auf einen offenen Eintrag ([constant SpielstandLesesicht.EINTRAEGE]), der ohne Rückfrage wirkt.
signal eintrag_gewaehlt(eintrag: StringName)
## Tipp auf einen Eintrag, vor dem der Bestätigungsstreifen aufklappt (Neue Welt).
signal bestaetigung_gewuenscht(eintrag: StringName)

## Einträge, vor denen der Bestätigungsstreifen steht (Regel 7).
const MIT_BESTAETIGUNG: Array[StringName] = [SpielstandLesesicht.EINTRAG_NEUE_WELT]

var _sicht: SpielstandLesesicht = null
var _werte: SpielstandMeldungenWerte = null
var _grund: StringName = &""
var _aus_band: bool = false
var _knoepfe: Dictionary = {}
var _grund_zeile: Label = null


## Übergibt Lesesicht und Werte; danach baut [method aufbauen] den Inhalt.
func einrichten(sicht: SpielstandLesesicht, werte: SpielstandMeldungenWerte) -> void:
	_sicht = sicht
	_werte = werte


## Neue Hülle des Menüs. Aus dem Hinweisband öffnet die [Oberflaeche] sie als Ebene 1 (ersetzt den Stapel), aus dem
## Kontor setzt sie sie als Ebene 2 auf ([method Oberflaeche.ebene_aufsetzen]).
static func sheet() -> Sheet:
	return Sheet.new(Oberflaeche.SPIELSTAND)


## Baut den Inhalt neu. [param aus_band]: das Menü wurde über das Hinweisband geöffnet; dann nennt der Kopf den Grund
## des Bands ([method SpielstandLesesicht.menue_grund]).
func aufbauen(aus_band: bool) -> void:
	_aus_band = aus_band
	for kind: Node in get_children():
		remove_child(kind)
		kind.queue_free()
	_knoepfe.clear()
	_grund_zeile = null
	if _sicht == null or _werte == null:
		return
	add_theme_constant_override("separation", _werte.rand)
	_grund = _sicht.menue_grund(aus_band)
	if _grund != &"":
		_grund_zeile = Label.new()
		_grund_zeile.name = "Grund"
		_grund_zeile.text = _werte.grund_text(_grund)
		_grund_zeile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_grund_zeile.add_theme_color_override("font_color", _werte.schrift)
		_grund_zeile.add_theme_font_size_override("font_size", _werte.text_groesse)
		add_child(_grund_zeile)
	for eintrag: StringName in _sicht.eintraege_reihenfolge():
		var knopf: Button = Button.new()
		knopf.name = String(eintrag)
		knopf.text = _werte.eintrag_text(eintrag)
		knopf.custom_minimum_size = Vector2(0.0, _werte.knopf_hoehe)
		knopf.add_theme_font_size_override("font_size", _werte.text_groesse)
		var gesperrt: bool = _sicht.eintrag_gesperrt(eintrag)
		knopf.disabled = gesperrt
		if gesperrt:
			knopf.modulate.a = _werte.gesperrt_deckkraft
		knopf.pressed.connect(tippen.bind(eintrag))
		add_child(knopf)
		_knoepfe[eintrag] = knopf


## Kennung der Grund-Zeile im Kopf; leer ohne.
func grund() -> StringName:
	return _grund


## Wortlaut der Grund-Zeile im Kopf; leer ohne.
func grund_text() -> String:
	return _grund_zeile.text if _grund_zeile != null else ""


## Wurde das Menü über das Hinweisband geöffnet?
func aus_band() -> bool:
	return _aus_band


## Die Einträge in der Reihenfolge der Darstellung.
func eintraege() -> Array[StringName]:
	var liste: Array[StringName] = []
	for k: StringName in _knoepfe:
		liste.append(k)
	return liste


## Knopf des Eintrags [param eintrag]; `null`, wenn das Menü ihn nicht führt.
func knopf(eintrag: StringName) -> Button:
	return _knoepfe.get(eintrag) as Button


## Tipp auf [param eintrag]: wirkt nur, wenn die Lesesicht ihn öffnen lässt ([method SpielstandLesesicht.eintrag_oeffnet]).
func tippen(eintrag: StringName) -> void:
	if _sicht == null or not _sicht.eintrag_oeffnet(eintrag):
		return
	if MIT_BESTAETIGUNG.has(eintrag):
		bestaetigung_gewuenscht.emit(eintrag)
	else:
		eintrag_gewaehlt.emit(eintrag)
