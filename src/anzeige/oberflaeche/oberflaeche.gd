## Darstellungsknoten der Entscheidungs-Oberfläche, System 17 (EO Story 001; GDD Regeln 2, 17, Zustand Einstieg;
## ADR-0007 §1, §2, §7; TR-oberflaeche-001, TR-oberflaeche-012).
##
## Der Host übergibt über [method einrichten] den [LesesichtPort], den [KommandoPort], den [PrognosePort], die [Karte], die
## Textquelle und die Quelle der Brennpunkte. Nur dieser Knoten hält `KommandoPort` und `PrognosePort` (ADR-0007 §2). In jedem
## [method _process] holt er genau einmal [method LesesichtPort.snapshot] und liest in diesem Bild nur daraus.
##
## Er hält nur Darstellungszustand: offene Oberfläche, Hervorhebung, Ziel des Nah/Welt-Knopfs. Kartentreffer verteilt er
## nach Regel 17; [EingabeSperre] regelt, wann Tipps und Treffer nichts bewirken. Offene Sheets hält der [SheetStapel]
## (Story 004, Regeln 5, 6, 20): jede Änderung meldet `sheet_oben` an die Karte, Schließen beendet Fokus, Linienfilter,
## Hafenauswahl oder Hafenwahl. Die Sheets sind Hüllen; ihren Inhalt bauen die Stories 008 bis 018.
##
## Oben steht das [Hinweisband] (Story 021, Regel 21); es liest die [SpielstandLesesicht] einmal je Bild. Jede Änderung,
## ob es steht, meldet die Oberfläche an die Karte ([method Karte.hinweisband_steht]). Ein Tipp aufs Band öffnet das
## [MenueSpielstand] als Ebene 1, [method spielstand_aus_kontor] als Ebene 2; seine Wahl reicht die Oberfläche über
## [signal spielstand_eintrag_gewaehlt] und [signal spielstand_bestaetigung_gewuenscht] nach außen.
##
## Jedes Sheet im Stapel hat einen [KommandoWeg] ([method kommando_weg]; Story 005, Einhängen Story 006). Die Oberfläche
## reicht ihm je Bild Snapshot-ID, Kernzustand aus [method LesesichtPort.kern_status] und Zeit herein (Regel 12: außerhalb
## von Live sind alle Primärknöpfe gesperrt mit „Netz holt auf“, nach der Rückkehr prüft der Weg neu). Solange ein Weg auf
## das Journal wartet, wirken Griff, „‹ Zurück“, Systemgeste und Kartentreffer nicht (Regel 11). Ein neuer Besuch
## ([method neuer_besuch]) schließt den Stapel und verwirft jede Wahl ohne Kommando. Den Bestätigungsstreifen (Story 009)
## öffnet [method streifen_oeffnen]; Griff, Treffer und „‹ Zurück“ brechen ihn ohne Kauf ab (Regel 5).
##
## Die [FolgeNachZeitraffer] (Story 010, Regel 18): [method lauf_beginnt] verdeckt Leiste und Sheets bis
## [method ende_der_rueckkehr] (Signal `ende_der_rueckkehr` von 16 über [method zeitraffer_verbinden]); dann wartet sie
## einen Nachweis ab (Schließzeiten vom Host über [method nachweis_schliesszeiten_setzen]) und öffnet Abrechnungsbogen
## und Brennpunktliste. Das Dispo-Band ([method dispo_band_steht], Regel 22) steht nur im Kopf von Kontor und Bogen.
class_name Oberflaeche
extends Control

const SheetZug := preload("res://src/anzeige/oberflaeche/sheet_zug.gd")

## Treffer-Art der Karte: Kerbe des Nachweises (Karte Regel 15).
const TREFFER_KERBE: StringName = &"kerbe"
## Treffer-Art der Karte: Brennpunkt.
const TREFFER_BRENNPUNKT: StringName = &"brennpunkt"
## Ort eines Brennpunkt-Treffers, zweite Kennung der Meldung `brennpunkt` (Karte sendet [kennung, ort]): ein Hafen.
const BRENNPUNKT_ORT_HAFEN: int = Karte.BRENNPUNKT_ORT_HAFEN
## Ort eines Brennpunkt-Treffers: eine Linie.
const BRENNPUNKT_ORT_LINIE: int = Karte.BRENNPUNKT_ORT_LINIE
## Ort unbekannt (Meldung mit nur einer Kennung): erst Hafen, dann Linie.
const BRENNPUNKT_ORT_OFFEN: int = -1
## Treffer-Art der Karte: Hafen.
const TREFFER_HAFEN: StringName = &"hafen"
## Treffer-Art der Karte: eigene Linie (auch ein Rumpf der Linie).
const TREFFER_EIGENE_LINIE: StringName = &"eigene_linie"
## Treffer-Art der Karte: fremde Linie.
const TREFFER_FREMDE_LINIE: StringName = &"fremde_linie"
## Treffer-Art der Karte: leer.
const TREFFER_LEER: StringName = &"leer"

## Oberfläche: Sheet mit den Ergebniskarten des Nachweises.
const ERGEBNISKARTEN: StringName = &"ergebniskarten"
## Oberfläche: Brennpunkt-Sheet.
const BRENNPUNKT: StringName = &"brennpunkt"
## Oberfläche: Hafen-Panel.
const HAFEN: StringName = &"hafen"
## Oberfläche: Linien-Panel.
const LINIE: StringName = &"linie"
## Anteil der Bildhöhe, den das Sheet der Kerbe höchstens deckt, solange die Karte eine Bahn zeigt (Nachweis, Game Feel
## „Liste → Karte“: „halbe Höhe“).
const HALBE_HOEHE: float = 0.5
## Textschlüssel des Hinweises „Ohne eigenen Nachweis: …“.
const S_OHNE_NACHWEIS: StringName = &"bm_ohne_nachweis"
## Textschlüssel der Titelzeile der Brennpunktliste.
const S_TITEL_LISTE: StringName = &"bm_titel_liste"
## Textschlüssel eines bearbeiteten Eintrags der Brennpunktliste.
const S_GESETZT: StringName = &"bm_gesetzt"
## Oberfläche: Infokarte der fremden Linie (ohne Knöpfe).
const INFOKARTE_FREMDE_LINIE: StringName = &"infokarte_fremde_linie"
## Oberfläche: Brennpunktliste.
const BRENNPUNKTLISTE: StringName = &"brennpunktliste"
## Oberfläche: Kontor.
const KONTOR: StringName = &"kontor"
## Oberfläche: Schiffs-Panel (nur Ebene 2).
const SCHIFF: StringName = &"schiff"
## Oberfläche: Abrechnungsbogen.
const ABRECHNUNGSBOGEN: StringName = &"abrechnungsbogen"
## Oberfläche: Kredit-Sheet.
const KREDIT: StringName = &"kredit"
## Oberfläche: Tilgen-Sheet.
const TILGEN: StringName = &"tilgen"
## Oberfläche: Darstellung.
const DARSTELLUNG: StringName = &"darstellung"
## Oberfläche: Grundsätze-Blatt.
const GRUNDSAETZE: StringName = &"grundsaetze"
## Oberfläche: Investieren-Blatt.
const INVESTIEREN: StringName = &"investieren"
## Oberfläche: Nach dem Schiffskauf.
const NACH_SCHIFFSKAUF: StringName = &"nach_schiffskauf"
## Oberfläche: Was ist neu.
const NEUIGKEITEN: StringName = &"neuigkeiten"
## Oberfläche: Menü Spielstand.
const SPIELSTAND: StringName = &"spielstand"
## Keine Oberfläche offen (Zustand Ruhe).
const KEINE: StringName = &""
## Aktion „Neu laden“ der Sperre über der Karte ([constant SpielstandLesesicht.SPERRE_AKTIONEN]).
const AKTION_NEU_LADEN: StringName = &"neu_laden"
## Sheets des Spielstands mit eigenem Inhalt und eigenem unteren Rand (Story 032).
const SPIELSTAND_SHEETS: Array[StringName] = [EoSpielstandSheets.EXPORT, EoSpielstandSheets.IMPORT, EoSpielstandSheets.TEXT,
		EoSpielstandSheets.VERGLEICH, EoSpielstandSheets.NEUE_WELT, EoSpielstandSheets.MESSUNG]

## Ziel von „Hervorheben“: die Leiste.
const HERVORHEBEN_LEISTE: StringName = &"leiste"
## Ziel von „Hervorheben“: das Hinweisband.
const HERVORHEBEN_HINWEISBAND: StringName = &"hinweisband"
## Ziel von „Hervorheben“: die Prognose-Zeile im Brennpunkt-Sheet.
const HERVORHEBEN_PROGNOSE_ZEILE: StringName = &"prognose_zeile"

## Die offene Oberfläche hat gewechselt; [param art] ist [constant KEINE], wenn der Stapel geschlossen ist.
signal oberflaeche_gewechselt(art: StringName, kennung: int)
## Ein Ruf „Hervorheben“ hat das Ziel gesetzt; [constant KEINE] hebt es auf.
signal hervorhebung_gewechselt(ziel: StringName)
## Im Menü Spielstand wurde ein Eintrag gewählt, der ohne Rückfrage wirkt (Export, Import; Ablauf: Epic Spielstand).
signal spielstand_eintrag_gewaehlt(eintrag: StringName)
## Im Menü Spielstand wurde ein Eintrag gewählt, vor dem der Bestätigungsstreifen steht (Neue Welt; Regel 7, Story 009).
signal spielstand_bestaetigung_gewuenscht(eintrag: StringName)
## Spielstand-Sheets (Story 032, [EoSpielstandSheets]): „Datei sichern / teilen“ getippt.
signal spielstand_export_datei_getippt()
## „Als Text kopieren“ getippt.
signal spielstand_export_text_getippt()
## „Datei wählen“ getippt.
signal spielstand_import_datei_getippt()
## „Prüfen“ getippt mit dem eingefügten [param text]; das Sheet wartet auf die Antwort des Hosts.
signal spielstand_import_text_geprueft(text: String)
## „Ersetzen“ getippt; das Sheet wartet auf die Antwort des Hosts.
signal spielstand_ersetzen_bestaetigt()
## Der Vergleich ist ohne „Ersetzen“ verlassen.
signal spielstand_ersetzen_abgebrochen()
## „Neue Welt“ im Streifen getippt; das Sheet wartet auf die Antwort des Hosts.
signal spielstand_neue_welt_bestaetigt()
## Der Streifen „Neue Welt“ ist ohne Bestätigung verlassen.
signal spielstand_neue_welt_abgebrochen()
## „Diese Welt zuerst exportieren“ getippt.
signal spielstand_zuerst_exportieren_getippt()
## „Neu laden“ in der Sperre über der Karte getippt ([SpielstandSperre]); der Host lädt die Seite neu.
signal spielstand_neu_laden_getippt()
## Die Sperre über der Karte („Woanders geöffnet“, „Sichern hängt“) steht jetzt ([param steht]) oder ist weg.
signal spielstand_sperre_gewechselt(steht: bool)
## Kontor-Eintrag „Einstieg wiederholen“ wurde getippt (Einstieg Regel 13); der Host leitet an 19 weiter.
signal einstieg_wiederholen_gewuenscht

@onready var _leiste: Leiste = $Leiste
@onready var _hinweisband: Hinweisband = $Hinweisband
@onready var _zeitzeile: EoZeitzeile = $Zeitzeile
@onready var _sheet: Control = $Sheet
# Blätter ohne eigene Titelzeile und der Schlüssel ihres Titels in [Abrechnungsbogen.Werte] (wie der Eintrag im Kontor).
const _TITEL_OHNE_ZEILE: Dictionary[StringName, String] = {INVESTIEREN: "investieren", DARSTELLUNG: "darstellung",
		SPIELSTAND: "spielstand"}

@onready var _menue: MenueSpielstand = $Sheet/MenueSpielstand
@onready var _spielstand_sperre: SpielstandSperre = $SpielstandSperre
@onready var _querformat: QuerformatHinweis = $QuerformatEbene
@onready var _sperre: EingabeSperre = $EingabeSperre

## Inhalt der Tippflächen im Spielstand-Sheet, `func(kennung: int) -> PackedByteArray` mit den Kennungen
## `PlattformPort.TIPPFLAECHE_*` (ADR-0009 §13); setzt der Host. Ungültig ohne Host.
var spielstand_inhalt: Callable = Callable()

var _lesesicht: LesesichtPort = null
var _kommandos: KommandoPort = null
var _prognose: PrognosePort = null
var _karte: Karte = null
var _brennpunkte_quelle: Callable = Callable()
var _snapshot: Snapshot = null
var _stapel: SheetStapel = null
var _masse: OberflaecheMasse = null
# Ziehen am Griff (Regel 6); entsteht in [method _ready].
var _zug: SheetZug = null
# Karten-Ruf der Ebene 1, den das Schließen des Stapels beendet (Regel 6); KEINE ohne.
var _karten_ruf: StringName = KEINE
# Zuletzt an die Karte gemeldete gewählte Prognose aus Linien-Panel oder Grundsätze-Blatt (Karte Story 021).
var _panel_wahl: Array = [Karte.WAHL_KEINE, -1, 0]
var _hervorgehoben: StringName = KEINE
var _plattform: PlattformPort = null
# Zuletzt an die Karte gemeldet: steht das Hinweisband?
var _band_steht: bool = false
# Hat [method einrichten] Lesesicht und Werte des Bands bekommen? Sonst bleibt das Band aus.
var _band_eingerichtet: bool = false
# Kommandoweg je Sheet im Stapel (Story 006).
var _wege: Dictionary[Sheet, KommandoWeg] = {}
var _weg_werte: KommandoWeg.Werte = null
var _texte: Callable = Callable()
var _grund_text: Callable = Callable()
var _zeit_ms: Callable = Time.get_ticks_msec
var _kern_zustand: StringName = KernZustand.LIVE
var _folge: FolgeNachZeitraffer = FolgeNachZeitraffer.new()
# Ebene-1-Sheet des laufenden Folge-Schritts; verlässt es den Stapel, endet die Folge (Regel 18).
var _folge_sheet: Sheet = null
var _zeitraffer: Object = null
var _im_lauf: bool = false
var _nachweis_quelle: Callable = Callable()
var _stichtag_quelle: Callable = Callable()
var _stichtage_quelle: Callable = Callable()
var _dispo_quelle: Callable = Callable()
var _bewegung_reduziert: Callable = Callable()
# Kontor-Zweig (Story 023 Teil A): Werte und Quellen; ohne Wirtschafts-Quelle gilt das alte Verhalten (leere Hüllen).
var _bogen_werte: Abrechnungsbogen.Werte = null
var _grundsaetze_werte: GrundsaetzeBlatt.Werte = null
var _grundsaetze_zeile_h: float = 0.0
var _kredit_werte: KreditSheet.Werte = null
var _darstellung_werte: DarstellungSheet.Werte = null
var _wirtschaft_quelle: Callable = Callable()
var _hausfarbe_quelle: Callable = Callable()
var _kasse_neu_ab_quelle: Callable = Callable()
var _besitzer: int = 0
var _regeln: Dictionary = {}
var _geraete: GeraeteEinstellungen = null
# „Was ist neu“ (Einstieg Regel 14): alle Versionen und die Auswahl für das Sheet auf Ebene 1.
var _neuigkeiten: Neuigkeiten = null
var _neuigkeiten_auswahl: Array[Neuigkeiten.Version] = []
# Inhaltsknoten des obersten Sheets und das Sheet, für das er gebaut ist.
var _inhalt_knoten: Control = null
# Titelzeile mit „‹ Zurück“ auf Ebene 2 (Story 035).
var _ebenen_kopf: EoEbenenKopf = null
var _inhalt_fuer: Sheet = null
var _kredit_snapshot: int = -1
var _grundsaetze: GrundsaetzeBlatt = null
var _grundsaetze_fuer: Sheet = null
var _grundsaetze_snapshot: int = -1
var _grundsaetze_quelle: Callable = Callable()
# Rand der Karte unter der Safe Area ohne und mit Hinweisband ([method kartenrand_setzen]).
var _kartenrand: float = 0.0
var _kartenrand_band: float = 0.0
# Karte-Zweig (Story 023 Teil B): Werte und Leser; Leser sind `func(snapshot: Snapshot, kennung: int) -> Daten`.
var _ek_werte: ErgebniskarteWerte = null
# Schriftfaktor der Geräte-Einstellungen (Regel 25) und die unskalierten Werte, aus denen jede Stufe neu entsteht.
var _schrift_pm: int = EoSchrift.NORMAL_PM
var _ek_grund: ErgebniskarteWerte = null
var _meldungen_grund: SpielstandMeldungenWerte = null
# Zuletzt an die Karte gemeldete Oberkante.
var _oberkante: float = -1.0
# Quelle der Ergebniskarten auf den Treffer Kerbe: `func(snapshot, log_positionen) -> Array[Ergebniskarte.Daten]`.
var _ergebniskarten_quelle: Callable = Callable()
# „Liste → Karte“ im Sheet der Kerbe: Quelle `func(snapshot, bezug) -> Array[PackedVector2Array]`, das Sheet, das gerade
# eine Bahn zeigt, die der Karte gemeldete Oberkante und die Nahsicht davor (Mitte im Referenzraum, Versatz).
var _bahn_quelle: Callable = Callable()
var _bahn_sheet: Sheet = null
var _bahn_oben: float = -1.0
var _nah_vorher: bool = false
var _nah_mitte: Vector2 = Vector2.ZERO
var _nah_versatz: Vector2 = Vector2.ZERO
var _linien_texte: LinienPanel.Texte = null
var _schiffs_texte: SchiffsPanel.Texte = null
var _hafen_texte: HafenPanel.Texte = null
var _info_texte: InfokarteFremdeLinie.Texte = null
var _zeile_werte: PrognoseZeile.Werte = null
# Wörter der Prognose-Zeile in Linien-Panel und Grundsätze-Blatt; gebaut beim ersten Bedarf aus [member _zeile_werte].
var _panel_zeile: PrognoseZeile = null
var _liste_quelle: Callable = Callable()
var _linie_leser: Callable = Callable()
var _schiff_leser: Callable = Callable()
var _hafen_leser: Callable = Callable()
var _fremde_leser: Callable = Callable()
var _bp_liste: EoBrennpunktliste = null
# Sheet der offenen Liste und ihr Zeichenkasten; der Kasten fehlt, solange ein Brennpunkt-Sheet darüber liegt.
var _bp_liste_fuer: Sheet = null
var _bp_kasten: VBoxContainer = null
# Wortlaute und Zustand der Brennpunkte, N18-Hinweis (Quellen des Hosts, [method brennpunkt_texte_quellen_setzen]).
var _bp_text_quelle: Callable = Callable()
var _bp_zustand_quelle: Callable = Callable()
var _bp_warnung_quelle: Callable = Callable()
# Brennpunkt-Sheet (Story 023 Teil C): Kandidaten-Quelle `func(brennpunkt: Brennpunkt) -> Array[Kommando]`, Zahl der
# Felder und offene Logik.
var _kandidaten_quelle: Callable = Callable()
var _massnahmen_je_bp: int = 0
var _bp_sheet: BrennpunktSheet = null
# Quelle und Stand des Hinweises „Ohne eigenen Nachweis“; je Snapshot einmal gelesen, weil die Quelle das Log liest.
var _ohne_nachweis_quelle: Callable = Callable()
var _ohne_nachweis_id: int = -1
var _ohne_nachweis_n: int = 0
# Investieren-Zweig (Story 023 Teil E, EO Story 011): das Blatt mit seiner Hafenwahl, sobald der Host Quellen setzt.
var _investieren: InvestierenBlatt = null
var _verweise_quelle: Callable = Callable()
var _verweis_marke: KarteWerte = null
# Spielstand-Sheets (Story 032): Ablauf, Werte der Meldungen und Texte der Sheets.
var _spielstand: EoSpielstandSheets = null
var _spielstand_sicht: SpielstandLesesicht = null
var _spielstand_gesperrt: bool = false
var _meldungen_werte: SpielstandMeldungenWerte = null
var _spielstand_werte: SpielstandSheetsWerte = null
# „Messung teilen“ (Test-Messung Story 011): Grundwerte und Werte in der geltenden Textgröße.
var _messung_grund: MessungTeilenWerte = null
var _messung_werte: MessungTeilenWerte = null
## Ortszeit der Sicherungszeiten; der Host setzt sie, ohne ihn gilt Weltzeit.
var ortszeit: Ortszeit = Ortszeit.new()


