## Verbindet Menü und Sheets des Spielstands mit [HostSpielstandAblauf], Einstieg und Gründungsblatt (GDD Spielstand
## Regeln 1, 15 bis 17; Reederei-Identität Regel 7, AC-13; EO Regel 7). Hier fällt keine Entscheidung: Tipps gehen an den
## Ablauf, seine Antworten an die Oberfläche.
##
## Der Streifen „Neue Welt“ steht in der Oberfläche unter dem Gründungsblatt; solange er offen ist, blendet der Anschluss
## Blatt und Abdeckung aus. „Abbrechen“ zeigt beide wieder, mit den Eingaben.
##
## Datei sichern, Text kopieren und Datei wählen laufen über die Tippflächen des [PlattformPort] (ADR-0009 §13): Die
## Oberfläche legt sie mit den Kennungen `TIPPFLAECHE_*` und dem Inhalt aus [member Oberflaeche.spielstand_inhalt], der
## Port meldet das Ergebnis hierher. Kommt der Tipp doch am Knopf in Godot an, fehlt die Fläche: „nicht geklappt“.
## „Einstieg wiederholen“ hat kein Ziel, solange Teil 1 fehlt.
class_name HostSpielstandAnschluss
extends RefCounted

## Ergebnis eines Exports, den das System nicht ausführt ([method Oberflaeche.spielstand_export_melden]).
const EXPORT_GESCHEITERT: StringName = &"gescheitert"

var _ablauf: HostSpielstandAblauf
var _oberflaeche: Oberflaeche
var _einstieg: Einstieg
var _blatt: Gruendungsblatt = null
var _abdeckung: CanvasItem = null
var _zustand: GruendungsblattZustand = null
# Wahr, solange das Import-Sheet über den Link des Gründungsblatts offen ist.
var _import_vom_blatt: bool = false
# Teile des Zeitraffers, die die Sperre verdeckt, mit ihrer Sichtbarkeit davor.
var _verdeckt: Dictionary[CanvasItem, bool] = {}


## Verbindet [param oberflaeche] und [param einstieg] mit [param ablauf]. [param gruenden] ist
## `func(name: String, hausfarbe: StringName, heimathafen: int) -> bool` ([method Host.gruendung_bestaetigen]);
## [param plattform] meldet die Ergebnisse der Tippflächen.
func _init(ablauf: HostSpielstandAblauf, oberflaeche: Oberflaeche, einstieg: Einstieg, gruenden: Callable,
		plattform: PlattformPort) -> void:
	_ablauf = ablauf
	_oberflaeche = oberflaeche
	_einstieg = einstieg
	_ablauf.neue_welt_binden(_einstieg.neue_welt_bei_bestehender_welt, _einstieg.neue_welt_streifen_bestaetigt, gruenden)
	_ablauf.export_zeigen.connect(_oberflaeche.spielstand_export_zeigen)
	_ablauf.messung_zeigen.connect(_oberflaeche.spielstand_messung_zeigen)
	_ablauf.import_zeigen.connect(_oberflaeche.spielstand_import_zeigen)
	_ablauf.import_schreibt.connect(_oberflaeche.spielstand_import_warten)
	_ablauf.vergleich_zeigen.connect(_oberflaeche.spielstand_vergleich_zeigen)
	_ablauf.streifen_zeigen.connect(_auf_streifen)
	_ablauf.blatt_zurueck.connect(_auf_blatt_zurueck)
	_ablauf.schliessen.connect(_oberflaeche.spielstand_sheet_schliessen)
	_oberflaeche.spielstand_eintrag_gewaehlt.connect(_ablauf.eintrag_gewaehlt)
	_oberflaeche.spielstand_bestaetigung_gewuenscht.connect(_ablauf.bestaetigung_gewuenscht)
	_oberflaeche.spielstand_import_text_geprueft.connect(_ablauf.text_pruefen)
	_oberflaeche.spielstand_ersetzen_bestaetigt.connect(_ablauf.ersetzen_bestaetigen)
	_oberflaeche.spielstand_ersetzen_abgebrochen.connect(_ablauf.ersetzen_abbrechen)
	_oberflaeche.spielstand_neue_welt_bestaetigt.connect(_ablauf.neue_welt_bestaetigen)
	_oberflaeche.spielstand_neue_welt_abgebrochen.connect(_ablauf.neue_welt_abbrechen)
	_oberflaeche.spielstand_zuerst_exportieren_getippt.connect(_ablauf.export_anbieten)
	_oberflaeche.spielstand_export_datei_getippt.connect(_export_nicht_moeglich)
	_oberflaeche.spielstand_export_text_getippt.connect(_export_nicht_moeglich)
	_oberflaeche.spielstand_import_datei_getippt.connect(_oberflaeche.spielstand_import_gescheitert)
	_oberflaeche.spielstand_inhalt = tippflaeche_inhalt
	plattform.tippflaeche_ergebnis.connect(_auf_tippflaeche)
	_oberflaeche.oberflaeche_gewechselt.connect(_auf_oberflaeche_gewechselt)
	_einstieg.bildschirm_gewechselt.connect(_auf_bildschirm)


