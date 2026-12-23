## Investieren-Blatt: Linie anlegen, Kaikauf mit Hafenwahl, Region zeigen, Verweise der Brennpunkte und „Nach dem
## Schiffskauf“ (EO Story 011; GDD Entscheidungs-Oberfläche Regeln 5, 7, 8, 14, 19, AC-23, AC-33, AC-34; ADR-0007 §1, §2;
## TR-oberflaeche-006, TR-oberflaeche-009).
##
## Das Blatt hält nur Darstellungszustand. Die [Hafenwahl] ist ein Zustand dieses Sheets, keine Ebene (Regel 5). Vor jedem
## Kauf prüft das Blatt mit `kauf_vorpruefen` der Lesesicht von Investitionen (wirkungsfrei, Manifest) und öffnet erst
## dann den Bestätigungsstreifen über die Wurzel; gesendet wird nur dort über den [KommandoWeg]. Kommandos und Streifen-
## Inhalte baut das besitzende System (injizierte Fabriken), das Blatt hält keine Spielwerte.
##
## Ein angenommenes `schiff_kaufen` ersetzt die Ebene 2 durch „Nach dem Schiffskauf“ (UX `investieren.md`, NS A): Ein Tipp
## auf eine eigene Linie wählt `schiffszahl_setzen` mit einem Schiff mehr, genau ein Kandidat der Prognose (Regel 14);
## „Später“ schließt ohne Kommando.
class_name InvestierenBlatt
extends RefCounted

## Darstellungszustand hat sich geändert (Unterablauf, Hafenwahl, Streifen, Satz); der Zeichenknoten zeichnet neu.
signal geaendert

## Antwort von `kauf_vorpruefen`, wenn der Kauf weiter darf.
const VORPRUEFUNG_OK: StringName = InvestitionenLesesicht.GRUND_OK
## Keine Taktstufe gewählt.
const KEINE_STUFE: int = -1
## Keine Schiffsklasse in der Hafenwahl „ein Hafen“ (dann gilt sie dem Kai).
const KEINE_KLASSE: int = 0
## Keine Linie in „Nach dem Schiffskauf“ gewählt.
const KEINE_LINIE: int = 0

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
	## `func(linie: int) -> void`: [method Karte.linienfilter]; -1 beendet ihn. Optional.
	var linienfilter: Callable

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
	## `func() -> String`: Preis eines Kais als Anzeigetext.
	var kai_preis: Callable
	## `func(region: int) -> Kommando`: `region_erschliessen`.
	var region_kommando: Callable
	## `func(region: int) -> PackedInt64Array`: Häfen der Region.
	var region_haefen: Callable
	## `func(kommando: Kommando) -> Bestaetigungsstreifen`: Streifen mit Zeilen und Knopftexten zum Kauf.
	var streifen_zu: Callable
	## `func(schiff_kauf: Kommando) -> Dictionary` mit `aktuell`, `min`, `max` (int) und `kommando_zu`
	## (`func(ziel: int) -> Kommando`, `schiffszahl_setzen`) für „Nach dem Schiffskauf“; die gewählte Linie steht in den
	## Nutzdaten unter [constant SchiffeApi.NUTZ_LINIE].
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
	## `func() -> Array[Dictionary]`: je Schiffsklasse `klasse` (int), `name`, `preis` (Anzeigetext) und `fehlt`
	## (Anzeigetext des Betrags, der der Kasse fehlt; leer, wenn gedeckt).
	var schiffe: Callable
	## `func() -> Dictionary` je Kaufart ohne Klasse ([constant Investitionen.ART_LINIE_KAUFEN], `ART_KAI_KAUFEN`,
	## `ART_REGION_ERSCHLIESSEN`): Dictionary mit `preis` und `fehlt` wie in [member schiffe]. Eine Art ohne Preis fehlt.
	var kaufarten: Callable
	## `func(hafen: int, klasse: int) -> Kommando`: `schiff_kaufen`.
	var schiff_kommando: Callable
	## `func(hafen: int) -> Array[Dictionary]`: eigene Linien für ein Schiff in [param hafen], Fehlbedarf zuerst, dann nach
	## Nähe, je `linie` (int), `name`, `schiffe` (int) und `bedarf` (int, -1 unbekannt).
	var linien: Callable
	## `func() -> Dictionary` für Käufe mit Eingriffs-ID (Linie, Kai): `warnung` (N18-Hinweistext, leer ohne Verdrängung) und
	## `stand` („Nachweis: ja“ oder „Ohne eigenen Nachweis“).
	var nachweis: Callable
	## `func(kommando: Kommando) -> Dictionary` zum angenommenen Kauf von Kai, Linie oder Region: `zeile` („Gekauft: …“),
	## `eintrag` (Name des neuen Linien-Eintrags) und `unterzeile` (Wort neben der Kerbe).
	var gekauft: Callable


