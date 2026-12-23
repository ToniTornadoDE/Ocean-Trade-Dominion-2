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
## Vorläufige Texttabelle der Weltdaten-Namen (`texte`: `name_key` → Wortlaut, Weltdaten Regel 7), bis die
## Lokalisierungs-ADR das Format festlegt; [method schluessel_als_text] löst darüber auch die Hafennamen der Karte auf.
const PFAD_WELTNAMEN: String = "res://assets/data/darstellung/welt_namen.json"
## Texte des Nachweises für die Ergebniskarten auf den Treffer Kerbe ([NachweisSatz]; dieselbe Datei wie beim Zeitraffer).
const PFAD_NACHWEIS_TEXTE: String = HostZeitraffer.PFAD_NACHWEIS_TEXTE
## Werte der Zeitzeile ([EoZeitzeile.Werte]).
const PFAD_ZEITZEILE: String = "res://assets/data/darstellung/zeitzeile.json"
## Zeittexte der Zeitzeile ([ZeitrafferBildWerte]; dieselbe Datei wie beim Zeitraffer).
const PFAD_ZEITTEXTE: String = ZeitrafferBildWerte.PFAD
## Sekunden je Stunde, für Taktstufen in Stunden.
const SEKUNDEN_JE_STUNDE: int = 3600
## Lage im Hafen-Panel je Zustand eines Schiffs, das an einem Hafen liegt.
const SCHIFF_LAGE_AM_HAFEN: Dictionary[int, HafenPanel.SchiffLage] = {
	SchiffeLesesicht.ZUSTAND_AM_KAI: HafenPanel.SchiffLage.AM_KAI,
	SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI: HafenPanel.SchiffLage.WARTET_AUF_KAI,
	SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT: HafenPanel.SchiffLage.WARTET_AUF_ABFAHRT,
	SchiffeLesesicht.ZUSTAND_UNZUGETEILT: HafenPanel.SchiffLage.FREI,
}
## Textschlüssel des Zustands im Schiffs-Eintrag des Linien-Panels; ein fahrendes Schiff nennt dort seine Richtung.
const SCHIFF_ZUSTAND_TEXT: Dictionary[int, String] = {
	SchiffeLesesicht.ZUSTAND_AM_KAI: "eintrag_am_kai",
	SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI: "eintrag_wartet_kai",
	SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT: "eintrag_wartet_abfahrt",
	SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG: "eintrag_ueberfuehrung",
}
## Texte und Maße von „Messung teilen“ ([MessungTeilenWerte]).
const PFAD_MESSUNG_TEILEN: String = MessungTeilenWerte.DATEI
## Alle Dateien in der Reihenfolge der Prüfung.
const PFADE: Array[String] = [PFAD_MASSE, PFAD_KOMMANDO_WEG, PFAD_HINWEISBAND, PFAD_MELDUNGEN, PFAD_DARSTELLUNG,
		PFAD_TEXTE, PFAD_BOGEN, PFAD_GRUNDSAETZE, PFAD_KREDIT, PFAD_GRUENDE, PFAD_ERGEBNISKARTE, PFAD_LINIEN_PANEL,
		PFAD_SCHIFFS_PANEL, PFAD_HAFEN_PANEL, PFAD_PROGNOSE_ZEILE, PFAD_WELTNAMEN, PFAD_NACHWEIS_TEXTE,
		PFAD_ZEITZEILE, PFAD_ZEITTEXTE, PFAD_MESSUNG_TEILEN]

# Texte der Oberfläche für [method schluessel_als_text]; gesetzt von [method einrichten] (der Host übergibt die statische
# Methode als Textquelle).
static var _texte_tabelle: Dictionary = {}

## Pfad der ersten ungültigen Datei; leer, wenn alle gültig sind.
var fehler_pfad: String = ""
## Die eingehängte Oberfläche; `null` vor [method anhaengen].
var oberflaeche: Oberflaeche = null
## Die Geräte-Einstellungen der Sitzung; `null` vor [method einrichten].
var geraete: GeraeteEinstellungen = null
## Lesesicht-Port für die Oberfläche (der Host setzt die gemeinsame [BildLesesichtPort]-Hülle, ein Snapshot je Bild);
## ohne ihn liest die Oberfläche den Port des Kerns.
var lesesicht: LesesichtPort = null
## Kontingente der Ergebniskarten auf den Treffer Kerbe ([method HostZeitraffer.bausteine_aus]); vor [method einrichten]
## zu setzen. Null: der Grund „Grenze erreicht“ nennt 0. Den Takt einer Linie liest die Quelle je Snapshot.
var ergebnis_bausteine: ErgebniskarteDatenAusFenster.Bausteine = null
## `fenster_max_s` (Klasse B) für den Zusatz „Fenster 48 h“ auf den Ergebniskarten; ≤ 0: ohne Zusatz. Vor
## [method einrichten] zu setzen.
var fenster_max_s: int = -1
## Namen auf denselben Karten wie im Rückkehr-Blatt ([method HostZeitrafferNamen.karten_namen]); vor [method einrichten] zu
## setzen. Null: Linien und Häfen stehen mit ihrer Kennung.
var ergebnis_namen: HostZeitrafferNamen = null
## Besuchsgrenze des Zeitraffers ([method HostZeitraffer.besuchsgrenze]) für die Folge nach der Rückkehr und den Saldo im
## Bogen; vor [method einrichten] zu setzen. Null: Die Folge kennt keinen Stichtag, der Saldo entfällt.
var besuchsgrenze: Besuchsgrenze = null
## Läuft die Test-Messung (Test-Messung Regel 2)? Nur dann führt das Menü Spielstand „Messung teilen“; vor
## [method einrichten] zu setzen.
var messung_aktiv: bool = false
## Wahr, sobald [method einrichten] gelaufen ist.
var eingerichtet: bool = false

var _masse: OberflaecheMasse = null
var _weg_werte: KommandoWeg.Werte = null
var _band_werte: HinweisbandWerte = null
var _meldungen_werte: SpielstandMeldungenWerte = null
var _spielstand_sicht: SpielstandLesesicht = null
var _darstellung_werte: DarstellungSheet.Werte = null
var _texte: Dictionary = {}
var _bogen_werte: Abrechnungsbogen.Werte = null
var _grundsaetze_werte: GrundsaetzeBlatt.Werte = null
var _kredit_werte: KreditSheet.Werte = null
var _gruende: KreditSheet.Gruende = null
var _regeln: Dictionary = {}
var _ek_werte: ErgebniskarteWerte = null
var _marke_werte: KarteWerte = null
var _linien_texte: LinienPanel.Texte = null
var _schiffs_texte: SchiffsPanel.Texte = null
var _info_texte: InfokarteFremdeLinie.Texte = null
var _hafen_texte: HafenPanel.Texte = null
var _zeile_werte: PrognoseZeile.Werte = null
var _nachweis_satz: NachweisSatz = null
var _zeitzeile_werte: EoZeitzeile.Werte = null
var _zeittexte: ZeitrafferBildWerte = null
var _messung_teilen: MessungTeilenWerte = null
var _befund: Object = null
var _kommandos: HostKommandoVerweis = null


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
	var namen: Variant = texte_aus(String(roh.get(PFAD_WELTNAMEN, "")))
	if namen is Dictionary:
		for k: String in namen:
			if not a._texte.has(k):
				a._texte[k] = namen[k]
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
	gueltig.append(namen is Dictionary)
	a._nachweis_satz = NachweisSatz.aus_text(String(roh.get(PFAD_NACHWEIS_TEXTE, "")))
	gueltig.append(a._nachweis_satz != null)
	a._zeitzeile_werte = EoZeitzeile.Werte.aus_text(String(roh.get(PFAD_ZEITZEILE, "")))
	gueltig.append(a._zeitzeile_werte != null)
	a._zeittexte = ZeitrafferBildWerte.aus_text(String(roh.get(PFAD_ZEITTEXTE, "")))
	gueltig.append(a._zeittexte != null)
	a._messung_teilen = MessungTeilenWerte.aus_text(String(roh.get(PFAD_MESSUNG_TEILEN, "")))
	gueltig.append(a._messung_teilen != null)
	for i: int in gueltig.size():
		if not gueltig[i]:
			a.fehler_pfad = PFADE[i]
			break
	return a


## Die Texte der Oberfläche samt Weltdaten-Namen (Schlüssel → Wortlaut), wie [method schluessel_als_text] sie nach
## [method einrichten] nachschlägt; eine Kopie.
func texte() -> Dictionary:
	return _texte.duplicate()


## Setzt die Ortszeit [param o] für den Stichtag in Kontor und Abrechnungsbogen, die Zeitzeile und die Sicherungszeiten
## im Menü Spielstand (zeitraffer/019); nach [method anhaengen] zu rufen.
func ortszeit_setzen(o: Ortszeit) -> void:
	_bogen_werte.ortszeit = o
	_zeittexte.ortszeit = o
	if oberflaeche != null:
		oberflaeche.ortszeit = o


## Hängt die Oberfläche als Kind von [param host] direkt über [param karte] ein (unter Ladebildschirm und
## Gründungsblatt, die später kommen). Ohne gültige Werte geschieht nichts.
func anhaengen(host: Node, karte: Karte) -> void:
	if fehler_pfad != "" or oberflaeche != null:
		return
	oberflaeche = SZENE.instantiate() as Oberflaeche
	host.add_child(oberflaeche)
	if karte != null and karte.get_parent() == host:
		host.move_child(oberflaeche, karte.get_index() + 1)


## Text des Links „Spielstand importieren“ auf dem Gründungsblatt.
func import_link_text() -> String:
	return _meldungen_werte.eintrag_text(SpielstandLesesicht.EINTRAG_IMPORT_LINK) if _meldungen_werte != null else ""