func _ready() -> void:
	_zug = SheetZug.new(self, _sheet, _zug_frei,
			func() -> bool: return _bewegung_reduziert.is_valid() and _bewegung_reduziert.call())
	add_child(_zug)
	get_viewport().size_changed.connect(_auf_groesse)
	_zug.versatz_geaendert.connect(_tastatur_ausgleichen)
	_zug.zugezogen.connect(schliessen)
	# Die Karte wertet Tipps nur in ihrer Fläche aus (MOUSE_FILTER_STOP): die volle Wurzel lässt Eingaben durch, nur die
	# sichtbaren Flächen (Leiste, Sheet, Band) fangen sie. Der Querformat-Hinweis deckt bewusst ab und bleibt STOP.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_leiste.mouse_filter = Control.MOUSE_FILTER_STOP
	_sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	_hinweisband.mouse_filter = Control.MOUSE_FILTER_STOP
	_sperre.bereich_anmelden(_leiste)
	_sperre.bereich_anmelden(_hinweisband)
	_sperre.bereich_anmelden(_sheet)
	_leiste.brennpunkte_getippt.connect(func() -> void: _oeffnen(Sheet.new(BRENNPUNKTLISTE)))
	_leiste.kontor_getippt.connect(_kontor_oeffnen)
	_leiste.ausschnitt_getippt.connect(_ausschnitt_rufen)
	_hinweisband.menue_gewuenscht.connect(_auf_band_tipp)
	_spielstand_sperre.aktion_getippt.connect(_auf_sperre_aktion)
	_ebenen_kopf = EoEbenenKopf.new()
	_ebenen_kopf.zurueck_getippt.connect(zurueck)
	_ebenen_kopf.hoehe_geaendert.connect(_kopf_platz_geben, CONNECT_DEFERRED)
	_sheet.add_child(_ebenen_kopf)
	_menue.eintrag_gewaehlt.connect(func(e: StringName) -> void: spielstand_eintrag_gewaehlt.emit(e))
	_menue.bestaetigung_gewuenscht.connect(func(e: StringName) -> void: spielstand_bestaetigung_gewuenscht.emit(e))


## Übergibt die Eingaben des Hosts; vor dem ersten Bild, nach dem Einhängen in den Baum.
## [param texte] ist `func(schluessel: StringName) -> String` und löst Sprachschlüssel auf.
## [param brennpunkte_quelle] ist `func(snapshot: Snapshot) -> Array[bool]`: je gemeldetem Brennpunkt der Lesesicht von
## Brennpunkte und Maßnahmen in diesem Snapshot, ob seine Maßnahme gesetzt ist.
## [param masse] sind die Maße der Oberfläche (Datei `oberflaeche.json`); `null` legt eine leere Instanz an, bis der Host
## sie übergibt. Das Bild setzt [method bild_setzen]; ohne Aufruf gilt die Größe des Viewports ohne Safe Area.
## [param spielstand] ist die Lesesicht des Spielstands, [param band_werte] die Werte des Hinweisbands (Datei
## `hinweisband.json`), [param meldungen_werte] die Werte des Menüs Spielstand (Datei `spielstand_meldungen.json`).
## Fehlt [param spielstand] oder [param band_werte], bleibt das Band aus und die Karte bekommt keinen Ruf dazu.
## [param weg_werte] sind die Werte der Kommandowege (Datei `kommando_weg.json`); `null` liest die Datei beim ersten Weg.
func einrichten(lesesicht: LesesichtPort, kommandos: KommandoPort, prognose: PrognosePort, karte: Karte,
		texte: Callable, brennpunkte_quelle: Callable, masse: OberflaecheMasse = null,
		spielstand: SpielstandLesesicht = null, band_werte: HinweisbandWerte = null,
		meldungen_werte: SpielstandMeldungenWerte = null, weg_werte: KommandoWeg.Werte = null) -> void:
	_texte = texte
	_weg_werte = weg_werte
	_masse = masse if masse != null else OberflaecheMasse.new()
	var groesse: Vector2 = get_viewport_rect().size
	_zug.masse = masse
	_stapel = SheetStapel.new(_masse, {"b": groesse.x, "h": groesse.y, "safe_o": 0.0, "safe_u": 0.0}, 0.0)
	_spielstand_aufbauen()
	_lesesicht = lesesicht
	_kommandos = kommandos
	_prognose = prognose
	_karte = karte
	_brennpunkte_quelle = brennpunkte_quelle
	_karte.treffer.connect(_auf_treffer)
	if masse != null:
		_sheet_stil_setzen()
		_leiste.masse_setzen(masse)
		# Karte Story 003: die Karte braucht die Leistenhöhe (Wert bei System 17); sie ändert sich zur Laufzeit nicht.
		_karte.leiste_h_setzen(_masse.leiste_h)
	_leiste.texte_setzen(texte)
	if spielstand != null and band_werte != null:
		_hinweisband.einrichten(spielstand, band_werte)
		_hinweisband.bild_setzen({"b": groesse.x, "h": groesse.y, "safe_o": 0.0, "safe_u": 0.0})
		_band_eingerichtet = true
		_band_steht = _hinweisband.steht()
		_karte.hinweisband_steht(_band_steht)
	_meldungen_grund = meldungen_werte
	if spielstand != null and meldungen_werte != null:
		_spielstand_sicht = spielstand
	_meldungen_skalieren()


# Sheet-Fläche (UX `brennpunkt.md` Sheet, `interaction-patterns.md`): deckend in `sheet_grund`, beim Abrechnungsbogen in
# Knochenweiß (Regel 4), Radius oben, Seitenrand
# `rand_ui`, unten `rand_unten` und die Safe Area (Formel `bedien_h`), oben die Griffzone `griff_h` mit dem Griff `griff_b` × `griff_dicke` in `griff_farbe`.
func _sheet_stil_setzen() -> void:
	var stil := StyleBoxFlat.new()
	stil.bg_color = _bogen_werte.knochenweiss if _ist_bogen() else _masse.sheet_grund
	stil.corner_radius_top_left = int(_masse.sheet_radius)
	stil.corner_radius_top_right = int(_masse.sheet_radius)
	stil.content_margin_left = _masse.rand_ui
	stil.content_margin_right = _masse.rand_ui
	stil.content_margin_top = _kopf_rand()
	if _ist_bogen():
		# Der Petrol-Kopf des Bogens reicht bis an die Ränder; die Seitenränder setzt der Bogen selbst.
		stil.set_corner_radius_all(0)
		stil.content_margin_left = 0.0
		stil.content_margin_right = 0.0
	# Die Sheets des Spielstands halten ihren unteren Rand selbst, weil er über der Tastatur ohne Safe Area gilt.
	stil.content_margin_bottom = 0.0 if _inhalt_fuer != null and _inhalt_fuer.art in SPIELSTAND_SHEETS \
			else _masse.rand_unten + _zug.safe_u
	_sheet.add_theme_stylebox_override(&"panel", stil)
	if not _sheet.draw.is_connected(_griff_zeichnen):
		_sheet.draw.connect(_griff_zeichnen)
	_sheet.queue_redraw()


# Platz über dem Inhalt des Sheets: Griffzone und Titelzeile der Ebene 2; der Bogen beginnt mit seinem eigenen Kopf.
func _kopf_rand() -> float:
	return 0.0 if _ist_bogen() else _masse.griff_h + _ebenen_kopf.hoehe()


## Rechteck des Griffs im Sheet (lokal): mittig in der Griffzone oben; leer ohne Maße.
func griff_rechteck() -> Rect2:
	if _masse == null:
		return Rect2()
	return Rect2((_sheet.size.x - _masse.griff_b) / 2.0, (_masse.griff_h - _masse.griff_dicke) / 2.0, _masse.griff_b,
			_masse.griff_dicke)


# Liegt der Abrechnungsbogen oben (heller Grund)?
func _ist_bogen() -> bool:
	return _bogen_werte != null and _inhalt_fuer != null and _inhalt_fuer.art == ABRECHNUNGSBOGEN


func _griff_zeichnen() -> void:
	# Der Kopf des Bogens ist selbst die Griffzone (UX `kontor.md`, Bogen-Kopf); ein Strich stünde auf Titel und Kennung.
	if not _ist_bogen():
		_sheet.draw_rect(griff_rechteck(), _masse.griff_farbe)


# Escape bzw. Zurück-Geste des Systems (`ui_cancel`): eine Ebene zurück, auf Ebene 1 schließen. Nur bei offenem Stapel.
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"ui_cancel") or _stapel == null or _stapel.leer():
		return
	get_viewport().set_input_as_handled()
	abbruch_geste()


## Wirkung von `ui_cancel` (Escape, Systemgeste Zurück): ab Ebene 2 [method zurueck], sonst [method schliessen].
func abbruch_geste() -> void:
	if _stapel == null or _stapel.leer() or _sperre.alles_gesperrt():
		return
	if _stapel.tiefe() >= 2:
		zurueck()
	else:
		schliessen()


func _process(_delta: float) -> void:
	if _lesesicht == null:
		return
	_snapshot = _lesesicht.snapshot()
	var status: KernStatus = _lesesicht.kern_status()
	_kern_zustand = status.zustand
	_spielstand_sperre_abgleichen()
	var jetzt: int = _zeit_ms.call()
	for weg: KommandoWeg in _wege.values():
		# Erst der Snapshot (außerhalb von Live zurückgestellt), dann der Zustand: so prüft die Rückkehr zu Live genau einmal.
		weg.snapshot(_snapshot.snapshot_id)
		weg.kern_zustand_setzen(_kern_zustand)
		weg.aktualisieren(jetzt)
	_kontor_zweig_aktualisieren(jetzt)
	if _inhalt_knoten != null and _inhalt_knoten.has_method(&"aktualisieren") and not (_inhalt_knoten is KreditSheet):
		_inhalt_knoten.call(&"aktualisieren", _snapshot)
	_panel_wahl_abgleichen()
	_ebenen_kopf.aktualisieren()
	_oberkante_nachmelden()
	_bahn_oberkante_melden()
	var offen: int = 0
	for gesetzt: bool in _brennpunkte_quelle.call(_snapshot):
		if not gesetzt:
			offen += 1
	_leiste.offene_setzen(offen)
	if _folge.schritt() == FolgeNachZeitraffer.Schritt.NACHWEIS:
		var reduziert: bool = _bewegung_reduziert.is_valid() and _bewegung_reduziert.call()
		_folge_oeffnen(_folge.aktualisieren(_nachweis(), jetzt, reduziert, _stichtag(), offen))
	var welt_da: bool = status.zustand != KernZustand.LADEN
	if _band_eingerichtet:
		_hinweisband.aktualisieren(welt_da)
		if _hinweisband.steht() != _band_steht:
			_band_steht = _hinweisband.steht()
			_karte.hinweisband_steht(_band_steht)
			_auf_groesse()
	if _snapshot != null:
		# Band und Zeitzeile teilen sich den Rand oben (Regel 26).
		_zeitzeile.aktualisieren(_snapshot, _snapshot.spielzeit_s,
				welt_da and not _band_steht and not _im_lauf and not _spielstand_gesperrt)


# Je Bild: Sperre über der Karte nach der Lesesicht. Mit ihr verfallen Wahlen und Stapel, auch ein wartendes Kommando:
# Bei „Sichern hängt“ bleibt genau dessen Antwort aus.
func _spielstand_sperre_abgleichen() -> void:
	if _spielstand_sicht == null:
		return
	_spielstand_sperre.zeigen(_spielstand_sicht.sperre(), _spielstand_sicht.sperre_aktionen())
	if _spielstand_sperre.visible == _spielstand_gesperrt:
		return
	_spielstand_gesperrt = _spielstand_sperre.visible
	if _spielstand_gesperrt:
		neuer_besuch()
	_sperre.setzen(EingabeSperre.Grund.SPIELSTAND, _spielstand_gesperrt)
	_leiste.visible = _leiste_frei()
	spielstand_sperre_gewechselt.emit(_spielstand_gesperrt)


func _auf_sperre_aktion(aktion: StringName) -> void:
	if aktion == AKTION_NEU_LADEN:
		spielstand_neu_laden_getippt.emit()
	else:
		spielstand_eintrag_gewaehlt.emit(aktion)


# Steht die Leiste? Nicht unter einem Sheet, im Lauf und unter der Sperre des Spielstands.
func _leiste_frei() -> bool:
	return (_stapel == null or _stapel.leer()) and not _im_lauf and not _spielstand_gesperrt


# Je Bild: gewählte Prognose von Linien-Panel oder Grundsätze-Blatt an die Karte (nur bei Änderung). Das Brennpunkt-Sheet
# meldet über seinen Knoten selbst.
func _panel_wahl_abgleichen() -> void:
	_ohne_nachweis_zeigen()
	var sicht: PrognoseLesesicht = null
	if _lesesicht != null and _snapshot != null:
		sicht = _lesesicht.prognose_lesen(_snapshot) as PrognoseLesesicht
	if _panel_zeile == null and _zeile_werte != null:
		_panel_zeile = PrognoseZeile.new(_zeile_werte)
	if _inhalt_knoten is LinienPanel:
		var lp: LinienPanel = _inhalt_knoten as LinienPanel
		if _panel_zeile != null:
			lp.prognose_text_setzen(lp.prognose_inhalt(sicht, _panel_zeile, int(_zeit_ms.call())).text)
		_panel_wahl_melden(lp.prognose_wahl(sicht))
	elif _grundsaetze != null:
		var g: EoGrundsaetzeBlattKnoten = _inhalt_knoten as EoGrundsaetzeBlattKnoten
		if g != null and _panel_zeile != null:
			g.prognose_text_setzen(_grundsaetze.prognose_inhalt(sicht, _panel_zeile,
					int(_zeit_ms.call()) - g.gewaehlt_ms()).text)
		_panel_wahl_melden(_grundsaetze.prognose_wahl(sicht, _heimathafen_aus(_snapshot)))
	elif _inhalt_knoten is EoNachSchiffskaufKnoten:
		if _panel_zeile != null:
			(_inhalt_knoten as EoNachSchiffskaufKnoten).prognose_text_setzen(
					_investieren.prognose_inhalt(sicht, _panel_zeile, int(_zeit_ms.call())).text)
		_panel_wahl_melden(_investieren.prognose_wahl(sicht))


# Meldet [param wahl] `[art, kennung, stufe_idx]` an die Karte, wenn sie sich von der zuletzt gemeldeten unterscheidet.
func _panel_wahl_melden(wahl: Array) -> void:
	if wahl == _panel_wahl:
		return
	_panel_wahl = wahl
	if _karte != null:
		_karte.prognose_wahl(wahl[0], wahl[1], wahl[2])


