## Brennpunkt-Sheet der Entscheidungs-Oberfläche (EO Story 008; GDD Entscheidungs-Oberfläche Regel 8, Edge Cases, AC-27;
## Brennpunkte und Maßnahmen AC-36; TR-oberflaeche-002, TR-brennpunkte-009; ADR-0007 §2, ADR-0006 §2).
##
## Verbindet [KommandoWeg] (Prüfen je Snapshot, Wählen, Senden, Warten; Story 005), [PrognoseSteuerung] und
## [PrognoseZeile] (Story 007) zu den Zuständen eines Brennpunkt-Sheets. Reine Logik ohne Knoten: Die Wurzel reicht
## Snapshots, Zeit und Tipps herein und zeichnet, was die Abfragen liefern.
##
## - Sonderlage „Hier klemmt nichts mehr.“: Fehlt der Brennpunkt in einem neuen Snapshot, bleibt das Sheet offen, alle
##   Felder, Verweise und der Primärknopf sind gesperrt und der Prognose-Lauf wird verworfen. Das Sheet ruft die Karte
##   nie; Fokus und Versatz bleiben, bis der Spieler schließt (die Wurzel beendet den Fokus erst beim Schließen des
##   Stapels, Regel 6).
## - Ablauf nach dem Bestätigen: Der Knopf ist ab dem Tipp gesperrt (Druck, ab `sichern_verzug_ms` „Wird gesichert“).
##   Nach der Annahme bleibt das Sheet offen, das Feld trägt „Maßnahme gesetzt“, die Wahl ist aufgehoben und die übrigen
##   Einträge zeigen ab `rechnet_ab_ms` nach dem Tipp „wird gerechnet“, bis die Prognose den selbst gestarteten Lauf
##   liefert. Eine Sicht aus einem Lauf vor dem Bestätigen gilt dann nicht mehr. Bei einer Ablehnung steht der Satz des
##   Kerns am Knopf, die Wahl bleibt.
##
## Ein Brennpunkt gilt in einem Snapshot als vorhanden, wenn ein gemeldeter Eintrag gleiche Art, gleichen Hafen und
## gleiche Linie trägt ([method gleich]).
class_name BrennpunktSheet
extends RefCounted

## Sprachschlüssel „Hier klemmt nichts mehr.“ (GDD Entscheidungs-Oberfläche, Edge Cases).
const S_GELOEST: StringName = &"bm_geloest"
## Textschlüssel des Grunds im gesperrten Feld ohne freies Schiff (K6).
const S_KEIN_SCHIFF: StringName = &"bm_kein_schiff"
## Gründe des Kerns; sie stehen am Primärknopf, jeder andere Grund steht am Feld (GDD Regel 11).
const GRUENDE_KERN: Array[StringName] = [KommandoDienst.GRUND_NICHT_GESICHERT, KommandoDienst.GRUND_WARTET,
		JournalWeg.GRUND_HAENGT, KommandoDienst.GRUND_NICHT_LIVE, KommandoDienst.GRUND_BESITZER_UNGUELTIG,
		KommandoDienst.GRUND_QUELLE_ERSCHOEPFT]

## Eine Maßnahme dieses Sheets ist angenommen; die Wurzel meldet es der Brennpunktliste
## ([method EoBrennpunktliste.massnahme_angenommen]).
signal massnahme_angenommen(kommando: Kommando)
## Der Brennpunkt ist verschwunden; das Sheet zeigt die Sonderlage.
signal geloest_gemeldet
## Zustand hat sich geändert; das Sheet zeichnet neu.
signal geaendert

var _weg: KommandoWeg
var _steuerung: PrognoseSteuerung
var _zeile: PrognoseZeile
var _quelle: Callable
var _texte: Callable

var _brennpunkt: Brennpunkt = null
var _kandidaten: Array[Kommando] = []
var _namen: Callable = Callable()
# Namen der Felder vom Öffnen: „Takt 12 h statt 24 h“ gilt auch, wenn 12 h inzwischen gesetzt ist.
var _feldnamen: Array[String] = []
var _offen: bool = false
var _geloest: bool = false
var _ablehnung: String = ""
var _anforderung_ms: int = 0
var _bestaetigt_ms: int = 0
var _mindest_nummer: int = PrognoseSteuerung.KEINE_NUMMER


