## Linien-Panel (Entscheidungs-Oberfläche Story 017; GDD Regel 8, Zeile „Linien-Panel“, Regel 10; Schiffe und Reisen
## AC-54, AC-55, AC-58; Fracht und Nachfrage AC-67; UX-Spec `panels.md`, Wireframe „Linien-Panel“, P8, Z2;
## TR-oberflaeche-002, TR-schiffe-012, TR-liniennetz-012). Titel mit Lage, Takt-Zeile, wartende TEU je Richtung, Liste
## „Schiffe dieser Linie“ mit „Linie auflösen“ als letztem Eintrag, Feld Schiffszahl mit −, +, „Auf Bedarf“, Vorschau-Satz
## und Prognose-Zeile, Primärknopf „Schiffszahl setzen“.
##
## Wählen und Senden laufen über den injizierten [KommandoWeg] des Sheets (`Oberflaeche.kommando_weg(sheet)`): −, + und
## „Auf Bedarf“ ändern nur die Zielzahl des Zählers (sichtbar im nächsten Bild, ohne Kommando); erst
## [method setzen] sendet `schiffszahl_setzen`. Die Karte kennt das Panel nicht, sie ändert sich erst über den
## nächsten Snapshot nach der Journal-Bestätigung (ADR-0007 §2). Jede neue Zielzahl ≠ aktuell geht als genau ein
## Kandidat an die [PrognoseSteuerung] (Regel 14).
##
## Das Panel liest über einen injizierten Leser `Callable(snapshot: Snapshot) -> LinienPanel.Daten`; alle Fachwerte
## (aktuell, frei, Bedarf, `flotte_max`, Sätze der Systeme) kommen fertig aus [Daten]. Es rechnet nur die Grenze des
## Zählers nach Z2 (`mini(aktuell + frei, flotte_max)`) und rundet TEU auf 10 wie das Hafen-Panel. Keine Animation,
## also auch bei reduzierter Bewegung nur das Schlussbild; kein `_process`, kein Ton.
##
## Knotennamen: `Titel`, `TaktZeile`, `Wartend0` …, `SchiffeKopf`, `Schiff0` … (Buttons), `Aufloesen`, `Feld` mit
## `Zaehler` (`Minus`, `Anzeige`, `Plus`, `Bedarf`), `Grund`, `Vorschau`, `Prognose`; `Setzen`.
class_name LinienPanel
extends VBoxContainer

## Ein Schiffs-Eintrag öffnet das Schiffs-Panel als Ebene 2 (Story 018).
signal schiff_gewaehlt(schiff_id: int)
## „Linie auflösen“ öffnet den Bestätigungsstreifen (Story 009).
signal aufloesen_gewaehlt(linie_id: int)

## Quelle für [method PrognoseSteuerung.oeffnen].
const QUELLE: StringName = &"linie"
## Rundungsschritt der TEU (Fracht UI Requirements: `rund_div(x, 10) · 10`).
const TEU_SCHRITT: int = 10
## Alpha eines gesperrten Zähler-Knopfs (UX-Spec `panels.md`, Zustand 3: „mit 40 %“).
const GESPERRT_ALPHA: float = 0.4


## Wartende TEU einer Richtung an einem Hafen (Fracht, Wegplan nennt die Linie).
class Richtung extends RefCounted:
	## Name der Richtung als Anzeigetext (etwa `hin`, `rueck`).
	var richtung: String = ""
	## Name des Hafens.
	var hafen: String = ""
	## Wartende TEU, ungerundet.
	var teu: int = 0


## Ein Schiff der Linie (Schiffe und Reisen, Schiffsliste).
class SchiffEintrag extends RefCounted:
	## Schiffs-ID für das Schiffs-Panel.
	var id: int = 0
	## Fertiger Eintragstext „Name · Zustand, Ladung“ aus der Lesesicht.
	var text: String = ""


