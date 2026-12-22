## Darstellungswerte des Logstreifens, der Warte-Pille und der Aufholen-Decke (Zeitraffer-Story 011; GDD
## `zeitraffer-rueckkehr-logbuch.md`, Regeln 5 bis 7, Visual/Audio Requirements; UX-Spec `design/ux/zeitraffer.md`,
## Layout Zones, States & Variants, Transitions). Liest `assets/data/darstellung/zeitraffer_bild.json`.
##
## Fehlt ein Feld oder ist es ungültig, bleibt [method aus_text] bei `null`; es gibt keinen stillen Ersatzwert.
## Schema: Farben als Hex (`knochenweiss`, `petrol`, `petrol_tief`); ganze Zahlen in dp bzw. ms (siehe die Felder);
## Prozente 0 bis 100; `wochentage` genau 7 Texte ab Montag; `texte` mit allen Schlüsseln aus [constant SCHLUESSEL].
## Die Texte sind vorläufig, bis es eine Texttabelle gibt. Die Streifenbreite ist [constant ZeitrafferRegeln.STREIFEN_B]
## und steht nicht in dieser Datei; jede x-Lage im Streifen muss kleiner als sie sein.
## Optional (Halbblatt, Story 014): das Unterobjekt `halbblatt` und die Texte aus [constant TEXTE_HALBBLATT]; fehlt
## eines davon oder ist es ungültig, gilt sein Startwert.
## Optional (Logbuch, Story 016): das Unterobjekt `logbuch` und die Texte aus [constant TEXTE_LOGBUCH]; fehlt eines
## davon oder ist es ungültig, gilt sein Startwert. Farben, Rand, Titel und Griff teilt das Logbuch mit `halbblatt`.
class_name ZeitrafferBildWerte
extends RefCounted

## Pfad der Werte-Datei.
const PFAD: String = "res://assets/data/darstellung/zeitraffer_bild.json"
## Stelle des Wochentags der UTC-Epoche (Donnerstag) in einer Woche ab Montag.
const EPOCHE_WOCHENTAG: int = 3
## Textschlüssel der Uhrzeit des Läufers und der Pille („{tag} {hh}:{mm}“).
const TEXT_ZEIT: StringName = &"zr.zeit"
## Textschlüssel der Warte-Pille.
const TEXT_NETZ_HOLT_AUF: StringName = &"zr.netz_holt_auf"
## Textschlüssel der Aufholen-Pille („{gerechnet}“, „{ziel}“).
const TEXT_AUFHOLEN: StringName = &"zr.aufholen_pille"
## Alle Pflichtschlüssel unter `texte`.
const SCHLUESSEL: Array[StringName] = [StreifenGeometrie.SCHLUESSEL_MIN, StreifenGeometrie.SCHLUESSEL_H,
		StreifenGeometrie.SCHLUESSEL_TAGE, StreifenGeometrie.SCHLUESSEL_T, TEXT_ZEIT, TEXT_NETZ_HOLT_AUF, TEXT_AUFHOLEN]
