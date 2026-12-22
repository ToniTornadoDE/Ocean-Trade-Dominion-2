## Kredit- und Tilgen-Sheet (EO Story 012; GDD Entscheidungs-Oberfläche Regel 13, AC-18, Edge Case KZ1; Wirtschaft UI
## Requirements, AC-49, AC-50; ADR-0009 §9; ADR-0007 §2; TR-oberflaeche-009).
##
## Das Kredit-Sheet zeigt den freien Rahmen, Zins je Abrechnung, Deckel und Tilgungsregel; das Tilgen-Sheet die offene
## Schuld. Den Betrag wählt der Spieler nur über vier [StufenChips], es gibt kein Textfeld und damit keine Tastatur. Jede
## Stufe ist ein Kandidat des [KommandoWeg] (Prüfen, Wählen, Senden, Warten, Story 005); ein Tipp auf den einen
## Primärknopf („Kredit aufnehmen“ beziehungsweise „Tilgen“, ohne „Bestätigen“ und „Abbrechen“, KO4) sendet die gewählte
## Stufe. Kein Bestätigungsstreifen. Nach der Annahme meldet [signal beendet] die Folge [constant
## Bestaetigungsstreifen.Folge.ZUR_HERKUNFT] (KZ1). Wortlaute und Maße aus `assets/data/darstellung/kredit_sheet.json`.
class_name KreditSheet
extends VBoxContainer

## Welches der beiden Sheets.
enum Modus { KREDIT, TILGEN }

## Das gesendete Kommando ist angenommen; [param folge] aus [method Bestaetigungsstreifen.folge_zu] (KZ1).
signal beendet(folge: Bestaetigungsstreifen.Folge)


## Wortlaute und Maße. [method aus_text] liefert `null`, wenn ein Feld fehlt oder ungültig ist (kein stiller Ersatz).
##
## Schema: `stufen_prozent` (genau vier ganze Prozent 1 bis 100, aufsteigend), `geld_skala` (> 0), in dp größer 0:
## `feld_h`, `feldname_h`, `chip_h` (≥ 44, Guardrail), `lesezeile_h`; `chip_luecke` (≥ 0); `tausender_trenner`;
## `texte` mit [constant TEXTE].
class Werte:
	extends RefCounted

	## Pfad der Werte-Datei.
	const DATEI: String = "res://assets/data/darstellung/kredit_sheet.json"
	## Pflichtschlüssel unter `texte`.
	const TEXTE: Array[String] = ["titel_kredit", "titel_tilgen", "rahmen", "schuld", "zins", "deckel", "tilgung",
			"betrag", "knopf_kredit", "knopf_tilgen"]
	## Anzahl der Stufen (Regel 13: genau vier Chips).
	const STUFEN_ANZAHL: int = 4
	## Kleinste Chiphöhe in dp (Control Manifest Guardrail, 44 × 44 dp).
	const CHIP_MIN: float = 44.0
	const _MASSE: Array[String] = ["feld_h", "feldname_h", "chip_h", "lesezeile_h", "knopf_h"]
	const _PROZENT_MAX: int = 100

	## Stufen in Prozent der Basis (Wirtschaft UI Requirements: 25, 50, 75, 100).
	var stufen_prozent: Array[int] = []
	## Teiler von Rohzahl zu ganzem Geld (Wirtschaft `skala`).
	var geld_skala: int = 0
	## Höhe des Chip-Felds in dp.
	var feld_h: float = 0.0
	## Höhe des Feldnamens über den Chips in dp.
	var feldname_h: float = 0.0
	## Höhe eines Chips in dp.
	var chip_h: float = 0.0
	## Abstand der Chips in dp.
	var chip_luecke: float = 0.0
	## Höhe einer Lesezeile im Kopf in dp.
	var lesezeile_h: float = 0.0
	## Höhe des Primärknopfs in dp.
	var knopf_h: float = 0.0
	## Trenner je drei Stellen in Beträgen.
	var tausender_trenner: String = ""
	## Wortlaute nach Schlüssel.
	var texte: Dictionary[String, String] = {}

	## Liest [param roh]; `null` bei ungültigem Inhalt.
	static func aus_text(roh: String) -> Werte:
		var daten: Variant = JSON.parse_string(roh)
		if not (daten is Dictionary):
			return null
		var d: Dictionary = daten
		var w := Werte.new()
		if not (d.get("stufen_prozent") is Array) or (d["stufen_prozent"] as Array).size() != STUFEN_ANZAHL:
			return null
		var vorher: int = 0
		for p: Variant in d["stufen_prozent"]:
			if not _ganz(p) or int(p) <= vorher or int(p) > _PROZENT_MAX:
				return null
			vorher = int(p)
			w.stufen_prozent.append(int(p))
		if not _ganz(d.get("geld_skala")) or int(d["geld_skala"]) <= 0:
			return null
		w.geld_skala = int(d["geld_skala"])
		for feld: String in _MASSE:
			if not _zahl(d.get(feld)) or float(d[feld]) <= 0.0:
				return null
		if not _zahl(d.get("chip_luecke")) or float(d["chip_luecke"]) < 0.0 or float(d["chip_h"]) < CHIP_MIN:
			return null
		w.feld_h = float(d["feld_h"])
		w.feldname_h = float(d["feldname_h"])
		w.chip_h = float(d["chip_h"])
		w.lesezeile_h = float(d["lesezeile_h"])
		w.knopf_h = float(d["knopf_h"])
		w.chip_luecke = float(d["chip_luecke"])
		if not (d.get("tausender_trenner") is String) or not (d.get("texte") is Dictionary):
			return null
		w.tausender_trenner = d["tausender_trenner"]
		var t: Dictionary = d["texte"]
		for s: String in TEXTE:
			if not (t.get(s) is String):
				return null
			w.texte[s] = t[s]
		return w

	static func _zahl(v: Variant) -> bool:
		return v is float or v is int

	static func _ganz(v: Variant) -> bool:
		return _zahl(v) and is_equal_approx(float(v), roundf(float(v)))