## Satz, mit dem der Link ohne Speicher gesperrt ist (UR15); leer, wenn er frei ist.
func import_link_grund() -> String:
	if _meldungen_werte == null or _spielstand_sicht == null:
		return ""
	return _meldungen_werte.grund_text(_spielstand_sicht.eintrag_grund(SpielstandLesesicht.EINTRAG_IMPORT_LINK))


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
		sicht.messung_aktiv = messung_aktiv
	_spielstand_sicht = sicht
	var register: LesesichtRegister = kern.lesesicht_register()
	var besitzer: int = KommandoDienst.BESITZER_SPIELER
	var liste: Callable = brennpunkt_liste_quelle(register, _befund, besitzer)
	var port: LesesichtPort = lesesicht if lesesicht != null else kern.lesesicht_port()
	var linien: Callable = linien_leser(register, _befund, texte, _schiffs_texte, besitzer, _linien_texte)
	var haefen: Callable = hafen_leser(register, _befund, texte, besitzer, _linien_texte)
	var bq: HostBrennpunktTexte.Quellen = brennpunkt_text_quellen(register, _befund, texte, haefen, linien, _hafen_texte)
	var besuch: HostBrennpunktTexte.BesuchsLog = HostBrennpunktTexte.BesuchsLog.new(port)
	var bearbeitet: Callable = HostBrennpunktTexte.bearbeitet_quelle(bq, besuch) if bq.sichten != null else Callable()
	var brennpunkte: Callable = func(snapshot: Snapshot) -> Array[bool]:
		var keine: Array[bool] = []
		if not liste.is_valid() or not bearbeitet.is_valid():
			return keine
		return bearbeitet.call((liste.call(snapshot) as BrennpunktListe).eintraege)
	oberflaeche.einrichten(port, _kommandos_zu(kern), kern.prognose, karte, texte, brennpunkte,
			_masse, sicht, _band_werte, _meldungen_werte, _weg_werte)
	oberflaeche.messung_werte_setzen(_messung_teilen)
	eingerichtet = true
	var zeile: ZeitzeileText.Quellen = zeitzeile_quellen(register, _befund, texte, besitzer, _zeittexte)
	if zeile != null:
		oberflaeche.zeitzeile_setzen(_zeitzeile_werte, zeile)
	oberflaeche.querformat_ebene().farben_setzen(_ek_werte.schrift_auf_pille, _ek_werte.schrift)
	oberflaeche.karte_zweig_werte_setzen(_ek_werte, _linien_texte, _schiffs_texte, _hafen_texte, _info_texte,
			_zeile_werte)
	oberflaeche.karte_zweig_quellen_setzen(liste,
			linien,
			schiff_leser(register, _befund, texte),
			haefen,
			fremde_linie_leser(register, _befund, texte))
	var kauf: InvestierenBlatt.Quellen = investieren_quellen(register, _befund, texte, besitzer, _bogen_werte)
	if kauf != null and _nachweis_satz != null and _zeittexte != null:
		kauf.nachweis = nachweis_vor_kauf_quelle(port,
				kern.kontroll_planer, _nachweis_satz, _zeittexte.zeit_text, texte)
	oberflaeche.investieren_quellen_setzen(kauf, texte, brennpunkt_hafen_quelle(liste))
	var je_bp: int = 0
	if _befund is LadeBefund and (_befund as LadeBefund).brennpunkte_regeln != null:
		je_bp = (_befund as LadeBefund).brennpunkte_regeln.massnahmen_je_brennpunkt
	oberflaeche.brennpunkt_quellen_setzen(kandidaten_quelle(register, _befund, _kommandos_zu(kern)), je_bp)
	oberflaeche.ohne_nachweis_quelle_setzen(ohne_nachweis_quelle(kern))
	oberflaeche.brennpunkt_texte_quellen_setzen(HostBrennpunktTexte.text_quelle(bq),
			HostBrennpunktTexte.zustand_quelle(bq, besuch, _kommandos_zu(kern)),
			verdraengt_quelle(port, _nachweis_satz, _zeittexte.zeit_text) if _nachweis_satz != null and _zeittexte != null
			else Callable())
	oberflaeche.brennpunkt_verweise_setzen(verweise_quelle(register, _befund, _kommandos_zu(kern)), _marke_werte)
	var wirtschaft: Callable = func(_snapshot: Snapshot) -> WirtschaftLesesicht:
		return register.sicht(&"wirtschaft") as WirtschaftLesesicht
	var hausfarbe: Callable = hausfarbe_quelle(register)
	var dispo: Callable = func(snapshot: Snapshot) -> bool:
		var ls: WirtschaftLesesicht = wirtschaft.call(snapshot)
		return ls != null and ls.kasse_von(besitzer) < 0
	if _marke_werte != null:
		oberflaeche.kartenrand_setzen(_marke_werte.rand_oben, _marke_werte.rand_oben_band)
	oberflaeche.kontor_werte_setzen(_bogen_werte, _grundsaetze_werte, _kredit_werte, _gruende, _darstellung_werte,
			_darstellung_werte.feld_h)
	if _schiffs_texte != null:
		oberflaeche.grund_quelle_voranstellen(schiffs_gruende_quelle(_schiffs_texte))
	var kasse_neu_ab: Callable = besuchsgrenze.kasse_neu_ab if besuchsgrenze != null else Callable()
	oberflaeche.kontor_quellen_setzen(wirtschaft, besitzer, hausfarbe, kasse_neu_ab, _regeln)
	oberflaeche.grundsaetze_quelle_setzen(grundsaetze_quelle(register, besitzer))
	var stichtag: Callable = stichtag_quelle(register, besuchsgrenze.neu_ab_s) if besuchsgrenze != null else Callable()
	if besuchsgrenze != null:
		oberflaeche.stichtage_quelle_setzen(stichtage_quelle(register, besuchsgrenze.neu_ab_s))
	var nachweis: Callable = nachweis_stand_quelle(lesesicht if lesesicht != null else kern.lesesicht_port())
	oberflaeche.folge_quellen_setzen(nachweis, stichtag, dispo, Callable())
	if plattform != null:
		oberflaeche.plattform_verbinden(plattform, texte)
		geraete = GeraeteEinstellungen.new(plattform, _darstellung_werte.textgroesse_stufen)
		karte.bewegung_reduziert_setzen(geraete.bewegung_reduziert())
		geraete.bewegung_geaendert.connect(karte.bewegung_reduziert_setzen)
		var g: GeraeteEinstellungen = geraete
		oberflaeche.folge_quellen_setzen(nachweis, stichtag, dispo, func() -> bool: return g.bewegung_reduziert())
		oberflaeche.geraete_setzen(geraete)
	if schliesszeiten != null:
		oberflaeche.nachweis_schliesszeiten_setzen(schliesszeiten)
	# Ergebniskarten auf den Treffer Kerbe (EO Story 028).
	oberflaeche.ergebniskarten_quelle_setzen(ergebniskarten_quelle(
			lesesicht if lesesicht != null else kern.lesesicht_port(), _nachweis_satz, texte, fenster_max_s, ergebnis_bausteine,
			ergebnis_namen))
	var nachweis_port: LesesichtPort = lesesicht if lesesicht != null else kern.lesesicht_port()
	oberflaeche.bahn_quelle_setzen(func(snapshot: Snapshot, bezug: int) -> Array[PackedVector2Array]:
		return HostZeitraffer.bahnen_zum_eingriff(snapshot, nachweis_port.nachweis_lesen(snapshot) as NachweisLesesicht,
				karte.weltdaten(), bezug))


## Quelle „seit dem letzten Besuch lag ein Stichtag“ `func(snapshot: Snapshot) -> bool` für die Folge (Regel 18): Der
## vorige Stichtag, gerechnet vom nächsten der Sicht `wirtschaft` im [param register], liegt nach
## [param neu_ab] (`func() -> int`, Zeitraffer Regel 18a). Falsch ohne Sicht.
static func stichtag_quelle(register: LesesichtRegister, neu_ab: Callable) -> Callable:
	return func(_snapshot: Snapshot) -> bool:
		var ls: WirtschaftLesesicht = register.sicht(&"wirtschaft") as WirtschaftLesesicht
		return ls != null and ls.naechster_stichtag_s - WirtschaftFormeln.STICHTAG_ABSTAND_S > int(neu_ab.call())


## Quelle der Zahl der Stichtage seit dem letzten Besuch `func(snapshot: Snapshot) -> int` für den Kopf des
## Abrechnungsbogens (UX `kontor.md` KO-5): alle Stichtage nach [param neu_ab] bis zum vorigen der Sicht `wirtschaft` im
## [param register]. 0 ohne Sicht.
static func stichtage_quelle(register: LesesichtRegister, neu_ab: Callable) -> Callable:
	return func(_snapshot: Snapshot) -> int:
		var ls: WirtschaftLesesicht = register.sicht(&"wirtschaft") as WirtschaftLesesicht
		if ls == null:
			return 0
		var spanne: int = ls.naechster_stichtag_s - WirtschaftFormeln.STICHTAG_ABSTAND_S - int(neu_ab.call())
		return maxi(ceili(float(spanne) / float(WirtschaftFormeln.STICHTAG_ABSTAND_S)), 0)


## Quelle des Nachweis-Zustands `func(snapshot: Snapshot) -> FolgeNachZeitraffer.NachweisStand` für die Folge (Regel 18).
## Gesehen meldet sie nur für Fenster, die sie vorher Bereit fand: Gesehen gilt bis zum Ende des Besuchs, und ein vor dem
## Halbblatt gezeigter Nachweis soll den Bogen nicht aufhalten.
static func nachweis_stand_quelle(port: LesesichtPort) -> Callable:
	var erwartet: Dictionary[int, bool] = {}
	return func(snapshot: Snapshot) -> FolgeNachZeitraffer.NachweisStand:
		var sicht: NachweisLesesicht = port.nachweis_lesen(snapshot) as NachweisLesesicht
		var stand: FolgeNachZeitraffer.NachweisStand = FolgeNachZeitraffer.NachweisStand.KEINER
		if sicht == null:
			return stand
		for f: NachweisLesesicht.FensterSicht in sicht.fenster:
			if f.zustand == NachweisZustand.Wert.BEREIT:
				erwartet[f.beginn_s] = true
				stand = FolgeNachZeitraffer.NachweisStand.BEREIT
			elif f.zustand == NachweisZustand.Wert.GESEHEN and erwartet.has(f.beginn_s) \
					and stand == FolgeNachZeitraffer.NachweisStand.KEINER:
				stand = FolgeNachZeitraffer.NachweisStand.GESEHEN
		return stand


## Quelle der Hausfarbe `func() -> String` (Hex) aus der Sicht `identitaet` im [param register]; ohne Sicht der Rückfall
## Minze von Reederei-Identität.
static func hausfarbe_quelle(register: LesesichtRegister) -> Callable:
	return func() -> String:
		var identitaet: IdentitaetLesesicht = register.sicht(&"identitaet") as IdentitaetLesesicht
		return identitaet.hausfarbe_hex if identitaet != null else Identitaet.HAUSFARBE_RUECKFALL_HEX


## Quelle der geltenden Grundsätze `func(snapshot: Snapshot) -> Dictionary` für das Grundsätze-Blatt: Wahl des
## [param besitzer] je Fach aus der Sicht `engpass` im [param register]; leer ohne Sicht.
static func grundsaetze_quelle(register: LesesichtRegister, besitzer: int) -> Callable:
	return func(_snapshot: Snapshot) -> Dictionary:
		var engpass: EngpassRegisterLesesicht = register.sicht(&"engpass") as EngpassRegisterLesesicht
		if engpass == null:
			return {}
		var b: EngpassBesitzerSicht = engpass.besitzer_sicht(besitzer)
		return {"am_kai": b.am_kai, "beim_laden": b.beim_laden, "bei_stau": b.bei_stau}