## Textschlüssel des Halbblatt-Kopfs „Seit {zeit}“ (Story 014).
const TEXT_SEIT: StringName = &"zr.seit"
## Textschlüssel der Halbblatt-Unterzeile („{gesamt}“, „{n}“).
const TEXT_UNTERZEILE: StringName = &"zr.unterzeile"
## Zusatz der Unterzeile mit der Summe abgelieferter TEU der Abwesenheit (Fracht AC-63; „{n}“).
const TEXT_ABGELIEFERT: StringName = &"zr.abgeliefert"
## Textschlüssel der Überschrift NACHWEIS.
const TEXT_NACHWEIS: StringName = &"zr.nachweis"
## Textschlüssel der Überschrift VERLAUF.
const TEXT_VERLAUF: StringName = &"zr.verlauf"
## Textschlüssel der Zeile eines rechnenden Fensters.
const TEXT_WIRD_GERECHNET: StringName = &"zr.wird_gerechnet"
## Textschlüssel der Primärpille „Weiter“.
const TEXT_WEITER: StringName = &"zr.weiter"
## Halbblatt-Texte mit Startwerten (Story 014). Anders als [constant SCHLUESSEL] optional: fehlt einer, gilt der Startwert.
const TEXTE_HALBBLATT: Dictionary = {
	&"zr.seit": "Seit {zeit}",
	&"zr.unterzeile": "{gesamt} · {n} Fenster",
	&"zr.abgeliefert": " · abgeliefert {n} TEU",
	&"zr.nachweis": "NACHWEIS",
	&"zr.verlauf": "VERLAUF",
	&"zr.wird_gerechnet": "Nachweis wird gerechnet",
	&"zr.weiter": "Weiter",
	&"zr.aeltere_nicht_gehalten": "Ältere Einträge nicht gehalten",
}
## Logbuch-Texte mit Startwerten (Story 016, vorläufig bis zur Texttabelle); optional wie [constant TEXTE_HALBBLATT].
const TEXTE_LOGBUCH: Dictionary = {
	&"zr.lb_titel": "Logbuch",
	&"zr.lb_unterzeile": "letzte 7 Tage",
	&"zr.lb_neu": "Neu",
	&"zr.lb_alle": "Alle",
	&"zr.lb_heute": "HEUTE",
	&"zr.lb_gestern": "GESTERN",
	&"zr.lb_tag": "{tag}",
	&"zr.lb_uhr": "{hh}:{mm}",
	&"zr.lb_abrechnung": "Abrechnung {betrag}",
	&"zr.lb_angekuendigt": "Angekündigt: {ereignis}",
	&"zr.lb_begonnen": "Begonnen: {ereignis}",
	&"zr.lb_beendet": "Beendet: {ereignis}",
	&"zr.lb_ki_linie": "{reederei} eröffnet {hub} – {ziel}.",
	&"zr.lb_ki_region": "{reederei} erschließt {region}.",
	&"zr.lb_ereignis_ort": "{anlass} in {hafen}",
	&"zr.lb_ereignis_ohne": "Ereignis",
	&"zr.lb_reederei_ohne": "Andere Reederei",
	&"zr.lb_ruhig": "Ruhige Fahrt. Nichts Besonderes seit {zeit}.",
	&"zr.lb_unbekannt": "{art} · {a}",
}
## Textschlüssel der Uhrzeit ohne Tag in der Logbuch-Zeitspalte („{hh}:{mm}“).
const TEXT_UHR: StringName = &"zr.lb_uhr"

