## Anschluss der Entscheidungs-Oberfläche an den Host (EO Story 023, Implementation Notes; ADR-0007 §2, ADR-0009 §5,
## ADR-0013 Entscheidung 4 Nachtrag 2026-12-21).
##
## Der Host liest beim echten Spielstart die Wertedateien der Oberfläche ([method dateien_lesen]), prüft sie vor dem
## Ladebildschirm ([method aus_roh]; ungültig ist ein Startfehler wie bei der Karte) und hängt die Oberfläche direkt über
## der Karte ein. Eingerichtet wird sie nach dem Ladebildschirm ([method einrichten]), weil erst dann die
## [SpeicherUmgebung] für die [SpielstandLesesicht] steht. Je Sitzung entsteht genau eine [GeraeteEinstellungen]; ihr
## Wert „Bewegung reduzieren“ geht beim Start und bei jeder Änderung an die Karte.
class_name HostOberflaeche
extends RefCounted

## Szene der Entscheidungs-Oberfläche.
const SZENE: PackedScene = preload("res://src/anzeige/oberflaeche/oberflaeche.tscn")
## Maße der Oberfläche ([OberflaecheMasse]).
const PFAD_MASSE: String = "res://assets/data/darstellung/oberflaeche.json"
## Werte der Kommandowege ([KommandoWeg.Werte]).
const PFAD_KOMMANDO_WEG: String = "res://assets/data/darstellung/kommando_weg.json"
## Werte des Hinweisbands ([HinweisbandWerte]).
const PFAD_HINWEISBAND: String = "res://assets/data/darstellung/hinweisband.json"
## Werte des Menüs Spielstand ([SpielstandMeldungenWerte]).
const PFAD_MELDUNGEN: String = "res://assets/data/darstellung/spielstand_meldungen.json"
## Werte des Darstellung-Sheets ([DarstellungSheet.Werte]); der Host braucht daraus `textgroesse_stufen`.
const PFAD_DARSTELLUNG: String = "res://assets/data/darstellung/darstellung.json"
## Texte der Oberfläche (`texte`: Schlüssel → Wortlaut); löst [method schluessel_als_text] auf.
const PFAD_TEXTE: String = "res://assets/data/darstellung/oberflaeche_texte.json"
## Werte des Abrechnungsbogens und Kontors ([Abrechnungsbogen.Werte]).
const PFAD_BOGEN: String = Abrechnungsbogen.Werte.DATEI
## Werte des Grundsätze-Blatts ([GrundsaetzeBlatt.Werte]).
const PFAD_GRUNDSAETZE: String = GrundsaetzeBlatt.Werte.DATEI
## Werte des Kredit- und Tilgen-Sheets ([KreditSheet.Werte]).
const PFAD_KREDIT: String = KreditSheet.Werte.DATEI
## Ablehnungssätze von Wirtschaft ([KreditSheet.Gruende]).
const PFAD_GRUENDE: String = KreditSheet.Gruende.DATEI
## Farben und Größen der Panels und der Ergebniskarte ([ErgebniskarteWerte]).
const PFAD_ERGEBNISKARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
## Wortlaute des Linien-Panels ([LinienPanel.Texte]).
const PFAD_LINIEN_PANEL: String = LinienPanel.Texte.DATEI
## Wortlaute des Schiffs-Panels und der Infokarte ([SchiffsPanel.Texte], [InfokarteFremdeLinie.Texte]).
const PFAD_SCHIFFS_PANEL: String = SchiffsPanel.Texte.DATEI
## Wortlaute des Hafen-Panels ([HafenPanel.Texte]).
const PFAD_HAFEN_PANEL: String = "res://assets/data/darstellung/hafen_panel.json"
## Werte der Prognose-Zeile ([PrognoseZeile.Werte]).
const PFAD_PROGNOSE_ZEILE: String = PrognoseZeile.Werte.DATEI
## Alle Dateien in der Reihenfolge der Prüfung.
const PFADE: Array[String] = [PFAD_MASSE, PFAD_KOMMANDO_WEG, PFAD_HINWEISBAND, PFAD_MELDUNGEN, PFAD_DARSTELLUNG,
		PFAD_TEXTE, PFAD_BOGEN, PFAD_GRUNDSAETZE, PFAD_KREDIT, PFAD_GRUENDE, PFAD_ERGEBNISKARTE, PFAD_LINIEN_PANEL,
		PFAD_SCHIFFS_PANEL, PFAD_HAFEN_PANEL, PFAD_PROGNOSE_ZEILE]