## Lage des Kontos aus der Lesesicht von Wirtschaft und deren Regeldaten (Rohzahlen Geld).
class Lage:
	extends RefCounted

	## Bargeld.
	var kasse: int = 0
	## Offene Schuld.
	var schuld: int = 0
	## Kreditrahmen.
	var rahmen: int = 0
	## Zins in Basispunkten je Abrechnung (`zins_bp`).
	var zins_bp: int = 0
	## Zinsdeckel in Promille der Periodenerlöse (`zinsdeckel_pm`).
	var zinsdeckel_pm: int = 0
	## Tilgungsanteil am Saldo in Promille (`tilgung_pm`).
	var tilgung_pm: int = 0

	## Lage aus [param ls] (Kasse, Schuld, Rahmen) und den Regeldaten-Werten [param zins_bp_wert],
	## [param zinsdeckel_pm_wert], [param tilgung_pm_wert].
	static func aus_lesesicht(ls: WirtschaftLesesicht, zins_bp_wert: int, zinsdeckel_pm_wert: int,
			tilgung_pm_wert: int) -> Lage:
		var l := Lage.new()
		l.kasse = ls.kasse
		l.schuld = ls.schuld
		l.rahmen = ls.rahmen
		l.zins_bp = zins_bp_wert
		l.zinsdeckel_pm = zinsdeckel_pm_wert
		l.tilgung_pm = tilgung_pm_wert
		return l