## Streifen, Zunge, Pillen (Knochenweiß `#ECE4D4`).
var knochenweiss: Color = Color.WHITE
## Zeichen, Läufer, Schrift auf Knochenweiß, Lauf-Tönung (Petrol `#0C3440`).
var petrol: Color = Color.BLACK
## Lochung, Warte-Tönung, Decke (Petrol-Tief `#082C38`).
var petrol_tief: Color = Color.BLACK
## Linke Kante der Gesamtzeit in dp.
var gesamt_x: int = 0
## Oberkante der Gesamtzeit in dp.
var gesamt_y: int = 0
## Schriftgröße der Gesamtzeit in dp (fett).
var gesamt_groesse: int = 0
## Mitte der Lochung in x in dp.
var lochung_x: int = 0
## Durchmesser eines Lochs in dp.
var lochung_d: int = 0
## Mitte des ersten Lochs in y in dp.
var lochung_y0: int = 0
## Abstand der Löcher in dp.
var lochung_abstand: int = 0
## Länge eines Zeitstrichs ab x 0 in dp.
var strich_kurz: int = 0
## Länge des Strichs um 00:00 ab x 0 in dp.
var strich_lang: int = 0
## Stärke der Zeitstriche in dp.
var strich_dicke: int = 0
## Mitte der ersten Punktreihe in x in dp.
var punkt_x_a: int = 0
## Mitte der zweiten, versetzten Punktreihe in x in dp.
var punkt_x_b: int = 0
## Durchmesser eines Ankunftspunkts in dp.
var punkt_d: int = 0
## Linke Kante der Klammer-Spur 0 in dp.
var klammer_x0: int = 0
## Linke Kante der Klammer-Spur 1 in dp.
var klammer_x1: int = 0
## Stärke der Klammer in dp.
var klammer_dicke: int = 0
## Länge des Fußes an Beginn und Ende der Klammer in dp.
var klammer_fuss: int = 0
## Breite der Stichtags-Marke ab x 0 in dp.
var marke_breite: int = 0
## Höhe der Stichtags-Marke in dp.
var marke_hoehe: int = 0
## Stärke der Läufer-Linie in dp.
var laeufer_dicke: int = 0
## Kantenlänge der Zunge rechts am Streifen in dp.
var zunge: int = 0
## Höhe des Läufer-Etiketts in dp.
var etikett_hoehe: int = 0
## Waagrechter Innenrand des Etiketts in dp.
var etikett_innen: int = 0
## Schriftgröße des Etiketts in dp (fett).
var etikett_groesse: int = 0
## Höhe der Warte- und der Aufholen-Pille in dp.
var pille_hoehe: int = 0
## Waagrechter Innenrand der Pillen in dp.
var pille_innen: int = 0
## Schriftgröße der Pillen in dp (fett).
var pille_groesse: int = 0
## Abstand der Warte-Pille über `safe_u` in dp.
var pille_abstand_unten: int = 0
## Unterer sicherer Rand in dp (Referenz 34).
var safe_u: int = 0
## Deckkraft der Petrol-Tönung über dem gelaufenen Teil in Prozent.
var lauf_toenung_pct: int = 0
## Deckkraft der Petrol-Tief-Tönung unter dem stehenden Läufer in Prozent.
var warte_toenung_pct: int = 0
## Deckkraft der Aufholen-Decke in Prozent.
var decke_pct: int = 0
## Einblenddauer der Warte-Pille in ms (0 bei reduzierter Bewegung).
var pille_ein_ms: int = 0
## Einblenddauer der Aufholen-Decke in ms (0 bei reduzierter Bewegung).
var decke_ein_ms: int = 0
## Dauer des Hinausfahrens des Streifens nach links am Ende des Laufs in ms (Regel 10, Story 013; 0 = sofort aus).
var streifen_aus_ms: int = 0
## Halbblatt (Story 014, Unterobjekt `halbblatt`, optional): Grund Petrol-Hoch `#184C58` (Art Bible Zeile 287).
var hb_petrol_hoch: Color = Color("#184C58")
## Halbblatt: Zweittext und Griff in Knochen-Zwei `#C8C0B0`.
var hb_knochen_zwei: Color = Color("#C8C0B0")
## Halbblatt: Breite des Griffs in dp.
var hb_griff_b: int = 40
## Halbblatt: Höhe des Griffs in dp.
var hb_griff_h: int = 4
## Halbblatt: Oberkante des Griffs ab Blattoberkante in dp.
var hb_griff_y: int = 6
## Halbblatt: Eckenradius oben in dp.
var hb_radius: int = 12
## Halbblatt: Rand seitlich und über dem Kopf in dp.
var hb_rand: int = 16
## Halbblatt: Höhe des Titels „Seit …“ in dp.
var hb_titel_h: int = 44
## Halbblatt: Höhe der Unterzeile in dp.
var hb_unterzeile_h: int = 18
## Halbblatt: Höhe einer Blocküberschrift (NACHWEIS, VERLAUF) in dp.
var hb_ueberschrift_h: int = 28
## Halbblatt: Höhe einer VERLAUF-Zeile und der Zeile „Nachweis wird gerechnet“ in dp.
var hb_zeile_h: int = 48
## Halbblatt: Breite der Zeitspalte („Mo 21:40“) in dp.
var hb_zeitspalte_b: int = 64
## Halbblatt: Abstand der Zeilen in der Liste in dp.
var hb_abstand: int = 8
## Halbblatt: Höhe der Knopfzeile ohne `safe_u` in dp.
var hb_knopfzeile_h: int = 64
## Halbblatt: Höhe der Primärpille „Weiter“ in dp.
var hb_knopf_h: int = 44
## Halbblatt: Schriftgröße des Titels in dp.
var hb_groesse_titel: int = 18
## Halbblatt: Schriftgröße von Unterzeile und Zeilentext in dp.
var hb_groesse_text: int = 14
## Halbblatt: Schriftgröße von Überschriften und Zeitspalte in dp.
var hb_groesse_klein: int = 12
## Halbblatt: Schriftgröße der Primärpille in dp.
var hb_groesse_knopf: int = 16
## Halbblatt: Schwelle der Zusatzhöhe beim Hochziehen in Prozent der Blatthöhe (Regel 14).
var hb_zieh_schwelle_pct: int = 30
## Logbuch (Story 016, Unterobjekt `logbuch`, optional): Oberkante des Blatts ab Bildoberkante in dp (ZR-UX-E5).
var lb_oberkante: int = 91
## Logbuch: Breite des Segment-Schalters „Neu | Alle“ in dp.
var lb_segment_b: int = 200
## Logbuch: Höhe des Segment-Schalters in dp.
var lb_segment_h: int = 36
## Logbuch: Oberkante der Liste ab Bildoberkante in dp.
var lb_liste_y: int = 216
## Logbuch: Unterkante der Liste ab Bildoberkante in dp.
var lb_liste_unten: int = 810
## Logbuch: Breite der Glyphenspalte in dp.
var lb_glyphe_b: int = 26
## Logbuch: Kantenlänge einer Glyphe in dp.
var lb_glyphe_d: int = 14
## Logbuch: Breite der Zeitspalte („06:00“) in dp.
var lb_zeit_b: int = 44
## Logbuch: Mindesthöhe einer Zeile in dp.
var lb_zeile_h: int = 48
## Logbuch: Höhe eines Tageskopfs in dp.
var lb_tagkopf_h: int = 32
## Logbuch: Abstand der Einträge in der Liste in dp.
var lb_abstand: int = 4
## Logbuch: Schriftgröße der Tagesköpfe in dp.
var lb_groesse_tagkopf: int = 11
## Logbuch: Schriftgröße der Zeitspalte in dp.
var lb_groesse_zeit: int = 12
## Logbuch: Schriftgröße des Zeilentexts in dp.
var lb_groesse_text: int = 13
## Logbuch: Schriftgröße des Segment-Schalters in dp.
var lb_groesse_segment: int = 14
## Logbuch: Deckkraft der Trennlinie unter einer Zeile in Prozent.
var lb_trenn_pct: int = 20
## Logbuch: Teiler von Wirtschaft-Rohzahl zu ganzem Geld (Wirtschaft `skala`, wie `geld_skala` der EO).
var lb_geld_skala: int = 100
## Weg in dp, ab dem eine Bewegung am Blatt als Ziehen gilt und kein Tipp mehr ist (Unterobjekt `zug`).
var zg_ab: int = 8
## Mindestweg eines Wischens in dp.
var zg_weg: int = 24
## Mindesttempo eines Wischens beim Loslassen in dp/s.
var zg_tempo: int = 500
## Zeitfenster vor dem Loslassen in ms, über das das Tempo gemessen wird.
var zg_fenster_ms: int = 100
## Dauer des Zurückfederns in ms (Game Feel „Halbblatt ziehen“).
var zg_feder_ms: int = 200
## Ortszeit der gezeigten Zeiten; der Host setzt sie, ohne ihn gilt Weltzeit.
var ortszeit: Ortszeit = Ortszeit.new()
## Wochentage ab Montag; den Tag dazu nennt [method wochentag].
var wochentage: PackedStringArray = PackedStringArray()
## Vorläufige Texte je Schlüssel.
var texte: Dictionary = {}