## Werte eines Bildes aus den Lesesichten von Liniennetz, Schiffe und Fracht.
class Daten extends RefCounted:
	## Linien-ID für Kommando und Signale.
	var linie_id: int = 0
	## Name der Linie.
	var linie: String = ""
	## Lage als Wortlaut des Liniennetzes (etwa „hinkt“).
	var lage: String = ""
	## Soll-Takt in Stunden.
	var takt_soll_h: int = 0
	## Ist-Abstand in Stunden.
	var takt_ist_h: int = 0
	## Wartende TEU je Richtung.
	var wartend: Array[Richtung] = []
	## Schiffe der Linie in Anzeigereihenfolge.
	var schiffe: Array[SchiffEintrag] = []
	## Aktuelle Schiffszahl der Linie.
	var aktuell: int = 0
	## Freie Schiffe des Spielers.
	var frei: int = 0
	## `schiffe_bedarf` der aktuellen Stufe.
	var bedarf: int = 0
	## Regelwert `flotte_max` (Schiffe und Reisen).
	var flotte_max: int = 0
	## Satz zu `zu_wenig_schiffe` mit der Zahl freier Schiffe („Nur 2 freie Schiffe.“).
	var text_zu_wenig: String = ""
	## Satz an der Grenze `flotte_max` („Mehr Schiffe gehen nicht.“).
	var text_flotte_max: String = ""
	## Vorschau-Satz von Schiffe und Reisen zur gewählten Zahl; leer ohne.
	var vorschau: String = ""


## Wortlaute und Maße aus `assets/data/darstellung/linien_panel.json`.
class Texte extends RefCounted:
	## Pfad der Wertedatei.
	const DATEI: String = "res://assets/data/darstellung/linien_panel.json"
	## Pflichtschlüssel unter `texte`.
	const SCHLUESSEL: Array[String] = ["titel_lage", "takt", "wartend", "schiffe_kopf", "aufloesen", "minus", "plus",
			"auf_bedarf", "bedarf", "anzeige", "anzeige_eins", "anzeige_wahl", "setzen"]
	## Pflichtschlüssel unter `masse` (dp).
	const MASSE: Array[String] = ["tipp_min", "bedarf_breite", "eintrag_h", "knopf_h"]
	## Texte je Schlüssel.
	var t: Dictionary[String, String] = {}
	## Mindestseite einer Tippfläche (−, +), dp.
	var tipp_min: int = 0
	## Breite von „Auf Bedarf“, dp.
	var bedarf_breite: int = 0
	## Höhe eines Listeneintrags, dp.
	var eintrag_h: int = 0
	## Höhe des Primärknopfs, dp.
	var knopf_h: int = 0

	## Liest die Werte aus JSON; `null` bei fehlendem Schlüssel oder ungültigem Inhalt.
	static func aus_text(roh: String) -> Texte:
		var daten: Variant = JSON.parse_string(roh)
		if not daten is Dictionary:
			return null
		return aus_dict(daten as Dictionary)

	## Liest die Werte aus einem Dictionary mit `texte` und `masse`; `null` bei Fehlern.
	static func aus_dict(d: Dictionary) -> Texte:
		if not d.get("texte") is Dictionary or not d.get("masse") is Dictionary:
			return null
		var w: Texte = Texte.new()
		for s: String in SCHLUESSEL:
			if not d["texte"].get(s) is String:
				return null
			w.t[s] = d["texte"][s]
		for m: String in MASSE:
			var v: Variant = d["masse"].get(m)
			if not (v is int or v is float) or int(v) <= 0:
				return null
		w.tipp_min = int(d["masse"]["tipp_min"])
		w.bedarf_breite = int(d["masse"]["bedarf_breite"])
		w.eintrag_h = int(d["masse"]["eintrag_h"])
		w.knopf_h = int(d["masse"]["knopf_h"])
		return w

	## Setzt [param werte] in den Text des Schlüssels [param s] ein.
	func f(s: String, werte: Dictionary = {}) -> String:
		return t[s].format(werte)


var _werte: ErgebniskarteWerte
var _texte: Texte
var _weg: KommandoWeg
var _prognose: PrognoseSteuerung
var _leser: Callable
var _besitzer: int
var _d: Daten = null
var _snapshot_id: int = -1
var _prognose_text: String = ""
var _anforderung_ms: int = 0
var _uhr: Callable = Time.get_ticks_msec


## [param werte]: Farben und Größen; [param texte]: Wortlaute und Maße; [param weg]: Kommandoweg des Sheets;
## [param prognose]: Prognose-Steuerung (optional); [param besitzer]: Besitzer der Kommandos; [param leser]:
## `Callable(Snapshot) -> Daten` (optional, sonst [method oeffnen] und [method daten_setzen] direkt).
func _init(werte: ErgebniskarteWerte, texte: Texte, weg: KommandoWeg, prognose: PrognoseSteuerung, besitzer: int,
		leser: Callable = Callable()) -> void:
	_werte = werte
	_texte = texte
	_weg = weg
	_prognose = prognose
	_besitzer = besitzer
	_leser = leser
	name = "LinienPanel"
	add_theme_constant_override(&"separation", werte.spalt)
	_weg.geaendert.connect(_neu_aufbauen)