# Texte der Oberfläche für [method schluessel_als_text]; gesetzt von [method einrichten] (der Host übergibt die statische
# Methode als Textquelle).
static var _texte_tabelle: Dictionary = {}

## Pfad der ersten ungültigen Datei; leer, wenn alle gültig sind.
var fehler_pfad: String = ""
## Die eingehängte Oberfläche; `null` vor [method anhaengen].
var oberflaeche: Oberflaeche = null
## Die Geräte-Einstellungen der Sitzung; `null` vor [method einrichten].
var geraete: GeraeteEinstellungen = null
## Wahr, sobald [method einrichten] gelaufen ist.
var eingerichtet: bool = false

var _masse: OberflaecheMasse = null
var _weg_werte: KommandoWeg.Werte = null
var _band_werte: HinweisbandWerte = null
var _meldungen_werte: SpielstandMeldungenWerte = null
var _darstellung_werte: DarstellungSheet.Werte = null
var _texte: Dictionary = {}
var _bogen_werte: Abrechnungsbogen.Werte = null
var _grundsaetze_werte: GrundsaetzeBlatt.Werte = null
var _kredit_werte: KreditSheet.Werte = null
var _gruende: KreditSheet.Gruende = null
var _regeln: Dictionary = {}
var _ek_werte: ErgebniskarteWerte = null
var _linien_texte: LinienPanel.Texte = null
var _schiffs_texte: SchiffsPanel.Texte = null
var _info_texte: InfokarteFremdeLinie.Texte = null
var _hafen_texte: HafenPanel.Texte = null
var _zeile_werte: PrognoseZeile.Werte = null
var _befund: Object = null


## Liest die Texte aller Wertedateien der Oberfläche, Schlüssel ist der Pfad. Eine fehlende Datei liefert `""`.
static func dateien_lesen() -> Dictionary:
	var roh: Dictionary = {}
	for pfad: String in PFADE:
		roh[pfad] = FileAccess.get_file_as_string(pfad) if FileAccess.file_exists(pfad) else ""
	return roh


## Baut die Werte aus [param roh] (Ergebnis von [method dateien_lesen]). Ist eine Datei ungültig, steht ihr Pfad in
## [member fehler_pfad] und die Oberfläche wird nicht gebaut.
static func aus_roh(roh: Dictionary) -> HostOberflaeche:
	var a: HostOberflaeche = HostOberflaeche.new()
	a._masse = OberflaecheMasse.aus_text(String(roh.get(PFAD_MASSE, "")))
	a._weg_werte = KommandoWeg.Werte.aus_text(String(roh.get(PFAD_KOMMANDO_WEG, "")))
	a._band_werte = HinweisbandWerte.aus_text(String(roh.get(PFAD_HINWEISBAND, "")))
	a._meldungen_werte = SpielstandMeldungenWerte.aus_text(String(roh.get(PFAD_MELDUNGEN, "")))
	a._darstellung_werte = DarstellungSheet.Werte.aus_text(String(roh.get(PFAD_DARSTELLUNG, "")))
	var texte: Variant = texte_aus(String(roh.get(PFAD_TEXTE, "")))
	a._texte = texte if texte is Dictionary else {}
	a._bogen_werte = Abrechnungsbogen.Werte.aus_text(String(roh.get(PFAD_BOGEN, "")))
	a._grundsaetze_werte = GrundsaetzeBlatt.Werte.aus_text(String(roh.get(PFAD_GRUNDSAETZE, "")))
	a._kredit_werte = KreditSheet.Werte.aus_text(String(roh.get(PFAD_KREDIT, "")))
	a._gruende = KreditSheet.Gruende.aus_text(String(roh.get(PFAD_GRUENDE, "")))
	a._ek_werte = ErgebniskarteWerte.aus_text(String(roh.get(PFAD_ERGEBNISKARTE, "")))
	a._linien_texte = LinienPanel.Texte.aus_text(String(roh.get(PFAD_LINIEN_PANEL, "")))
	a._schiffs_texte = SchiffsPanel.Texte.aus_text(String(roh.get(PFAD_SCHIFFS_PANEL, "")))
	a._info_texte = InfokarteFremdeLinie.Texte.aus_text(String(roh.get(PFAD_SCHIFFS_PANEL, "")))
	a._hafen_texte = HafenPanel.Texte.aus_text(String(roh.get(PFAD_HAFEN_PANEL, "")))
	a._zeile_werte = PrognoseZeile.Werte.aus_text(String(roh.get(PFAD_PROGNOSE_ZEILE, "")))
	var werte: Array[Object] = [a._masse, a._weg_werte, a._band_werte, a._meldungen_werte, a._darstellung_werte]
	var gueltig: Array[bool] = []
	for w: Object in werte:
		gueltig.append(w != null)
	gueltig.append(texte is Dictionary)
	for w: Object in [a._bogen_werte, a._grundsaetze_werte, a._kredit_werte, a._gruende, a._ek_werte,
			a._linien_texte]:
		gueltig.append(w != null)
	gueltig.append(a._schiffs_texte != null and a._info_texte != null)
	for w: Object in [a._hafen_texte, a._zeile_werte]:
		gueltig.append(w != null)
	for i: int in gueltig.size():
		if not gueltig[i]:
			a.fehler_pfad = PFADE[i]
			break
	return a


