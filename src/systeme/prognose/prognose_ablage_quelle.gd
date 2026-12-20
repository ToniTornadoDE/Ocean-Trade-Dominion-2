## Quelle der Prognose-Ablage für den Spielstand (GDD prognose.md Regel 13 und 15, AC-38; ADR-0006 §2; ADR-0002 §15).
## Die Ablage liegt in den Verwaltungsdaten unter dem Schlüssel `prognose` mit eigener Version, außerhalb der Prüfsumme des
## Simulationszustands. Der Wert (Inhalt des Eintrags) ist `{"eintraege": [...]}` mit den Dictionaries aus
## [method PrognoseAblage.Eintrag.zu_dictionary], die Wahrheitswerte als 0 und 1 (der Wertbaum des Spielstands kennt kein `bool`). Forks und Abschlüsse werden nie gespeichert: [method laden] ersetzt nur die
## Ablage; ein Eintrag, der beim Sichern noch lief, bleibt mit `vollstaendig == false` stehen und ist damit „unvollständig“
## vermerkt. Die Quelle gehört NICHT zu den drei Eigenabschnitten des Spielstands (kein [method Spielstand.eigenabschnitt_anmelden]),
## sondern geht nur in die Quellen der [LadePipeline]; der Wert kommt aus `verwaltung` ([method inhalt_aus_verwaltung]).
## Kein Fließkomma in den Feldern: Die JSON-Fassung liefert ganze Zahlen als Fließkomma, [method laden] prüft sie auf Ganzzahligkeit.
class_name PrognoseAblageQuelle
extends EigenabschnittQuelle

## Schlüssel in den Verwaltungsdaten ([constant AbschnittMigration.SCHLUESSEL_PROGNOSE]).
const SCHLUESSEL: StringName = &"prognose"
## Aktuelle Version des Eintrags im Build.
const VERSION: int = 1
## Schlüssel der Eintragsliste im Wert.
const FELD_EINTRAEGE: String = "eintraege"
## Name des Abschnitts der Verwaltungsdaten.
const VERWALTUNG: String = "verwaltung"

const _GANZZAHL_FELDER: Array[String] = ["eingriffs_id", "art", "stufe_idx", "lohnt_ab_idx"]
const _WAHRHEITS_FELDER: Array[String] = ["eigener_nachweis", "vollstaendig", "ungueltig"]

var _ablage_max: int = 0
var _ablage: PrognoseAblage = null
var _ersetzer: Callable = Callable()
var _lieferant: Callable = Callable()


## Neue Quelle mit leerer Ablage; [param ablage_max] ist die Stellschraube `ablage_max`. [param ersetzer]
## (`func(neu: PrognoseAblage) -> void`) wird nach jedem [method laden] mit der neuen Ablage gerufen; der Host bindet
## damit die Ablage der [Prognose] an (sie hält ihre Ablage selbst). Ohne Ersetzer hält nur die Quelle die Ablage.
## [param lieferant] (`func() -> PrognoseAblage`) nennt die lebende Ablage der Prognose (zum Sichern); ohne ihn (oder bei
## `null`) gilt die eigene.
func _init(ablage_max: int, ersetzer: Callable = Callable(), lieferant: Callable = Callable()) -> void:
	_ablage_max = ablage_max
	_ersetzer = ersetzer
	_lieferant = lieferant
	_ablage = PrognoseAblage.new(ablage_max)


## Die gehaltene Ablage. Nach [method laden] ist es eine neue Instanz; wer sie hält, fragt sie hier neu ab.
func ablage() -> PrognoseAblage:
	if _lieferant.is_valid():
		var lebend: PrognoseAblage = _lieferant.call() as PrognoseAblage
		if lebend != null:
			return lebend
	return _ablage


## Der Eintrag für die Verwaltungsdaten: `{"version": VERSION, "inhalt": wert_lesen()}`.
func verwaltungs_eintrag() -> Dictionary:
	return {"version": version(), "inhalt": wert_lesen()}


## Liest den Wert aus dem migrierten Abschnitt `verwaltung` (Tabelle mit dem Eintrag `prognose` ohne Hülle, siehe
## [AbschnittMigration]). `null`, wenn die Tabelle oder der Eintrag fehlt.
static func inhalt_aus_verwaltung(verwaltung: Variant) -> Variant:
	if verwaltung is Dictionary and (verwaltung as Dictionary).has("prognose"):
		return (verwaltung as Dictionary)["prognose"]
	return null


## `&"prognose"`.
func schluessel() -> StringName:
	return SCHLUESSEL


## Version des Eintrags im Build.
func version() -> int:
	return VERSION


## `{"eintraege": [...]}`, ältester Eintrag zuerst; tiefe Kopie, ändert die Ablage nicht.
func wert_lesen() -> Variant:
	var liste: Array = []
	for d: Dictionary in ablage().zu_liste():
		for k: String in _WAHRHEITS_FELDER:
			d[k] = 1 if d[k] else 0
		liste.append(d)
	return {FELD_EINTRAEGE: liste}


