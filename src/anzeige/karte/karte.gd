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
## (TR-karte-008). Nah/Welt (Story 010), Fokus, Sheet- und Halbblatt-Oberkante (011), Hafenauswahl, Hafenwahl, Linienfilter
## (012), Einstieg (013), Lauf mit `t_lauf` (014), Rückkehr-Einsetzen und Schließ-Folge des Nachweises (015) wirken.
class_name Karte
extends Control

## Schlüssel der Lesesicht der Reederei-Identität im Snapshot (ADR-0005 §3).
const SICHT_IDENTITAET: StringName = &"identitaet"
## Schlüssel der Lesesicht von Liniennetz und Takt (Routen).
const SICHT_LINIENNETZ: StringName = &"liniennetz"
## Schlüssel der Lesesicht von Schiffe und Reisen (Rümpfe).
const SICHT_SCHIFFE: StringName = &"schiffe"
## Schlüssel der Lesesicht von Fracht und Nachfrage (Ebene 10, Story 019).
const SICHT_FRACHT: StringName = &"fracht"
## Schlüssel der Lesesicht von Engpass und Grundsätze (Ebene 12, Story 025): [EngpassRegisterLesesicht], gelesen wird nur
## `besitzer_sicht(spieler)` (Regel 1).
const SICHT_ENGPASS: StringName = &"engpass"
## Budget eines Platzwahl-Schritts, bis der Host den Klasse-B-Wert `platzwahl_bild_us` übergibt (Platzhalter ADR-0007).
const PLATZWAHL_BILD_US_RUECKFALL: int = 4000
## So viele dp unter der Bildhöhe gilt ein Blatt noch als geschlossen: Der Zeitraffer meldet die Höhe auf ganze dp
## abgeschnitten.
const ZU_TOLERANZ: float = 1.0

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
## Quelle der Vorschau in Ebene 6; negativ, damit sie keiner Eingriffs-ID und keinem Fensterbeginn gleicht (Story 037).
const VORSCHAU_QUELLE: int = -1
## Arten des Elements im Ruf [method einstieg] (States „Einstieg“; Story 013).
const EINSTIEG_HAFEN: StringName = &"hafen"
const EINSTIEG_LINIE: StringName = &"linie"
const EINSTIEG_RUMPF: StringName = &"rumpf"
const EINSTIEG_FRACHTPUNKTE: StringName = &"frachtpunkte"
const EINSTIEG_MARKE: StringName = &"marke"
const EINSTIEG_KEINS: StringName = &"keins"
## Arten des Ziels im Ruf [method prognose_wahl] (Story 021): Linie (Takt, Schiffszahl) oder Hafen (Grundsatz-Bogen);
## leer beendet die gewählte Prognose.
const WAHL_LINIE: StringName = &"linie"
const WAHL_HAFEN: StringName = &"hafen"
const WAHL_KEINE: StringName = &""
## Höchstzahl Log-Einträge je Nachlesen des Abgleichs Eingriff → Log (Story 021).
const LOG_NACHLESEN_MAX: int = 256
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
## Rechtecke der Elemente in Bildschirm-dp, auch für Rumpf und Frachtpunkte (Story 013): bei jedem Ruf [method einstieg]
## mit dem Schlüssel `"einstieg"` und dem Rechteck des gerufenen Elements (leer ohne Element oder unbekanntes Element).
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
# Zeichenaufrufe und Marken der Heckwellen im letzten `_draw` (Schiffe AC-62).
var _wellen_aufrufe: int = 0
var _wellen_marken: int = 0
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
# Abgleich Eingriffs-ID -> Log-Eintrag (Linie der Prognose-Bahn, Log-Position der Kerbe; Story 021/022); liest nur neue Einträge.
var _log_je_eingriff: Dictionary[int, LogEintrag] = {}
var _log_gelesen: int = 0
# Gewählte, noch nicht bestätigte Prognose aus [method prognose_wahl]: [art, kennung, stufe_idx].
var _prognose_wahl: Array = [WAHL_KEINE, 0, 0]
# Kerben des letzten Bildes in Bild-dp (Spitze des V-Knicks, Kennung = Log-Position; Story 022).
var _kerben_bild: Array[KarteTreffer.Kerbe] = []
# Häfen mit Engpass-Marke dieses Besuchs (Story 025/026): übernommen beim ersten Bild und bei jedem `ende()` von 16; im
# Besuch kommt keine dazu. Endet ein Engpass, blendet seine Marke ab dem Zeitpunkt in `_marken_aus` (ms) aus.
var _marken: Dictionary[int, bool] = {}
var _marken_neu: bool = true
var _marken_aus: Dictionary[int, int] = {}
# Schwinden der Frachtpunkte (Fracht AC-62; Story 020): letzter gezeichneter Stand je Hafen (TEU) und laufendes Schwinden
# je Hafen als `[TEU vorher, Start in ms]`. Nur, wenn ein eigenes Schiff am Kai lädt; sonst Stufenwechsel ohne Übergang.
var _fracht_stand: Dictionary[int, int] = {}
var _schwinden: Dictionary[int, Array] = {}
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
# Abdeckung und Auto-Versatz (Stories 011 bis 013): Zustand, ob er im Bild davor glitt, gemeldete Oberkanten von Sheet (17)
# und Rückkehr-Halbblatt (16) in dp (`INF`: keins), Versatz neu zu rechnen (sofort: ohne Übergang) und die Quelle der Bahnen
# der Nachweise im Block NACHWEIS.
var _abdeckung: KarteAbdeckung = KarteAbdeckung.new()
var _abdeckung_lief: bool = false
var _sheet_oben: float = INF
var _halbblatt_oben: float = INF
var _versatz_offen: bool = false
var _versatz_sofort: bool = false
var _nachweis_bahnen_quelle: Callable = Callable()
# Vorschau der ersten Fernlinie (Regel 22; Story 037): die zwei Häfen des Rufs von 19; leer ohne Ruf.
var _vorschau: Array[int] = []
# Einstieg (Story 013): Art und Kennung des gerufenen Elements und sein Rechteck in Bildschirm-dp zum Zeitpunkt des Rufs.
var _einstieg_art: StringName = &""
var _einstieg_rechteck: Rect2 = Rect2()
# Zeitraffer-Lauf (Story 014): Zustand, ob sein Ende-Übergang im Bild davor lief, und ob seit `lauf(true)` noch kein
# `ende()` kam (dann beginnt `ende()` keinen neuen Besuch).
var _lauf_zustand: KarteLauf = KarteLauf.new()
var _lauf_ende_lief: bool = false
var _lauf_offen: bool = false
# Folgen (Story 015): Rückkehr-Einsetzen und Schließ-Folge des Nachweises, ob sie im Bild davor liefen, ob das Schlussbild
# erzwungen ist (Tipp, Abdeckungs-Ruf, Sheet), ob das Ende der Einsetz-Folge in diesem Bild zu melden ist, und die Fenster,
# deren Beginn der Host schon erhielt.
var _folgen: KarteFolgen = KarteFolgen.new()
var _folgen_lief: bool = false
var _folgen_schluss_erzwungen: bool = false
var _folge_melden: bool = false
var _gemeldet: Dictionary[int, bool] = {}
# `true` ab dem ersten Besuch (`lauf(true)` oder `ende()` von 16): Erst dann beginnt eine Schließ-Folge im Besuch (Nachweis,
# Zustand Bereit: Auslöser beim ersten Öffnen danach).
var _besuch_offen: bool = false
# Untergrund hinter der Karte, von unten nach oben: Meer, Zier über dem Meer, Land, Zier über dem Land.
var _meer: Node2D = null
var _zier_meer: Node2D = null
var _land: Node2D = null
var _zier_land: Node2D = null
# Einträge, mit denen Meer und Land zuletzt gezeichnet wurden.
var _meer_eintraege: Array[Zeichenliste.Eintrag] = []
var _land_eintraege: Array[Zeichenliste.Eintrag] = []
# Kielwasser (Regel 20; Story 028): ein CanvasItem über dem Land, das mit der Karte neu zeichnet.
var _kielwasser: Node2D = null
# Kran und Container (Regel 19; Story 027): eigenes CanvasItem, Plätze des letzten Platzwahl-Laufs (Versatz vom Hafenkern)
# und Schlüssel des zuletzt gezeichneten Stands.
var _kai_knoten: Node2D = null
var _kai_plaetze: Dictionary[int, Vector2] = {}
var _kai_gezeichnet: int = 0
var _kai_suche: KarteKaiZier.Suche = null
var _kai_angemeldet: bool = false
# Belebung (Regeln 17 und 18; Story 029): Uhr, Wellen und Brandung, ihre Suche nach der Platzwahl und deren Schlüssel.
var _zier_uhr: KarteZierUhr = KarteZierUhr.new()
var _zier_bilder: int = 0
var _meer_zier: KarteMeerZier = null
var _wolken: KarteWolken = null
# Alle bewegten Zierelemente mit eigenem Takt.
var _zier: Array[KarteZierElement] = []
var _meer_grund: KarteMeerZier.Grund = null
var _meer_suche: KarteMeerZier.Suche = null
var _meer_platzwahl: Platzwahl = null
var _meer_angemeldet: bool = false


# Meer (Ebene 1) und Land (Ebene 2) sind eigene CanvasItems hinter der Karte (`show_behind_parent`, Reihenfolge im Baum).
# So kann bewegte Zier zwischen ihnen liegen, ohne dass Karte, Meer oder Land neu zeichnen.
func _init() -> void:
	_meer = _untergrund_anlegen("Meer")
	_zier_meer = _untergrund_anlegen("ZierUeberMeer")
	_land = _untergrund_anlegen("Land")
	_zier_land = _untergrund_anlegen("ZierUeberLand")
	_meer.draw.connect(func() -> void: _untergrund_zeichnen(_meer, _meer_eintraege))
	_land.draw.connect(func() -> void: _untergrund_zeichnen(_land, _land_eintraege))
	_meer_zier = KarteMeerZier.new()
	_zier_meer.add_child(_meer_zier)
	_kai_knoten = Node2D.new()
	_kai_knoten.name = "KaiZier"
	_zier_land.add_child(_kai_knoten)
	_kai_knoten.draw.connect(func() -> void:
		if _bild != null:
			KarteKaiZier.netz(_bild.kai, _bild.hausfarbe, zier_deckkraft(), _werte).zeichnen(_kai_knoten))
	_kielwasser = Node2D.new()
	_kielwasser.name = "Kielwasser"
	_zier_land.add_child(_kielwasser)
	_wolken = KarteWolken.new()
	_zier_land.add_child(_wolken)
	_zier = [_meer_zier, _wolken]
	_kielwasser.draw.connect(func() -> void: KarteKielwasser.netz(kielwasser(), zier_deckkraft(), _werte).zeichnen(_kielwasser))


func _untergrund_anlegen(name_: String) -> Node2D:
	var knoten: Node2D = Node2D.new()
	knoten.name = name_
	knoten.show_behind_parent = true
	add_child(knoten)
	return knoten


## Platz für bewegte Zier über dem Meer und unter dem Land. Die Kinder liegen in Bild-dp und zeichnen im eigenen Takt; sie
## stehen nicht in der [Zeichenliste] und zählen nicht zur Bildrate der Karte.
func zier_ueber_meer() -> Node2D:
	return _zier_meer


## Platz für bewegte Zier über dem Land und unter allen Zeichen der Karte ab Ebene 3 (Linien, Häfen, Rümpfe, Namen,
## Marken); sonst wie [method zier_ueber_meer].
func zier_ueber_land() -> Node2D:
	return _zier_land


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
	_meer_zier.einrichten(werte)
	_wolken.einrichten(werte)
	_abdeckung.rand = werte.abdeckung_rand
	_abdeckung.rand_einstieg = werte.ring_abstand
	_ausschnitt = KarteAusschnitt.new()
	_eingabe = KarteEingabe.new(werte, _ausschnitt, kartenflaeche, _nah_massstab)
	_eingabe.tipp.connect(_tipp)
	_eingabe.versatz_geaendert.connect(_versatz_gezogen)
	# Lieferant der Kerben aus der Nachweis-Sicht (Story 022): die Kerben, die die Karte selbst zeichnet. Ein Ruf von
	# [method kerben_quelle_setzen] ersetzt ihn.
	if not _kerben_quelle.is_valid():
		_kerben_quelle = _kerben_aus_bild


## Setzt den Leseweg zu den Weltdaten der Darstellung (Hafenlagen, Bögen, Namensseite, Namen, Spieler-Kennung). Ohne ihn
## zeichnet die Karte nur das Meer. Der Host baut ihn aus `Darstellung` (Story karte/004 und 005, Verdrahtung).
func weltdaten_setzen(weltdaten: KarteWeltdaten) -> void:
	_weltdaten = weltdaten
	_marken_neu = true
	_platzwahl = null
	_lauf = null
	_meer_grund = null
	_meer_suche = null
	_meer_platzwahl = null
	_meer_zier.suche_setzen(null)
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
	_eingabe.bild()
	var delta_ms: float = delta * 1000.0
	var b: KarteBild = _bild_vorlesen()
	if _bild != null and (delta_ms >= _werte.pause_ms or b.snapshot.spielzeit_s < _bild.snapshot.spielzeit_s):
		# Rückkehr nach einer Pause (versteckter Tab: die Schleife stand) oder Sprung zurück: Schlussbild ohne Übergang.
		_uebergaenge_beenden()
	else:
		# Ein Übergang rückt erst ab dem Bild nach seinem Beginn vor (Stories 010, 011).
		if _ausschnitt != null and _ausschnitt_lief:
			_ausschnitt.fortschreiten(int(delta_ms))
		if _abdeckung_lief:
			_abdeckung.fortschreiten(int(delta_ms))
		if _lauf_ende_lief:
			_lauf_zustand.anteil.fortschreiten(int(delta_ms))
		if _folgen_lief:
			_folgen.fortschreiten(int(delta_ms))
	# Ohne Zier im Bild gibt es keine Zier-Bilder; dann steht auch die Uhr.
	_zier_uhr.weiter(delta_ms, KarteZierUhr.BEWEGT if _zier_milli() > 0 else KarteZierUhr.STEHT, _werte.pause_ms)
	b.transform = _transform_lesen(b)
	_folgen_pruefen(b)
	_marken_pruefen(b)
	if not _platzwahl_fortsetzen(b) and _bild != null and not _lauf_zustand.an:
		# Lauf in Schritten: bis zum Ende alter Snapshot samt alter Platzwahl (Regel 11, AC-44). Ausnahme: Im Lauf des
		# Zeitraffers stehen weder Namen noch Marken noch Frachtpunkte, das Bild braucht die Platzwahl also nicht. Es gilt
		# nur `an`: Beim Ausblenden danach wartet das Bild wieder, sonst erschienen Namen an alten Plätzen.
		# Die Belebung läuft über dem stehenden Bild weiter.
		if _takt.gemeinsam(delta_ms, _rumpf_milli(), _zier_milli()) & KarteTakt.ZIER:
			_zier_bild()
		_ankuendigen(delta_ms)
		_ausschnitt_lief = _ausschnitt != null and _ausschnitt.laeuft()
		_abdeckung_lief = _abdeckung.laeuft()
		_lauf_ende_lief = _lauf_zustand.laeuft()
		_folgen_lief = _folgen.laeuft()
		_folge_meldung_senden()
		return
	var elemente: Array[Zeichenliste.Element] = _elemente_lesen(b)
	if _lauf_zustand.sichtbar():
		elemente = KarteLauf.filtern(elemente, _lauf_zustand.grund(_werte.petrol, _werte.petrol_tief))
	b.zeichenliste = Zeichenliste.bauen(elemente, b.transform, b.snapshot_id)
	_marken_einsetzen(b.zeichenliste)
	_abdeckung.anwenden(b.zeichenliste, _schiff_linie_fn(b.snapshot))
	_fuehrungsring_anhaengen(b)
	_kai_suchen()
	b.kai = _kai_lesen(b)
	_bild = b
	_kai_pruefen()
	_meer_suchen()
	_versatz_pruefen(b)
	var signatur: int = _sichtbare_signatur(b)
	var zeichnen: bool = signatur != _gezeichnet_signatur or size != _gezeichnet_groesse or _uebergang_laeuft() \
			or (_eingabe != null and _eingabe.zieht()) or (_seams != null and _seams.erzwungen()) or _lauf_zustand.an
	var faellig: int = _takt.gemeinsam(delta_ms, _rumpf_milli(), _zier_milli())
	if faellig & KarteTakt.RUMPF:
		zeichnen = true
	if faellig & KarteTakt.ZIER:
		_zier_bild()
	if zeichnen:
		_gezeichnet_signatur = signatur
		_gezeichnet_groesse = size
		_zeichnen()
	_ankuendigen(delta_ms)
	_ausschnitt_lief = _ausschnitt != null and _ausschnitt.laeuft()
	_abdeckung_lief = _abdeckung.laeuft()
	_lauf_ende_lief = _lauf_zustand.laeuft()
	_folgen_lief = _folgen.laeuft()
	_folge_meldung_senden()


## Wirksame Ruhe-Bildrate des letzten Bildes in Milli-Bildern je Sekunde (Formel `bildrate`): fahrende Rümpfe in der
## Kartenfläche, eigene mit Heckwelle nur ohne reduzierte Bewegung, und bewegte Belebung im Bild.
func bildrate_milli() -> int:
	return maxi(_rumpf_milli(), _zier_milli())


