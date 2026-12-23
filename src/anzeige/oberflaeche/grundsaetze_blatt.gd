## Grundsätze-Blatt „Grundsätze der Reederei“ (EO Story 015; GDD Entscheidungs-Oberfläche Regeln 8, 10, 11; Engpass und
## Grundsätze UI Requirements, AC-39, AC-40, AC-42, AC-43; UX-Spec `kontor.md` F, KO2, KZ3; TR-oberflaeche-003,
## TR-engpass-010; ADR-0007 §2, §5, §7).
##
## Reine Logik ohne Knoten, aufgebaut auf [KommandoWeg]: drei Reiter (Fächer), je Reiter die Wahlen als Felder. Eine Wahl
## ändert nur die Anzeige und gibt der Prognose genau diesen Kandidaten (Regel 14); erst [method bestaetigen] sendet
## `grundsatz_setzen`. Die geltende Wahl trägt „gilt jetzt“ und ist nicht wählbar, daher bleibt „Grundsatz setzen“ dort
## gesperrt. Der Kopf trägt den Satz zur Folge der gewählten, ohne Wahl der geltenden Wahl (F), nach einer Annahme
## „Gilt ab der nächsten Zuweisung.“ (KO2) und den Hinweis auf die festen Regeln. Ein Reiterwechsel verwirft die Wahl
## (KZ3). Reiter sind eigener Zustand, kein `TabContainer`-Fokus (Dual-Focus 4.6).
class_name GrundsaetzeBlatt
extends RefCounted

## Quelle der Prognose-Anforderungen dieses Blatts.
const QUELLE: StringName = &"grundsaetze"
## Kommandoart (gleich `Engpass.ART_GRUNDSATZ_SETZEN`; die Darstellung importiert das Fachsystem nicht).
const ART: StringName = &"grundsatz_setzen"
## Schlüssel des Fachs in den Nutzdaten (gleich `Engpass.NUTZ_FACH`).
const NUTZ_FACH: String = "fach"
## Schlüssel der Wahl in den Nutzdaten (gleich dem Schlüssel `wahl` von Engpass und Grundsätze).
const NUTZ_WAHL: String = "wahl"
## Reiter Am Kai.
const REITER_AM_KAI: int = 0
## Reiter Beim Laden.
const REITER_BEIM_LADEN: int = 1
## Reiter Bei Stau („Kurz laden einstellen“ öffnet hier).
const REITER_BEI_STAU: int = 2
## Farbrolle aller Ablehnungstexte (Knochenweiß des Panels; nie Zinnober, Control Manifest).
const FARBE_ABLEHNUNG: StringName = &"knochenweiss"
## Platzhalter für Zahlen in Texten.
const PLATZHALTER: String = "{n}"

## Wahl, Reiter, Kopf oder Knopf haben sich geändert; die Ansicht zeichnet neu.
signal geaendert