## Quelle der Ergebniskarten auf den Treffer Kerbe (EO Story 028; Karte Regel 15): `func(snapshot: Snapshot,
## log_positionen: PackedInt64Array) -> Array[Ergebniskarte.Daten]`. Je Log-Position liest sie den Log-Eintrag über
## [param port] ([method LesesichtPort.log_lesen]), nimmt seine Eingriffs-ID und sucht die Zeile mit dieser ID in den
## Fenstern der Nachweis-Lesesicht ([method LesesichtPort.nachweis_lesen]); die Karte baut
## [method ErgebniskarteDatenAusFenster.zeile_daten] mit [param satz], [param texte] (`func(StringName) -> String`) und
## [param fenster_max_s] (≤ 0: kein Zusatz „Fenster 48 h“) und [param bausteine] (Kontingente; null: keine).
## Namen und Takt der Linien kommen je Aufruf aus dem Snapshot, die Namen über [param namen] (null: Ersatz mit Kennung).
## Positionen ohne Eingriff oder ohne bereite Zeile ergeben keine Karte; die Reihenfolge folgt den Positionen. Liest nur,
## ändert nichts.
static func ergebniskarten_quelle(port: LesesichtPort, satz: NachweisSatz, texte: Callable, fenster_max_s: int,
		bausteine: ErgebniskarteDatenAusFenster.Bausteine = null, namen: HostZeitrafferNamen = null) -> Callable:
	var b: ErgebniskarteDatenAusFenster.Bausteine = bausteine if bausteine != null \
			else ErgebniskarteDatenAusFenster.Bausteine.new()
	return func(snapshot: Snapshot, log_positionen: PackedInt64Array) -> Array[Ergebniskarte.Daten]:
		var karten: Array[Ergebniskarte.Daten] = []
		if port == null or satz == null:
			return karten
		var sicht: NachweisLesesicht = port.nachweis_lesen(snapshot) as NachweisLesesicht
		if sicht == null:
			return karten
		b.linien_takt_s = HostZeitraffer.linien_takt_leser(snapshot)
		if namen != null:
			b.namen = namen.karten_namen(snapshot)
		for position: int in log_positionen:
			var gelesen: Array[LogEintrag] = port.log_lesen(position, 1)
			if gelesen.is_empty() or gelesen[0].log_index != position:
				continue
			var eingriff: int = gelesen[0].eingriff_id
			if eingriff == Kennungen.KEIN_EINGRIFF:
				continue
			for f: NachweisLesesicht.FensterSicht in sicht.fenster:
				if ErgebniskarteDatenAusFenster.rechnet(f):
					continue
				var ruecknahme: bool = false
				for z: NachweisLesesicht.Zeile in f.zeilen:
					if z.ruecknahme_von != Kennungen.KEIN_EINGRIFF:
						ruecknahme = true
				for z: NachweisLesesicht.Zeile in f.zeilen:
					if z.eingriff_id == eingriff:
						var d: Ergebniskarte.Daten = ErgebniskarteDatenAusFenster.zeile_daten(z, f, satz,
								sicht.skala_geld, fenster_max_s, texte, ruecknahme, b)
						d.linie_id = _bestehende_linie(z, snapshot)
						d.bezug = eingriff
						karten.append(d)
		return karten


## Linie der Zeile [param zeile] für „Zur Linie“ (Regel 17, Zeile Kerbe): nur bei einem Eingriff an genau einer Linie, die
## in [param snapshot] noch aktiv ist; sonst [constant SchiffsPanel.LINIE_KEINE].
static func _bestehende_linie(zeile: NachweisLesesicht.Zeile, snapshot: Snapshot) -> int:
	if not zeile.art in [NachweisSatz.ART_TAKT, NachweisSatz.ART_SCHIFFSZAHL, NachweisSatz.ART_LINIE_KAUFEN]:
		return SchiffsPanel.LINIE_KEINE
	var netz: LiniennetzLesesicht = snapshot.sicht(Karte.SICHT_LINIENNETZ) as LiniennetzLesesicht if snapshot != null else null
	var ls: LiniennetzLesesicht.LinienSicht = netz.linie(zeile.ziel) if netz != null else null
	return zeile.ziel if ls != null and ls.status == Linie.Status.AKTIV else SchiffsPanel.LINIE_KEINE


## Ein Kommando-Port je Kern, der stets dessen aktuellen Dienst nimmt ([HostKommandoVerweis]).
func _kommandos_zu(kern: Kern) -> HostKommandoVerweis:
	if _kommandos == null:
		_kommandos = HostKommandoVerweis.new(kern.kommando_dienst, kern.zwischenstand_ablauf)
	return _kommandos


## Übergibt die Regeldaten für Kredit, Tilgen und Grundsätze (`zins_bp`, `zinsdeckel_pm`, `tilgung_pm`, `kurz_teu`,
## `kais_max` als ganze Zahlen); vor [method einrichten] zu rufen. Ohne Aufruf gelten sie als 0.
func regeln_setzen(regeln: Dictionary) -> void:
	_regeln = regeln.duplicate()


## Übergibt die Kartenwerte [param werte], aus denen Verweis-Einträge die Engpass-Raute zitieren; vor [method einrichten]
## zu rufen. Ohne Aufruf fehlt die Raute.
func marke_werte_setzen(werte: KarteWerte) -> void:
	_marke_werte = werte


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
## oder Regeln. Jeder Aufruf liest die Sichten des Snapshots; was er nicht trägt, baut [param register] je Aufruf einmal
## ([HostBrennpunkte.AufrufRegister]).
static func brennpunkt_liste_quelle(register: LesesichtRegister, befund: Object, besitzer: int) -> Callable:
	if register == null or not (befund is LadeBefund):
		return Callable()
	var lb: LadeBefund = befund as LadeBefund
	var je_aufruf: HostBrennpunkte.AufrufRegister = HostBrennpunkte.AufrufRegister.new(register)
	var a: HostBrennpunkte.Adapter = HostBrennpunkte.bauen(je_aufruf, lb)
	if a == null or lb.brennpunkte_regeln == null:
		return Callable()
	var regeln: BrennpunkteRegeln = lb.brennpunkte_regeln
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	return func(snapshot: Snapshot) -> BrennpunktListe:
		je_aufruf.beginnen(snapshot)
		var bl: BrennpunktListe = BrennpunkteLesesicht.liste_lesen(besitzer, a.quellen, regeln, fehler)
		je_aufruf.beenden()
		return bl


## Quelle des Hinweises „Ohne eigenen Nachweis“ `func() -> int`: `eingriffe_nachweis_max` des Kerns, sobald das laufende
## Fenster so viele Maßnahmen hat, sonst 0 (Brennpunkte und Maßnahmen Regel 4).
static func ohne_nachweis_quelle(kern: Kern) -> Callable:
	return func() -> int:
		var planer: KontrollPlaner = kern.kontroll_planer()
		if planer == null or not BrennpunkteBearbeitet.ohne_eigenen_nachweis(kern.lesesicht_port(), planer.eingriffe_nachweis_max):
			return 0
		return planer.eingriffe_nachweis_max


## Nachweis vor dem Kauf einer Linie oder eines Kais ([member InvestierenBlatt.Quellen.nachweis]; N18, UX-Spec
## `investieren.md` IV-4a): `warnung` nennt das Fenster, das der Kauf verdrängt ([param satz], Uhrzeit aus
## [param zeit_text]), `stand` sagt „Ohne eigenen Nachweis“, sobald im laufenden Besuch schon `investitionen_nachweis_max`
## Investitionen mit Eingriffs-ID liegen. [param planer] ist `func() -> KontrollPlaner`. Liest nur und sperrt nichts.
static func nachweis_vor_kauf_quelle(port: LesesichtPort, planer: Callable, satz: NachweisSatz, zeit_text: Callable,
		texte: Callable) -> Callable:
	return func() -> Dictionary:
		var hinweis: Callable = func(beginn_s: int) -> String: return satz.hinweis_verdraengt(zeit_text.call(beginn_s))
		var p: KontrollPlaner = planer.call()
		var voll: bool = p != null and _investitionen_im_besuch(port) >= p.investitionen_nachweis_max
		return {"warnung": Bestaetigungsstreifen.nachweis_zeile(port, hinweis),
				"stand": String(texte.call(&"eo_inv_nachweis_ohne" if voll else &"eo_inv_nachweis_ja"))}


# Angenommene Investitionen des Spielers mit Eingriffs-ID im laufenden Besuch, seitenweise gelesen.
static func _investitionen_im_besuch(port: LesesichtPort) -> int:
	var n: int = 0
	var ab: int = maxi(0, port.besuch_log_beginn())
	while true:
		var seite: Array[LogEintrag] = port.log_lesen(ab, BrennpunkteBearbeitet.SEITE)
		for e: LogEintrag in seite:
			if e.besitzer == KommandoDienst.BESITZER_SPIELER and e.eingriff_id != Kennungen.KEIN_EINGRIFF \
					and KontrollPlaner.ist_investition(e.art):
				n += 1
			ab = maxi(ab, e.log_index + 1)
		if seite.size() < BrennpunkteBearbeitet.SEITE:
			break
	return n