## Ablehnungssätze von Wirtschaft je Grund. [method aus_text] liefert `null`, wenn ein Satz fehlt.
##
## Schema: `saetze` mit je einem String für [constant GRUENDE].
class Gruende:
	extends RefCounted

	## Pfad der Werte-Datei.
	const DATEI: String = "res://assets/data/darstellung/kredit_gruende.json"
	## Gründe der Kredit-Kommandos von Wirtschaft (AC-17, AC-18), die einen Satz brauchen.
	const GRUENDE: Array[StringName] = [Wirtschaft.GRUND_RAHMEN_UEBERSCHRITTEN, Wirtschaft.GRUND_KASSE_REICHT_NICHT,
			Wirtschaft.GRUND_KEINE_SCHULD, Wirtschaft.GRUND_SCHULD_KLEINER, Wirtschaft.GRUND_BETRAG_UNGUELTIG]

	## Satz je Grund.
	var saetze: Dictionary[StringName, String] = {}

	## Liest [param roh]; `null` bei ungültigem Inhalt.
	static func aus_text(roh: String) -> Gruende:
		var daten: Variant = JSON.parse_string(roh)
		if not (daten is Dictionary) or not ((daten as Dictionary).get("saetze") is Dictionary):
			return null
		var s: Dictionary = (daten as Dictionary)["saetze"]
		var g := Gruende.new()
		for grund: StringName in GRUENDE:
			if not (s.get(String(grund)) is String) or (s[String(grund)] as String).is_empty():
				return null
			g.saetze[grund] = s[String(grund)]
		return g

	## Satz zu [param grund]; für fremde Gründe das Ergebnis von [param sonst] (`func(grund: StringName) -> String`).
	func satz(grund: StringName, sonst: Callable) -> String:
		if saetze.has(grund):
			return saetze[grund]
		return sonst.call(grund) if sonst.is_valid() else String(grund)

	## Verkettete Textquelle für [method Oberflaeche.grund_texte_setzen] oder den [KommandoWeg]: erst Wirtschaft, dann
	## [param sonst].
	func quelle(sonst: Callable) -> Callable:
		return func(grund: StringName) -> String: return satz(grund, sonst)


# Teiler für Prozent aus Basispunkten und Promille.
const _BP_JE_PROZENT: int = 100
const _PM_JE_PROZENT: int = 10

var _modus: Modus = Modus.KREDIT
var _lage: Lage
var _werte: Werte
var _weg: KommandoWeg
var _zeit_ms: Callable
var _kandidaten: Array[Kommando] = []
var _chips: StufenChips
var _knopf: Button
var _kopf_labels: Array[Label] = []
var _besitzer: int = 0
var _lage_offen: Lage = null
var _snapshot_offen: int = -1


## Basis der Stufen: freier Rahmen `max(0, rahmen − schuld)` (Kredit) oder `max(0, min(schuld, kasse))` (Tilgen).
static func basis(modus: Modus, lage: Lage) -> int:
	if modus == Modus.KREDIT:
		return maxi(0, lage.rahmen - lage.schuld)
	return maxi(0, mini(lage.schuld, lage.kasse))


## Stufen als Rohzahlen in Anzeigereihenfolge.
static func stufen(modus: Modus, lage: Lage, werte: Werte) -> Array[int]:
	return StufenChips.stufen(basis(modus, lage), werte.stufen_prozent)


## Je Stufe ein Kommando `kredit_aufnehmen` beziehungsweise `kredit_tilgen` mit `betrag` für [param besitzer].
static func kandidaten(modus: Modus, lage: Lage, werte: Werte, besitzer: int) -> Array[Kommando]:
	var art: StringName = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN if modus == Modus.KREDIT \
			else Wirtschaft.KOMMANDO_KREDIT_TILGEN
	var aus: Array[Kommando] = []
	for betrag: int in stufen(modus, lage, werte):
		var k := Kommando.new()
		k.besitzer = besitzer
		k.art = art
		k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: betrag}
		aus.append(k)
	return aus


## Lesezeilen im Kopf: Kredit mit freiem Rahmen, Zins, Deckel und Tilgungsregel; Tilgen mit offener Schuld.
static func kopf_texte(modus: Modus, lage: Lage, werte: Werte) -> PackedStringArray:
	var z := PackedStringArray()
	if modus == Modus.TILGEN:
		z.append(werte.texte["schuld"].format({"betrag": _betrag(maxi(0, lage.schuld), werte)}))
		return z
	z.append(werte.texte["rahmen"].format({"betrag": _betrag(basis(modus, lage), werte)}))
	z.append(werte.texte["zins"].format({"prozent": _prozent(lage.zins_bp, _BP_JE_PROZENT)}))
	z.append(werte.texte["deckel"].format({"prozent": _prozent(lage.zinsdeckel_pm, _PM_JE_PROZENT)}))
	z.append(werte.texte["tilgung"].format({"prozent": _prozent(lage.tilgung_pm, _PM_JE_PROZENT)}))
	return z