## Werte und Texte aus `assets/data/darstellung/grundsaetze_blatt.json` (Engpass und Grundsätze, Texte der Wahlen und
## Ablehnungstexte).
class Werte:
	extends RefCounted

	## Pfad der Werte-Datei.
	const DATEI: String = "res://assets/data/darstellung/grundsaetze_blatt.json"
	## Pflicht-Texte unter `texte`.
	const TEXTE: Array[String] = ["eg_titel", "eg_gilt_jetzt", "eg_gilt_ab", "eg_feste_regeln", "eg_knopf"]
	## Pflicht-Ablehnungen.
	const ABLEHNUNGEN: Array[String] = ["fach_unbekannt", "wahl_unbekannt", "wahl_unveraendert", "hafen_unbekannt",
		"kais_ungueltig", "kais_unveraendert", "kais_unveraendert_1"]

	## Höhe der Reiterzeile in dp (UX `kontor.md`, R B: 56).
	var reiter_h: float = 0.0
	## Höhe einer Lesezeile im Kopf in dp (UX `kontor.md`: Lesezeilen 18).
	var lesezeile_h: float = 0.0
	## Fach je Reiter.
	var faecher: Array[StringName] = []
	## Name je Reiter.
	var reiter_namen: Array[String] = []
	## Wahlen je Reiter in Anzeigereihenfolge.
	var wahlen: Array[Array] = []
	## Texte nach Schlüssel `eg_*`.
	var texte: Dictionary[String, String] = {}
	## Name je Wahl.
	var namen: Dictionary[String, String] = {}
	## Satz zur Folge je Wahl (`{n}` steht für `kurz_teu`).
	var folgen: Dictionary[String, String] = {}
	## Ablehnungstext je Grund (`{n}` steht für `kais_max` bzw. die Kaizahl).
	var ablehnungen: Dictionary[String, String] = {}

	## Satz zur Folge der Wahl [param wahl] mit [param kurz_teu]; leer ohne Satz.
	func folge(wahl: String, kurz_teu: int) -> String:
		return folgen.get(wahl, "").replace(PLATZHALTER, str(kurz_teu))

	## Ablehnungstext zu [param grund] (Tabelle Ablehnungstexte): [param kais] ist die geltende Kaizahl für
	## `kais_unveraendert`, [param kais_max] die Grenze für `kais_ungueltig`. Leer für Gründe anderer Systeme.
	func ablehnung(grund: StringName, kais: int, kais_max: int) -> String:
		var g: String = String(grund)
		if g == "kais_unveraendert" and kais == 1:
			g = "kais_unveraendert_1"
		return ablehnungen.get(g, "").replace(PLATZHALTER, str(kais_max if g == "kais_ungueltig" else kais))

	## Liest [param roh]; `null` bei ungültigem JSON, fehlendem Text, Namen oder Satz zur Folge.
	static func aus_text(roh: String) -> Werte:
		var daten: Variant = JSON.parse_string(roh)
		if not (daten is Dictionary):
			return null
		var d: Dictionary = daten
		for mass: String in ["reiter_h", "lesezeile_h"]:
			if not (d.get(mass) is float or d.get(mass) is int) or float(d[mass]) <= 0.0:
				return null
		for feld: String in ["reiter", "texte", "wahl_namen", "wahl_folgen", "ablehnungen"]:
			if not (d.get(feld) is Dictionary or d.get(feld) is Array):
				return null
		var w: Werte = Werte.new()
		w.reiter_h = float(d["reiter_h"])
		w.lesezeile_h = float(d["lesezeile_h"])
		for r: Variant in d["reiter"]:
			if not (r is Dictionary) or not (r.get("fach") is String) or not (r.get("name") is String) \
					or not (r.get("wahlen") is Array) or (r["wahlen"] as Array).is_empty():
				return null
			w.faecher.append(StringName(r["fach"]))
			w.reiter_namen.append(r["name"])
			var liste: Array[StringName] = []
			for wahl: Variant in r["wahlen"]:
				var name: Variant = d["wahl_namen"].get(wahl)
				var folge: Variant = d["wahl_folgen"].get(wahl)
				if not (wahl is String and name is String and folge is String):
					return null
				liste.append(StringName(wahl))
				w.namen[wahl] = name
				w.folgen[wahl] = folge
			w.wahlen.append(liste)
		if w.faecher.is_empty():
			return null
		for schluessel: String in TEXTE:
			if not (d["texte"].get(schluessel) is String):
				return null
			w.texte[schluessel] = d["texte"][schluessel]
		for grund: String in ABLEHNUNGEN:
			if not (d["ablehnungen"].get(grund) is String):
				return null
			w.ablehnungen[grund] = d["ablehnungen"][grund]
		return w


var _weg: KommandoWeg
var _werte: Werte
var _prognose: PrognoseSteuerung
var _kurz_teu: int
var _kais_max: int
var _kern_text: Callable
var _besitzer: int

var _reiter: int = REITER_AM_KAI
var _snapshot_id: int = -1
var _geltende: Dictionary = {}
var _gilt_ab: bool = false
var _feld_ablehnung: String = ""
var _offen: bool = false


