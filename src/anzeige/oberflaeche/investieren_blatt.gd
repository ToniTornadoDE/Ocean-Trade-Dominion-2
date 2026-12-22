## Investieren-Blatt: Linie anlegen, Kaikauf mit Hafenwahl, Region zeigen, Verweise der Brennpunkte und „Nach dem
## Schiffskauf“ (EO Story 011; GDD Entscheidungs-Oberfläche Regeln 5, 7, 8, 14, 19, AC-23, AC-33, AC-34; ADR-0007 §1, §2;
## TR-oberflaeche-006, TR-oberflaeche-009).
##
## Das Blatt hält nur Darstellungszustand. Die [Hafenwahl] ist ein Zustand dieses Sheets, keine Ebene (Regel 5). Vor jedem
## Kauf prüft das Blatt mit `kauf_vorpruefen` der Lesesicht von Investitionen (wirkungsfrei, Manifest) und öffnet erst
## dann den Bestätigungsstreifen über die Wurzel; gesendet wird nur dort über den [KommandoWeg]. Kommandos und Streifen-
## Inhalte baut das besitzende System (injizierte Fabriken), das Blatt hält keine Spielwerte.
##
## Ein angenommenes `schiff_kaufen` ersetzt die Ebene 2 durch „Nach dem Schiffskauf“: der Weg bietet `schiffszahl_setzen`
## als Zähler an, jede Zählerwahl ist genau ein Kandidat der Prognose (Regel 14), „Später“ schließt ohne Kommando.
class_name InvestierenBlatt
extends RefCounted

## Darstellungszustand hat sich geändert (Unterablauf, Hafenwahl, Streifen, Satz); der Zeichenknoten zeichnet neu.
signal geaendert

## Antwort von `kauf_vorpruefen`, wenn der Kauf weiter darf.
const VORPRUEFUNG_OK: StringName = InvestitionenLesesicht.GRUND_OK
## Keine Taktstufe gewählt.
const KEINE_STUFE: int = -1

## Anbindung an die Wurzel ([Oberflaeche]); jedes Feld ist ein Callable, damit Tests den [SheetStapel] direkt nutzen.
class Wurzel:
	extends RefCounted
	## `func(sheet: Sheet) -> void`: Ebene 2 aufsetzen ([method Oberflaeche.ebene_aufsetzen]).
	var ebene_aufsetzen: Callable
	## `func(sheet: Sheet) -> void`: oberste Ebene ersetzen (Regel 5, „ersetzt Ebene 2“) und Oberkante melden.
	var ersetzen: Callable
	## `func() -> void`: zur Ebene darunter ([method Oberflaeche.zurueck]).
	var zurueck: Callable
	## `func(st: Bestaetigungsstreifen) -> void`: [method Oberflaeche.streifen_oeffnen].
	var streifen_oeffnen: Callable
	## `func(sheet: Sheet) -> KommandoWeg`: [method Oberflaeche.kommando_weg].
	var kommando_weg: Callable
	## `func() -> bool`: [method Oberflaeche.eingabe_frei].
	var eingabe_frei: Callable

	## Anbindung an die echte [param o]. `ersetzen` geht bis zum Einhängen in die Wurzel direkt an den Stapel und meldet
	## die Oberkante nicht (Einhängepunkt, Story 011).
	static func aus_oberflaeche(o: Oberflaeche) -> Wurzel:
		var w: Wurzel = Wurzel.new()
		w.ebene_aufsetzen = o.ebene_aufsetzen
		w.ersetzen = func(s: Sheet) -> void: o.stapel().ersetzen(s)
		w.zurueck = o.zurueck
		w.streifen_oeffnen = o.streifen_oeffnen
		w.kommando_weg = o.kommando_weg
		w.eingabe_frei = o.eingabe_frei
		return w