## Leser des Linien-Panels `func(snapshot: Snapshot, linie: int) -> LinienPanel.Daten` (Story 023 Teil D). Liest bei
## jedem Aufruf neu aus [param register]: Schiffszahl und Bedarf aus den Katalog-Sichten von Brennpunkte; Takt soll/ist
## und die Taktstufen mit Schiffsbedarf aus `liniennetz` und den Regeldaten; Schiffsliste und freie Schiffe des [param besitzer] (unzugeteilte eigene plus ausscheidende dieser
## Linie, wie [method SchiffsPanel.ablehnung_text] sie meint) aus `schiffe`; wartende TEU je Richtung und Hafen aus
## `fracht`; `flotte_max` aus den Regeldaten von Schiffe und Reisen. Mit [param schiffs_texte] kommen die Sätze zu
## `zu_wenig_schiffe` und `flotte_max` und die Richtungswörter dazu; [param texte] (`func(schluessel) -> String`)
## löst Hafennamen auf. Linien haben keinen eigenen Namen und heißen nach ihren Häfen ([method _linien_name]); die Lage
## kommt als Wort aus [param linien_texte], ohne sie bleibt sie leer. Den Vorschau-Satz zur gewählten
## Schiffszahl liefert `zuteilung_vorschau` der Sicht `schiffe` mit den Wörtern aus [param schiffs_texte].
## Ungültig ohne Register oder Befund.
static func linien_leser(register: LesesichtRegister, befund: Object, texte: Callable = Callable(),
		schiffs_texte: SchiffsPanel.Texte = null, besitzer: int = KommandoDienst.BESITZER_SPIELER,
		linien_texte: LinienPanel.Texte = null) -> Callable:
	if register == null or not (befund is LadeBefund):
		return Callable()
	var lb: LadeBefund = befund as LadeBefund
	var a: HostBrennpunkte.Adapter = HostBrennpunkte.bauen(register, lb)
	if a == null:
		return Callable()
	var sichten: BrennpunktKatalogSichtenRegister = a.sichten
	var welt: WeltLeser = lb.regeln.welt
	var flotte_max: int = lb.schiffe_regeldaten.flotte_max if lb.schiffe_regeldaten != null else 0
	# Je Hafenfolge einmal gerechnet: Stufen und Bedarf hängen nur an Regel- und Weltdaten.
	var stufen_zu: Dictionary[PackedInt64Array, Array] = {}
	return func(_snapshot: Snapshot, linie: int) -> LinienPanel.Daten:
		var d: LinienPanel.Daten = LinienPanel.Daten.new()
		d.linie_id = linie
		d.aktuell = sichten.schiffe_zugeteilt(linie)
		d.bedarf = sichten.schiffe_bedarf(linie)
		d.flotte_max = flotte_max
		var netz: LiniennetzLesesicht = register.sicht(&"liniennetz") as LiniennetzLesesicht
		var ls: LiniennetzLesesicht.LinienSicht = netz.linie(linie) if netz != null else null
		if ls != null:
			d.linie = _linien_name(ls, welt, texte)
			d.lage = _lage_wort(ls, linien_texte)
			d.takt_soll_h = maxi(ls.takt_h, 0)
			var haefen := PackedInt64Array(ls.haefen)
			if not stufen_zu.has(haefen):
				stufen_zu[haefen] = _takt_stufen(lb, haefen)
			d.takt_stufen.assign(stufen_zu[haefen])
			for i: int in d.takt_stufen.size():
				if int(d.takt_stufen[i]["h"]) == ls.takt_h:
					d.takt_stufe = i
			# `KEINE` ist kleiner als jeder Messwert; fehlen beide, bleibt es bei `OHNE_MESSWERT`.
			d.takt_ist_h = maxi(ls.ist_abstand_h_hin, ls.ist_abstand_h_zurueck)
		var schiffe: SchiffeLesesicht = register.sicht(&"schiffe") as SchiffeLesesicht
		if schiffe != null:
			for s: SchiffeLesesicht.SchiffSicht in schiffe.schiffe():
				if s.besitzer != besitzer:
					continue
				if s.zustand == SchiffeLesesicht.ZUSTAND_UNZUGETEILT or (s.linie == linie and s.ausscheidend):
					d.frei += 1
				if s.linie == linie and s.zustand != SchiffeLesesicht.ZUSTAND_UNZUGETEILT:
					var e: LinienPanel.SchiffEintrag = LinienPanel.SchiffEintrag.new()
					e.id = s.quelle
					if schiffs_texte != null:
						e.text = SchiffsPanel.eintrag_text(schiffs_texte, _schiff_daten(s, schiffe, welt, texte),
								"eintrag_ausscheidend" if s.ausscheidend else SCHIFF_ZUSTAND_TEXT.get(s.zustand, ""))
					d.schiffe.append(e)
			if schiffs_texte != null:
				d.vorschau_zu = _vorschau_zu(schiffe, linie, schiffs_texte)
		var fracht: FrachtLesesicht = register.sicht(&"fracht") as FrachtLesesicht
		if fracht != null and ls != null:
			for r: int in [Linie.Richtung.HIN, Linie.Richtung.ZURUECK]:
				for h: int in ls.haefen:
					var teu: int = fracht.linie_wartend(linie, r, h)
					if teu <= 0:
						continue
					var w: LinienPanel.Richtung = LinienPanel.Richtung.new()
					w.hafen = _name(welt, texte, WeltLeser.ART_HAFEN, h)
					w.teu = teu
					if schiffs_texte != null:
						w.richtung = schiffs_texte.f("hin" if r == Linie.Richtung.HIN else "zurueck")
					d.wartend.append(w)
		if schiffs_texte != null:
			d.text_zu_wenig = SchiffsPanel.ablehnung_text(schiffs_texte, SchiffsPanel.GRUND_ZU_WENIG, d.frei)
			d.text_flotte_max = SchiffsPanel.ablehnung_text(schiffs_texte, &"flotte_max")
		return d


# Vorschau-Satz der Schiffszahl `func(soll: int) -> String` für [param linie] aus [param schiffe]; leer ohne betroffene
# Schiffe. Die Ankunft zählt ab dem Stand der Sicht.
static func _vorschau_zu(schiffe: SchiffeLesesicht, linie: int, schiffs_texte: SchiffsPanel.Texte) -> Callable:
	return func(soll: int) -> String:
		var v: ZuteilungVorschau = schiffe.zuteilung_vorschau(linie, soll)
		var ankunft_s: int = SchiffsPanel.ANKUNFT_KEINE
		if v.fruehste_ankunft != ZuteilungVorschau.KEINE:
			ankunft_s = v.fruehste_ankunft - schiffe.gueltig_ab_s
		var aenderung: int = v.betroffene if soll > schiffe.schiffe_zugeteilt(linie) else -v.betroffene
		return SchiffsPanel.vorschau_text(schiffs_texte, aenderung, ankunft_s)


## Leser des Schiffs-Panels `func(snapshot: Snapshot, schiff: int) -> SchiffsPanel.Daten` aus der Sicht `schiffe`
## (Zustand, Linie, Reede- und Zielhafen, Restzeit bis zur Ankunft, Ladung, Richtung, Überführung). Die
## Linie heißt nach ihren Häfen ([method _linien_name]). Klassenname und Kapazität stehen in den Weltdaten der Klasse.
## Ungültig ohne Register oder Befund.
static func schiff_leser(register: LesesichtRegister, befund: Object, texte: Callable = Callable()) -> Callable:
	if register == null or not (befund is LadeBefund) or (befund as LadeBefund).regeln == null:
		return Callable()
	var welt: WeltLeser = (befund as LadeBefund).regeln.welt
	return func(_snapshot: Snapshot, schiff: int) -> SchiffsPanel.Daten:
		var schiffe: SchiffeLesesicht = register.sicht(&"schiffe") as SchiffeLesesicht
		var s: SchiffeLesesicht.SchiffSicht = schiffe.schiff(schiff) if schiffe != null else null
		if s == null:
			var leer: SchiffsPanel.Daten = SchiffsPanel.Daten.new()
			leer.schiff_id = schiff
			return leer
		var netz: LiniennetzLesesicht = register.sicht(&"liniennetz") as LiniennetzLesesicht
		var d: SchiffsPanel.Daten = _schiff_daten(s, schiffe, welt, texte)
		if netz != null and d.linie_id != SchiffsPanel.LINIE_KEINE:
			d.linie = _linien_name(netz.linie(d.linie_id), welt, texte)
		return d


## Name einer Linie aus ihren Häfen in der Reihenfolge der Fahrt („Hamburg – Rotterdam“), wie auf den Ergebniskarten;
## leer ohne [param linie].
static func _linien_name(linie: LiniennetzLesesicht.LinienSicht, welt: WeltLeser, texte: Callable) -> String:
	if linie == null:
		return ""
	var namen: PackedStringArray = PackedStringArray()
	for h: int in linie.haefen:
		namen.append(_name(welt, texte, WeltLeser.ART_HAFEN, h))
	return HostZeitrafferNamen.TRENNER_HAEFEN.join(namen)


## Name der Linie [param linie] nach ihren Häfen für die Führung (`func(linie: int) -> String`).
static func linien_name_quelle(lesesicht: LesesichtPort, welt: WeltLeser, texte: Callable) -> Callable:
	return func(linie: int) -> String:
		var netz: LiniennetzLesesicht = lesesicht.snapshot().sicht(Karte.SICHT_LINIENNETZ) as LiniennetzLesesicht
		return _linien_name(netz.linie(linie), welt, texte)


# Lage von [param linie] als Wort aus [param linien_texte]; leer ohne Texte oder ohne Urteil.
static func _lage_wort(linie: LiniennetzLesesicht.LinienSicht, linien_texte: LinienPanel.Texte) -> String:
	if linien_texte == null or linie.lage < 0 or linie.lage >= BrennpunkteQuellenRegister.LAGEN.size():
		return ""
	return linien_texte.f("lage_" + BrennpunkteQuellenRegister.LAGEN[linie.lage])


## Panel-Werte eines Schiffs aus [param s]; die Restzeit ist `t_ankunft − gueltig_ab_s` der Sicht [param schiffe].
static func _schiff_daten(s: SchiffeLesesicht.SchiffSicht, schiffe: SchiffeLesesicht, welt: WeltLeser,
		texte: Callable) -> SchiffsPanel.Daten:
	var d: SchiffsPanel.Daten = SchiffsPanel.Daten.new()
	d.schiff_id = s.quelle
	d.ladung_teu = s.ladung_teu
	var klasse: int = String(s.klasse).to_int()
	d.klasse = _name(welt, texte, WeltLeser.ART_KLASSE, klasse)
	if welt.hat_kennung(WeltLeser.ART_KLASSE, klasse):
		d.kapazitaet_teu = welt.feld(WeltLeser.ART_KLASSE, klasse, &"kapazitaet")
	var unzugeteilt: bool = s.zustand == SchiffeLesesicht.ZUSTAND_UNZUGETEILT
	if unzugeteilt:
		d.zustand = SchiffsPanel.Zustand.UNZUGETEILT
	elif s.ausscheidend:
		d.zustand = SchiffsPanel.Zustand.AUSSCHEIDEND
	else:
		d.zustand = SchiffsPanel.Zustand.FAEHRT
	d.linie_id = SchiffsPanel.LINIE_KEINE if unzugeteilt else s.linie
	d.ueberfuehrung = s.zustand == SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG
	if unzugeteilt or s.ausscheidend:
		d.reede_hafen = _name(welt, texte, WeltLeser.ART_HAFEN, s.hafen)
	if not unzugeteilt and s.ziel_hafen > 0:
		d.ziel_hafen = _name(welt, texte, WeltLeser.ART_HAFEN, s.ziel_hafen)
	if s.t_ankunft != Linie.KEINE and s.t_ankunft >= schiffe.gueltig_ab_s:
		d.t_ankunft_s = s.t_ankunft - schiffe.gueltig_ab_s
	if not unzugeteilt:
		d.richtung = SchiffsPanel.RICHTUNG_HIN if s.richtung == Linie.Richtung.HIN else SchiffsPanel.RICHTUNG_ZURUECK
	return d