## Zahl der Zeichen-Anforderungen (`queue_redraw`) aus [method _process] seit dem Aufbau; für Tests und Messungen.
func zeichen_anforderungen() -> int:
	return _anforderungen


func _zeichnen() -> void:
	_anforderungen += 1
	queue_redraw()
	_kielwasser.queue_redraw()
	_untergrund_pruefen()
	_zier_anwenden()


## Verhalten der Belebung in der geltenden Darstellung (Regel 17, AC-49): eine der Konstanten von [KarteZierUhr]. Ein Sheet
## oder Halbblatt hält sie auch an, wenn es die ganze Karte deckt (Oberkante 0, Logbuch).
func zier_stand() -> StringName:
	if _bild == null:
		return KarteZierUhr.FEHLT
	return KarteZierUhr.stand(_lauf_zustand.sichtbar(), _bild.bewegung_reduziert, _abdeckung.aktiv() or _deckt(_sheet_oben)
			or _deckt(_halbblatt_oben) or _folgen.phase != KarteFolgen.PHASE_KEINE)


## Uhr der Belebung; jedes Zierelement liest nur ihre Phase.
func zier_uhr() -> KarteZierUhr:
	return _zier_uhr


## Wellen und Brandung (Story 029).
func meer_zier() -> KarteMeerZier:
	return _meer_zier


## Wolken (Story 030).
func wolken() -> KarteWolken:
	return _wolken


## Zahl der Bilder des Zier-Takts seit dem Aufbau; für Tests und Messungen. Sie zeichnen die Karte nicht neu.
func zier_bilder() -> int:
	return _zier_bilder


func _zier_bild() -> void:
	_zier_bilder += 1
	_zier_uhr.bild()
	_zier_anwenden()


# Stellt alle Zierelemente auf das letzte Bild ein: im Zier-Takt und mit jedem Bild der Karte (Ziehen, Übergang).
func _zier_anwenden() -> void:
	var stand: StringName = zier_stand()
	var phase: float = _werte.zier_ruhe_ms if stand == KarteZierUhr.RUHELAGE else _zier_uhr.phase_ms
	var bild: Rect2 = Rect2(Vector2.ZERO, size)
	var ue: Vector2 = KarteFormeln.uebersicht_versatz(_bild.kartenflaeche, _bild.massstab)
	_wolken.feld_setzen(KarteMeerZier.FELD.merge(Rect2((bild.position - ue) / _bild.massstab, bild.size / _bild.massstab)),
			_bild.massstab)
	var sichtbar: bool = stand != KarteZierUhr.FEHLT and not _weltdaten_ohne_land()
	for z: KarteZierElement in _zier:
		z.anwenden(_bild.transform, phase, zier_deckkraft(), sichtbar)


# Ohne Küsten-Daten fehlt die freie Zier: Dann ist auch nicht bekannt, wo Meer ist.
func _weltdaten_ohne_land() -> bool:
	return _weltdaten == null or _weltdaten.land_umrisse().is_empty()


func _zier_milli() -> int:
	if zier_stand() != KarteZierUhr.BEWEGT or _weltdaten_ohne_land():
		return 0
	for z: KarteZierElement in _zier:
		if z.im_bild(_bild.transform, Rect2(Vector2.ZERO, size)):
			return KarteTakt.zier_milli(true, _werte)
	return 0


# Meer und Land zeichnen nur neu, wenn sich ihre Einträge geändert haben (Ausschnitt, Bildmaß, Farbe).
func _untergrund_pruefen() -> void:
	var meer: Array[Zeichenliste.Eintrag] = []
	var land: Array[Zeichenliste.Eintrag] = []
	for e: Zeichenliste.Eintrag in _bild.zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_MEER:
			meer.append(e)
		elif e.ebene == Zeichenliste.EBENE_LAND:
			land.append(e)
		else:
			break
	if not _gleich_gezeichnet(meer, _meer_eintraege):
		_meer_eintraege = meer
		_meer.queue_redraw()
	if not _gleich_gezeichnet(land, _land_eintraege):
		_land_eintraege = land
		_land.queue_redraw()


# Ergeben [param a] und [param b] dasselbe Bild? Vergleicht alle Felder, die [method _eintrag_zeichnen] liest.
static func _gleich_gezeichnet(a: Array[Zeichenliste.Eintrag], b: Array[Zeichenliste.Eintrag]) -> bool:
	if a.size() != b.size():
		return false
	for i: int in a.size():
		var x: Zeichenliste.Eintrag = a[i]
		var y: Zeichenliste.Eintrag = b[i]
		if x.quelle != y.quelle or x.form != y.form or x.farbe != y.farbe or x.strich != y.strich \
				or x.groesse != y.groesse or x.breite != y.breite or x.segmente != y.segmente or x.umriss != y.umriss \
				or x.abdeckung != y.abdeckung or x.text != y.text or x.punkte != y.punkte \
				or x.abdeckung_punkte != y.abdeckung_punkte:
			return false
	return true


func _untergrund_zeichnen(ziel: CanvasItem, eintraege: Array[Zeichenliste.Eintrag]) -> void:
	var schrift: Font = get_theme_default_font()
	for e: Zeichenliste.Eintrag in eintraege:
		_eintrag_zeichnen(e, schrift, ziel)


func _rumpf_milli() -> int:
	if _bild == null or _bild.zeichenliste == null:
		return 0
	var eigen: bool = false
	var fremd: bool = false
	var flaeche: Rect2 = _bild.kartenflaeche
	for e: Zeichenliste.Eintrag in _bild.zeichenliste.eintraege():
		if e.form != Zeichenliste.FORM_RUMPF or e.punkte.is_empty():
			continue
		if flaeche.size != Vector2.ZERO and not (flaeche.has_area() and flaeche.has_point(e.punkte[0])):
			continue
		if e.ebene == Zeichenliste.EBENE_FAHRENDE_EIGENE:
			eigen = true
		elif e.ebene == Zeichenliste.EBENE_FAHRENDE_FREMDE:
			fremd = true
	return KarteTakt.rumpf_milli(eigen, fremd, _bild.bewegung_reduziert, _werte)


func _uebergang_laeuft() -> bool:
	return _wechsel_laeuft() or (_ausschnitt != null and _ausschnitt.laeuft()) or _abdeckung.laeuft() \
			or _lauf_zustand.laeuft() or _folgen.laeuft() or not _marken_aus.is_empty() or not _schwinden.is_empty()


func _uebergaenge_beenden() -> void:
	_wechsel_start_ms = -1
	_namen_vorher.clear()
	if _ausschnitt != null and _ausschnitt.laeuft() and _ausschnitt_lief:
		_ausschnitt.ans_ende()
	if _abdeckung_lief:
		_abdeckung.ans_ende()
	if _lauf_ende_lief:
		_lauf_zustand.anteil.ans_ende()
	if _folgen_lief:
		_folgen.ans_ende()


# Meldet dem Host im Bild N, ob die Karte in N+1 zeichnet (Übergang, Ziehen, erzwungen oder fälliger Takt).
func _ankuendigen(delta_ms: float) -> void:
	if _host == null:
		return
	var ja: bool = _uebergang_laeuft() or _lauf_zustand.an or (_eingabe != null and _eingabe.zieht()) \
			or (_seams != null and _seams.erzwungen()) or _takt.bald(delta_ms, bildrate_milli())
	_host.zeichnen_angekuendigt(ja)


# Sichtbarer Inhalt der Zeichenliste ohne die Lage fahrender Rümpfe und Heckwellen: Die bewegt nur der Takt.
func _sichtbare_signatur(b: KarteBild) -> int:
	var teile: Array = [b.bewegung_reduziert]
	for e: Zeichenliste.Eintrag in b.zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FAHRENDE_EIGENE or e.ebene == Zeichenliste.EBENE_FAHRENDE_FREMDE:
			teile.append([e.ebene, e.quelle, e.form])
		else:
			teile.append([e.ebene, e.quelle, e.form, e.punkte, e.farbe, e.text, e.groesse, e.strich, e.abdeckung,
					e.abdeckung_punkte])
	return hash(teile)


## Kartenfläche des letzten Bildes in dp (Regel 3; gesperrte Ränder außerhalb, Story 007); leer vor dem ersten Bild.
func kartenflaeche() -> Rect2:
	return _bild.kartenflaeche if _bild != null else Rect2()


# Zeichnet nur aus der Zeichenliste des letzten Bildes (Regel 8); keine Lesesicht, kein Snapshot. Meer und Land (Ebenen 1
# und 2) zeichnen die eigenen CanvasItems dahinter.
func _draw() -> void:
	if _bild == null or _bild.zeichenliste == null:
		return
	var schrift: Font = get_theme_default_font()
	_wellen_aufrufe = 0
	_wellen_marken = 0
	var wellen_fertig: bool = false
	var eintraege: Array[Zeichenliste.Eintrag] = _bild.zeichenliste.eintraege()
	for e: Zeichenliste.Eintrag in eintraege:
		if e.ebene <= Zeichenliste.EBENE_LAND:
			continue
		if KarteWellen.ist_welle(e.form):
			# Alle Heckwellen des Bildes in einem Aufruf an der Stelle der ersten Marke (Schiffe AC-62): Sie liegen damit
			# unter allen Rümpfen ihrer Ebene, nicht nur unter dem eigenen.
			if not wellen_fertig:
				wellen_fertig = true
				_wellen_zeichnen(eintraege)
			continue
		_eintrag_zeichnen(e, schrift, self)


# Ein Zeichenaufruf (Dreiecks-Array) für alle Marken der Heckwellen in [param eintraege].
func _wellen_zeichnen(eintraege: Array[Zeichenliste.Eintrag]) -> void:
	var g: KarteWellen = KarteWellen.bauen(eintraege, _werte.petrol)
	_wellen_marken = g.marken
	if g.leer():
		return
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), g.indizes, g.punkte, g.farben)
	_wellen_aufrufe += 1


## Zahl der Zeichenaufrufe für Heckwellen im letzten `_draw` (Schiffe AC-62: höchstens 1); für Tests und Messungen.
func wellen_aufrufe() -> int:
	return _wellen_aufrufe


## Zahl der Marken der Heckwellen im letzten `_draw`; für Tests und Messungen.
func wellen_marken() -> int:
	return _wellen_marken


## Deckkraft-Anteil der Zier (Regel 17): 1 ohne Abdeckung, unter einer vollen Abdeckung `zier_abdeckung`; dazwischen gleitet
## er mit der Abdeckung.
func zier_deckkraft() -> float:
	if _abdeckung.art == KarteAbdeckung.ART_KEINE:
		return 1.0
	var voll: float = _werte.einstieg_deckkraft if _abdeckung.art == KarteAbdeckung.ART_EINSTIEG else _werte.abdeckung_deckkraft
	return lerpf(1.0, _werte.zier_abdeckung, clampf(_abdeckung.deckkraft.jetzt() / voll, 0.0, 1.0))


## Kran und Container im letzten Bild (Regel 19; Story 027): je Hafen einer eigenen Linie mit freiem Platz, nur in der
## Nahsicht; leer im Lauf.
func kai_zier() -> Array[KarteKaiZier.Kai]:
	return _bild.kai if _bild != null else [] as Array[KarteKaiZier.Kai]


# Platzsuche nach dem Platzwahl-Lauf, mit demselben Budget und derselben Anmeldung im Bild davor; bis dahin fehlt die Zier.
func _kai_suchen() -> void:
	if _kai_suche == null:
		return
	if _kai_angemeldet:
		_kai_angemeldet = false
		_kai_suche.schritt(_werte, _platzwahl_bild_us, _messgeraet if _messgeraet.is_valid() else Time.get_ticks_usec)
	if _kai_suche.fertig():
		_kai_plaetze = _kai_suche.plaetze
		_kai_suche = null
		return
	if _host != null:
		_host.bildkosten_anmelden(_platzwahl_bild_us)
	_kai_angemeldet = true


# Wellen und Brandung nach einer neuen Platzwahl, nach der Suche von Kran und Container, mit demselben Budget. Bis zum Ende
# gilt der alte Stand.
func _meer_suchen() -> void:
	if _platzwahl == null or _kai_suche != null or _weltdaten == null:
		return
	if _platzwahl != _meer_platzwahl:
		_meer_platzwahl = _platzwahl
		_meer_suche = _meer_suche_neu()
		_meer_angemeldet = false
	if _meer_suche == null:
		return
	if _meer_angemeldet:
		_meer_angemeldet = false
		_meer_suche.schritt(_werte, _platzwahl_bild_us, _messgeraet if _messgeraet.is_valid() else Time.get_ticks_usec)
	if _meer_suche.fertig():
		_meer_zier.suche_setzen(_meer_suche)
		_meer_suche = null
		return
	if _host != null:
		_host.bildkosten_anmelden(_platzwahl_bild_us)
	_meer_angemeldet = true


# Routen, Bahnenbänder und Sperren des letzten Bildes im Referenzraum; `null` ohne Küsten.
func _meer_suche_neu() -> KarteMeerZier.Suche:
	if _weltdaten.land_umrisse().is_empty() or _bild.transform_ruhe == null:
		return null
	if _meer_grund == null:
		_meer_grund = KarteMeerZier.Grund.neu(_weltdaten.land_umrisse())
	var m: float = _bild.transform_ruhe.massstab
	var routen: Array[PackedVector2Array] = []
	var baender: Array[PackedVector2Array] = []
	for r: EbeneLinien.Route in _routen_lesen(_bild.snapshot):
		var punkte: PackedVector2Array = EbeneLinien.polylinie(r, _weltdaten.bogen, _weltdaten.hafen_lage)
		if punkte.size() < 2:
			continue
		routen.append(punkte)
		if r.besitzer == _weltdaten.spieler:
			baender.append(versetzt(punkte, (_werte.eigene_strich + _werte.bahnenband) * 0.5 / m))
	var sperren: Array[Rect2] = []
	for h: int in _platzwahl.ergebnisse:
		var ort: Vector2 = _weltdaten.hafen_lage(h) as Vector2
		var erg: PlatzwahlHafen.Ergebnis = _platzwahl.ergebnisse[h]
		var felder: Array[Rect2] = erg.plaetze.duplicate()
		if erg.reede_sektor >= 0:
			felder.append(PlatzwahlHafen.reede_feld(Vector2.ZERO, erg.reede_sektor, _werte, KarteKaiZier.REEDE_ZEILEN))
		for f: Rect2 in felder:
			sperren.append(Rect2(ort + f.position / m, f.size / m))
	# Was sonst gerade im Bild steht: Zahlen an Rümpfen, Kerben.
	for s: KarteKielwasser.Sperre in _zier_sperren():
		var masse: Vector2 = s.rechteck.size / m
		sperren.append(Rect2(_bild.transform.nach_referenz(s.rechteck.get_center()) - masse * 0.5, masse))
	return KarteMeerZier.Suche.starten(_meer_grund, routen, baender, sperren, m, _werte)


func _kai_lesen(b: KarteBild) -> Array[KarteKaiZier.Kai]:
	var aus: Array[KarteKaiZier.Kai] = []
	if _weltdaten == null or _ausschnitt == null or not _ausschnitt.nah or _lauf_zustand.sichtbar():
		return aus
	var fracht: FrachtLesesicht = _sicht(b.snapshot, SICHT_FRACHT) as FrachtLesesicht
	for h: int in _kai_plaetze:
		var k: KarteKaiZier.Kai = KarteKaiZier.Kai.new()
		k.hafen = h
		k.mitte = b.transform.nach_bild(_weltdaten.hafen_lage(h) as Vector2) + _kai_plaetze[h]
		k.seite = 1.0 if _kai_plaetze[h].x >= 0.0 else -1.0
		if fracht != null:
			k.kisten = KarteKaiZier.kisten(fracht.wartend_gesamt(h) - _wartend_ohne_weg(fracht, h), _werte)
		aus.append(k)
	return aus


# Kran und Container zeichnen nur neu, wenn sich Zahl, Platz, Farbe oder Deckkraft geändert haben.
func _kai_pruefen() -> void:
	var schluessel: int = 0
	if not _bild.kai.is_empty():
		var teile: Array = [_bild.hausfarbe, zier_deckkraft()]
		for k: KarteKaiZier.Kai in _bild.kai:
			teile.append([k.hafen, k.mitte, k.kisten])
		schluessel = hash(teile)
	if schluessel != _kai_gezeichnet:
		_kai_gezeichnet = schluessel
		_kai_knoten.queue_redraw()


## Striche des Kielwassers im letzten Bild (Regel 20; Story 028): neben fahrenden eigenen Rümpfen, leer bei reduzierter
## Bewegung und im Lauf.
func kielwasser() -> Array[KarteKielwasser.Strich]:
	var aus: Array[KarteKielwasser.Strich] = []
	if _bild == null or _bild.zeichenliste == null or _bild.bewegung_reduziert or _lauf_zustand.sichtbar():
		return aus
	var sperren: Array[KarteKielwasser.Sperre] = []
	var gelesen: bool = false
	for e: Zeichenliste.Eintrag in _bild.zeichenliste.eintraege():
		if e.ebene != Zeichenliste.EBENE_FAHRENDE_EIGENE or e.form != Zeichenliste.FORM_RUMPF:
			continue
		if not gelesen:
			gelesen = true
			sperren = _zier_sperren()
		aus.append_array(KarteKielwasser.striche(e.punkte[0], e.punkte[1], e.groesse, e.breite,
				EbeneRumpf.heckwelle_phase(e.quelle, _bild.sicht_ms, int(_werte.heckwelle_ms)),
				_bild.rumpf_wege.get(e.quelle, 0.0), sperren, _werte))
	return aus


