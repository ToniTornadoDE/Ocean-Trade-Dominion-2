## Darstellungsknoten der Karte (Karte und Netzdarstellung, Story karte/001; ADR-0007 §1 und §2).
##
## Der Host hängt die Karte im Produktionsstart ein und übergibt ihr über [method einrichten] nur lesende Eingaben:
## den [LesesichtPort], die Lage der Plattform, die [NachweisSchliesszeiten], die Quelle von „Bewegung reduzieren“, die
## [KarteSeams], die schmale Schnittstelle [KarteHostPort] und die [KarteWerte]. Die Karte hält nie einen `KommandoPort`, nie
## einen `PrognosePort`, nie den Nachweis und nie das `LesesichtRegister` (Architektur-Scan der Story).
##
## Lesen: Der Host läuft zuerst ([constant Host.HOST_PRIORITAET], die Karte hat die Standardpriorität 0). In jedem
## [method _process] holt die Karte genau einmal [method LesesichtPort.snapshot] und baut daraus ein [KarteBild]; in diesem
## Bild liest sie nur daraus. Die Karte hält nur Darstellungszustand und schreibt nie in den Simulationszustand.
##
## Rufe von EO (17), Zeitraffer (16) und Einstieg (19) sind hier als Methoden angelegt, Meldungen nach außen als Signale
## (TR-karte-008). Die Rümpfe sind leer; die Wirkung kommt in den Stories 010 bis 015, die Parameter legt die Story der
## jeweiligen Wirkung endgültig fest.
class_name Karte
extends Control

## Schlüssel der Lesesicht der Reederei-Identität im Snapshot (ADR-0005 §3).
const SICHT_IDENTITAET: StringName = &"identitaet"
## Schlüssel der Lesesicht von Liniennetz und Takt (Routen).
const SICHT_LINIENNETZ: StringName = &"liniennetz"
## Schlüssel der Lesesicht von Schiffe und Reisen (Rümpfe).
const SICHT_SCHIFFE: StringName = &"schiffe"
## Budget eines Platzwahl-Schritts, bis der Host den Klasse-B-Wert `platzwahl_bild_us` übergibt (Platzhalter ADR-0007).
const PLATZWAHL_BILD_US_RUECKFALL: int = 4000

## Arten des Treffers (Karte Regel 15, Vorrang von oben nach unten). `kerbe`: Kerbe des Nachweises; `brennpunkt`: Hafen oder
## Linie mit Brennpunkt, gemeldet mit Kennung und Ort (`kennungen = [kennung, ort]`, `ort` ist
## [constant BRENNPUNKT_ORT_HAFEN] oder [constant BRENNPUNKT_ORT_LINIE]); `hafen`; `eigene_linie`; `fremde_linie`; `leer`:
## nichts getroffen (System 17 schließt Panel oder Fokus).
const TREFFER_KERBE: StringName = &"kerbe"
const TREFFER_BRENNPUNKT: StringName = &"brennpunkt"
const TREFFER_HAFEN: StringName = &"hafen"
const TREFFER_EIGENE_LINIE: StringName = &"eigene_linie"
const TREFFER_FREMDE_LINIE: StringName = &"fremde_linie"
const TREFFER_LEER: StringName = &"leer"
## Ort eines Brennpunkt-Treffers (zweite Kennung bei `brennpunkt`): Die erste Kennung ist ein Hafen.
const BRENNPUNKT_ORT_HAFEN := 0
## Ort eines Brennpunkt-Treffers (zweite Kennung bei `brennpunkt`): Die erste Kennung ist eine Linie.
const BRENNPUNKT_ORT_LINIE := 1

## Ein Tipp wurde einem Ziel zugeordnet (Story 007): [param art] ist eine der Konstanten `TREFFER_*`. [param kennungen] ist bei
## `leer` leer, bei `kerbe` enthält sie alle getroffenen Einträge (Regel 15), bei `brennpunkt` `[kennung, ort]` (Ort:
## `BRENNPUNKT_ORT_*`), sonst genau ein Element. [param bildpunkt] in dp.
@warning_ignore("unused_signal")
signal treffer(art: StringName, kennungen: PackedInt64Array, bildpunkt: Vector2)
## Zustand des Ausschnitts hat sich geändert: Nahsicht an oder aus und Versatz in dp (Story 010).
@warning_ignore("unused_signal")
signal ausschnitt_zustand(nah: bool, versatz: Vector2)
## Rechtecke der Elemente in Bildschirm-dp, auch für Rumpf und Frachtpunkte (Story 016 und folgende).
@warning_ignore("unused_signal")
signal element_rechtecke(rechtecke: Dictionary)
## Ein Tipp fiel in einen laufenden Zeitraffer (Story 014).
@warning_ignore("unused_signal")
signal tipp_im_lauf()
## Die Einsetz-Folge ist zu Ende (Story 015).
@warning_ignore("unused_signal")
signal einsetz_folge_beendet()