## Fabriken des besitzenden Systems (Investitionen und Netzstile, Schiffe und Reisen).
class Quellen:
	extends RefCounted
	## `func(kommando: Kommando) -> StringName`: `InvestitionenLesesicht.kauf_vorpruefen` für den Spieler.
	var vorpruefen: Callable
	## `func(hafen: int) -> Kommando`: `kai_kaufen` (+1 Kai) für den Hafen.
	var kai_kommando: Callable
	## `func(region: int) -> Kommando`: `region_erschliessen`.
	var region_kommando: Callable
	## `func(region: int) -> PackedInt64Array`: Häfen der Region.
	var region_haefen: Callable
	## `func(kommando: Kommando) -> Bestaetigungsstreifen`: Streifen mit Zeilen und Knopftexten zum Kauf.
	var streifen_zu: Callable
	## `func(schiff_kauf: Kommando) -> Dictionary` mit `aktuell`, `min`, `max` (int) und `kommando_zu`
	## (`func(ziel: int) -> Kommando`, `schiffszahl_setzen`) für „Nach dem Schiffskauf“.
	var schiffszahl_zu: Callable
	## `func(grund: StringName) -> String`: Satz zum Grund der Vorprüfung.
	var grund_text: Callable
	## `func() -> Dictionary`: Häfen der Listeneinträge aus der Lesesicht von Investitionen, mit `waehlbar`,
	## `nicht_erschlossen`, `hohl` (PackedInt64Array), `region` (int, 0 = keine weitere), `haefen_min`, `haefen_max`.
	var eintraege: Callable
	## `func(haefen: PackedInt64Array, stufe: int) -> Kommando`: `linie_kaufen` mit dem gezeigten Preis.
	var linie_kommando: Callable
	## `func(haefen: PackedInt64Array) -> Array[Dictionary]`: je Taktstufe in der Reihenfolge ihres Index `h` (Stunden) und
	## `bedarf` (Schiffe für diese Hafenfolge; -1 unbekannt).
	var takt_stufen: Callable
	## `func() -> int`: freie Schiffe des Spielers.
	var freie_schiffe: Callable
	## `func() -> String`: Kaufpreis einer Linie als Anzeigetext.
	var linie_preis: Callable
	## `func(hafen: int) -> String`: Name des Hafens.
	var hafen_name: Callable


var _wurzel: Wurzel
var _quellen: Quellen
var _hafenwahl: Hafenwahl
var _prognose: PrognoseSteuerung
var _sheet: Sheet
var _nach_kauf: Sheet = null
var _streifen: Bestaetigungsstreifen = null
var _satz: String = ""
# Linie anlegen: steht der Takt-Schritt, die gewählte Stufe, und führt „Abbrechen“ im Streifen zu den Häfen?
var _takt: bool = false
var _stufe: int = KEINE_STUFE
var _zu_haefen: bool = false


## [param prognose] ist die Prognose-Steuerung der Wurzel (Story 007); [param hafenwahl] die Hafenwahl dieses Blatts.
func _init(wurzel: Wurzel, quellen: Quellen, hafenwahl: Hafenwahl, prognose: PrognoseSteuerung) -> void:
	_wurzel = wurzel
	_quellen = quellen
	_hafenwahl = hafenwahl
	_prognose = prognose
	_sheet = Sheet.new(Oberflaeche.INVESTIEREN)
	_sheet.ebene_2 = true


## Das Sheet des Blatts (Art [constant Oberflaeche.INVESTIEREN]).
func sheet() -> Sheet:
	return _sheet


## Das Sheet „Nach dem Schiffskauf“, solange es offen ist; sonst `null`.
func nach_schiffskauf() -> Sheet:
	return _nach_kauf


## Die Hafenwahl dieses Blatts.
func hafenwahl() -> Hafenwahl:
	return _hafenwahl


## Der offene Bestätigungsstreifen eines Kaufs aus diesem Blatt; sonst `null`.
func streifen() -> Bestaetigungsstreifen:
	return _streifen


## Häfen der Listeneinträge ([member Quellen.eintraege]); leer ohne Quelle.
func eintraege() -> Dictionary:
	return _quellen.eintraege.call() if _quellen.eintraege.is_valid() else {}


## Listeneintrag „Neue Linie“ mit den Häfen aus [method eintraege]. Liefert false ohne Daten.
func neue_linie_tippen() -> bool:
	var e: Dictionary = eintraege()
	if e.is_empty():
		return false
	linie_anlegen(e["waehlbar"], e["nicht_erschlossen"], PackedInt64Array(), e["haefen_min"], e["haefen_max"])
	return true