## [param weg]: Kommandoweg dieses Sheets. [param steuerung]: Prognose-Steuerung (hält als einzige den [PrognosePort]).
## [param zeile]: Rechnung der Prognose-Zeile. [param quelle]: `func(snapshot: Snapshot) -> BrennpunktListe` liest die
## Liste des Spielers aus einem Snapshot. [param texte]: `func(schluessel: StringName) -> String`.
func _init(weg: KommandoWeg, steuerung: PrognoseSteuerung, zeile: PrognoseZeile, quelle: Callable,
		texte: Callable) -> void:
	_weg = weg
	_steuerung = steuerung
	_zeile = zeile
	_quelle = quelle
	_texte = texte
	_weg.angenommen.connect(_auf_angenommen)
	_weg.abgelehnt.connect(_auf_abgelehnt)
	_weg.geaendert.connect(geaendert.emit)


## Wahr, wenn [param a] und [param b] denselben Brennpunkt bezeichnen (Art, Hafen, Linie).
static func gleich(a: Brennpunkt, b: Brennpunkt) -> bool:
	return a != null and b != null and a.art == b.art and a.hafen == b.hafen and a.linie == b.linie


## Öffnet das Sheet für [param brennpunkt] aus [param snapshot] mit den Maßnahmen-Feldern [param kandidaten] (aus der
## Lesesicht von Brennpunkte und Maßnahmen, in deren Reihenfolge) zur Zeit [param jetzt_ms]: prüft jedes Feld und
## fordert den Prognose-Lauf an (Regel 15).
func oeffnen(snapshot: Snapshot, brennpunkt: Brennpunkt, kandidaten: Array[Kommando], jetzt_ms: int) -> void:
	_brennpunkt = brennpunkt
	_kandidaten = kandidaten.duplicate()
	_feldnamen.clear()
	if _namen.is_valid():
		for k: Kommando in _kandidaten:
			_feldnamen.append(String(_namen.call(k)))
	_offen = true
	_geloest = false
	_ablehnung = ""
	_mindest_nummer = PrognoseSteuerung.KEINE_NUMMER
	_weg.oeffnen(snapshot.snapshot_id, _kandidaten)
	_steuerung.oeffnen(PrognoseSteuerung.QUELLE_BRENNPUNKT, _weg.offene_kandidaten())
	_anforderung_ms = jetzt_ms
	if not _vorhanden(snapshot):
		_geloest_setzen()
	geaendert.emit()


## Neuer [param snapshot] zur Zeit [param jetzt_ms]. Fehlt der Brennpunkt, gilt die Sonderlage; sonst prüft der Weg bei
## neuer Snapshot-ID neu und die Steuerung fordert bei geänderter Kandidatenliste einen neuen Lauf an.
func snapshot(snapshot: Snapshot, jetzt_ms: int) -> void:
	if not _offen or _geloest:
		return
	if not _vorhanden(snapshot):
		_geloest_setzen()
		geaendert.emit()
		return
	_weg.snapshot(snapshot.snapshot_id)
	var vorher: int = _steuerung.anforderungsnummer()
	_steuerung.snapshot(_weg.offene_kandidaten())
	if _steuerung.anforderungsnummer() != vorher:
		_anforderung_ms = jetzt_ms


## Tipp auf Feld [param index]; ohne Wirkung in der Sonderlage. Liefert true, wenn sich die Wahl geändert hat.
func tippen(index: int) -> bool:
	if _geloest or not _offen:
		return false
	var geaendert_hat: bool = _weg.tippen(index)
	if geaendert_hat:
		_ablehnung = ""
	return geaendert_hat


## Tipp auf den Primärknopf zur Zeit [param jetzt_ms]; null, wenn der Knopf gesperrt ist.
func bestaetigen(jetzt_ms: int) -> PruefErgebnis:
	if knopf() != KommandoWeg.Knopf.FREI:
		return null
	_bestaetigt_ms = jetzt_ms
	_ablehnung = ""
	return _weg.bestaetigen(jetzt_ms)


## Zeit [param jetzt_ms] für „Wird gesichert“ (reicht an [method KommandoWeg.aktualisieren]).
func aktualisieren(jetzt_ms: int) -> void:
	_weg.aktualisieren(jetzt_ms)