var _lesesicht: LesesichtPort = null
var _lage_quelle: Callable = Callable()
var _bewegung_quelle: Callable = Callable()
var _hausfarbe_quelle: Callable = Callable()
# Wert aus [method bewegung_reduziert_setzen]; `null` bis zum ersten Ruf.
var _bewegung_gesetzt: Variant = null
var _schliesszeiten: NachweisSchliesszeiten = null
var _seams: KarteSeams = null
var _host: KarteHostPort = null
var _werte: KarteWerte = null
var _bild: KarteBild = null
# Gemeldet über [method hinweisband_steht]: Ein Hinweisband von System 17 steht (Regel 14, W3).
var _hinweisband: bool = false
# Höhe der Leiste von System 17 ohne Safe Area in dp, gemeldet über [method leiste_h_setzen]; 0 bis zur Meldung.
var _leiste_h: float = 0.0
# Sichtbarer Inhalt und Bildgröße des zuletzt angeforderten Zeichnens; neu gezeichnet wird nur bei Änderung (Story 009).
var _gezeichnet_signatur: int = 0
# Bewegungstakt und Zähler der Zeichen-Anforderungen (Story 009).
var _takt: KarteTakt = KarteTakt.new()
var _anforderungen: int = 0
# Lief der Wechsel des Ausschnitts schon im Bild davor? Nur dann beendet ihn eine Pause (ein im selben Bild begonnener
# Wechsel, etwa nach einem Tipp aus dem Leerlauf, bleibt).
var _ausschnitt_lief: bool = false
var _gezeichnet_groesse: Vector2 = Vector2(-1.0, -1.0)
# Ausschnitt und Gesten (Story 007); angelegt in [method einrichten].
var _ausschnitt: KarteAusschnitt = null
var _eingabe: KarteEingabe = null
# Leseweg zu den Weltdaten der Darstellung (Hafenlagen, Bögen, Namen); `null`: nur das Meer.
var _weltdaten: KarteWeltdaten = null
# `func(snapshot: Snapshot, schluessel: StringName) -> Lesesicht`; Rückfall, solange der Snapshot keine `sicht` bietet.
var _sicht_quelle: Callable = Callable()
# Letzter Platzwahl-Lauf und sein Geometrie-Schlüssel; neu nur bei geänderter Geometrie (Regel 11, nie je Bild).
var _platzwahl: Platzwahl = null
var _platzwahl_schluessel: int = 0
# Laufender Lauf in Schritten (Story 006), sein Schlüssel, ob der nächste Schritt beim Host angemeldet ist, und der Zähler.
var _lauf: PlatzwahlLauf = null
var _lauf_schluessel: int = 0
var _lauf_angemeldet: bool = false
var _laeufe: int = 0
# Budget eines Schritts in µs (Klasse B, vom Host); Messgerät `func() -> int` in µs.
var _platzwahl_bild_us: int = PLATZWAHL_BILD_US_RUECKFALL
var _messgeraet: Callable = Callable()
# Zeit in ms für Übergänge der Namen; ungültig: `Time.get_ticks_msec`.
var _zeit_ms_quelle: Callable = Callable()
# Platzwahl-Wechsel (AC-38): Platz je Hafen vor dem Wechsel (Versatz in dp vom Kern) und Beginn in ms; -1 ohne Wechsel.
var _namen_vorher: Dictionary[int, Vector2] = {}
# Quellen der Treffer (Story 008): `func(snapshot) -> Dictionary` mit `haefen`/`linien` (PackedInt64Array) und
# `func(snapshot) -> Array[KarteTreffer.Kerbe]`; ungültig heißt: keine.
var _brennpunkte_quelle: Callable = Callable()
var _kerben_quelle: Callable = Callable()
var _wechsel_start_ms: int = -1
# Ausschnitt (Story 010): zuletzt angetippte Referenzlage dieses Besuchs (`null`: keine), Lage zu Beginn eines Wechsels,
# Grundlage des letzten Bildes ohne Auto-Versatz, Kartenfläche und Maßstab des letzten Bildes (Bildmaß-Änderung), Versatz
# der Nahsicht aus der Mitte neu zu rechnen, und Platzwahl-Wechsel ohne Gleiten (nach Bildmaß-Änderung).
var _letzter_tipp_ref: Variant = null
var _wechsel_von: KarteTransform = null
var _basis_letzte: KarteTransform = null
var _flaeche_letzte: Rect2 = Rect2()
var _massstab_letzter: float = 0.0
var _nah_mitte_offen: bool = false
var _ohne_gleiten: bool = false


## Übergibt die Eingaben des Hosts. [param lesesicht] und [param werte] sind Pflicht.
## [param lage_quelle] ist `func() -> PlattformLage` und liefert die jeweils aktuelle Lage (sie wird bei jeder Änderung ersetzt).
## [param bewegung_quelle] ist `func() -> bool` mit dem wirksamen Wert „Bewegung reduzieren“ (EO Regel 24); ungültig heißt
## der Systemwert aus der Lage, bis eine echte Quelle existiert.
## [param hausfarbe_quelle] ist `func(snapshot: Snapshot) -> String` mit `identitaet_lesen().hausfarbe_hex` zu diesem Snapshot.
## Ohne Quelle liest die Karte `snapshot.sicht(&"identitaet")` (Simulationskern-Story 073), danach die Quelle aus
## [method sicht_quelle_setzen]; ohne Sicht gilt der Rückfall Minze.
func einrichten(lesesicht: LesesichtPort, lage_quelle: Callable, schliesszeiten: NachweisSchliesszeiten,
		bewegung_quelle: Callable, seams: KarteSeams, host: KarteHostPort, werte: KarteWerte,
		hausfarbe_quelle: Callable = Callable()) -> void:
	assert(lesesicht != null and werte != null, "Karte braucht LesesichtPort und KarteWerte")
	_lesesicht = lesesicht
	_lage_quelle = lage_quelle
	_schliesszeiten = schliesszeiten
	_bewegung_quelle = bewegung_quelle
	_seams = seams
	_host = host
	_werte = werte
	_hausfarbe_quelle = hausfarbe_quelle
	_ausschnitt = KarteAusschnitt.new()
	_eingabe = KarteEingabe.new(werte, _ausschnitt, kartenflaeche, _nah_massstab)
	_eingabe.tipp.connect(_tipp)
	_eingabe.versatz_geaendert.connect(_versatz_gezogen)


## Setzt den Leseweg zu den Weltdaten der Darstellung (Hafenlagen, Bögen, Namensseite, Namen, Spieler-Kennung). Ohne ihn
## zeichnet die Karte nur das Meer. Der Host baut ihn aus `Darstellung` (Story karte/004 und 005, Verdrahtung).
func weltdaten_setzen(weltdaten: KarteWeltdaten) -> void:
	_weltdaten = weltdaten
	_platzwahl = null
	_lauf = null
	_gezeichnet_signatur = 0


## Setzt die Quelle der Lesesichten `func(snapshot: Snapshot, schluessel: StringName) -> Lesesicht`. Sie gilt nur als
## Rückfall: Liefert `Snapshot.sicht(schluessel)` eine Sicht (Schlüssel aus [method benoetigte_sichten] beim Kern angemeldet),
## liest die Karte diese (ADR-0007 §1).
func sicht_quelle_setzen(quelle: Callable) -> void:
	_sicht_quelle = quelle


## Budget eines Platzwahl-Schritts in µs (Klasse B `platzwahl_bild_us`, ADR-0004 §6); der Host übergibt ihn beim Aufbau.
## Werte unter 1 werden auf 1 gesetzt.
func platzwahl_bild_us_setzen(us: int) -> void:
	_platzwahl_bild_us = maxi(1, us)


## Ersetzt das Messgerät der Platzwahl (`func() -> int` in µs, ungültig: `Time.get_ticks_usec`); Tests speisen feste
## Kosten je Hafen ein.
func platzwahl_messgeraet_setzen(messgeraet: Callable) -> void:
	_messgeraet = messgeraet


## Zahl der begonnenen Platzwahl-Läufe seit dem Aufbau (AC-14).
func platzwahl_laeufe() -> int:
	return _laeufe


## `true`, solange ein Platzwahl-Lauf in Schritten läuft; die Karte zeigt dann das alte Bild.
func platzwahl_laeuft() -> bool:
	return _lauf != null


## Weltdaten der Karte; `null` ohne [method weltdaten_setzen].
func weltdaten() -> KarteWeltdaten:
	return _weltdaten


