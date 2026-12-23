## Abrechnungsbogen (EO Story 014; GDD Entscheidungs-Oberfläche Regeln 4, 8, 18, 22; Wirtschaft UI Requirements,
## AC-48, AC-51, AC-52, AC-56; ADR-0007 §1, §2; TR-oberflaeche-006).
##
## Inhalt nur aus der Lesesicht von Wirtschaft ([WirtschaftLesesicht]) und der Besuchsgrenze von 16 (`kasse_neu_ab`):
## Kasse sofort ohne Hochzählen, Saldo seit dem letzten Besuch, nächster Stichtag, Posten der zuletzt abgerechneten
## Periode, Verlauf der gehaltenen Perioden, Dispo-Band im Kopf (Regel 22), Einträge „Investieren“, „Kredit“ und
## „Tilgen“ (nur bei offener Schuld). In der Folge trägt die Knopfzeile nur „Weiter“ ([method Oberflaeche.folge_weiter]);
## aus dem Kontor (Ebene 2) gibt es keine Knopfzeile. Beträge ganz ohne Nachkommastellen, gerundet mit `rund_div`
## (Halbe von null weg), mit echtem Minuszeichen. Keine Farbe für Gewinn oder Verlust, kein Zinnober. Wortlaute, Maße
## und Farben aus `assets/data/darstellung/abrechnungsbogen.json`; die Hausfarbe nur über `identitaet_lesen().hausfarbe_hex`.
class_name Abrechnungsbogen
extends VBoxContainer

## Ein Eintrag wurde getippt ([constant EINTRAG_INVESTIEREN], [constant EINTRAG_KREDIT], [constant EINTRAG_TILGEN]).
signal eintrag_getippt(eintrag: StringName)

## Eintrag: Investieren-Blatt.
const EINTRAG_INVESTIEREN: StringName = &"investieren"
## Eintrag: Kredit-Sheet.
const EINTRAG_KREDIT: StringName = &"kredit"
## Eintrag: Tilgen-Sheet (nur bei offener Schuld).
const EINTRAG_TILGEN: StringName = &"tilgen"