# Namen, Zahlen, Frachtpunkte, Marken und Kerben des letzten Bildes: Zu ihnen hält Zier `zier_luft` Abstand (Regel 17).
func _zier_sperren() -> Array[KarteKielwasser.Sperre]:
	var aus: Array[KarteKielwasser.Sperre] = []
	var schrift: Font = get_theme_default_font()
	for e: Zeichenliste.Eintrag in _bild.zeichenliste.eintraege():
		if e.punkte.is_empty() or not (e.form == Zeichenliste.FORM_TEXT or e.ebene == Zeichenliste.EBENE_FRACHTPUNKTE
				or e.ebene == Zeichenliste.EBENE_BESCHRIFTUNG or e.ebene == Zeichenliste.EBENE_ENGPASS):
			continue
		if e.form == Zeichenliste.FORM_KREIS or e.form == Zeichenliste.FORM_RING:
			aus.append(KarteKielwasser.Sperre.rund(e.punkte[0], (e.groesse + e.strich) * 0.5))
		else:
			aus.append(KarteKielwasser.Sperre.eckig(_eintrag_rechteck(e, schrift)))
	for k: KarteTreffer.Kerbe in kerben():
		aus.append(KarteKielwasser.Sperre.rund(k.mitte, _werte.kerbe_b * 0.5))
	return aus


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
# Bild, in dem der Tipp endet (Story 008). Im Lauf meldet ein Tipp nur [signal tipp_im_lauf] (Story 014, AC-23).
func _tipp(bildpunkt: Vector2) -> void:
	if _lauf_zustand.an:
		tipp_im_lauf.emit()
		return
	if _bild == null:
		return
	# Tipp während Einsetzen oder Schließ-Folge: im nächsten Bild steht das Schlussbild (Story 015, AC-42).
	_folgen_schliessen()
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
## Log-Position des Eintrags). Ohne Kerbe im Snapshot gibt es kein Ziel Kerbe (Story 008, AC-45). Vorgabe seit Story 022:
## die Kerben, die die Karte aus der Lesesicht des Nachweises selbst zeichnet ([method kerben]); ein ungültiges Callable
## stellt die Vorgabe wieder her.
func kerben_quelle_setzen(quelle: Callable) -> void:
	_kerben_quelle = quelle if quelle.is_valid() else _kerben_aus_bild


## Kerben des letzten Bildes in Bild-dp: Mitte ist die Spitze des V-Knicks, Kennung die Log-Position des Eingriffs
## (Story 022). Leer ohne Nachweis im Schlussbild. Die Liste gehört der Karte; nicht ändern.
func kerben() -> Array[KarteTreffer.Kerbe]:
	return _kerben_bild


## Ruf von 17 (Story 021, neu; mit der EO abzustimmen): die gewählte, noch nicht bestätigte Prognose. [param art] ist
## [constant WAHL_LINIE] (Kennung = Linie) oder [constant WAHL_HAFEN] (Kennung = Hafen, Grundsatz-Bogen),
## [param stufe_idx] die Stufe des Kandidaten (−3 bis +3) aus der Lesesicht der Prognose. Die gewählte Bahn liegt außen,
## hinter den bestätigten. [constant WAHL_KEINE] oder Stufe 0 („kaum Wirkung“) zeichnet keine gewählte Bahn.
func prognose_wahl(art: StringName, kennung: int, stufe_idx: int) -> void:
	_prognose_wahl = [art, kennung, stufe_idx]
	queue_redraw()


# Vorgabe-Lieferant der Kerben: die Kerben des letzten Bildes, zurück in den Referenzraum.
func _kerben_aus_bild(_snapshot: Snapshot) -> Array[KarteTreffer.Kerbe]:
	var aus: Array[KarteTreffer.Kerbe] = []
	if _bild == null or _bild.transform == null:
		return aus
	for k: KarteTreffer.Kerbe in _kerben_bild:
		aus.append(KarteTreffer.Kerbe.neu(_bild.transform.nach_referenz(k.mitte), k.kennung))
	return aus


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
	var schiff_linie: Callable = _schiff_linie_fn(_bild.snapshot)
	var ziele: KarteTreffer.Ziele = KarteTreffer.ziele_aus(_bild.zeichenliste, schiff_linie, bp_haefen, bp_linien, kerben,
			_bild.transform)
	return KarteTreffer.bewerten(bildpunkt, ziele, _werte)


# `func(schiff: int) -> int` mit der Linie des Schiffs aus der Lesesicht von Schiffe und Reisen zu [param snapshot]; ein Rumpf
# unzugeteilt oder in Überführung hat keine (0, Regel 15).
func _schiff_linie_fn(snapshot: Snapshot) -> Callable:
	var schiffe: SchiffeLesesicht = _sicht(snapshot, SICHT_SCHIFFE) as SchiffeLesesicht
	var linie_je_schiff: Dictionary[int, int] = {}
	if schiffe != null:
		for s: SchiffeLesesicht.SchiffSicht in schiffe.schiffe():
			var ohne: bool = s.zustand == SchiffeLesesicht.ZUSTAND_UNZUGETEILT or s.zustand == SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG
			linie_je_schiff[s.quelle] = 0 if ohne else s.linie
	return func(schiff: int) -> int: return linie_je_schiff.get(schiff, 0)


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
	# Heckwelle und Kielwasser hören sofort auf (TR-karte-011); Übergänge gelten ab dem nächsten.
	queue_redraw()
	_kielwasser.queue_redraw()


## Ruf von 17: Nahsicht einschalten (Regel 5; Story 010). Mitte ist die zuletzt angetippte Lage dieses Besuchs (Hafen
## oder Linienpunkt), sonst die Mitte der Welt, danach geklemmt. Wechsel in `ausschnitt_ms`, bei reduzierter Bewegung
## sofort. Meldet [signal ausschnitt_zustand]. Steht die Nahsicht schon oder läuft ein Zeitraffer, ohne Wirkung (AC-23).
func nah() -> void:
	if _ausschnitt == null or _ausschnitt.nah or _lauf_zustand.an:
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
	_besuch_offen = true
	_letzter_tipp_ref = null
	if _ausschnitt == null:
		return
	var war_nah: bool = _ausschnitt.nah
	_ausschnitt.wechsel_beginnen(false, 0)
	if war_nah:
		ausschnitt_zustand.emit(false, _ausschnitt.versatz_nah)
	queue_redraw()


## Ruf von 17: Fokus auf die Brennpunkte [param elemente] (Regel 12; Story 011). Ein Element ist `[kennung, ort]` (wie
## im Treffer `brennpunkt`, `ort` ist `BRENNPUNKT_ORT_*`) oder eine Kennung allein; die gilt als Hafen, wenn die
## Brennpunkt-Quelle sie unter den Häfen führt oder ein Hafen mit ihr bekannt ist (Weltdaten oder Kern im Bild), sonst als
## Linie. Frei bleiben
## ein Hafen samt Name, Marke und Frachtpunkten, eine Linie samt ihren Rümpfen und den Kernen und Namen ihrer Häfen. Die
## Abdeckung blendet in `abdeckung_ms` auf `abdeckung_deckkraft`; der letzte Ruf gilt. `fokus([])` beendet nur einen Fokus.
func fokus(elemente: Array) -> void:
	if _lauf_zustand.an:
		# Lauf schließt alle anderen Darstellungen aus (States „Darstellung“; Story 014).
		return
	if elemente.is_empty():
		_abdeckung_beenden(KarteAbdeckung.ART_FOKUS)
		return
	_abdeckung_setzen(KarteAbdeckung.ART_FOKUS, _werte.abdeckung_deckkraft)
	var bp_haefen: PackedInt64Array = PackedInt64Array()
	var bp_linien: PackedInt64Array = PackedInt64Array()
	if _brennpunkte_quelle.is_valid() and _bild != null:
		var d: Dictionary = _brennpunkte_quelle.call(_bild.snapshot) as Dictionary
		bp_haefen = PackedInt64Array(d.get("haefen", PackedInt64Array()))
		bp_linien = PackedInt64Array(d.get("linien", PackedInt64Array()))
	for el: Variant in elemente:
		var kennung: int = 0
		var ist_hafen: bool = false
		if el is PackedInt64Array or el is Array:
			var paar: Array = Array(el)
			if paar.is_empty():
				continue
			kennung = int(paar[0])
			ist_hafen = paar.size() < 2 or int(paar[1]) == BRENNPUNKT_ORT_HAFEN
		elif el is int:
			kennung = el as int
			ist_hafen = bp_haefen.has(kennung) or (not bp_linien.has(kennung) and _hafen_bekannt(kennung))
		else:
			continue
		if ist_hafen:
			_abdeckung.frei_haefen[kennung] = true
		else:
			_linie_freistellen(kennung)


# `true`, wenn die Weltdaten einen Hafen [param hafen] mit Lage kennen oder das letzte Bild seinen Kern zeigt.
func _hafen_bekannt(hafen: int) -> bool:
	if _weltdaten != null and _weltdaten.hafen_lage(hafen) != null:
		return true
	if _bild != null and _bild.zeichenliste != null:
		for e: Zeichenliste.Eintrag in _bild.zeichenliste.eintraege():
			if e.ebene == Zeichenliste.EBENE_HAFEN and e.form == Zeichenliste.FORM_KREIS and e.quelle == hafen:
				return true
	return false


# Stellt Linie [param linie] frei: Route, Rümpfe und die Kerne und Namen ihrer Häfen.
func _linie_freistellen(linie: int) -> void:
	_abdeckung.frei_linien[linie] = true
	if _bild == null:
		return
	for r: EbeneLinien.Route in _routen_lesen(_bild.snapshot):
		if r.quelle == linie:
			for h: int in r.haefen:
				_abdeckung.frei_kerne[h] = true


# Neue Abdeckung der Art [param art] mit Deckkraft [param ziel] (der letzte Ruf gilt); Übergang `abdeckung_ms`, bei
# reduzierter Bewegung sofort. Der Auto-Versatz wird neu gerechnet.
func _abdeckung_setzen(art: StringName, ziel: float) -> void:
	# Kommt während einer Folge ein Abdeckungs-Ruf, steht zuerst das Schlussbild, dann gilt der Ruf (Story 015).
	_folgen_schliessen()
	_abdeckung.setzen(art, ziel, _uebergang_ms(_werte.abdeckung_ms))
	_versatz_offen = true
	queue_redraw()


func _abdeckung_beenden(art: StringName) -> void:
	if _abdeckung.beenden(art, _uebergang_ms(_werte.abdeckung_ms)):
		_versatz_offen = true
		queue_redraw()


func _uebergang_ms(ms: float) -> int:
	return 0 if _bewegung_reduziert(_bild.lage if _bild != null else null) else int(ms)


## Abdeckung der Karte (Art, Freistellung, Deckkraft, Auto-Versatz; Stories 011 bis 013).
func abdeckung() -> KarteAbdeckung:
	return _abdeckung


## Setzt die Quelle der Bahnen, die das Rückkehr-Halbblatt im Block NACHWEIS zeigt: `func(snapshot: Snapshot) ->
## Array[PackedVector2Array]` mit Polylinien im Referenzraum (Regel 7, Nachzug Zeitraffer). Ohne Quelle liest die Karte die
## Bahnen selbst aus der Lesesicht des Nachweises (Fenster Bereit oder Gesehen, Route der Linie jeder Zeile mit Bahn; mit
## der Zeitraffer-Session abgestimmt, Story 015). Ohne Bahn verschiebt das Halbblatt die Karte nicht (Story 011).
func nachweis_bahnen_quelle_setzen(quelle: Callable) -> void:
	_nachweis_bahnen_quelle = quelle
	_versatz_offen = true


## Fokus-Rechteck des letzten Bildes in Bildschirm-dp ohne Auto-Versatz: Hülle aller freigestellten Einträge der Ebenen 3
## bis 12 samt Namen (Formel `auto_versatz`); leer ohne Abdeckung.
func fokus_rechteck() -> Rect2:
	if _bild == null or _bild.zeichenliste == null or _abdeckung.art == KarteAbdeckung.ART_KEINE:
		return Rect2()
	var schiff_linie: Callable = _schiff_linie_fn(_bild.snapshot)
	var schrift: Font = get_theme_default_font()
	var huelle: Rect2 = Rect2()
	var leer: bool = true
	for e: Zeichenliste.Eintrag in _bild.zeichenliste.eintraege():
		if e.ebene < Zeichenliste.EBENE_FREMDE_LINIEN or e.ebene > Zeichenliste.EBENE_ENGPASS:
			continue
		if not _abdeckung.frei(e, schiff_linie):
			continue
		var r: Rect2 = _eintrag_rechteck(e, schrift)
		huelle = r if leer else huelle.merge(r)
		leer = false
	if leer:
		return Rect2()
	huelle.position.y -= _bild.versatz_dy
	return huelle


# Hülle der Bahnen aus der Quelle der Nachweise in Bildschirm-dp ohne Auto-Versatz; leer ohne Bahn.
func _bahnen_rechteck(b: KarteBild) -> Rect2:
	var bahnen: Array = _nachweis_bahnen_quelle.call(b.snapshot) as Array if _nachweis_bahnen_quelle.is_valid() \
			else _nachweis_bahnen(b.snapshot)
	var punkte: PackedVector2Array = PackedVector2Array()
	for bahn: PackedVector2Array in bahnen:
		punkte.append_array(b.transform.punkte_nach_bild(bahn))
	if punkte.is_empty():
		return Rect2()
	var huelle: Rect2 = Rect2(punkte[0], Vector2.ZERO)
	for p: Vector2 in punkte:
		huelle = huelle.expand(p)
	huelle.position.y -= b.versatz_dy
	return huelle


# Rechteck eines Eintrags in Bild-dp (Kreis, Ring und Rumpf um ihre Mitte, Linie um ihre Punkte, Text ab der Grundlinie).
func _eintrag_rechteck(e: Zeichenliste.Eintrag, schrift: Font) -> Rect2:
	if e.punkte.is_empty():
		return Rect2()
	match e.form:
		Zeichenliste.FORM_KREIS, Zeichenliste.FORM_RING, Zeichenliste.FORM_RUMPF:
			var halb: float = e.groesse * 0.5 + e.strich * 0.5
			return Rect2(e.punkte[0] - Vector2.ONE * halb, Vector2.ONE * 2.0 * halb)
		Zeichenliste.FORM_LINIE:
			var r: Rect2 = Rect2(e.punkte[0], Vector2.ZERO)
			for p: Vector2 in e.punkte:
				r = r.expand(p)
			return r.grow(e.strich * 0.5)
		Zeichenliste.FORM_TEXT:
			var breite: float = _text_breite(e.text, int(roundf(e.groesse)), schrift)
			return Rect2(e.punkte[0] - Vector2(0.0, e.groesse), Vector2(breite, e.groesse * 1.2))
		Zeichenliste.FORM_FLAECHE:
			return Rect2(e.punkte[0], e.punkte[1] if e.punkte.size() > 1 else Vector2.ZERO).abs()
		Zeichenliste.FORM_MARKE, Zeichenliste.FORM_LAND:
			var m: Rect2 = Rect2(e.punkte[0], Vector2.ZERO)
			for p: Vector2 in e.punkte:
				m = m.expand(p)
			return m.grow(e.strich * 0.5)
	return Rect2(e.punkte[0], Vector2.ZERO)


func _text_breite(text: String, groesse: int, schrift: Font) -> float:
	if schrift != null:
		return schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x
	return float(text.length() * groesse) * 0.6


# Auto-Versatz (Regel 7, Formel `auto_versatz`): Ziel neu, wenn Sheet, Halbblatt, Abdeckung oder Bildmaß sich geändert
# haben. Ein offenes Halbblatt richtet sich nach den Bahnen der Nachweise, sonst ein offenes Sheet nach der Freistellung;
# ohne beides ist `dy` 0. Übergang `versatz_ms` ease-out, bei reduzierter Bewegung und nach Bildmaß-Änderung sofort.
func _versatz_pruefen(b: KarteBild) -> void:
	if not _versatz_offen:
		return
	_versatz_offen = false
	var ziel: float = _versatz_ziel(b)
	var dauer: int = 0 if _versatz_sofort or b.bewegung_reduziert else int(_werte.versatz_ms)
	_versatz_sofort = false
	if dauer == 0 or not is_equal_approx(ziel, _abdeckung.dy.ziel):
		_abdeckung.dy.setzen(ziel, dauer)


func _versatz_ziel(b: KarteBild) -> float:
	var kf: Rect2 = b.kartenflaeche
	if not kf.has_area():
		return 0.0
	var oben: float = INF
	var r: Rect2 = Rect2()
	if _offen(_halbblatt_oben):
		oben = _halbblatt_oben
		r = _bahnen_rechteck(b)
	elif _offen(_sheet_oben) and _abdeckung.aktiv():
		oben = _sheet_oben
		r = fokus_rechteck()
	if oben == INF or (r.size == Vector2.ZERO and r.position == Vector2.ZERO):
		return 0.0
	return KarteFormeln.auto_versatz(r.position.y, r.end.y, kf.position.y, oben, _werte.fokus_luft)