## Kaufarten mit Nachweis-Zeile (Eingriffs-ID ungleich 0, UX `investieren.md` IV-OQ-7).
const ARTEN_NACHWEIS: Array[StringName] = [Investitionen.ART_KAI_KAUFEN, Investitionen.ART_LINIE_KAUFEN]
## Kaufarten, nach denen das Blatt „Gekauft: …“ zeigt (IZ1 A).
const ARTEN_GEKAUFT: Array[StringName] = [Investitionen.ART_KAI_KAUFEN, Investitionen.ART_LINIE_KAUFEN,
		Investitionen.ART_REGION_ERSCHLIESSEN]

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
# Schiffsklasse, der die Hafenwahl „ein Hafen“ gilt.
var _klasse: int = KEINE_KLASSE
# Verweise des Brennpunkts, aus dem das Blatt kam (Kennungen des Katalogs), sein Hafen und der bekannte Hafen für den
# Schiffskauf (0 = Hafenwahl).
var _verweise: Array[StringName] = []
var _verweis_hafen: int = 0
var _schiff_hafen: int = 0
# „Nach dem Schiffskauf“: der Kauf, die gewählte Linie mit ihrer Schiffszahl, die Zeit der Wahl und ob schon gesetzt ist.
var _kauf: Kommando = null
var _linie: int = KEINE_LINIE
var _linie_schiffe: int = 0
var _gewaehlt_ms: int = 0
var _gesetzt: bool = false
# Der zuletzt angenommene Kauf von Kai, Linie oder Region bis zur nächsten Wahl.
var _gekauft: Kommando = null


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


## Schiffsklassen der Liste ([member Quellen.schiffe]); leer ohne Quelle.
func schiffe() -> Array[Dictionary]:
	var aus: Array[Dictionary] = []
	if _quellen.schiffe.is_valid():
		aus.assign(_quellen.schiffe.call())
	return aus


## Preis und Fehlbetrag der Kaufarten Linie, Kai und Region ([member Quellen.kaufarten]); leer ohne Quelle.
func kaufarten() -> Dictionary:
	return _quellen.kaufarten.call() if _quellen.kaufarten.is_valid() else {}


## Listeneintrag der Schiffsklasse [param klasse]: Hafenwahl „ein Hafen“ mit allen erschlossenen Häfen (IV-5), auch wenn
## die Kasse den Preis nicht deckt (IV-2; der Streifen sperrt dann „Kaufen“). Kam das Blatt mit dem Verweis „Schiff
## kaufen“ von einem Brennpunkt mit Hafen, ist der Hafen bekannt und der Streifen öffnet direkt (Regel 19). Liefert false
## ohne Daten.
func schiff_tippen(klasse: int) -> bool:
	if _schiff_hafen != 0:
		return _kauf_oeffnen(_quellen.schiff_kommando.call(_schiff_hafen, klasse))
	return _schiff_hafen_waehlen(klasse)


func _schiff_hafen_waehlen(klasse: int) -> bool:
	var e: Dictionary = eintraege()
	if e.is_empty():
		return false
	_klasse = klasse
	_ein_hafen_beginnen(e["waehlbar"], PackedInt64Array())
	return true


## Eintrag „Hafen: … · ändern ›“ im Streifen eines Schiffskaufs: schließt den Streifen ohne Kauf und öffnet die Hafenwahl.
func hafen_aendern() -> void:
	var st: Bestaetigungsstreifen = _streifen
	if st == null or st.kommando == null or st.kommando.art != InvestitionenKauf.ART_SCHIFF_KAUFEN or not st.abbrechen():
		return
	_schiff_hafen_waehlen(int(st.kommando.nutzdaten[InvestitionenKauf.NUTZ_KLASSE]))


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


## Öffnet das Blatt als Ebene 2 (aus Kontor oder Verweis), ohne Verweise.
func oeffnen() -> void:
	_gekauft = null
	_verweise = []
	_verweis_hafen = 0
	_schiff_hafen = 0
	_wurzel.ebene_aufsetzen.call(_sheet)