## Listeneintrag „Kai kaufen“ mit den Häfen aus [method eintraege]. Liefert false ohne Daten.
func kai_eintrag_tippen() -> bool:
	var e: Dictionary = eintraege()
	if e.is_empty():
		return false
	kai_kaufen_tippen(e["waehlbar"], e["hohl"])
	return true


## Listeneintrag „Nächste Region“ mit der Region aus [method eintraege]. Liefert false, wenn keine Region mehr offen
## ist oder der Kauf nicht weiter darf.
func region_eintrag_tippen() -> bool:
	var e: Dictionary = eintraege()
	if e.is_empty() or int(e["region"]) == 0:
		return false
	return region_tippen(e["region"])


## Satz der letzten Vorprüfung, die einen Kauf verhindert hat; leer, wenn keine.
func satz() -> String:
	return _satz


## Öffnet das Blatt als Ebene 2 (aus Kontor oder Verweis).
func oeffnen() -> void:
	_wurzel.ebene_aufsetzen.call(_sheet)


## „Neue Linie“: Linie anlegen mit der Hafenwahl „Wählen“ (Regel 19). [param start] ist die Startfolge.
func linie_anlegen(waehlbar: PackedInt64Array, nicht_erschlossen: PackedInt64Array, start: PackedInt64Array,
		haefen_min: int, haefen_max: int) -> void:
	_sheet.unterablauf = Sheet.UNTERABLAUF_HAFENWAHL
	_takt = false
	_stufe = KEINE_STUFE
	_satz = ""
	_hafenwahl.waehlen_beginnen(waehlbar, nicht_erschlossen, start, haefen_min, haefen_max)
	geaendert.emit()


## „Direkte Linie planen“ aus einem Brennpunkt: öffnet das Blatt als Ebene 2 gleich in Linie anlegen, mit [param hafen]
## als erstem Hafen (Regel 8).
func direkte_linie_planen(hafen: int, waehlbar: PackedInt64Array, nicht_erschlossen: PackedInt64Array,
		haefen_min: int, haefen_max: int) -> void:
	oeffnen()
	linie_anlegen(waehlbar, nicht_erschlossen, PackedInt64Array([hafen]), haefen_min, haefen_max)


## Eintrag „Kai kaufen“ aus dem Kontor: Hafenwahl „ein Hafen“ (IV10).
func kai_kaufen_tippen(waehlbar: PackedInt64Array, hohl: PackedInt64Array) -> void:
	_sheet.unterablauf = Sheet.UNTERABLAUF_HAFENWAHL
	_hafenwahl.ein_hafen_beginnen(waehlbar, hohl)
	geaendert.emit()


## Wahr im Schritt „Takt“ von „Linie anlegen“. Die Hafenwahl bleibt dabei aktiv (Ziffern auf der Karte), nimmt aber keinen
## Treffer an.
func takt_aktiv() -> bool:
	return _takt


## Gewählte Taktstufe (Index); [constant KEINE_STUFE] ohne Wahl.
func stufe() -> int:
	return _stufe


## Taktstufen für die gewählte Hafenfolge ([member Quellen.takt_stufen]); leer ohne Quelle.
func takt_stufen() -> Array[Dictionary]:
	var aus: Array[Dictionary] = []
	if _quellen.takt_stufen.is_valid():
		aus.assign(_quellen.takt_stufen.call(_hafenwahl.folge()))
	return aus


## Freie Schiffe des Spielers; 0 ohne Quelle.
func freie_schiffe() -> int:
	return int(_quellen.freie_schiffe.call()) if _quellen.freie_schiffe.is_valid() else 0


## Kaufpreis einer Linie als Anzeigetext; leer ohne Quelle.
func linie_preis() -> String:
	return String(_quellen.linie_preis.call()) if _quellen.linie_preis.is_valid() else ""


## Name des Hafens [param hafen]; ohne Quelle seine Kennung.
func hafen_name(hafen: int) -> String:
	return String(_quellen.hafen_name.call(hafen)) if _quellen.hafen_name.is_valid() else str(hafen)