## Leser des Hafen-Panels `func(snapshot: Snapshot, hafen: int) -> HafenPanel.Daten`: Name aus den Weltdaten, wartende
## TEU (gesamt, Welt, eigene des [param besitzer]) und heute abgelieferte eigene TEU aus `fracht`, eigene Linien aus
## `liniennetz` (Name nach ihren Häfen, Lage als Wort aus [param linien_texte], ohne sie leer); Engpass-Felder aus [EngpassPaarSicht] von `engpass` (Kais, belegt, Kai-Last, `kais_noetig`,
## Warteschlange mit Vorgehen, Stau, Umsteiger, Bremse), die Gründe in der Reihenfolge der Engpassliste
## ([EngpassBesitzerSicht]), sonst aus Lage und Bremse (Kai zuerst, GDD Engpass Regel 13); Alterssicherung und Grenze der
## Umsteiger aus den Regeldaten von Engpass. `wartend_fremd` ist `wartend_gesamt − wartend_welt − wartend_eigen`
## (nicht unter 0). Eigene Schiffe am Hafen aus `schiffe` ([method _schiffe_am_hafen]). Klasse und Linie der wartenden Schiffe kommen aus `schiffe` und `liniennetz`; ohne diese Sichten
## bleiben sie leer. Die Ziele nennen wartende TEU aller Besitzer und die erste Linie des [param besitzer]. Ungültig ohne Register oder Befund.
static func hafen_leser(register: LesesichtRegister, befund: Object, texte: Callable = Callable(),
		besitzer: int = KommandoDienst.BESITZER_SPIELER, linien_texte: LinienPanel.Texte = null) -> Callable:
	if register == null or not (befund is LadeBefund) or (befund as LadeBefund).regeln == null:
		return Callable()
	var welt: WeltLeser = (befund as LadeBefund).regeln.welt
	var er: EngpassRegeldaten = (befund as LadeBefund).engpass_regeldaten
	return func(_snapshot: Snapshot, hafen: int) -> HafenPanel.Daten:
		var d: HafenPanel.Daten = HafenPanel.Daten.new()
		d.hafen = _name(welt, texte, WeltLeser.ART_HAFEN, hafen)
		if er != null:
			d.stau_dauer_s = er.stau_dauer_s
			d.grenze_b = er.umstieg_grenze_teu
		_engpass_eintragen(d, register.sicht(&"engpass") as EngpassRegisterLesesicht, besitzer, hafen)
		_warteschiffe_benennen(d, register, welt, texte)
		_schiffe_am_hafen(d, register, welt, texte, besitzer, hafen)
		var fracht: FrachtLesesicht = register.sicht(&"fracht") as FrachtLesesicht
		if fracht != null:
			d.jetzt = fracht.gueltig_ab_s
			d.wartend_gesamt = fracht.wartend_gesamt(hafen)
			d.wartend_welt = fracht.wartend_welt(hafen)
			d.wartend_eigen = fracht.wartend_besitzer(hafen, besitzer)
			d.abgeliefert_heute = fracht.abgeliefert_heute(besitzer, hafen)
		var netz: LiniennetzLesesicht = register.sicht(&"liniennetz") as LiniennetzLesesicht
		if fracht != null and netz != null:
			_ziele_eintragen(d, fracht, netz, welt, texte, besitzer, hafen)
		if netz != null:
			for l: int in netz.linien_je_hafen(hafen):
				var ls: LiniennetzLesesicht.LinienSicht = netz.linie(l)
				if ls != null and ls.besitzer == besitzer:
					d.eigene_linie = true
					var e: HafenPanel.LinienEintrag = HafenPanel.LinienEintrag.new()
					e.id = l
					e.linie = _linien_name(ls, welt, texte)
					e.lage = _lage_wort(ls, linien_texte)
					d.linien.append(e)
		d.wartend_fremd = maxi(d.wartend_gesamt - d.wartend_welt - d.wartend_eigen, 0)
		return d


# Ziele der wartenden Fracht aller Besitzer mit der ersten Linie im Netz von [param besitzer] (Fracht Regel 14, AC-65), nach
# Hafenkennung: Bei gleicher Menge behält das Panel diese Reihenfolge.
static func _ziele_eintragen(d: HafenPanel.Daten, fracht: FrachtLesesicht, netz: LiniennetzLesesicht, welt: WeltLeser,
		texte: Callable, besitzer: int, hafen: int) -> void:
	var je_ziel: Dictionary[int, int] = fracht.wartend_je_ziel(hafen)
	var kennungen: Array[int] = je_ziel.keys()
	kennungen.sort()
	for ziel: int in kennungen:
		var z: HafenPanel.Ziel = HafenPanel.Ziel.new()
		z.name = _name(welt, texte, WeltLeser.ART_HAFEN, ziel)
		z.teu = je_ziel[ziel]
		var linie: int = fracht.erste_linie_kennung(besitzer, hafen, ziel)
		if linie != FrachtLesesicht.KEIN_WEG:
			z.linie = _linien_name(netz.linie(linie), welt, texte)
		d.ziele.append(z)


# Engpass-Felder des Hafen-Panels aus der Paar-Sicht von (besitzer, hafen); ohne Sicht bleiben sie leer.
static func _engpass_eintragen(d: HafenPanel.Daten, engpass: EngpassRegisterLesesicht, besitzer: int,
		hafen: int) -> void:
	if engpass == null:
		return
	var p: EngpassPaarSicht = engpass.paar_sicht(besitzer, hafen)
	if p == null:
		return
	d.kais = p.kais
	d.belegt = p.belegt
	d.kai_last_pm = p.kai_last_pm
	d.kais_noetig = p.kais_noetig
	d.stau = p.stau_seit != EngpassPaarSicht.KEINE
	d.stau_seit = p.stau_seit if d.stau else 0
	d.wartend_b = p.wartend_b
	d.bremse_greift = p.bremse_greift
	for q: int in p.warteschlange:
		var w: HafenPanel.WarteSchiff = HafenPanel.WarteSchiff.new()
		w.schiff_id = q
		w.vorgehend = p.vorgehend.has(q)
		d.warteschlange.append(w)
	var b: EngpassBesitzerSicht = engpass.besitzer_sicht(besitzer)
	if b != null:
		for e: EngpassBesitzerSicht.Eintrag in b.engpaesse:
			if e.hafen == hafen:
				for g: EngpassBesitzerSicht.Grund in e.gruende:
					d.gruende.append(HafenPanel.Grund.KAI if g == EngpassBesitzerSicht.Grund.KAI else HafenPanel.Grund.UMSTIEG)
				return
	if p.lage == EngpassPaarSicht.Lage.KAI_ENGPASS:
		d.gruende.append(HafenPanel.Grund.KAI)
	if p.bremse == EngpassPaarSicht.Bremse.GEBREMST:
		d.gruende.append(HafenPanel.Grund.UMSTIEG)


# Klasse und Linie der wartenden Schiffe in [param d]; ein Schiff ohne Sicht bleibt ohne Namen.
static func _warteschiffe_benennen(d: HafenPanel.Daten, register: LesesichtRegister, welt: WeltLeser,
		texte: Callable) -> void:
	var schiffe: SchiffeLesesicht = register.sicht(&"schiffe") as SchiffeLesesicht
	var netz: LiniennetzLesesicht = register.sicht(&"liniennetz") as LiniennetzLesesicht
	if schiffe == null:
		return
	for w: HafenPanel.WarteSchiff in d.warteschlange:
		var s: SchiffeLesesicht.SchiffSicht = schiffe.schiff(w.schiff_id)
		if s == null:
			continue
		w.klasse = _name(welt, texte, WeltLeser.ART_KLASSE, String(s.klasse).to_int())
		if netz != null:
			w.linie = _linien_name(netz.linie(s.linie), welt, texte)


# Schiffe des [param besitzer], die an [param hafen] liegen, in [param d] (Schiffe und Reisen AC-54); Schiffe auf Fahrt oder
# Überführung liegen an keinem Hafen.
static func _schiffe_am_hafen(d: HafenPanel.Daten, register: LesesichtRegister, welt: WeltLeser, texte: Callable,
		besitzer: int, hafen: int) -> void:
	var schiffe: SchiffeLesesicht = register.sicht(&"schiffe") as SchiffeLesesicht
	if schiffe == null:
		return
	for s: SchiffeLesesicht.SchiffSicht in schiffe.schiffe():
		if s.besitzer != besitzer or s.hafen != hafen or not SCHIFF_LAGE_AM_HAFEN.has(s.zustand):
			continue
		var werte: SchiffsPanel.Daten = _schiff_daten(s, schiffe, welt, texte)
		var e: HafenPanel.SchiffEintrag = HafenPanel.SchiffEintrag.new()
		e.id = s.quelle
		e.klasse = werte.klasse
		e.lage = SCHIFF_LAGE_AM_HAFEN[s.zustand]
		e.ladung_teu = werte.ladung_teu
		e.kapazitaet_teu = werte.kapazitaet_teu
		d.schiffe.append(e)


## Quellen der Zeitzeile (EO Story 033): Schiffe aus der Sicht `schiffe` im [param register], Namen aus den Weltdaten über
## [param texte], Zeittexte aus [param zeiten]. `null` ohne Register oder Befund.
static func zeitzeile_quellen(register: LesesichtRegister, befund: Object, texte: Callable, besitzer: int,
		zeiten: ZeitrafferBildWerte) -> ZeitzeileText.Quellen:
	if register == null or not (befund is LadeBefund) or (befund as LadeBefund).regeln == null:
		return null
	var welt: WeltLeser = (befund as LadeBefund).regeln.welt
	var q: ZeitzeileText.Quellen = ZeitzeileText.Quellen.new()
	q.schiffe = func(_snapshot: Snapshot) -> Array[SchiffeLesesicht.SchiffSicht]:
		var sicht: SchiffeLesesicht = register.sicht(&"schiffe") as SchiffeLesesicht
		var leer: Array[SchiffeLesesicht.SchiffSicht] = []
		return sicht.schiffe() if sicht != null else leer
	q.besitzer = besitzer
	q.zeiten = zeiten
	q.texte = texte
	q.klasse_name = func(id: int) -> String: return _name(welt, texte, WeltLeser.ART_KLASSE, id)
	q.hafen_name = func(id: int) -> String: return _name(welt, texte, WeltLeser.ART_HAFEN, id)
	return q


