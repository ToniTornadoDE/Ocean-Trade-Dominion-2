## Verbindet Menü und Sheets des Spielstands mit [HostSpielstandAblauf], Einstieg und Gründungsblatt (GDD Spielstand
## Regeln 1, 15 bis 17; Reederei-Identität Regel 7, AC-13; EO Regel 7). Hier fällt keine Entscheidung: Tipps gehen an den
## Ablauf, seine Antworten an die Oberfläche.
##
## Der Streifen „Neue Welt“ steht in der Oberfläche unter dem Gründungsblatt; solange er offen ist, blendet der Anschluss
## Blatt und Abdeckung aus. „Abbrechen“ zeigt beide wieder, mit den Eingaben.
##
## Noch ohne Wirkung: Datei sichern, Datei wählen und Text kopieren brauchen Wege im [PlattformPort] (ADR-0009, Nachtrag
## offen); bis dahin meldet der Export „gescheitert“. „Einstieg wiederholen“ hat kein Ziel, solange Teil 1 fehlt.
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


## Verbindet [param oberflaeche] und [param einstieg] mit [param ablauf]. [param gruenden] ist
## `func(name: String, hausfarbe: StringName, heimathafen: int) -> bool` ([method Host.gruendung_bestaetigen]).
func _init(ablauf: HostSpielstandAblauf, oberflaeche: Oberflaeche, einstieg: Einstieg, gruenden: Callable) -> void:
	_ablauf = ablauf
	_oberflaeche = oberflaeche
	_einstieg = einstieg
	_ablauf.neue_welt_binden(_einstieg.neue_welt_bei_bestehender_welt, _einstieg.neue_welt_streifen_bestaetigt, gruenden)
	_ablauf.export_zeigen.connect(_oberflaeche.spielstand_export_zeigen)
	_ablauf.import_zeigen.connect(_oberflaeche.spielstand_import_zeigen)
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


## Das Gründungsblatt steht über einer bestehenden Welt oder nach „Laden gescheitert“: „Reederei gründen“ zeigt den
## Streifen, statt zu gründen. Den Tipp selbst verbindet der Host mit [method gruenden_getippt].
func blatt_setzen(blatt: Gruendungsblatt, abdeckung: CanvasItem, zustand: GruendungsblattZustand) -> void:
	_blatt = blatt
	_abdeckung = abdeckung
	_zustand = zustand


## „Reederei gründen“ im gesetzten Blatt.
func gruenden_getippt(p: GruendungsblattZustand.Parameter) -> void:
	_ablauf.gruenden_gewuenscht(p.name, p.hausfarbe, p.heimathafen)


func _auf_streifen(name: String, _hausfarbe: StringName, _heimathafen: int) -> void:
	_blatt_sichtbar(false)
	_oberflaeche.spielstand_neue_welt_streifen_zeigen(name, _zustand.hausfarbe_name(), _zustand.heimathafen_text())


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