## Letzter Platzwahl-Lauf; `null` vor dem ersten Lauf oder ohne Weltdaten.
func platzwahl() -> Platzwahl:
	return _platzwahl


# Render-on-Demand (Regel 16, ADR-0007 §5; Story 009): neu gezeichnet wird nur bei neuem Snapshot mit sichtbarer Änderung,
# während eines Übergangs, beim Ziehen, im Bewegungstakt nach `bildrate` oder bei erzwungenem Zeichnen im Messbau. Im Bild
# davor meldet die Karte dem Host, ob sie im nächsten zeichnet; sie erzwingt nie ein Bild.
func _process(delta: float) -> void:
	if _lesesicht == null:
		return
	var delta_ms: float = delta * 1000.0
	var b: KarteBild = _bild_vorlesen()
	if _bild != null and (delta_ms >= _werte.pause_ms or b.snapshot.spielzeit_s < _bild.snapshot.spielzeit_s):
		# Rückkehr nach einer Pause (versteckter Tab: die Schleife stand) oder Sprung zurück: Schlussbild ohne Übergang.
		_uebergaenge_beenden()
	elif _ausschnitt != null and _ausschnitt_lief:
		# Ein Wechsel rückt erst ab dem Bild nach seinem Beginn vor (Story 010).
		_ausschnitt.fortschreiten(int(delta_ms))
	b.transform = _transform_lesen(b)
	if not _platzwahl_fortsetzen(b) and _bild != null:
		# Lauf in Schritten: bis zum Ende alter Snapshot samt alter Platzwahl (Regel 11, AC-44).
		_ankuendigen(delta_ms)
		_ausschnitt_lief = _ausschnitt != null and _ausschnitt.laeuft()
		return
	b.zeichenliste = Zeichenliste.bauen(_elemente_lesen(b), b.transform, b.snapshot_id)
	_bild = b
	var signatur: int = _sichtbare_signatur(b)
	var zeichnen: bool = signatur != _gezeichnet_signatur or size != _gezeichnet_groesse or _uebergang_laeuft() \
			or (_eingabe != null and _eingabe.zieht()) or (_seams != null and _seams.erzwungen())
	if _takt.faellig(delta_ms, _bildrate_milli()):
		zeichnen = true
	if zeichnen:
		_gezeichnet_signatur = signatur
		_gezeichnet_groesse = size
		_zeichnen()
	_ankuendigen(delta_ms)
	_ausschnitt_lief = _ausschnitt != null and _ausschnitt.laeuft()


## Wirksame Ruhe-Bildrate des letzten Bildes in Milli-Bildern je Sekunde (Formel `bildrate`): fahrende Rümpfe in der
## Kartenfläche, eigene mit Heckwelle nur ohne reduzierte Bewegung.
func bildrate_milli() -> int:
	return _bildrate_milli()


## Zahl der Zeichen-Anforderungen (`queue_redraw`) aus [method _process] seit dem Aufbau; für Tests und Messungen.
func zeichen_anforderungen() -> int:
	return _anforderungen


func _zeichnen() -> void:
	_anforderungen += 1
	queue_redraw()


func _bildrate_milli() -> int:
	if _bild == null or _bild.zeichenliste == null:
		return 0
	var eigen: bool = false
	var fremd: bool = false
	var flaeche: Rect2 = _bild.kartenflaeche
	for e: Zeichenliste.Eintrag in _bild.zeichenliste.eintraege():
		if e.form != Zeichenliste.FORM_RUMPF or e.punkte.is_empty():
			continue
		if flaeche.size != Vector2.ZERO and not flaeche.has_point(e.punkte[0]):
			continue
		if e.ebene == Zeichenliste.EBENE_FAHRENDE_EIGENE:
			eigen = true
		elif e.ebene == Zeichenliste.EBENE_FAHRENDE_FREMDE:
			fremd = true
	return KarteTakt.bildrate_milli(eigen, fremd, _bild.bewegung_reduziert, _werte)


func _uebergang_laeuft() -> bool:
	return _wechsel_laeuft() or (_ausschnitt != null and _ausschnitt.laeuft())


func _uebergaenge_beenden() -> void:
	_wechsel_start_ms = -1
	_namen_vorher.clear()
	if _ausschnitt != null and _ausschnitt.laeuft() and _ausschnitt_lief:
		_ausschnitt.ans_ende()


# Meldet dem Host im Bild N, ob die Karte in N+1 zeichnet (Übergang, Ziehen, erzwungen oder fälliger Takt).
func _ankuendigen(delta_ms: float) -> void:
	if _host == null:
		return
	var ja: bool = _uebergang_laeuft() or (_eingabe != null and _eingabe.zieht()) \
			or (_seams != null and _seams.erzwungen()) or _takt.bald(delta_ms, _bildrate_milli())
	_host.zeichnen_angekuendigt(ja)


# Sichtbarer Inhalt der Zeichenliste ohne die Lage fahrender Rümpfe und Heckwellen: Die bewegt nur der Takt.
func _sichtbare_signatur(b: KarteBild) -> int:
	var teile: Array = []
	for e: Zeichenliste.Eintrag in b.zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FAHRENDE_EIGENE or e.ebene == Zeichenliste.EBENE_FAHRENDE_FREMDE:
			teile.append([e.ebene, e.quelle, e.form])
		else:
			teile.append([e.ebene, e.quelle, e.form, e.punkte, e.farbe, e.text, e.groesse])
	return hash(teile)


## Kartenfläche des letzten Bildes in dp (Regel 3; gesperrte Ränder außerhalb, Story 007); leer vor dem ersten Bild.
func kartenflaeche() -> Rect2:
	return _bild.kartenflaeche if _bild != null else Rect2()


# Zeichnet nur aus der Zeichenliste des letzten Bildes (Regel 8); keine Lesesicht, kein Snapshot.
func _draw() -> void:
	if _bild == null or _bild.zeichenliste == null:
		return
	var schrift: Font = get_theme_default_font()
	for e: Zeichenliste.Eintrag in _bild.zeichenliste.eintraege():
		_eintrag_zeichnen(e, schrift)


# Berührungen kommen als `InputEventScreenTouch`/`InputEventScreenDrag` an das `Control` unter dem Finger (ADR-0007 §7);
# die Gesten wertet [KarteEingabe] aus.
func _gui_input(event: InputEvent) -> void:
	if _eingabe != null and _eingabe.verarbeiten(event):
		accept_event()


## Gesten der Karte (Story 007); `null` vor [method einrichten].
func eingabe() -> KarteEingabe:
	return _eingabe


## Ausschnitt der Karte (Übersicht oder Nahsicht, Versatz, laufender Wechsel; Story 007, Wirkung im Bild Story 010);
## `null` vor [method einrichten].
func ausschnitt() -> KarteAusschnitt:
	return _ausschnitt