# Heimathafen des Spielers aus der Lesesicht der Reederei-Identität im Snapshot; 0 ohne Sicht.
static func _heimathafen_aus(snap: Snapshot) -> int:
	var id: IdentitaetLesesicht = snap.sicht(Karte.SICHT_IDENTITAET) as IdentitaetLesesicht if snap != null else null
	return id.heimathafen if id != null else 0


## Setzt das Bild ([param bild] mit `b`, `h`, `safe_o`, `safe_u` in dp) und die Oberkante der Kartenfläche
## [param kf_oben]; meldet die Oberkante neu, wenn ein Sheet offen ist (Regel 20).
func bild_setzen(bild: Dictionary, kf_oben: float) -> void:
	_hinweisband.bild_setzen(bild)
	_zeitzeile.bild_setzen(bild)
	_leiste.safe_u_setzen(bild["safe_u"])
	_spielstand_sperre.safe_u_setzen(bild["safe_u"])
	if not is_equal_approx(_zug.safe_u, bild["safe_u"]):
		_zug.safe_u = bild["safe_u"]
		_sheet_stil_setzen()
	var oben: float = _stapel.bild_setzen(bild, kf_oben)
	_platz_setzen()
	if not _stapel.leer():
		_oberkante_melden(oben)


## Ruf von 19: Ein Schritt des Einstiegs steht ([param steht]) oder endet. Solange er steht, nimmt die EO keine eigene
## Eingabe an (Zustand Einstieg); Rufe von 19 wirken weiter.
func einstieg_schritt(steht: bool) -> void:
	_sperre.setzen(EingabeSperre.Grund.EINSTIEG, steht)


## Ruf von 19: hebt [param ziel] hervor ([constant HERVORHEBEN_LEISTE], [constant HERVORHEBEN_HINWEISBAND],
## [constant HERVORHEBEN_PROGNOSE_ZEILE]); [constant KEINE] hebt die Hervorhebung auf. Wirkt auch bei gesperrter Eingabe.
func hervorheben(ziel: StringName) -> void:
	_hervorgehoben = ziel
	hervorhebung_gewechselt.emit(ziel)


## Ruf von 19: öffnet das Brennpunkt-Sheet für [param kennung] und ersetzt den Stapel. Wirkt auch bei gesperrter Eingabe.
func brennpunkt_sheet_oeffnen(kennung: int) -> void:
	_oeffnen(Sheet.new(BRENNPUNKT, PackedInt64Array([kennung])))


## Ruf von 19: öffnet das Brennpunkt-Sheet für genau den Eintrag [param bp] und ersetzt den Stapel, mit Fokus wie ein
## Kartentreffer (Einstieg Regel 10). Anders als [method brennpunkt_sheet_oeffnen] eindeutig, wenn ein Hafen und eine
## Linie dieselbe Zahl tragen oder an einem Ort mehrere Brennpunkte liegen. Wirkt auch bei gesperrter Eingabe; ohne
## [param bp] geschieht nichts.
func brennpunkt_sheet_oeffnen_zu(bp: Brennpunkt) -> void:
	if bp == null:
		return
	var sheet: Sheet = _bp_huelle(bp)
	_oeffnen(sheet, BRENNPUNKT)
	if _stapel.ebenen().has(sheet):
		_karte.fokus([[sheet.kennungen[0], sheet.kennungen[1]]])


## Lesung für 19 (Einstieg Regel 10, T2-2): Rechteck von Zeile 2 (Prognose) des ersten nicht gesperrten Felds im
## obersten Brennpunkt-Sheet, in Bildschirm-dp und ohne den Abstand der Hervorhebung. Leer ohne Brennpunkt-Sheet, ohne
## solches Feld und bis zum ersten Layout nach dem Öffnen; deshalb je Bild lesen.
func prognose_zeile_rechteck() -> Rect2:
	var k := _inhalt_knoten as EoBrennpunktSheetKnoten
	return k.prognose_zeile_rechteck() if k != null else Rect2()


## Das Gerät liegt quer ([param quer]) oder wieder hoch. Die Querformat-Ebene ([QuerformatHinweis], Regel 23) liegt
## über allem und sperrt jede Eingabe, vor der Sperre des Einstiegs. Offene Oberflächen und Wahlen bleiben erhalten.
func querformat_setzen(quer: bool) -> void:
	_sperre.setzen(EingabeSperre.Grund.QUERFORMAT, quer)
	_querformat.visible = quer


## Verbindet die Oberfläche mit dem Port der Plattform (ADR-0009 §5, §12; EO Story 019); der Host ruft das einmal nach
## [method einrichten] mit `Host.plattform()` auf. [param texte] ist `func(schluessel: StringName) -> String` wie in
## [method einrichten] und löst den Wortlaut des Querformat-Hinweises auf. Ab dann folgt die Querformat-Ebene
## `PlattformLage.querformat` (sofort und bei jeder [signal PlattformPort.lage_geaendert]) und die Systemgeste Zurück
## wirkt über [method systemgeste_zurueck]. Die Darstellung ruft die Browser-Brücke nie selbst.
func plattform_verbinden(plattform: PlattformPort, texte: Callable) -> void:
	if _plattform != null:
		_plattform.lage_geaendert.disconnect(_auf_lage)
		_plattform.zurueck_geste.disconnect(systemgeste_zurueck)
	_plattform = plattform
	_querformat.text_setzen(texte.call(QuerformatHinweis.TEXT_SCHLUESSEL))
	_plattform.lage_geaendert.connect(_auf_lage)
	_plattform.zurueck_geste.connect(systemgeste_zurueck)
	_auf_lage(_plattform.lage())


## Setzt den Rand der Karte unter der Safe Area in dp: [param ohne_band] und [param mit_band], solange das Hinweisband
## steht (`rand_oben`, `rand_oben_band` der Karte). Daraus folgt `kf_oben` für `sheet_oben` und `bogen_oben`.
func kartenrand_setzen(ohne_band: float, mit_band: float) -> void:
	_kartenrand = ohne_band
	_kartenrand_band = mit_band
	_auf_groesse()


## Systemgeste Zurück (Edge Cases; AC-30; TR-oberflaeche-008): in Ebene 2 wie „‹ Zurück“, in Ebene 1 wie Schließen, in
## Ruhe ohne Wirkung. Bei gesperrter Eingabe (Querformat, Einstieg, Lauf) wirkt sie nicht, weil diese Zustände jede
## Eingabe an 17 ausschließen. Im Abrechnungsbogen der Folge wirkt sie über [method schliessen] wie „Weiter“ (AC-47).
func systemgeste_zurueck() -> void:
	if _sperre.alles_gesperrt() or _stapel == null or _stapel.leer() or not eingabe_frei():
		return
	if _stapel.tiefe() >= 2:
		zurueck()
	else:
		schliessen()


## Kontor-Eintrag „Spielstand“: setzt das Menü Spielstand als Ebene 2 auf, ohne Grund-Zeile im Kopf (Regel 21).
## Bei gesperrter Eingabe oder ohne offene Ebene wirkungslos.
func spielstand_aus_kontor() -> void:
	ebene_aufsetzen(MenueSpielstand.sheet())
	if offene_oberflaeche() == SPIELSTAND:
		_menue.aufbauen(false)


# Ablauf der Spielstand-Sheets mit seinen Wegen in den Stapel; seine Signale gehen als Signale der Oberfläche hinaus.
func _spielstand_aufbauen() -> void:
	var w: EoSpielstandSheets.Wurzel = EoSpielstandSheets.Wurzel.new()
	w.eintrag_h = _masse.eintrag_h
	w.stapel = func() -> SheetStapel: return _stapel
	w.auflegen = func(sheet: Sheet) -> void:
		if _stapel.leer():
			_oeffnen(sheet)
			return
		_unterablauf_beenden(_stapel.oben())
		_melden(_stapel.aufsetzen(sheet))
	w.ersetzen = func(sheet: Sheet) -> void: _melden(_stapel.ersetzen(sheet))
	w.zurueck = func() -> void: _melden(_stapel.zurueck())
	w.schliessen = _stapel_schliessen
	w.neu_zeichnen = func() -> void:
		_inhalt_fuer = null
		_inhalt_abgleichen()
		_platz_setzen()
	_spielstand = EoSpielstandSheets.new(w)
	_spielstand.export_datei_getippt.connect(spielstand_export_datei_getippt.emit)
	_spielstand.export_text_getippt.connect(spielstand_export_text_getippt.emit)
	_spielstand.import_datei_getippt.connect(spielstand_import_datei_getippt.emit)
	_spielstand.import_text_geprueft.connect(spielstand_import_text_geprueft.emit)
	_spielstand.ersetzen_bestaetigt.connect(spielstand_ersetzen_bestaetigt.emit)
	_spielstand.ersetzen_abgebrochen.connect(spielstand_ersetzen_abgebrochen.emit)
	_spielstand.neue_welt_bestaetigt.connect(spielstand_neue_welt_bestaetigt.emit)
	_spielstand.neue_welt_abgebrochen.connect(spielstand_neue_welt_abgebrochen.emit)
	_spielstand.zuerst_exportieren_getippt.connect(spielstand_zuerst_exportieren_getippt.emit)


## Zeigt „Exportieren“ ([method EoSpielstandSheets.export_zeigen]); [param sicherungszeit] 0 heißt „unbekannt“.
func spielstand_export_zeigen(dateiname: String, roh: bool, zeichen: int, sicherungszeit: int, spielzeit_s: int) -> void:
	_spielstand.export_zeigen(dateiname, roh, zeichen, sicherungszeit, spielzeit_s)


## Meldet das Ergebnis des Exports: `&"datei"`, `&"text"` oder `&"gescheitert"`.
func spielstand_export_melden(ergebnis: StringName) -> void:
	_spielstand.export_melden(ergebnis)


## Übergibt Texte und Maße von „Messung teilen“ (Test-Messung Story 011); ohne sie fehlt der Eintrag im Menü Spielstand.
func messung_werte_setzen(werte: MessungTeilenWerte) -> void:
	_messung_grund = werte
	_meldungen_skalieren()


## Zeigt „Messung teilen“ ([method EoSpielstandSheets.messung_zeigen]) mit dem ganzen Text [param text].
func spielstand_messung_zeigen(dateiname: String, text: String) -> void:
	_spielstand.messung_zeigen(dateiname, text)


## Meldet das Ergebnis des Kopierens oder Teilens im Sheet „Messung teilen“ ([method EoSpielstandSheets.messung_melden]).
func spielstand_messung_melden(ergebnis: StringName) -> void:
	_spielstand.messung_melden(ergebnis)


## Zeigt „Importieren“ mit dem Grund aus [method SpielstandLesesicht.import_meldung]; leer ohne Grund.
func spielstand_import_zeigen(grund: StringName = &"") -> void:
	_spielstand.import_zeigen(grund)


## Meldet im offenen Sheet „Importieren“, dass „Datei wählen“ nicht geklappt hat (ADR-0009 §13).
func spielstand_import_gescheitert() -> void:
	_spielstand.import_gescheitert()


## Der gewählte Stand wird geschrieben: „Importieren“ nimmt keine Eingabe an, bis der Host neu lädt oder das Sheet neu zeigt.
func spielstand_import_warten() -> void:
	_spielstand.import_warten()


## Zeigt den Vergleich beider Stände mit „Ersetzen“.
func spielstand_vergleich_zeigen(pruefung: ImportPruefung) -> void:
	_spielstand.vergleich_zeigen(pruefung)


## Zeigt den Streifen „Neue Welt“; Name, Hausfarbe und Heimathafen sind fertige Anzeigetexte.
func spielstand_neue_welt_streifen_zeigen(reederei: String, hausfarbe: String, heimathafen: String) -> void:
	_spielstand.neue_welt_zeigen(reederei, hausfarbe, heimathafen)


## Schließt das offene Spielstand-Sheet samt Stapel, auch während „Wird ersetzt …“.
func spielstand_sheet_schliessen() -> void:
	_spielstand.schliessen()


## Öffnet [param sheet] als Ebene 2 aus der obersten Ebene (etwa „Hafen ansehen“, Eintrag der Liste, Verweis); ist
## schon Ebene 2 offen, rückt der Stapel nach (Regel 5). Bei gesperrter Eingabe wirkungslos.
func ebene_aufsetzen(sheet: Sheet) -> void:
	if _sperre.alles_gesperrt() or _stapel.leer() or not eingabe_frei():
		return
	_unterablauf_beenden(_stapel.oben())
	_melden(_stapel.aufsetzen(sheet))


## Ersetzt die oberste Ebene durch [param sheet] (Regel 5, „ersetzt Ebene 2“, etwa „Nach dem Schiffskauf“) und meldet die
## Oberkante. Ohne offene Ebene öffnet es [param sheet] als Ebene 1. Bei gesperrter Eingabe wirkungslos.
func ebene_ersetzen(sheet: Sheet) -> void:
	if _sperre.alles_gesperrt() or _stapel == null or sheet == null:
		return
	if not _stapel.leer():
		_unterablauf_beenden(_stapel.oben())
	_melden(_stapel.ersetzen(sheet))


## Übergibt die Quellen des Investieren-Blatts (Story 023 Teil E, EO Story 011): [param quellen] sind die Fabriken von
## Investitionen und Schiffe, [param texte] löst die Satzschlüssel der Hafenwahl auf (`func(schluessel) -> String`),
## [param brennpunkt_hafen] liefert zum Brennpunkt seinen Hafen oder [constant Hafenwahl.KEIN_HAFEN]
## (`func(brennpunkt: int) -> int`). Die Hafenwahl ruft die Karte mit Form und Hohl-Liste ([method Karte.hafenwahl]).
## Nach [method einrichten] zu rufen; ohne Aufruf öffnet „Investieren“ eine leere Hülle wie bisher.
func investieren_quellen_setzen(quellen: InvestierenBlatt.Quellen, texte: Callable, brennpunkt_hafen: Callable) -> void:
	if quellen == null:
		_investieren = null
		return
	var ruf: Callable = Hafenwahl.karten_ruf_zu(_karte)
	var w: InvestierenBlatt.Wurzel = InvestierenBlatt.Wurzel.aus_oberflaeche(self)
	w.ersetzen = ebene_ersetzen
	w.linienfilter = _karte.linienfilter
	_investieren = InvestierenBlatt.new(w, quellen, Hafenwahl.new(ruf, texte, brennpunkt_hafen),
			PrognoseSteuerung.new(_prognose, 1))


## Das Investieren-Blatt, sobald [method investieren_quellen_setzen] Quellen gesetzt hat; sonst `null`.
func investieren_blatt() -> InvestierenBlatt:
	return _investieren


## Tipp auf „‹ Zurück“: beendet einen Unterablauf der Ebene 2 ohne Kauf und zeigt die Ebene darunter (Regel 5).
func zurueck() -> void:
	if _sperre.alles_gesperrt() or _stapel.tiefe() < 2 or not eingabe_frei():
		return
	_unterablauf_beenden(_stapel.oben())
	_melden(_stapel.zurueck())
	if _karten_ruf == BRENNPUNKT and _stapel.oben().art == BRENNPUNKTLISTE:
		# Zurück aus dem Brennpunkt-Sheet: Die Liste hat kein Ziel auf der Karte.
		_karten_ruf = KEINE
		_karte.fokus([])
	if _karten_ruf == LINIE and _stapel.oben().art == HAFEN:
		# Zurück aus „Linien je Hafen“: Die Karte zeigt wieder die Hafenauswahl des Panels (Regel 8).
		_karten_ruf = HAFEN
		_karte.hafenauswahl(_stapel.oben().kennungen[0])


## Schließt den ganzen Stapel (Griff, „leer“): beendet den Karten-Ruf der Ebene 1 und meldet H (Regel 6). Wirkt nicht,
## solange ein Kommandoweg auf das Journal wartet (Regel 11). Liegt der Abrechnungsbogen der Folge allein oben, wirkt
## Schließen wie „Weiter“ (Regel 18, KZ4); jeden anderen Schritt der Folge beendet es.
func schliessen() -> void:
	if not eingabe_frei():
		return
	if _folge.schritt() == FolgeNachZeitraffer.Schritt.BOGEN and _stapel.tiefe() == 1 and is_same(_stapel.oben(), _folge_sheet):
		folge_weiter()
		return
	_stapel_schliessen()


## Beginn eines neuen Besuchs (Edge Case „neuer Besuch“, AC-28; Ruf beim Beginn des Laufs, Story 010): verwirft jede Wahl
## und schließt den Stapel, ohne ein Kommando zu senden; wirkt auch während einer Sperre oder des Wartens.
func neuer_besuch() -> void:
	for weg: KommandoWeg in _wege.values():
		weg.verwerfen()
	_folge_beenden()
	# Ein neuer Besuch beginnt in der Übersicht (Karte Regel 4).
	_nah_vorher = false
	if _stapel != null:
		_stapel_schliessen()


## Übergibt die Schließzeiten des Nachweises (ADR-0013 Entscheidung 4, Nachtrag 2026-12-21: EO als dritte Empfängerin);
## der Host ruft das beim Aufbau wie beim Einstieg. Die Oberfläche verändert das Objekt nie.
func nachweis_schliesszeiten_setzen(schliesszeiten: NachweisSchliesszeiten) -> void:
	_folge.schliesszeiten_setzen(schliesszeiten)


## Setzt die Lesequellen der Folge und des Dispo-Bands, alle mit dem Snapshot des Bildes:
## [param nachweis] `func(snapshot: Snapshot) -> FolgeNachZeitraffer.NachweisStand` (Zustand des Nachweises in der Lesesicht),
## [param stichtag] `func(snapshot: Snapshot) -> bool` (seit `neu_ab_s` lag ein Stichtag; Lesung von 16, Regel 18a),
## [param dispo] `func(snapshot: Snapshot) -> bool` (Kasse unter null, Lesesicht von Wirtschaft),
## [param bewegung_reduziert] `func() -> bool` (Gerät oder Feld „Bewegung reduzieren“). Ungültige Quellen gelten als
## „kein Nachweis“, „kein Stichtag“, „kein Dispo“, „nicht reduziert“.
func folge_quellen_setzen(nachweis: Callable, stichtag: Callable, dispo: Callable, bewegung_reduziert: Callable) -> void:
	_nachweis_quelle = nachweis
	_stichtag_quelle = stichtag
	_dispo_quelle = dispo
	_bewegung_reduziert = bewegung_reduziert


