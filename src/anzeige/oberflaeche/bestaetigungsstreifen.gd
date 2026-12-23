## Bestätigungsstreifen, Nachweis-Hinweis und Folgen nach der Annahme (EO Story 009; GDD Entscheidungs-Oberfläche Regeln 5,
## 7, 10, 11, Edge Cases Z1, KZ1 bis KZ4; ADR-0007 §1, §2; ADR-0006 §3; TR-oberflaeche-006, TR-nachweis-017).
##
## Der Streifen ist Darstellungszustand des offenen Sheets, keine Stapel-Ebene: [method oeffnen] ersetzt Listenbereich und
## Felder des Sheets ([method Sheet.streifen_oeffnen]) und verwirft dessen Wahl (Z3); „Abbrechen“ ([method abbrechen])
## zeigt das Sheet wieder wie vorher, ohne die verworfene Wahl. Seinen Inhalt (Zeilen, Eintrag, Knopftexte, Kommando)
## liefert das besitzende System; der Streifen hält keine Spielwerte. Gesendet wird über den [KommandoWeg] des Sheets,
## nur mit dem Ausführen-Knopf. Der Nachweis-Hinweis steht als Zeile im Text vor der Schlusszeile; er sperrt nichts.
##
## Die statischen Funktionen gelten für jedes Sheet: Nachweis-Hinweis aus der Lesesicht, Folge nach der Annahme je
## Herkunft, Wahl verwerfen, Reiterwechsel (KZ3) und Abrechnungsbogen der Folge (KZ4).
class_name Bestaetigungsstreifen
extends RefCounted

## Folge nach einem angenommenen Kommando (Regel 11, Edge Cases).
enum Folge {
	## Sheet bleibt offen wie es ist (Regel 11).
	BLEIBT,
	## Der Streifen schließt, das Sheet bleibt offen (Kauf im Streifen).
	STREIFEN_ZU,
	## Der ganze Stapel schließt (`linie_aufloesen`, Z1).
	STAPEL_SCHLIESSEN,
	## Das Sheet schließt zur Herkunft (Kredit und Tilgen, KZ1).
	ZUR_HERKUNFT,
}

## Darstellung des Ausführen-Knopfs (Art Bible: destruktive Aktionen ohne Zinnober).
enum Stil {
	## Primärknopf.
	PRIMAER,
	## Umriss-Knopf ohne Zinnober (Auflösen, Neue Welt, Ersetzen).
	UMRISS,
}

## Ablehnung, nach der der Streifen den neuen Preis zeigt und frei bleibt.
const GRUND_PREIS_ABWEICHEND: StringName = &"preis_abweichend"
## Kommandoart: Linie auflösen.
const ART_LINIE_AUFLOESEN: StringName = &"linie_aufloesen"
## Kommandoart: Kredit aufnehmen.
const ART_KREDIT_AUFNEHMEN: StringName = &"kredit_aufnehmen"
## Kommandoart: Kredit tilgen.
const ART_KREDIT_TILGEN: StringName = &"kredit_tilgen"
## Rückfrage „Neue Welt“ (Spielstand, kein Kernkommando).
const ART_NEUE_WELT: StringName = &"neue_welt"
## Rückfrage „Ersetzen“ beim Import (Spielstand, kein Kernkommando).
const ART_ERSETZEN: StringName = &"ersetzen"
## Arten mit Umriss-Knopf ohne Zinnober (Regel 7).
const ARTEN_UMRISS: Array[StringName] = [ART_LINIE_AUFLOESEN, ART_NEUE_WELT, ART_ERSETZEN]
## Arten, nach deren Annahme der Stapel schließt (Z1).
const ARTEN_STAPEL_SCHLIESSEN: Array[StringName] = [ART_LINIE_AUFLOESEN]
## Arten, nach deren Annahme das Sheet zur Herkunft schließt (KZ1).
const ARTEN_ZUR_HERKUNFT: Array[StringName] = [ART_KREDIT_AUFNEHMEN, ART_KREDIT_TILGEN]
## Wert für [method Karte.linienfilter], der den Linienfilter beendet (Karte).
const LINIENFILTER_ENDE: int = -1

## Der Streifen hat sich geändert (Knopf, Grund); das Sheet zeichnet neu.
signal geaendert
## Der Streifen ist beendet: [param folge] nach einer Annahme, sonst [constant Folge.BLEIBT] nach „Abbrechen“.
signal beendet(folge: Folge)