func _offen(oberkante: float) -> bool:
	return oberkante > 0.0 and _deckt(oberkante)


# Steht ein Blatt mit dieser Oberkante im Bild, auch eines über der ganzen Karte (0)?
func _deckt(oberkante: float) -> bool:
	return oberkante < size.y - ZU_TOLERANZ


# Gemeldete Oberkante [param dp]; ab der Bildhöhe `INF`. So bleibt ein geschlossenes Blatt zu, wenn das Bild später wächst.
func _oberkante(dp: float) -> float:
	return dp if _deckt(dp) else INF


## Ruf von 17: Linienfilter für [param linie] (States „Linienfilter“; Story 012). Abdeckung wie beim Fokus; frei bleiben
## die Linie, ihre Rümpfe, Kerne und Namen ihrer Häfen und deren Frachtpunkte. [member KarteAbdeckung.filter_linie] nennt die
## Linie, deren Ladung die Frachtpunkte zeigen (Story 020). `linienfilter(-1)` beendet nur einen Linienfilter, in 200 ms.
func linienfilter(linie: int) -> void:
	if _lauf_zustand.an:
		# Lauf schließt alle anderen Darstellungen aus (States „Darstellung“; Story 014).
		return
	if linie < 0:
		_abdeckung_beenden(KarteAbdeckung.ART_LINIENFILTER)
		return
	_abdeckung_setzen(KarteAbdeckung.ART_LINIENFILTER, _werte.abdeckung_deckkraft)
	_abdeckung.filter_linie = linie
	_linie_freistellen(linie)
	for h: int in _abdeckung.frei_kerne:
		_abdeckung.frei_fracht[h] = true


## Ruf von 17: Hafenauswahl für [param hafen] beim Öffnen des Hafen-Panels (States „Hafenauswahl“; Story 012). Abdeckung wie
## beim Fokus; frei bleiben der Hafen samt Name, Marke und Frachtpunkten und die eigenen Routen, die ihn anlaufen (ohne ihre
## Rümpfe). `hafenauswahl(-1)` beendet nur eine Hafenauswahl, in 200 ms.
func hafenauswahl(hafen: int) -> void:
	if _lauf_zustand.an:
		# Lauf schließt alle anderen Darstellungen aus (States „Darstellung“; Story 014).
		return
	if hafen < 0:
		_abdeckung_beenden(KarteAbdeckung.ART_HAFENAUSWAHL)
		return
	_abdeckung_setzen(KarteAbdeckung.ART_HAFENAUSWAHL, _werte.abdeckung_deckkraft)
	_abdeckung.frei_haefen[hafen] = true
	if _bild == null or _weltdaten == null:
		return
	for r: EbeneLinien.Route in _routen_lesen(_bild.snapshot):
		if r.besitzer == _weltdaten.spieler and r.haefen.has(hafen):
			_abdeckung.frei_routen[r.quelle] = true


## Ruf von 17: Hafenwahl (States „Hafenwahl“; Story 012; Signatur mit der EO abgestimmt). [param form]:
## `waehlen` (Linie anlegen): alle Häfen frei, [param hohl] (nicht erschlossen) hohl, [param haefen] tragen in ihrer
## Reihenfolge die Ziffern 1 bis 4. `ein_hafen` (Schiffs- und Kaikauf): alle Häfen frei, [param hohl] (nicht wählbar) hohl,
## `haefen[0]` trägt einen Ring. `nur_zeigen` (Region erschließen): nur [param haefen] frei, hohl, mit Namen, ohne Ziffern.
## Abdeckung wie bei der Hafenauswahl; die Kennzeichnung sind eigene Einträge in Ebene 11 und ändert keine Platzwahl.
## Treffer meldet die Karte unverändert (Regel 15). Ende ist nur die Form `&""` (`Hafenwahl.FORM_KEINE`); es
## beendet nur eine Hafenwahl, in 200 ms. „Wählen“ ohne Folge und ohne hohle Häfen beginnt eine Hafenwahl.
func hafenwahl(haefen: PackedInt64Array, form: StringName = &"waehlen", hohl: PackedInt64Array = PackedInt64Array()) -> void:
	if _lauf_zustand.an:
		# Lauf schließt alle anderen Darstellungen aus (States „Darstellung“; Story 014).
		return
	if form == &"":
		_abdeckung_beenden(KarteAbdeckung.ART_HAFENWAHL)
		return
	_abdeckung_setzen(KarteAbdeckung.ART_HAFENWAHL, _werte.abdeckung_deckkraft)
	_abdeckung.hafenwahl_form = form
	_abdeckung.hafenwahl_haefen = haefen.duplicate()
	_abdeckung.hafenwahl_hohl = hohl.duplicate()
	if form == KarteAbdeckung.FORM_NUR_ZEIGEN:
		for h: int in haefen:
			_abdeckung.frei_kerne[h] = true
	elif _weltdaten != null:
		for h: int in _weltdaten.haefen:
			_abdeckung.frei_kerne[h] = true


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


## Meldung von 17: Oberkante des Sheets in dp (Regel 7; Story 011). Die Bildhöhe oder mehr heißt: kein Sheet. Bei offenem
## Sheet verschiebt sich die Karte so, dass das Fokus-Rechteck der Freistellung darüber liegt (Formel `auto_versatz`).
func sheet_oberkante(dp: float) -> void:
	if _offen(dp) and not _offen(_sheet_oben):
		_folgen_schliessen()
	_sheet_oben = _oberkante(dp)
	_versatz_offen = true
	queue_redraw()


## Ruf von 16 beim Öffnen: Zeitraffer läuft (States „Lauf (Zeitraffer)“; Story 014). `lauf(true)` beginnt einen Besuch in der
## Übersicht (Story 010), beendet jede Abdeckung und jeden Einstieg ohne Übergang und zeigt die Karte auf Petrol-Tief,
## waagrecht gestaucht für den Streifen (Formel `stauchung_x`), ohne Bahnen, Frachtpunkte, Namen, Marken und Heckwelle.
## Im Lauf wirken „Nah“ und die Abdeckungs-Rufe nicht; ein Tipp meldet nur [signal tipp_im_lauf]. Ein zweites `lauf(true)`
## ohne `ende()` dazwischen (lange Pause, Zeitraffer) beendet den alten Lauf ohne Einsetz-Folge und beginnt einen neuen Lauf
## samt Besuch; die gezeigte Zeit gilt erst wieder nach `t_lauf`. `lauf(false)` beendet nur die Lauf-Darstellung (wie das
## Ende, ohne neuen Besuch); 16 ruft danach `ende()`.
func lauf(an: bool) -> void:
	if not an:
		_lauf_beenden()
		return
	_besuch_beginnen()
	_lauf_offen = true
	_lauf_zustand.beginnen()
	_lauf_ende_lief = false
	# Ein neuer Lauf beendet jede Folge ohne Meldung (der Zeitraffer beginnt neu).
	_folgen.ans_ende()
	_folgen.phase = KarteFolgen.PHASE_KEINE
	_folgen.rueckkehr = false
	_folgen_schluss_erzwungen = false
	_folge_melden = false
	_abdeckung.leeren_sofort()
	_einstieg_art = &""
	_einstieg_rechteck = Rect2()
	_versatz_offen = true
	_versatz_sofort = true
	queue_redraw()


## Meldung von 16 je Bild im Lauf: gezeigte Zeit [param t] in Spielsekunden. Die Rümpfe stehen nach `rumpf_ort` zu dieser
## Zeit (Story 004); außerhalb eines Laufs ohne Wirkung.
func t_lauf(t: int) -> void:
	_lauf_zustand.zeit_setzen(t)


## Meldung von 16: Ende, nach dem Lauf, nach dem Aufholen oder ohne Lauf; 16 ruft sie immer (Story 014/015). Folgt sie auf
## einen Lauf, fährt die Karte in `lauf_ende_ms` auf volle Breite und Petrol-Grund (bei reduzierter Bewegung sofort), und
## der Besuch aus `lauf(true)` gilt weiter. Ohne vorherigen Lauf beginnt sie einen Besuch in der Übersicht (Story 010).
## Danach läuft die Einsetz-Folge (States „Rückkehr-Einsetzen“): Marken und Frachtpunkte setzen in `einsetzen_ms` ein, dann
## schließen bereite Nachweise ihre Folge, sofern die Karte frei ist. Ihr Ende meldet die Karte genau einmal mit
## [signal einsetz_folge_beendet]: im Bild des Schlussbilds der letzten Bahn, nach einem Tipp im Bild des Schlussbilds, ohne
## bereiten Nachweis im Bild, in dem die Marken stehen, bei reduzierter Bewegung im ersten Bild.
func ende() -> void:
	var nach_lauf: bool = _lauf_zustand.an
	if not _lauf_offen:
		_besuch_beginnen()
	_lauf_offen = false
	_lauf_beenden()
	_folgen_schluss_erzwungen = false
	_folgen.rueckkehr_beginnen(nach_lauf, _uebergang_ms(_werte.einsetzen_ms))
	_folgen_lief = false
	# Rückkehr-Einsetzen: die Engpass-Marken dieses Besuchs stehen ab jetzt fest (Engpass Visual/Audio, Story 026).
	_marken_neu = true
	# Frachtpunkte setzen mit dem Endstand ein, ohne Schwinden über den Lauf hinweg (Fracht AC-63).
	_fracht_stand.clear()
	_schwinden.clear()
	queue_redraw()


## Laufende Folge (Phase `KarteFolgen.PHASE_*`, Fenster, Fortschritt); Rückkehr-Einsetzen und Schließ-Folge (Story 015).
func folgen() -> KarteFolgen:
	return _folgen


## `true`, wenn die Karte frei ist: kein Lauf, keine Abdeckung (Fokus, Linienfilter, Hafenauswahl, Hafenwahl, Einstieg),
## kein offenes Sheet und kein offenes Halbblatt (States „Nachweis-Folge (im Besuch)“). Eine Schließ-Folge im Besuch beginnt
## zudem erst nach dem ersten `lauf(true)` oder `ende()` von 16.
func frei() -> bool:
	return not _lauf_zustand.sichtbar() and not _abdeckung.aktiv() and not _offen(_sheet_oben) \
			and not _offen(_halbblatt_oben)


# Schlussbild der laufenden Folge erzwingen (Tipp, Abdeckungs-Ruf, Sheet); wirkt ab dem nächsten Bild.
func _folgen_schliessen() -> void:
	if _folgen.phase == KarteFolgen.PHASE_KEINE:
		return
	_folgen_schluss_erzwungen = true
	_folgen.ans_ende()
	if _folgen.phase == KarteFolgen.PHASE_LAUF_ENDE:
		_lauf_zustand.anteil.ans_ende()
	queue_redraw()


# Schaltet die Phasen der Folgen im Bild [param b] weiter. Übergänge ohne Dauer (reduzierte Bewegung, erzwungenes
# Schlussbild) folgen im selben Bild aufeinander. Bei freier Karte beginnt eine Schließ-Folge für bereite Fenster, deren
# Beginn der Host noch nicht erhielt.
func _folgen_pruefen(b: KarteBild) -> void:
	var schluss: bool = b.bewegung_reduziert or _folgen_schluss_erzwungen
	for _i: int in 4:
		match _folgen.phase:
			KarteFolgen.PHASE_LAUF_ENDE:
				if _lauf_zustand.sichtbar():
					return
				_folgen.einsetzen_beginnen(0 if schluss else int(_werte.einsetzen_ms))
			KarteFolgen.PHASE_EINSETZEN:
				if _folgen.einsetzen.laeuft():
					return
				if not _nachweis_beginnen(b, schluss):
					_folgen_ende()
					return
			KarteFolgen.PHASE_NACHWEIS:
				if _folgen.laeuft():
					return
				_folgen_ende()
				return
			_:
				if not _besuch_offen or _lauf_zustand.sichtbar() or not _nachweis_beginnen(b, schluss):
					return


func _folgen_ende() -> void:
	_folgen.phase = KarteFolgen.PHASE_KEINE
	_folgen_schluss_erzwungen = false
	if _folgen.rueckkehr:
		_folgen.rueckkehr = false
		_folge_melden = true


func _folge_meldung_senden() -> void:
	if _folge_melden:
		_folge_melden = false
		einsetz_folge_beendet.emit()


# Beginnt die Schließ-Folge (Schritt 0) für die bereiten Fenster, deren Beginn der Host noch nicht erhielt, sofern die Karte
# frei ist; meldet jedem Fenster genau einmal `nachweis_folge_begonnen(t_z)`. `false` ohne solches Fenster.
func _nachweis_beginnen(b: KarteBild, schluss: bool) -> bool:
	if not frei():
		return false
	var sicht: NachweisLesesicht = _nachweis_sicht(b.snapshot)
	if sicht == null:
		return false
	var t_zs: Array[int] = []
	var bahnen: Array[int] = []
	for f: NachweisLesesicht.FensterSicht in sicht.fenster:
		if f.zustand != NachweisZustand.Wert.BEREIT or _gemeldet.has(f.beginn_s):
			continue
		t_zs.append(f.beginn_s)
		bahnen.append(_bahnen_im_ausschnitt(b, f))
	if t_zs.is_empty():
		return false
	_folgen.nachweis_planen(t_zs, bahnen, schluss, _schliesszeiten, _werte)
	_folgen_lief = false
	for t_z: int in t_zs:
		_gemeldet[t_z] = true
		if _host != null:
			_host.nachweis_folge_begonnen(t_z)
	return true


# Zahl der Bahnen von [param f], die im Ausschnitt (Kartenfläche) von [param b] liegen; eine Bahn außerhalb zählt nicht
# (Schlussbild ohne Animation, kein Nachholen).
func _bahnen_im_ausschnitt(b: KarteBild, f: NachweisLesesicht.FensterSicht) -> int:
	var n: int = 0
	for bahn: PackedVector2Array in _fenster_bahnen(b.snapshot, f):
		for p: Vector2 in bahn:
			if not b.kartenflaeche.has_area() or b.kartenflaeche.has_point(b.transform.nach_bild(p)):
				n += 1
				break
	return n


# Lesesicht des Nachweises zu [param snapshot] über den [LesesichtPort] (ADR-0005 §7, Zeile Karte); null ohne Nachweis.
func _nachweis_sicht(snapshot: Snapshot) -> NachweisLesesicht:
	if _lesesicht == null:
		return null
	return _lesesicht.nachweis_lesen(snapshot) as NachweisLesesicht


# Bahnen der Zeilen von [param f] mit `hat_bahn` als Polylinien im Referenzraum: die eigene Route der Linie `ziel` aus der
# Lesesicht von Liniennetz und Takt. Zeilen ohne bekannte Linie (Grundsatz-Bogen) entfallen (Story 021).
func _fenster_bahnen(snapshot: Snapshot, f: NachweisLesesicht.FensterSicht) -> Array[PackedVector2Array]:
	var aus: Array[PackedVector2Array] = []
	if _weltdaten == null:
		return aus
	var routen: Dictionary[int, EbeneLinien.Route] = {}
	for r: EbeneLinien.Route in _routen_lesen(snapshot):
		# Nachweis nur auf Linien des Spielers (Regel 1, AC-26; KI-Reederei AC-46: keine Kerbe an KI-Linien).
		if EbeneLinien.zeichen_erlaubt(r.besitzer, _weltdaten.spieler):
			routen[r.quelle] = r
	for z: NachweisLesesicht.Zeile in f.zeilen:
		if not z.hat_bahn or not routen.has(z.ziel):
			continue
		var punkte: PackedVector2Array = EbeneLinien.polylinie(routen[z.ziel], _weltdaten.bogen, _weltdaten.hafen_lage)
		if punkte.size() >= 2:
			aus.append(punkte)
	return aus


# Bahnen der Nachweise, die das Rückkehr-Halbblatt im Block NACHWEIS zeigt (Fenster Bereit oder Gesehen), im Referenzraum.
func _nachweis_bahnen(snapshot: Snapshot) -> Array[PackedVector2Array]:
	var aus: Array[PackedVector2Array] = []
	var sicht: NachweisLesesicht = _nachweis_sicht(snapshot)
	if sicht == null:
		return aus
	for f: NachweisLesesicht.FensterSicht in sicht.fenster:
		if f.zustand == NachweisZustand.Wert.BEREIT or f.zustand == NachweisZustand.Wert.GESEHEN:
			aus.append_array(_fenster_bahnen(snapshot, f))
	return aus


