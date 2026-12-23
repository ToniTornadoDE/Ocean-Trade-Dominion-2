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
			"spielstand", "kopf_stichtag", "kopf_stichtage", "zeile_kasse", "zeile_stichtag", "verlauf", "frei", "offen",
			"zurueck", "pfeil", "scrollt", "neuigkeiten", "neuigkeiten_version", "neuigkeiten_datum",
			"neuigkeiten_behoben"]
	const _MASSE: Array[String] = ["eintrag_h", "lesezeile_h", "verlauf_h", "balken_b", "knopf_h", "band_luecke",
			"kopf_h", "kennung_b", "kopf_einzug", "kopf_luecke", "zeilen_rand", "nulllinie", "halbfett", "leise_alpha",
			"schrift_kasse", "schrift_titel", "schrift_zeile", "schrift_feld"]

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
	## Höhe des Petrol-Kopfs in dp (UX `kontor.md`, Bogen-Kopf).
	var kopf_h: float = 0.0
	## Breite der Hausfarben-Kennung am linken Rand des Kopfs in dp.
	var kennung_b: float = 0.0
	## Abstand von der Kennung zum Titel in dp.
	var kopf_einzug: float = 0.0
	## Abstand der Teile im Kopf in dp.
	var kopf_luecke: float = 0.0
	## Abstand zwischen Kopf und erster Zeile in dp.
	var zeilen_rand: float = 0.0
	## Dicke der Nulllinie im Verlauf in dp.
	var nulllinie: float = 0.0
	## Verdickung der halbfetten Schrift ([member FontVariation.variation_embolden]).
	var halbfett: float = 0.0
	## Deckkraft leiser Texte (nächster Stichtag, Unterzeilen).
	var leise_alpha: float = 0.0
	## Schriftgröße der Zeile Kasse in dp.
	var schrift_kasse: int = 0
	## Schriftgröße des Titels im Kopf in dp.
	var schrift_titel: int = 0
	## Schriftgröße der übrigen Zeilen in dp.
	var schrift_zeile: int = 0
	## Schriftgröße der Überschriften in „Was ist neu“ in dp.
	var schrift_feld: int = 0
	## Farbe der Kennung ohne Hausfarbe aus der Lesesicht (Minze, Control Manifest).
	var kennung_ersatz: Color = Color.WHITE
	## Knochen-Zwei: Fläche gedrückter Knöpfe und Einträge.
	var knochen_zwei: Color = Color.WHITE
	## Küstenlinie: Nulllinie des Verlaufs.
	var kueste: Color = Color.WHITE
	## Petrol (Text und Balken auf dem Bogen, Fläche des Kontors).
	var petrol: Color = Color.BLACK
	## Knochenweiß (Fläche des Bogens, Text des Kontors).
	var knochenweiss: Color = Color.WHITE
	## Wortlaute nach Schlüssel.
	var texte: Dictionary[String, String] = {}
	## Monatsnamen ab Januar.
	var monate: PackedStringArray = PackedStringArray()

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
			w.set(feld, d[feld])
		if not (d.get("balken_luecke") is float or d.get("balken_luecke") is int) or float(d["balken_luecke"]) < 0.0:
			return null
		w.balken_luecke = float(d["balken_luecke"])
		for feld: String in ["tausender_trenner", "minus", "plus"]:
			if not (d.get(feld) is String):
				return null
		w.tausender_trenner = d["tausender_trenner"]
		w.minus = d["minus"]
		w.plus = d["plus"]
		if not (d.get("farben") is Dictionary):
			return null
		var f: Dictionary = d["farben"]
		for feld: String in ["petrol", "knochenweiss", "kennung_ersatz", "knochen_zwei", "kueste"]:
			if not (f.get(feld) is String) or not Color.html_is_valid(f[feld]):
				return null
		w.petrol = Color.html(f["petrol"])
		w.knochenweiss = Color.html(f["knochenweiss"])
		w.kennung_ersatz = Color.html(f["kennung_ersatz"])
		w.knochen_zwei = Color.html(f["knochen_zwei"])
		w.kueste = Color.html(f["kueste"])
		if not (d.get("texte") is Dictionary):
			return null
		var t: Dictionary = d["texte"]
		for k: String in TEXTE:
			if not (t.get(k) is String) or (t[k] as String).is_empty():
				return null
			w.texte[k] = t[k]
		var monate_roh: Variant = d.get("monate")
		if not monate_roh is Array or (monate_roh as Array).size() != 12 \
				or not (monate_roh as Array).all(func(m: Variant) -> bool: return m is String and m != ""):
			return null
		w.monate = PackedStringArray(monate_roh as Array)
		return w

	## Wortlaut [param schluessel] mit Platzhaltern [param werte].
	func f(schluessel: String, werte: Dictionary = {}) -> String:
		return texte[schluessel].format(werte)

	static func _ganz(v: Variant) -> bool:
		return v is int or (v is float and float(v) == floorf(float(v)))