## Art der Rückfrage (Kommandoart oder [constant ART_NEUE_WELT], [constant ART_ERSETZEN]).
var art: StringName = &""
## Kommando, das „Ausführen“ sendet; null bei Rückfragen ohne Kernkommando (dann ruft [member ausfuehren_ruf]).
var kommando: Kommando = null
## Ruf für Rückfragen ohne Kernkommando (`func() -> void`), etwa Neue Welt.
var ausfuehren_ruf: Callable = Callable()
## Zeilen des besitzenden Systems vor dem Nachweis-Hinweis (etwa Preis, Kasse danach).
var zeilen: PackedStringArray = PackedStringArray()
## Schlusszeile nach dem Nachweis-Hinweis (etwa „nicht rückbaubar“); leer ohne.
var schluss_zeile: String = ""
## Nachweis-Hinweis (N18) aus [method nachweis_zeile]; leer ohne.
var nachweis_hinweis: String = ""
## Nachweis-Zeile „Nachweis: ja“ oder „Ohne eigenen Nachweis“ unter dem Hinweis (UR8); leer bei Käufen ohne Eingriffs-ID.
var nachweis_stand: String = ""
## `func(kommando: Kommando) -> Bestaetigungsstreifen`: Streifen mit neuem Preis nach einer Ablehnung mit
## [constant GRUND_PREIS_ABWEICHEND] (`investieren.md` IV-6), dessen Kommando und Zeilen dieser übernimmt; `null` ohne.
## Ungültig: die Ablehnung sperrt den Knopf wie jede andere.
var neuer_preis: Callable = Callable()
## Höhe einer Lesezeile des Streifentexts.
var lesezeile_h: float = 0.0
## Text des Eintrags über dem Streifen (etwa „Hafen: Rotterdam · ändern ›“); leer ohne.
var eintrag_text: String = ""
## Höhe des Eintrags über dem Streifen (`liste_min`, Regel 7).
var eintrag_h: float = 0.0
## Text des Ausführen-Knopfs (Text des besitzenden Systems, etwa „Kaufen“).
var ausfuehren_text: String = ""
## Text des linken Knopfs („Abbrechen“).
var abbrechen_text: String = ""
## `func() -> String`: Satz, solange der Kauf schon vor dem Senden nicht geht (Kasse deckt den Preis nicht, `investieren.md`
## IV-2); sperrt den Ausführen-Knopf und steht als Grund. Leer oder ungültig: keine Sperre.
var sperre_satz: Callable = Callable()
## `func(grund: StringName, kommando: Kommando) -> String`: Satz des besitzenden Systems zu einer Ablehnung, der Angaben des
## Kommandos braucht (Zahl der Kais). Leer oder ungültig: der Satz des Kommandowegs.
var ablehnung_satz: Callable = Callable()
## Meldet die geänderte Sheet-Höhe (`func() -> void`); die Wurzel reicht dann `sheet_oben` an die Karte (Regel 20,
## TR-oberflaeche-006). Ohne gültigen Callable meldet der Streifen nichts.
var hoehe_gemeldet: Callable = Callable()

var _sheet: Sheet = null
var _weg: KommandoWeg = null
var _grund: String = ""
# Der Grund steht nur als Satz da und sperrt nicht (neuer Preis übernommen).
var _grund_sperrt: bool = true


## Öffnet den Streifen in [param sheet] mit dem Kommandoweg [param weg] des Sheets: verwirft eine bestehende Wahl (Z3) und
## ersetzt Listenbereich und Felder. Der Stapel bleibt unverändert.
func oeffnen(sheet: Sheet, weg: KommandoWeg) -> void:
	_sheet = sheet
	_weg = weg
	_grund = ""
	if _weg != null:
		wahl_verwerfen(_weg)
		if not _weg.angenommen.is_connected(_auf_angenommen):
			_weg.angenommen.connect(_auf_angenommen)
			_weg.abgelehnt.connect(_auf_abgelehnt)
			_weg.geaendert.connect(geaendert.emit)
	_sheet.streifen_oeffnen(self)
	_hoehe_melden()
	geaendert.emit()


## „Abbrechen“ (oder „‹ Zurück“ im Streifen): schließt nur den Streifen, ohne Kauf. Wirkt nicht, solange gesendet wird.
func abbrechen() -> bool:
	if _sheet == null or (_weg != null and _weg.wartet()):
		return false
	_schliessen()
	beendet.emit(Folge.BLEIBT)
	return true


## Tipp auf Ausführen zur Zeit [param jetzt_ms]: sendet [member kommando] über den Kommandoweg (ohne Kommando ruft er
## [member ausfuehren_ruf] und beendet den Streifen). Kein weiterer Tipp nötig, auch mit Nachweis-Hinweis. Liefert das
## Ergebnis des Sendens oder null, wenn der Knopf nicht frei ist.
func ausfuehren(jetzt_ms: int) -> PruefErgebnis:
	if knopf() != KommandoWeg.Knopf.FREI:
		return null
	if kommando == null:
		if ausfuehren_ruf.is_valid():
			ausfuehren_ruf.call()
		_schliessen()
		beendet.emit(Folge.STREIFEN_ZU)
		return null
	return _weg.senden(kommando, jetzt_ms)