# Bahnen der Ebene 6 in Bild-dp (Stories 015, 021, 022): je eigene Route bzw. je Heimathafen (Grundsatz-Bogen) die
# bestätigten Prognose-Bahnen (älteste innen, höchstens 3), die Bahnen der Nachweise (Fenster Bereit oder Gesehen) auf dem
# Platz ihres Eingriffs und außen die gewählte Prognose. Prognose: Messing im Muster und in der Stärke der Stufe. Nachweis:
# vor der Folge die Strichelung der Stufe `sp` (ohne Vorstrich nichts), im Schließen gleitend zu Knochenweiß in
# `nachweis_strich` mit sich schließenden Lücken (ohne Vorstrich über die Deckkraft), im Schlussbild durchgezogen mit einer
# V-Kerbe je ermitteltem Eingriff. „Nicht ermittelt“: weder Strich noch Kerbe. Die Prognose-Bahn eines Eingriffs, den ein
# Nachweis übernommen hat, entfällt. Merkt die Kerben des Bildes für den Treffer.
func _bahnen_zeichen(b: KarteBild) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	_kerben_bild.clear()
	if _weltdaten == null or b.transform == null:
		return aus
	_log_nachlesen()
	var routen: Dictionary[int, PackedVector2Array] = {}
	for r: EbeneLinien.Route in _routen_lesen(b.snapshot):
		# Prognose und Nachweis nur auf Linien des Spielers (Regel 1, AC-26).
		if not EbeneLinien.zeichen_erlaubt(r.besitzer, _weltdaten.spieler):
			continue
		var p: PackedVector2Array = EbeneLinien.polylinie(r, _weltdaten.bogen, _weltdaten.hafen_lage)
		if p.size() >= 2:
			routen[r.quelle] = b.transform.punkte_nach_bild(p)
	var heim: int = _heimathafen(b.snapshot)
	# Schlüssel des Ziels -> Liste von [ordnung (Eingriffs-ID), art ("p" oder "n"), daten].
	var ziele: Dictionary[String, Array] = {}
	var vom_nachweis: Dictionary[int, bool] = {}
	var sicht: NachweisLesesicht = _nachweis_sicht(b.snapshot)
	if sicht != null:
		for f: NachweisLesesicht.FensterSicht in sicht.fenster:
			if f.zustand != NachweisZustand.Wert.BEREIT and f.zustand != NachweisZustand.Wert.GESEHEN:
				continue
			var anteil: float = _folgen.fortschritt(f.beginn_s)
			if anteil < 0.0:
				anteil = 1.0 if _gemeldet.has(f.beginn_s) or f.zustand == NachweisZustand.Wert.GESEHEN else 0.0
			var gruppen: Dictionary[String, Array] = {}
			for z: NachweisLesesicht.Zeile in f.zeilen:
				if not z.hat_bahn:
					continue
				vom_nachweis[z.eingriff_id] = true
				var schluessel: String = _bahn_ziel(z.art, z.ziel, heim)
				if not schluessel.is_empty():
					gruppen.get_or_add(schluessel, []).append(z)
			for schluessel: String in gruppen:
				var zs: Array = gruppen[schluessel]
				var erste: int = (zs[0] as NachweisLesesicht.Zeile).eingriff_id
				for z: NachweisLesesicht.Zeile in zs:
					erste = mini(erste, z.eingriff_id)
				ziele.get_or_add(schluessel, []).append([erste, "n", [f.beginn_s, anteil, zs]])
	var prognose: PrognoseLesesicht = _lesesicht.prognose_lesen(b.snapshot) as PrognoseLesesicht
	if prognose != null:
		for st: PrognoseLesesicht.Strich in prognose.striche:
			if vom_nachweis.has(st.eingriffs_id) or not _log_je_eingriff.has(st.eingriffs_id):
				continue
			var le: LogEintrag = _log_je_eingriff[st.eingriffs_id]
			var linie: Variant = le.nutzdaten.get("linie")
			var schluessel: String = _bahn_ziel(le.art, int(linie) if linie is int or linie is float else 0, heim)
			if not schluessel.is_empty():
				ziele.get_or_add(schluessel, []).append([st.eingriffs_id, "p", st.stufe_idx])
	var wahl: String = ""
	if int(_prognose_wahl[2]) != 0:
		if _prognose_wahl[0] == WAHL_LINIE:
			wahl = "L%d" % int(_prognose_wahl[1])
		elif _prognose_wahl[0] == WAHL_HAFEN:
			wahl = "H%d" % int(_prognose_wahl[1])
		if not wahl.is_empty():
			ziele.get_or_add(wahl, [])
	for schluessel: String in ziele:
		var liste: Array = ziele[schluessel]
		liste.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
		var n: int = mini(liste.size(), EbeneBahnen.BESTAETIGT_MAX)
		for platz: int in n:
			var punkte: PackedVector2Array = _bahn_punkte(b, schluessel, platz, routen)
			if punkte.size() < 2:
				continue
			var eintrag: Array = liste[platz]
			if eintrag[1] == "p":
				aus.append_array(EbeneBahnen.strichelung(int(eintrag[0]), punkte, int(eintrag[2]), _werte.messing, _werte))
			else:
				aus.append_array(_nachweis_bahn(schluessel, punkte, eintrag[2] as Array))
		if schluessel == wahl:
			var punkte: PackedVector2Array = _bahn_punkte(b, schluessel, n, routen)
			if punkte.size() >= 2:
				aus.append_array(EbeneBahnen.strichelung(0, punkte, int(_prognose_wahl[2]), _werte.messing, _werte))
	return aus


# Elemente der Nachweis-Bahn auf [param punkte]; [param daten] = [t_z, Anteil der Folge, Zeilen der Gruppe].
func _nachweis_bahn(schluessel: String, punkte: PackedVector2Array, daten: Array) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	var t_z: int = int(daten[0])
	var p: float = float(daten[1])
	var ermittelt: Array[NachweisLesesicht.Zeile] = []
	var sp: int = 0
	for z: NachweisLesesicht.Zeile in daten[2]:
		if not z.ermittelt:
			continue
		ermittelt.append(z)
		if sp == 0 and z.abstand_da:
			sp = z.sp
	if ermittelt.is_empty():
		return aus
	var w: KarteWerte = _werte
	if p <= 0.0:
		aus.append_array(EbeneBahnen.strichelung(t_z, punkte, sp, w.messing, w))
	elif p < 1.0:
		if sp != 0:
			aus.append_array(EbeneBahnen.strichelung(t_z, punkte, sp, w.messing.lerp(w.knochen_1, p), w, p,
					lerpf(EbeneBahnen.staerke(sp, w), w.nachweis_strich, p)))
		else:
			aus.append(EbeneBahnen.linie(t_z, punkte, w.nachweis_strich, Color(w.knochen_1, p)))
	else:
		var seite: float = EbeneBahnen.SEITE_AUSSEN
		var ks: PackedFloat32Array = EbeneBahnen.kerben_s(punkte, ermittelt.size(), w)
		aus.append(EbeneBahnen.linie(t_z, EbeneBahnen.mit_kerben(punkte, ks, seite, w), w.nachweis_strich, w.knochen_1))
		ermittelt.sort_custom(func(x: NachweisLesesicht.Zeile, y: NachweisLesesicht.Zeile) -> bool:
			return x.eingriff_id < y.eingriff_id)
		for i: int in ermittelt.size():
			var le: LogEintrag = _log_je_eingriff.get(ermittelt[i].eingriff_id)
			# Kennung der Kerbe ist die Log-Position (Formel `treffer`); ohne Log-Eintrag kein Ziel, das Bild bleibt.
			if le != null:
				_kerben_bild.append(KarteTreffer.Kerbe.neu(EbeneBahnen.kerbe_spitze(punkte, ks[i], seite, w), le.log_index))
	return aus


# Schlüssel des Ziels einer Bahn: `H<heimathafen>` für `grundsatz_setzen` (Grundsatz-Bogen am Heimathafen, Prognose
# Visual/Audio), sonst `L<linie>`; leer ohne Ziel.
func _bahn_ziel(art: StringName, linie: int, heim: int) -> String:
	if art == NachweisSatz.ART_GRUNDSATZ:
		return "H%d" % heim if heim > 0 else ""
	if art == NachweisSatz.ART_KAI_KAUFEN or art == NachweisSatz.ART_LINIE_AUFLOESEN:
		return ""
	return "L%d" % linie if linie > 0 else ""


# Lage der Bahn auf Platz [param platz] zum Ziel [param schluessel] in Bild-dp: neben der Route (Bahnenband) oder als
# Grundsatz-Bogen um den Hafen; leer ohne Route bzw. Hafen.
func _bahn_punkte(b: KarteBild, schluessel: String, platz: int, routen: Dictionary[int, PackedVector2Array]) -> PackedVector2Array:
	var kennung: int = int(schluessel.substr(1))
	if schluessel.begins_with("L"):
		if not routen.has(kennung):
			return PackedVector2Array()
		return versetzt(routen[kennung], EbeneBahnen.abstand(platz, _werte))
	var lage: Variant = _weltdaten.hafen_lage(kennung)
	if lage == null:
		return PackedVector2Array()
	var kern: Vector2 = b.transform.nach_bild(lage as Vector2)
	var richtungen: PackedVector2Array = PackedVector2Array()
	for r: PackedVector2Array in routen.values():
		for i: int in r.size():
			if r[i].distance_to(kern) > 0.5:
				continue
			for schritt: int in [-1, 1]:
				var j: int = i + schritt
				while j >= 0 and j < r.size() and r[j].distance_to(kern) < 8.0:
					j += schritt
				if j >= 0 and j < r.size():
					richtungen.append((r[j] - kern).normalized())
	var marke: int = -1
	if _platzwahl != null and _platzwahl.ergebnisse.has(kennung):
		marke = _platzwahl.ergebnisse[kennung].marke_sektor
	return EbeneBahnen.bogen(kern, EbeneBahnen.bogen_radius(platz, _werte), EbeneBahnen.bogen_winkel(richtungen, marke),
			EbeneBahnen.BOGEN_L)


# Heimathafen des Spielers aus der Lesesicht der Reederei-Identität; 0 ohne Sicht.
func _heimathafen(snapshot: Snapshot) -> int:
	var sicht: IdentitaetLesesicht = _sicht(snapshot, SICHT_IDENTITAET) as IdentitaetLesesicht
	return sicht.heimathafen if sicht != null else 0


# Liest neue Einträge des Kommando-Logs in den Abgleich Eingriffs-ID -> Log-Eintrag (Story 021); ohne neue Einträge ein Aufruf.
func _log_nachlesen() -> void:
	if _lesesicht == null:
		return
	while true:
		var neu: Array[LogEintrag] = _lesesicht.log_lesen(_log_gelesen, LOG_NACHLESEN_MAX)
		for le: LogEintrag in neu:
			if le.eingriff_id > 0:
				_log_je_eingriff[le.eingriff_id] = le
			_log_gelesen = maxi(_log_gelesen, le.log_index + 1)
		if neu.size() < LOG_NACHLESEN_MAX:
			return


# Engpass-Marken (Story 025/026): beim ersten Bild und nach `ende()` übernimmt die Karte die Engpassliste des Spielers;
# danach kommt im Besuch keine Marke dazu. Ein endender Engpass blendet in `einsetzen_ms` aus (reduzierte Bewegung: sofort),
# taucht er im Ausblenden wieder auf, bleibt die Marke.
func _marken_pruefen(b: KarteBild) -> void:
	var jetzt: Array[int] = _engpass_haefen(b.snapshot)
	if _marken_neu:
		if _weltdaten == null:
			return
		_marken.clear()
		_marken_aus.clear()
		for h: int in jetzt:
			_marken[h] = true
		_marken_neu = false
		return
	var zeit: int = _jetzt_ms()
	for h: int in _marken.keys():
		if jetzt.has(h):
			_marken_aus.erase(h)
		elif b.bewegung_reduziert:
			_marken.erase(h)
			_marken_aus.erase(h)
		elif not _marken_aus.has(h):
			_marken_aus[h] = zeit
		elif zeit - _marken_aus[h] >= int(_werte.einsetzen_ms):
			_marken.erase(h)
			_marken_aus.erase(h)


# Häfen der Engpassliste des Spielers (höchstens `engpass_max`, Auswahl und Ordnung von Engpass und Grundsätze); leer ohne
# Sicht oder Weltdaten. Engpässe fremder Reedereien liest die Karte nie (Regel 1).
func _engpass_haefen(snapshot: Snapshot) -> Array[int]:
	var aus: Array[int] = []
	var sicht: Lesesicht = _sicht(snapshot, SICHT_ENGPASS)
	if sicht == null or _weltdaten == null or not sicht.has_method(&"besitzer_sicht"):
		return aus
	var bs: EngpassBesitzerSicht = sicht.call(&"besitzer_sicht", _weltdaten.spieler) as EngpassBesitzerSicht
	if bs == null:
		return aus
	for e: EngpassBesitzerSicht.Eintrag in bs.engpaesse:
		aus.append(e.hafen)
	return aus


## Häfen, die in diesem Besuch eine Engpass-Marke tragen (übernommen beim ersten Bild bzw. bei `ende()`; Story 025/026),
## aufsteigend.
func marken() -> PackedInt64Array:
	var aus: Array = _marken.keys()
	aus.sort()
	return PackedInt64Array(aus)


# Marken der Ebene 12 (Bild-dp) am Platz der Platzwahl; ausblendende mit sinkender Deckkraft.
func _engpass_marken(b: KarteBild) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	if _platzwahl == null or _weltdaten == null:
		return aus
	var zeit: int = _jetzt_ms()
	for h: int in _marken:
		var erg: PlatzwahlHafen.Ergebnis = _platzwahl.ergebnisse.get(h)
		var lage: Variant = _weltdaten.hafen_lage(h)
		if erg == null or erg.marke_sektor < 0 or lage == null:
			continue
		var el: Zeichenliste.Element = EbeneEngpass.bauen(h, b.transform.nach_bild(lage as Vector2), erg.marke_richtung,
				erg.marke_abstand, _werte)
		if _marken_aus.has(h):
			el.farbe.a = clampf(1.0 - float(zeit - _marken_aus[h]) / maxf(1.0, _werte.einsetzen_ms), 0.0, 1.0)
		aus.append(el)
	return aus


# Marken und Frachtpunkte (Ebenen 10 und 12) mit dem Anteil des Einsetzens (States „Rückkehr-Einsetzen“).
func _marken_einsetzen(liste: Zeichenliste) -> void:
	var a: float = _folgen.marken_anteil()
	if a >= 1.0:
		return
	var faktor: float = _werte.marke_start + (1.0 - _werte.marke_start) * a
	for e: Zeichenliste.Eintrag in liste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FRACHTPUNKTE or e.ebene == Zeichenliste.EBENE_ENGPASS:
			e.farbe = Color(e.farbe, e.farbe.a * a)
		# Marke: Größe 70 auf 100 % ohne Überschwingen (Engpass Visual/Audio; Story 026).
		if e.form == Zeichenliste.FORM_MARKE:
			e.punkte = EbeneEngpass.skaliert(e.punkte, faktor)


# Ende der Lauf-Darstellung: Übergang `lauf_ende_ms` (reduzierte Bewegung: sofort); ohne Lauf ohne Wirkung.
func _lauf_beenden() -> void:
	if _lauf_zustand.beenden(_uebergang_ms(_werte.lauf_ende_ms)):
		_lauf_ende_lief = false
		queue_redraw()


## Meldung von 16: Oberkante des Rückkehr-Halbblatts in dp (Regel 7; Story 011). Beim Schließen meldet 16 die Bildhöhe, beim
## Hochziehen zum Logbuch 0: Beide Fälle, also ≤ 0 und ≥ Bildhöhe, heißen „Karte fährt zurück“ (`dy` 0). Offen bilden die Bahnen der Nachweise aus
## [method nachweis_bahnen_quelle_setzen] das Fokus-Rechteck; ohne Bahn ist `dy` 0.
func halbblatt_oberkante(dp: float) -> void:
	_halbblatt_oben = _oberkante(dp)
	_versatz_offen = true
	queue_redraw()


## Ruf von 19: Vorschau der ersten Fernlinie zwischen den Häfen [param von] und [param nach] (Regel 22; Story 037). Die Karte
## zeichnet den Bogen einer Route als stehende Messing-Strichelung der kleinsten Prognose-Stufe auf Ebene 6, ohne Tipp-Ziel.
## Der Ruf gilt bis [method vorschau_beenden] oder zum nächsten Ruf; gezeichnet wird nur in Ruhe
## ([method vorschau_sichtbar]) und nur, solange keine eigene Linie beide Häfen anläuft.
func vorschau(von: int, nach: int) -> void:
	_vorschau = [von, nach]


## Ruf von 19: beendet die Vorschau; ohne Vorschau ohne Wirkung.
func vorschau_beenden() -> void:
	_vorschau = []


## `true`, wenn die Karte eine gerufene Vorschau zeigen darf: frei ([method frei]) und keine Folge läuft.
func vorschau_sichtbar() -> bool:
	return not _vorschau.is_empty() and frei() and _folgen.phase == KarteFolgen.PHASE_KEINE


# Striche der Vorschau in Bild-dp (Ebene 6); sie wechseln nur mit Ruf, Ruhe, Ausschnitt oder Linien.
func _vorschau_zeichen(b: KarteBild, routen: Array[EbeneLinien.Route]) -> Array[Zeichenliste.Element]:
	var leer: Array[Zeichenliste.Element] = []
	if not vorschau_sichtbar() or _vorschau[0] == _vorschau[1]:
		return leer
	for r: EbeneLinien.Route in routen:
		if r.besitzer == _weltdaten.spieler and r.haefen.has(_vorschau[0]) and r.haefen.has(_vorschau[1]):
			return leer
	var kurs: EbeneLinien.Route = EbeneLinien.Route.new()
	kurs.besitzer = _weltdaten.spieler
	kurs.haefen = _vorschau
	var punkte: PackedVector2Array = EbeneLinien.polylinie(kurs, _weltdaten.bogen, _weltdaten.hafen_lage)
	if punkte.size() < 2:
		return leer
	return EbeneBahnen.strichelung(VORSCHAU_QUELLE, b.transform.punkte_nach_bild(punkte), 1, _werte.messing, _werte)