## Eine Zeile des Bogens: Name links, Wert rechtsbündig.
class Zeile:
	extends RefCounted

	## Name der Zeile.
	var name: String = ""
	## Betrag oder Uhrzeit.
	var wert: String = ""

	func _init(name_wert: String = "", wert_wert: String = "") -> void:
		name = name_wert
		wert = wert_wert


## Inhalt des Bogens als Lesezeilen und Einträge, rein aus Lesesicht und Besuchsgrenze gerechnet.
class Inhalt:
	extends RefCounted

	## Kasse, sofort der Endwert (kein Hochzählen).
	var kasse: Zeile = null
	## Saldo seit dem letzten Besuch; `null`, wenn `kasse_neu_ab` fehlt (Wirtschaft UI Requirements).
	var saldo: Zeile = null
	## Nächster Stichtag als Uhrzeit.
	var stichtag: Zeile = null
	## Letzter Stichtag rechts im Kopf, bei mehreren seit dem letzten Besuch mit ihrer Zahl; leer vor dem ersten.
	var kopf_stichtag: String = ""
	## Posten der zuletzt abgerechneten Periode: Erlöse, Betrieb, Zinsen, Tilgung, offene Schuld.
	var posten: Array[Zeile] = []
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
## `neu_ab_s` (Lesung von 16) oder `null`, wenn sie fehlt; dann entfällt der Saldo. [param stichtage] ist die Zahl der
## Stichtage seit `neu_ab_s`; ab 2 nennt sie der Kopf.
static func inhalt(ls: WirtschaftLesesicht, besitzer: int, kasse_neu_ab: Variant, werte: Werte,
		stichtage: int = 0) -> Inhalt:
	var i := Inhalt.new()
	var kasse: int = ls.kasse_von(besitzer)
	i.kasse = Zeile.new(werte.f("zeile_kasse"), betrag(kasse, werte))
	if kasse_neu_ab is int:
		i.saldo = Zeile.new(werte.f("saldo"), betrag(kasse - int(kasse_neu_ab), werte, true))
	i.stichtag = Zeile.new(werte.f("zeile_stichtag"), uhrzeit(ls.naechster_stichtag_s, werte))
	var perioden: Dictionary[int, Dictionary] = _perioden(ls, besitzer)
	var nummern: Array = perioden.keys()
	nummern.sort()
	var letzte: Dictionary = perioden[nummern.back()] if not nummern.is_empty() else {}
	var schiffe: int = 0
	for n: int in ls.flotte.values():
		schiffe += n
	if not perioden.is_empty():
		var zuletzt: String = uhrzeit(ls.naechster_stichtag_s - WirtschaftFormeln.STICHTAG_ABSTAND_S, werte)
		i.kopf_stichtag = werte.f("kopf_stichtage" if stichtage > 1 else "kopf_stichtag", {"zeit": zuletzt, "n": stichtage})
	i.posten.append(Zeile.new(werte.f("erloese", {"teu": letzte.get(&"teu", 0)}),
			betrag(letzte.get(HauptbuchZeile.Art.ERLOES, 0), werte)))
	i.posten.append(Zeile.new(werte.f("betrieb" if schiffe == 1 else "betrieb_mehr", {"schiffe": schiffe}),
			betrag(letzte.get(HauptbuchZeile.Art.BETRIEB, 0), werte)))
	i.posten.append(Zeile.new(werte.f("zinsen"), betrag(letzte.get(HauptbuchZeile.Art.ZINS, 0), werte)))
	i.posten.append(Zeile.new(werte.f("tilgung"), betrag(letzte.get(HauptbuchZeile.Art.TILGUNG, 0), werte)))
	var schuld: int = ls.schuld_von(besitzer)
	i.posten.append(Zeile.new(werte.f("schuld"), betrag(schuld, werte)))
	for n: int in nummern:
		var p: Dictionary = perioden[n]
		i.verlauf.append(int(p.get(HauptbuchZeile.Art.ERLOES, 0)) - int(p.get(HauptbuchZeile.Art.BETRIEB, 0))
				- int(p.get(HauptbuchZeile.Art.ZINS, 0)))
	i.dispo = kasse < 0
	i.dispo_satz = werte.f("dispo") if i.dispo else ""
	i.eintraege = [EINTRAG_INVESTIEREN, EINTRAG_KREDIT]
	if schuld > 0:
		i.eintraege.append(EINTRAG_TILGEN)
		i.unterzeilen[EINTRAG_TILGEN] = werte.f("offen", {"betrag": betrag(schuld, werte)})
	i.unterzeilen[EINTRAG_KREDIT] = werte.f("frei",
			{"betrag": betrag(maxi(ls.rahmen_von(besitzer) - schuld, 0), werte)})
	if i.dispo:
		i.unterzeilen[EINTRAG_INVESTIEREN] = werte.f("dispo_grund")
	return i