## Setzt die Zahl der Stichtage seit dem letzten Besuch für den Kopf des Abrechnungsbogens: [param stichtage]
## `func(snapshot: Snapshot) -> int`. Ohne Quelle nennt der Kopf nur den letzten Stichtag.
func stichtage_quelle_setzen(stichtage: Callable) -> void:
	_stichtage_quelle = stichtage


## Verbindet die Oberfläche mit 16 ([param zeitraffer]): Sein Signal `ende_der_rueckkehr` startet die Folge, der
## Kontor-Eintrag „Logbuch“ ruft seine Methode `logbuch_oeffnen()`. 16 ruft keine Oberfläche der EO selbst.
func zeitraffer_verbinden(zeitraffer: Object) -> void:
	if _zeitraffer != null and _zeitraffer.is_connected(&"ende_der_rueckkehr", ende_der_rueckkehr):
		_zeitraffer.disconnect(&"ende_der_rueckkehr", ende_der_rueckkehr)
	_zeitraffer = zeitraffer
	if _zeitraffer != null and _zeitraffer.has_signal(&"ende_der_rueckkehr"):
		_zeitraffer.connect(&"ende_der_rueckkehr", ende_der_rueckkehr)


## Ruf von 16 beim Beginn des Laufs (Zustand Lauf): neuer Besuch, dann Leiste und Sheets verdeckt und jede Eingabe an 17
## gesperrt (Vorrang Lauf), bis [method ende_der_rueckkehr] kommt.
func lauf_beginnt() -> void:
	neuer_besuch()
	_im_lauf = true
	_sperre.setzen(EingabeSperre.Grund.LAUF, true)
	_leiste.visible = false


## „Ende der Rückkehr“ von 16 (Regel 18): hebt die Sperre des Laufs auf, zeigt die Leiste und beginnt die Folge.
func ende_der_rueckkehr() -> void:
	_im_lauf = false
	_sperre.setzen(EingabeSperre.Grund.LAUF, false)
	_leiste.visible = _leiste_frei()
	if _lesesicht != null and _snapshot == null:
		_snapshot = _lesesicht.snapshot()
	_folge_oeffnen(_folge.ende_der_rueckkehr(_nachweis(), _stichtag(), _offene()))


## „Weiter“ im Abrechnungsbogen der Folge (Knopfzeile, Story 014); auch Griff und Systemgeste (KZ4): öffnet die
## Brennpunktliste, wenn Brennpunkte offen sind, sonst Ruhe. Außerhalb des Bogens der Folge ohne Wirkung.
func folge_weiter() -> void:
	if _folge.schritt() != FolgeNachZeitraffer.Schritt.BOGEN or not eingabe_frei():
		return
	var art: StringName = _folge.weiter(_offene())
	if art == KEINE:
		_folge_sheet = null
		_stapel_schliessen()
	else:
		_folge_oeffnen(art)


## Kontor-Eintrag „Logbuch“ (KO9): ersetzt den Stapel, der Stapel schließt, und 16 öffnet sein Blatt über
## `logbuch_oeffnen()`. Bei gesperrter Eingabe oder wartendem Kommandoweg ohne Wirkung.
func kontor_logbuch() -> void:
	if _sperre.alles_gesperrt() or not eingabe_frei() or _stapel == null:
		return
	_stapel_schliessen()
	if _zeitraffer != null and _zeitraffer.has_method(&"logbuch_oeffnen"):
		_zeitraffer.call(&"logbuch_oeffnen")


## Die Folge nach dem Zeitraffer (Darstellungszustand).
func folge() -> FolgeNachZeitraffer:
	return _folge


## Wahr, wenn das Dispo-Band steht (Regel 22): nur im Kopf der obersten Oberfläche Kontor oder Abrechnungsbogen und nur
## bei Kasse unter null; in Ruhe nie, also nie über der Karte.
func dispo_band_steht() -> bool:
	var art: StringName = offene_oberflaeche()
	if art != KONTOR and art != ABRECHNUNGSBOGEN:
		return false
	return _dispo_quelle.is_valid() and _snapshot != null and _dispo_quelle.call(_snapshot)


## Der [KommandoWeg] von [param sheet], solange es im Stapel liegt (angelegt beim ersten Abruf); sonst `null`.
func kommando_weg(sheet: Sheet) -> KommandoWeg:
	if sheet == null or _stapel == null or not _stapel.ebenen().has(sheet):
		return null
	if not _wege.has(sheet):
		var weg: KommandoWeg = KommandoWeg.new(_kommandos, _weg_werte_holen(), _sperre, _grund_satz)
		weg.kern_zustand_setzen(_kern_zustand)
		_wege[sheet] = weg
	return _wege[sheet]


## Wahr, wenn kein Kommandoweg auf das Journal wartet; sonst wirken Griff, Zurück und Kartentreffer nicht (Regel 11).
func eingabe_frei() -> bool:
	if _spielstand != null and _spielstand.wartet():
		return false
	for weg: KommandoWeg in _wege.values():
		if not weg.nimmt_eingabe():
			return false
	return true


## Setzt die Zeitquelle `func() -> int` in ms für Druckzustand und „Wird gesichert“ (Tests injizieren eine feste Uhr).
func zeit_quelle_setzen(quelle: Callable) -> void:
	_zeit_ms = quelle


## Setzt die Quelle der Ablehnungssätze `func(grund: StringName) -> String` (Satz des besitzenden Systems je Grund). Ohne
## Aufruf löst die Textquelle aus [method einrichten] den Grund als Schlüssel auf, `nicht_live` als „Netz holt auf“.
func grund_texte_setzen(quelle: Callable) -> void:
	_grund_text = quelle


## Schaltet [param vorne] (`func(grund: StringName) -> String`) vor die bestehende Gründe-Quelle (Story 023 Teil D):
## liefert sie einen leeren Satz, fragt die Oberfläche die bisherige Quelle bzw. den Textschlüssel. Nach
## [method kontor_werte_setzen] zu rufen, damit die Kredit-Gründe dahinter bleiben.
func grund_quelle_voranstellen(vorne: Callable) -> void:
	var hinten: Callable = _grund_text if _grund_text.is_valid() else _grund_fallback
	_grund_text = func(grund: StringName) -> String:
		var satz: String = vorne.call(grund)
		return satz if not satz.is_empty() else String(hinten.call(grund))


## Öffnet den Bestätigungsstreifen [param st] im obersten Sheet mit dessen Kommandoweg (Regel 7, Story 009): Höhenwechsel
## melden die Oberkante (Regel 20), die Folge nach der Annahme wendet [method Bestaetigungsstreifen.folge_anwenden] an.
func streifen_oeffnen(st: Bestaetigungsstreifen) -> void:
	if _stapel == null or _stapel.leer():
		return
	var oben: Sheet = _stapel.oben()
	st.hoehe_gemeldet = func() -> void: _melden(_stapel.oberkante())
	if not st.ablehnung_satz.is_valid():
		st.ablehnung_satz = _kai_ablehnung
	st.beendet.connect(func(f: Bestaetigungsstreifen.Folge) -> void:
		Bestaetigungsstreifen.folge_anwenden(f, schliessen, zurueck, _karte))
	st.oeffnen(oben, kommando_weg(oben))


func _stapel_schliessen() -> void:
	if _stapel.leer():
		return
	for s: Sheet in _stapel.ebenen():
		_unterablauf_beenden(s)
	match _karten_ruf:
		BRENNPUNKT:
			_karte.fokus([])
		HAFEN:
			_karte.hafenauswahl(-1)
		LINIE:
			_karte.linienfilter(-1)
	_karten_ruf = KEINE
	_melden(_stapel.schliessen())


## Beginnt im obersten Sheet den Unterablauf [param art] (etwa [constant Sheet.UNTERABLAUF_HAFENWAHL]); keine Ebene.
## Die Rufe der Hafenwahl selbst kommen aus Story 011.
func unterablauf_beginnen(art: StringName) -> void:
	if not _stapel.leer():
		_stapel.oben().unterablauf = art


## „Abbrechen“ im Unterablauf: zeigt das Sheet wie vorher, ohne Kommando (Regel 5).
func abbrechen() -> void:
	if not _stapel.leer():
		_unterablauf_beenden(_stapel.oben())


## Die oberste, sichtbare Oberfläche; [constant KEINE] im Zustand Ruhe.
func offene_oberflaeche() -> StringName:
	return KEINE if _stapel == null or _stapel.leer() else _stapel.oben().art


## Kennung des Elements, für das die oberste Oberfläche gilt; -1 ohne.
func offene_kennung() -> int:
	return -1 if _stapel == null or _stapel.leer() else _stapel.oben().kennung()


## Alle Kennungen der obersten Oberfläche (beim Sheet der Ergebniskarten die Log-Positionen aller getroffenen Kerben);
## leer ohne offene Oberfläche.
func offene_kennungen() -> PackedInt64Array:
	return PackedInt64Array() if _stapel == null or _stapel.leer() else _stapel.oben().kennungen


## Der Sheet-Stapel (Darstellungszustand).
func stapel() -> SheetStapel:
	return _stapel


## Das Ziel der letzten Hervorhebung; [constant KEINE] ohne.
func hervorgehoben() -> StringName:
	return _hervorgehoben


## Der Snapshot des letzten Bildes; `null` vor dem ersten Bild.
func snapshot() -> Snapshot:
	return _snapshot


## Die Sperre über der Karte („Woanders geöffnet“, „Sichern hängt“).
func sperre_ueber_der_karte() -> SpielstandSperre:
	return _spielstand_sperre


## Die Leiste.
func leiste() -> Leiste:
	return _leiste


## Übergibt Werte und Quellen der Zeitzeile (Regel 26); ohne diesen Aufruf bleibt sie aus.
func zeitzeile_setzen(werte: EoZeitzeile.Werte, quellen: ZeitzeileText.Quellen) -> void:
	_zeitzeile.einrichten(werte, quellen)


## Die Zeitzeile oben (Regel 26).
func zeitzeile() -> EoZeitzeile:
	return _zeitzeile


## Das Hinweisband oben (Regel 21).
func hinweisband() -> Hinweisband:
	return _hinweisband


## Inhalt des Sheets für [constant SPIELSTAND]; sichtbar nur, wenn das Menü oben liegt.
func menue_spielstand() -> MenueSpielstand:
	return _menue


## Hülle des Sheets (Inhalt je Oberfläche: spätere Stories).
func sheet() -> Control:
	return _sheet


## Die Querformat-Ebene (Inhalt: Story 019).
func querformat_ebene() -> QuerformatHinweis:
	return _querformat


## Der zentrale Knoten der Eingabesperren.
func eingabe_sperre() -> EingabeSperre:
	return _sperre


# Regel 17: je Treffer eine Oberfläche als Ebene 1 (ersetzt den Stapel, Regel 5) und höchstens ein Ruf an die Karte;
# „leer“ schließt den Stapel (Regel 6), außer in der Hafenwahl (Regel 19). Kein Treffer öffnet das Schiffs-Panel. Bei
# gesperrter Eingabe bewirkt ein Treffer nichts.
func _auf_treffer(art: StringName, kennungen: PackedInt64Array, _bildpunkt: Vector2) -> void:
	if _sperre.alles_gesperrt() or not eingabe_frei():
		return
	if _folge.schritt() == FolgeNachZeitraffer.Schritt.NACHWEIS:
		# Regel 18: ein Tipp auf die Karte zeigt das Schlussbild (Karte) und kürzt die Wartezeit ab; er öffnet nichts sonst.
		_folge_oeffnen(_folge.abkuerzen(_stichtag(), _offene()))
		return
	var oben: Sheet = _stapel.oben()
	if _investieren != null and _investieren.nimmt_treffer():
		# Regel 19: in der Hafenwahl gehen Hafen- und Brennpunkt-Treffer an das Blatt; nichts schließt oder ersetzt.
		if art == TREFFER_HAFEN or art == TREFFER_BRENNPUNKT:
			_investieren.treffer(art, kennungen)
		return
	if oben != null and oben.unterablauf == Sheet.UNTERABLAUF_HAFENWAHL:
		return
	if art == TREFFER_LEER:
		schliessen()
		return
	if kennungen.is_empty():
		return
	var kennung: int = kennungen[0]
	match art:
		TREFFER_KERBE:
			# Karte Regel 15: mehrere Kerben im Radius kommen in einer Meldung; das Sheet zeigt alle.
			_oeffnen(Sheet.new(ERGEBNISKARTEN, kennungen))
		TREFFER_BRENNPUNKT:
			_oeffnen(Sheet.new(BRENNPUNKT, kennungen), BRENNPUNKT)
			# Karte: das Paar [kennung, ort] ist eindeutig; eine bloße Kennung löst die Karte nur per Heuristik auf.
			_karte.fokus([[kennung, int(kennungen[1])]] if kennungen.size() > 1 else [kennung])
		TREFFER_HAFEN:
			_oeffnen(Sheet.new(HAFEN, kennungen), HAFEN)
			_karte.hafenauswahl(kennung)
		TREFFER_EIGENE_LINIE:
			_oeffnen(Sheet.new(LINIE, kennungen), LINIE)
			_karte.linienfilter(kennung)
		TREFFER_FREMDE_LINIE:
			_oeffnen(Sheet.new(INFOKARTE_FREMDE_LINIE, kennungen))


# Tipp aufs stehende Band (das Band prüft schon, ob eine Welt da ist): Menü Spielstand als Ebene 1 (Regel 21).
# Wirkt nicht, solange ein Kommandoweg auf das Journal wartet (Regel 11).
func _auf_band_tipp(_grund: StringName) -> void:
	if _sperre.alles_gesperrt() or _stapel == null or not eingabe_frei():
		return
	_oeffnen(MenueSpielstand.sheet())
	_menue.aufbauen(true)


func _ausschnitt_rufen(nah: bool) -> void:
	if nah:
		_karte.nah()
	else:
		_karte.welt()


# Ersetzt den Stapel durch [param sheet] als Ebene 1; [param karten_ruf] ist der Ruf, den das Schließen beendet. Ein
# Sheet ohne eigenen Ruf (Hinweisband, fremde Linie) lässt den bisherigen stehen: Die Karte bleibt abgedeckt, bis der
# Stapel schließt (Regeln 6 und 17, AC-21).
func _oeffnen(sheet: Sheet, karten_ruf: StringName = KEINE) -> void:
	# Unter der Sperre des Spielstands öffnet sich nur „Exportieren“ (UX-Spec `spielstand.md`, Zustand Gesperrt).
	if _spielstand_gesperrt and sheet.art != EoSpielstandSheets.EXPORT:
		return
	for s: Sheet in _stapel.ebenen():
		_unterablauf_beenden(s)
	if karten_ruf != KEINE:
		_karten_ruf = karten_ruf
	_melden(_stapel.oeffnen(sheet))


# Beendet den Unterablauf von [param sheet]; das Ende der Hafenwahl geht als leere Folge an die Karte, ein offener
# Bestätigungsstreifen bricht ohne Kauf ab (Regel 5).
func _unterablauf_beenden(sheet: Sheet) -> void:
	if sheet == null or sheet.unterablauf == Sheet.UNTERABLAUF_KEINER:
		return
	var hafenwahl: bool = sheet.unterablauf == Sheet.UNTERABLAUF_HAFENWAHL
	if sheet.unterablauf == Sheet.UNTERABLAUF_BESTAETIGUNG and sheet.streifen != null:
		sheet.streifen.abbrechen()
	if _investieren != null and is_same(sheet, _investieren.sheet()) and _investieren.nimmt_treffer():
		# Die Hafenwahl endet selbst und ruft die Karte mit leerer Folge; beim Linienkauf läuft sie unter dem Streifen weiter.
		_investieren.abbrechen()
	elif hafenwahl:
		_karte.hafenwahl(PackedInt64Array(), Hafenwahl.FORM_KEINE)
	sheet.unterablauf = Sheet.UNTERABLAUF_KEINER


# Meldet die Oberkante an die Karte (Regel 20), stellt Sheet und Leiste (Regel 2) und sendet den Wechsel.
func _melden(oberkante: float) -> void:
	if _bahn_sheet != null and (_stapel.leer() or not is_same(_stapel.oben(), _bahn_sheet)):
		_bahn_beenden()
	if _investieren != null:
		_investieren.stapel_geaendert(_stapel.ebenen())
	_wege_aufraeumen()
	var offen: bool = not _stapel.leer()
	if _folge_sheet != null and (not offen or not is_same(_stapel.ebenen()[0], _folge_sheet)):
		# Der Schritt der Folge hat Ebene 1 verlassen (Schließen, Treffer, Leiste): die Folge endet (Regel 18).
		_folge_beenden()
	elif offen and _folge.schritt() == FolgeNachZeitraffer.Schritt.NACHWEIS:
		# Beim Warten auf den Nachweis öffnete der Spieler selbst eine Oberfläche: Der Bogen darf sie nicht ersetzen.
		_folge_beenden()
	_sheet.visible = offen
	_menue.visible = offene_oberflaeche() == SPIELSTAND
	_leiste.visible = _leiste_frei()
	_oberkante_melden(oberkante)
	_inhalt_abgleichen()
	_ebenen_kopf_setzen()
	_platz_setzen()
	oberflaeche_gewechselt.emit(offene_oberflaeche(), offene_kennung())
	_spielstand.stapel_geaendert()