## Verbindet die Sperre über der Karte (GDD Spielstand AC-40): „Neu laden“ ruft [param neu_laden]; solange die Sperre steht,
## ruht [param zeitraffer]. Er liegt im Baum über der Oberfläche, und sein Lauf endet nicht mehr, weil der Kern pausiert:
## Pille („Netz holt auf …“), Halbblatt und Logbuch blieben sonst auf der Sperre stehen.
func sperre_verbinden(neu_laden: Callable, zeitraffer: HostZeitraffer) -> void:
	if neu_laden.is_valid():
		_oberflaeche.spielstand_neu_laden_getippt.connect(neu_laden)
	if zeitraffer != null:
		_oberflaeche.spielstand_sperre_gewechselt.connect(_zeitraffer_verdecken.bind(zeitraffer))


func _zeitraffer_verdecken(steht: bool, z: HostZeitraffer) -> void:
	for knoten: Node in [z.takt, z.eingabe]:
		knoten.process_mode = Node.PROCESS_MODE_DISABLED if steht else Node.PROCESS_MODE_INHERIT
	if steht:
		for teil: CanvasItem in [z.streifen, z.halbblatt, z.logbuch]:
			_verdeckt[teil] = teil.visible
			teil.visible = false
	else:
		for teil: CanvasItem in _verdeckt:
			teil.visible = _verdeckt[teil]
		_verdeckt.clear()


## Inhalt der Tippfläche [param kennung] zum zuletzt gezeigten Export oder „Messung teilen“; leer für „Datei wählen“.
func tippflaeche_inhalt(kennung: int) -> PackedByteArray:
	return _ablauf.tippflaeche_inhalt(kennung)


## Das Gründungsblatt steht über einer bestehenden Welt oder nach „Laden gescheitert“: „Reederei gründen“ zeigt den
## Streifen, statt zu gründen. Den Tipp selbst verbindet der Host mit [method gruenden_getippt].
func blatt_setzen(blatt: Gruendungsblatt, abdeckung: CanvasItem, zustand: GruendungsblattZustand) -> void:
	_blatt = blatt
	_abdeckung = abdeckung
	_zustand = zustand


## Das Gründungsblatt bei leerem Speicher: Sein Link „Spielstand importieren“ öffnet das Import-Sheet, das unter dem Blatt
## liegt; das Blatt weicht so lange. Schließt der Spieler die Sheets, steht es wieder da (GDD Einstieg, Edge Case Umzug).
func import_link_verbinden(blatt: Gruendungsblatt, abdeckung: CanvasItem) -> void:
	_blatt = blatt
	_abdeckung = abdeckung
	blatt.import_getippt.connect(_auf_import_link)