## Hülle im Sheet-Stapel mit fester Oberkante `bogen_oben`: [param in_folge] mit Knopfzeile „Weiter“ (Ebene 1), sonst
## ohne Knopfzeile (Ebene 2 aus dem Kontor).
static func huelle(i: Inhalt, in_folge: bool, werte: Werte) -> Sheet:
	var h := Sheet.new(Oberflaeche.ABRECHNUNGSBOGEN)
	var zeilen: int = 3 + i.posten.size() + (1 if i.dispo else 0) + (0 if i.saldo == null else 1)
	var kopf := PackedFloat64Array()
	for _z: int in zeilen:
		kopf.append(werte.lesezeile_h)
	kopf.append(werte.verlauf_h)
	h.kopf_lesezeilen = kopf
	h.oben_fest = true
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
	var _linie: float = 0.0
	var _linie_farbe: Color = Color.BLACK

	## Setzt die Ergebnisse [param werte] (Rohzahlen), Farbe, Balkenmaße sowie Dicke [param linie] und Farbe
	## [param linie_farbe] der Nulllinie.
	func setzen(werte: Array[int], farbe: Color, balken_b: float, luecke: float, h: float,
			linie: float = 1.0, linie_farbe: Color = Color.BLACK) -> void:
		_linie = linie
		_linie_farbe = linie_farbe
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
		draw_line(Vector2(0.0, size.y / 2.0), Vector2(size.x, size.y / 2.0), _linie_farbe, _linie)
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
var _kopf: PanelContainer = null
# Stichtag rechts im Kopf; fehlt darunter der Platz, eine Lesezeile in [member _spalte] hinter dem nächsten Stichtag.
var _stichtag: Label = null
var _spalte: VBoxContainer = null
var _stichtag_platz: int = 0
# Gesamthöhe (`x`) und Höhe unter `daumen_oben` (`y`) in dp; null vor [method lage_setzen].
var _lage: Vector2 = Vector2.ZERO
var _rand: float = 0.0
var _oben: Control = null
var _rolle: RollBereich = null
var _liste: RollBereich = null
var _zurueck_knopf: Button = null
var _zurueck: Callable = Callable()
# Container mit dem Seitenrand der Oberfläche; der Kopf reicht ohne Rand über die ganze Breite.
var _raender: Array[MarginContainer] = []


## Richtet den Bogen ein: [param i] aus [method inhalt], [param in_folge] (Knopfzeile „Weiter“), [param hausfarbe_hex]
## aus `identitaet_lesen().hausfarbe_hex` für die Kennung im Kopf, [param weiter] `func() -> void` (in der Folge
## [method Oberflaeche.folge_weiter]). [param zurueck] `func() -> void` setzt „‹ Zurück“ in den Kopf (Ebene 2).
func einrichten(i: Inhalt, werte: Werte, in_folge: bool, hausfarbe_hex: String, weiter: Callable,
		zurueck: Callable = Callable()) -> void:
	_zurueck = zurueck
	_inhalt = i
	_werte = werte
	_in_folge = in_folge
	_weiter = weiter
	_kopf_farbe = Color.html(hausfarbe_hex) if Color.html_is_valid(hausfarbe_hex) else werte.kennung_ersatz
	_aufbauen()


## Tipp auf „Weiter“; ohne Knopfzeile wirkungslos.
func weiter_tippen() -> void:
	if _in_folge and _weiter.is_valid():
		_weiter.call()


## Tipp auf [param eintrag]; meldet [signal eintrag_getippt].
func tippen(eintrag: StringName) -> void:
	if _knoepfe.has(eintrag):
		eintrag_getippt.emit(eintrag)