func _auf_lage(lage: PlattformLage) -> void:
	_tastatur_ausgleichen()
	if lage.querformat != _querformat.visible:
		querformat_setzen(lage.querformat)
	_bild_aus_lage(lage)


# Fenster gezogen, Browser-Zoom oder Drehung: Die Plattform meldet eine neue Größe allein nicht als neue Lage.
func _auf_groesse() -> void:
	if _plattform != null:
		_bild_aus_lage(_plattform.lage())


# Setzt das Bild aus der Größe des Viewports und der Safe Area von [param lage].
func _bild_aus_lage(lage: PlattformLage) -> void:
	if _stapel != null:
		var groesse: Vector2 = get_viewport_rect().size
		bild_setzen({"b": groesse.x, "h": groesse.y, "safe_o": lage.safe_o, "safe_u": lage.safe_u},
				lage.safe_o + (_kartenrand_band if _band_steht else _kartenrand))


# Löst die Kommandowege der Sheets, die den Stapel verlassen haben.
func _wege_aufraeumen() -> void:
	var ebenen: Array = _stapel.ebenen()
	for sheet: Sheet in _wege.keys():
		if not ebenen.has(sheet):
			_wege[sheet].loesen()
			_wege.erase(sheet)


# Satz zum Ablehnungsgrund [param grund]: eigene Quelle oder Textschlüssel; `nicht_live` ist „Netz holt auf“ (Regel 12).
# `zu_wenig_schiffe` nennt am Linien-Panel die Zahl freier Schiffe aus dessen Daten.
func _grund_satz(grund: StringName) -> String:
	var panel := _inhalt_knoten as LinienPanel
	if panel != null and grund == SchiffsPanel.GRUND_ZU_WENIG and not panel.text_zu_wenig().is_empty():
		return panel.text_zu_wenig()
	if _grund_text.is_valid():
		return _grund_text.call(grund)
	return _grund_fallback(grund)


# Satz von Engpass und Grundsätze zu einem abgelehnten Kaikauf (Engpass AC-42); leer für andere Käufe und Gründe. Bei
# `kais_unveraendert` ist die Zahl des Kommandos die geltende.
func _kai_ablehnung(grund: StringName, k: Kommando) -> String:
	if _grundsaetze_werte == null or k.art != Investitionen.ART_KAI_KAUFEN:
		return ""
	return _grundsaetze_werte.ablehnung(grund, int(k.nutzdaten.get(Investitionen.NUTZ_ZAHL, 0)),
			int(_regeln.get("kais_max", 0)))


# Satz ohne eigene Quelle: Textschlüssel; `nicht_live` ist „Netz holt auf“.
func _grund_fallback(grund: StringName) -> String:
	if grund == KommandoWeg.GRUND_NICHT_LIVE:
		return _texte.call(BrennpunkteLesesicht.SPERRE_NICHT_LIVE)
	return _texte.call(grund)


# Öffnet den Schritt [param art] der Folge als Ebene 1; [constant KEINE] öffnet nichts.
func _folge_oeffnen(art: StringName) -> void:
	if art == KEINE or _stapel == null or _spielstand_gesperrt:
		return
	var sheet: Sheet = Sheet.new(art)
	if art == ABRECHNUNGSBOGEN:
		# Echter Bogen mit Knopfzeile „Weiter“ (Story 014); genau diese Hülle ist der Schritt der Folge.
		var bogen: Sheet = _bogen_huelle(true)
		if bogen != null:
			sheet = bogen
	_folge_sheet = null
	_oeffnen(sheet)
	_folge_sheet = sheet


func _folge_beenden() -> void:
	_folge_sheet = null
	_folge.beenden()


func _nachweis() -> FolgeNachZeitraffer.NachweisStand:
	if not _nachweis_quelle.is_valid() or _snapshot == null:
		return FolgeNachZeitraffer.NachweisStand.KEINER
	return _nachweis_quelle.call(_snapshot)


func _stichtag() -> bool:
	return _stichtag_quelle.is_valid() and _snapshot != null and _stichtag_quelle.call(_snapshot)


# Zahl der offenen Brennpunkte im letzten Snapshot (wie die Leiste, Regel 2).
func _offene() -> int:
	if not _brennpunkte_quelle.is_valid() or _snapshot == null:
		return 0
	var offen: int = 0
	for gesetzt: bool in _brennpunkte_quelle.call(_snapshot):
		if not gesetzt:
			offen += 1
	return offen


## Übergibt die Werte des Kontor-Zweigs (Story 023 Teil A): [param bogen] (`abrechnungsbogen.json`, auch Wortlaute des
## Kontors), [param grundsaetze] (`grundsaetze_blatt.json`), [param kredit] (`kredit_sheet.json`), [param gruende]
## (`kredit_gruende.json`; verkettet als Gründe-Quelle, solange [method grund_texte_setzen] keine eigene gesetzt hat),
## [param darstellung] (`darstellung.json`), [param grundsaetze_zeile_h] Feldhöhe des Grundsätze-Blatts. `null` lässt
## den jeweiligen Eintrag bei der leeren Hülle.
func kontor_werte_setzen(bogen: Abrechnungsbogen.Werte, grundsaetze: GrundsaetzeBlatt.Werte, kredit: KreditSheet.Werte,
		gruende: KreditSheet.Gruende, darstellung: DarstellungSheet.Werte, grundsaetze_zeile_h: float) -> void:
	_bogen_werte = bogen
	_grundsaetze_werte = grundsaetze
	_kredit_werte = kredit
	_darstellung_werte = darstellung
	_grundsaetze_zeile_h = grundsaetze_zeile_h
	if gruende != null and not _grund_text.is_valid():
		_grund_text = gruende.quelle(_grund_fallback)


## Übergibt die Quellen des Kontor-Zweigs: [param wirtschaft] `func(snapshot: Snapshot) -> WirtschaftLesesicht` (Lesesicht
## von Wirtschaft; `null` ohne), [param besitzer] des Spielers, [param hausfarbe] `func() -> String` (Hex aus
## `identitaet_lesen()`), [param kasse_neu_ab] `func() -> Variant` (Kasse an `neu_ab_s` oder `null`; ungültig: Saldo
## entfällt), [param regeln] Regeldaten `zins_bp`, `zinsdeckel_pm`, `tilgung_pm`, `kurz_teu`, `kais_max` (fehlend: 0).
func kontor_quellen_setzen(wirtschaft: Callable, besitzer: int, hausfarbe: Callable, kasse_neu_ab: Callable,
		regeln: Dictionary) -> void:
	_wirtschaft_quelle = wirtschaft
	_besitzer = besitzer
	_hausfarbe_quelle = hausfarbe
	_kasse_neu_ab_quelle = kasse_neu_ab
	_regeln = regeln.duplicate()


## Übergibt die Quelle der geltenden Grundsätze: `func(snapshot: Snapshot) -> Dictionary` (`{fach: wahl}` des Spielers aus
## der Lesesicht von Engpass und Grundsätze). Ohne Aufruf trägt im Grundsätze-Blatt keine Wahl „gilt jetzt“.
func grundsaetze_quelle_setzen(quelle: Callable) -> void:
	_grundsaetze_quelle = quelle


## Übergibt die Versionen des Spiels; mit ihnen trägt das Kontor den Eintrag „Was ist neu“ (Einstieg Regel 14).
func neuigkeiten_setzen(neuigkeiten: Neuigkeiten) -> void:
	_neuigkeiten = neuigkeiten


## Öffnet „Was ist neu“ als Ebene 1 mit [param versionen], neueste zuerst; „Weiter“ schließt es.
func neuigkeiten_oeffnen(versionen: Array[Neuigkeiten.Version]) -> void:
	_neuigkeiten_auswahl = versionen
	_oeffnen(EoNeuigkeitenBlatt.huelle(true))


## Übergibt die Geräte-Einstellungen der Sitzung (Story 020; der Host legt genau eine an) für das Darstellung-Sheet. Ihre
## Textgröße gilt ab sofort und nach jeder Änderung für alle Sheets, das Hinweisband, die Sperre des Spielstands und den
## Querformat-Hinweis (Regel 25). Leiste und Zeitzeile behalten ihre Größe (UX `hauptbildschirm.md`, Systemschrift).
func geraete_setzen(geraete: GeraeteEinstellungen) -> void:
	if _geraete != null:
		_geraete.schrift_geaendert.disconnect(_schrift_setzen)
	_geraete = geraete
	if _geraete != null:
		_geraete.schrift_geaendert.connect(_schrift_setzen)
		_schrift_setzen(_geraete.schrift_faktor_pm())


# Wendet den Schriftfaktor [param faktor_pm] an und zeichnet das offene Sheet neu.
func _schrift_setzen(faktor_pm: int) -> void:
	if faktor_pm == _schrift_pm:
		return
	_schrift_pm = faktor_pm
	_hinweisband.schrift_setzen(faktor_pm)
	_ek_werte = EoSchrift.skaliert(_ek_grund, EoSchrift.FELDER_KARTE, faktor_pm)
	_spielstand_werte = null
	_meldungen_skalieren()
	var thema: Theme = EoSchrift.thema(faktor_pm)
	for c: Control in [_sheet, _spielstand_sperre, _querformat]:
		c.theme = thema
	if _stapel == null or _stapel.leer():
		return
	if offene_oberflaeche() == SPIELSTAND:
		_menue.aufbauen(_menue.aus_band())
	elif not _inhalt_knoten is DarstellungSheet:
		# Das Blatt „Darstellung“ zeichnet sich selbst neu; sein Knopf meldet gerade diese Änderung.
		_inhalt_fuer = null
		_inhalt_abgleichen()
	_ebenen_kopf_setzen()
	_platz_setzen()


# Werte der Spielstand-Texte in der geltenden Textgröße.
func _meldungen_skalieren() -> void:
	_meldungen_werte = EoSchrift.skaliert(_meldungen_grund, EoSchrift.FELDER_MELDUNGEN, _schrift_pm)
	_messung_werte = EoSchrift.skaliert(_messung_grund, EoSchrift.FELDER_MESSUNG, _schrift_pm)
	_menue.messung_werte_setzen(_messung_werte)
	if _spielstand_sicht != null and _meldungen_werte != null:
		_menue.einrichten(_spielstand_sicht, _meldungen_werte)
		_spielstand_sperre.einrichten(_meldungen_werte)


# Meldet der Karte die Oberkante [param oben] des Sheets.
func _oberkante_melden(oben: float) -> void:
	_oberkante = oben
	_karte.sheet_oberkante(oben)


# Je Bild bei vergrößerter Schrift: Ein Sheet wächst dann über die gerechnete Oberkante hinaus; die Karte bekommt die
# wirkliche.
func _oberkante_nachmelden() -> void:
	if _schrift_pm == EoSchrift.NORMAL_PM or _stapel.leer() or _karte == null:
		return
	var oben: float = minf(_stapel.oberkante(), size.y - _sheet.size.y)
	if not is_equal_approx(oben, _oberkante):
		_oberkante_melden(oben)


## Inhaltsknoten des obersten Sheets (Kontor, Abrechnungsbogen, Darstellung, Kredit/Tilgen); `null` ohne.
func inhalt_knoten() -> Control:
	return _inhalt_knoten


## Das offene Grundsätze-Blatt (Logik; Zeichenknoten ist [method inhalt_knoten]); `null`, wenn es nicht oben liegt.
func grundsaetze_blatt() -> GrundsaetzeBlatt:
	return _grundsaetze


# Leiste „Kontor“: das Kontor als Ebene 1, mit Inhalt aus der Lesesicht von Wirtschaft, wenn eine Quelle gesetzt ist.
func _kontor_oeffnen() -> void:
	var ls: WirtschaftLesesicht = _wirtschaft()
	if ls == null or _bogen_werte == null:
		_oeffnen(Sheet.new(KONTOR))
		return
	_oeffnen(Kontor.huelle(_kontor_inhalt(ls), _bogen_werte))


func _kontor_inhalt(ls: WirtschaftLesesicht) -> Kontor.Inhalt:
	return Kontor.inhalt(ls, _besitzer, _bogen_werte, _neuigkeiten.aktuelle() if _neuigkeiten != null else "")


# Wahl im Kontor: setzt das Ziel mit eigener Hülle als Ebene 2 auf; die übrigen Wege führt [method Kontor.an_oberflaeche].
func _kontor_eintrag(eintrag: StringName) -> void:
	var ls: WirtschaftLesesicht = _wirtschaft()
	match eintrag:
		Kontor.EINTRAG_ABRECHNUNG:
			Kontor.an_oberflaeche(self, eintrag, _bogen_huelle(false))
			return
		Kontor.EINTRAG_EINSTIEG:
			einstieg_wiederholen_gewuenscht.emit()
			return
		Kontor.EINTRAG_NEUIGKEITEN:
			ebene_aufsetzen(EoNeuigkeitenBlatt.huelle(false))
			return
		Kontor.EINTRAG_DARSTELLUNG:
			if _geraete != null and _darstellung_werte != null:
				ebene_aufsetzen(DarstellungSheet.sheet(_geraete, _darstellung_werte))
				return
		Kontor.EINTRAG_KREDIT, Kontor.EINTRAG_TILGEN:
			if ls != null and _kredit_werte != null:
				var modus: KreditSheet.Modus = KreditSheet.Modus.KREDIT if eintrag == Kontor.EINTRAG_KREDIT else KreditSheet.Modus.TILGEN
				ebene_aufsetzen(KreditSheet.huelle(modus, _kredit_lage(ls), _kredit_werte))
				return
		Kontor.EINTRAG_GRUNDSAETZE:
			if _grundsaetze_werte != null and _grundsaetze_zeile_h > 0.0:
				_grundsaetze_oeffnen()
				return
		Kontor.EINTRAG_INVESTIEREN:
			if _investieren != null:
				_investieren.oeffnen()
				return
	Kontor.an_oberflaeche(self, eintrag)


# Prognose-Steuerung für Linien-Panel und Grundsätze-Blatt (ein Kandidat: die Wahl, Regel 14); null ohne Prognose-Port.
func _panel_steuerung() -> PrognoseSteuerung:
	return PrognoseSteuerung.new(_prognose, 1) if _prognose != null else null


func _grundsaetze_oeffnen() -> void:
	var blatt := GrundsaetzeBlatt.new(_kommandos, _weg_werte_holen(), _grundsaetze_werte, _sperre, _panel_steuerung(),
			int(_regeln.get("kurz_teu", 0)), int(_regeln.get("kais_max", 0)), _grund_satz, _besitzer)
	_grundsaetze_snapshot = _aktuelle_snapshot_id()
	blatt.oeffnen(_grundsaetze_snapshot, _geltende_grundsaetze())
	var huelle: Sheet = blatt.sheet_zu(_grundsaetze_zeile_h)
	# Vor dem Aufsetzen gesetzt: der Wechsel der obersten Ebene baut den Zeichenknoten über diesem Blatt.
	_grundsaetze = blatt
	_grundsaetze_fuer = huelle
	ebene_aufsetzen(huelle)
	if _stapel.leer() or not is_same(_stapel.oben(), huelle):
		blatt.schliessen()
		blatt.weg().loesen()
		_grundsaetze = null
		_grundsaetze_fuer = null
		return
	# Das Blatt bringt seinen Weg mit; als Weg seines Sheets folgt er Snapshot, Kernzustand und Zeit, zählt für
	# [method eingabe_frei] und wird beim Verlassen des Stapels gelöst.
	blatt.weg().kern_zustand_setzen(_kern_zustand)
	_wege[huelle] = blatt.weg()


# Geltende Wahl je Fach aus der Lesesicht von Engpass und Grundsätze; leer ohne Quelle.
func _geltende_grundsaetze() -> Dictionary:
	if not _grundsaetze_quelle.is_valid():
		return {}
	return _grundsaetze_quelle.call(_snapshot) as Dictionary


# Hülle des Abrechnungsbogens ([param in_folge] mit „Weiter“); `null` ohne Wirtschafts-Quelle oder Werte.
func _bogen_huelle(in_folge: bool) -> Sheet:
	var ls: WirtschaftLesesicht = _wirtschaft()
	if ls == null or _bogen_werte == null:
		return null
	return Abrechnungsbogen.huelle(_bogen_inhalt(ls), in_folge, _bogen_werte)


func _bogen_inhalt(ls: WirtschaftLesesicht) -> Abrechnungsbogen.Inhalt:
	var stichtage: int = _stichtage_quelle.call(_snapshot) if _stichtage_quelle.is_valid() and _snapshot != null else 0
	return Abrechnungsbogen.inhalt(ls, _besitzer, _kasse_neu_ab(), _bogen_werte, stichtage)