## Zustand des Ausführen-Knopfs: Druck und „Wird gesichert“ vom Kommandoweg, gesperrt nach einer Ablehnung und, bei einem
## Kernkommando, außerhalb von Live oder unter einer Eingabesperre (Regeln 11 und 12), sonst frei.
func knopf() -> KommandoWeg.Knopf:
	if _sheet == null:
		return KommandoWeg.Knopf.GESPERRT
	if _weg != null and _weg.wartet():
		return _weg.knopf()
	if gesperrt_mit_grund() or (kommando != null and _weg != null and not _weg.senden_frei()):
		return KommandoWeg.Knopf.GESPERRT
	return KommandoWeg.Knopf.FREI


## Text des Ausführen-Knopfs: beim Warten „Wird gesichert“, bei einem Kernkommando außerhalb von Live „Netz holt auf“,
## sonst [member ausfuehren_text]. Der Grund einer Ablehnung steht in [method grund], nicht am Knopf.
func knopf_text() -> String:
	if kommando != null and _weg != null and (_weg.wartet() or not _weg.kern_live()):
		var ersatz: String = _weg.knopf_text()
		if not ersatz.is_empty():
			return ersatz
	return ausfuehren_text


## Darstellung des Ausführen-Knopfs: Umriss ohne Zinnober bei Auflösen, Neue Welt und Ersetzen (Regel 7).
func stil() -> Stil:
	return Stil.UMRISS if ARTEN_UMRISS.has(art) else Stil.PRIMAER


## Grund des besitzenden Systems nach einer Ablehnung (Edge Case Kasse geändert), sonst der Satz aus
## [member sperre_satz]; leer ohne.
func grund() -> String:
	if _grund.is_empty() and sperre_satz.is_valid():
		return String(sperre_satz.call())
	return _grund


## Wahr, wenn [method grund] den Ausführen-Knopf sperrt; nach „Der Preis hat sich geändert.“ steht der Satz ohne Sperre.
func gesperrt_mit_grund() -> bool:
	if _grund.is_empty():
		return not grund().is_empty()
	return _grund_sperrt


## Wahr, wenn über dem Streifen ein Eintrag steht.
func hat_eintrag() -> bool:
	return not eintrag_text.is_empty()


## Zeilen des Streifentexts in Reihenfolge: [member zeilen], Nachweis-Hinweis, [member nachweis_stand] (falls gesetzt),
## [member schluss_zeile].
func text_zeilen() -> PackedStringArray:
	var aus: PackedStringArray = zeilen.duplicate()
	if not nachweis_hinweis.is_empty():
		aus.append(nachweis_hinweis)
	if not nachweis_stand.is_empty():
		aus.append(nachweis_stand)
	if not schluss_zeile.is_empty():
		aus.append(schluss_zeile)
	return aus


## Höhen der Zeilen aus [method text_zeilen] als Lesezeilen des Kopfs.
func zeilen_hoehen() -> PackedFloat64Array:
	var aus: PackedFloat64Array = PackedFloat64Array()
	for i: int in text_zeilen().size():
		aus.append(lesezeile_h)
	return aus


## Nachweis-Hinweis aus der Lesesicht [param ls]: liest `verdraengt_bei_naechstem_eingriff` und liefert mit
## [param hinweis_zu] (`func(beginn_s: int) -> String`, im Spiel der Satz des Nachweises mit Wochentag und Uhrzeit) den
## Hinweis; leer, wenn die Lesesicht nichts meldet (TR-nachweis-017).
static func nachweis_zeile(ls: LesesichtPort, hinweis_zu: Callable) -> String:
	if ls == null or not hinweis_zu.is_valid():
		return ""
	var beginn: int = ls.verdraengt_bei_naechstem_eingriff()
	if beginn < 0:
		return ""
	return hinweis_zu.call(beginn) as String


## Nachweis-Hinweis im Kopf eines Sheets mit Primärknopf: [param zeile], sobald in [param weg] eine Wahl besteht, sonst
## leer (Regel 10).
static func kopf_hinweis(weg: KommandoWeg, zeile: String) -> String:
	return zeile if weg != null and weg.wahl() != KommandoWeg.KEINE_WAHL else ""


## Folge nach der Annahme eines Kommandos der Art [param kommando_art]; [param im_streifen]: im Bestätigungsstreifen
## bestätigt (Regel 11, Edge Cases Z1, KZ1).
static func folge_zu(kommando_art: StringName, im_streifen: bool) -> Folge:
	if ARTEN_STAPEL_SCHLIESSEN.has(kommando_art):
		return Folge.STAPEL_SCHLIESSEN
	if ARTEN_ZUR_HERKUNFT.has(kommando_art):
		return Folge.ZUR_HERKUNFT
	return Folge.STREIFEN_ZU if im_streifen else Folge.BLEIBT