## Verweis-Knopf des Brennpunkt-Sheets (Regel 8, Formel `bedien_h`) mit den Kennungen [param arten]
## ([BrennpunktKatalog], `VERWEIS_*`) und dem Hafen [param hafen] des Brennpunkts (0 ohne Hafen): Ein Verweis führt
## direkt zu seinem Kauf, mehrere zeigen die Liste mit den Verweisen oben. „Schiff kaufen“ allein zeigt die Liste, weil
## der Verweis keine Schiffsklasse nennt; der Hafen des Brennpunkts gilt dann als bekannt.
func verweise_oeffnen(arten: Array[StringName], hafen: int) -> void:
	oeffnen()
	_verweis_hafen = hafen
	if arten.has(BrennpunktKatalog.VERWEIS_SCHIFF_KAUFEN):
		_schiff_hafen = hafen
	if arten.size() == 1 and arten[0] != BrennpunktKatalog.VERWEIS_SCHIFF_KAUFEN:
		verweis_tippen(arten[0])
		return
	_verweise = arten.duplicate()
	geaendert.emit()


## Verweis-Einträge über der Liste (UX `investieren.md`, „Mit Verweisen“), je `art` (Kennung), `name` (leer, wenn ihn der
## Zeichenknoten aus den Texten bildet), `preis` und `fehlt` (Anzeigetexte). „Schiff kaufen“ hat keinen eigenen Eintrag:
## Die Schiffsklassen stehen gleich darunter.
func verweise() -> Array[Dictionary]:
	var aus: Array[Dictionary] = []
	for art: StringName in _verweise:
		match art:
			BrennpunktKatalog.VERWEIS_KAI_BAUEN:
				aus.append({"art": art, "name": "", "fehlt": "",
						"preis": String(_quellen.kai_preis.call()) if _quellen.kai_preis.is_valid() else ""})
			BrennpunktKatalog.VERWEIS_DIREKTE_LINIE:
				aus.append({"art": art, "name": "", "preis": linie_preis(), "fehlt": ""})
			BrennpunktKatalog.VERWEIS_GROESSERE_KLASSE:
				var s: Dictionary = _groesste_klasse()
				if not s.is_empty():
					aus.append({"art": art, "name": s["name"], "preis": s["preis"], "fehlt": s["fehlt"]})
	return aus


## Hafen des Brennpunkts, aus dem das Blatt kam; 0 ohne.
func verweis_hafen() -> int:
	return _verweis_hafen


## Tipp auf den Verweis [param art]: „Kai bauen“ und „Größere Klasse“ öffnen den Streifen für den Hafen des Brennpunkts,
## „Direkte Linie planen“ öffnet Linie anlegen mit ihm als erstem Hafen. Liefert false, wenn der Schritt nicht steht.
func verweis_tippen(art: StringName) -> bool:
	match art:
		BrennpunktKatalog.VERWEIS_KAI_BAUEN:
			return _kauf_oeffnen(_quellen.kai_kommando.call(_verweis_hafen))
		BrennpunktKatalog.VERWEIS_GROESSERE_KLASSE:
			var s: Dictionary = _groesste_klasse()
			return not s.is_empty() and _kauf_oeffnen(_quellen.schiff_kommando.call(_verweis_hafen, int(s["klasse"])))
		BrennpunktKatalog.VERWEIS_DIREKTE_LINIE:
			var e: Dictionary = eintraege()
			if e.is_empty():
				return false
			linie_anlegen(e["waehlbar"], e["nicht_erschlossen"], PackedInt64Array([_verweis_hafen]), e["haefen_min"],
					e["haefen_max"])
			return true
	return false


# „Größere Klasse“ ist der Hochseefrachter (Regel 8), die letzte der nach Größe geordneten Schiffsklassen; leer ohne.
func _groesste_klasse() -> Dictionary:
	var alle: Array[Dictionary] = schiffe()
	return {} if alle.is_empty() else alle.back()


## „Neue Linie“: Linie anlegen mit der Hafenwahl „Wählen“ (Regel 19). [param start] ist die Startfolge.
func linie_anlegen(waehlbar: PackedInt64Array, nicht_erschlossen: PackedInt64Array, start: PackedInt64Array,
		haefen_min: int, haefen_max: int) -> void:
	_gekauft = null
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
	_klasse = KEINE_KLASSE
	_ein_hafen_beginnen(waehlbar, hohl)