## Verteilt die Höhe [param gesamt] in dp: Kopf und Zeilen reichen bis `daumen_oben`, darunter liegen auf [param daumen]
## dp die Einträge und unten „Weiter“. [param rand] ist der Seitenrand der Inhalte.
func lage_setzen(gesamt: float, daumen: float, rand: float) -> void:
	_lage = Vector2(gesamt, daumen)
	for m: MarginContainer in _raender:
		m.add_theme_constant_override(&"margin_left", int(rand))
		m.add_theme_constant_override(&"margin_right", int(rand))
	(_kopf.get_theme_stylebox(&"panel") as StyleBoxFlat).content_margin_right = rand
	_rand = rand
	_rollrand_setzen()
	_lage_anwenden()


func _lage_anwenden() -> void:
	if _lage == Vector2.ZERO or _liste == null:
		return
	custom_minimum_size.y = _lage.x
	var oben_h: float = maxf(_lage.x - _kopf.get_combined_minimum_size().y - _lage.y, 0.0)
	if _stichtag.get_parent() != _spalte and oben_h < _lesbar_mindestens():
		_stichtag_scrollen()
		oben_h = maxf(_lage.x - _kopf.get_combined_minimum_size().y - _lage.y, 0.0)
	_oben.custom_minimum_size.y = oben_h
	_rolle.deckel = oben_h
	var weiter_h: float = _weiter_knopf.get_combined_minimum_size().y + _werte.band_luecke if _weiter_knopf != null else 0.0
	_liste.deckel = maxf(_lage.y - weiter_h, _werte.eintrag_h)


# Höhe, die unter dem Kopf mindestens frei sein soll: die Kasse und drei Zeilen in der geltenden Textgröße.
func _lesbar_mindestens() -> float:
	var schrift: Font = get_theme_default_font()
	return _werte.zeilen_rand + maxf(schrift.get_height(_werte.schrift_kasse), _werte.lesezeile_h) \
			+ 3.0 * maxf(schrift.get_height(_werte.schrift_zeile), _werte.lesezeile_h)


# Bei großer Schrift auf kleinem Bild (Regel 25) steht nur der Titel fest. Der Stichtag scrollt als Lesezeile mit, und der
# Hinweis „scrollt“ entfällt, weil er eine der wenigen Zeilen verdeckt; der Scrollbalken zeigt den Rest. Bis zum nächsten
# Aufbau bleibt es dabei.
func _stichtag_scrollen() -> void:
	_stichtag.get_parent().remove_child(_stichtag)
	_stichtag.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_stichtag.add_theme_color_override(&"font_color", _werte.petrol)
	_spalte.add_child(_stichtag)
	_spalte.move_child(_stichtag, _stichtag_platz)
	_stichtag.visible = not _stichtag.text.is_empty()
	_rolle.rest_text = Callable()


# Der Scrollbalken der Zeilen liegt im Seitenrand, damit die Beträge mit Stichtag und Pfeilen fluchten.
func _rollrand_setzen() -> void:
	var leiste: VScrollBar = _rolle.get_v_scroll_bar()
	var breite: float = leiste.get_combined_minimum_size().x if leiste.visible else 0.0
	_raender[0].add_theme_constant_override(&"margin_right", int(maxf(_rand - breite, 0.0)))


## Der Petrol-Kopf mit Kennung, Titel und Stichtag.
func kopf() -> Control:
	return _kopf


## Der scrollende Bereich der Zeilen und des Verlaufs.
func zeilen() -> RollBereich:
	return _rolle


## Der scrollende Bereich der Einträge unter `daumen_oben`.
func liste() -> RollBereich:
	return _liste


## Der Knopf „‹ Zurück“ im Kopf; `null` auf Ebene 1.
func zurueck_knopf() -> Button:
	return _zurueck_knopf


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
	_raender.clear()
	_weiter_knopf = null
	_zurueck_knopf = null
	_band = null
	_liste = null
	add_theme_constant_override(&"separation", 0)
	_kopf_bauen()
	_zeilen_bauen()
	_liste_bauen()
	if _in_folge:
		_weiter_bauen()