const _FARBEN: Array[String] = ["knochenweiss", "petrol", "petrol_tief"]
const _GANZ_AB_NULL: Array[String] = ["gesamt_x", "gesamt_y", "lochung_x", "lochung_y0", "punkt_x_a", "punkt_x_b",
		"klammer_x0", "klammer_x1", "etikett_innen", "pille_innen", "pille_abstand_unten", "safe_u", "pille_ein_ms",
		"decke_ein_ms", "streifen_aus_ms"]
const _GANZ_POSITIV: Array[String] = ["gesamt_groesse", "lochung_d", "lochung_abstand", "strich_kurz", "strich_lang",
		"strich_dicke", "punkt_d", "klammer_dicke", "klammer_fuss", "marke_breite", "marke_hoehe", "laeufer_dicke", "zunge",
		"etikett_hoehe", "etikett_groesse", "pille_hoehe", "pille_groesse"]
const _PROZENT: Array[String] = ["lauf_toenung_pct", "warte_toenung_pct", "decke_pct"]
const _IM_STREIFEN: Array[String] = ["gesamt_x", "lochung_x", "strich_kurz", "strich_lang", "punkt_x_a", "punkt_x_b",
		"klammer_x0", "klammer_x1", "marke_breite"]
const _HB_FARBEN: Array[String] = ["petrol_hoch", "knochen_zwei"]
const _HB_GANZ: Array[String] = ["griff_b", "griff_h", "griff_y", "radius", "rand", "titel_h", "unterzeile_h",
		"ueberschrift_h", "zeile_h", "zeitspalte_b", "abstand", "knopfzeile_h", "knopf_h", "groesse_titel",
		"groesse_text", "groesse_klein", "groesse_knopf", "zieh_schwelle_pct"]