## Der Spieler schließt das Sheet: Der Lauf wird verworfen (falls noch nicht geschehen).
func schliessen() -> void:
	if not _offen:
		return
	_offen = false
	_steuerung.schliessen()
	geaendert.emit()


## Wahr, solange das Sheet offen ist (auch in der Sonderlage).
func offen() -> bool:
	return _offen


## Wahr in der Sonderlage „Hier klemmt nichts mehr.“.
func geloest() -> bool:
	return _geloest


## Satz der Sonderlage; leer, solange der Brennpunkt besteht.
func hinweis_text() -> String:
	return String(_texte.call(S_GELOEST)) if _geloest else ""


## Der Brennpunkt dieses Sheets.
func brennpunkt() -> Brennpunkt:
	return _brennpunkt


## Zahl der Maßnahmen-Felder.
func feld_zahl() -> int:
	return _kandidaten.size()


## Wahr, wenn Feld [param index] gesperrt ist (Sonderlage oder Ablehnung bei der Prüfung).
func feld_gesperrt(index: int) -> bool:
	return _geloest or _weg.feld_gesperrt(index)


## Satz am Feld [param index] (Grund der Sperre oder „Maßnahme gesetzt“, siehe [method KommandoWeg.feld_text]).
func feld_text(index: int) -> String:
	if not _weg.feld_gesetzt(index) and _weg.feld_grund(index) == BrennpunktKatalog.GRUND_ZU_WENIG_SCHIFFE:
		return String(_texte.call(S_KEIN_SCHIFF))
	return _weg.feld_text(index)


## Grund, aus dem das besitzende System die gewählte Maßnahme in Feld [param index] zuletzt abgelehnt hat (UX
## `brennpunkt.md`, Zustand 5); leer ohne Ablehnung oder ohne Wahl dieses Felds. Gründe des Kerns stehen am Knopf.
func ablehnung(index: int) -> String:
	return _ablehnung if _weg.gewaehlt(index) else ""


## Die gewählte Maßnahme; `null` ohne Wahl und in der Sonderlage.
func gewaehltes_kommando() -> Kommando:
	return null if _geloest else _weg.gewaehltes_kommando()


## Wahr, solange der Kern in Live ist (Primärknopf nicht wegen „Netz holt auf“ gesperrt).
func kern_live() -> bool:
	return _weg.kern_live()


## Setzt die Quelle der Feldnamen: [param quelle] ist `func(kandidat: Kommando) -> String` (Zeile 1 des Felds, GDD
## Brennpunkte und Maßnahmen, UI-Texte „Maßnahme …“). Ohne gültige Quelle bleiben die Namen leer.
func namen_setzen(quelle: Callable) -> void:
	_namen = quelle


## Name der Maßnahme in Feld [param index] (Zeile 1), wie er beim Öffnen galt; "" ohne Namensquelle oder außerhalb der Felder.
func feld_name(index: int) -> String:
	return _feldnamen[index] if index >= 0 and index < _feldnamen.size() else ""


## Wahr, wenn Feld [param index] „Maßnahme gesetzt“ trägt.
func feld_gesetzt(index: int) -> bool:
	return _weg.feld_gesetzt(index)


## Wahr, wenn Feld [param index] gewählt ist.
func gewaehlt(index: int) -> bool:
	return _weg.gewaehlt(index)


## Wahr, wenn die Verweise (Investitionen, „Hafen ansehen“) gesperrt sind: in der Sonderlage und beim Warten.
func verweise_gesperrt() -> bool:
	return _geloest or not _weg.nimmt_eingabe()


## Zustand des Primärknopfs; in der Sonderlage immer gesperrt.
func knopf() -> KommandoWeg.Knopf:
	if _geloest:
		return KommandoWeg.Knopf.GESPERRT
	return _weg.knopf()


## Text am Primärknopf ([method KommandoWeg.knopf_text]); leer in der Sonderlage.
func knopf_text() -> String:
	return "" if _geloest or _ablehnung != "" and _weg.kern_live() and not _weg.wartet() else _weg.knopf_text()