func _ein_hafen_beginnen(waehlbar: PackedInt64Array, hohl: PackedInt64Array) -> void:
	_gekauft = null
	_satz = ""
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
## Streifen des Kai- oder Schiffskaufs für den gewählten Hafen. Liefert true, wenn der nächste Schritt steht.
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
	if _klasse != KEINE_KLASSE:
		return _kauf_oeffnen(_quellen.schiff_kommando.call(hafen, _klasse))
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


## Name der gekauften Schiffsklasse in „Nach dem Schiffskauf“; leer ohne Kauf.
func gekauft_klasse() -> String:
	for e: Dictionary in schiffe():
		if _kauf != null and int(e["klasse"]) == int(_kauf.nutzdaten[InvestitionenKauf.NUTZ_KLASSE]):
			return String(e["name"])
	return ""


## Hafen, in dem das gekaufte Schiff liegt; 0 ohne Kauf.
func gekauft_hafen() -> int:
	return int(_kauf.nutzdaten[InvestitionenKauf.NUTZ_HAFEN]) if _kauf != null else 0


## Eigene Linien in „Nach dem Schiffskauf“ ([member Quellen.linien]); leer ohne Kauf, Quelle oder eigene Linie.
func linien() -> Array[Dictionary]:
	var aus: Array[Dictionary] = []
	if _kauf != null and _quellen.linien.is_valid():
		aus.assign(_quellen.linien.call(gekauft_hafen()))
	return aus


## Gewählte Linie in „Nach dem Schiffskauf“; [constant KEINE_LINIE] ohne Wahl. Bleibt nach dem Setzen stehen.
func linie_gewaehlt() -> int:
	return _linie


## Schiffszahl der gewählten Linie bei der Wahl; gesetzt wird eins mehr.
func linie_schiffe() -> int:
	return _linie_schiffe


## Wahr, sobald `schiffszahl_setzen` angenommen ist (Zustand „Gesetzt“, IZ2 A).
func gesetzt() -> bool:
	return _gesetzt


## Tipp auf die eigene Linie [param linie] zur Zeit [param jetzt_ms]: wählt für sie ein Schiff mehr, ein zweiter Tipp hebt
## die Wahl auf. Die Wahl geht als genau ein Kandidat an die Prognose (Regel 14) und als Linienfilter an die Karte. Sendet
## nie. Liefert false ohne offenes Sheet, nach dem Setzen und solange gesendet wird.
func linie_tippen(linie: int, jetzt_ms: int) -> bool:
	var weg: KommandoWeg = _nach_weg()
	if weg == null or _gesetzt or not weg.nimmt_eingabe():
		return false
	if linie == _linie:
		_linie = KEINE_LINIE
		weg.verwerfen()
		_prognose_beginnen()
		_filtern(-1)
		geaendert.emit()
		return true
	var kauf: Kommando = KommandoLog.kopiere_kommando(_kauf)
	kauf.nutzdaten[SchiffeApi.NUTZ_LINIE] = linie
	var z: Dictionary = _quellen.schiffszahl_zu.call(kauf)
	if z.is_empty():
		return false
	weg.zaehler_einrichten(z["aktuell"], z["min"], z["max"], z["kommando_zu"])
	if not weg.zaehler_tippen(1):
		return false
	_linie = linie
	_linie_schiffe = z["aktuell"]
	_gewaehlt_ms = jetzt_ms
	_prognose.waehlen(weg.gewaehltes_kommando())
	_filtern(linie)
	geaendert.emit()
	return true


## Satz am Feld nach einer Ablehnung von `schiffszahl_setzen`; leer ohne. Bis zur nächsten Wahl ist das Setzen gesperrt.
func setzen_grund() -> String:
	var weg: KommandoWeg = _nach_weg()
	return weg.knopf_text() if weg != null and weg.kern_live() and not weg.wartet() else ""


## Wahr, wenn „Schiffszahl setzen“ frei ist.
func setzen_frei() -> bool:
	var weg: KommandoWeg = _nach_weg()
	return weg != null and not _gesetzt and weg.knopf() == KommandoWeg.Knopf.FREI and setzen_grund().is_empty()