## Wortlaute, Maße und Farben von Bogen und Kontor. [method aus_text] liefert `null`, wenn ein Feld fehlt oder ungültig
## ist (kein stiller Ersatz).
class Werte:
	extends RefCounted

	## Pfad der Werte-Datei.
	const DATEI: String = "res://assets/data/darstellung/abrechnungsbogen.json"
	## Pflichtschlüssel unter `texte`.
	const TEXTE: Array[String] = ["titel_bogen", "titel_kontor", "kasse", "saldo", "stichtag", "erloese", "betrieb",
			"betrieb_mehr", "zinsen", "tilgung", "schuld", "dispo", "dispo_grund", "reicht", "fehlen", "weiter",
			"abrechnung", "logbuch", "investieren", "grundsaetze", "kredit", "tilgen", "darstellung", "einstieg",
			"spielstand"]
	const _MASSE: Array[String] = ["eintrag_h", "lesezeile_h", "verlauf_h", "balken_b", "knopf_h", "band_luecke"]

	## Teiler von Rohzahl zu ganzem Geld (Wirtschaft `skala`).
	var geld_skala: int = 0
	## Ortszeit der Uhrzeit des Stichtags; der Host setzt sie, ohne ihn gilt Weltzeit.
	var ortszeit: Ortszeit = Ortszeit.new()
	## Sekunden je Tag für die Uhrzeit des Stichtags.
	var tag_s: int = 0
	## Trenner je drei Stellen.
	var tausender_trenner: String = ""
	## Echtes Minuszeichen.
	var minus: String = ""
	## Vorzeichen positiver Salden.
	var plus: String = ""
	## Höhe eines Listeneintrags in dp.
	var eintrag_h: float = 0.0
	## Höhe einer Lesezeile in dp.
	var lesezeile_h: float = 0.0
	## Höhe des Knopfs „Weiter“ in dp.
	var knopf_h: float = 0.0
	## Höhe des Periodenverlaufs in dp.
	var verlauf_h: float = 0.0
	## Breite eines Balkens in dp.
	var balken_b: float = 0.0
	## Abstand der Balken in dp.
	var balken_luecke: float = 0.0
	## Abstand in dp im Dispo-Band.
	var band_luecke: float = 0.0
	## Petrol (Text und Balken auf dem Bogen, Fläche des Kontors).
	var petrol: Color = Color.BLACK
	## Knochenweiß (Fläche des Bogens, Text des Kontors).
	var knochenweiss: Color = Color.WHITE
	## Wortlaute nach Schlüssel.
	var texte: Dictionary[String, String] = {}

	## Liest [param roh]; `null` bei ungültigem Inhalt.
	static func aus_text(roh: String) -> Werte:
		var daten: Variant = JSON.parse_string(roh)
		if not (daten is Dictionary):
			return null
		var d: Dictionary = daten
		var w := Werte.new()
		if not _ganz(d.get("geld_skala")) or int(d["geld_skala"]) <= 0:
			return null
		if not _ganz(d.get("tag_s")) or int(d["tag_s"]) <= 0:
			return null
		w.geld_skala = int(d["geld_skala"])
		w.tag_s = int(d["tag_s"])
		for feld: String in _MASSE:
			if not (d.get(feld) is float or d.get(feld) is int) or float(d[feld]) <= 0.0:
				return null
		if not (d.get("balken_luecke") is float or d.get("balken_luecke") is int) or float(d["balken_luecke"]) < 0.0:
			return null
		w.eintrag_h = float(d["eintrag_h"])
		w.lesezeile_h = float(d["lesezeile_h"])
		w.knopf_h = float(d["knopf_h"])
		w.verlauf_h = float(d["verlauf_h"])
		w.balken_b = float(d["balken_b"])
		w.balken_luecke = float(d["balken_luecke"])
		w.band_luecke = float(d["band_luecke"])
		for feld: String in ["tausender_trenner", "minus", "plus"]:
			if not (d.get(feld) is String):
				return null
		w.tausender_trenner = d["tausender_trenner"]
		w.minus = d["minus"]
		w.plus = d["plus"]
		if not (d.get("farben") is Dictionary):
			return null
		var f: Dictionary = d["farben"]
		for feld: String in ["petrol", "knochenweiss"]:
			if not (f.get(feld) is String) or not Color.html_is_valid(f[feld]):
				return null
		w.petrol = Color.html(f["petrol"])
		w.knochenweiss = Color.html(f["knochenweiss"])
		if not (d.get("texte") is Dictionary):
			return null
		var t: Dictionary = d["texte"]
		for k: String in TEXTE:
			if not (t.get(k) is String) or (t[k] as String).is_empty():
				return null
			w.texte[k] = t[k]
		return w

	## Wortlaut [param schluessel] mit Platzhaltern [param werte].
	func f(schluessel: String, werte: Dictionary = {}) -> String:
		return texte[schluessel].format(werte)

	static func _ganz(v: Variant) -> bool:
		return v is int or (v is float and float(v) == floorf(float(v)))


## Inhalt des Bogens als Lesezeilen und Einträge, rein aus Lesesicht und Besuchsgrenze gerechnet.
class Inhalt:
	extends RefCounted

	## Kasse, sofort der Endwert (kein Hochzählen).
	var kasse: String = ""
	## Saldo seit dem letzten Besuch; leer, wenn `kasse_neu_ab` fehlt (Wirtschaft UI Requirements).
	var saldo: String = ""
	## Nächster Stichtag als Uhrzeit.
	var stichtag: String = ""
	## Posten der zuletzt abgerechneten Periode: Erlöse, Betrieb, Zinsen, Tilgung, offene Schuld.
	var posten: PackedStringArray = PackedStringArray()
	## Ergebnis je gehaltener Periode in Rohzahlen, älteste zuerst (Erlöse − Betrieb − Zinsen).
	var verlauf: Array[int] = []
	## Ob das Dispo-Band steht (Kasse unter null, Regel 22).
	var dispo: bool = false
	## Satz des Dispo-Bands; leer ohne.
	var dispo_satz: String = ""
	## Einträge unter `daumen_oben` in Reihenfolge.
	var eintraege: Array[StringName] = []
	## Unterzeile je Eintrag; fehlt ohne.
	var unterzeilen: Dictionary[StringName, String] = {}