# Baut den Inhaltsknoten neu, wenn das oberste Sheet wechselt; das Grundsätze-Blatt schließt, sobald es nicht oben liegt.
func _inhalt_abgleichen() -> void:
	var oben: Sheet = null if _stapel.leer() else _stapel.oben()
	if _grundsaetze != null and not is_same(oben, _grundsaetze_fuer):
		_grundsaetze.schliessen()
		_grundsaetze = null
		_grundsaetze_fuer = null
	if is_same(oben, _inhalt_fuer):
		return
	_zug.abbrechen()
	# Verlässt Linien-Panel oder Grundsätze-Blatt die Oberkante, endet ihre gewählte Prognose auf der Karte.
	_panel_wahl_melden([Karte.WAHL_KEINE, -1, 0])
	if _inhalt_knoten != null:
		_sheet.remove_child(_inhalt_knoten)
		_inhalt_knoten.queue_free()
		_inhalt_knoten = null
	_inhalt_fuer = oben
	if _masse != null:
		_sheet_stil_setzen()
	_kredit_snapshot = -1
	_bp_kasten = null
	if _bp_liste != null and not _stapel.ebenen().has(_bp_liste_fuer):
		_bp_liste.schliessen()
		_bp_liste = null
		_bp_liste_fuer = null
	if _bp_sheet != null:
		# Verlässt das Sheet die Oberkante (Schließen, Ersetzen, „Hafen ansehen“ als Ebene 2), wird der Lauf verworfen;
		# kehrt es nach oben zurück, wird es neu geöffnet.
		_bp_sheet.schliessen()
		_bp_sheet = null
		# Die gewählte Prognose endet mit dem Sheet (Karte Story 021); der Knoten wird freigegeben und meldet nichts mehr.
		if _karte != null:
			_karte.prognose_wahl(Karte.WAHL_KEINE, -1, 0)
	_tastatur_ausgleichen()
	if oben == null:
		return
	if _karte_zweig_inhalt(oben):
		return
	var ls: WirtschaftLesesicht = _wirtschaft()
	if oben.art in SPIELSTAND_SHEETS:
		_spielstand_inhalt(oben)
		return
	match oben.art:
		KONTOR:
			if ls != null and _bogen_werte != null:
				var k := Kontor.new()
				_sheet.add_child(k)
				k.einrichten(_kontor_inhalt(ls), _bogen_werte)
				k.eintrag_getippt.connect(_kontor_eintrag)
				_inhalt_knoten = k
		ABRECHNUNGSBOGEN:
			if ls != null and _bogen_werte != null:
				var b := Abrechnungsbogen.new()
				_sheet.add_child(b)
				var farbe: String = _hausfarbe_quelle.call() if _hausfarbe_quelle.is_valid() else ""
				b.einrichten(_bogen_inhalt(ls), EoSchrift.skaliert(_bogen_werte, EoSchrift.FELDER_BOGEN, _schrift_pm),
						oben.mit_knopfzeile, farbe, folge_weiter, zurueck if _stapel.tiefe() >= 2 else Callable())
				# Investieren, Kredit und Tilgen heißen wie die Einträge des Kontors und führen denselben Weg (Ebene 2).
				b.eintrag_getippt.connect(_kontor_eintrag)
				_inhalt_knoten = b
		DARSTELLUNG:
			if _geraete != null and _darstellung_werte != null:
				var d := DarstellungSheet.new()
				_sheet.add_child(d)
				d.einrichten(_geraete, _darstellung_werte)
				d.aufbauen()
				_inhalt_knoten = d
		NEUIGKEITEN:
			if _neuigkeiten != null and _bogen_werte != null:
				var ebene_1: bool = oben.mit_knopfzeile
				var nb := EoNeuigkeitenBlatt.new(_neuigkeiten_auswahl if ebene_1 else _neuigkeiten.versionen,
						EoSchrift.skaliert(_bogen_werte, EoSchrift.FELDER_BOGEN, _schrift_pm),
						schliessen if ebene_1 else Callable())
				_sheet.add_child(nb)
				_inhalt_knoten = nb
				# Umbrechende Zeilen kennen ihre Höhe erst nach dem Layout.
				nb.rolle().inhalt().minimum_size_changed.connect(_platz_setzen, CONNECT_DEFERRED)
		KREDIT, TILGEN:
			if ls != null and _kredit_werte != null:
				var ks := KreditSheet.new()
				_sheet.add_child(ks)
				var modus: KreditSheet.Modus = KreditSheet.Modus.KREDIT if oben.art == KREDIT else KreditSheet.Modus.TILGEN
				_kredit_snapshot = _aktuelle_snapshot_id()
				ks.einrichten(modus, _kredit_lage(ls), _kredit_werte, kommando_weg(oben), _kredit_snapshot, _besitzer,
						_zeit_ms)
				ks.beendet.connect(func(f: Bestaetigungsstreifen.Folge) -> void:
					Bestaetigungsstreifen.folge_anwenden(f, schliessen, zurueck, _karte))
				_inhalt_knoten = ks
		GRUNDSAETZE:
			if _grundsaetze != null and is_same(oben, _grundsaetze_fuer):
				var g := EoGrundsaetzeBlattKnoten.new(_grundsaetze, _zeit_ms, _masse, _grundsaetze_zeile_h,
						_ek_werte.groesse_klein if _ek_werte != null else 0)
				_sheet.add_child(g)
				_inhalt_knoten = g
				g.nachweis_hinweis_setzen(_neue_nachweis_zeile())
				_ohne_nachweis_zeigen()
		INVESTIEREN:
			# Story 023 Teil F: Liste, Hafenwahl-Knöpfe und Kaufstreifen des Investieren-Blatts.
			if _investieren != null and is_same(oben, _investieren.sheet()):
				var ik := EoInvestierenBlattKnoten.new(_investieren, _zeit_ms, _texte, _masse, _ek_werte, _verweis_marke)
				_sheet.add_child(ik)
				_inhalt_knoten = ik
				ik.gezeichnet.connect(_platz_setzen)
		NACH_SCHIFFSKAUF:
			if _investieren != null and is_same(oben, _investieren.nach_schiffskauf()) and _zeile_werte != null:
				_nach_schiffskauf_bauen(oben)


# Knoten und Maße von „Nach dem Schiffskauf“ (UX `investieren.md`, Layout Zones): ein Feld, Knopfzeile, mindestens ein
# Linien-Eintrag. Wie beim Brennpunkt-Sheet ist K10 (`zeile_h` 80 auf schmalen Bildern) noch nicht umgesetzt.
func _nach_schiffskauf_bauen(oben: Sheet) -> void:
	oben.zeile_h = _zeile_werte.zeile_h
	oben.mit_knopfzeile = true
	oben.knoepfe = 2
	oben.liste_eintraege = PackedFloat64Array()
	for _e: Dictionary in _investieren.linien():
		oben.liste_eintraege.append(_zeile_werte.zeile_h)
	if _karte != null:
		_oberkante_melden(_stapel.oberkante())
	var k := EoNachSchiffskaufKnoten.new(_investieren, _zeit_ms, _texte, _masse.knopf_h, _zeile_werte.zeile_h, _ek_werte)
	_sheet.add_child(k)
	_inhalt_knoten = k


# Gibt dem scrollenden Teil des offenen Blatts seine Höhe: Das Blatt reicht höchstens bis zur unteren Grenze von
# `sheet_oben`, die Einträge von Kontor und Investieren-Blatt nie über `daumen_oben` (Regel 1).
func _platz_setzen() -> void:
	if _inhalt_knoten is LinienPanel:
		_platz_linie(_inhalt_knoten as LinienPanel)
		return
	if _inhalt_knoten is Abrechnungsbogen:
		_platz_bogen(_inhalt_knoten as Abrechnungsbogen)
		return
	var rolle: RollBereich = RollBereich.in_blatt(_inhalt_knoten) if _inhalt_knoten != null else null
	var investieren := _inhalt_knoten as EoInvestierenBlattKnoten
	if investieren != null and _masse != null:
		var fest: float = _masse.griff_h + _ebenen_kopf.hoehe() + _masse.rand_unten
		investieren.platz = _stapel.grenzen().x - fest
		investieren.hafenwahl_h = maxf(_masse.sheet_min - fest, 0.0)
	if rolle == null or _zug.masse == null:
		return
	var grenzen: Vector2 = _stapel.grenzen()
	var unten: float = _masse.rand_unten
	if _inhalt_knoten is EoNeuigkeitenBlatt:
		_stapel.oben().kopf_lesezeilen = PackedFloat64Array([(_inhalt_knoten as EoNeuigkeitenBlatt).lesehoehe()])
		if _karte != null and not is_equal_approx(_stapel.oberkante(), _oberkante):
			_oberkante_melden(_stapel.oberkante())
	rolle.scroll_deadzone = int(_masse.zug_ab)
	rolle.deckel = grenzen.y - unten if offene_oberflaeche() in [KONTOR, INVESTIEREN] else INF
	rolle.mindest = _masse.kopf_min - _masse.titel_h
	var hoehe: float = grenzen.x
	if _bahn_sheet != null and is_same(_stapel.oben(), _bahn_sheet):
		hoehe = minf(hoehe, size.y * HALBE_HOEHE - _zug.safe_u)
	rolle.platz = hoehe - _masse.griff_h - _ebenen_kopf.hoehe() - unten
	if _inhalt_knoten is EoSpielstandSheetKnoten:
		# Sein unterer Rand samt Safe Area ist schon ein Teil der Spalte. Die Vorschau braucht mehr als eine Lesezeile.
		rolle.platz += unten + _zug.safe_u
		rolle.mindest = _masse.kopf_min
	if _inhalt_knoten is Kontor and _ek_werte != null:
		rolle.hinweis_setzen(_weitere_text, _ek_werte.groesse_klein, _ek_werte.schrift_leise, _masse.sheet_grund)


# Abrechnungsbogen: feste Oberkante `bogen_oben`, die Einträge beginnen bei `daumen_oben` (UX `kontor.md`, Layout Zones).
func _platz_bogen(b: Abrechnungsbogen) -> void:
	if _zug.masse == null:
		return
	var grenzen: Vector2 = _stapel.grenzen()
	b.lage_setzen(grenzen.x - _masse.rand_unten, grenzen.y - _masse.rand_unten, _masse.rand_ui)
	for rolle: RollBereich in [b.zeilen(), b.liste()]:
		rolle.scroll_deadzone = int(_masse.zug_ab)
	if _ek_werte != null:
		b.liste().hinweis_setzen(_weitere_text, _ek_werte.groesse_klein, _bogen_werte.petrol, _bogen_werte.knochenweiss)


# Linien-Panel: Hülle und Bereiche nach GDD „Aufbau jeder Oberfläche“. Die Liste reicht von `daumen_oben` bis zu den
# Feldern, der Kopf bekommt den Platz darüber. Bei vergrößerter Schrift scrollen die Felder, damit Kopf, ein Eintrag und
# Knopf im Bild bleiben (Regel 25).
func _platz_linie(lp: LinienPanel) -> void:
	if _zug.masse == null or _stapel.leer() or lp.kopf() == null:
		return
	var huelle: Sheet = _stapel.oben()
	var kopf_mindest: float = _masse.kopf_min - _masse.titel_h
	lp.kopf().mindest = kopf_mindest
	lp.kopf().scroll_deadzone = int(_masse.zug_ab)
	# Umbrechende Lesezeilen kennen ihre Höhe erst nach dem Layout, und ein Snapshot kann sie ändern.
	if not lp.kopf().inhalt().minimum_size_changed.is_connected(_platz_setzen):
		lp.kopf().inhalt().minimum_size_changed.connect(_platz_setzen, CONNECT_DEFERRED)
	if not huelle.streifen_aktiv() and lp.liste() != null:
		huelle.feld_hoehen = lp.feld_hoehen(_feld_zuwachs(lp))
		huelle.n_felder = huelle.feld_hoehen.size()
		huelle.mit_knopfzeile = true
		huelle.knoepfe = 1
		huelle.liste_eintraege = PackedFloat64Array()
		for _e: Node in lp.liste().inhalt().get_children():
			huelle.liste_eintraege.append(lp.eintrag_h())
		huelle.kopf_lesezeilen = PackedFloat64Array([lp.kopf().inhalt().get_combined_minimum_size().y])
		var felder: float = huelle.felder_h()
		if _schrift_pm != EoSchrift.NORMAL_PM:
			var fest: float = _masse.griff_h + _titel_h(lp) + kopf_mindest + lp.eintrag_h() + lp.setzen_h() + _masse.rand_unten
			felder = minf(lp.felder().inhalt().get_combined_minimum_size().y,
					maxf(_stapel.grenzen().x - fest, _masse.bedien_min))
			huelle.feld_hoehen = PackedFloat64Array([felder])
			huelle.n_felder = 1
			if not lp.felder().inhalt().minimum_size_changed.is_connected(_platz_setzen):
				lp.felder().inhalt().minimum_size_changed.connect(_platz_setzen, CONNECT_DEFERRED)
		lp.felder().deckel = felder
		lp.liste().deckel = maxf(_stapel.grenzen().y - _masse.rand_unten - felder - lp.setzen_h(), lp.eintrag_h())
		for rolle: RollBereich in [lp.liste(), lp.felder()]:
			rolle.scroll_deadzone = int(_masse.zug_ab)
		lp.liste().hinweis_setzen(_weitere_text, _ek_werte.groesse_klein, _ek_werte.schrift_leise, _masse.sheet_grund)
	lp.kopf().platz = _stapel.grenzen().x - _masse.griff_h - _ebenen_kopf.hoehe() - _masse.rand_unten
	if _karte != null and not is_equal_approx(_stapel.oberkante(), _oberkante):
		_oberkante_melden(_stapel.oberkante())


# Höhe der Titelzeile über dem Inhalt [param lp]: die des Ebenen-Kopfs oder die eigene.
func _titel_h(lp: LinienPanel) -> float:
	return _ebenen_kopf.hoehe() if _ebenen_kopf.visible else (lp.get_node(^"Titel") as Control).get_combined_minimum_size().y


# Zuwachs je Feld in dp, wenn die längste mögliche Prognose-Zeile nicht in eine Zeile passt (K10).
func _feld_zuwachs(lp: LinienPanel) -> float:
	if _zeile_werte == null or size.x <= 0.0:
		return 0.0
	var platz: float = lp.prognose_breite(size.x - 2.0 * _masse.rand_ui)
	var schrift: Font = get_theme_default_font()
	var messen: Callable = func(text: String) -> float:
		return schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, _ek_grund.groesse_klein).x
	var ohne_namen: Array[String] = []
	return PrognoseZeile.new(_zeile_werte).feld_h(ohne_namen, platz, platz, messen) - _zeile_werte.zeile_h


# Hinweis am Ende eines gescrollten Listenbereichs (`panels.md` PN-4).
func _weitere_text(n: int) -> String:
	return _texte.call(&"eo_liste_weitere_eins") if n == 1 \
			else String(_texte.call(&"eo_liste_weitere")).format({"n": n})


# „‹ Zurück“ und Titel über dem Blatt der Ebene 2 (Regel 5). Die Sheets des Spielstands und der
# Abrechnungsbogen zeichnen ihren Kopf selbst.
func _ebenen_kopf_setzen() -> void:
	if _masse == null or _stapel.tiefe() < 2 or _stapel.oben().art in SPIELSTAND_SHEETS or _ist_bogen():
		_ebenen_kopf.verbergen()
	else:
		var werte: SpielstandSheetsWerte = _spielstand_werte_holen()
		var ersatz: String = ""
		var schluessel: String = _TITEL_OHNE_ZEILE.get(_stapel.oben().art, "")
		if _bogen_werte != null and schluessel != "":
			ersatz = _bogen_werte.f(schluessel)
		var farbe: Color = _bogen_werte.knochenweiss if _bogen_werte != null else _masse.griff_farbe
		_ebenen_kopf.zeigen(_inhalt_knoten, ersatz, werte.text(&"zurueck") if werte != null else "", farbe, _masse)
	_kopf_platz_geben()


# Rückt den Inhalt unter die Titelzeile; nur bei geänderter Höhe, weil ein langer Titel umbrechen kann.
func _kopf_platz_geben() -> void:
	var stil: StyleBox = _sheet.get_theme_stylebox(&"panel")
	if _masse == null or is_equal_approx(stil.content_margin_top, _kopf_rand()):
		return
	_sheet_stil_setzen()
	_platz_setzen()


func _spielstand_werte_holen() -> SpielstandSheetsWerte:
	if _spielstand_werte == null:
		_spielstand_werte = EoSchrift.skaliert(
				SpielstandSheetsWerte.aus_text(FileAccess.get_file_as_string(SpielstandSheetsWerte.DATEI)),
				EoSchrift.FELDER_SPIELSTAND, _schrift_pm)
	return _spielstand_werte


func _spielstand_inhalt(oben: Sheet) -> void:
	_spielstand_werte_holen()
	var stand: EoSpielstandSheets.Stand = _spielstand.stand(oben)
	if stand == null or _spielstand_werte == null or _meldungen_werte == null:
		return
	var netz: String = _texte.call(BrennpunkteLesesicht.SPERRE_NICHT_LIVE) if stand.art == EoSpielstandSheets.VERGLEICH else ""
	var k := EoSpielstandSheetKnoten.new(_spielstand, stand, _meldungen_werte, _spielstand_werte, _masse, _plattform,
			ortszeit.versatz_s / 60, zurueck if _stapel.tiefe() >= 2 else Callable(),
			func() -> bool: return _lesesicht == null or _lesesicht.kern_status().zustand == KernZustand.LIVE, netz)
	k.messung_werte_setzen(_messung_werte)
	k.tippflaechen_einrichten(spielstand_inhalt, func() -> bool: return not _sperre.alles_gesperrt())
	_sheet.add_child(k)
	_inhalt_knoten = k


# Regel 13: „Text einfügen“ steht mit der Unterkante auf der Tastatur; jedes andere Sheet am unteren Rand. Ein Zug am
# Griff verschiebt das Sheet dazu nach unten (Regel 6).
func _tastatur_ausgleichen() -> void:
	var hoehe: float = 0.0
	if _plattform != null and offene_oberflaeche() == EoSpielstandSheets.TEXT:
		hoehe = _plattform.lage().tastatur_hoehe
	_sheet.offset_bottom = _zug.versatz() - hoehe
	_sheet.offset_top = _zug.versatz() - hoehe