## [param port]: Kommandoweg des Kerns. [param weg_werte]: Werte des [KommandoWeg]. [param werte]: Texte dieses Blatts.
## [param sperre]: zentrale Eingabesperre (optional). [param prognose]: Prognose-Steuerung (optional, sonst null).
## [param kurz_teu] und [param kais_max]: Regeldaten für die Zahlen in den Sätzen. [param kern_text]:
## `func(grund: StringName) -> String` für Gründe des Kerns (etwa `nicht_gesichert`). [param besitzer]: Besitzer des
## Kommandos.
func _init(port: KommandoPort, weg_werte: KommandoWeg.Werte, werte: Werte, sperre: EingabeSperre,
		prognose: PrognoseSteuerung, kurz_teu: int, kais_max: int, kern_text: Callable, besitzer: int) -> void:
	_werte = werte
	_prognose = prognose
	_kurz_teu = kurz_teu
	_kais_max = kais_max
	_kern_text = kern_text
	_besitzer = besitzer
	_weg = KommandoWeg.new(port, weg_werte, sperre, _grund_text)
	_weg.angenommen.connect(_bei_annahme)
	_weg.abgelehnt.connect(_bei_ablehnung)
	_weg.geaendert.connect(geaendert.emit)


## Öffnet das Blatt zum Snapshot [param snapshot_id] mit den geltenden Wahlen [param geltende] (`{fach: wahl}`, aus der
## Lesesicht von Engpass und Grundsätze) auf Reiter [param reiter] (Am Kai aus dem Kontor, Bei Stau aus „Kurz laden
## einstellen“).
func oeffnen(snapshot_id: int, geltende: Dictionary, reiter: int = REITER_AM_KAI) -> void:
	_snapshot_id = snapshot_id
	_geltende = geltende.duplicate()
	_reiter = clampi(reiter, 0, _werte.faecher.size() - 1)
	_gilt_ab = false
	_feld_ablehnung = ""
	_offen = true
	_weg.oeffnen(snapshot_id, kandidaten())
	if _prognose != null:
		var leer: Array[Kommando] = []
		_prognose.oeffnen(QUELLE, leer)
	geaendert.emit()


## Neuer Snapshot [param snapshot_id] mit den geltenden Wahlen [param geltende]; prüft die Felder neu (über den Weg).
func snapshot(snapshot_id: int, geltende: Dictionary) -> void:
	_geltende = geltende.duplicate()
	_snapshot_id = snapshot_id
	_weg.snapshot(snapshot_id)
	geaendert.emit()


## Gewählte, noch nicht bestätigte Prognose für [method Karte.prognose_wahl] als `[art, kennung, stufe_idx]` aus der
## Prognose-Sicht [param sicht]: bei gewählter Grundsatz-Wahl [constant Karte.WAHL_HAFEN] mit [param heimathafen]
## (Grundsatz-Bogen am Heimathafen, wie die Karte bestätigte Grundsätze zieht) und der Stufe des Kandidaten. Ohne
## Prognose-Steuerung oder Heimathafen, ohne Wahl, ohne erreichte Stufe, beim Warten auf das Journal und im
## geschlossenen Blatt `[Karte.WAHL_KEINE, -1, 0]`.
func prognose_wahl(sicht: PrognoseLesesicht, heimathafen: int) -> Array:
	var keine: Array = [Karte.WAHL_KEINE, -1, 0]
	if not _offen or _prognose == null or heimathafen <= 0 or _weg.wartet() or _weg.wahl() < 0:
		return keine
	var k: Kommando = _weg.gewaehltes_kommando()
	if k == null:
		return keine
	var kandidat: PrognoseLesesicht.Kandidat = _prognose.kandidat_zu(sicht, k)
	if kandidat == null or not kandidat.erreicht:
		return keine
	return [Karte.WAHL_HAFEN, heimathafen, kandidat.stufe_idx]


## Zeile 2 des gewählten Felds aus der Prognose-Sicht [param sicht] mit den Wörtern von [param zeile], [param seit_ms] nach
## der Wahl (EO Regeln 14 und 16). Leer ohne Prognose-Steuerung, ohne Wahl und beim Warten auf das Journal.
func prognose_inhalt(sicht: PrognoseLesesicht, zeile: PrognoseZeile, seit_ms: int) -> PrognoseZeile.Inhalt:
	if _prognose == null or zeile == null or _weg.wartet() or _weg.wahl() < 0:
		return PrognoseZeile.Inhalt.new()
	return zeile.inhalt(_prognose.kandidat_zu(sicht, _weg.gewaehltes_kommando()), seit_ms)