## Version 1 ist die erste; es gibt keinen Schritt. Die Werte gehen unverändert durch.
func migrieren(_von_version: int, wert: Variant) -> Variant:
	return wert


## Fehlt der Eintrag in den Verwaltungsdaten, ist die Ablage leer (ADR-0002 §8).
func leer() -> Variant:
	return {FELD_EINTRAEGE: []}


## Der erste Platz einer neuen Welt hat eine leere Ablage. Ändert keinen Zustand der Quelle.
func neue_welt_wert() -> Variant:
	return leer()


## Ersetzt die Ablage durch den geprüften Wert. Ein Wert ohne Liste ergibt eine leere Ablage; ein Eintrag mit falschem
## Typ, nicht ganzzahligem Wert, falscher Länge oder Wert außerhalb des Bereichs fällt weg (die übrigen bleiben), ebenso eine
## doppelte Eingriffs-ID. Die Reihenfolge bleibt erhalten, bei mehr Einträgen als `ablage_max` gilt die Regel des Überlaufs.
func laden(wert: Variant) -> void:
	var neu: PrognoseAblage = PrognoseAblage.new(_ablage_max)
	if wert is Dictionary and (wert as Dictionary).get(FELD_EINTRAEGE) is Array:
		for roh: Variant in (wert as Dictionary)[FELD_EINTRAEGE] as Array:
			var e: PrognoseAblage.Eintrag = eintrag_pruefen(roh)
			if e != null:
				_eintragen(neu, e)
	_ablage = neu
	if _ersetzer.is_valid():
		_ersetzer.call(neu)


## Prüft eine Eintrags-Fassung aus fremdem JSON (Typen vor [method PrognoseAblage.eintrag_aus_dictionary]): alle Felder da,
## Zahlen ganzzahlig (Ganzzahl oder ganzzahliger Fließkommawert), Flags als 0 oder 1, Listen mit Zahlen. `null` bei
## jedem Verstoß, sonst der Eintrag.
static func eintrag_pruefen(roh: Variant) -> PrognoseAblage.Eintrag:
	if not roh is Dictionary:
		return null
	var d: Dictionary = roh
	var sauber: Dictionary = {}
	for k: String in _GANZZAHL_FELDER:
		if not d.has(k) or not _ist_ganzzahl(d[k]):
			return null
		sauber[k] = int(d[k])
	for k: String in _WAHRHEITS_FELDER:
		if not d.has(k) or not _ist_ganzzahl(d[k]) or (int(d[k]) != 0 and int(d[k]) != 1):
			return null
		sauber[k] = int(d[k]) == 1
	for k: String in ["delta", "erl_basis"]:
		if not d.has(k) or not d[k] is Array:
			return null
		var liste: Array[int] = []
		for v: Variant in d[k] as Array:
			if not _ist_ganzzahl(v):
				return null
			liste.append(int(v))
		sauber[k] = liste
	return PrognoseAblage.eintrag_aus_dictionary(sauber)


# Nur Typprüfung auf Ganzzahligkeit, keine Rechnung: Ganzzahl, oder Fließkommawert (so liefert Godot-JSON Ganzzahlen) ohne
# Nachkommastelle, endlich und betragsmäßig unter 2^53. `is_finite`, `abs` und der Vergleich mit `int(v)` dienen nur diesem Test
# (ohne `floor`, damit der Architektur-Scan des Kerns gilt); Bool, Text und NaN/Inf fallen durch.
static func _ist_ganzzahl(v: Variant) -> bool:
	var t: int = typeof(v)
	if t == TYPE_INT:
		return true
	return t == TYPE_FLOAT and is_finite(v) and abs(v) < PrognoseAblage.JSON_GRENZE and int(v) == v


# Legt den Eintrag mit allen Feldern in [param ziel] an. Schlägt ein Schritt fehl (bei geprüftem Eintrag nur durch den
# Widerspruch der Ablage-Regeln), wird der angelegte Eintrag wieder entfernt: nie ein halber Eintrag.
static func _eintragen(ziel: PrognoseAblage, e: PrognoseAblage.Eintrag) -> void:
	if not ziel.anlegen(e.eingriffs_id, e.art, e.eigener_nachweis):
		return
	var delta: Array[int] = e.delta
	var erl: Array[int] = e.erl_basis
	var ok: bool = true
	for i: int in delta.size():
		var letzter: bool = i == delta.size() - 1
		var stufe: int = e.stufe_idx if letzter else 0
		var lohnt: int = e.lohnt_ab_idx if letzter else -1
		ok = ok and ziel.messpunkt_anfuegen(e.eingriffs_id, delta[i], erl[i], stufe, lohnt)
	ok = ok and ziel.vollstaendig_setzen(e.eingriffs_id, e.vollstaendig) and ziel.ungueltig_setzen(e.eingriffs_id, e.ungueltig)
	if not ok:
		ziel.entfernen(e.eingriffs_id)