## Öffnet das Panel zum Snapshot [param snapshot_id] mit [param d]: Zähler auf aktuell, keine Wahl, kein Prognose-Lauf.
func oeffnen(snapshot_id: int, d: Daten) -> void:
	_d = d
	_snapshot_id = snapshot_id
	var keine: Array[Kommando] = []
	_weg.oeffnen(snapshot_id, keine)
	_zaehler_einrichten()
	if _prognose != null:
		_prognose.oeffnen(QUELLE, keine)
	_neu_aufbauen()


## Liest das Bild [param snapshot] über den Leser; bei unveränderter Snapshot-ID nichts.
func aktualisieren(snapshot: Snapshot) -> void:
	if snapshot == null or snapshot.snapshot_id == _snapshot_id or not _leser.is_valid():
		return
	var d: Daten = _leser.call(snapshot) as Daten
	if _d == null:
		oeffnen(snapshot.snapshot_id, d)
		return
	daten_setzen(snapshot.snapshot_id, d)


## Neues Bild [param d] zum Snapshot [param snapshot_id]. Ändert sich die Grenze oder die aktuelle Zahl (etwa nach der
## Journal-Bestätigung), richtet der Zähler sich neu ein und die Wahl fällt weg; sonst bleibt die Wahl.
func daten_setzen(snapshot_id: int, d: Daten) -> void:
	var alt: Daten = _d
	_d = d
	_snapshot_id = snapshot_id
	_weg.snapshot(snapshot_id)
	if alt == null or alt.aktuell != d.aktuell or grenze(alt) != grenze(d):
		if not _weg.wartet():
			_zaehler_einrichten()
	_neu_aufbauen()


## Zeitquelle in ms für den Primärknopf (Tests und Oberfläche injizieren sie).
func zeit_quelle_setzen(uhr: Callable) -> void:
	_uhr = uhr


## Die Oberfläche schließt: Prognose-Lauf verwerfen.
func schliessen() -> void:
	if _prognose != null:
		_prognose.schliessen()


## Gewählte, noch nicht bestätigte Prognose für [method Karte.prognose_wahl] als `[art, kennung, stufe_idx]` aus der
## Prognose-Sicht [param sicht]: bei gewähltem Zielwert [constant Karte.WAHL_LINIE] mit der Linie des Kommandos und der
## Stufe des Kandidaten. Ohne Prognose-Steuerung, ohne Wahl, ohne erreichte Stufe, beim Warten auf das Journal und nach
## dem Schließen `[Karte.WAHL_KEINE, -1, 0]`.
func prognose_wahl(sicht: PrognoseLesesicht) -> Array:
	var keine: Array = [Karte.WAHL_KEINE, -1, 0]
	if _prognose == null or _weg.wartet() or not gewaehlt():
		return keine
	var k: Kommando = _weg.gewaehltes_kommando()
	if k == null:
		return keine
	var kandidat: PrognoseLesesicht.Kandidat = _prognose.kandidat_zu(sicht, k)
	if kandidat == null or not kandidat.erreicht:
		return keine
	var linie: Variant = k.nutzdaten.get(SchiffeApi.NUTZ_LINIE)
	if (linie is int or linie is float) and int(linie) > 0:
		return [Karte.WAHL_LINIE, int(linie), kandidat.stufe_idx]
	return keine


## Obere Grenze des Zählers (UX-Spec `panels.md`, Z2): aktuell + freie Schiffe, höchstens `flotte_max`.
static func grenze(d: Daten) -> int:
	return mini(d.aktuell + d.frei, d.flotte_max)


## Ziel von „Auf Bedarf“: `schiffe_bedarf`, höchstens [method grenze].
static func bedarf_ziel(d: Daten) -> int:
	return clampi(d.bedarf, 0, grenze(d))


## Menge in TEU auf 10 gerundet.
static func teu_runden(teu: int) -> int:
	return HafenPanel.teu_runden(teu)


## Tipp auf −. Liefert true, wenn sich die Zielzahl geändert hat. Sendet nie.
func minus() -> bool:
	return _schritt(-1)


## Tipp auf +. An der Grenze ohne Wirkung. Sendet nie.
func plus() -> bool:
	return _schritt(1)