## Leser der Infokarte `func(snapshot: Snapshot, linie: int) -> InfokarteFremdeLinie.Daten`: Hafennamen und Takt aus
## `liniennetz`, Schiffszahl aus `schiffe`, Name der Reederei aus `ki_name` des [param befund].
## Ungültig ohne Register oder Befund.
static func fremde_linie_leser(register: LesesichtRegister, befund: Object, texte: Callable = Callable()) -> Callable:
	if register == null or not (befund is LadeBefund) or (befund as LadeBefund).regeln == null:
		return Callable()
	var welt: WeltLeser = (befund as LadeBefund).regeln.welt
	return func(_snapshot: Snapshot, linie: int) -> InfokarteFremdeLinie.Daten:
		var d: InfokarteFremdeLinie.Daten = InfokarteFremdeLinie.Daten.new()
		d.linie_id = linie
		d.ki_name = (befund as LadeBefund).ki_name
		var netz: LiniennetzLesesicht = register.sicht(&"liniennetz") as LiniennetzLesesicht
		var ls: LiniennetzLesesicht.LinienSicht = netz.linie(linie) if netz != null else null
		if ls != null:
			d.takt_h = maxi(ls.takt_h, 0)
			for h: int in ls.haefen:
				d.haefen.append(_name(welt, texte, WeltLeser.ART_HAFEN, h))
		var schiffe: SchiffeLesesicht = register.sicht(&"schiffe") as SchiffeLesesicht
		if schiffe != null:
			d.schiffe = schiffe.schiffe_zugeteilt(linie)
		return d


## Quellen des Investieren-Blatts (Story 023 Teil E) aus den Lesesichten `investitionen` (Vorprüfung) und `engpass`
## (geltende Kaizahl für `kai_kaufen`), den Regeldaten von Investitionen (Kaipreis) und den Weltdaten (Häfen einer
## Region). Teil F: `streifen_zu` baut den Bestätigungsstreifen (Titel, Preis, Folge, „Nicht rückbaubar.“ bei Kai und
## Region; Wortlaute aus [param texte]); `schiffszahl_zu` bietet nach `schiff_kaufen` den Zähler der Linie an (die Linie
## aus den Nutzdaten, sonst die erste eigene Linie unter Bedarf, sonst die erste eigene), Ziel bis zur Zahl freier
## eigener Schiffe darüber; `eintraege` liefert die Häfen der Listeneinträge. `null` ohne Register oder Befund.
static func investieren_quellen(register: LesesichtRegister, befund: Object, texte: Callable,
		besitzer: int = KommandoDienst.BESITZER_SPIELER,
		bogen: Abrechnungsbogen.Werte = null) -> InvestierenBlatt.Quellen:
	if register == null or not (befund is LadeBefund) or (befund as LadeBefund).regeln == null:
		return null
	var lb: LadeBefund = befund as LadeBefund
	var welt: WeltLeser = lb.regeln.welt
	var kai_preis: int = lb.investitionen_regeldaten.kai_preis() if lb.investitionen_regeldaten != null else 0
	var q: InvestierenBlatt.Quellen = InvestierenBlatt.Quellen.new()
	q.vorpruefen = func(kommando: Kommando) -> StringName:
		var ls: InvestitionenLesesicht = register.sicht(&"investitionen") as InvestitionenLesesicht
		return ls.kauf_vorpruefen(besitzer, kommando) if ls != null else &""
	q.kai_kommando = func(hafen: int) -> Kommando:
		var engpass: EngpassRegisterLesesicht = register.sicht(&"engpass") as EngpassRegisterLesesicht
		var kais: int = engpass.kais(besitzer, hafen) if engpass != null else 0
		var k: Kommando = Kommando.new()
		k.besitzer = besitzer
		k.art = Investitionen.ART_KAI_KAUFEN
		k.nutzdaten = Investitionen.kai_nutzdaten(hafen, kais + 1, kai_preis)
		return k
	q.kai_preis = func() -> String: return _betrag(kai_preis, bogen)
	q.region_kommando = func(region: int) -> Kommando:
		var k: Kommando = Kommando.new()
		k.besitzer = besitzer
		k.art = Investitionen.ART_REGION_ERSCHLIESSEN
		k.nutzdaten = {Investitionen.NUTZ_REGION: region}
		return k
	q.region_haefen = func(region: int) -> PackedInt64Array:
		var r: PackedInt64Array = PackedInt64Array()
		if welt != null:
			for h: int in welt.haefen():
				if welt.feld(WeltLeser.ART_HAFEN, h, &"region_id") == region:
					r.append(h)
		return r
	var investitionen: Callable = func() -> InvestitionenLesesicht.BesitzerSicht:
		var ls: InvestitionenLesesicht = register.sicht(&"investitionen") as InvestitionenLesesicht
		return ls.besitzer_sicht(besitzer) if ls != null else null
	q.streifen_zu = func(kommando: Kommando) -> Bestaetigungsstreifen:
		var st: Bestaetigungsstreifen = _kauf_streifen(kommando, welt, texte, investitionen.call(),
				register.sicht(&"wirtschaft") as WirtschaftLesesicht, besitzer, lb.liniennetz_regeldaten, bogen)
		if st != null and kommando.art == InvestitionenKauf.ART_SCHIFF_KAUFEN:
			var klasse: int = kommando.nutzdaten[InvestitionenKauf.NUTZ_KLASSE]
			# IV-2: Der Streifen öffnet auch ohne Deckung, „Kaufen“ bleibt dann gesperrt; der Kern prüft beim Senden selbst.
			st.sperre_satz = func() -> String:
				var b: InvestitionenLesesicht.BesitzerSicht = investitionen.call()
				if b == null or not b.kasse_bekannt or b.schiff_gedeckt(klasse):
					return ""
				return String(texte.call(Wirtschaft.GRUND_KASSE_REICHT_NICHT)) if texte.is_valid() \
						else String(Wirtschaft.GRUND_KASSE_REICHT_NICHT)
		return st
	q.schiffe = func() -> Array[Dictionary]:
		return _schiffsklassen(investitionen.call(), welt, texte, bogen)
	q.kaufarten = func() -> Dictionary: return _kaufarten(investitionen.call(), bogen)
	q.schiff_kommando = func(hafen: int, klasse: int) -> Kommando:
		var k: Kommando = Kommando.new()
		k.besitzer = besitzer
		k.art = InvestitionenKauf.ART_SCHIFF_KAUFEN
		k.nutzdaten = InvestitionenKauf.schiff_nutzdaten(hafen, klasse)
		return k
	q.linien = func(hafen: int) -> Array[Dictionary]:
		return _linien_fuer_schiff(register, welt, texte, besitzer, hafen)
	q.schiffszahl_zu = func(kauf: Kommando) -> Dictionary:
		return _schiffszahl_zaehler(kauf, register, besitzer)
	var haefen_max: int = lb.liniennetz_regeldaten.haefen_je_linie_max() if lb.liniennetz_regeldaten != null \
			else LiniennetzRegeldaten.HAEFEN_MIN
	var kais_max: int = lb.investitionen_regeldaten.kais_max() if lb.investitionen_regeldaten != null else 0
	q.eintraege = func() -> Dictionary:
		return _investieren_eintraege(register, welt, besitzer, haefen_max, kais_max)
	q.grund_text = func(grund: StringName) -> String:
		return String(texte.call(grund)) if texte.is_valid() else String(grund)
	var linie_preis: int = InvestitionenFormeln.kaufpreis_linie(lb.investitionen_regeldaten) \
			if lb.investitionen_regeldaten != null else 0
	q.linie_preis = func() -> String: return _betrag(linie_preis, bogen)
	q.linie_kommando = func(haefen: PackedInt64Array, stufe: int) -> Kommando:
		var k: Kommando = Kommando.new()
		k.besitzer = besitzer
		k.art = Investitionen.ART_LINIE_KAUFEN
		k.nutzdaten = Investitionen.linie_nutzdaten(Array(haefen), stufe, linie_preis)
		# Linienkäufe tragen immer eine Eingriffs-ID (ADR-0005 §4); der Sender fordert sie an. Ganzzahl, denn das Journal
		# kodiert kein `bool` (Wertbaum) und lehnte das Kommando mit `nicht_gesichert` ab.
		k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = 1
		return k
	q.takt_stufen = func(haefen: PackedInt64Array) -> Array[Dictionary]:
		return _takt_stufen(lb, haefen)
	q.freie_schiffe = func() -> int:
		return _freie_schiffe(register.sicht(&"schiffe") as SchiffeLesesicht, besitzer)
	q.hafen_name = func(hafen: int) -> String: return _name(welt, texte, WeltLeser.ART_HAFEN, hafen)
	q.gekauft = func(kommando: Kommando) -> Dictionary: return _gekauft_texte(kommando, welt, texte, kais_max)
	return q


# Texte „Gekauft“ zum angenommenen Kauf [param kommando] (UX-Spec `investieren.md`, IZ1 A): `zeile`, `eintrag` und
# `unterzeile`; [param kais_max] ist die größte Kaizahl eines Hafens.
static func _gekauft_texte(kommando: Kommando, welt: WeltLeser, texte: Callable, kais_max: int) -> Dictionary:
	var d: Dictionary = kommando.nutzdaten
	match kommando.art:
		Investitionen.ART_KAI_KAUFEN:
			var werte: Dictionary = {"hafen": _name(welt, texte, WeltLeser.ART_HAFEN, int(d[Investitionen.NUTZ_HAFEN])),
					"n": d[Investitionen.NUTZ_ZAHL], "max": kais_max}
			return {"zeile": String(texte.call(&"eo_inv_gekauft_kai")).format(werte), "eintrag": "",
					"unterzeile": String(texte.call(&"eo_inv_gekauft_kai_unter")).format(werte)}
		Investitionen.ART_LINIE_KAUFEN:
			var namen: PackedStringArray = PackedStringArray()
			for h: Variant in d[Investitionen.NUTZ_HAEFEN]:
				namen.append(_name(welt, texte, WeltLeser.ART_HAFEN, int(h)))
			var werte: Dictionary = {"haefen": " – ".join(namen)}
			return {"zeile": String(texte.call(&"eo_inv_gekauft_linie")).format(werte),
					"eintrag": String(texte.call(&"eo_inv_gekauft_linie_eintrag")).format(werte),
					"unterzeile": String(texte.call(&"eo_inv_gekauft_wort"))}
	var region: String = _name(welt, texte, WeltLeser.ART_REGION, int(d[Investitionen.NUTZ_REGION]))
	return {"zeile": String(texte.call(&"eo_inv_gekauft_region")).format({"region": region}), "eintrag": "", "unterzeile": ""}