## Rechnet den Inhalt für [param besitzer] aus [param ls]. [param kasse_neu_ab] ist die Kasse an der Besuchsgrenze
## `neu_ab_s` (Lesung von 16) oder `null`, wenn sie fehlt; dann entfällt der Saldo.
static func inhalt(ls: WirtschaftLesesicht, besitzer: int, kasse_neu_ab: Variant, werte: Werte) -> Inhalt:
	var i := Inhalt.new()
	var kasse: int = ls.kasse_von(besitzer)
	i.kasse = werte.f("kasse", {"betrag": betrag(kasse, werte)})
	if kasse_neu_ab is int:
		i.saldo = werte.f("saldo", {"betrag": betrag(kasse - int(kasse_neu_ab), werte, true)})
	i.stichtag = werte.f("stichtag", {"zeit": uhrzeit(ls.naechster_stichtag_s, werte)})
	var perioden: Dictionary[int, Dictionary] = _perioden(ls, besitzer)
	var nummern: Array = perioden.keys()
	nummern.sort()
	var letzte: Dictionary = perioden[nummern.back()] if not nummern.is_empty() else {}
	var schiffe: int = 0
	for n: int in ls.flotte.values():
		schiffe += n
	i.posten.append(werte.f("erloese", {"betrag": betrag(letzte.get(HauptbuchZeile.Art.ERLOES, 0), werte),
			"teu": letzte.get(&"teu", 0)}))
	i.posten.append(werte.f("betrieb" if schiffe == 1 else "betrieb_mehr",
			{"betrag": betrag(letzte.get(HauptbuchZeile.Art.BETRIEB, 0), werte), "schiffe": schiffe}))
	i.posten.append(werte.f("zinsen", {"betrag": betrag(letzte.get(HauptbuchZeile.Art.ZINS, 0), werte)}))
	i.posten.append(werte.f("tilgung", {"betrag": betrag(letzte.get(HauptbuchZeile.Art.TILGUNG, 0), werte)}))
	var schuld: int = ls.schuld_von(besitzer)
	i.posten.append(werte.f("schuld", {"betrag": betrag(schuld, werte)}))
	for n: int in nummern:
		var p: Dictionary = perioden[n]
		i.verlauf.append(int(p.get(HauptbuchZeile.Art.ERLOES, 0)) - int(p.get(HauptbuchZeile.Art.BETRIEB, 0))
				- int(p.get(HauptbuchZeile.Art.ZINS, 0)))
	i.dispo = kasse < 0
	i.dispo_satz = werte.f("dispo") if i.dispo else ""
	i.eintraege = [EINTRAG_INVESTIEREN, EINTRAG_KREDIT]
	if schuld > 0:
		i.eintraege.append(EINTRAG_TILGEN)
	if i.dispo:
		i.unterzeilen[EINTRAG_INVESTIEREN] = werte.f("dispo_grund")
	return i


## Hülle im Sheet-Stapel: [param in_folge] mit Knopfzeile „Weiter“ (Ebene 1), sonst ohne Knopfzeile (Ebene 2 aus dem
## Kontor, „‹ Zurück“ setzt der Stapel).
static func huelle(i: Inhalt, in_folge: bool, werte: Werte) -> Sheet:
	var h := Sheet.new(Oberflaeche.ABRECHNUNGSBOGEN)
	var zeilen: int = 3 + i.posten.size() + (1 if i.dispo else 0) + (0 if i.saldo.is_empty() else 1)
	var kopf := PackedFloat64Array()
	for _z: int in zeilen:
		kopf.append(werte.lesezeile_h)
	kopf.append(werte.verlauf_h)
	h.kopf_lesezeilen = kopf
	for _e: StringName in i.eintraege:
		h.liste_eintraege.append(werte.eintrag_h)
	h.mit_knopfzeile = in_folge
	h.knoepfe = 1 if in_folge else 0
	return h