## Ruf von 19: Abdeckung und Führungsring für ein Element (States „Einstieg“; Story 013). [param auftrag] hat die Schlüssel
## `"art"` (`EINSTIEG_HAFEN`, `EINSTIEG_LINIE`, `EINSTIEG_RUMPF` (Kennung = Schiff), `EINSTIEG_FRACHTPUNKTE` (Kennung =
## Hafen), `EINSTIEG_MARKE` (Brennpunkt-Marke, Kennung = Hafen) oder `EINSTIEG_KEINS`) und `"kennung"` (int). Die Karte legt
## die neutrale Abdeckung `einstieg_deckkraft` auf die Ebenen 3 bis 12, lässt nur das Element frei, zeichnet den Führungsring
## (Ebene 14) und meldet sofort über [signal element_rechtecke] das Rechteck des Elements in Bildschirm-dp aus dem letzten Bild
## (Hafen samt Ringstapel und Name, Rumpf an seinem Ort, Frachtpunkte am Platz der Platzwahl, unabhängig von der Menge).
## `EINSTIEG_KEINS`: Abdeckung ohne Freistellung, leeres Rechteck. Ein leeres Dictionary beendet den Einstieg (200 ms).
## Der Einstieg ersetzt Fokus, Linienfilter, Hafenauswahl und Hafenwahl (der letzte Ruf gilt). „Welt“ ruft 19 über [method welt].
func einstieg(auftrag: Dictionary) -> void:
	if _lauf_zustand.an:
		# Lauf schließt alle anderen Darstellungen aus (States „Darstellung“; Story 014).
		return
	if auftrag.is_empty():
		_abdeckung_beenden(KarteAbdeckung.ART_EINSTIEG)
		_einstieg_art = &""
		_einstieg_rechteck = Rect2()
		return
	var art: StringName = StringName(str(auftrag.get("art", EINSTIEG_KEINS)))
	var kennung: int = int(auftrag.get("kennung", 0))
	_abdeckung_setzen(KarteAbdeckung.ART_EINSTIEG, _werte.einstieg_deckkraft)
	match art:
		EINSTIEG_HAFEN:
			_abdeckung.frei_kerne[kennung] = true
		EINSTIEG_LINIE:
			_abdeckung.frei_routen[kennung] = true
		EINSTIEG_RUMPF:
			_abdeckung.frei_ruempfe[kennung] = true
		EINSTIEG_FRACHTPUNKTE:
			_abdeckung.frei_fracht[kennung] = true
		EINSTIEG_MARKE:
			_abdeckung.frei_marken[kennung] = true
		_:
			art = EINSTIEG_KEINS
	_einstieg_art = art
	_einstieg_rechteck = element_rechteck(art, kennung)
	element_rechtecke.emit({"einstieg": _einstieg_rechteck})


## Rechteck des Elements [param art] (`EINSTIEG_*`) mit [param kennung] im letzten Bild in Bildschirm-dp; leer, wenn das
## Element nicht im Bild ist. Liest nur Zeichenliste und Platzwahl, startet keinen Platzwahl-Lauf.
func element_rechteck(art: StringName, kennung: int) -> Rect2:
	if _bild == null or _bild.zeichenliste == null:
		return Rect2()
	var schrift: Font = get_theme_default_font()
	var huelle: Rect2 = Rect2()
	var leer: bool = true
	var kern: Variant = null
	for e: Zeichenliste.Eintrag in _bild.zeichenliste.eintraege():
		var r: Variant = null
		match art:
			EINSTIEG_HAFEN:
				if e.quelle != kennung:
					continue
				if e.ebene == Zeichenliste.EBENE_HAFEN and e.form == Zeichenliste.FORM_KREIS:
					r = Rect2(e.punkte[0] - Vector2.ONE * KarteFormeln.R_STAPEL, Vector2.ONE * 2.0 * KarteFormeln.R_STAPEL)
				elif e.ebene == Zeichenliste.EBENE_BESCHRIFTUNG and e.form == Zeichenliste.FORM_TEXT \
						and not e.text.is_valid_int():
					# Name in jeder Form (auch umgebrochen über zwei Zeilen); die Stundenziffer ist eine Zahl.
					r = _eintrag_rechteck(e, schrift)
			EINSTIEG_LINIE:
				if e.quelle == kennung and e.form == Zeichenliste.FORM_LINIE and (e.ebene == Zeichenliste.EBENE_EIGENE_ROUTEN
						or e.ebene == Zeichenliste.EBENE_FREMDE_LINIEN):
					r = _eintrag_rechteck(e, schrift)
			EINSTIEG_RUMPF:
				if e.form == Zeichenliste.FORM_RUMPF and (e.quelle & (EbeneRumpf.EIGENE_OBEN - 1)) == kennung \
						and e.ebene >= Zeichenliste.EBENE_STEHENDE_RUEMPFE and e.ebene <= Zeichenliste.EBENE_FAHRENDE_EIGENE:
					# Die Heckwelle liegt vor ihrem Rumpf und trägt dieselbe Quelle: der letzte Eintrag zählt.
					huelle = Rect2(e.punkte[0] - Vector2.ONE * e.groesse * 0.5, Vector2.ONE * e.groesse)
					leer = false
					continue
			EINSTIEG_FRACHTPUNKTE, EINSTIEG_MARKE:
				if e.ebene == Zeichenliste.EBENE_HAFEN and e.quelle == kennung and e.form == Zeichenliste.FORM_KREIS:
					kern = e.punkte[0]
		if r != null:
			huelle = r as Rect2 if leer else huelle.merge(r as Rect2)
			leer = false
	if (art == EINSTIEG_FRACHTPUNKTE or art == EINSTIEG_MARKE) and kern != null and _platzwahl != null \
			and _platzwahl.ergebnisse.has(kennung):
		var erg: PlatzwahlHafen.Ergebnis = _platzwahl.ergebnisse[kennung]
		if art == EINSTIEG_FRACHTPUNKTE and erg.fracht_sektor >= 0:
			# Platz der Platzwahl auf dem Bogen (Story 026), unabhängig von der wartenden Menge (AC-40).
			return EbeneFracht.platz_huelle(kern as Vector2, erg.fracht_sektor, erg.fracht_form,
					erg.fracht_radius if erg.fracht_radius > 0.0 else EbeneFracht.radius(_werte), _werte)
		if art == EINSTIEG_MARKE and erg.marke_sektor >= 0:
			var m: Vector2 = Vector2.ONE * _werte.marke_mass
			return Rect2(kern as Vector2 + erg.marke_richtung * erg.marke_abstand - m * 0.5, m)
		return Rect2()
	return Rect2() if leer else huelle


## Rechteck des zuletzt gerufenen Einstieg-Elements in Bildschirm-dp; leer ohne Einstieg oder ohne Element.
func einstieg_rechteck() -> Rect2:
	return _einstieg_rechteck


# Führungsring (Ebene 14) um das Rechteck des Einstiegs: Kreis um Hafen und Rumpf, Oval um Linie, Frachtpunkte und Marke,
# `ring_abstand` dp außen, Lücke `ring_luecke_grad` oben rechts, Knochenweiß (Einstieg-GDD Visual).
func _fuehrungsring_anhaengen(b: KarteBild) -> void:
	if _abdeckung.art != KarteAbdeckung.ART_EINSTIEG or not _abdeckung.aktiv() or not _einstieg_rechteck.has_area():
		return
	var r: Rect2 = _einstieg_rechteck
	var halb: Vector2 = r.size * 0.5
	if _einstieg_art == EINSTIEG_HAFEN or _einstieg_art == EINSTIEG_RUMPF:
		halb = Vector2.ONE * halb.length()
	else:
		halb *= sqrt(2.0)
	var e: Zeichenliste.Eintrag = Zeichenliste.Eintrag.new()
	e.ebene = Zeichenliste.EBENE_FUEHRUNGSRING
	e.snapshot_id = b.snapshot_id
	e.form = Zeichenliste.FORM_FUEHRUNGSRING
	e.punkte = PackedVector2Array([r.get_center(), halb + Vector2.ONE * _werte.ring_abstand])
	e.strich = _werte.ring_strich
	e.groesse = _werte.ring_luecke_grad
	e.farbe = _werte.knochen_1
	b.zeichenliste.dazu(e)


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
	# Kein Feld innerhalb von `platz_rand` (Fenster zu klein, etwa ohne Bildschirm): kein Lauf, die letzte Platzwahl bleibt.
	if not PlatzwahlHafen.innenfeld(b.kartenflaeche, _werte.platz_rand).has_area():
		_lauf = null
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
		_kai_plaetze = {}
		_kai_suche = null
		if _ausschnitt != null and _ausschnitt.nah:
			_kai_suche = KarteKaiZier.Suche.starten(_platzwahl, _lauf.eingaben(), _werte)
			_kai_angemeldet = false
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
			if jetzt != null and alt.name_sektor >= 0 and jetzt.name_sektor >= 0 and not alt.name_versatz.is_equal_approx(jetzt.name_versatz):
				_namen_vorher[h] = alt.name_versatz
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
	var ziel: Vector2 = erg.name_versatz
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
		b.transform_ruhe = ue
		return _mit_versatz(b, ue)
	if _nah_mitte_offen:
		_ausschnitt.versatz_nah = KarteFormeln.nah_versatz_mitte(_ausschnitt.mitte, b.kartenflaeche, s_n)
		_nah_mitte_offen = false
	var ziel: KarteTransform = KarteTransform.neu(s_n, _ausschnitt.versatz_nah) if _ausschnitt.nah else ue
	b.transform_ruhe = ziel
	var basis: KarteTransform = ziel
	if _ausschnitt.laeuft() and _wechsel_von != null:
		var a: float = _ausschnitt.anteil_weich()
		basis = KarteTransform.neu(lerpf(_wechsel_von.massstab, ziel.massstab, a), _wechsel_von.versatz.lerp(ziel.versatz, a))
	_basis_letzte = basis
	return _mit_versatz(b, basis)


# [param basis] mit dem Auto-Versatz `dy` dieses Bildes (Regel 7, Story 011).
func _mit_versatz(b: KarteBild, basis: KarteTransform) -> KarteTransform:
	b.versatz_dy = _abdeckung.dy.jetzt()
	var t: KarteTransform = basis
	if b.versatz_dy != 0.0:
		t = KarteTransform.neu(basis.massstab, basis.versatz + Vector2(0.0, b.versatz_dy))
	# Stauchung des Laufs (Formel `stauchung_x`, Story 014): der ganze Bildschirm, nicht nur die Welt.
	return _lauf_zustand.stauchen(t, size.x)


# Bildmaß, Safe Area, Leiste oder Hinweisband haben die Kartenfläche geändert: kein Übergang, Versatz der Nahsicht aus der
# Mitte neu, Platzwahl-Wechsel ohne Gleiten (TR-karte-009, AC-21).
func _bildmass_geaendert() -> void:
	if _ausschnitt != null:
		_ausschnitt.ans_ende()
		_nah_mitte_offen = true
	_ohne_gleiten = true
	_versatz_offen = true
	_versatz_sofort = true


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
	elemente.append_array(_land_zeichen(w))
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
	elemente.append_array(_takt_zeichen(b, routen))
	elemente.append_array(_vorschau_zeichen(b, routen))
	elemente.append_array(_bahnen_zeichen(b))
	elemente.append_array(_hafenwahl_zeichen(b))
	# Im Lauf: Rümpfe zur Zeit `t_lauf` von 16, keine Heckwelle (Story 014).
	var alle: Array[EbeneRumpf.Rumpf] = _ruempfe_lesen(b.snapshot)
	var fahrende: Array[EbeneRumpf.Rumpf] = []
	var stehende: Dictionary[int, Array] = {}
	for r: EbeneRumpf.Rumpf in alle:
		if r.faehrt:
			fahrende.append(r)
		else:
			if not stehende.has(r.hafen):
				stehende[r.hafen] = []
			stehende[r.hafen].append(r)
	elemente.append_array(_stehende_zeichen(b, stehende, routen))
	b.sicht_ms = _jetzt_ms()
	var erg: EbeneRumpf.Ergebnis = EbeneRumpf.bauen(fahrende,
			_lauf_zustand.zeit_fuer_ruempfe(float(b.snapshot.spielzeit_s)), w.spieler, _werte, bogen, lage,
			not b.bewegung_reduziert and not _lauf_zustand.sichtbar(), b.sicht_ms, b.transform.massstab)
	b.rumpf_wege = erg.wege
	elemente.append_array(erg.elemente())
	elemente.append_array(_frachtpunkte(b))
	elemente.append_array(_namen(b))
	elemente.append_array(_engpass_marken(b))
	return elemente


# Land und Küste (Ebene 2, Regel 8; Story 016) aus den Umrissen von `Darstellung.kuesten()`: je Landmasse die Fläche in
# Petrol-Hoch (nur wenn triangulierbar) und darüber die geschlossene Küstenlinie. Die Abdeckung wirkt hier nie (Regel 12).
func _land_zeichen(w: KarteWeltdaten) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	var flaechen: Array[PackedVector2Array] = w.land_umrisse()
	var fuellbar: Array[bool] = w.land_fuellbar()
	for i: int in flaechen.size():
		if fuellbar[i]:
			var flaeche: Zeichenliste.Element = Zeichenliste.Element.new()
			flaeche.ebene = Zeichenliste.EBENE_LAND
			flaeche.quelle = 2 * i
			flaeche.form = Zeichenliste.FORM_LAND
			flaeche.punkte = flaechen[i]
			flaeche.farbe = _werte.petrol_hoch
			aus.append(flaeche)
		var kueste: Zeichenliste.Element = Zeichenliste.Element.new()
		kueste.ebene = Zeichenliste.EBENE_LAND
		kueste.quelle = 2 * i + 1
		kueste.form = Zeichenliste.FORM_LINIE
		kueste.punkte = flaechen[i].duplicate()
		kueste.punkte.append(flaechen[i][0])
		kueste.strich = _werte.kueste_strich
		kueste.farbe = _werte.kueste
		aus.append(kueste)
	return aus


# Stehende Rümpfe je Hafen (Ebene 7) samt Ziffern (Ebene 11) nach Dichte-Stufe und Reede-Sektor der Platzwahl (Story 018,
# Schiffe AC-50); ohne Platzwahl Stufe 1 und Reede in der größten Lücke. Der Seam `stufe_erzwungen` setzt die Stufe.
func _stehende_zeichen(b: KarteBild, stehende: Dictionary[int, Array], routen: Array[EbeneLinien.Route]) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	var w: KarteWeltdaten = _weltdaten
	var orte: Dictionary[int, Vector2] = {}
	for h: int in w.haefen:
		var lage: Variant = w.hafen_lage(h)
		if lage is Vector2:
			orte[h] = b.transform.nach_bild(lage as Vector2)
	var hs: Array[int] = stehende.keys()
	hs.sort()
	# Name, Frachtpunkte und Marke aller Häfen: Auf kurzer Strecke liegen auch die des Nachbarhafens in Reichweite der Zahl.
	var belegt: Array[Rect2] = []
	if _platzwahl != null and not hs.is_empty():
		for h: int in _platzwahl.ergebnisse:
			if orte.has(h):
				for r: Rect2 in _platzwahl.ergebnisse[h].plaetze:
					belegt.append(Rect2(r.position + orte[h], r.size))
	for h: int in hs:
		if not orte.has(h):
			continue
		var richtungen: PackedVector2Array = PackedVector2Array()
		for r: EbeneLinien.Route in routen:
			for k: int in r.haefen.size():
				if r.haefen[k] != h:
					continue
				for nb: int in [k - 1, k + 1]:
					if nb >= 0 and nb < r.haefen.size() and orte.has(r.haefen[nb]):
						richtungen.append(_richtung_ab(b, h, r.haefen[nb], orte))
		var stufe: int = 1
		var reede: int = -1
		if _platzwahl != null and _platzwahl.ergebnisse.has(h):
			stufe = _platzwahl.ergebnisse[h].stufe
			reede = _platzwahl.ergebnisse[h].reede_sektor
		if _seams != null and _seams.stufe_erzwungen > 0:
			stufe = _seams.stufe_erzwungen
		var zu: Callable = func(nachbar: int) -> Vector2:
			return _richtung_ab(b, h, nachbar, orte) if orte.has(nachbar) and nachbar != h else Vector2.ZERO
		var liste: Array[EbeneRumpf.Rumpf] = []
		liste.assign(stehende[h])
		var erg: EbeneStehend.Ergebnis = EbeneStehend.bauen(h, orte[h], stufe, reede, liste, w.spieler, zu,
				PlatzwahlHafen.groesste_luecke(richtungen), _werte,
				func(nachbar: int) -> float: return orte[h].distance_to(orte[nachbar]) if orte.has(nachbar) else INF,
				belegt)
		aus.append_array(erg.ruempfe)
		aus.append_array(erg.ziffern)
	return aus