## Tipp auf Taktstufe [param index]: wählt sie, ein zweiter Tipp hebt die Wahl auf. Sendet nie.
func stufe_tippen(index: int) -> void:
	if not _takt:
		return
	_stufe = KEINE_STUFE if index == _stufe else index
	_satz = ""
	geaendert.emit()


## „‹ Häfen“ im Schritt „Takt“: zurück zur Hafenwahl; Häfen und Stufe bleiben gewählt.
func zu_haefen() -> void:
	_takt = false
	_satz = ""
	geaendert.emit()


## Wahr, wenn „Weiter“ frei ist: im Takt mit gewählter Stufe, sonst nach [method Hafenwahl.weiter_frei].
func weiter_frei() -> bool:
	return _stufe != KEINE_STUFE if _takt else _hafenwahl.weiter_frei()


## „Weiter“: Form „Wählen“ führt zum Takt und von dort zum Bestätigungsstreifen von `linie_kaufen`, Form „ein Hafen“ zum
## Streifen des Kaikaufs für den gewählten Hafen. Liefert true, wenn der nächste Schritt steht.
func weiter() -> bool:
	if not weiter_frei():
		return false
	if _takt:
		return _kauf_oeffnen(_quellen.linie_kommando.call(_hafenwahl.folge(), _stufe))
	if _hafenwahl.form() == Hafenwahl.FORM_WAEHLEN:
		_takt = true
		geaendert.emit()
		return true
	var hafen: int = _hafenwahl.gewaehlt()
	_hafenwahl_beenden()
	return _kauf_oeffnen(_quellen.kai_kommando.call(hafen))


## Verweis „Kai bauen ›“ aus einem Brennpunkt (AC-33): öffnet das Blatt als Ebene 2 mit dem Kai-Eintrag für [param hafen]
## und offenem Bestätigungsstreifen. Der Brennpunkt bleibt unberührt in der Liste.
func verweis_kai(hafen: int) -> bool:
	oeffnen()
	return _kauf_oeffnen(_quellen.kai_kommando.call(hafen))


## Verweis „Schiff kaufen“ oder Kauf mit bekanntem Kommando [param kommando] (etwa `schiff_kaufen`): Streifen direkt.
func kauf_oeffnen(kommando: Kommando) -> bool:
	return _kauf_oeffnen(kommando)


## Eintrag „Nächste Region“: Bestätigungsstreifen und Hafenwahl „nur zeigen“ mit den Häfen der Region; „Abbrechen“ oder
## „Kaufen“ beenden den Ruf (Regel 19).
func region_tippen(region: int) -> bool:
	if not _kauf_oeffnen(_quellen.region_kommando.call(region)):
		return false
	_hafenwahl.nur_zeigen_beginnen(_quellen.region_haefen.call(region))
	geaendert.emit()
	return true


## Kartentreffer in der Hafenwahl dieses Blatts (Einhängepunkt in [method Oberflaeche._auf_treffer]). Bei gesperrter
## Eingabe ohne Wirkung. Liefert true, wenn sich die Wahl geändert hat.
func treffer(art: StringName, kennungen: PackedInt64Array) -> bool:
	if _wurzel.eingabe_frei.is_valid() and not _wurzel.eingabe_frei.call():
		return false
	if _takt:
		return false
	var anders: bool = _hafenwahl.treffer(art, kennungen)
	# Auch ohne neue Folge: der Satz („noch nicht erschlossen“, „2 bis 4 Häfen“) kann neu sein.
	geaendert.emit()
	return anders


## Wahr, solange Kartentreffer an dieses Blatt gehen und den Stapel nicht ersetzen dürfen (jede aktive Hafenwahl).
func nimmt_treffer() -> bool:
	return _hafenwahl.aktiv()


## „Abbrechen“ in der Hafenwahl: beendet sie ohne Kauf und zeigt die Liste des Blatts (Regel 19).
func abbrechen() -> void:
	_hafenwahl_beenden()
	geaendert.emit()