## Ersetzt die Zeitquelle der Gesten (`func() -> int` in ms, für `tipp_dauer`) und der Übergänge der Namen; Tests laufen
## ohne Wanduhr.
func zeit_quelle_setzen(quelle: Callable) -> void:
	_zeit_ms_quelle = quelle
	if _eingabe != null:
		_eingabe.zeit_quelle_setzen(quelle)


# Ein Tipp der Karte an [param bildpunkt]; ein laufender Wechsel steht schon am Ende. Gemeldet wird genau ein Ziel aus dem
# Bild, in dem der Tipp endet (Story 008); „Tipp im Lauf“ baut Story 014.
func _tipp(bildpunkt: Vector2) -> void:
	if _bild == null:
		return
	var erg: KarteTreffer.Ergebnis = treffer_bewerten(bildpunkt)
	_letzten_tipp_merken(erg, bildpunkt)
	treffer.emit(erg.art, erg.kennungen, bildpunkt)


# Mitte der nächsten Nahsicht (Regel 5): ein Hafen (auch Brennpunkt am Hafen) mit seiner Lage, ein Linienpunkt mit der
# Referenzlage des Tipps; „leer“ ändert nichts.
func _letzten_tipp_merken(erg: KarteTreffer.Ergebnis, bildpunkt: Vector2) -> void:
	if erg.art == TREFFER_LEER or erg.kennungen.is_empty():
		return
	var hafen: bool = erg.art == TREFFER_HAFEN or (erg.art == TREFFER_BRENNPUNKT and erg.kennungen.size() > 1
			and erg.kennungen[1] == BRENNPUNKT_ORT_HAFEN)
	if hafen and _weltdaten != null and _weltdaten.hafen_lage(erg.kennungen[0]) != null:
		_letzter_tipp_ref = _weltdaten.hafen_lage(erg.kennungen[0]) as Vector2
	elif _bild.transform != null:
		_letzter_tipp_ref = _bild.transform.nach_referenz(bildpunkt)


## Setzt die Quelle der Brennpunkte `func(snapshot: Snapshot) -> Dictionary` mit den Schlüsseln `haefen` und `linien`
## (je `PackedInt64Array`, nur für den Spieler). Ohne Quelle hat kein Ziel einen Brennpunkt (Story 008).
func brennpunkte_quelle_setzen(quelle: Callable) -> void:
	_brennpunkte_quelle = quelle


## Setzt die Quelle der Kerben `func(snapshot: Snapshot) -> Array[KarteTreffer.Kerbe]` (Mitte im Referenzraum, Kennung =
## Log-Position des Eintrags). Ohne Quelle oder ohne Kerbe im Snapshot gibt es kein Ziel Kerbe (Story 008, AC-45).
func kerben_quelle_setzen(quelle: Callable) -> void:
	_kerben_quelle = quelle


## Bewertet einen Tipp an [param bildpunkt] (dp) gegen das letzte Bild, ohne zu melden; Art `leer` vor dem ersten Bild.
func treffer_bewerten(bildpunkt: Vector2) -> KarteTreffer.Ergebnis:
	if _bild == null or _bild.zeichenliste == null:
		return KarteTreffer.Ergebnis.new()
	var bp_haefen: PackedInt64Array = PackedInt64Array()
	var bp_linien: PackedInt64Array = PackedInt64Array()
	if _brennpunkte_quelle.is_valid():
		var d: Dictionary = _brennpunkte_quelle.call(_bild.snapshot) as Dictionary
		bp_haefen = PackedInt64Array(d.get("haefen", PackedInt64Array()))
		bp_linien = PackedInt64Array(d.get("linien", PackedInt64Array()))
	var kerben: Array[KarteTreffer.Kerbe] = []
	if _kerben_quelle.is_valid():
		kerben.assign(_kerben_quelle.call(_bild.snapshot) as Array)
	var schiffe: SchiffeLesesicht = _sicht(_bild.snapshot, SICHT_SCHIFFE) as SchiffeLesesicht
	# Ein Rumpf trifft seine Linie; unzugeteilt oder in Überführung hat er keine (Regel 15).
	var linie_je_schiff: Dictionary[int, int] = {}
	if schiffe != null:
		for s: SchiffeLesesicht.SchiffSicht in schiffe.schiffe():
			var ohne: bool = s.zustand == SchiffeLesesicht.ZUSTAND_UNZUGETEILT or s.zustand == SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG
			linie_je_schiff[s.quelle] = 0 if ohne else s.linie
	var schiff_linie: Callable = func(schiff: int) -> int: return linie_je_schiff.get(schiff, 0)
	var ziele: KarteTreffer.Ziele = KarteTreffer.ziele_aus(_bild.zeichenliste, schiff_linie, bp_haefen, bp_linien, kerben,
			_bild.transform)
	return KarteTreffer.bewerten(bildpunkt, ziele, _werte)


# Maßstab der Nahsicht `nah_faktor · massstab_ue` des letzten Bildes.
func _nah_massstab() -> float:
	return _werte.nah_faktor * (_bild.massstab if _bild != null else 1.0)


## Das Bild, das der letzte [method _process] gelesen hat; `null` vor dem ersten Bild.
func bild() -> KarteBild:
	return _bild


## Schließzeiten des Nachweises, vom Host übergeben (ADR-0013); die Schließ-Folge der Karte rechnet damit (Story 015).
func schliesszeiten() -> NachweisSchliesszeiten:
	return _schliesszeiten


## Seam für Messungen am Gerät; `null` ohne Übergabe.
func seams() -> KarteSeams:
	return _seams


## Schnittstelle zum Host; `null` ohne Übergabe.
func host_port() -> KarteHostPort:
	return _host


## Ruf von EO oder Host (später aus `GeraeteEinstellungen.bewegung_geaendert`, EO-Story 023): der wirksame Wert „Bewegung
## reduzieren“. Nach dem ersten Ruf gilt immer der zuletzt gesetzte Wert; vorher die injizierte Quelle, sonst der Systemwert der Lage.
func bewegung_reduziert_setzen(an: bool) -> void:
	_bewegung_gesetzt = an
	# Die Heckwelle hört sofort auf (TR-karte-011); Übergänge gelten ab dem nächsten.
	queue_redraw()