## Texte der Chips (Anzeigebeträge der Stufen).
static func chip_texte(modus: Modus, lage: Lage, werte: Werte) -> PackedStringArray:
	var t := PackedStringArray()
	for s: int in stufen(modus, lage, werte):
		t.append(_betrag(s, werte))
	return t


## Titel des Sheets.
static func titel(modus: Modus, werte: Werte) -> String:
	return werte.texte["titel_kredit" if modus == Modus.KREDIT else "titel_tilgen"]


## Text des Primärknopfs („Kredit aufnehmen“ oder „Tilgen“).
static func knopf_titel(modus: Modus, werte: Werte) -> String:
	return werte.texte["knopf_kredit" if modus == Modus.KREDIT else "knopf_tilgen"]


## Hülle im Sheet-Stapel: Art [constant Oberflaeche.KREDIT] oder [constant Oberflaeche.TILGEN], Kopf-Lesezeilen, ein
## Feld mit den Chips und eine Knopfzeile mit genau einem Knopf.
static func huelle(modus: Modus, lage: Lage, werte: Werte) -> Sheet:
	var s := Sheet.new(Oberflaeche.KREDIT if modus == Modus.KREDIT else Oberflaeche.TILGEN)
	for _z: String in kopf_texte(modus, lage, werte):
		s.kopf_lesezeilen.append(werte.lesezeile_h)
	s.n_felder = 1
	s.zeile_h = werte.feld_h
	s.mit_knopfzeile = true
	s.knoepfe = 1
	return s


## Rechtecke der vier Chips im Feld von [param h] (unter dem Feldnamen).
static func chip_rechtecke(h: Sheet, werte: Werte, masse: OberflaecheMasse, bild: Dictionary,
		kf_oben: float) -> Array[Rect2]:
	for e: Dictionary in h.bedienelemente(masse, bild, kf_oben):
		if e["name"] == Sheet.ELEMENT_FELD:
			return StufenChips.rechtecke(e["rect"], werte.feldname_h, werte.chip_h, werte.chip_luecke,
					werte.stufen_prozent.size())
	return []


static func _betrag(roh: int, werte: Werte) -> String:
	return StufenChips.betrag_text(roh, werte.geld_skala, werte.tausender_trenner)


static func _prozent(wert: int, je_prozent: int) -> String:
	if wert % je_prozent == 0:
		return str(wert / je_prozent)
	return String.num(float(wert) / float(je_prozent), 2)


## Richtet das Sheet [param modus] ein: [param lage] aus der Lesesicht, [param werte] geprüft, [param weg] aus
## [method Oberflaeche.kommando_weg], [param snapshot_id] des Lesesicht-Bilds, [param besitzer] des Spielers,
## [param zeit_ms] `func() -> int` (injizierte Uhr). Öffnet den Weg mit den vier Stufen und baut die Knoten.
func einrichten(modus: Modus, lage: Lage, werte: Werte, weg: KommandoWeg, snapshot_id: int, besitzer: int,
		zeit_ms: Callable) -> void:
	_modus = modus
	_lage = lage
	_werte = werte
	_weg = weg
	_zeit_ms = zeit_ms
	_besitzer = besitzer
	_kandidaten = kandidaten(modus, lage, werte, besitzer)
	_weg.geaendert.connect(_zeigen)
	_weg.angenommen.connect(func(k: Kommando, _e: PruefErgebnis) -> void:
		beendet.emit(Bestaetigungsstreifen.folge_zu(k.art, false)))
	_weg.abgelehnt.connect(func(_k: Kommando, _e: PruefErgebnis) -> void: _offene_lage_anwenden())
	_weg.angenommen.connect(func(_k: Kommando, _e: PruefErgebnis) -> void: _offene_lage_anwenden())
	_aufbauen()
	_weg.oeffnen(snapshot_id, _kandidaten)


## Tipp auf Chip [param index]: wählt ihn oder hebt die Wahl auf (sendet nie).
func stufe_tippen(index: int) -> bool:
	return _weg.tippen(index)


## Tipp auf den Primärknopf: sendet die gewählte Stufe; `null`, wenn der Knopf gesperrt ist.
func primaer_tippen() -> PruefErgebnis:
	return _weg.bestaetigen(_zeit_ms.call())