## Betrag der Rohzahl [param roh] als ganzes Geld: `rund_div(roh, skala)` (Halbe von null weg), Trenner je drei Stellen,
## echtes Minuszeichen; [param mit_plus] setzt bei positiven Werten das Plus davor (Saldo).
static func betrag(roh: int, werte: Werte, mit_plus: bool = false) -> String:
	var wert: int = StufenChips.anzeige(roh, werte.geld_skala)
	var text: String = StufenChips.betrag_text(absi(roh), werte.geld_skala, werte.tausender_trenner)
	if wert < 0:
		return werte.minus + text
	if mit_plus and wert > 0:
		return werte.plus + text
	return text


## Uhrzeit `hh:mm` der Ortszeit zur Spielsekunde [param s].
static func uhrzeit(s: int, werte: Werte) -> String:
	var im_tag: int = posmod(werte.ortszeit.lokal(s), werte.tag_s)
	return "%02d:%02d" % [im_tag / 3600, (im_tag / 60) % 60]


## Deckung am Kaufziel (IV5): `text` „reicht“ oder „fehlen N“ für die Unterzeile, `gedimmt` bei fehlender Deckung.
## [param kasse] und [param kaufpreis] als Rohzahlen aus der Lesesicht und den Regeldaten.
static func kaufziel(kasse: int, kaufpreis: int, werte: Werte) -> Dictionary:
	if kasse >= kaufpreis:
		return {"text": werte.f("reicht"), "gedimmt": false}
	return {"text": werte.f("fehlen", {"betrag": betrag(kaufpreis - kasse, werte)}), "gedimmt": true}


static func _perioden(ls: WirtschaftLesesicht, besitzer: int) -> Dictionary[int, Dictionary]:
	var aus: Dictionary[int, Dictionary] = {}
	for z: HauptbuchZeile in ls.hauptbuch:
		if z.besitzer != besitzer:
			continue
		if not aus.has(z.periodennummer):
			aus[z.periodennummer] = {}
		var p: Dictionary = aus[z.periodennummer]
		p[z.art] = int(p.get(z.art, 0)) + z.betrag
		if z.art == HauptbuchZeile.Art.ERLOES:
			p[&"teu"] = int(p.get(&"teu", 0)) + z.teu
	return aus


## Periodenverlauf: positive Perioden als gefüllte Petrol-Balken nach oben, negative als Umriss nach unten, auf der
## Mittellinie (Wirtschaft AC-48). Zeichnet mit `draw_rect` (Compatibility-Renderer).
class Verlauf:
	extends Control

	var _werte: Array[int] = []
	var _farbe: Color = Color.BLACK
	var _b: float = 0.0
	var _luecke: float = 0.0

	## Setzt die Ergebnisse [param werte] (Rohzahlen), Farbe und Balkenmaße.
	func setzen(werte: Array[int], farbe: Color, balken_b: float, luecke: float, h: float) -> void:
		_werte = werte
		_farbe = farbe
		_b = balken_b
		_luecke = luecke
		custom_minimum_size = Vector2(0.0, h)
		queue_redraw()

	## Rechtecke der Balken und ob sie gefüllt sind (`rect`, `gefuellt`), für Zeichnen und Tests.
	func balken(h: float) -> Array[Dictionary]:
		var aus: Array[Dictionary] = []
		var groesste: int = 1
		for w: int in _werte:
			groesste = maxi(groesste, absi(w))
		var mitte: float = h / 2.0
		for k: int in _werte.size():
			var w: int = _werte[k]
			var hoehe: float = mitte * float(absi(w)) / float(groesste)
			var x: float = float(k) * (_b + _luecke)
			var r := Rect2(x, mitte - hoehe, _b, hoehe) if w >= 0 else Rect2(x, mitte, _b, hoehe)
			aus.append({"rect": r, "gefuellt": w >= 0})
		return aus

	func _draw() -> void:
		for e: Dictionary in balken(size.y):
			draw_rect(e["rect"], _farbe, e["gefuellt"], -1.0 if e["gefuellt"] else 1.0)


var _inhalt: Inhalt = null
var _werte: Werte = null
var _in_folge: bool = false
var _weiter: Callable = Callable()
var _knoepfe: Dictionary[StringName, Button] = {}
var _band: EoDispoBand = null
var _weiter_knopf: Button = null
var _verlauf: Verlauf = null
var _kopf_farbe: Color = Color.BLACK