const _LB_GANZ: Array[String] = ["oberkante", "segment_b", "segment_h", "liste_y", "liste_unten", "glyphe_b", "glyphe_d",
		"zeit_b", "zeile_h", "tagkopf_h", "abstand", "groesse_tagkopf", "groesse_zeit", "groesse_text", "groesse_segment",
		"trenn_pct", "geld_skala"]
const _ZG_GANZ: Array[String] = ["ab", "weg", "tempo", "fenster_ms", "feder_ms"]


## Liest die Werte-Datei unter [param pfad]; `null`, wenn sie fehlt oder ungültig ist.
static func laden(pfad: String = PFAD) -> ZeitrafferBildWerte:
	if not FileAccess.file_exists(pfad):
		return null
	return aus_text(FileAccess.get_file_as_string(pfad))


## Liest [param roh]; `null` bei ungültigem JSON, fehlendem oder falsch getyptem Feld, Wert außerhalb des Bereichs
## oder einer x-Lage, die nicht im Streifen liegt.
static func aus_text(roh: String) -> ZeitrafferBildWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var w: ZeitrafferBildWerte = ZeitrafferBildWerte.new()
	for feld: String in _FARBEN:
		if not (d.get(feld) is String) or not Color.html_is_valid(d[feld]):
			return null
		w.set(feld, Color.html(d[feld]))
	for feld: String in _GANZ_AB_NULL + _GANZ_POSITIV + _PROZENT:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or not is_equal_approx(float(wert), roundf(float(wert))):
			return null
		var ganz: int = int(roundf(float(wert)))
		if ganz < 0 or (ganz == 0 and _GANZ_POSITIV.has(feld)) or (ganz > 100 and _PROZENT.has(feld)):
			return null
		w.set(feld, ganz)
	for feld: String in _IM_STREIFEN:
		if int(w.get(feld)) >= ZeitrafferRegeln.STREIFEN_B:
			return null
	if w.lochung_x + w.lochung_d / 2 > ZeitrafferRegeln.STREIFEN_B:
		return null
	var tage: Variant = d.get("wochentage")
	if not (tage is Array) or (tage as Array).size() != 7:
		return null
	for tag: Variant in tage:
		if not (tag is String) or (tag as String).is_empty():
			return null
		w.wochentage.append(tag)
	var t: Variant = d.get("texte")
	if not (t is Dictionary):
		return null
	for schluessel: StringName in SCHLUESSEL:
		var text: Variant = (t as Dictionary).get(String(schluessel))
		if not (text is String) or (text as String).is_empty():
			return null
		w.texte[schluessel] = text
	var hb: Variant = d.get("halbblatt")
	if hb is Dictionary:
		for feld: String in _HB_FARBEN:
			var farbe: Variant = (hb as Dictionary).get(feld)
			if farbe is String and Color.html_is_valid(farbe):
				w.set("hb_" + feld, Color.html(farbe))
		for feld: String in _HB_GANZ:
			var zahl: Variant = (hb as Dictionary).get(feld)
			if (zahl is float or zahl is int) and is_equal_approx(float(zahl), roundf(float(zahl))) \
					and roundf(float(zahl)) > 0.0:
				w.set("hb_" + feld, int(roundf(float(zahl))))
	for schluessel: StringName in TEXTE_HALBBLATT:
		var text_hb: Variant = (t as Dictionary).get(String(schluessel))
		w.texte[schluessel] = text_hb if text_hb is String and not (text_hb as String).is_empty() \
				else TEXTE_HALBBLATT[schluessel]
	var lb: Variant = d.get("logbuch")
	if lb is Dictionary:
		for feld: String in _LB_GANZ:
			var zahl_lb: Variant = (lb as Dictionary).get(feld)
			if (zahl_lb is float or zahl_lb is int) and is_equal_approx(float(zahl_lb), roundf(float(zahl_lb))) \
					and roundf(float(zahl_lb)) > 0.0:
				w.set("lb_" + feld, int(roundf(float(zahl_lb))))
	var zg: Variant = d.get("zug")
	if zg is Dictionary:
		for feld: String in _ZG_GANZ:
			var zahl_zg: Variant = (zg as Dictionary).get(feld)
			if (zahl_zg is float or zahl_zg is int) and is_equal_approx(float(zahl_zg), roundf(float(zahl_zg))) \
					and roundf(float(zahl_zg)) > 0.0:
				w.set("zg_" + feld, int(roundf(float(zahl_zg))))
	for schluessel: StringName in TEXTE_LOGBUCH:
		var text_lb: Variant = (t as Dictionary).get(String(schluessel))
		w.texte[schluessel] = text_lb if text_lb is String and not (text_lb as String).is_empty() \
				else TEXTE_LOGBUCH[schluessel]
	return w