## Hängt die Oberfläche als Kind von [param host] direkt über [param karte] ein (unter Ladebildschirm und
## Gründungsblatt, die später kommen). Ohne gültige Werte geschieht nichts.
func anhaengen(host: Node, karte: Karte) -> void:
	if fehler_pfad != "" or oberflaeche != null:
		return
	oberflaeche = SZENE.instantiate() as Oberflaeche
	host.add_child(oberflaeche)
	if karte != null and karte.get_parent() == host:
		host.move_child(oberflaeche, karte.get_index() + 1)


## Richtet die eingehängte Oberfläche ein: Ports des Kerns, Karte, Maße, Lesesicht des Spielstands (nur mit
## [param umgebung] und [param spielstand]), Band- und Menüwerte, Kommandowege; danach Plattform, Schließzeiten des
## Nachweises (dasselbe Objekt wie für Einstieg und Karte) und die Geräte-Einstellungen. [param texte] ist
## `func(schluessel: StringName) -> String`.
func einrichten(kern: Kern, karte: Karte, plattform: PlattformPort, schliesszeiten: NachweisSchliesszeiten,
		umgebung: SpeicherUmgebung, spielstand: Spielstand, texte: Callable) -> void:
	if oberflaeche == null or eingerichtet:
		return
	_texte_tabelle = _texte.duplicate()
	var sicht: SpielstandLesesicht = null
	if umgebung != null and spielstand != null:
		sicht = SpielstandLesesicht.new(umgebung, spielstand, kern.kern_status())
	var register: LesesichtRegister = kern.lesesicht_register()
	var besitzer: int = KommandoDienst.BESITZER_SPIELER
	var liste: Callable = brennpunkt_liste_quelle(register, _befund, besitzer)
	var brennpunkte: Callable = func(snapshot: Snapshot) -> Array[bool]:
		# „Bearbeitet“ (Brennpunkte Story 011, Besuchslog) kommt noch nicht hierher: jeder gemeldete gilt als offen.
		var offen: Array[bool] = []
		if liste.is_valid():
			for _bp: Brennpunkt in (liste.call(snapshot) as BrennpunktListe).eintraege:
				offen.append(false)
		return offen
	oberflaeche.einrichten(kern.lesesicht_port(), kern.kommando_dienst(), kern.prognose, karte, texte, brennpunkte,
			_masse, sicht, _band_werte, _meldungen_werte, _weg_werte)
	eingerichtet = true
	oberflaeche.karte_zweig_werte_setzen(_ek_werte, _linien_texte, _schiffs_texte, _hafen_texte, _info_texte,
			_zeile_werte)
	# Leser für Schiffs-Panel, Hafen-Panel und Infokarte fehlen noch (Story 023 Teil B, offen).
	oberflaeche.karte_zweig_quellen_setzen(liste, linien_leser(register, _befund), Callable(), Callable(), Callable())
	var je_bp: int = 0
	if _befund is LadeBefund and (_befund as LadeBefund).brennpunkte_regeln != null:
		je_bp = (_befund as LadeBefund).brennpunkte_regeln.massnahmen_je_brennpunkt
	oberflaeche.brennpunkt_quellen_setzen(kandidaten_quelle(register, _befund, kern.kommando_dienst()), je_bp)
	var wirtschaft: Callable = func(_snapshot: Snapshot) -> WirtschaftLesesicht:
		return register.sicht(&"wirtschaft") as WirtschaftLesesicht
	var hausfarbe: Callable = func() -> String:
		var identitaet: IdentitaetLesesicht = register.sicht(&"identitaet") as IdentitaetLesesicht
		return identitaet.hausfarbe_hex if identitaet != null else ""
	var dispo: Callable = func(snapshot: Snapshot) -> bool:
		var ls: WirtschaftLesesicht = wirtschaft.call(snapshot)
		return ls != null and ls.kasse_von(besitzer) < 0
	oberflaeche.kontor_werte_setzen(_bogen_werte, _grundsaetze_werte, _kredit_werte, _gruende, _darstellung_werte,
			_darstellung_werte.feld_h)
	# `kasse_neu_ab` liegt bei 16 (Besuchsgrenze) und kommt noch nicht hierher: der Saldo im Bogen entfällt.
	oberflaeche.kontor_quellen_setzen(wirtschaft, besitzer, hausfarbe, Callable(), _regeln)
	oberflaeche.folge_quellen_setzen(Callable(), Callable(), dispo, Callable())
	if plattform != null:
		oberflaeche.plattform_verbinden(plattform, texte)
		geraete = GeraeteEinstellungen.new(plattform, _darstellung_werte.textgroesse_stufen)
		karte.bewegung_reduziert_setzen(geraete.bewegung_reduziert())
		geraete.bewegung_geaendert.connect(karte.bewegung_reduziert_setzen)
		var g: GeraeteEinstellungen = geraete
		oberflaeche.folge_quellen_setzen(Callable(), Callable(), dispo, func() -> bool: return g.bewegung_reduziert())
		oberflaeche.geraete_setzen(geraete)
	if schliesszeiten != null:
		oberflaeche.nachweis_schliesszeiten_setzen(schliesszeiten)