## Das Blatt schließt; der Lauf der Prognose wird verworfen.
func schliessen() -> void:
	_offen = false
	if _prognose != null:
		_prognose.schliessen()


## Tipp auf Reiter [param reiter]: verwirft die Wahl und den Lauf der Prognose (KZ3). Ohne Wirkung beim Warten auf das
## Journal oder auf dem aktiven Reiter. Liefert true bei Wechsel.
func reiter_waehlen(reiter: int) -> bool:
	if not _weg.nimmt_eingabe() or reiter == _reiter or reiter < 0 or reiter >= _werte.faecher.size():
		return false
	var hatte_wahl: bool = _weg.wahl() != KommandoWeg.KEINE_WAHL
	_reiter = reiter
	_gilt_ab = false
	_feld_ablehnung = ""
	_weg.oeffnen(_snapshot_id, kandidaten())
	if hatte_wahl and _prognose != null:
		_prognose.ueberdecken()
		var leer: Array[Kommando] = []
		_prognose.zurueck(leer)
	geaendert.emit()
	return true


## Tipp auf Wahl [param index] des aktiven Reiters: wählt sie oder hebt die eigene Wahl auf; sendet nie. Die geltende Wahl
## ist nicht wählbar. Bei neuer Wahl erhält die Prognose genau diesen Kandidaten. Liefert true, wenn sich die Wahl
## geändert hat; die Anzeige gilt ab diesem Aufruf (kein Warten auf ein Bild, TR-engpass-010).
func tippen(index: int) -> bool:
	if feld_gilt_jetzt(index):
		return false
	_gilt_ab = false
	_feld_ablehnung = ""
	if not _weg.tippen(index):
		return false
	if _prognose != null and _weg.wahl() == index:
		_prognose.waehlen(_weg.gewaehltes_kommando())
	return true


## Tipp auf „Grundsatz setzen“ zur Zeit [param jetzt_ms]; null, wenn der Knopf gesperrt ist.
func bestaetigen(jetzt_ms: int) -> PruefErgebnis:
	_feld_ablehnung = ""
	return _weg.bestaetigen(jetzt_ms)


## Zeit [param jetzt_ms] für den Wechsel vom Druckzustand zu „Wird gesichert“.
func aktualisieren(jetzt_ms: int) -> void:
	_weg.aktualisieren(jetzt_ms)


## Endgültige Antwort des Journals (falls der Port kein Signal `kommando_entschieden` hat).
func journal_entschieden(ergebnis: PruefErgebnis) -> void:
	_weg.journal_entschieden(ergebnis)


## Der zugrunde liegende Kommandoweg (Test-Hook `senden`, Zustände).
func weg() -> KommandoWeg:
	return _weg


## Kandidaten des aktiven Reiters in Anzeigereihenfolge (je Wahl ein `grundsatz_setzen`).
func kandidaten() -> Array[Kommando]:
	var aus: Array[Kommando] = []
	for wahl: StringName in _werte.wahlen[_reiter]:
		var k: Kommando = Kommando.new()
		k.art = ART
		k.besitzer = _besitzer
		k.nutzdaten = {NUTZ_FACH: String(_werte.faecher[_reiter]), NUTZ_WAHL: String(wahl)}
		aus.append(k)
	return aus


## Titel des Blatts.
func titel() -> String:
	return _werte.texte["eg_titel"]


## Namen der drei Reiter.
func reiter_namen() -> Array[String]:
	return _werte.reiter_namen.duplicate()


## Index des aktiven Reiters.
func reiter_aktiv() -> int:
	return _reiter


## Zahl der Wahlen im aktiven Reiter.
func anzahl_wahlen() -> int:
	return _werte.wahlen[_reiter].size()


## Größte Zahl der Wahlen über alle Reiter (Daumenbereich richtet sich danach, Regel 1).
func max_wahlen() -> int:
	var n: int = 0
	for liste: Array in _werte.wahlen:
		n = maxi(n, liste.size())
	return n