## Neue Lage [param lage] aus der Lesesicht zum Snapshot [param snapshot_id] (etwa nach dem Stichtag). Wartet der Weg
## auf das Journal, wird sie zurückgehalten und liefert `false`; sonst rechnet das Sheet Kopf und Stufen neu, prüft je
## neuer Snapshot-ID neu und liefert `true`. Das Sheet bleibt offen (Story 013; keine Beträge vor der Bestätigung).
## Nach einer Annahme schließt das Sheet zur Herkunft (KZ1), nach einer Ablehnung gilt die zurückgehaltene Lage.
func lage_melden(lage: Lage, snapshot_id: int) -> bool:
	if _weg.wartet():
		_lage_offen = lage
		_snapshot_offen = snapshot_id
		return false
	_anwenden(lage, snapshot_id)
	return true


## Die zuletzt angezeigte Lage (Kasse, Schuld, Rahmen als Rohzahlen).
func lage() -> Lage:
	return _lage


## Wahr, solange eine während des Wartens gemeldete Lage zurückgehalten wird.
func lage_zurueckgehalten() -> bool:
	return _lage_offen != null


## Satz am Sheet zur letzten Ablehnung oder „Wird gesichert“; leer ohne solchen Satz.
func satz() -> String:
	return _weg.knopf_text()


## Der Kommandoweg des Sheets (Test-Seam für [method KommandoWeg.senden]).
func weg() -> KommandoWeg:
	return _weg


## Die Stufen-Chips (für Tests und Fokus).
func chips() -> StufenChips:
	return _chips


## Der Primärknopf.
func primaerknopf() -> Button:
	return _knopf


func _aufbauen() -> void:
	for kind: Node in get_children():
		remove_child(kind)
		kind.queue_free()
	_kopf_labels.clear()
	var t := Label.new()
	t.name = "Titel"
	t.text = titel(_modus, _werte)
	add_child(t)
	for z: String in kopf_texte(_modus, _lage, _werte):
		var l := Label.new()
		l.text = z
		l.custom_minimum_size = Vector2(0.0, _werte.lesezeile_h)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child(l)
		_kopf_labels.append(l)
	var f := Label.new()
	f.name = "Feldname"
	f.text = _werte.texte["betrag"]
	f.custom_minimum_size = Vector2(0.0, _werte.feldname_h)
	add_child(f)
	_chips = StufenChips.new()
	_chips.name = "Stufen"
	_chips.einrichten(chip_texte(_modus, _lage, _werte), _werte.chip_h, _werte.chip_luecke)
	_chips.getippt.connect(func(i: int) -> void: stufe_tippen(i))
	add_child(_chips)
	_knopf = Button.new()
	_knopf.name = "Primaer"
	_knopf.custom_minimum_size.y = _werte.knopf_h
	_knopf.focus_mode = Control.FOCUS_ALL
	_knopf.pressed.connect(func() -> void: primaer_tippen())
	add_child(_knopf)


func _zeigen() -> void:
	if _chips == null:
		return
	var gesperrt: Array[bool] = []
	for i: int in _kandidaten.size():
		gesperrt.append(_weg.feld_gesperrt(i))
	_chips.zeigen(_weg.wahl(), gesperrt)
	var ersatz: String = _weg.knopf_text()
	_knopf.text = ersatz if not ersatz.is_empty() else knopf_titel(_modus, _werte)
	_knopf.disabled = _weg.knopf() != KommandoWeg.Knopf.FREI


func _offene_lage_anwenden() -> void:
	if _lage_offen == null:
		return
	var l: Lage = _lage_offen
	_lage_offen = null
	_anwenden(l, _snapshot_offen)


func _anwenden(lage: Lage, snapshot_id: int) -> void:
	_lage = lage
	_kandidaten = kandidaten(_modus, lage, _werte, _besitzer)
	var kopf: PackedStringArray = kopf_texte(_modus, lage, _werte)
	for i: int in kopf.size():
		_kopf_labels[i].text = kopf[i]
	var chips_text: PackedStringArray = chip_texte(_modus, lage, _werte)
	for i: int in chips_text.size():
		_chips.chip(i).text = chips_text[i]
	_weg.snapshot(snapshot_id, _kandidaten)
	_zeigen()