## Tipp auf „Auf Bedarf“: Ziel = Bedarf, höchstens die Grenze. Gesperrt bei Bedarf = aktuell. Sendet nie.
func auf_bedarf() -> bool:
	if auf_bedarf_gesperrt():
		return false
	return _schritt(bedarf_ziel(_d) - _weg.zaehler_ziel())


## Tipp auf „Schiffszahl setzen“ zur Zeit [param jetzt_ms]: sendet über den Kommandoweg; null bei gesperrtem Knopf.
func setzen(jetzt_ms: int) -> PruefErgebnis:
	var k: Kommando = _weg.gewaehltes_kommando()
	var e: PruefErgebnis = _weg.bestaetigen(jetzt_ms)
	if e != null and e.angenommen and _prognose != null and k != null:
		_prognose.bestaetigt(k)
	return e


## Zeile 2 des Zählerfelds aus der Prognose-Sicht [param sicht] mit den Wörtern von [param zeile] zur Zeit
## [param jetzt_ms] (EO Regel 14 und 16): Stufe des gewählten Zielwerts; vor dem ersten Messpunkt ab `rechnet_ab_ms`
## seit der Wahl „wird gerechnet“. Leer ohne Prognose-Steuerung, ohne Wahl und beim Warten auf das Journal.
func prognose_inhalt(sicht: PrognoseLesesicht, zeile: PrognoseZeile, jetzt_ms: int) -> PrognoseZeile.Inhalt:
	if _prognose == null or zeile == null or _weg.wartet() or not gewaehlt():
		return PrognoseZeile.Inhalt.new()
	var k: Kommando = _weg.gewaehltes_kommando()
	if k == null:
		return PrognoseZeile.Inhalt.new()
	return zeile.inhalt(_prognose.kandidat_zu(sicht, k), jetzt_ms - _anforderung_ms)


## Der zuletzt gesetzte Text der Prognose-Zeile ([method prognose_text_setzen]).
func prognose_text() -> String:
	return _prognose_text


## Text der Prognose-Zeile im Feld (von der Oberfläche aus [PrognoseZeile] gesetzt).
func prognose_text_setzen(text: String) -> void:
	if text == _prognose_text:
		return
	_prognose_text = text
	_neu_aufbauen()


## Zielzahl des Zählers.
func ziel() -> int:
	return _weg.zaehler_ziel()


## Wahr, solange eine Wahl der Schiffszahl besteht (Ziel ≠ aktuell).
func gewaehlt() -> bool:
	return _weg.wahl() == KommandoWeg.WAHL_ZAEHLER


## − gesperrt (Ziel 0) oder keine Eingabe.
func minus_gesperrt() -> bool:
	return _weg.zaehler_ziel() <= 0 or not _weg.nimmt_eingabe()


## + gesperrt (Ziel an der Grenze) oder keine Eingabe.
func plus_gesperrt() -> bool:
	return _weg.zaehler_ziel() >= grenze(_d) or not _weg.nimmt_eingabe()


## „Auf Bedarf“ gesperrt bei Bedarf = aktuell oder ohne Eingabe.
func auf_bedarf_gesperrt() -> bool:
	return _d.bedarf == _d.aktuell or not _weg.nimmt_eingabe()


## Satz des Systems an der oberen Grenze (Z2): `flotte_max` vor `zu_wenig_schiffe`; leer unter der Grenze.
func grund_text() -> String:
	if _weg.zaehler_ziel() < grenze(_d):
		return ""
	return _d.text_flotte_max if _d.aktuell + _d.frei > _d.flotte_max else _d.text_zu_wenig