## Kennung der Wahl [param index] im aktiven Reiter.
func wahl_kennung(index: int) -> StringName:
	return _werte.wahlen[_reiter][index]


## Name der Wahl [param index] (Zeile 1 des Felds).
func wahl_name(index: int) -> String:
	return _werte.namen[String(wahl_kennung(index))]


## Wahr, wenn Wahl [param index] die geltende ist („gilt jetzt“, nicht wählbar).
func feld_gilt_jetzt(index: int) -> bool:
	if index < 0 or index >= anzahl_wahlen():
		return false
	return StringName(_geltende.get(String(_werte.faecher[_reiter]), &"")) == wahl_kennung(index)


## Wahr, wenn Wahl [param index] gewählt ist (Umriss 3 dp).
func gewaehlt(index: int) -> bool:
	return _weg.gewaehlt(index)


## Wahr, wenn Wahl [param index] nach der Annahme Kerbe und „Maßnahme gesetzt“ trägt.
func feld_gesetzt(index: int) -> bool:
	return _weg.feld_gesetzt(index)


## Zeile 2 des Felds [param index]: „Maßnahme gesetzt“, „gilt jetzt“, der Grund einer Ablehnung (gewähltes Feld, im selben
## Aufruf), der Grund der Sperre, sonst [param prognose_text] beim gewählten Feld und leer bei den übrigen.
func feld_zeile2(index: int, prognose_text: String = "") -> String:
	if _weg.feld_gesetzt(index):
		return _weg.feld_text(index)
	if feld_gilt_jetzt(index):
		return _werte.texte["eg_gilt_jetzt"]
	if _weg.gewaehlt(index) and not _feld_ablehnung.is_empty():
		return _feld_ablehnung
	if _weg.feld_gesperrt(index):
		return _weg.feld_text(index)
	if _weg.gewaehlt(index):
		return prognose_text
	return ""


## Lesezeilen des Kopfs von oben: Satz zur Folge (gewählt, sonst geltend), nach einer Annahme „Gilt ab der nächsten
## Zuweisung.“, dann der Hinweis auf die festen Regeln.
func kopf_zeilen() -> PackedStringArray:
	var zeilen: PackedStringArray = PackedStringArray()
	var wahl: StringName = &""
	if _weg.wahl() >= 0:
		wahl = wahl_kennung(_weg.wahl())
	else:
		wahl = StringName(_geltende.get(String(_werte.faecher[_reiter]), &""))
	if _werte.folgen.has(String(wahl)):
		zeilen.append(_werte.folge(String(wahl), _kurz_teu))
	if _gilt_ab:
		zeilen.append(_werte.texte["eg_gilt_ab"])
	zeilen.append(_werte.texte["eg_feste_regeln"])
	return zeilen


## Zustand von „Grundsatz setzen“.
func knopf() -> KommandoWeg.Knopf:
	return _weg.knopf()


## Text am Primärknopf: „Wird gesichert“ oder der Text des Kerns, sonst „Grundsatz setzen“.
func knopf_text() -> String:
	var t: String = _weg.knopf_text()
	if not _feld_ablehnung.is_empty() or t.is_empty():
		return _werte.texte["eg_knopf"]
	return t


## Ablehnungstext zu [param grund] (Tabelle Ablehnungstexte); [param kais] ist die aktuelle Kaizahl bei
## `kais_unveraendert`. Unbekannte Gründe liefert der Kern-Text.
func ablehnung_text(grund: StringName, kais: int = 0) -> String:
	if not ist_systemgrund(grund):
		return _kern_text.call(grund) if _kern_text.is_valid() else ""
	return _werte.ablehnung(grund, kais, _kais_max)


## Wahr, wenn [param grund] ein Grund des Systems ist (Text am Feld) und kein Grund des Kerns (Text am Knopf).
func ist_systemgrund(grund: StringName) -> bool:
	return _werte.ablehnungen.has(String(grund))