## Übergibt die Regeldaten für Kredit, Tilgen und Grundsätze (`zins_bp`, `zinsdeckel_pm`, `tilgung_pm`, `kurz_teu`,
## `kais_max` als ganze Zahlen); vor [method einrichten] zu rufen. Ohne Aufruf gelten sie als 0.
func regeln_setzen(regeln: Dictionary) -> void:
	_regeln = regeln.duplicate()


## Übergibt den Lade-Befund [param befund] (für die Brennpunkte-Adapter); vor [method einrichten] zu rufen.
func befund_setzen(befund: Object) -> void:
	_befund = befund


## Regeldaten für Kredit und Grundsätze aus dem Befund [param befund] (`wirtschaft_regeldaten`, `engpass_regeldaten`,
## `investitionen_regeldaten`); fehlende Teile bleiben weg. Ergebnis für [method regeln_setzen].
static func regeln_aus_befund(befund: Object) -> Dictionary:
	var r: Dictionary = {}
	if befund == null:
		return r
	var w: Variant = befund.get(&"wirtschaft_regeldaten")
	if w != null:
		r["zins_bp"] = w.zins_bp
		r["zinsdeckel_pm"] = w.zinsdeckel_pm
		r["tilgung_pm"] = w.tilgung_pm
	var eg: Variant = befund.get(&"engpass_regeldaten")
	if eg != null:
		r["kurz_teu"] = eg.kurz_teu
	var inv: Variant = befund.get(&"investitionen_regeldaten")
	if inv != null:
		r["kais_max"] = inv.kais_max()
	return r