## Zählerschritt [param schritt] in „Nach dem Schiffskauf“: die Wahl geht als genau ein Kandidat an die Prognose.
func schiffszahl_tippen(schritt: int) -> bool:
	if _nach_kauf == null:
		return false
	var weg: KommandoWeg = _wurzel.kommando_weg.call(_nach_kauf)
	if weg == null or not weg.zaehler_tippen(schritt):
		return false
	var k: Kommando = weg.gewaehltes_kommando()
	if k != null:
		_prognose.waehlen(k)
	return true


## „Später“ in „Nach dem Schiffskauf“: schließt das Sheet ohne Kommando und beendet den Prognose-Lauf.
func spaeter() -> void:
	if _nach_kauf == null:
		return
	_prognose.schliessen()
	_nach_kauf = null
	_wurzel.zurueck.call()


func _kauf_oeffnen(kommando: Kommando) -> bool:
	_satz = ""
	if kommando == null:
		return false
	var grund: StringName = _quellen.vorpruefen.call(kommando)
	if grund != VORPRUEFUNG_OK:
		_satz = _quellen.grund_text.call(grund) if _quellen.grund_text.is_valid() else String(grund)
		geaendert.emit()
		return false
	var st: Bestaetigungsstreifen = _quellen.streifen_zu.call(kommando)
	if st == null:
		return false
	st.kommando = kommando
	_streifen = st
	_zu_haefen = false
	st.geaendert.connect(_auf_streifen_geaendert.bind(st))
	st.beendet.connect(_auf_streifen_beendet.bind(st))
	_wurzel.streifen_oeffnen.call(st)
	geaendert.emit()
	return true


# Lehnt der Kern den Linienkauf ab, führt der linke Knopf zu den Häfen statt zurück zum Takt (`investieren.md`, Zustand 6).
func _auf_streifen_geaendert(st: Bestaetigungsstreifen) -> void:
	_zu_haefen = _takt and not st.grund().is_empty()


## Wahr, wenn „Abbrechen“ im offenen Streifen zu den Häfen führt und „‹ Häfen“ heißt.
func streifen_fuehrt_zu_haefen() -> bool:
	return _zu_haefen


func _auf_streifen_beendet(folge: Bestaetigungsstreifen.Folge, st: Bestaetigungsstreifen) -> void:
	if _streifen == st:
		_streifen = null
	if _hafenwahl.form() == Hafenwahl.FORM_NUR_ZEIGEN:
		_hafenwahl.beenden()
	elif _takt and folge == Bestaetigungsstreifen.Folge.STREIFEN_ZU:
		_hafenwahl_beenden()
	elif _takt:
		# „Abbrechen“: der Schritt davor steht wieder, die Hafenwahl der Karte lief weiter.
		_sheet.unterablauf = Sheet.UNTERABLAUF_HAFENWAHL
		_takt = not _zu_haefen
	if folge == Bestaetigungsstreifen.Folge.STREIFEN_ZU and st.kommando != null \
			and st.kommando.art == InvestitionenKauf.ART_SCHIFF_KAUFEN:
		_nach_schiffskauf_oeffnen(st.kommando)
	geaendert.emit()


func _nach_schiffskauf_oeffnen(kauf: Kommando) -> void:
	_nach_kauf = Sheet.new(Oberflaeche.NACH_SCHIFFSKAUF)
	_nach_kauf.ebene_2 = true
	_nach_kauf.n_felder = 1
	_wurzel.ersetzen.call(_nach_kauf)
	var z: Dictionary = _quellen.schiffszahl_zu.call(kauf)
	var weg: KommandoWeg = _wurzel.kommando_weg.call(_nach_kauf)
	if weg != null and not z.is_empty():
		weg.zaehler_einrichten(z["aktuell"], z["min"], z["max"], z["kommando_zu"])
	var ohne: Array[Kommando] = []
	_prognose.oeffnen(Oberflaeche.NACH_SCHIFFSKAUF, ohne)


func _hafenwahl_beenden() -> void:
	_takt = false
	_stufe = KEINE_STUFE
	_satz = ""
	_hafenwahl.beenden()
	if _sheet.unterablauf == Sheet.UNTERABLAUF_HAFENWAHL:
		_sheet.unterablauf = Sheet.UNTERABLAUF_KEINER