# Petrol-Band über die ganze Breite; die Hausfarben-Kennung ist sein linker Rand.
func _kopf_bauen() -> void:
	_kopf = PanelContainer.new()
	_kopf.name = "Kopf"
	_kopf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kopf.custom_minimum_size.y = _werte.kopf_h
	var grund := StyleBoxFlat.new()
	grund.bg_color = _werte.petrol
	grund.border_color = _kopf_farbe
	grund.border_width_left = int(_werte.kennung_b)
	grund.content_margin_left = _werte.kennung_b + _werte.kopf_einzug
	_kopf.add_theme_stylebox_override(&"panel", grund)
	add_child(_kopf)
	# Bei großer Schrift rücken Titel und Stichtag in eine weitere Zeile, der Kopf wächst (Regel 25).
	var reihe := HFlowContainer.new()
	reihe.add_theme_constant_override(&"h_separation", int(_werte.kopf_luecke))
	reihe.add_theme_constant_override(&"v_separation", 0)
	reihe.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	reihe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kopf.add_child(reihe)
	_kopf.minimum_size_changed.connect(_lage_anwenden)
	if _zurueck.is_valid():
		_zurueck_knopf = Button.new()
		_zurueck_knopf.name = "Zurueck"
		_zurueck_knopf.flat = true
		_zurueck_knopf.text = _werte.f("zurueck")
		_zurueck_knopf.custom_minimum_size = Vector2(_werte.kopf_h, _werte.kopf_h)
		_knopf_farbe(_zurueck_knopf, _werte.knochenweiss)
		_zurueck_knopf.pressed.connect(func() -> void: _zurueck.call())
		reihe.add_child(_zurueck_knopf)
	var titel: Label = _label(_werte.f("titel_bogen"), _werte.schrift_titel, _werte.knochenweiss, true)
	titel.name = "Titel"
	reihe.add_child(titel)
	var stichtag: Label = _label(_inhalt.kopf_stichtag, _werte.schrift_zeile, _werte.knochenweiss)
	stichtag.name = "Stichtag"
	stichtag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stichtag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stichtag.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Bei mehreren Stichtagen bricht der Text am „·“ um; der hintere Teil bleibt in einer Zeile.
	stichtag.custom_minimum_size.x = ThemeDB.fallback_font.get_string_size(_inhalt.kopf_stichtag.get_slice(" · ", 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, _werte.schrift_zeile).x
	reihe.add_child(stichtag)
	_stichtag = stichtag


# Zeilen und Verlauf zwischen Kopf und `daumen_oben`; sie scrollen, wenn sie nicht hineinpassen.
func _zeilen_bauen() -> void:
	_oben = Control.new()
	_oben.name = "Oben"
	_oben.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_oben)
	_rolle = RollBereich.new(0)
	_rolle.set_anchors_preset(Control.PRESET_FULL_RECT)
	_oben.add_child(_rolle)
	_rolle.get_v_scroll_bar().visibility_changed.connect(_rollrand_setzen, CONNECT_DEFERRED)
	_balken_faerben(_rolle)
	_rolle.hinweis_setzen(func(_n: int) -> String: return _werte.f("scrollt"), _werte.schrift_zeile, _werte.petrol,
			_werte.knochenweiss)
	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override(&"separation", 0)
	spalte.mouse_filter = Control.MOUSE_FILTER_PASS
	_spalte = spalte
	var rand: MarginContainer = _mit_rand(spalte)
	rand.add_theme_constant_override(&"margin_top", int(_werte.zeilen_rand))
	_rolle.inhalt().add_child(rand)
	if _inhalt.dispo:
		_band = EoDispoBand.new(_inhalt.dispo_satz, _werte.petrol, _werte.band_luecke)
		var luft: MarginContainer = MarginContainer.new()
		luft.mouse_filter = Control.MOUSE_FILTER_IGNORE
		luft.add_theme_constant_override(&"margin_bottom", int(_werte.band_luecke))
		luft.add_child(_band)
		spalte.add_child(luft)
	_zeile(spalte, _inhalt.kasse, _werte.petrol, true)
	if _inhalt.saldo != null:
		_zeile(spalte, _inhalt.saldo, _werte.petrol)
	_zeile(spalte, _inhalt.stichtag, _leise())
	_stichtag_platz = spalte.get_child_count()
	for p: Zeile in _inhalt.posten:
		_zeile(spalte, p, _werte.petrol)
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override(&"separation", int(_werte.kopf_luecke))
	spalte.add_child(reihe)
	_verlauf = Verlauf.new()
	_verlauf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_verlauf.setzen(_inhalt.verlauf, _werte.petrol, _werte.balken_b, _werte.balken_luecke, _werte.verlauf_h,
			_werte.nulllinie, _werte.kueste)
	reihe.add_child(_verlauf)
	reihe.add_child(_label(_werte.f("verlauf"), _werte.schrift_zeile, _werte.petrol))