## Ruf von 17: Nahsicht einschalten (Regel 5; Story 010). Mitte ist die zuletzt angetippte Lage dieses Besuchs (Hafen
## oder Linienpunkt), sonst die Mitte der Welt, danach geklemmt. Wechsel in `ausschnitt_ms`, bei reduzierter Bewegung
## sofort. Meldet [signal ausschnitt_zustand]. Steht die Nahsicht schon, ohne Wirkung.
func nah() -> void:
	if _ausschnitt == null or _ausschnitt.nah:
		return
	_wechsel_von = _basis_letzte
	_ausschnitt.mitte = _letzter_tipp_ref as Vector2 if _letzter_tipp_ref != null else KarteFormeln.REFERENZ * 0.5
	if _bild != null and _bild.kartenflaeche.has_area():
		_ausschnitt.versatz_nah = KarteFormeln.nah_versatz_mitte(_ausschnitt.mitte, _bild.kartenflaeche, _nah_massstab())
	else:
		_nah_mitte_offen = true
	_wechsel_beginnen(true)


## Ruf von 17 oder 19: zurück zur Übersicht (Regel 5; States „Ausschnitt“, Nachzug N9; Story 010). Wechsel in
## `ausschnitt_ms`, bei reduzierter Bewegung sofort. Meldet [signal ausschnitt_zustand]. Steht die Übersicht schon, ohne Wirkung.
func welt() -> void:
	if _ausschnitt == null or not _ausschnitt.nah:
		return
	_wechsel_von = _basis_letzte
	_wechsel_beginnen(false)


func _wechsel_beginnen(ziel_nah: bool) -> void:
	var reduziert: bool = _bewegung_reduziert(_bild.lage if _bild != null else null)
	_ausschnitt.wechsel_beginnen(ziel_nah, 0 if reduziert else int(_werte.ausschnitt_ms))
	_ausschnitt_lief = false
	ausschnitt_zustand.emit(ziel_nah, _ausschnitt.versatz_nah)
	queue_redraw()


# Ziehen in der Nahsicht verschiebt auch die Mitte, die bei geändertem Bildmaß bleibt (Edge Case „Bildmaß ändert sich“).
func _versatz_gezogen(v: Vector2) -> void:
	if _bild != null and _bild.kartenflaeche.has_area():
		_ausschnitt.mitte = KarteFormeln.mitte_aus_versatz(v, _bild.kartenflaeche, _nah_massstab())
	queue_redraw()


# Ein Besuch beginnt (Öffnen der Rückkehr-Ansicht: Ruf „Lauf“ oder Meldung „Ende“ von 16): Übersicht ohne Übergang, der
# letzte Tipp gilt nicht mehr (Regel 4 und 5; Story 010).
func _besuch_beginnen() -> void:
	_letzter_tipp_ref = null
	if _ausschnitt == null:
		return
	var war_nah: bool = _ausschnitt.nah
	_ausschnitt.wechsel_beginnen(false, 0)
	if war_nah:
		ausschnitt_zustand.emit(false, _ausschnitt.versatz_nah)
	queue_redraw()


## Ruf von 17: Fokus auf [param elemente] (Story 011). `fokus([])` beendet den Fokus.
func fokus(_elemente: Array) -> void:
	pass


## Ruf von 17: Linienfilter für [param linie] (Story 012). `linienfilter(-1)` beendet den Filter.
func linienfilter(_linie: int) -> void:
	pass


## Ruf von 17: Hafenauswahl für [param hafen] (Story 012). `hafenauswahl(-1)` beendet die Auswahl.
func hafenauswahl(_hafen: int) -> void:
	pass


## Ruf von 17: Hafenwahl für die Hafenfolge [param haefen] (Story 012). [param form] ist `waehlen`, `ein_hafen` oder
## `nur_zeigen`; [param hohl] nennt die Häfen, die hohl gezeichnet werden. `hafenwahl(PackedInt64Array())` beendet die Wahl.
func hafenwahl(_haefen: PackedInt64Array, _form: StringName = &"waehlen", _hohl: PackedInt64Array = PackedInt64Array()) -> void:
	pass


## Meldung von 17: Ein Hinweisband steht ([param steht] `true`) oder nicht; einmal beim Aufbau, danach bei jeder Änderung.
## Solange es steht, gilt `rand_oben_band` statt `rand_oben` für Maßstab und gesperrten Rand oben (Regel 14, W3). Die Karte
## rechnet ab dem nächsten Bild ohne Übergang neu (Formel `massstab_ue`, Example; Story 003). Story 007 liest [method hinweisband].
func hinweisband_steht(steht: bool) -> void:
	if steht == _hinweisband:
		return
	_hinweisband = steht
	queue_redraw()


## `true`, solange nach der letzten Meldung von 17 ein Hinweisband steht.
func hinweisband() -> bool:
	return _hinweisband


## Eingang von 17 (oder Host): Höhe der Leiste `leiste_h` ohne Safe Area in dp (Wert und Besitz bei System 17, Registry).
## Die Karte liest ihn nur als Eingabe der Formel `massstab_ue`; bis zur ersten Meldung gilt 0.
func leiste_h_setzen(dp: float) -> void:
	if is_equal_approx(dp, _leiste_h):
		return
	_leiste_h = maxf(0.0, dp)
	queue_redraw()


## Meldung von 17: Oberkante des Sheets in dp (Story 011).
func sheet_oberkante(_dp: float) -> void:
	pass


## Ruf von 16: Zeitraffer läuft ([param an]) oder nicht (Story 014). Der Beginn eines Laufs beginnt einen Besuch in der
## Übersicht (Story 010).
func lauf(an: bool) -> void:
	if an:
		_besuch_beginnen()


## Meldung von 16: gezeigte Zeit des Laufs (Story 013).
func t_lauf(_t_lauf: int) -> void:
	pass


## Meldung von 16: Ende des Laufs, nach dem Lauf, nach dem Aufholen oder ohne Lauf (Story 014/015). Das Öffnen der
## Rückkehr-Ansicht beginnt einen Besuch in der Übersicht (Story 010).
func ende() -> void:
	_besuch_beginnen()


## Meldung von 16: Oberkante des Rückkehr-Halbblatts in dp (Story 011).
func halbblatt_oberkante(_dp: float) -> void:
	pass


## Ruf von 19: Abdeckung und Führungsring für ein Element, [param auftrag] beschreibt es (Story 016).
func einstieg(_auftrag: Dictionary) -> void:
	pass


# Genau ein Snapshot je Bild; alles Weitere liest nur aus ihm. Ohne Transformation und Zeichenliste: die baut
# [method _process] nach dem Fortschritt der Übergänge, sobald kein Lauf das alte Bild hält.
func _bild_vorlesen() -> KarteBild:
	var b: KarteBild = KarteBild.new()
	b.snapshot = _lesesicht.snapshot()
	b.snapshot_id = b.snapshot.snapshot_id
	b.lage = _lage_quelle.call() as PlattformLage if _lage_quelle.is_valid() else null
	b.bewegung_reduziert = _bewegung_reduziert(b.lage)
	b.hausfarbe = _hausfarbe_lesen(b.snapshot)
	b.ebenen_anlegen()
	return b