## Ein [Sheet] mit der Geometrie dieses Blatts (Ebene 2, je Zeile aus [method kopf_zeilen] eine Lesezeile, drei Reiter,
## Felder des größten Reiters, Knopfzeile) für Feldhöhe [param zeile_h] (60 oder 80, Prognose-Zeile). Nach einer
## Annahme neu holen: „Gilt ab …“ kommt als Lesezeile dazu. [param zeilen_je_kopfzeile] trägt je Kopfzeile die Zahl der
## Bildschirmzeilen nach dem Umbruch (vom Zeichenknoten gemessen, [method umbruch_zeilen]); die Lesezeile ist dann
## `lesezeile_h × n` hoch. Fehlt ein Eintrag oder ist er kleiner als 1, gilt eine Zeile.
func sheet_zu(zeile_h: float, zeilen_je_kopfzeile: PackedInt32Array = PackedInt32Array()) -> Sheet:
	var s: Sheet = Sheet.new(&"grundsaetze")
	var i: int = 0
	for _zeile: String in kopf_zeilen():
		var n: int = zeilen_je_kopfzeile[i] if i < zeilen_je_kopfzeile.size() else 1
		s.kopf_lesezeilen.append(_werte.lesezeile_h * float(maxi(n, 1)))
		i += 1
	s.ebene_2 = true
	s.reiter = _werte.faecher.size()
	s.reiter_h = _werte.reiter_h
	s.reiter_aktiv = _reiter
	s.n_felder = max_wahlen()
	s.zeile_h = zeile_h
	s.mit_knopfzeile = true
	s.knoepfe = 1
	return s


## Flächen der drei Reiter im Bild [param bild] bei Feldhöhe [param zeile_h]: eine Zeile direkt über den Feldern des
## größten Reiters, unter `daumen_oben` (Regel 1, R B). Deckungsgleich mit den Reitern aus
## [method Sheet.bedienelemente], seit [method Sheet.liste_min] die Reiterzeile als Mindestplatz führt.
## [param zeilen_je_kopfzeile] wie bei [method sheet_zu].
func reiter_flaechen(masse: OberflaecheMasse, bild: Dictionary, zeile_h: float,
		zeilen_je_kopfzeile: PackedInt32Array = PackedInt32Array()) -> Array[Rect2]:
	var s: Sheet = sheet_zu(zeile_h, zeilen_je_kopfzeile)
	var unten: float = s.bedien_oben(masse, bild)
	var innen_b: float = float(bild["b"]) - 2.0 * masse.rand_ui
	var n: int = _werte.faecher.size()
	var b: float = (innen_b - float(n - 1) * masse.luecke) / float(n)
	var aus: Array[Rect2] = []
	for i: int in n:
		aus.append(Rect2(masse.rand_ui + float(i) * (b + masse.luecke), unten - _werte.reiter_h, b, _werte.reiter_h))
	return aus


## Zahl der Bildschirmzeilen je Text aus [param texte] nach dem Umbruch in Schrift [param schrift] der Größe
## [param groesse] (px) bei Breite [param breite] (px); für [method sheet_zu]. Reine Textmessung über
## [method Font.get_multiline_string_size], keine Fachwerte. Ohne Schrift, bei Breite ≤ 0 oder leerem Text eine Zeile.
static func umbruch_zeilen(texte: PackedStringArray, schrift: Font, groesse: int, breite: float) -> PackedInt32Array:
	var aus: PackedInt32Array = PackedInt32Array()
	for t: String in texte:
		var n: int = 1
		if schrift != null and breite > 0.0 and not t.is_empty():
			var zeile_px: float = schrift.get_height(groesse)
			var hoehe: float = schrift.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, breite, groesse).y
			if zeile_px > 0.0:
				n = maxi(roundi(hoehe / zeile_px), 1)
		aus.append(n)
	return aus


func _grund_text(grund: StringName) -> String:
	return ablehnung_text(grund)


func _bei_annahme(kommando: Kommando, _ergebnis: PruefErgebnis) -> void:
	_gilt_ab = true
	_feld_ablehnung = ""
	if _prognose != null:
		_prognose.bestaetigt(kommando)


func _bei_ablehnung(_kommando: Kommando, ergebnis: PruefErgebnis) -> void:
	_feld_ablehnung = ablehnung_text(ergebnis.grund) if ist_systemgrund(ergebnis.grund) else ""