## Zeile 2 des Felds [param index] aus der Prognose-Sicht [param sicht] zur Zeit [param jetzt_ms]. Leer in der
## Sonderlage (verworfener Lauf wird nicht angezeigt), an gesperrten und an gesetzten Feldern. Nach dem Bestätigen
## gilt nur eine Sicht aus dem danach gestarteten Lauf; bis dahin steht ab `rechnet_ab_ms` „wird gerechnet“.
func prognose_inhalt(index: int, sicht: PrognoseLesesicht, jetzt_ms: int) -> PrognoseZeile.Inhalt:
	if _geloest or not _offen or index < 0 or index >= _kandidaten.size() or _weg.feld_gesperrt(index) \
			or _weg.feld_gesetzt(index):
		return PrognoseZeile.Inhalt.new()
	var kandidat: PrognoseLesesicht.Kandidat = null
	if sicht != null and sicht.anforderungsnummer >= _mindest_nummer:
		kandidat = _steuerung.kandidat_zu(sicht, _kandidaten[index])
	return _zeile.inhalt(kandidat, jetzt_ms - _anforderung_ms)


## Gewählte, noch nicht bestätigte Prognose für [method Karte.prognose_wahl] als `[art, kennung, stufe_idx]` aus der
## Prognose-Sicht [param sicht]; [param heimathafen] ist die Kennung des Heimathafens (Grundsatz-Bogen). Zuordnung wie
## die Karte ihre Bahnen zieht: `grundsatz_setzen` ergibt [constant Karte.WAHL_HAFEN] mit dem Heimathafen, ein Kommando
## mit Linie in den Nutzdaten (Takt, Schiffszahl) [constant Karte.WAHL_LINIE] mit der Linie. Ohne Wahl, ohne erreichte
## Stufe des Kandidaten, in der Sonderlage, beim Warten auf das Journal und im geschlossenen Sheet
## `[Karte.WAHL_KEINE, -1, 0]`.
func prognose_wahl(sicht: PrognoseLesesicht, heimathafen: int) -> Array:
	var keine: Array = [Karte.WAHL_KEINE, -1, 0]
	if not _offen or _geloest or _weg.wartet() or sicht == null or sicht.anforderungsnummer < _mindest_nummer:
		return keine
	var kommando: Kommando = _weg.gewaehltes_kommando()
	if kommando == null:
		return keine
	var kandidat: PrognoseLesesicht.Kandidat = _steuerung.kandidat_zu(sicht, kommando)
	if kandidat == null or not kandidat.erreicht:
		return keine
	if kommando.art == EngpassApi.ART_GRUNDSATZ_SETZEN:
		return [Karte.WAHL_HAFEN, heimathafen, kandidat.stufe_idx] if heimathafen > 0 else keine
	var linie: Variant = kommando.nutzdaten.get(LiniennetzApi.NUTZ_LINIE)
	if (linie is int or linie is float) and int(linie) > 0:
		return [Karte.WAHL_LINIE, int(linie), kandidat.stufe_idx]
	return keine


func _vorhanden(snapshot: Snapshot) -> bool:
	var liste: BrennpunktListe = _quelle.call(snapshot)
	if liste == null:
		return false
	for b: Brennpunkt in liste.eintraege:
		if gleich(b, _brennpunkt):
			return true
	return false


func _geloest_setzen() -> void:
	_geloest = true
	_steuerung.schliessen()
	geloest_gemeldet.emit()


func _auf_angenommen(kommando: Kommando, _ergebnis: PruefErgebnis) -> void:
	_steuerung.bestaetigt(kommando)
	_mindest_nummer = _steuerung.anforderungsnummer() + 1
	_anforderung_ms = _bestaetigt_ms
	massnahme_angenommen.emit(kommando)


# Grund des besitzenden Systems: Er steht im Feld statt am Knopf und bleibt bis zur nächsten Wahl oder Bestätigung.
# `zu_wenig_schiffe` heißt hier wie am gesperrten Feld „Kein freies Schiff“.
func _auf_abgelehnt(_kommando: Kommando, ergebnis: PruefErgebnis) -> void:
	if ergebnis.grund == BrennpunktKatalog.GRUND_ZU_WENIG_SCHIFFE:
		_ablehnung = String(_texte.call(S_KEIN_SCHIFF))
		return
	_ablehnung = "" if ergebnis.grund in GRUENDE_KERN else _weg.knopf_text()