## Wendet [param folge] an: Stapel schließen samt Ende des Linienfilters an [param karte] (Z1) oder zurück zur Herkunft
## (KZ1). [param schliessen] und [param zurueck] (`func() -> void`) sind die Methoden der Wurzel
## ([method Oberflaeche.schliessen], [method Oberflaeche.zurueck]), damit Oberkante, Leiste und Wechsel gemeldet werden
## (Regel 20). Liefert true, wenn sich der Stapel geändert hat.
static func folge_anwenden(folge: Folge, schliessen: Callable, zurueck: Callable, karte: Karte) -> bool:
	match folge:
		Folge.STAPEL_SCHLIESSEN:
			if karte != null:
				karte.linienfilter(LINIENFILTER_ENDE)
			schliessen.call()
			return true
		Folge.ZUR_HERKUNFT:
			zurueck.call()
			return true
	return false


## Verwirft die Wahl in [param weg] über dessen öffentliche Tipps (Feld: zweiter Tipp; Zähler: Ziel zurück auf die aktuelle
## Zahl). Liefert true, wenn danach keine Wahl besteht.
static func wahl_verwerfen(weg: KommandoWeg) -> bool:
	if weg.wahl() >= 0:
		weg.tippen(weg.wahl())
	elif weg.wahl() == KommandoWeg.WAHL_ZAEHLER:
		while weg.wahl() == KommandoWeg.WAHL_ZAEHLER and weg.zaehler_tippen(-1):
			pass
		while weg.wahl() == KommandoWeg.WAHL_ZAEHLER and weg.zaehler_tippen(1):
			pass
	return weg.wahl() == KommandoWeg.KEINE_WAHL


## Reiterwechsel im Grundsätze-Blatt (KZ3): verwirft die Wahl in [param weg] und setzt den Reiter [param index];
## `daumen_oben` bleibt, weil der Daumenbereich nach dem Reiter mit den meisten Wahlen gerechnet ist (Regel 1).
static func reiter_wechseln(sheet: Sheet, weg: KommandoWeg, index: int) -> void:
	if index < 0 or index >= sheet.reiter or index == sheet.reiter_aktiv:
		return
	if weg != null:
		wahl_verwerfen(weg)
	sheet.reiter_aktiv = index


## Nächster Schritt nach dem Abrechnungsbogen der Folge, gleich ob „Weiter“, Griff oder Systemgeste (Regel 18, KZ4):
## die Brennpunktliste bei [param offene_brennpunkte] > 0, sonst Ruhe ([constant Oberflaeche.KEINE]).
static func nach_bogen(offene_brennpunkte: int) -> StringName:
	return Oberflaeche.BRENNPUNKTLISTE if offene_brennpunkte > 0 else Oberflaeche.KEINE


func _auf_angenommen(k: Kommando, _ergebnis: PruefErgebnis) -> void:
	if k != kommando or _sheet == null:
		return
	var folge: Folge = folge_zu(art, true)
	_schliessen()
	beendet.emit(folge)


func _auf_abgelehnt(k: Kommando, ergebnis: PruefErgebnis) -> void:
	if k != kommando or _sheet == null:
		return
	_grund = String(ablehnung_satz.call(ergebnis.grund, k)) if ablehnung_satz.is_valid() else ""
	if _grund.is_empty():
		_grund = _weg.knopf_text()
	_grund_sperrt = not (ergebnis.grund == GRUND_PREIS_ABWEICHEND and _preis_uebernehmen())
	geaendert.emit()


# Übernimmt Kommando und Zeilen mit dem neuen Preis aus [member neuer_preis]; falsch, wenn es keinen gibt.
func _preis_uebernehmen() -> bool:
	var neu: Bestaetigungsstreifen = neuer_preis.call(kommando) if neuer_preis.is_valid() else null
	if neu == null or neu.kommando == null:
		return false
	kommando = neu.kommando
	zeilen = neu.zeilen
	nachweis_hinweis = neu.nachweis_hinweis
	nachweis_stand = neu.nachweis_stand
	schluss_zeile = neu.schluss_zeile
	_hoehe_melden()
	return true


func _schliessen() -> void:
	if _weg != null and _weg.angenommen.is_connected(_auf_angenommen):
		_weg.angenommen.disconnect(_auf_angenommen)
		_weg.abgelehnt.disconnect(_auf_abgelehnt)
		_weg.geaendert.disconnect(geaendert.emit)
	if _sheet != null and _sheet.streifen == self:
		_sheet.streifen_schliessen()
		_hoehe_melden()
	_sheet = null
	_weg = null


func _hoehe_melden() -> void:
	if hoehe_gemeldet.is_valid():
		hoehe_gemeldet.call()