# Platzwahl in Schritten (Story 006): Ein geänderter Geometrie-Schlüssel beginnt einen Lauf (ein neuer Schlüssel während
# eines Laufs beginnt ihn neu). Jeder Schritt ist im Bild davor beim Host angemeldet. `true`, wenn das Bild [param b] mit
# der aktuellen Platzwahl gezeichnet werden darf (kein Lauf oder Lauf eben fertig).
func _platzwahl_fortsetzen(b: KarteBild) -> bool:
	if _weltdaten == null:
		return true
	var schluessel: int = _geometrie_schluessel(b)
	if _lauf == null and schluessel == _platzwahl_schluessel and _platzwahl != null:
		return true
	if _lauf == null or _lauf_schluessel != schluessel:
		_lauf = PlatzwahlLauf.starten(_platzwahl_eingaben(b))
		_lauf_schluessel = schluessel
		_lauf_angemeldet = false
		_laeufe += 1
	if _lauf_angemeldet:
		_lauf.schritt(_werte, _platzwahl_bild_us, _messgeraet if _messgeraet.is_valid() else Time.get_ticks_usec)
		_lauf_angemeldet = false
	if _lauf.fertig():
		_platzwahl_tauschen(_lauf.ergebnis(), b)
		_platzwahl_schluessel = schluessel
		_lauf = null
		return true
	if _host != null:
		_host.bildkosten_anmelden(_platzwahl_bild_us)
	_lauf_angemeldet = true
	return false


# Neue Platzwahl gilt ab jetzt; Namen, deren Sektor wechselt, gleiten in `platzwahl_wechsel_ms` an den neuen Platz, bei
# reduzierter Bewegung stehen sie sofort dort (AC-38).
func _platzwahl_tauschen(neu: Platzwahl, b: KarteBild) -> void:
	_namen_vorher.clear()
	_wechsel_start_ms = -1
	var gleiten: bool = not _ohne_gleiten
	_ohne_gleiten = false
	if _platzwahl != null and not b.bewegung_reduziert and gleiten:
		for h: int in _platzwahl.ergebnisse:
			var alt: PlatzwahlHafen.Ergebnis = _platzwahl.ergebnisse[h]
			var jetzt: PlatzwahlHafen.Ergebnis = neu.ergebnisse.get(h)
			if jetzt != null and alt.name_sektor >= 0 and jetzt.name_sektor >= 0 and alt.name_sektor != jetzt.name_sektor:
				_namen_vorher[h] = PlatzwahlHafen.mitte(alt.name_sektor) * alt.name_abstand
		if not _namen_vorher.is_empty():
			_wechsel_start_ms = _jetzt_ms()
	_platzwahl = neu


func _jetzt_ms() -> int:
	return _zeit_ms_quelle.call() as int if _zeit_ms_quelle.is_valid() else Time.get_ticks_msec()


func _wechsel_laeuft() -> bool:
	return _wechsel_start_ms >= 0 and _jetzt_ms() - _wechsel_start_ms < int(_werte.platzwahl_wechsel_ms)


## Bildlage des Namens von [param hafen] im letzten Bild relativ zum Hafenkern in dp (mit laufendem Wechsel); `null`, wenn
## der Hafen keinen Namen zeigt.
func name_versatz(hafen: int) -> Variant:
	if _platzwahl == null or not _platzwahl.ergebnisse.has(hafen):
		return null
	var erg: PlatzwahlHafen.Ergebnis = _platzwahl.ergebnisse[hafen]
	if erg.name_sektor < 0:
		return null
	var ziel: Vector2 = PlatzwahlHafen.mitte(erg.name_sektor) * erg.name_abstand
	if _wechsel_laeuft() and _namen_vorher.has(hafen):
		var a: float = float(_jetzt_ms() - _wechsel_start_ms) / maxf(1.0, _werte.platzwahl_wechsel_ms)
		return _namen_vorher[hafen].lerp(ziel, clampf(a, 0.0, 1.0))
	return ziel


# Transformation Referenz → Bild (Story 003, 010): Kartenfläche aus Bildgröße, Safe Area der Lage, `leiste_h` und den
# gesperrten Rändern (bei stehendem Hinweisband `rand_oben_band`), Maßstab `massstab_ue`, Welt mittig; in der Nahsicht
# `nah_faktor · massstab_ue` mit dem Versatz der Nahsicht; im Wechsel dazwischen (ease-out). Ändert sich die Kartenfläche
# oder der Maßstab, endet ein Wechsel ohne Übergang und die Nahsicht behält ihre Mitte (Edge Case „Bildmaß ändert sich“).
# Ohne Bildgröße (Karte nicht im Baum): Maßstab 1, kein Versatz. `b.massstab` bleibt `massstab_ue`.
func _transform_lesen(b: KarteBild) -> KarteTransform:
	var safe_o: float = b.lage.safe_o if b.lage != null else 0.0
	var safe_u: float = b.lage.safe_u if b.lage != null else 0.0
	b.kartenflaeche = KarteFormeln.kartenflaeche(size, safe_o, safe_u, _leiste_h, _werte.rand_seite,
			KarteFormeln.rand_o(_werte, _hinweisband))
	if b.kartenflaeche.size.x <= 0.0 or b.kartenflaeche.size.y <= 0.0:
		b.massstab = 1.0
		return KarteTransform.new()
	b.massstab = KarteFormeln.massstab_ue(b.kartenflaeche)
	var s_n: float = _werte.nah_faktor * b.massstab
	if _massstab_letzter > 0.0 and (b.kartenflaeche != _flaeche_letzte or not is_equal_approx(b.massstab, _massstab_letzter)):
		_bildmass_geaendert()
	_flaeche_letzte = b.kartenflaeche
	_massstab_letzter = b.massstab
	var ue: KarteTransform = KarteTransform.neu(b.massstab, KarteFormeln.uebersicht_versatz(b.kartenflaeche, b.massstab))
	if _ausschnitt == null:
		_basis_letzte = ue
		return ue
	if _nah_mitte_offen:
		_ausschnitt.versatz_nah = KarteFormeln.nah_versatz_mitte(_ausschnitt.mitte, b.kartenflaeche, s_n)
		_nah_mitte_offen = false
	var ziel: KarteTransform = KarteTransform.neu(s_n, _ausschnitt.versatz_nah) if _ausschnitt.nah else ue
	var basis: KarteTransform = ziel
	if _ausschnitt.laeuft() and _wechsel_von != null:
		var a: float = _ausschnitt.anteil_weich()
		basis = KarteTransform.neu(lerpf(_wechsel_von.massstab, ziel.massstab, a), _wechsel_von.versatz.lerp(ziel.versatz, a))
	_basis_letzte = basis
	return basis