## Textquelle der Oberfläche: schlägt [param schluessel] in `oberflaeche_texte.json` nach (geladen mit [method einrichten]);
## fehlt er, liefert sie den Schlüssel selbst.
static func schluessel_als_text(schluessel: StringName) -> String:
	return String(_texte_tabelle.get(String(schluessel), String(schluessel)))


## Liest die Textdatei [param roh] (`{"texte": {Schlüssel: Wortlaut}}`); `null`, wenn sie ungültig ist oder ein Wortlaut
## kein nicht-leerer String ist.
static func texte_aus(roh: String) -> Variant:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary) or not ((daten as Dictionary).get("texte") is Dictionary):
		return null
	var texte: Dictionary = {}
	for k: Variant in (daten as Dictionary)["texte"]:
		var v: Variant = (daten as Dictionary)["texte"][k]
		if not (v is String) or (v as String).is_empty():
			return null
		texte[String(k)] = v
	return texte


## Quelle der Brennpunktliste `func(snapshot: Snapshot) -> BrennpunktListe` über den Brennpunkte-Adaptern des
## Hauptverlaufs ([method HostBrennpunkte.bauen]) und den Regeln aus [param befund]; ungültig ohne Register, Befund
## oder Regeln. Die Adapter lesen bei jedem Aufruf neu aus [param register].
static func brennpunkt_liste_quelle(register: LesesichtRegister, befund: Object, besitzer: int) -> Callable:
	if register == null or not (befund is LadeBefund):
		return Callable()
	var lb: LadeBefund = befund as LadeBefund
	var a: HostBrennpunkte.Adapter = HostBrennpunkte.bauen(register, lb)
	if a == null or lb.brennpunkte_regeln == null:
		return Callable()
	var regeln: BrennpunkteRegeln = lb.brennpunkte_regeln
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	return func(_snapshot: Snapshot) -> BrennpunktListe:
		return BrennpunkteLesesicht.liste_lesen(besitzer, a.quellen, regeln, fehler)


## Leser des Linien-Panels `func(snapshot: Snapshot, linie: int) -> LinienPanel.Daten`: Schiffszahl und Bedarf aus den
## Katalog-Sichten von Brennpunkte (Liniennetz/Schiffe). Name, Lage, Takt, wartende TEU, Schiffsliste, freie Schiffe
## und `flotte_max` fehlen noch (bleiben leer/0). Ungültig ohne Register oder Befund.
static func linien_leser(register: LesesichtRegister, befund: Object) -> Callable:
	if register == null or not (befund is LadeBefund):
		return Callable()
	var a: HostBrennpunkte.Adapter = HostBrennpunkte.bauen(register, befund as LadeBefund)
	if a == null:
		return Callable()
	var sichten: BrennpunktKatalogSichtenRegister = a.sichten
	return func(_snapshot: Snapshot, linie: int) -> LinienPanel.Daten:
		var d: LinienPanel.Daten = LinienPanel.Daten.new()
		d.linie_id = linie
		d.aktuell = sichten.schiffe_zugeteilt(linie)
		d.bedarf = sichten.schiffe_bedarf(linie)
		return d


## Kandidaten des Brennpunkt-Sheets `func(brennpunkt: Brennpunkt) -> Array[Kommando]` über
## [method BrennpunkteLesesicht.kandidaten] mit den Katalog-Sichten der Brennpunkte-Adapter, den Regeln aus
## [param befund] und [param kommandos] (wirkungsfreies Prüfen). Ungültig ohne Register, Befund oder Regeln.
static func kandidaten_quelle(register: LesesichtRegister, befund: Object, kommandos: KommandoPort) -> Callable:
	if register == null or not (befund is LadeBefund) or kommandos == null:
		return Callable()
	var lb: LadeBefund = befund as LadeBefund
	var a: HostBrennpunkte.Adapter = HostBrennpunkte.bauen(register, lb)
	if a == null or lb.brennpunkte_regeln == null:
		return Callable()
	var regeln: BrennpunkteRegeln = lb.brennpunkte_regeln
	var sichten: BrennpunktKatalogSichten = a.sichten
	return func(brennpunkt: Brennpunkt) -> Array[Kommando]:
		return BrennpunkteLesesicht.kandidaten(brennpunkt, sichten, regeln, kommandos)