## Kommando `schiffszahl_setzen` auf [param soll] für diese Linie.
func kommando_zu(soll: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = _besitzer
	k.art = SchiffeApi.ART_SCHIFFSZAHL_SETZEN
	k.nutzdaten = {SchiffeApi.NUTZ_LINIE: _d.linie_id, SchiffeApi.NUTZ_SOLL: soll}
	return k


func _zaehler_einrichten() -> void:
	_weg.zaehler_einrichten(_d.aktuell, 0, grenze(_d), kommando_zu)


func _schritt(schritt: int) -> bool:
	if schritt == 0 or not _weg.zaehler_tippen(schritt):
		return false
	if _prognose != null and gewaehlt():
		_prognose.waehlen(_weg.gewaehltes_kommando())
		_anforderung_ms = int(_uhr.call())
	return true


func _neu_aufbauen() -> void:
	if _d == null:
		return
	for kind: Node in get_children():
		remove_child(kind)
		kind.queue_free()
	var d: Daten = _d
	_label(self, "Titel", _texte.f("titel_lage", {"linie": d.linie, "lage": d.lage}), _werte.groesse_satz,
			_werte.schrift)
	_label(self, "TaktZeile", _texte.f("takt", {"soll": d.takt_soll_h, "ist": d.takt_ist_h}), _werte.groesse_satz,
			_werte.schrift)
	for i: int in d.wartend.size():
		var r: Richtung = d.wartend[i]
		_label(self, "Wartend%d" % i, _texte.f("wartend", {"richtung": r.richtung, "teu": teu_runden(r.teu),
				"hafen": r.hafen}), _werte.groesse_satz, _werte.schrift)
	_label(self, "SchiffeKopf", _texte.f("schiffe_kopf"), _werte.groesse_klein, _werte.schrift_leise)
	var eingabe: bool = _weg.nimmt_eingabe()
	for i: int in d.schiffe.size():
		var s: SchiffEintrag = d.schiffe[i]
		var b: Button = _knopf(self, "Schiff%d" % i, s.text, Vector2(0, _texte.eintrag_h), not eingabe)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func() -> void: schiff_gewaehlt.emit(s.id))
	var auf: Button = _knopf(self, "Aufloesen", _texte.f("aufloesen"), Vector2(0, _texte.eintrag_h), not eingabe)
	auf.alignment = HORIZONTAL_ALIGNMENT_LEFT
	auf.pressed.connect(func() -> void: aufloesen_gewaehlt.emit(d.linie_id))
	_feld(d)
	var setz: Button = _knopf(self, "Setzen", _knopf_beschriftung(), Vector2(0, _texte.knopf_h),
			_weg.knopf() != KommandoWeg.Knopf.FREI)
	setz.pressed.connect(func() -> void: setzen(_uhr.call()))


func _feld(d: Daten) -> void:
	var feld: VBoxContainer = VBoxContainer.new()
	feld.name = "Feld"
	add_child(feld)
	var zeile: HBoxContainer = HBoxContainer.new()
	zeile.name = "Zaehler"
	zeile.add_theme_constant_override(&"separation", _werte.abstand)
	feld.add_child(zeile)
	var seite: Vector2 = Vector2(_texte.tipp_min, _texte.tipp_min)
	_knopf(zeile, "Minus", _texte.f("minus"), seite, minus_gesperrt()).pressed.connect(minus)
	var anzeige: String = _texte.f("anzeige_eins" if d.aktuell == 1 else "anzeige", {"aktuell": d.aktuell})
	if gewaehlt():
		anzeige = _texte.f("anzeige_wahl", {"aktuell": d.aktuell, "ziel": ziel()})
	elif d.bedarf != d.aktuell:
		anzeige = _texte.f("bedarf", {"n": d.bedarf})
	var a: Label = _label(zeile, "Anzeige", anzeige, _werte.groesse_satz, _werte.schrift)
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_knopf(zeile, "Plus", _texte.f("plus"), seite, plus_gesperrt()).pressed.connect(plus)
	_knopf(zeile, "Bedarf", _texte.f("auf_bedarf"), Vector2(_texte.bedarf_breite, _texte.tipp_min),
			auf_bedarf_gesperrt()).pressed.connect(auf_bedarf)
	var grund: String = grund_text()
	if not grund.is_empty():
		_label(feld, "Grund", grund, _werte.groesse_satz, _werte.schrift)
	if gewaehlt() and not d.vorschau.is_empty():
		_label(feld, "Vorschau", d.vorschau, _werte.groesse_klein, _werte.schrift_leise)
	if gewaehlt() and not _prognose_text.is_empty():
		_label(feld, "Prognose", _prognose_text, _werte.groesse_klein, _werte.schrift)


func _knopf_beschriftung() -> String:
	var ersatz: String = _weg.knopf_text()
	return ersatz if not ersatz.is_empty() else _texte.f("setzen")


func _knopf(eltern: Node, knoten: String, text: String, mindest: Vector2, gesperrt: bool) -> Button:
	var b: Button = Button.new()
	b.name = knoten
	b.text = text
	b.custom_minimum_size = mindest
	b.disabled = gesperrt
	if gesperrt:
		b.modulate.a = GESPERRT_ALPHA
	b.add_theme_font_size_override(&"font_size", _werte.groesse_satz)
	eltern.add_child(b)
	return b


func _label(eltern: Node, knoten: String, text: String, groesse: int, farbe: Color) -> Label:
	var l: Label = Label.new()
	l.name = knoten
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", farbe)
	eltern.add_child(l)
	return l