# Taktstufen aus den Regeldaten von [param lb] in der Reihenfolge ihres Index: `h` (Stunden) und `bedarf` (Schiffe für die
# Hafenfolge [param haefen] nach `schiffe_bedarf` von Liniennetz und Takt; -1 ohne Umlaufzeit).
static func _takt_stufen(lb: LadeBefund, haefen: PackedInt64Array) -> Array[Dictionary]:
	var aus: Array[Dictionary] = []
	if lb.liniennetz_regeldaten == null:
		return aus
	var bedarf: Array[int] = []
	if lb.schiffe_regeldaten != null and lb.regeln.welt != null:
		var folge: Array[int] = []
		folge.assign(Array(haefen))
		bedarf = SchiffeBedarf.new(Taktstufen.new(lb.liniennetz_regeldaten),
				SchiffeUmlaufQuelle.new(lb.regeln.welt, lb.schiffe_regeldaten)).bedarf_vorschau(folge)
	for takt_s: int in lb.liniennetz_regeldaten.takt_stufen_s():
		var i: int = aus.size()
		@warning_ignore("integer_division")
		aus.append({"h": takt_s / SEKUNDEN_JE_STUNDE, "bedarf": bedarf[i] if i < bedarf.size() else SchiffeBedarf.KEINE})
	return aus


# Schiffsklassen des Investieren-Blatts aus [param sicht], aufsteigend nach Kennung: `klasse`, `name`, `preis` und `fehlt`
# (Preis minus Kasse als Anzeigetext, leer bei Deckung oder unbekannter Kasse). Leer ohne Sicht.
static func _schiffsklassen(sicht: InvestitionenLesesicht.BesitzerSicht, welt: WeltLeser, texte: Callable,
		bogen: Abrechnungsbogen.Werte) -> Array[Dictionary]:
	var aus: Array[Dictionary] = []
	if sicht == null:
		return aus
	var klassen: Array[int] = sicht.preis_schiff.keys()
	klassen.sort()
	for klasse: int in klassen:
		var preis: int = sicht.preis_schiff[klasse]
		var fehlt: bool = sicht.kasse_bekannt and not sicht.schiff_gedeckt(klasse)
		aus.append({"klasse": klasse, "name": _name(welt, texte, WeltLeser.ART_KLASSE, klasse),
				"preis": _betrag(preis, bogen), "fehlt": _fehlbetrag(preis - sicht.kasse, bogen) if fehlt else ""})
	return aus


# Preis und Fehlbetrag von Linie, Kai und nächster Region ([member InvestierenBlatt.Quellen.kaufarten]).
static func _kaufarten(sicht: InvestitionenLesesicht.BesitzerSicht, bogen: Abrechnungsbogen.Werte) -> Dictionary:
	if sicht == null:
		return {}
	var aus: Dictionary = {
		Investitionen.ART_LINIE_KAUFEN: _kaufart(sicht, sicht.preis_linie, sicht.gedeckt_linie, bogen),
		Investitionen.ART_KAI_KAUFEN: _kaufart(sicht, sicht.preis_kai, sicht.gedeckt_kai, bogen)}
	if sicht.preis_naechste_region != InvestitionenLesesicht.KEIN_PREIS:
		aus[Investitionen.ART_REGION_ERSCHLIESSEN] = _kaufart(sicht, sicht.preis_naechste_region, sicht.gedeckt_region,
				bogen)
	return aus


static func _kaufart(sicht: InvestitionenLesesicht.BesitzerSicht, preis: int, gedeckt: bool,
		bogen: Abrechnungsbogen.Werte) -> Dictionary:
	return {"preis": _betrag(preis, bogen),
			"fehlt": _fehlbetrag(preis - sicht.kasse, bogen) if sicht.kasse_bekannt and not gedeckt else ""}


# Fehlbetrag auf ganzes Geld aufgerundet: Fehlt ein Bruchteil, stünde sonst „fehlen 0“ an einem gesperrten Kauf.
static func _fehlbetrag(roh: int, bogen: Abrechnungsbogen.Werte) -> String:
	if bogen == null or bogen.geld_skala <= 1:
		return _betrag(roh, bogen)
	return _betrag(roh + posmod(-roh, bogen.geld_skala), bogen)


# Eigene Linien für ein Schiff in [param hafen] (UX-Spec `investieren.md`, NS A): größter Fehlbedarf zuerst, dann nach
# Nähe (kürzeste Distanz von [param hafen] zu einem Hafen der Linie, 0 für eine Linie mit diesem Hafen), dann Kennung.
static func _linien_fuer_schiff(register: LesesichtRegister, welt: WeltLeser, texte: Callable, besitzer: int,
		hafen: int) -> Array[Dictionary]:
	var aus: Array[Dictionary] = []
	var netz: LiniennetzLesesicht = register.sicht(&"liniennetz") as LiniennetzLesesicht
	var schiffe: SchiffeLesesicht = register.sicht(&"schiffe") as SchiffeLesesicht
	if netz == null or schiffe == null:
		return aus
	for ls: LiniennetzLesesicht.LinienSicht in netz.linien():
		if ls.besitzer != besitzer or ls.status != Linie.Status.AKTIV:
			continue
		var zahl: int = schiffe.schiffe_zugeteilt(ls.quelle)
		var weit: int = 0 if ls.haefen.has(hafen) else -1
		for h: int in ls.haefen:
			if weit != 0 and welt.hat_distanz(hafen, h):
				weit = welt.distanz(hafen, h) if weit < 0 else mini(weit, welt.distanz(hafen, h))
		aus.append({"linie": ls.quelle, "name": _linien_name(ls, welt, texte), "schiffe": zahl,
				"bedarf": ls.schiffe_bedarf, "fehlt": maxi(ls.schiffe_bedarf - zahl, 0), "weit": weit})
	aus.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["fehlt"] != b["fehlt"]:
			return a["fehlt"] > b["fehlt"]
		if a["weit"] != b["weit"]:
			return b["weit"] < 0 or (a["weit"] >= 0 and a["weit"] < b["weit"])
		return a["linie"] < b["linie"])
	return aus


# Zahl der unzugeteilten Schiffe des [param besitzer]; 0 ohne Sicht.
static func _freie_schiffe(schiffe: SchiffeLesesicht, besitzer: int) -> int:
	var frei: int = 0
	if schiffe != null:
		for s: SchiffeLesesicht.SchiffSicht in schiffe.schiffe():
			if s.besitzer == besitzer and s.zustand == SchiffeLesesicht.ZUSTAND_UNZUGETEILT:
				frei += 1
	return frei


# Geldbetrag [param roh] in der Anzeigeskala wie in Kontor und Bogen; ohne [param bogen] die Rohzahl.
static func _betrag(roh: int, bogen: Abrechnungsbogen.Werte) -> String:
	return Abrechnungsbogen.betrag(roh, bogen) if bogen != null else str(roh)


# Bestätigungsstreifen zum Kauf [param kommando] (UX-Spec `investieren.md`, Komponente Bestätigungsstreifen): Titel,
# Preis, bei Linie Hafenfolge und Takt (aus [param netz]), bei Kai die Kaizahl danach, bei Kai und Region „Nicht rückbaubar.“. Trägt [param wirtschaft] ein Konto für
# [param besitzer], steht statt „Preis …“ die Zeile „Preis … · Kasse danach …“ (`eo_inv_preis_kasse`, Platzhalter
# `preis`, `kasse`, `danach`; Wireframe Streifen). `null` für fremde Kommandoarten.
static func _kauf_streifen(kommando: Kommando, welt: WeltLeser, texte: Callable,
		sicht: InvestitionenLesesicht.BesitzerSicht, wirtschaft: WirtschaftLesesicht = null,
		besitzer: int = KommandoDienst.BESITZER_SPIELER, netz: LiniennetzRegeldaten = null,
		bogen: Abrechnungsbogen.Werte = null) -> Bestaetigungsstreifen:
	var t: Callable = func(schluessel: StringName, werte: Dictionary = {}) -> String:
		var roh: String = String(texte.call(schluessel)) if texte.is_valid() else String(schluessel)
		return roh.format(werte)
	var mit_kasse: bool = wirtschaft != null and wirtschaft.hat_konto(besitzer)
	var kasse: int = wirtschaft.kasse_von(besitzer) if mit_kasse else 0
	# Preiszeile; mit Konto zusätzlich die Kasse und die Kasse nach dem Kauf (Anzeige, kein Buchungswert).
	var preis_zeile: Callable = func(preis: int) -> String:
		if mit_kasse:
			return t.call(&"eo_inv_preis_kasse", {"preis": _betrag(preis, bogen), "kasse": _betrag(kasse, bogen),
					"danach": _betrag(kasse - preis, bogen)})
		return t.call(&"eo_inv_preis", {"preis": _betrag(preis, bogen)})
	var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
	st.art = kommando.art
	st.ausfuehren_text = t.call(EoInvestierenBlattKnoten.T_KAUFEN)
	st.abbrechen_text = t.call(EoInvestierenBlattKnoten.T_ABBRECHEN)
	var z: PackedStringArray = PackedStringArray()
	match kommando.art:
		Investitionen.ART_KAI_KAUFEN:
			var hafen: int = kommando.nutzdaten.get(Investitionen.NUTZ_HAFEN, 0)
			z.append(t.call(&"eo_inv_kai_titel", {"hafen": _name(welt, texte, WeltLeser.ART_HAFEN, hafen)}))
			z.append(preis_zeile.call(int(kommando.nutzdaten.get(Investitionen.NUTZ_KAUFPREIS, 0))))
			z.append(t.call(&"eo_inv_kai_zahl", {"n": kommando.nutzdaten.get(Investitionen.NUTZ_ZAHL, 0)}))
			st.schluss_zeile = t.call(&"eo_inv_nicht_rueckbaubar")
		Investitionen.ART_LINIE_KAUFEN:
			var namen: PackedStringArray = PackedStringArray()
			for h: Variant in kommando.nutzdaten.get(Investitionen.NUTZ_HAEFEN, []):
				namen.append(_name(welt, texte, WeltLeser.ART_HAFEN, int(h)))
			z.append(t.call(&"eo_inv_linie_titel", {"haefen": " – ".join(namen)}))
			z.append(preis_zeile.call(int(kommando.nutzdaten.get(Investitionen.NUTZ_KAUFPREIS, 0))))
			var stufe: int = int(kommando.nutzdaten.get(Investitionen.NUTZ_STUFE, -1))
			var stufen: Array[int] = netz.takt_stufen_s() if netz != null else ([] as Array[int])
			if stufe >= 0 and stufe < stufen.size():
				@warning_ignore("integer_division")
				z.append(t.call(&"eo_inv_linie_takt", {"h": stufen[stufe] / SEKUNDEN_JE_STUNDE}))
		Investitionen.ART_REGION_ERSCHLIESSEN:
			var region: int = kommando.nutzdaten.get(Investitionen.NUTZ_REGION, 0)
			z.append(t.call(&"eo_inv_region_titel", {"region": _name(welt, texte, WeltLeser.ART_REGION, region)}))
			if sicht != null and sicht.preis_naechste_region != InvestitionenLesesicht.KEIN_PREIS:
				z.append(preis_zeile.call(sicht.preis_naechste_region))
			st.schluss_zeile = t.call(&"eo_inv_nicht_rueckbaubar")
		InvestitionenKauf.ART_SCHIFF_KAUFEN:
			var klasse: int = kommando.nutzdaten.get(InvestitionenKauf.NUTZ_KLASSE, 0)
			var ort: Dictionary = {"hafen": _name(welt, texte, WeltLeser.ART_HAFEN,
					int(kommando.nutzdaten.get(InvestitionenKauf.NUTZ_HAFEN, 0)))}
			st.eintrag_text = t.call(&"eo_inv_hafen_aendern", ort)
			z.append(t.call(&"eo_inv_schiff_titel", {"klasse": _name(welt, texte, WeltLeser.ART_KLASSE, klasse)}))
			if sicht != null and sicht.preis_schiff.has(klasse):
				z.append(preis_zeile.call(int(sicht.preis_schiff[klasse])))
			z.append(t.call(&"eo_inv_schiff_reede", ort))
		_:
			return null
	st.zeilen = z
	return st