# Taktringe, Ring plus Ziffer und Stundenmarken (Ebenen 5 und 11; Story 017): Ringe nur an Wendehäfen eigener Linien, so
# viele wie die höchste Abfahrtenzahl der dort wendenden eigenen Linien; überlappt der Stapel nach der Platzwahl einen
# Nachbarn, ein Ring und die Ziffer in Knochen-Zwei in der größten Lücke zwischen Routen und Nachbarn. Stundenmarken je
# eigener Route in Bild-dp (die 8-dp-Grenze gilt im Bild).
func _takt_zeichen(b: KarteBild, routen: Array[EbeneLinien.Route]) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	var w: KarteWeltdaten = _weltdaten
	var wende: Dictionary[int, int] = {}
	for r: EbeneLinien.Route in routen:
		if not EbeneLinien.zeichen_erlaubt(r.besitzer, w.spieler) or r.haefen.size() < 2:
			continue
		var n: int = EbeneHafen.abfahrten(r.abfahrten_je_tag, r.takt_s)
		for h: int in [r.haefen[0], r.haefen[r.haefen.size() - 1]]:
			wende[h] = maxi(wende.get(h, 0), n)
		var bild_route: PackedVector2Array = b.transform.punkte_nach_bild(EbeneLinien.polylinie(r, w.bogen, w.hafen_lage))
		aus.append_array(EbeneHafen.stundenmarken(r.quelle, bild_route, r.schiffe_bedarf, b.hausfarbe, _werte))
	var orte: Dictionary[int, Vector2] = {}
	for h: int in w.haefen:
		var lage: Variant = w.hafen_lage(h)
		if lage is Vector2:
			orte[h] = b.transform.nach_bild(lage as Vector2)
	var hs: Array[int] = wende.keys()
	hs.sort()
	for h: int in hs:
		if not orte.has(h):
			continue
		var einzeln: bool = _platzwahl != null and _platzwahl.ergebnisse.has(h) and _platzwahl.ergebnisse[h].ring_einzeln
		aus.append_array(EbeneHafen.ringe(h, w.hafen_lage(h) as Vector2, wende[h], einzeln, b.hausfarbe, _werte))
		if not einzeln:
			continue
		var richtungen: PackedVector2Array = PackedVector2Array()
		for r: EbeneLinien.Route in routen:
			for k: int in r.haefen.size():
				if r.haefen[k] != h:
					continue
				for nb: int in [k - 1, k + 1]:
					if nb >= 0 and nb < r.haefen.size() and orte.has(r.haefen[nb]):
						richtungen.append(_richtung_ab(b, h, r.haefen[nb], orte))
		for o: int in orte:
			if o != h and KarteFormeln.ringe_ueberlappen(orte[h], orte[o], _werte.ring_luft):
				richtungen.append((orte[o] - orte[h]).normalized())
		aus.append(EbeneHafen.ziffer(h, orte[h], wende[h], PlatzwahlHafen.groesste_luecke(richtungen), _werte))
	return aus


# Frachtpunkte (Ebene 10, Bild-dp) am Platz der Platzwahl; ohne Platzwahl oder Fracht-Sicht keine. Im Ruhebetrieb zählt alles
# Wartende am Hafen, Umriss ist der Anteil ohne Weg im Netz des Spielers. Im Linienfilter zeigen die Häfen der Linie nur die
# Ladung, deren Wegplan die Linie nennt, `hin` auf dem inneren und `rueck` auf dem nächsten Bogen (States „Linienfilter“,
# Story 012); die übrigen Häfen behalten ihre Punkte unter der Abdeckung.
func _frachtpunkte(b: KarteBild) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	var fracht: FrachtLesesicht = _sicht(b.snapshot, SICHT_FRACHT) as FrachtLesesicht
	if _platzwahl == null or fracht == null or _weltdaten == null:
		return aus
	var filter: int = _abdeckung.filter_linie if _abdeckung.art == KarteAbdeckung.ART_LINIENFILTER else 0
	for h: int in _weltdaten.haefen:
		if not _platzwahl.ergebnisse.has(h):
			continue
		var erg: PlatzwahlHafen.Ergebnis = _platzwahl.ergebnisse[h]
		var kern: Vector2 = b.transform.nach_bild(_weltdaten.hafen_lage(h) as Vector2)
		if filter > 0 and _abdeckung.frei_fracht.has(h):
			aus.append_array(EbeneFracht.bauen(h, kern, erg.fracht_sektor, erg.fracht_form,
					fracht.linie_wartend(filter, Linie.Richtung.HIN, h), 0, 0, _werte, erg.fracht_radius))
			aus.append_array(EbeneFracht.bauen(h, kern, erg.fracht_sektor, erg.fracht_form,
					fracht.linie_wartend(filter, Linie.Richtung.ZURUECK, h), 0, 1, _werte, erg.fracht_radius))
			continue
		var ohne_weg: int = _wartend_ohne_weg(fracht, h)
		var wartend: int = fracht.wartend_gesamt(h)
		var neu: Array[Zeichenliste.Element] = EbeneFracht.bauen(h, kern, erg.fracht_sektor, erg.fracht_form, wartend,
				ohne_weg, 0, _werte, erg.fracht_radius)
		aus.append_array(neu)
		aus.append_array(_schwindende(b, h, wartend, kern, erg))
	return aus


# Wartende TEU am Hafen [param h], für die im Netz des Spielers kein Weg besteht (Umriss-Punkte; die übrigen füllen Punkte und
# Kisten).
func _wartend_ohne_weg(fracht: FrachtLesesicht, h: int) -> int:
	var ohne_weg: int = 0
	var je_ziel: Dictionary[int, int] = fracht.wartend_je_ziel(h)
	for ziel: int in je_ziel:
		if not fracht.weg_besteht(_weltdaten.spieler, h, ziel):
			ohne_weg += je_ziel[ziel]
	return ohne_weg


# Schwinden (Fracht AC-62; Story 020): Sinkt die Punktzahl eines Hafens, während ein eigenes Schiff dort am Kai liegt, blenden
# die wegfallenden Punkte in `schwinden_ms` aus (Deckkraft 1 → 0, ohne Restbewegung). Ein fremdes Schiff, steigende Ladung
# und reduzierte Bewegung wechseln die Stufe ohne Übergang.
func _schwindende(b: KarteBild, h: int, wartend: int, kern: Vector2, erg: PlatzwahlHafen.Ergebnis) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	var teu: int = int(_werte.teu_je_punkt)
	var zeit: int = _jetzt_ms()
	if _fracht_stand.has(h) and _fracht_stand[h] != wartend:
		var vorher: int = _fracht_stand[h]
		if EbeneFracht.punkte(wartend, teu) < EbeneFracht.punkte(vorher, teu) and not b.bewegung_reduziert \
				and _eigenes_schiff_am_kai(b.snapshot, h):
			_schwinden[h] = [vorher, zeit]
		else:
			_schwinden.erase(h)
	_fracht_stand[h] = wartend
	if not _schwinden.has(h):
		return aus
	var t: float = float(zeit - int(_schwinden[h][1])) / maxf(1.0, _werte.schwinden_ms)
	if t >= 1.0 or b.bewegung_reduziert:
		_schwinden.erase(h)
		return aus
	var alt: Array[Zeichenliste.Element] = EbeneFracht.bauen(h, kern, erg.fracht_sektor, erg.fracht_form,
			int(_schwinden[h][0]), 0, 0, _werte, erg.fracht_radius)
	var kreise_neu: int = EbeneFracht.punkte(wartend, teu) if erg.fracht_form != PlatzwahlHafen.FRACHT_EINS else 1
	var i: int = 0
	for el: Zeichenliste.Element in alt:
		if el.form != Zeichenliste.FORM_KREIS:
			continue
		if i >= kreise_neu:
			el.umriss = false
			el.farbe = Color(el.farbe, el.farbe.a * (1.0 - t))
			aus.append(el)
		i += 1
	return aus


# Wahr, wenn ein Schiff des Spielers am Hafen [param h] am Kai liegt (lädt; Lesesicht Schiffe).
func _eigenes_schiff_am_kai(snapshot: Snapshot, h: int) -> bool:
	var schiffe: SchiffeLesesicht = _sicht(snapshot, SICHT_SCHIFFE) as SchiffeLesesicht
	if schiffe == null or _weltdaten == null:
		return false
	for s: SchiffeLesesicht.SchiffSicht in schiffe.schiffe():
		if s.besitzer == _weltdaten.spieler and s.hafen == h and s.zustand == SchiffeLesesicht.ZUSTAND_AM_KAI:
			return true
	return false


# Kennzeichnung der Hafenwahl in Ebene 11 (Bild-dp, Quelle = Hafen): hohl (Petrol-Füllung mit Ring in Knochen-Zwei), in
# „Wählen“ die Ziffern 1 bis 4 neben dem Kern, in „ein Hafen“ ein Ring um den gewählten Hafen; „nur zeigen“ alle übergebenen
# hohl. Gilt, solange die Abdeckung Hafenwahl ist (auch beim Ausblenden).
func _hafenwahl_zeichen(b: KarteBild) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	if _abdeckung.art != KarteAbdeckung.ART_HAFENWAHL or _weltdaten == null:
		return aus
	var form: StringName = _abdeckung.hafenwahl_form
	var hohl: PackedInt64Array = _abdeckung.hafenwahl_hohl.duplicate()
	if form == KarteAbdeckung.FORM_NUR_ZEIGEN:
		for h: int in _abdeckung.hafenwahl_haefen:
			if not hohl.has(h):
				hohl.append(h)
	for h: int in hohl:
		var lage: Variant = _weltdaten.hafen_lage(h)
		if lage == null:
			continue
		var p: Vector2 = b.transform.nach_bild(lage as Vector2)
		aus.append(_zeichen(h, Zeichenliste.FORM_KREIS, p, _werte.hafen_d - 2.0 * _werte.hohl_strich, 0.0, _werte.petrol))
		aus.append(_zeichen(h, Zeichenliste.FORM_RING, p, _werte.hafen_d - _werte.hohl_strich, _werte.hohl_strich,
				_werte.knochen_2))
	for i: int in _abdeckung.hafenwahl_haefen.size():
		var h: int = _abdeckung.hafenwahl_haefen[i]
		var lage: Variant = _weltdaten.hafen_lage(h)
		if lage == null:
			continue
		var p: Vector2 = b.transform.nach_bild(lage as Vector2)
		if form == KarteAbdeckung.FORM_WAEHLEN and i < 4:
			var ziffer: Zeichenliste.Element = _zeichen(h, Zeichenliste.FORM_TEXT,
					p + Vector2(_werte.hafen_d * 0.5 + _werte.platz_luft, -_werte.platz_luft), _werte.zeile_h, 0.0, _werte.knochen_2)
			ziffer.text = str(i + 1)
			aus.append(ziffer)
		elif form == KarteAbdeckung.FORM_EIN_HAFEN and i == 0:
			aus.append(_zeichen(h, Zeichenliste.FORM_RING, p, _werte.wahl_ring_d, _werte.wahl_ring_strich, _werte.knochen_2))
	return aus


func _zeichen(quelle: int, form: StringName, p: Vector2, groesse: float, strich: float, farbe: Color) -> Zeichenliste.Element:
	var el: Zeichenliste.Element = Zeichenliste.Element.new()
	el.ebene = Zeichenliste.EBENE_BESCHRIFTUNG
	el.quelle = quelle
	el.form = form
	el.bildraum = true
	el.punkte = PackedVector2Array([p])
	el.groesse = groesse
	el.strich = strich
	el.farbe = farbe
	return el


## Schlüssel aller Lesesichten, die die Karte aus dem Snapshot liest. Der Host vereinigt die Listen der Darstellung und meldet
## sie beim Kern an; die Karte ruft `sichten_anmelden` nie selbst.
static func benoetigte_sichten() -> Array[StringName]:
	return [SICHT_IDENTITAET, SICHT_LINIENNETZ, SICHT_SCHIFFE, SICHT_FRACHT, SICHT_ENGPASS]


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
		r.abfahrten_je_tag = ls.abfahrten_je_tag
		r.takt_s = ls.takt_s
		r.schiffe_bedarf = ls.schiffe_bedarf
		aus.append(r)
	return aus


# Rümpfe aus der Lesesicht von Schiffe und Reisen: fahrend bei Fahrt oder Überführung mit Zielhafen, sonst stehend am Hafen.
func _ruempfe_lesen(snapshot: Snapshot) -> Array[EbeneRumpf.Rumpf]:
	var aus: Array[EbeneRumpf.Rumpf] = []
	var schiffe: SchiffeLesesicht = _sicht(snapshot, SICHT_SCHIFFE) as SchiffeLesesicht
	if schiffe == null:
		return aus
	var netz: LiniennetzLesesicht = _sicht(snapshot, SICHT_LINIENNETZ) as LiniennetzLesesicht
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
		r.klasse = s.klasse
		r.ueberfuehrung = s.zustand == SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG
		r.unzugeteilt = s.zustand == SchiffeLesesicht.ZUSTAND_UNZUGETEILT
		r.ausscheidend = s.ausscheidend
		r.zustand = s.zustand
		if not r.faehrt:
			_nachbarn_setzen(r, s, netz)
		aus.append(r)
	return aus