## Ersatztext von „Schiffszahl setzen“ beim Warten und außerhalb von Live; sonst leer.
func setzen_text() -> String:
	var weg: KommandoWeg = _nach_weg()
	return weg.knopf_text() if weg != null and (weg.wartet() or not weg.kern_live()) else ""


## Wahr, solange „Nach dem Schiffskauf“ Tipps annimmt (nicht beim Warten auf das Journal).
func nach_kauf_nimmt_eingabe() -> bool:
	var weg: KommandoWeg = _nach_weg()
	return weg != null and weg.nimmt_eingabe()


## „Schiffszahl setzen“ zur Zeit [param jetzt_ms]: sendet `schiffszahl_setzen` für die gewählte Linie; null, wenn gesperrt.
func setzen(jetzt_ms: int) -> PruefErgebnis:
	return _nach_weg().bestaetigen(jetzt_ms) if setzen_frei() else null


## Zeile 2 des Felds in „Nach dem Schiffskauf“ aus der Prognose-Sicht [param sicht] mit den Wörtern von [param zeile] zur
## Zeit [param jetzt_ms] (Regeln 14 und 16); leer ohne Wahl, beim Warten und nach dem Setzen.
func prognose_inhalt(sicht: PrognoseLesesicht, zeile: PrognoseZeile, jetzt_ms: int) -> PrognoseZeile.Inhalt:
	var k: Kommando = _offene_wahl()
	if k == null or zeile == null:
		return PrognoseZeile.Inhalt.new()
	return zeile.inhalt(_prognose.kandidat_zu(sicht, k), jetzt_ms - _gewaehlt_ms)


## Gewählte, noch nicht gesetzte Prognose für [method Karte.prognose_wahl] als `[art, kennung, stufe_idx]` (wie
## [method LinienPanel.prognose_wahl]).
func prognose_wahl(sicht: PrognoseLesesicht) -> Array:
	var k: Kommando = _offene_wahl()
	var kandidat: PrognoseLesesicht.Kandidat = _prognose.kandidat_zu(sicht, k) if k != null else null
	if kandidat == null or not kandidat.erreicht:
		return [Karte.WAHL_KEINE, -1, 0]
	return [Karte.WAHL_LINIE, _linie, kandidat.stufe_idx]


## „Später“ und „Fertig“ in „Nach dem Schiffskauf“: schließt das Sheet zur Herkunft, ohne Kommando, und beendet den
## Prognose-Lauf. Ohne Wirkung, solange gesendet wird.
func spaeter() -> void:
	if _nach_kauf == null or not nach_kauf_nimmt_eingabe():
		return
	_nach_kauf_beenden()
	_wurzel.zurueck.call()


## „Neue Linie ›“ in „Nach dem Schiffskauf“ ohne eigene Linie (IZ3 A): zeigt das Blatt wieder, gleich in Linie anlegen.
func neue_linie_nach_kauf() -> void:
	if _nach_kauf == null or not nach_kauf_nimmt_eingabe():
		return
	_nach_kauf_beenden()
	_wurzel.ersetzen.call(_sheet)
	neue_linie_tippen()


## Die Wurzel meldet die offenen Ebenen [param ebenen]: Hat „Nach dem Schiffskauf“ den Stapel verlassen (Griff, Karte),
## enden Prognose-Lauf und Linienfilter.
func stapel_geaendert(ebenen: Array[Sheet]) -> void:
	if _nach_kauf != null and not ebenen.has(_nach_kauf):
		_nach_kauf_beenden()


func _nach_kauf_beenden() -> void:
	_nach_kauf = null
	_kauf = null
	_prognose.schliessen()
	if _linie != KEINE_LINIE:
		_filtern(-1)
	_linie = KEINE_LINIE
	_gesetzt = false


func _nach_weg() -> KommandoWeg:
	return _wurzel.kommando_weg.call(_nach_kauf) if _nach_kauf != null else null


# Kommando der Wahl, solange sie weder gesendet noch gesetzt ist; sonst `null`.
func _offene_wahl() -> Kommando:
	var weg: KommandoWeg = _nach_weg()
	return weg.gewaehltes_kommando() if weg != null and not weg.wartet() else null


func _filtern(linie: int) -> void:
	if _wurzel.linienfilter.is_valid():
		_wurzel.linienfilter.call(linie)


func _prognose_beginnen() -> void:
	var ohne: Array[Kommando] = []
	_prognose.oeffnen(Oberflaeche.NACH_SCHIFFSKAUF, ohne)