func _auf_import_link() -> void:
	_ablauf.eintrag_gewaehlt(SpielstandLesesicht.EINTRAG_IMPORT_LINK)
	# Öffnet die Oberfläche nichts (etwa im Querformat), bleibt das Blatt stehen.
	_import_vom_blatt = _oberflaeche.offene_oberflaeche() == EoSpielstandSheets.IMPORT
	_blatt_sichtbar(not _import_vom_blatt)


func _auf_oberflaeche_gewechselt(art: StringName, _kennung: int) -> void:
	if _import_vom_blatt and art == Oberflaeche.KEINE:
		_import_vom_blatt = false
		_blatt_sichtbar(true)


## „Reederei gründen“ im gesetzten Blatt.
func gruenden_getippt(p: GruendungsblattZustand.Parameter) -> void:
	_ablauf.gruenden_gewuenscht(p.name, p.hausfarbe, p.heimathafen)


func _auf_streifen(name: String, _hausfarbe: StringName, _heimathafen: int) -> void:
	_blatt_sichtbar(false)
	_oberflaeche.spielstand_neue_welt_streifen_zeigen(name, _zustand.hausfarbe_name(), _zustand.heimathafen_text())


# Die neue Welt steht (Karte) oder ihr Anlegen ist gescheitert (Sheet „Speichern nicht möglich“): Der wartende Streifen geht.
func _auf_bildschirm(bildschirm: Verteilung.Bildschirm) -> void:
	if bildschirm != Verteilung.Bildschirm.GRUENDUNGSBLATT \
			and _oberflaeche.offene_oberflaeche() == EoSpielstandSheets.NEUE_WELT:
		_oberflaeche.spielstand_sheet_schliessen()


func _auf_blatt_zurueck() -> void:
	if _blatt != null and is_instance_valid(_blatt):
		_blatt.gruenden_zuruecknehmen()
	_blatt_sichtbar(true)


func _blatt_sichtbar(sichtbar: bool) -> void:
	for teil: Variant in [_blatt, _abdeckung]:
		if is_instance_valid(teil):
			(teil as CanvasItem).visible = sichtbar


func _export_nicht_moeglich() -> void:
	_oberflaeche.spielstand_export_melden(EXPORT_GESCHEITERT)


# „Abgebrochen“ ist kein Fehler: Das Sheet bleibt, wie es ist.
func _auf_tippflaeche(kennung: int, ergebnis: StringName, daten: PackedByteArray) -> void:
	if ergebnis == PlattformPort.TIPP_ABGEBROCHEN:
		return
	var ok: bool = ergebnis == PlattformPort.TIPP_OK
	match kennung:
		PlattformPort.TIPPFLAECHE_EXPORT_DATEI:
			_oberflaeche.spielstand_export_melden(EoSpielstandSheets.ERGEBNIS_DATEI if ok else EXPORT_GESCHEITERT)
		PlattformPort.TIPPFLAECHE_EXPORT_TEXT:
			_oberflaeche.spielstand_export_melden(EoSpielstandSheets.ERGEBNIS_TEXT if ok else EXPORT_GESCHEITERT)
		PlattformPort.TIPPFLAECHE_MESSUNG_TEXT:
			_oberflaeche.spielstand_messung_melden(EoSpielstandSheets.ERGEBNIS_TEXT if ok else EXPORT_GESCHEITERT)
		PlattformPort.TIPPFLAECHE_MESSUNG_DATEI:
			_oberflaeche.spielstand_messung_melden(EoSpielstandSheets.ERGEBNIS_DATEI if ok else EXPORT_GESCHEITERT)
		PlattformPort.TIPPFLAECHE_IMPORT_DATEI:
			# Eine Auswahl, die nach dem Schließen des Sheets endet, öffnet nichts mehr. Eine zu große oder unlesbare Datei
			# zählt als beschädigt, wie ein Text, der kein Export ist.
			if _oberflaeche.offene_oberflaeche() == EoSpielstandSheets.IMPORT:
				_ablauf.block_pruefen(daten if ok else PackedByteArray())