## Text zum [param schluessel]; leer, wenn er fehlt.
func text(schluessel: StringName) -> String:
	return texte.get(schluessel, "")


## Kürzel des Wochentags zum Tag [param tag] seit der Epoche; Tag 0 (1. Januar 1970) war ein Donnerstag.
func wochentag(tag: int) -> String:
	return wochentage[posmod(tag + EPOCHE_WOCHENTAG, wochentage.size())]


## Tag der Ortszeit zur Weltzeit [param t_s] (s), gezählt ab der Epoche (Tagesgruppen des Logbuchs).
func tag_nr(t_s: int) -> int:
	return Festkomma.ab_div(ortszeit.lokal(t_s), StreifenGeometrie.TAG_S, Fehlerzaehler.new())


## Wochentag und Uhrzeit der Ortszeit zur Weltzeit [param t_s] (s), z. B. „Di 06:40“.
func zeit_text(t_s: int) -> String:
	var tag: int = tag_nr(t_s)
	var rest: int = ortszeit.lokal(t_s) - tag * StreifenGeometrie.TAG_S
	var hh: int = rest / StreifenGeometrie.STUNDE_S
	var mm: int = (rest - hh * StreifenGeometrie.STUNDE_S) / StreifenGeometrie.MINUTE_S
	return text(TEXT_ZEIT).replace("{tag}", wochentag(tag)).replace("{hh}", "%02d" % hh) \
			.replace("{mm}", "%02d" % mm)


## Uhrzeit der Ortszeit ohne Tag zur Weltzeit [param t_s] (s), z. B. „06:00“ (Logbuch-Zeitspalte, Story 016).
func uhr_text(t_s: int) -> String:
	var rest: int = posmod(ortszeit.lokal(t_s), StreifenGeometrie.TAG_S)
	var hh: int = rest / StreifenGeometrie.STUNDE_S
	var mm: int = (rest - hh * StreifenGeometrie.STUNDE_S) / StreifenGeometrie.MINUTE_S
	return text(TEXT_UHR).replace("{hh}", "%02d" % hh).replace("{mm}", "%02d" % mm)