## „Gekauft“ nach einem angenommenen Kauf von Kai, Linie oder Region (IZ1 A), bis zur nächsten Wahl: `art` (Kommandoart) und
## die Texte aus [member Quellen.gekauft]; leer ohne.
func gekauft() -> Dictionary:
	if _gekauft == null or not _quellen.gekauft.is_valid():
		return {}
	var aus: Dictionary = _quellen.gekauft.call(_gekauft)
	return aus.merged({"art": _gekauft.art})


func _kauf_oeffnen(kommando: Kommando) -> bool:
	_satz = ""
	_gekauft = null
	if kommando == null:
		return false
	var grund: StringName = _quellen.vorpruefen.call(kommando)
	if grund != VORPRUEFUNG_OK:
		_satz = _quellen.grund_text.call(grund) if _quellen.grund_text.is_valid() else String(grund)
		geaendert.emit()
		return false
	var st: Bestaetigungsstreifen = _streifen_bauen(kommando)
	if st == null:
		return false
	st.neuer_preis = _neuer_preis
	_streifen = st
	_zu_haefen = false
	st.geaendert.connect(_auf_streifen_geaendert.bind(st))
	st.beendet.connect(_auf_streifen_beendet.bind(st))
	_wurzel.streifen_oeffnen.call(st)
	geaendert.emit()
	return true


func _streifen_bauen(kommando: Kommando) -> Bestaetigungsstreifen:
	var st: Bestaetigungsstreifen = _quellen.streifen_zu.call(kommando)
	if st == null:
		return null
	st.kommando = kommando
	if ARTEN_NACHWEIS.has(kommando.art) and _quellen.nachweis.is_valid():
		var n: Dictionary = _quellen.nachweis.call()
		st.nachweis_hinweis = n["warnung"]
		st.nachweis_stand = n["stand"]
	return st


# IV-6: derselbe Kauf mit dem jetzt geltenden Preis; `null` für Arten ohne Preis im Kommando.
func _neuer_preis(alt: Kommando) -> Bestaetigungsstreifen:
	var neu: Kommando = null
	match alt.art:
		Investitionen.ART_KAI_KAUFEN:
			neu = _quellen.kai_kommando.call(int(alt.nutzdaten[Investitionen.NUTZ_HAFEN]))
		Investitionen.ART_LINIE_KAUFEN:
			neu = _quellen.linie_kommando.call(PackedInt64Array(alt.nutzdaten[Investitionen.NUTZ_HAEFEN]),
					int(alt.nutzdaten[Investitionen.NUTZ_STUFE]))
	return _streifen_bauen(neu) if neu != null else null


# Lehnt der Kern den Linienkauf ab, führt der linke Knopf zu den Häfen statt zurück zum Takt (`investieren.md`, Zustand 6).
func _auf_streifen_geaendert(st: Bestaetigungsstreifen) -> void:
	_zu_haefen = _takt and st.gesperrt_mit_grund()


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
	elif folge == Bestaetigungsstreifen.Folge.STREIFEN_ZU and st.kommando != null and ARTEN_GEKAUFT.has(st.kommando.art):
		_gekauft = st.kommando
	geaendert.emit()


func _nach_schiffskauf_oeffnen(kauf: Kommando) -> void:
	_kauf = kauf
	_linie = KEINE_LINIE
	_gesetzt = false
	_nach_kauf = Sheet.new(Oberflaeche.NACH_SCHIFFSKAUF)
	_nach_kauf.ebene_2 = true
	_nach_kauf.n_felder = 1
	_wurzel.ersetzen.call(_nach_kauf)
	var weg: KommandoWeg = _nach_weg()
	if weg != null:
		weg.angenommen.connect(_auf_gesetzt)
		weg.geaendert.connect(geaendert.emit)
	_prognose_beginnen()


func _auf_gesetzt(kommando: Kommando, _ergebnis: PruefErgebnis) -> void:
	_gesetzt = true
	_prognose.bestaetigt(kommando)


func _hafenwahl_beenden() -> void:
	_takt = false
	_stufe = KEINE_STUFE
	_satz = ""
	_hafenwahl.beenden()
	if _sheet.unterablauf == Sheet.UNTERABLAUF_HAFENWAHL:
		_sheet.unterablauf = Sheet.UNTERABLAUF_KEINER