# Nachbarhäfen eines stehenden Rumpfs aus Linie und Richtung (Story 018): angekommen aus dem Hafen vor ihm in Fahrtrichtung,
# abgehend zum Hafen danach; am Ende der Folge der einzige Nachbar.
func _nachbarn_setzen(r: EbeneRumpf.Rumpf, s: SchiffeLesesicht.SchiffSicht, netz: LiniennetzLesesicht) -> void:
	if netz == null or s.linie == 0:
		return
	var ls: LiniennetzLesesicht.LinienSicht = null
	for l: LiniennetzLesesicht.LinienSicht in netz.linien():
		if l.quelle == s.linie:
			ls = l
			break
	if ls == null:
		return
	var k: int = ls.haefen.find(s.hafen)
	if k < 0 or ls.haefen.size() < 2:
		return
	var hin: bool = s.richtung == Linie.Richtung.HIN
	var vor: int = k - 1 if hin else k + 1
	var danach: int = k + 1 if hin else k - 1
	if vor < 0 or vor >= ls.haefen.size():
		vor = danach
	if danach < 0 or danach >= ls.haefen.size():
		danach = vor
		hin = not hin
	r.von = ls.haefen[vor]
	r.nach = ls.haefen[danach]
	r.hin_ab = hin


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
		# Form der Platzwahl (voll, umbruch, gekürzt; Story 026): je Zeile ein Text, zusammen mittig am Platz.
		var zeilen: PackedStringArray = PlatzwahlHafen.name_zeilen(text, _platzwahl.ergebnisse[h].name_form)
		var mitte: Vector2 = b.transform.nach_bild(_weltdaten.hafen_lage(h) as Vector2) + (versatz as Vector2)
		for i: int in zeilen.size():
			var zeile: String = zeilen[i]
			var breite: float = schrift.get_string_size(zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x if schrift != null \
					else float(zeile.length() * groesse) * 0.6
			var dy: float = (float(i) - float(zeilen.size() - 1) * 0.5) * _werte.zeile_h
			var el: Zeichenliste.Element = Zeichenliste.Element.new()
			el.ebene = Zeichenliste.EBENE_BESCHRIFTUNG
			el.quelle = h
			el.form = Zeichenliste.FORM_TEXT
			el.bildraum = true
			el.punkte = PackedVector2Array([mitte + Vector2(-breite * 0.5, dy + _werte.zeile_h * 0.35)])
			el.groesse = _werte.zeile_h
			el.farbe = _werte.knochen_2
			el.text = zeile
			aus.append(el)
	return aus


# Geometrie-Schlüssel eines Bildes (Story 006): Linien samt Häfen, Besitzer, Takt und Status, Art des Ausschnitts und Bildmaß
# (Kartenfläche, Maßstab). Ziehen ändert ihn nicht; der Versatz gehört nicht dazu.
func _geometrie_schluessel(b: KarteBild) -> int:
	var marken: Array = _marken.keys()
	marken.sort()
	var teile: Array = [b.kartenflaeche, b.massstab, _ausschnitt != null and _ausschnitt.nah, marken]
	var netz: LiniennetzLesesicht = _sicht(b.snapshot, SICHT_LINIENNETZ) as LiniennetzLesesicht
	if netz != null:
		for ls: LiniennetzLesesicht.LinienSicht in netz.linien():
			teile.append([ls.quelle, ls.besitzer, ls.haefen, ls.takt_s, ls.status])
	return hash(teile)


# Eingaben der Platzwahl je Hafen in Bild-dp: Richtungen der Routen ab dem Hafen (erstes Stück des Bogens), Namensbreite,
# Seite, Kerne der anderen Häfen als Hindernisse. Gerechnet wird in der Ruhe-Transformation des Ausschnitt-Ziels (ohne
# laufenden Wechsel und ohne Auto-Versatz), damit das Ergebnis nicht vom Bild abhängt, in dem der Lauf beginnt.
## Eingaben eines ganzen Platzwahl-Laufs für das letzte Bild (leer vor dem ersten Bild); für Messungen (KN OQ-1, Story
## 023), etwa `Platzwahl.lauf(karte.platzwahl_eingaben(), werte)`. Ändert nichts an der Karte.
func platzwahl_eingaben() -> Array[PlatzwahlHafen.Eingabe]:
	if _bild == null:
		var leer: Array[PlatzwahlHafen.Eingabe] = []
		return leer
	return _platzwahl_eingaben(_bild)


func _platzwahl_eingaben(bild: KarteBild) -> Array[PlatzwahlHafen.Eingabe]:
	var b: KarteBild = bild
	if bild.transform_ruhe != null:
		b = KarteBild.new()
		b.snapshot = bild.snapshot
		b.kartenflaeche = bild.kartenflaeche
		b.transform = bild.transform_ruhe
	var w: KarteWeltdaten = _weltdaten
	var routen: Array[EbeneLinien.Route] = _routen_lesen(b.snapshot)
	var schrift: Font = get_theme_default_font()
	var groesse: int = int(_werte.zeile_h)
	var orte: Dictionary[int, Vector2] = {}
	for h: int in w.haefen:
		orte[h] = b.transform.nach_bild(w.hafen_lage(h) as Vector2)
	# Hindernisse anderer Häfen: der Kern, an Wendehäfen eigener Linien der ganze Viererstapel (Story 017, AC-32).
	var wendet: Dictionary[int, bool] = {}
	for r: EbeneLinien.Route in routen:
		if r.besitzer == w.spieler and r.haefen.size() >= 2:
			wendet[r.haefen[0]] = true
			wendet[r.haefen[r.haefen.size() - 1]] = true
	var kerne: Array[Rect2] = []
	for h: int in w.haefen:
		var halb: float = KarteFormeln.R_STAPEL if wendet.has(h) else _werte.hafen_d * 0.5
		kerne.append(Rect2(orte[h] - Vector2.ONE * halb, Vector2.ONE * 2.0 * halb))
	# Routenstücke in Bild-dp mit ihren Endhäfen (Story 017, AC-32).
	var stuecke: Array[Array] = []
	for r: EbeneLinien.Route in routen:
		for k: int in range(1, r.haefen.size()):
			var a: int = r.haefen[k - 1]
			var z: int = r.haefen[k]
			var pl: PackedVector2Array = EbeneLinien.polylinie(_route_stueck(r, a, z), w.bogen, w.hafen_lage)
			if pl.size() >= 2:
				var bild_pl: PackedVector2Array = b.transform.punkte_nach_bild(pl)
				var huelle: Rect2 = Rect2(bild_pl[0], Vector2.ZERO)
				for p: Vector2 in bild_pl:
					huelle = huelle.expand(p)
				stuecke.append([a, z, bild_pl, r.besitzer == w.spieler, huelle])
	# Land-Umrisse in Bild-dp für den Namensvorzug nach `namen_seite` (Regel 10, Formel `platz_kosten`; Story 005 AC-4).
	var land: Array[PackedVector2Array] = []
	for umriss: PackedVector2Array in w.land_umrisse():
		land.append(b.transform.punkte_nach_bild(umriss))
	# Reichweite des Korridors der Abfahrtsreihe ab dem Kern samt größtem Puffer: Nur Routenstücke darin können ihn
	# berühren (Formel `dichte_stufe`).
	var korridor_r: float = _werte.korridor_start + PlatzwahlHafen.KORRIDOR_L + _werte.korridor_achse \
			+ _werte.korridor_b * 0.5 + _werte.dichte_puffer
	var aus: Array[PlatzwahlHafen.Eingabe] = []
	for i: int in w.haefen.size():
		var h: int = w.haefen[i]
		var e: PlatzwahlHafen.Eingabe = PlatzwahlHafen.Eingabe.new()
		e.kennung = h
		e.ort = orte[h]
		e.rand = b.kartenflaeche
		if _ausschnitt == null or not _ausschnitt.nah:
			# In der Übersicht zählen die 12 dp seitlich zum Bildschirm, nicht zusätzlich zu `rand_seite` (Regel 10).
			e.rand = Rect2(0.0, b.kartenflaeche.position.y, size.x, b.kartenflaeche.size.y)
		else:
			# In der Nahsicht gilt der Rand der Welt: Beim Ziehen läuft keine Platzwahl, der Name bleibt also am Hafen.
			e.rand = Rect2(b.transform.nach_bild(Vector2.ZERO), Vector2.ZERO).expand(b.transform.nach_bild(KarteFormeln.REFERENZ))
		e.namen_seite = w.namen_seite(h)
		# Nur die eigene Landmasse zählt, sonst stünde ein Name über der Küste gegenüber.
		var eigenes: int = w.eigenes_land(h)
		if eigenes >= 0:
			e.land.append(land[eigenes])
		e.engpass = _marken.has(h)
		if _platzwahl != null and _platzwahl.ergebnisse.has(h):
			e.stufe_vorher = _platzwahl.ergebnisse[h].stufe
		var text: String = w.hafen_name(h)
		if schrift != null and not text.is_empty():
			e.name_breite = schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x
			e.name_kurz_breite = schrift.get_string_size(PlatzwahlHafen.name_zeilen(text, PlatzwahlHafen.NAME_GEKUERZT)[0],
					HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x
			e.name_leerzeichen = text.contains(" ")
			for zeile: String in PlatzwahlHafen.name_zeilen(text, PlatzwahlHafen.NAME_UMBRUCH):
				e.name_umbruch_breite = maxf(e.name_umbruch_breite,
						schrift.get_string_size(zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x)
		for j: int in kerne.size():
			if j != i:
				e.hindernisse.append(kerne[j])
				e.andere_kerne.append(orte[w.haefen[j]])
		var nah: Rect2 = Rect2(orte[h], Vector2.ZERO).grow(korridor_r)
		for st: Array in stuecke:
			var am_hafen: bool = int(st[0]) == h or int(st[1]) == h
			if not am_hafen:
				e.strecken.append(st[2] as PackedVector2Array)
			# Fremde Routen am Korridor (Formel `dichte_stufe`, Story 005 AC-5): jedes Stück einer fremden Linie in der
			# Nähe und jedes Stück einer eigenen Linie, das diesen Hafen nicht berührt. Die eigenen Routen ab dem Hafen
			# prüft die Platzwahl über ihr Bahnenband.
			if (not bool(st[3]) or not am_hafen) and (st[4] as Rect2).intersects(nah):
				e.fremde_strecken.append(st[2] as PackedVector2Array)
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
						e.eigene_hin.append(n > k)
						e.eigene_strecken.append(orte[h].distance_to(orte[r.haefen[n]]))
					else:
						e.fremde_routen.append(richtung)
		aus.append(e)
	# Marken der Engpass-Häfen vorab (hängen nur von der eigenen Eingabe ab): harte Sperre für Namen und Frachtpunkte der
	# anderen Häfen (Story 017, AC-32).
	for e: PlatzwahlHafen.Eingabe in aus:
		if not e.engpass:
			continue
		var m: Rect2 = PlatzwahlHafen.marke_rechteck(PlatzwahlHafen.nur_marke(e, _werte), e.ort, _werte)
		for andere: PlatzwahlHafen.Eingabe in aus:
			if andere != e and m.has_area():
				andere.fremde_marken.append(m)
	return aus


# Teilroute aus genau einem Abschnitt [param a]–[param z] von [param r] (für die Polylinie eines Stücks).
func _route_stueck(r: EbeneLinien.Route, a: int, z: int) -> EbeneLinien.Route:
	var t: EbeneLinien.Route = EbeneLinien.Route.new()
	t.quelle = r.quelle
	t.besitzer = r.besitzer
	t.haefen = [a, z]
	return t


# Richtung der Route von [param von] nach [param nach] am Hafen in Bild-dp (erstes Stück des Bogens, sonst die Gerade).
func _richtung_ab(b: KarteBild, von: int, nach: int, orte: Dictionary[int, Vector2]) -> Vector2:
	var p: PackedVector2Array = _weltdaten.bogen(von, nach)
	if p.size() >= 2:
		var d: Vector2 = b.transform.nach_bild(p[mini(4, p.size() - 1)]) - orte[von]
		if d.length_squared() > 0.0:
			return d.normalized()
	var g: Vector2 = orte[nach] - orte[von]
	return g.normalized() if g.length_squared() > 0.0 else Vector2.RIGHT


func _eintrag_zeichnen(e: Zeichenliste.Eintrag, schrift: Font, ziel: CanvasItem) -> void:
	if e.punkte.is_empty():
		return
	var farbe: Color = e.farbe
	if e.form == Zeichenliste.FORM_LINIE and e.abdeckung_punkte.size() == e.punkte.size() and e.punkte.size() > 1:
		# Weicher Rand der Freistellung (Regel 12; Story 016): Farbe je Punkt.
		var farben: PackedColorArray = PackedColorArray()
		farben.resize(e.punkte.size())
		for i: int in e.punkte.size():
			farben[i] = Color(e.farbe.lerp(_werte.petrol, e.abdeckung_punkte[i]), e.farbe.a)
		ziel.draw_polyline_colors(e.punkte, farben, e.strich)
		return
	if e.abdeckung > 0.0:
		# Abdeckung (Regel 12): Petrol-Grund mit dem Anteil über dem Eintrag, Deckkraft des Eintrags bleibt.
		farbe = Color(e.farbe.lerp(_werte.petrol, e.abdeckung), e.farbe.a)
	_form_zeichnen(e, farbe, schrift, ziel)


func _form_zeichnen(e: Zeichenliste.Eintrag, farbe: Color, schrift: Font, ziel: CanvasItem) -> void:
	match e.form:
		Zeichenliste.FORM_FLAECHE:
			if e.punkte.size() > 1:
				ziel.draw_rect(Rect2(e.punkte[0], e.punkte[1]), farbe)
		Zeichenliste.FORM_LINIE:
			if e.punkte.size() > 1:
				ziel.draw_polyline(e.punkte, farbe, e.strich)
		Zeichenliste.FORM_KREIS:
			if e.umriss:
				# Umriss-Punkt (Story 019): innen Petrol, Kontur `strich` in der Farbe.
				ziel.draw_circle(e.punkte[0], e.groesse * 0.5, Color(_werte.petrol, farbe.a))
				ziel.draw_arc(e.punkte[0], (e.groesse - e.strich) * 0.5, 0.0, TAU, 24, farbe, e.strich)
			else:
				ziel.draw_circle(e.punkte[0], e.groesse * 0.5, farbe)
		Zeichenliste.FORM_RING:
			ziel.draw_arc(e.punkte[0], e.groesse * 0.5, 0.0, TAU, 48, farbe, e.strich)
		Zeichenliste.FORM_RUMPF:
			_rumpf_zeichnen(e, farbe, ziel)
		Zeichenliste.FORM_WELLE_STRICH:
			if e.punkte.size() > 1 and e.punkte[1] != Vector2.ZERO:
				var mitte: Vector2 = e.punkte[0] + e.punkte[1]
				var halb_w: Vector2 = e.punkte[1].normalized() * e.groesse * 0.5
				ziel.draw_line(mitte - halb_w, mitte + halb_w, farbe, e.strich)
		Zeichenliste.FORM_WELLE_PUNKT:
			if e.punkte.size() > 1:
				ziel.draw_circle(e.punkte[0] + e.punkte[1], e.groesse * 0.5, farbe)
		Zeichenliste.FORM_TEXT:
			var kontur: int = textkontur_groesse(_werte)
			if kontur > 0:
				ziel.draw_string_outline(schrift, e.punkte[0], e.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(roundf(e.groesse)),
						kontur, textkontur_farbe(farbe.a, _werte))
			ziel.draw_string(schrift, e.punkte[0], e.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(roundf(e.groesse)), farbe)
		Zeichenliste.FORM_FUEHRUNGSRING:
			if e.punkte.size() > 1:
				ziel.draw_polyline(fuehrungsring_punkte(e.punkte[0], e.punkte[1], e.groesse), farbe, e.strich)
		Zeichenliste.FORM_MARKE:
			if e.punkte.size() > 3:
				# Füllung Zinnober, Rand Knochenweiß (unter Abdeckung gleich gemischt, Deckkraft des Eintrags).
				var rand: Color = Color(_werte.knochen_1.lerp(_werte.petrol, e.abdeckung), farbe.a)
				ziel.draw_colored_polygon(e.punkte.slice(0, e.punkte.size() - 1), farbe)
				ziel.draw_polyline(e.punkte, rand, e.strich)
		Zeichenliste.FORM_LAND:
			if e.punkte.size() > 2:
				RenderingServer.canvas_item_add_triangle_array(ziel.get_canvas_item(), _weltdaten.land_dreiecke()[e.quelle / 2],
						e.punkte, PackedColorArray([farbe]))


## Farbe der Kontur eines Kartentexts mit der Deckkraft [param deckkraft] (Regel 24; Story 038): Petrol-Grund. Eine
## Abdeckung mischt sie wie den Text zum Petrol-Grund, ändert sie also nicht.
static func textkontur_farbe(deckkraft: float, w: KarteWerte) -> Color:
	return Color(w.petrol, w.text_kontur_deckkraft * deckkraft)


## Konturgröße für `draw_string_outline`: Der Textserver zieht je 4 Einheiten 1 dp neben das Zeichen (gemessen im Test).
static func textkontur_groesse(w: KarteWerte) -> int:
	return roundi(w.text_kontur * 4.0)


## Umriss eines Rumpfs mit Mitte [param mitte], Bugrichtung [param richtung], Länge [param laenge] und Breite [param breite]
## in dp (Story 018): spitzer Bug, gerades Heck; geschlossen (erster Punkt am Ende wiederholt).
static func rumpf_punkte(mitte: Vector2, richtung: Vector2, laenge: float, breite: float) -> PackedVector2Array:
	var r: Vector2 = richtung.normalized() if richtung != Vector2.ZERO else Vector2.RIGHT
	var n: Vector2 = r.orthogonal() * breite * 0.5
	var bug: Vector2 = mitte + r * laenge * 0.5
	var schulter: Vector2 = mitte + r * (laenge * 0.5 - breite * 0.5)
	var heck: Vector2 = mitte - r * laenge * 0.5
	return PackedVector2Array([bug, schulter + n, heck + n, heck - n, schulter - n, bug])


# Rumpf nach Schiffe und Reisen (Story 018): gefüllt in [param farbe] mit Laderaum-Trennern in Petrol, oder Umriss mit
# Kontur `strich` in [param farbe], innen Petrol und außen dem Petrol-Rand `rumpf_rand`; Trenner als Querstrich.
func _rumpf_zeichnen(e: Zeichenliste.Eintrag, farbe: Color, ziel: CanvasItem) -> void:
	var richtung: Vector2 = e.punkte[1] if e.punkte.size() > 1 else Vector2.RIGHT
	if e.breite <= 0.0:
		var halb: Vector2 = richtung.normalized() * e.groesse * 0.5
		ziel.draw_line(e.punkte[0] - halb, e.punkte[0] + halb, farbe, e.strich)
		return
	var umriss: PackedVector2Array = rumpf_punkte(e.punkte[0], richtung, e.groesse, e.breite)
	var flaeche: PackedVector2Array = umriss.slice(0, umriss.size() - 1)
	var grund: Color = Color(_werte.petrol, farbe.a)
	if e.umriss:
		ziel.draw_polyline(umriss, grund, e.strich + 2.0 * _werte.rumpf_rand)
		ziel.draw_colored_polygon(flaeche, grund)
		ziel.draw_polyline(umriss, farbe, e.strich)
	else:
		ziel.draw_colored_polygon(flaeche, farbe)
	# Laderaum-Trenner zwischen den Segmenten, zwischen Heck und Schulter gleich verteilt.
	var r: Vector2 = richtung.normalized() if richtung != Vector2.ZERO else Vector2.RIGHT
	var n: Vector2 = r.orthogonal() * e.breite * 0.5
	var raum: float = e.groesse - e.breite * 0.5
	for i: int in range(1, maxi(1, e.segmente)):
		var q: Vector2 = e.punkte[0] - r * e.groesse * 0.5 + r * raum * float(i) / float(e.segmente)
		ziel.draw_line(q + n, q - n, farbe if e.umriss else grund, e.strich if e.umriss else 1.0)


## Punkte des offenen Führungsrings um [param mitte] mit den Halbachsen [param halb]: Die Lücke von [param luecke_grad] Grad
## liegt oben rechts (Mitte bei −45°, Bild-y nach unten).
static func fuehrungsring_punkte(mitte: Vector2, halb: Vector2, luecke_grad: float) -> PackedVector2Array:
	var aus: PackedVector2Array = PackedVector2Array()
	var start: float = deg_to_rad(-45.0 + luecke_grad * 0.5)
	var bogen: float = deg_to_rad(360.0 - luecke_grad)
	var n: int = 48
	for i: int in n + 1:
		var w: float = start + bogen * float(i) / float(n)
		aus.append(mitte + Vector2(cos(w) * halb.x, sin(w) * halb.y))
	return aus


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


## Polylinie [param punkte] um [param abstand] dp seitlich versetzt (links in Laufrichtung; Mittel der Normalen an jedem
## inneren Punkt). Weniger als zwei Punkte bleiben unverändert.
static func versetzt(punkte: PackedVector2Array, abstand: float) -> PackedVector2Array:
	if punkte.size() < 2 or abstand == 0.0:
		return punkte
	var aus: PackedVector2Array = PackedVector2Array()
	aus.resize(punkte.size())
	for i: int in punkte.size():
		var n: Vector2 = Vector2.ZERO
		if i > 0:
			n += (punkte[i] - punkte[i - 1]).orthogonal().normalized()
		if i < punkte.size() - 1:
			n += (punkte[i + 1] - punkte[i]).orthogonal().normalized()
		aus[i] = punkte[i] + (n.normalized() * abstand if n.length_squared() > 0.0 else Vector2.ZERO)
	return aus