# Zähler „Nach dem Schiffskauf“ zu [param kauf]: Linie aus den Nutzdaten (`linie`), sonst die erste eigene Linie unter
# Bedarf, sonst die erste eigene; `max` = zugeteilt + freie eigene Schiffe + 1 (das gekaufte). Leer ohne eigene Linie.
static func _schiffszahl_zaehler(kauf: Kommando, register: LesesichtRegister, besitzer: int) -> Dictionary:
	var netz: LiniennetzLesesicht = register.sicht(&"liniennetz") as LiniennetzLesesicht
	var schiffe: SchiffeLesesicht = register.sicht(&"schiffe") as SchiffeLesesicht
	if netz == null or schiffe == null:
		return {}
	var linie: int = int(kauf.nutzdaten.get(SchiffeApi.NUTZ_LINIE, 0)) if kauf != null else 0
	if linie == 0:
		var erste: int = 0
		for ls: LiniennetzLesesicht.LinienSicht in netz.linien():
			if ls.besitzer != besitzer:
				continue
			if erste == 0:
				erste = ls.quelle
			if ls.schiffe_bedarf != LiniennetzLesesicht.KEINE and schiffe.schiffe_zugeteilt(ls.quelle) < ls.schiffe_bedarf:
				linie = ls.quelle
				break
		if linie == 0:
			linie = erste
	if linie == 0:
		return {}
	var frei: int = _freie_schiffe(schiffe, besitzer)
	var aktuell: int = schiffe.schiffe_zugeteilt(linie)
	var l: int = linie
	return {
		"aktuell": aktuell, "min": 0, "max": aktuell + frei + 1,
		"kommando_zu": func(ziel: int) -> Kommando:
			var k: Kommando = Kommando.new()
			k.besitzer = besitzer
			k.art = SchiffeApi.ART_SCHIFFSZAHL_SETZEN
			k.nutzdaten = {SchiffeApi.NUTZ_LINIE: l, SchiffeApi.NUTZ_SOLL: ziel}
			return k,
	}


# Häfen der Listeneinträge des Investieren-Blatts: wählbar = erschlossene Häfen, hohl = erschlossene mit `kais_max`
# Kais, Region = erste Region der Weltdaten, die [param besitzer] noch nicht erschlossen hat (0 = keine).
static func _investieren_eintraege(register: LesesichtRegister, welt: WeltLeser, besitzer: int, haefen_max: int,
		kais_max: int) -> Dictionary:
	var ls: InvestitionenLesesicht = register.sicht(&"investitionen") as InvestitionenLesesicht
	if ls == null or welt == null:
		return {}
	var engpass: EngpassRegisterLesesicht = register.sicht(&"engpass") as EngpassRegisterLesesicht
	var waehlbar: PackedInt64Array = PackedInt64Array()
	var nicht: PackedInt64Array = PackedInt64Array()
	var hohl: PackedInt64Array = PackedInt64Array()
	for h: int in welt.haefen():
		if not ls.erschlossen(besitzer, h):
			nicht.append(h)
			continue
		waehlbar.append(h)
		if engpass != null and kais_max > 0 and engpass.kais(besitzer, h) >= kais_max:
			hohl.append(h)
	var region: int = 0
	var b: InvestitionenLesesicht.BesitzerSicht = ls.besitzer_sicht(besitzer)
	for r: int in welt.regionen():
		if b == null or not b.regionen.has(r):
			region = r
			break
	return {"waehlbar": waehlbar, "nicht_erschlossen": nicht, "hohl": hohl, "region": region,
			"haefen_min": LiniennetzRegeldaten.HAEFEN_MIN, "haefen_max": haefen_max}


## Hafen eines Brennpunkts `func(brennpunkt: int) -> int` für die Hafenwahl. Die Karte meldet einen Brennpunkt mit der
## Kennung seines Hafens bzw. seiner Linie (wie [method Oberflaeche.brennpunkt_sheet_oeffnen]): steht in der aktuellen
## Liste aus [param liste] ein Hafen-Brennpunkt mit dieser Kennung, ist sie der Hafen; sonst
## [constant Hafenwahl.KEIN_HAFEN] (Brennpunkt an einer Linie oder keine Liste).
static func brennpunkt_hafen_quelle(liste: Callable) -> Callable:
	return func(brennpunkt: int) -> int:
		if not liste.is_valid():
			return Hafenwahl.KEIN_HAFEN
		for bp: Brennpunkt in (liste.call(null) as BrennpunktListe).eintraege:
			if bp.hafen != 0 and bp.hafen == brennpunkt:
				return bp.hafen
		return Hafenwahl.KEIN_HAFEN


## Gründe-Quelle `func(grund: StringName) -> String` mit den Sätzen von Schiffe und Reisen
## ([method SchiffsPanel.ablehnung_text]); leer für fremde Gründe und für `zu_wenig_schiffe` (der Satz braucht die Zahl
## freier Schiffe, die nur der Linien-Leser kennt). Für [method Oberflaeche.grund_quelle_voranstellen].
static func schiffs_gruende_quelle(schiffs_texte: SchiffsPanel.Texte) -> Callable:
	return func(grund: StringName) -> String:
		if grund == SchiffsPanel.GRUND_ZU_WENIG:
			return ""
		return SchiffsPanel.ablehnung_text(schiffs_texte, grund)


# Name des Eintrags [param id] der Art [param art]: Textschlüssel der Weltdaten über [param texte]; leer ohne beides.
static func _name(welt: WeltLeser, texte: Callable, art: StringName, id: int) -> String:
	if welt == null or not texte.is_valid():
		return ""
	var schluessel: StringName = welt.text_schluessel(art, id)
	return "" if schluessel == &"" else String(texte.call(schluessel))


## Felder des Brennpunkt-Sheets `func(brennpunkt: Brennpunkt) -> Array[Kommando]` über
## [method HostBrennpunktTexte.felder] (auch die mangels Schiff gesperrten) mit den Katalog-Sichten der Brennpunkte-Adapter, den Regeln aus
## [param befund] und [param kommandos] (wirkungsfreies Prüfen). Ungültig ohne Register, Befund oder Regeln.
static func kandidaten_quelle(register: LesesichtRegister, befund: Object, kommandos: KommandoPort) -> Callable:
	return _katalog_quelle(register, befund, kommandos, HostBrennpunktTexte.felder)


## Quellen der Wortlaute in Brennpunktliste und Brennpunkt-Sheet ([HostBrennpunktTexte]); [param haefen] und
## [param linien] sind die Leser der Panels. Ohne Register, Befund oder Regeln bleiben die Sichten `null`.
static func brennpunkt_text_quellen(register: LesesichtRegister, befund: Object, texte: Callable, haefen: Callable,
		linien: Callable, hafen_texte: HafenPanel.Texte) -> HostBrennpunktTexte.Quellen:
	var q := HostBrennpunktTexte.Quellen.new()
	q.texte = texte
	q.hafen = haefen
	q.linie = linien
	q.hafen_texte = hafen_texte
	if register != null and befund is LadeBefund:
		var adapter: HostBrennpunkte.Adapter = HostBrennpunkte.bauen(register, befund as LadeBefund)
		if adapter != null:
			q.quellen = adapter.quellen
			q.sichten = adapter.sichten
		q.regeln = (befund as LadeBefund).brennpunkte_regeln
	return q


## N18-Hinweis einer Maßnahme `func() -> String`: das Fenster, dessen Nachweis der nächste Eingriff verdrängt; leer ohne
## (Nachweis, TR-nachweis-017). [param zeit_text] liefert die Uhrzeit des Fensterbeginns.
static func verdraengt_quelle(port: LesesichtPort, satz: NachweisSatz, zeit_text: Callable) -> Callable:
	return func() -> String:
		return Bestaetigungsstreifen.nachweis_zeile(port,
				func(beginn_s: int) -> String: return satz.hinweis_verdraengt(zeit_text.call(beginn_s)))


## Verweise des Brennpunkt-Sheets auf Investitionen `func(brennpunkt: Brennpunkt) -> Array[StringName]` über
## [method BrennpunkteLesesicht.verweise]. Ungültig ohne Register, Befund oder Regeln.
static func verweise_quelle(register: LesesichtRegister, befund: Object, kommandos: KommandoPort) -> Callable:
	return _katalog_quelle(register, befund, kommandos, BrennpunkteLesesicht.verweise)


# Bindet [param lesen] (`func(brennpunkt, sichten, regeln, kommandos) -> Array`) an Sichten, Regeln und Kommandoport.
static func _katalog_quelle(register: LesesichtRegister, befund: Object, kommandos: KommandoPort,
		lesen: Callable) -> Callable:
	if register == null or not (befund is LadeBefund) or kommandos == null:
		return Callable()
	var lb: LadeBefund = befund as LadeBefund
	var a: HostBrennpunkte.Adapter = HostBrennpunkte.bauen(register, lb)
	if a == null or lb.brennpunkte_regeln == null:
		return Callable()
	var regeln: BrennpunkteRegeln = lb.brennpunkte_regeln
	var sichten: BrennpunktKatalogSichten = a.sichten
	return func(brennpunkt: Brennpunkt) -> Array:
		return lesen.call(brennpunkt, sichten, regeln, kommandos)