## Richtet den Bogen ein: [param i] aus [method inhalt], [param in_folge] (Knopfzeile „Weiter“), [param hausfarbe_hex]
## aus `identitaet_lesen().hausfarbe_hex` für die Kennung im Kopf, [param weiter] `func() -> void` (in der Folge
## [method Oberflaeche.folge_weiter]).
func einrichten(i: Inhalt, werte: Werte, in_folge: bool, hausfarbe_hex: String, weiter: Callable) -> void:
	_inhalt = i
	_werte = werte
	_in_folge = in_folge
	_weiter = weiter
	_kopf_farbe = Color.html(hausfarbe_hex) if Color.html_is_valid(hausfarbe_hex) else werte.petrol
	_aufbauen()


## Tipp auf „Weiter“; ohne Knopfzeile wirkungslos.
func weiter_tippen() -> void:
	if _in_folge and _weiter.is_valid():
		_weiter.call()


## Tipp auf [param eintrag]; meldet [signal eintrag_getippt].
func tippen(eintrag: StringName) -> void:
	if _knoepfe.has(eintrag):
		eintrag_getippt.emit(eintrag)


## Der Knopf „Weiter“; `null` ohne Knopfzeile.
func weiter_knopf() -> Button:
	return _weiter_knopf


## Der Knopf des Eintrags [param eintrag]; `null`, wenn er fehlt.
func knopf(eintrag: StringName) -> Button:
	return _knoepfe.get(eintrag)


## Der Inhalt.
func inhalt_lesen() -> Inhalt:
	return _inhalt


## Farbe der Hausfarben-Kennung im Kopf.
func kopf_farbe() -> Color:
	return _kopf_farbe


## Das Dispo-Band; `null` ohne.
func band() -> EoDispoBand:
	return _band


## Der Periodenverlauf.
func verlauf() -> Verlauf:
	return _verlauf


func _aufbauen() -> void:
	for k: Node in get_children():
		remove_child(k)
		k.queue_free()
	_knoepfe.clear()
	_weiter_knopf = null
	_band = null
	var kennung := ColorRect.new()
	kennung.color = _kopf_farbe
	kennung.custom_minimum_size = Vector2(0.0, _werte.lesezeile_h / 3.0)
	add_child(kennung)
	_zeile(self, _werte.f("titel_bogen"))
	get_child(-1).name = EoEbenenKopf.TITEL
	# Kennung, Titel und „Weiter“ stehen fest; Zeilen, Verlauf und Einträge scrollen, wenn sie nicht ins Bild passen.
	var rolle := RollBereich.new()
	add_child(rolle)
	var spalte: VBoxContainer = rolle.inhalt()
	if _inhalt.dispo:
		_band = EoDispoBand.new(_inhalt.dispo_satz, _werte.petrol, _werte.band_luecke)
		spalte.add_child(_band)
	_zeile(spalte, _inhalt.kasse)
	if not _inhalt.saldo.is_empty():
		_zeile(spalte, _inhalt.saldo)
	_zeile(spalte, _inhalt.stichtag)
	for p: String in _inhalt.posten:
		_zeile(spalte, p)
	_verlauf = Verlauf.new()
	_verlauf.setzen(_inhalt.verlauf, _werte.petrol, _werte.balken_b, _werte.balken_luecke, _werte.verlauf_h)
	spalte.add_child(_verlauf)
	for e: StringName in _inhalt.eintraege:
		var b := Button.new()
		b.text = _werte.f(String(e))
		if _inhalt.unterzeilen.has(e):
			b.text += "\n" + _inhalt.unterzeilen[e]
		b.custom_minimum_size = Vector2(0.0, _werte.eintrag_h)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.pressed.connect(tippen.bind(e))
		spalte.add_child(b)
		_knoepfe[e] = b
	if _in_folge:
		_weiter_knopf = Button.new()
		_weiter_knopf.text = _werte.f("weiter")
		_weiter_knopf.custom_minimum_size.y = _werte.knopf_h
		_weiter_knopf.pressed.connect(weiter_tippen)
		add_child(_weiter_knopf)


func _zeile(spalte: VBoxContainer, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override(&"font_color", _werte.petrol)
	spalte.add_child(l)