func _liste_bauen() -> void:
	_liste = RollBereich.new(0)
	_liste.name = "Liste"
	_balken_faerben(_liste)
	add_child(_mit_rand(_liste))
	for e: StringName in _inhalt.eintraege:
		var b := EoZweiZeilenEintrag.new(_werte.eintrag_h)
		b.listenform_setzen(EoFeldWerte.laden(), _werte.f("pfeil"), _werte.petrol, 0.0)
		b.schrift_setzen(_werte.petrol, _werte.schrift_zeile, _leise())
		var druck := StyleBoxFlat.new()
		druck.bg_color = _werte.knochen_zwei
		for zustand: StringName in [&"pressed", &"hover_pressed"]:
			b.add_theme_stylebox_override(zustand, druck)
		b.setzen(_werte.f(String(e)), _inhalt.unterzeilen.get(e, ""))
		b.pressed.connect(tippen.bind(e))
		_liste.inhalt().add_child(b)
		_knoepfe[e] = b


# „Weiter“ als Petrol-Pille am unteren Rand; der freie Platz liegt darüber.
func _weiter_bauen() -> void:
	var luft := Control.new()
	luft.size_flags_vertical = Control.SIZE_EXPAND_FILL
	luft.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(luft)
	_weiter_knopf = Button.new()
	_weiter_knopf.text = _werte.f("weiter")
	_weiter_knopf.custom_minimum_size.y = _werte.knopf_h
	var pille := StyleBoxFlat.new()
	pille.bg_color = _werte.petrol
	pille.set_corner_radius_all(int(_werte.knopf_h / 2.0))
	for zustand: StringName in [&"normal", &"hover", &"focus"]:
		_weiter_knopf.add_theme_stylebox_override(zustand, pille)
	_knopf_farbe(_weiter_knopf, _werte.knochenweiss)
	var druck: StyleBoxFlat = pille.duplicate()
	druck.bg_color = _werte.knochen_zwei
	for zustand: StringName in [&"pressed", &"hover_pressed"]:
		_weiter_knopf.add_theme_stylebox_override(zustand, druck)
		_weiter_knopf.add_theme_color_override(StringName("font_%s_color" % zustand), _werte.petrol)
	_weiter_knopf.add_theme_font_override(&"font", _fett())
	_weiter_knopf.pressed.connect(weiter_tippen)
	add_child(_mit_rand(_weiter_knopf))


func _zeile(spalte: VBoxContainer, z: Zeile, farbe: Color, gross: bool = false) -> void:
	var reihe := HBoxContainer.new()
	reihe.custom_minimum_size.y = _werte.lesezeile_h
	reihe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var groesse: int = _werte.schrift_kasse if gross else _werte.schrift_zeile
	var name_label: Label = _label(z.name, groesse, farbe, gross)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reihe.add_child(name_label)
	reihe.add_child(_label(z.wert, groesse, farbe, gross))
	spalte.add_child(reihe)


func _label(text: String, groesse: int, farbe: Color, fett: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", farbe)
	if fett:
		l.add_theme_font_override(&"font", _fett())
	return l


func _fett() -> Font:
	var schrift := FontVariation.new()
	schrift.base_font = ThemeDB.fallback_font
	schrift.variation_embolden = _werte.halbfett
	return schrift


func _leise() -> Color:
	return Color(_werte.petrol, _werte.leise_alpha)


func _knopf_farbe(b: Button, farbe: Color) -> void:
	for zustand: StringName in [&"font_color", &"font_pressed_color", &"font_hover_color", &"font_focus_color",
			&"font_hover_pressed_color"]:
		b.add_theme_color_override(zustand, farbe)


# Scrollbalken in den Tönen des Bogens statt im Grau des Standard-Themes.
func _balken_faerben(rolle: RollBereich) -> void:
	var leiste: VScrollBar = rolle.get_v_scroll_bar()
	for teil: StringName in [&"scroll", &"grabber", &"grabber_highlight", &"grabber_pressed"]:
		var vorlage := leiste.get_theme_stylebox(teil) as StyleBoxFlat
		var stil: StyleBoxFlat = vorlage.duplicate() if vorlage != null else StyleBoxFlat.new()
		stil.bg_color = _werte.knochen_zwei if teil == &"scroll" else _werte.kueste
		leiste.add_theme_stylebox_override(teil, stil)


func _mit_rand(kind: Control) -> MarginContainer:
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.mouse_filter = Control.MOUSE_FILTER_PASS
	m.add_child(kind)
	_raender.append(m)
	return m