# Je neuem Snapshot: Kredit/Tilgen bekommt die neue Lage (Story 013), das Grundsätze-Blatt prüft neu.
func _kontor_zweig_aktualisieren(jetzt: int) -> void:
	if _inhalt_knoten is KreditSheet and _snapshot.snapshot_id != _kredit_snapshot:
		var ls: WirtschaftLesesicht = _wirtschaft()
		if ls != null:
			_kredit_snapshot = _snapshot.snapshot_id
			(_inhalt_knoten as KreditSheet).lage_melden(_kredit_lage(ls), _kredit_snapshot)
	if _grundsaetze != null:
		if _snapshot.snapshot_id != _grundsaetze_snapshot:
			_grundsaetze_snapshot = _snapshot.snapshot_id
			_grundsaetze.snapshot(_grundsaetze_snapshot, _geltende_grundsaetze())
		_grundsaetze.aktualisieren(jetzt)


func _kredit_lage(ls: WirtschaftLesesicht) -> KreditSheet.Lage:
	return KreditSheet.Lage.aus_lesesicht(ls, int(_regeln.get("zins_bp", 0)), int(_regeln.get("zinsdeckel_pm", 0)),
			int(_regeln.get("tilgung_pm", 0)))


func _wirtschaft() -> WirtschaftLesesicht:
	if not _wirtschaft_quelle.is_valid():
		return null
	var s: Snapshot = _snapshot
	if s == null and _lesesicht != null:
		s = _lesesicht.snapshot()
	return _wirtschaft_quelle.call(s) as WirtschaftLesesicht


func _kasse_neu_ab() -> Variant:
	return _kasse_neu_ab_quelle.call() if _kasse_neu_ab_quelle.is_valid() else null


func _aktuelle_snapshot_id() -> int:
	if _snapshot != null:
		return _snapshot.snapshot_id
	return _lesesicht.snapshot().snapshot_id if _lesesicht != null else 0


func _weg_werte_holen() -> KommandoWeg.Werte:
	if _weg_werte == null:
		_weg_werte = KommandoWeg.Werte.aus_text(FileAccess.get_file_as_string(KommandoWeg.Werte.DATEI))
	return _weg_werte


## Übergibt die Werte des Karte-Zweigs (Story 023 Teil B): [param ergebnis] Farben und Größen
## (`ergebniskarte.json`), Wortlaute von Linien-Panel ([param linien], `linien_panel.json`), Schiffs-Panel und
## Infokarte ([param schiffs], [param info], `schiffs_panel.json`), Hafen-Panel ([param hafen], `hafen_panel.json`)
## und die Werte der Prognose-Zeile ([param zeile], `prognose_zeile.json`). `null` lässt das jeweilige Sheet leer.
func karte_zweig_werte_setzen(ergebnis: ErgebniskarteWerte, linien: LinienPanel.Texte, schiffs: SchiffsPanel.Texte,
		hafen: HafenPanel.Texte, info: InfokarteFremdeLinie.Texte, zeile: PrognoseZeile.Werte) -> void:
	_ek_grund = ergebnis
	_ek_werte = EoSchrift.skaliert(_ek_grund, EoSchrift.FELDER_KARTE, _schrift_pm)
	_linien_texte = linien
	_schiffs_texte = schiffs
	_hafen_texte = hafen
	_info_texte = info
	_zeile_werte = zeile
	_panel_zeile = null


## Übergibt die Leser des Karte-Zweigs: [param liste] `func(snapshot: Snapshot) -> BrennpunktListe` (Liste des
## Spielers aus der Lesesicht von Brennpunkte und Maßnahmen); [param linie], [param schiff], [param hafen] und
## [param fremde_linie] sind `func(snapshot: Snapshot, kennung: int) -> Daten` des jeweiligen Panels
## ([LinienPanel.Daten], [SchiffsPanel.Daten], [HafenPanel.Daten], [InfokarteFremdeLinie.Daten]). Ungültig: das
## Panel erscheint ohne Leser und bleibt leer.
func karte_zweig_quellen_setzen(liste: Callable, linie: Callable, schiff: Callable, hafen: Callable,
		fremde_linie: Callable) -> void:
	_liste_quelle = liste
	_linie_leser = linie
	_schiff_leser = schiff
	_hafen_leser = hafen
	_fremde_leser = fremde_linie


## Übergibt die Quelle der Ergebniskarten auf den Treffer Kerbe (Story 028; Karte Regel 15): [param quelle] ist
## `func(snapshot: Snapshot, log_positionen: PackedInt64Array) -> Array[Ergebniskarte.Daten]`, je gemeldeter Log-Position die
## Karte ihres Nachweis-Eintrags aus der Lesesicht des Nachweises. Ungültig: das Sheet öffnet leer.
func ergebniskarten_quelle_setzen(quelle: Callable) -> void:
	_ergebniskarten_quelle = quelle


## Setzt die Quelle der Bahn für „Liste → Karte“ (Nachweis Regel 4): [param quelle] ist
## `func(snapshot: Snapshot, bezug: int) -> Array[PackedVector2Array]` mit der Bahn des Eingriffs `bezug` im Referenzraum
## der Karte. Ungültig: Ein Tipp auf eine Ergebniskarte bleibt ohne Wirkung.
func bahn_quelle_setzen(quelle: Callable) -> void:
	_bahn_quelle = quelle


# Nachweis, Game Feel „Liste → Karte“: Das Sheet geht auf höchstens halbe Höhe, die Karte zeigt die Bahn von
# [param karte] im freien Teil darüber. Dafür gilt das Sheet für die Karte wie das Rückkehr-Halbblatt.
func _bahn_zeigen(karte: Ergebniskarte) -> void:
	if not _bahn_quelle.is_valid() or _sperre.alles_gesperrt() or not eingabe_frei():
		return
	if _bahn_sheet == null:
		var a: KarteAusschnitt = _karte.ausschnitt()
		_nah_vorher = a != null and a.nah
		if _nah_vorher:
			_nah_mitte = a.mitte
			_nah_versatz = a.versatz_nah
	_bahn_sheet = _stapel.oben()
	var quelle: Callable = _bahn_quelle
	var bezug: int = karte.bezug()
	_karte.nachweis_bahnen_quelle_setzen(func(snapshot: Snapshot) -> Array[PackedVector2Array]:
		return quelle.call(snapshot, bezug))
	_karte.welt()
	_platz_setzen()
	_bahn_oben = -1.0
	_bahn_oberkante_melden()


# Meldet der Karte die wirkliche Oberkante des halben Sheets; sie steht erst nach dem Layout fest.
func _bahn_oberkante_melden() -> void:
	if _bahn_sheet == null:
		return
	var oben: float = size.y - _sheet.size.y
	if not is_equal_approx(oben, _bahn_oben):
		_bahn_oben = oben
		_karte.halbblatt_oberkante(oben)


# Die Karte richtet sich wieder nach allen Nachweisen und fährt zurück; stand vorher die Nahsicht, steht sie wieder.
func _bahn_beenden() -> void:
	_bahn_sheet = null
	_karte.nachweis_bahnen_quelle_setzen(Callable())
	_karte.halbblatt_oberkante(size.y)
	if _nah_vorher:
		_karte.nah()
		var a: KarteAusschnitt = _karte.ausschnitt()
		a.mitte = _nah_mitte
		a.versatz_nah = _nah_versatz
	_nah_vorher = false


## Die offene Brennpunktliste (Logik, Story 008), auch unter einem Brennpunkt-Sheet; `null` ohne.
func brennpunktliste() -> EoBrennpunktliste:
	return _bp_liste


# Baut den Inhaltsknoten der Sheets aus Karte und Leiste (Story 023 Teil B); `true`, wenn [param oben] dazugehört.
func _karte_zweig_inhalt(oben: Sheet) -> bool:
	var kennung: int = oben.kennungen[0] if not oben.kennungen.is_empty() else 0
	var knoten: Control = null
	match oben.art:
		BRENNPUNKT:
			_bp_sheet_bauen(oben, kennung)
			return true
		BRENNPUNKTLISTE:
			if _liste_quelle.is_valid():
				_bp_kasten = VBoxContainer.new()
				_bp_kasten.name = "Brennpunktliste"
				_bp_kasten.add_theme_constant_override(&"separation", 0)
				_sheet.add_child(_bp_kasten)
				_inhalt_knoten = _bp_kasten
				var s: Snapshot = _snapshot if _snapshot != null else _lesesicht.snapshot()
				if _bp_liste != null:
					# Zurück aus dem Brennpunkt-Sheet (Ebene 2): Die Liste liest neu.
					_bp_liste.sheet_geschlossen(s)
				else:
					_bp_liste = EoBrennpunktliste.new(_liste_quelle, _texte)
					_bp_liste_fuer = oben
					_bp_liste.uebernommen.connect(_bp_liste_zeichnen)
					_bp_liste.oeffnen(s)
			return true
		LINIE:
			if _ek_werte != null and _linien_texte != null:
				var lp := LinienPanel.new(_ek_werte, _linien_texte, kommando_weg(oben), _panel_steuerung(), _besitzer,
						_gebunden(_linie_leser, kennung))
				lp.zeit_quelle_setzen(_zeit_ms)
				lp.schiff_gewaehlt.connect(func(id: int) -> void:
					ebene_aufsetzen(Sheet.new(SCHIFF, PackedInt64Array([id]))))
				lp.aufloesen_gewaehlt.connect(func(_id: int) -> void: _aufloesen_oeffnen(lp))
				# Nach dem Stapel: Er stellt beim Schließen des Streifens die Hülle erst wieder her.
				lp.aufbau_geaendert.connect(_platz_setzen, CONNECT_DEFERRED)
				knoten = lp
		SCHIFF:
			if _ek_werte != null and _schiffs_texte != null:
				var sp := SchiffsPanel.new(_ek_werte, _schiffs_texte, _gebunden(_schiff_leser, kennung))
				sp.zur_linie.connect(func(linie_id: int) -> void:
					_oeffnen(Sheet.new(LINIE, PackedInt64Array([linie_id])), LINIE)
					_karte.linienfilter(linie_id))
				knoten = sp
		HAFEN:
			if _ek_werte != null and _hafen_texte != null:
				var hp := HafenPanel.new(_ek_werte, _hafen_texte, _gebunden(_hafen_leser, kennung))
				hp.linie_gewaehlt.connect(_linie_als_ebene_2_oeffnen)
				hp.schiff_gewaehlt.connect(func(id: int) -> void:
					ebene_aufsetzen(Sheet.new(SCHIFF, PackedInt64Array([id]))))
				knoten = hp
		INFOKARTE_FREMDE_LINIE:
			if _ek_werte != null and _info_texte != null:
				knoten = InfokarteFremdeLinie.new(_ek_werte, _info_texte, _gebunden(_fremde_leser, kennung))
		ERGEBNISKARTEN:
			# Regel 17, Zeile „Kerbe“: nur Inhalt und „Zur Linie“, kein Ruf an die Karte beim Öffnen, kein Kommando (Story 028).
			if _ek_werte != null and _ergebniskarten_quelle.is_valid():
				var quelle: Callable = _ergebniskarten_quelle
				var positionen: PackedInt64Array = oben.kennungen
				var es := ErgebniskartenSheet.new(_ek_werte, func(s: Snapshot) -> Array: return quelle.call(s, positionen),
						_schiffs_texte, _masse.zug_ab)
				es.zur_linie.connect(_linie_als_ebene_2_oeffnen)
				es.karte_angetippt.connect(func(i: int) -> void: _bahn_zeigen(es.karten()[i]))
				knoten = es
		_:
			return false
	if knoten != null:
		_sheet.add_child(knoten)
		_inhalt_knoten = knoten
		var s: Snapshot = _snapshot if _snapshot != null else (_lesesicht.snapshot() if _lesesicht != null else null)
		knoten.call(&"aktualisieren", s)
	return true


# Eintrag in „Linien je Hafen“ (Regel 8) und „Zur Linie“ im Sheet der Kerbe (Regel 17): Linien-Panel als Ebene 2 mit
# Linienfilter.
func _linie_als_ebene_2_oeffnen(linie_id: int) -> void:
	if _sperre.alles_gesperrt() or not eingabe_frei():
		return
	_karten_ruf = LINIE
	ebene_aufsetzen(Sheet.new(LINIE, PackedInt64Array([linie_id])))
	_karte.linienfilter(linie_id)


# „Linie auflösen“ im Linien-Panel [param lp]: Bestätigungsstreifen im Sheet (Regel 7), gezeichnet im Panel.
func _aufloesen_oeffnen(lp: LinienPanel) -> void:
	if _sperre.alles_gesperrt() or not eingabe_frei() or _stapel.leer() or _stapel.oben().streifen_aktiv():
		return
	var st: Bestaetigungsstreifen = lp.aufloesen_streifen()
	lp.streifen_zeigen(st)
	streifen_oeffnen(st)


# Bindet [param kennung] an einen Leser `func(snapshot, kennung) -> Daten`; ungültig bleibt ungültig.
func _gebunden(leser: Callable, kennung: int) -> Callable:
	if not leser.is_valid():
		return Callable()
	return func(s: Snapshot) -> Object: return leser.call(s, kennung)


# Zeichnet die übernommene Kopie der Brennpunktliste (UX `brennpunkt.md`, Component Inventory): Titel, „Alles bearbeitet.
# Das Netz läuft.“ beim natürlichen Stopp, je Eintrag „Ort · Art“ mit Beleg, Kerbe oder „Hier hilft gerade keine
# Maßnahme.“, dann „und N weitere“; die Reihenfolge kommt unverändert aus der Liste.
func _bp_liste_zeichnen() -> void:
	var kasten: VBoxContainer = _bp_kasten
	if _bp_liste == null or kasten == null:
		return
	for kind: Node in kasten.get_children():
		kasten.remove_child(kind)
		kind.queue_free()
	var werte: EoFeldWerte = EoFeldWerte.laden()
	var eintraege: Array[Brennpunkt] = _bp_liste.eintraege()
	var zustaende: Array[StringName] = _bp_zustaende(eintraege)
	var titel := EoTitelLabel.new()
	titel.name = "Titel"
	titel.text = _texte.call(S_TITEL_LISTE)
	titel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	titel.custom_minimum_size.y = _masse.titel_h if _masse != null else 0.0
	if _ek_werte != null:
		titel.add_theme_font_size_override(&"font_size", _ek_werte.groesse_satz)
		titel.add_theme_color_override(&"font_color", _ek_werte.schrift)
	kasten.add_child(titel)
	var fertig: bool = not zustaende.has(EoBrennpunktText.OFFEN)
	if fertig:
		kasten.add_child(_bp_lesezeile("Leer", String(_texte.call(EoBrennpunktliste.S_ALLES_BEARBEITET)), werte, 0.0))
	_bp_liste_masse(eintraege.size(), fertig, werte)
	var s: Snapshot = _snapshot if _snapshot != null else _lesesicht.snapshot()
	var i: int = 0
	for bp: Brennpunkt in eintraege:
		# Listeneinträge haben die Feldhöhe 60 dp (UX `brennpunkt.md`, Layout Zones).
		var b := EoZweiZeilenEintrag.new(_zeile_werte.zeile_h if _zeile_werte != null else 0.0, _ek_werte)
		b.name = "Eintrag%d" % i
		b.listenform_setzen(werte, String(_texte.call(EoBrennpunktSheetKnoten.S_PFEIL)),
				_ek_werte.schrift_leise if _ek_werte != null else Color.WHITE)
		var t: EoBrennpunktText = _bp_text(bp, s)
		var zeile2: String = t.beleg
		if zustaende[i] == EoBrennpunktText.BEARBEITET:
			zeile2 = _texte.call(S_GESETZT)
		elif zustaende[i] == EoBrennpunktText.OHNE_MASSNAHME:
			zeile2 = _texte.call(EoBrennpunktSheetKnoten.S_KEINE_MASSNAHME)
		b.setzen(t.eintrag, zeile2)
		b.kerbe_setzen(zustaende[i] == EoBrennpunktText.BEARBEITET)
		if bp.art == Brennpunkt.Art.ENGPASS and _verweis_marke != null:
			b.marke_setzen(_verweis_marke)
		var gewaehlt: Brennpunkt = bp
		b.pressed.connect(func() -> void: _bp_aus_liste_oeffnen(gewaehlt))
		kasten.add_child(b)
		i += 1
	if _bp_liste.weitere() > 0:
		kasten.add_child(_bp_lesezeile("Weitere", _bp_liste.weitere_text(), werte, werte.einzug))


# Lesezeile der Brennpunktliste, 24 dp, Knochen-Zwei; [param einzug] rückt sie unter den Text der Einträge.
func _bp_lesezeile(knoten: String, text: String, werte: EoFeldWerte, einzug: float) -> Label:
	var l := Label.new()
	l.name = knoten
	l.text = text
	l.custom_minimum_size.y = werte.lesezeile_h
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var stil := StyleBoxEmpty.new()
	stil.content_margin_left = einzug
	l.add_theme_stylebox_override(&"normal", stil)
	if _ek_werte != null:
		l.add_theme_font_size_override(&"font_size", _ek_werte.groesse_klein)
		l.add_theme_color_override(&"font_color", _ek_werte.schrift_leise)
	return l


# Maße der Liste für `sheet_oben` und den Fokus der Karte (UX `brennpunkt.md`, Layout Zones: Einträge 60, Folgezeile 24).
func _bp_liste_masse(n: int, stopp: bool, werte: EoFeldWerte) -> void:
	if _bp_liste_fuer == null or _zeile_werte == null:
		return
	var hoehen := PackedFloat64Array()
	for _i: int in n:
		hoehen.append(_zeile_werte.zeile_h)
	if _bp_liste.weitere() > 0:
		hoehen.append(werte.lesezeile_h)
	_bp_liste_fuer.liste_eintraege = hoehen
	_bp_liste_fuer.kopf_lesezeilen = PackedFloat64Array([werte.lesezeile_h]) if stopp else PackedFloat64Array()
	if _masse != null and not _stapel.leer() and is_same(_stapel.oben(), _bp_liste_fuer):
		_oberkante_melden(_stapel.oberkante())