# Bildmaß, Safe Area, Leiste oder Hinweisband haben die Kartenfläche geändert: kein Übergang, Versatz der Nahsicht aus der
# Mitte neu, Platzwahl-Wechsel ohne Gleiten (TR-karte-009, AC-21).
func _bildmass_geaendert() -> void:
	if _ausschnitt != null:
		_ausschnitt.ans_ende()
		_nah_mitte_offen = true
	_ohne_gleiten = true


# Zeichenelemente des Bildes im Referenzraum, nur aus [param b] gelesen: das Meer über dem ganzen Bild (Ebene 1), und mit
# Weltdaten die Routen (Ebenen 3 und 4), die Hafenkerne (Ebene 5), die Rümpfe (Ebenen 7 bis 9) und die Namen nach der
# Platzwahl (Ebene 11). Test-Doubles überschreiben die Methode.
func _elemente_lesen(b: KarteBild) -> Array[Zeichenliste.Element]:
	var meer: Zeichenliste.Element = Zeichenliste.Element.new()
	meer.ebene = Zeichenliste.EBENE_MEER
	meer.form = Zeichenliste.FORM_FLAECHE
	meer.bildraum = true
	meer.punkte = PackedVector2Array([Vector2.ZERO, size])
	meer.farbe = _werte.petrol
	var elemente: Array[Zeichenliste.Element] = [meer]
	if _weltdaten == null:
		return elemente
	var w: KarteWeltdaten = _weltdaten
	var lage: Callable = w.hafen_lage
	var bogen: Callable = w.bogen
	var routen: Array[EbeneLinien.Route] = _routen_lesen(b.snapshot)
	elemente.append_array(EbeneLinien.bauen(routen, w.spieler, b.hausfarbe, _werte, bogen, lage))
	for h: int in w.haefen:
		var punkt: Zeichenliste.Element = Zeichenliste.Element.new()
		punkt.ebene = Zeichenliste.EBENE_HAFEN
		punkt.quelle = h
		punkt.form = Zeichenliste.FORM_KREIS
		punkt.punkte = PackedVector2Array([lage.call(h) as Vector2])
		punkt.groesse = _werte.hafen_d
		punkt.farbe = _werte.knochen_2
		elemente.append(punkt)
	var erg: EbeneRumpf.Ergebnis = EbeneRumpf.bauen(_ruempfe_lesen(b.snapshot), float(b.snapshot.spielzeit_s), w.spieler,
			b.hausfarbe, _werte, bogen, lage, not b.bewegung_reduziert, Time.get_ticks_msec())
	elemente.append_array(erg.elemente())
	elemente.append_array(_namen(b))
	return elemente


## Schlüssel aller Lesesichten, die die Karte aus dem Snapshot liest. Der Host vereinigt die Listen der Darstellung und meldet
## sie beim Kern an; die Karte ruft `sichten_anmelden` nie selbst.
static func benoetigte_sichten() -> Array[StringName]:
	return [SICHT_IDENTITAET, SICHT_LINIENNETZ, SICHT_SCHIFFE]


# Lesesicht [param schluessel] zu [param snapshot]: zuerst `snapshot.sicht` (Simulationskern-Story 073; `null`, solange der
# Schlüssel nicht angemeldet ist), sonst die injizierte Quelle; sonst `null`.
func _sicht(snapshot: Snapshot, schluessel: StringName) -> Lesesicht:
	if snapshot != null:
		var s: Lesesicht = snapshot.sicht(schluessel)
		if s != null:
			return s
	if _sicht_quelle.is_valid():
		return _sicht_quelle.call(snapshot, schluessel) as Lesesicht
	return null


# Aktive Linien aus der Lesesicht von Liniennetz und Takt (aufgelöste entfallen).
func _routen_lesen(snapshot: Snapshot) -> Array[EbeneLinien.Route]:
	var aus: Array[EbeneLinien.Route] = []
	var netz: LiniennetzLesesicht = _sicht(snapshot, SICHT_LINIENNETZ) as LiniennetzLesesicht
	if netz == null:
		return aus
	for ls: LiniennetzLesesicht.LinienSicht in netz.linien():
		if ls.status != Linie.Status.AKTIV or ls.haefen.size() < 2:
			continue
		var r: EbeneLinien.Route = EbeneLinien.Route.new()
		r.quelle = ls.quelle
		r.besitzer = ls.besitzer
		r.haefen = ls.haefen.duplicate()
		aus.append(r)
	return aus


# Rümpfe aus der Lesesicht von Schiffe und Reisen: fahrend bei Fahrt oder Überführung mit Zielhafen, sonst stehend am Hafen.
func _ruempfe_lesen(snapshot: Snapshot) -> Array[EbeneRumpf.Rumpf]:
	var aus: Array[EbeneRumpf.Rumpf] = []
	var schiffe: SchiffeLesesicht = _sicht(snapshot, SICHT_SCHIFFE) as SchiffeLesesicht
	if schiffe == null:
		return aus
	for s: SchiffeLesesicht.SchiffSicht in schiffe.schiffe():
		var r: EbeneRumpf.Rumpf = EbeneRumpf.Rumpf.new()
		r.quelle = s.quelle
		r.besitzer = s.besitzer
		r.hafen = s.hafen
		r.ziel_hafen = s.ziel_hafen
		r.faehrt = (s.zustand == SchiffeLesesicht.ZUSTAND_FAEHRT or s.zustand == SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG) \
				and s.ziel_hafen > 0 and s.ziel_hafen != s.hafen
		r.t_start = s.t_start
		r.t_ankunft = s.t_ankunft
		aus.append(r)
	return aus


# Namen der Häfen nach der aktuellen Platzwahl (Ebene 11, Bild-dp); ohne Platzwahl keine Namen. Gerechnet wird die Platzwahl
# nur in [method _platzwahl_fortsetzen], nie hier (Regel 11).
func _namen(b: KarteBild) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	if _platzwahl == null:
		return aus
	var schrift: Font = get_theme_default_font()
	var groesse: int = int(_werte.zeile_h)
	for h: int in _weltdaten.haefen:
		var versatz: Variant = name_versatz(h)
		var text: String = _weltdaten.hafen_name(h)
		if versatz == null or text.is_empty():
			continue
		var breite: float = schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x if schrift != null \
				else float(text.length() * groesse) * 0.6
		var mitte: Vector2 = b.transform.nach_bild(_weltdaten.hafen_lage(h) as Vector2) + (versatz as Vector2)
		var el: Zeichenliste.Element = Zeichenliste.Element.new()
		el.ebene = Zeichenliste.EBENE_BESCHRIFTUNG
		el.quelle = h
		el.form = Zeichenliste.FORM_TEXT
		el.bildraum = true
		el.punkte = PackedVector2Array([mitte + Vector2(-breite * 0.5, _werte.zeile_h * 0.35)])
		el.groesse = _werte.zeile_h
		el.farbe = _werte.knochen_2
		el.text = text
		aus.append(el)
	return aus