# Zustand je Eintrag; ohne Quelle gilt jeder als offen.
func _bp_zustaende(eintraege: Array[Brennpunkt]) -> Array[StringName]:
	var aus: Array[StringName] = []
	if _bp_zustand_quelle.is_valid():
		aus.assign(_bp_zustand_quelle.call(eintraege))
	else:
		aus.resize(eintraege.size())
		aus.fill(EoBrennpunktText.OFFEN)
	return aus


# Wortlaute von [param bp]; ohne Quelle nur die Art.
func _bp_text(bp: Brennpunkt, s: Snapshot) -> EoBrennpunktText:
	if _bp_text_quelle.is_valid():
		return _bp_text_quelle.call(bp, s)
	var t := EoBrennpunktText.new()
	t.titel = _texte.call(StringName("bm_art_%d" % bp.art))
	t.eintrag = t.titel
	return t


## Übergibt die Wortlaute der Brennpunkte: [param texte] ist
## `func(brennpunkt: Brennpunkt, snapshot: Snapshot) -> EoBrennpunktText`; [param zustaende]
## `func(brennpunkte: Array[Brennpunkt]) -> Array[StringName]` liefert je Eintrag [constant EoBrennpunktText.OFFEN],
## [constant EoBrennpunktText.BEARBEITET] oder [constant EoBrennpunktText.OHNE_MASSNAHME]; [param warnung]
## `func() -> String` den N18-Hinweis des Nachweises („“ ohne). Ohne Quelle steht nur die Art, und jeder gilt als offen.
func brennpunkt_texte_quellen_setzen(texte: Callable, zustaende: Callable, warnung: Callable) -> void:
	_bp_text_quelle = texte
	_bp_zustand_quelle = zustaende
	_bp_warnung_quelle = warnung


# Satz zur Folge einer Grundsatz-Maßnahme (UR9; Wortlaute von Engpass und Grundsätze); sonst leer.
func _bp_folge(k: Kommando) -> String:
	if k.art != EngpassApi.ART_GRUNDSATZ_SETZEN or _grundsaetze_werte == null:
		return ""
	return _grundsaetze_werte.folge(String(k.nutzdaten.get(EngpassApi.NUTZ_WAHL, "")), int(_regeln.get("kurz_teu", 0)))


# Feldhöhe `zeile_h` für die Maßnahmen [param kandidaten] beim Öffnen (K10, K11): 80 statt 60, wenn ein Name oder die
# längste mögliche Prognose-Zeile auf der Breite des Sheets nicht in ihre Zeile passt; bei vergrößerter Schrift mehr.
func _bp_zeile_h(kandidaten: Array[Kommando], s: Snapshot) -> float:
	if _masse == null or _ek_werte == null or size.x <= 0.0:
		return _zeile_werte.zeile_h
	var werte: EoFeldWerte = EoFeldWerte.laden()
	var namen: Array[String] = []
	for k: Kommando in kandidaten:
		namen.append(_bp_feld_name(k, s))
	var schrift: Font = get_theme_default_font()
	var messen: Callable = func(text: String, groesse: int) -> float:
		return schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, groesse).x
	var b: float = size.x - 2.0 * _masse.rand_ui
	var zeile := PrognoseZeile.new(_zeile_werte)
	var h: float = zeile.feld_h(namen, b - werte.neben_name(), b - werte.neben_zeile2(),
			messen.bind(_ek_werte.groesse_satz), messen.bind(_ek_werte.groesse_klein))
	if _schrift_pm == EoSchrift.NORMAL_PM:
		return h
	# Vergrößerte Schrift (Regel 25): Name und Prognose-Zeile dürfen über mehrere Zeilen gehen, das Feld fasst die längsten.
	var hoechste: Callable = func(texte: Array[String], breite: float, groesse: int) -> float:
		var hoch: float = 0.0
		for text: String in texte:
			hoch = maxf(hoch, schrift.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, breite, groesse).y)
		return ceilf(hoch)
	return maxf(h, float(hoechste.call(namen, b - werte.neben_name(), _ek_werte.groesse_satz))
			+ float(hoechste.call(zeile.moegliche_zeilen(), b - werte.neben_zeile2(), _ek_werte.groesse_klein))
			+ werte.feld_luecke)


# Tipp auf einen Eintrag der Brennpunktliste: Brennpunkt-Sheet als Ebene 2 mit Fokus auf der Karte (UX `brennpunkt.md`,
# Navigation; Story 031).
func _bp_aus_liste_oeffnen(bp: Brennpunkt) -> void:
	var sheet: Sheet = _bp_huelle(bp)
	ebene_aufsetzen(sheet)
	if _stapel.ebenen().has(sheet):
		_karten_ruf = BRENNPUNKT
		_karte.fokus([[sheet.kennungen[0], sheet.kennungen[1]]])


## Übergibt die Quellen des Brennpunkt-Sheets (Story 023 Teil C): [param kandidaten] ist
## `func(brennpunkt: Brennpunkt) -> Array[Kommando]` (Lesesicht von Brennpunkte und Maßnahmen,
## [method BrennpunkteLesesicht.kandidaten]); [param massnahmen_je_brennpunkt] die Zahl der Felder aus den Regeldaten.
## Ohne gültige Kandidaten-Quelle oder Brennpunktliste ([method karte_zweig_quellen_setzen]) bleibt das Sheet leer.
func brennpunkt_quellen_setzen(kandidaten: Callable, massnahmen_je_brennpunkt: int) -> void:
	_kandidaten_quelle = kandidaten
	_massnahmen_je_bp = massnahmen_je_brennpunkt


## Übergibt die Verweise des Brennpunkt-Sheets auf Investitionen: [param quelle] ist
## `func(brennpunkt: Brennpunkt) -> Array[StringName]` ([method BrennpunkteLesesicht.verweise]), [param marke] gibt den
## Verweis-Einträgen des Investieren-Blatts die Engpass-Raute der Karte. Ohne Quelle steht kein Verweis-Knopf.
func brennpunkt_verweise_setzen(quelle: Callable, marke: KarteWerte) -> void:
	_verweise_quelle = quelle
	_verweis_marke = marke


## Übergibt die Quelle des Hinweises „Ohne eigenen Nachweis“ in Brennpunkt-Sheet und Grundsätze-Blatt: [param quelle] ist
## `func() -> int` und liefert die Zahl der Maßnahmen im Fenster, sobald die Grenze erreicht ist, sonst 0 (Brennpunkte und
## Maßnahmen Regel 4). Ohne Quelle fehlt der Hinweis. Er sperrt nichts.
func ohne_nachweis_quelle_setzen(quelle: Callable) -> void:
	_ohne_nachweis_quelle = quelle
	_ohne_nachweis_id = -1


func _neue_nachweis_zeile() -> EoHinweisZeile:
	return EoHinweisZeile.new(_ek_werte.schrift_leise if _ek_werte != null else Color.WHITE,
			_masse.luecke if _masse != null else 0.0, _ek_werte.groesse_klein if _ek_werte != null else 0)


# Schreibt den Hinweis in das offene Sheet; liest die Quelle nur bei neuer Snapshot-ID.
func _ohne_nachweis_zeigen() -> void:
	if _inhalt_knoten == null or not _inhalt_knoten.has_method(&"nachweis_hinweis"):
		return
	var zeile: EoHinweisZeile = _inhalt_knoten.call(&"nachweis_hinweis")
	if zeile == null:
		return
	var id: int = _aktuelle_snapshot_id()
	if id != _ohne_nachweis_id or id < 0:
		_ohne_nachweis_id = id
		_ohne_nachweis_n = int(_ohne_nachweis_quelle.call()) if _ohne_nachweis_quelle.is_valid() else 0
	zeile.text_setzen(String(_texte.call(S_OHNE_NACHWEIS)).format({"n": _ohne_nachweis_n}) if _ohne_nachweis_n > 0 else "")


## Die Logik des offenen Brennpunkt-Sheets; `null`, wenn es nicht oben liegt.
func brennpunkt_sheet() -> BrennpunktSheet:
	return _bp_sheet


# Hülle des Brennpunkt-Sheets für genau [param bp]; die Kennungen haben die Form eines Kartentreffers ([kennung, ort]).
func _bp_huelle(bp: Brennpunkt) -> Sheet:
	var am_hafen: bool = bp.hafen != 0
	var sheet := Sheet.new(BRENNPUNKT, PackedInt64Array([bp.hafen if am_hafen else bp.linie,
			BRENNPUNKT_ORT_HAFEN if am_hafen else BRENNPUNKT_ORT_LINIE]))
	sheet.brennpunkt = bp
	return sheet


# Baut Logik und Zeichenknoten des Brennpunkt-Sheets für [param oben] mit der Treffer-Kennung [param kennung].
func _bp_sheet_bauen(oben: Sheet, kennung: int) -> void:
	if not _liste_quelle.is_valid() or not _kandidaten_quelle.is_valid() or _zeile_werte == null:
		return
	var s: Snapshot = _snapshot if _snapshot != null else (_lesesicht.snapshot() if _lesesicht != null else null)
	if s == null:
		return
	var ort: int = int(oben.kennungen[1]) if oben.kennungen.size() > 1 else BRENNPUNKT_ORT_OFFEN
	var bp: Brennpunkt = oben.brennpunkt if oben.brennpunkt != null else _brennpunkt_zu(kennung, s, ort)
	if bp == null:
		return
	var kandidaten: Array[Kommando] = []
	kandidaten.assign(_kandidaten_quelle.call(bp))
	var n: int = _massnahmen_je_bp if _massnahmen_je_bp > 0 else kandidaten.size()
	# Maße des Sheets (GDD Formeln `bedien_h`, `daumen_oben`): N Felder in `zeile_h`, Knopfzeile, und bei einem Hafen
	# „Hafen ansehen“ als Listeneintrag; `liste_min` ist 60 dp, auch bei `zeile_h` 80 (UX `brennpunkt.md`, UR17), also
	# der Grundwert `zeile_h` der Prognose-Zeile.
	oben.n_felder = kandidaten.size()
	var zeile_h: float = _bp_zeile_h(kandidaten, s)
	oben.zeile_h = zeile_h
	oben.kopf_lesezeilen = PackedFloat64Array([EoFeldWerte.laden().lesezeile_h])
	oben.mit_knopfzeile = true
	oben.liste_eintraege = PackedFloat64Array([_zeile_werte.zeile_h]) if bp.hafen != 0 else PackedFloat64Array()
	if _schrift_pm != EoSchrift.NORMAL_PM:
		# Die Felder scrollen: Das Sheet rechnet nur mit der Höhe, die über ihm `karte_rest` von der Karte frei lässt.
		oben.zeile_h = _stapel.feld_h_im_bild()
	if _karte != null and _stapel != null:
		_oberkante_melden(_stapel.oberkante())
	_bp_sheet = BrennpunktSheet.new(kommando_weg(oben), PrognoseSteuerung.new(_prognose, n),
			PrognoseZeile.new(_zeile_werte), _liste_quelle, _texte)
	_bp_sheet.namen_setzen(_bp_feld_name.bind(s))
	_bp_sheet.massnahme_angenommen.connect(func(_k: Kommando) -> void:
		if _bp_liste != null:
			_bp_liste.massnahme_angenommen(_snapshot if _snapshot != null else _lesesicht.snapshot()))
	_bp_sheet.oeffnen(s, bp, kandidaten, _zeit_ms.call())
	var ls: LesesichtPort = _lesesicht
	var prognose: Callable = func(snap: Snapshot) -> PrognoseLesesicht:
		return ls.prognose_lesen(snap) as PrognoseLesesicht if ls != null else null
	var k := EoBrennpunktSheetKnoten.new(_bp_sheet, prognose, _zeit_ms, _texte, _ek_werte)
	k.kopf_setzen(func(snap: Snapshot) -> EoBrennpunktText: return _bp_text(bp, snap), _bp_warnung_quelle, _bp_folge,
			_verweis_marke)
	if _masse != null:
		k.masse_setzen(_masse.knopf_h, zeile_h, _zeile_werte.zeile_h, _masse.titel_h)
	if _investieren != null and _verweise_quelle.is_valid():
		var arten: Array[StringName] = []
		arten.assign(_verweise_quelle.call(bp))
		k.verweise_setzen(arten, _masse.luecke if _masse != null else 0.0)
		k.verweise_getippt.connect(_investieren.verweise_oeffnen)
	k.hafen_ansehen.connect(func(hafen: int) -> void: ebene_aufsetzen(Sheet.new(HAFEN, PackedInt64Array([hafen]))))
	k.heimathafen_quelle_setzen(_heimathafen_aus)
	if _karte != null:
		k.prognose_wahl_geaendert.connect(_karte.prognose_wahl)
	k.nachweis_hinweis_setzen(_neue_nachweis_zeile())
	if _schrift_pm != EoSchrift.NORMAL_PM:
		k.felder_rollen()
	_sheet.add_child(k)
	_inhalt_knoten = k
	k.aktualisieren(s)
	_ohne_nachweis_zeigen()


# Name einer Maßnahme (Zeile 1 des Felds; GDD Brennpunkte und Maßnahmen, UI-Texte). Den Liniennamen und die Zahlen liest
# der Linien-Leser des Panels aus [param s]; ohne ihn steht vorläufig „Linie {kennung}“ (`bm_linie_vorlaeufig`).
func _bp_feld_name(k: Kommando, s: Snapshot) -> String:
	var art: StringName = k.art
	if art == EngpassApi.ART_GRUNDSATZ_SETZEN:
		var wahl: String = String(k.nutzdaten.get(EngpassApi.NUTZ_WAHL, ""))
		if _grundsaetze_werte != null and _grundsaetze_werte.namen.has(wahl):
			return _grundsaetze_werte.namen[wahl]
		return String(_texte.call(StringName(wahl)))
	var kennung: int = int(k.nutzdaten.get(SchiffeApi.NUTZ_LINIE if art == SchiffeApi.ART_SCHIFFSZAHL_SETZEN
			else LiniennetzApi.NUTZ_LINIE, 0))
	var d: LinienPanel.Daten = _linie_leser.call(s, kennung) as LinienPanel.Daten if _linie_leser.is_valid() else null
	var linie: String = d.linie if d != null and not d.linie.is_empty() else \
			String(_texte.call(&"bm_linie_vorlaeufig")).format({"kennung": kennung})
	if art == SchiffeApi.ART_SCHIFFSZAHL_SETZEN:
		var soll: int = int(k.nutzdaten.get(SchiffeApi.NUTZ_SOLL, 0))
		if d == null:
			return String(_texte.call(&"bm_feld_schiffszahl")).format({"linie": linie, "n": soll})
		var schluessel: StringName = &"bm_feld_schiff_mehr" if soll > d.aktuell else &"bm_feld_schiff_weniger"
		return String(_texte.call(schluessel)).format({"linie": linie})
	if art == LiniennetzApi.ART_TAKT_SETZEN:
		var stufe: int = int(k.nutzdaten.get(LiniennetzApi.NUTZ_STUFE, -1))
		if d == null or stufe < 0 or stufe >= d.takt_stufen.size():
			return String(_texte.call(&"bm_feld_takt_ohne")).format({"linie": linie})
		return String(_texte.call(&"bm_feld_takt")).format({"linie": linie, "neu": int(d.takt_stufen[stufe]["h"]),
				"alt": d.takt_soll_h})
	return String(art)


# Abbildung Treffer-Kennung → [Brennpunkt]. Die Karte meldet bei `brennpunkt` `kennungen` = [kennung, ort] mit `ort`
# [constant BRENNPUNKT_ORT_HAFEN] oder [constant BRENNPUNKT_ORT_LINIE]; ältere Meldungen tragen nur die Kennung
# ([param ort] = [constant BRENNPUNKT_ORT_OFFEN]). Die Liste trägt je Ort mehrere Arten; ist der Eintrag bekannt, steht
# er in [member Sheet.brennpunkt], und diese Abbildung entfällt. Sonst gilt der erste
# Eintrag der Liste (höchster Rang, Brennpunkte Regel 7) mit diesem Hafen, danach der erste ohne Hafen mit dieser
# Linie; mit bekanntem Ort nur die passende der beiden Suchen. `null`, wenn keiner passt.
func _brennpunkt_zu(kennung: int, s: Snapshot, ort: int = BRENNPUNKT_ORT_OFFEN) -> Brennpunkt:
	var hafen_ok: bool = ort != BRENNPUNKT_ORT_LINIE
	var linie_ok: bool = ort != BRENNPUNKT_ORT_HAFEN
	var liste: BrennpunktListe = _liste_quelle.call(s)
	if liste == null:
		return null
	if hafen_ok:
		for bp: Brennpunkt in liste.eintraege:
			if bp.hafen != 0 and bp.hafen == kennung:
				return bp
	if linie_ok:
		for bp: Brennpunkt in liste.eintraege:
			if bp.hafen == 0 and bp.linie == kennung:
				return bp
	return null


## Versatz des Sheets nach unten in dp, solange der Spieler am Griff zieht oder es zurückfährt; sonst 0.
func sheet_versatz() -> float:
	return _zug.versatz()


# Nimmt der Griff gerade einen Zug an? Nicht unter einer Sperre und nicht, solange ein Kommando wartet (Regel 11).
func _zug_frei() -> bool:
	return _stapel != null and not _stapel.leer() and not _sperre.alles_gesperrt() and eingabe_frei()