# Geometrie-Schlüssel eines Bildes (Story 006): Linien samt Häfen, Besitzer, Takt und Status, Art des Ausschnitts und Bildmaß
# (Kartenfläche, Maßstab). Ziehen ändert ihn nicht; der Versatz gehört nicht dazu.
func _geometrie_schluessel(b: KarteBild) -> int:
	var teile: Array = [b.kartenflaeche, b.massstab, _ausschnitt != null and _ausschnitt.nah]
	var netz: LiniennetzLesesicht = _sicht(b.snapshot, SICHT_LINIENNETZ) as LiniennetzLesesicht
	if netz != null:
		for ls: LiniennetzLesesicht.LinienSicht in netz.linien():
			teile.append([ls.quelle, ls.besitzer, ls.haefen, ls.takt_s, ls.status])
	return hash(teile)


# Eingaben der Platzwahl je Hafen in Bild-dp: Richtungen der Routen ab dem Hafen (erstes Stück des Bogens), Namensbreite,
# Seite, Kerne der anderen Häfen als Hindernisse.
func _platzwahl_eingaben(b: KarteBild) -> Array[PlatzwahlHafen.Eingabe]:
	var w: KarteWeltdaten = _weltdaten
	var routen: Array[EbeneLinien.Route] = _routen_lesen(b.snapshot)
	var schrift: Font = get_theme_default_font()
	var groesse: int = int(_werte.zeile_h)
	var orte: Dictionary[int, Vector2] = {}
	for h: int in w.haefen:
		orte[h] = b.transform.nach_bild(w.hafen_lage(h) as Vector2)
	var kerne: Array[Rect2] = []
	for h: int in w.haefen:
		kerne.append(Rect2(orte[h] - Vector2.ONE * _werte.hafen_d * 0.5, Vector2.ONE * _werte.hafen_d))
	var aus: Array[PlatzwahlHafen.Eingabe] = []
	for i: int in w.haefen.size():
		var h: int = w.haefen[i]
		var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
		e.kennung = h
		e.ort = orte[h]
		e.rand = b.kartenflaeche
		e.namen_seite = w.namen_seite(h)
		if _platzwahl != null and _platzwahl.ergebnisse.has(h):
			e.stufe_vorher = _platzwahl.ergebnisse[h].stufe
		var text: String = w.hafen_name(h)
		if schrift != null and not text.is_empty():
			e.name_breite = schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x
			e.name_kurz_breite = schrift.get_string_size(text.substr(0, 3) + ".", HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x
		for j: int in kerne.size():
			if j != i:
				e.hindernisse.append(kerne[j])
		for r: EbeneLinien.Route in routen:
			var eigen: bool = r.besitzer == w.spieler
			for k: int in r.haefen.size():
				if r.haefen[k] != h:
					continue
				if eigen and (k == 0 or k == r.haefen.size() - 1):
					e.wendet_eigene_linie = true
				for n: int in [k - 1, k + 1]:
					if n < 0 or n >= r.haefen.size() or not orte.has(r.haefen[n]):
						continue
					var richtung: Vector2 = _richtung_ab(b, h, r.haefen[n], orte)
					if eigen:
						e.eigene_routen.append(richtung)
					else:
						e.fremde_routen.append(richtung)
		aus.append(e)
	return aus


# Richtung der Route von [param von] nach [param nach] am Hafen in Bild-dp (erstes Stück des Bogens, sonst die Gerade).
func _richtung_ab(b: KarteBild, von: int, nach: int, orte: Dictionary[int, Vector2]) -> Vector2:
	var p: PackedVector2Array = _weltdaten.bogen(von, nach)
	if p.size() >= 2:
		var d: Vector2 = b.transform.nach_bild(p[mini(4, p.size() - 1)]) - orte[von]
		if d.length_squared() > 0.0:
			return d.normalized()
	var g: Vector2 = orte[nach] - orte[von]
	return g.normalized() if g.length_squared() > 0.0 else Vector2.RIGHT


func _eintrag_zeichnen(e: Zeichenliste.Eintrag, schrift: Font) -> void:
	if e.punkte.is_empty():
		return
	match e.form:
		Zeichenliste.FORM_FLAECHE:
			if e.punkte.size() > 1:
				draw_rect(Rect2(e.punkte[0], e.punkte[1]), e.farbe)
		Zeichenliste.FORM_LINIE:
			if e.punkte.size() > 1:
				draw_polyline(e.punkte, e.farbe, e.strich)
		Zeichenliste.FORM_KREIS:
			draw_circle(e.punkte[0], e.groesse * 0.5, e.farbe)
		Zeichenliste.FORM_RING:
			draw_arc(e.punkte[0], e.groesse * 0.5, 0.0, TAU, 48, e.farbe, e.strich)
		Zeichenliste.FORM_RUMPF:
			var richtung: Vector2 = e.punkte[1].normalized() if e.punkte.size() > 1 else Vector2.RIGHT
			var halb: Vector2 = richtung * e.groesse * 0.5
			draw_line(e.punkte[0] - halb, e.punkte[0] + halb, e.farbe, e.strich)
		Zeichenliste.FORM_TEXT:
			draw_string(schrift, e.punkte[0], e.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(roundf(e.groesse)), e.farbe)


# Hausfarbe nur über `identitaet_lesen().hausfarbe_hex` der Lesesicht des Snapshots; ohne Sicht oder mit leerem oder
# ungültigem Wert gilt der Rückfall Minze aus den Darstellungswerten (ADR-0007 Implementation Guidelines).
func _hausfarbe_lesen(snapshot: Snapshot) -> Color:
	if _hausfarbe_quelle.is_valid():
		var hex: String = _hausfarbe_quelle.call(snapshot) as String
		return Color.html(hex) if Color.html_is_valid(hex) else _werte.hausfarbe_rueckfall
	var sicht: IdentitaetLesesicht = _sicht(snapshot, SICHT_IDENTITAET) as IdentitaetLesesicht
	if sicht != null and Color.html_is_valid(sicht.hausfarbe_hex):
		return Color.html(sicht.hausfarbe_hex)
	return _werte.hausfarbe_rueckfall


# Wirksamer Wert „Bewegung reduzieren“: der gesetzte Wert, sonst die injizierte Quelle, sonst der Systemwert der Lage.
func _bewegung_reduziert(lage: PlattformLage) -> bool:
	if _bewegung_gesetzt != null:
		return _bewegung_gesetzt as bool
	if _bewegung_quelle.is_valid():
		return _bewegung_quelle.call() as bool
	return lage != null and lage.reduzierte_bewegung_system
