## Modulhülle des Liniennetzes (Liniennetz Story 005, ADR-0005 §1, TR-liniennetz-004 und 006).
##
## Tritt beim Kern nur als [Fachsystem] auf, an der Stelle `liniennetz` der Systemordnung.
## Schreiben und Lesen des Abschnitts liegen in [LiniennetzAbschnitt]. Die Prüfketten der
## Kommandos `takt_setzen` und `linie_aufloesen` hängen seit Story 010 an `kommando_pruefen` und
## `kommando_anwenden`; die volle Wirkung bauen die Stories 014 und 018. Keine eigenen Ereignisarten, kein eigener
## Fehlerzähler: Fehlaufrufe laufen über [method Fachsystem.fehler_melden].
##
## Die Meldungs-APIs von Schiffe und Fracht holt die Hülle später im Hook `apis_verdrahten`
## über das [ApiRegister] (ADR-0005 §1, Nachtrag 2026-12-12), nicht per Konstruktor.
class_name Liniennetz
extends Fachsystem

## Kommandoart: Takt einer Linie setzen.
const ART_TAKT_SETZEN: StringName = &"takt_setzen"
## Kommandoart: Linie auflösen.
const ART_LINIE_AUFLOESEN: StringName = &"linie_aufloesen"
## Ablehnungsgrund, solange die Prüfkette der Art fehlt.
const GRUND_NICHT_UMGESETZT: StringName = &"nicht_umgesetzt"
## Nutzdaten-Schlüssel der Kommandos `takt_setzen` und `linie_aufloesen`: die `quelle` der Linie
## (Ganzzahl). Text, damit der Wertbaum von Journal und Log ihn trägt.
const NUTZ_LINIE: String = "linie"
## Nutzdaten-Schlüssel von `takt_setzen`: die neue Taktstufe (Ganzzahl).
const NUTZ_STUFE: String = "stufe"
## Besitzer des Spielers; nur sein Fehlaufruf zählt in E (KI-Kommandos zählen nicht).
const BESITZER_SPIELER: int = KommandoDienst.BESITZER_SPIELER
## Fehlerart: ein Kommando wird ohne Annahme angewendet.
const FEHLER_ANWENDEN: StringName = &"anwenden_ohne_pruefung"
## Fehlerart: ein Ereignis erreicht das System, das keine Ereignisarten hat.
const FEHLER_EREIGNIS: StringName = &"ereignis_fremd"

var _einstellungen: KernEinstellungen
var _regeldaten: LiniennetzRegeldaten
var _welt: WeltLeser
var _abschnitt: LiniennetzAbschnitt
var _api: LiniennetzApi
var _anlegen_pruefung: LinieAnlegenPruefung
var _anlegen_wirkung: LinieAnlegenWirkung
var _aufloesen_pruefung: LinieAufloesenPruefung
var _takt_pruefung: TaktSetzenPruefung
var _aufloesen_wirkung: LinieAufloesenWirkung
var _takt_wirkung: TaktSetzenWirkung
var _taktstufen: Taktstufen
var _fracht: FrachtApi = null
var _schiffe: SchiffeApi = null
var _umlauf_quelle: UmlaufQuelle = null


## [param einstellungen] nur lesen, [param regeldaten] und [param welt] sind unveränderliche
## Lesesichten (Weltdaten-Lesesicht).
func _init(einstellungen: KernEinstellungen, regeldaten: LiniennetzRegeldaten, welt: WeltLeser) -> void:
	_einstellungen = einstellungen
	_regeldaten = regeldaten
	_welt = welt
	_abschnitt = LiniennetzAbschnitt.new(regeldaten, welt)
	_api = Aufrufe.new(self)
	_anlegen_pruefung = LinieAnlegenPruefung.new(regeldaten, welt)
	_anlegen_wirkung = LinieAnlegenWirkung.new(_anlegen_pruefung)
	_aufloesen_pruefung = LinieAufloesenPruefung.new()
	_aufloesen_wirkung = LinieAufloesenWirkung.new(_aufloesen_pruefung)
	_takt_pruefung = TaktSetzenPruefung.new(regeldaten)
	_takt_wirkung = TaktSetzenWirkung.new(_takt_pruefung)
	_taktstufen = Taktstufen.new(regeldaten)


## Holt die [FrachtApi] für die Meldungen `linie_angelegt` und `linie_aufgeloest` und die
## [SchiffeApi] für `linie_aufgeloest` (ADR-0005 §1 und §8, Nachtrag 2026-12-12; Matrix
## `liniennetz>schiffe>SchiffeApi`). Der Kern ruft den Hook auch an Fork-Kopien auf.
func apis_verdrahten(register: ApiRegister) -> void:
	_fracht = register.api(&"fracht", &"FrachtApi") as FrachtApi
	_schiffe = register.api(&"schiffe", &"SchiffeApi") as SchiffeApi
	# Nur für die Lesesicht (Matrix `liniennetz>schiffe>UmlaufQuelle`); ohne Anmeldung liefert die Sicht null.
	_umlauf_quelle = register.api_wenn_angemeldet(&"schiffe", &"UmlaufQuelle") as UmlaufQuelle


## Lesesicht des Liniennetzes (ADR-0005 §3): baut aus dem eigenen Zustand, der [UmlaufQuelle] und der Schiffe-Sicht
## des [param register] (`schiffe_zugeteilt` je Linie; fehlt die Sicht, zählt jede Linie 0). Ohne [UmlaufQuelle]
## null. Die Bezugsklassen bleiben leer, bis die Schiffe-Sicht eine Klasse je Linie liefert.
func lesesicht(register: LesesichtRegister) -> Lesesicht:
	if _umlauf_quelle == null:
		return null
	var zugeteilt: Dictionary[int, int] = {}
	var schiffe_sicht: SchiffeLesesicht = register.sicht(&"schiffe") as SchiffeLesesicht
	if schiffe_sicht != null:
		for linie: Linie in zustand().linien():
			zugeteilt[linie.quelle] = schiffe_sicht.schiffe_zugeteilt(linie.quelle)
	return LiniennetzLesesicht.aufbauen(zustand(), _regeldaten, _umlauf_quelle, zugeteilt,
			register.laufzeit_s())


## Zustand des Systems, zum Lesen für Tests und Lesesichten.
func zustand() -> LiniennetzZustand:
	return _abschnitt.zustand()


## Mittlerer Abstand der gefahrenen Abfahrten einer Richtung in Sekunden, sonst
## [constant AbstandsFenster.KEINE] (Story 013). Nur Anzeige; unbekannte Linie liefert `KEINE`.
func ist_abstand_s(linie: int, richtung: Linie.Richtung) -> int:
	if not zustand().hat(linie):
		return AbstandsFenster.KEINE
	var fehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	return AbstandsFenster.ist_abstand_s(zustand().linie(linie).richtung(richtung).abstaende, fehler)


## Die API, die der Host unter `liniennetz` und der Rolle `LiniennetzApi` beim Kern anmeldet.
func api() -> LiniennetzApi:
	return _api


## Zustandsschlüssel `liniennetz`.
func schluessel() -> StringName:
	return _abschnitt.schluessel()


## Version des Abschnitts: 1.
func version() -> int:
	return _abschnitt.version()


## Schreibt den Abschnitt; Format und Reihenfolge stehen in [LiniennetzAbschnitt].
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	_abschnitt.abschnitt_schreiben(schreiber)


## Liest den Abschnitt auf einer Kopie; false bei Scheitern, der Zustand bleibt dann.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	return _abschnitt.abschnitt_lesen(leser, version_)


## Unverdrahtete tiefe Kopie des Zustands für einen Fork.
func kopieren() -> Fachsystem:
	var kopie: Liniennetz = Liniennetz.new(_einstellungen, _regeldaten, _welt)
	for linie: Linie in _abschnitt.zustand().linien():
		kopie.zustand().setzen(linie.kopieren())
	return kopie


## Keine eigenen Ereignisarten.
func ereignisarten() -> Array[StringName]:
	return []


## Genau `takt_setzen` und `linie_aufloesen`; `linie_anlegen` ist Teil von `linie_kaufen`.
func kommandoarten() -> Array[StringName]:
	return [ART_TAKT_SETZEN, ART_LINIE_AUFLOESEN]


## Prüft [param kommando] mit der Kette seiner Art (`takt_setzen`, `linie_aufloesen`); liest die
## `nutzdaten` und bleibt wirkungsfrei: kein Fehlerzähler, kein Zustandswechsel (ADR-0005 §4,
## Wirkungsfreiheit). Eine fremde Art lehnt es mit [constant GRUND_NICHT_UMGESETZT] ab; der Kern
## ordnet Kommandos über `kommandoarten()` zu.
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	var grund: StringName = _grund(kommando)
	ergebnis.grund = grund
	ergebnis.angenommen = grund == &""
	return ergebnis


## Wiederholt die Prüfkette in Phase 255 gegen den Zustand am Ende der Sekunde (ADR-0005 §4,
## Anwendung). Scheitert sie, bleibt der Zustand; der Fehlaufruf zählt nur beim Spieler in E, ein
## KI-Kommando ist dann ein stiller Verlust (Story 010, AC-4). Sonst läuft `takt_setzen` über
## [TaktSetzenWirkung] (Stufe, Fenster leeren, `takt_seit` auf die Kommandosekunde, dann
## `takt_geaendert` an Schiffe; Story 014, AC-B1);
## `linie_aufloesen` läuft über [LinieAufloesenWirkung] (Status Aufgelöst, dann `linie_aufgeloest`
## an Schiffe, dann an Fracht, je einmal; Story 012, AC-B1).
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	var linie: int = _nutz_ganzzahl(kommando, NUTZ_LINIE, 0)
	if _grund(kommando) != &"":
		if kommando.besitzer == BESITZER_SPIELER:
			fehler_melden(FEHLER_ANWENDEN, linie)
		return Wirkung.new()
	var wirkung: Wirkung = Wirkung.new()
	if kommando.art == ART_TAKT_SETZEN:
		# Alter Wert vor der Änderung, nur aus dem eigenen Zustand (ADR-0015 Lücke 1, Option 1a).
		var alt: int = _takt_s_der_linie(linie)
		var grund: StringName = _takt_wirkung.anwenden(zustand(), _schiffe, linie, kommando.besitzer,
				_nutz_ganzzahl(kommando, NUTZ_STUFE, -1), kommando.zeitstempel)
		if grund == &"":
			wirkung.alter_wert = alt
	else:
		# `linie_aufloesen`: der Satz „Linie {Linie} aufgelöst“ führt kein {alt}; alter_wert bleibt 0.
		_aufloesen_wirkung.anwenden(zustand(), _schiffe, _fracht, linie, kommando.besitzer)
	return wirkung


## Takt der Linie [param linie] in Sekunden aus ihrer Stufe; 0, wenn die Linie oder die Stufe fehlt.
func _takt_s_der_linie(linie: int) -> int:
	var l: Linie = zustand().linie(linie)
	if l == null:
		return 0
	var takt: Taktstufen.Ergebnis = _taktstufen.takt_s(l.takt_stufe)
	return takt.wert if takt.ok else 0


## Das System hat keine Ereignisarten; jedes Ereignis ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	fehler_melden(FEHLER_EREIGNIS, ereignis.quelle)


## Startzustand einer neuen Welt: keine Linien (Annahme der Story, GDD nennt keine Startlinien).
func startzustand_anlegen(_gruendung: Gruendung, _lesesichten: LesesichtRegister) -> void:
	_abschnitt = LiniennetzAbschnitt.new(_regeldaten, _welt)


## Verwirft den Startzustand einer gescheiterten Gründung: der Abschnitt ist wieder leer (keine Linien).
func startzustand_verwerfen() -> void:
	_abschnitt = LiniennetzAbschnitt.new(_regeldaten, _welt)


# Erster Verstoß der Kette der Kommandoart, sonst `&""`. Wirkungsfrei.
func _grund(kommando: Kommando) -> StringName:
	var linie: int = _nutz_ganzzahl(kommando, NUTZ_LINIE, 0)
	if kommando.art == ART_TAKT_SETZEN:
		return _takt_pruefung.pruefen(zustand(), kommando.besitzer, linie,
				_nutz_ganzzahl(kommando, NUTZ_STUFE, -1))
	if kommando.art == ART_LINIE_AUFLOESEN:
		return _aufloesen_pruefung.pruefen(zustand(), kommando.besitzer, linie)
	return GRUND_NICHT_UMGESETZT


# Liest eine Ganzzahl aus den Nutzdaten; fehlt der Schlüssel oder ist der Wert keine Ganzzahl,
# gilt [param vorgabe] (die Kette lehnt das dann mit ihrem Grund ab).
func _nutz_ganzzahl(kommando: Kommando, schluessel: String, vorgabe: int) -> int:
	var wert: Variant = kommando.nutzdaten.get(schluessel, vorgabe)
	if typeof(wert) == TYPE_INT:
		return wert as int
	return vorgabe


## Rümpfe der [LiniennetzApi]: lesen den Zustand, ändern ihn nicht. Die Fachlogik folgt in den
## Stories 006 bis 018. Eine unbekannte oder aufgelöste Linie wird gemeldet.
class Aufrufe:
	extends LiniennetzApi

	const FEHLER_LINIE: StringName = &"linie_unbekannt_oder_aufgeloest"
	## Fehlerart: der Zähler `abfahrt` der Linie ist erschöpft (2^32 Kennungen vergeben).
	const FEHLER_ZAEHLER: StringName = &"abfahrt_zaehler_erschoepft"
	## Fehlerart: `abfahrten_neu` mit negativer Anzahl.
	const FEHLER_ANZAHL: StringName = &"abfahrten_neu_anzahl_negativ"
	## Fehlerart: `abfahrten_neu` bei einer Linie, deren `takt_stufe` die Taktstufen-Tabelle nicht kennt.
	const FEHLER_TAKT_STUFE: StringName = &"abfahrten_neu_takt_stufe_unbekannt"
	## Fehlerart: `abfahrt_reservieren` bei einer Linie, deren `takt_stufe` die Taktstufen-Tabelle nicht kennt.
	const FEHLER_RESERVIEREN_TAKT_STUFE: StringName = &"abfahrt_reservieren_takt_stufe_unbekannt"
	## Fehlerart: `abfahrt_storniert` mit negativer Anzahl.
	const FEHLER_STORNO_ANZAHL: StringName = &"abfahrt_storniert_anzahl_negativ"
	## Fehlerart: `abfahrt_storniert` bei einer Linie mit unbekannter `takt_stufe`.
	const FEHLER_STORNO_TAKT_STUFE: StringName = &"abfahrt_storniert_takt_stufe_unbekannt"

	var _haus: Liniennetz


	func _init(haus: Liniennetz) -> void:
		_haus = haus


	## Reserviert die nächste Abfahrt der Richtung (Story 011): `t_abfahrt` nach
	## [AbfahrtReservierung], `letzte_abfahrt` der einen Richtung wird fortgeschrieben, die andere
	## bleibt unberührt. Jede Reservierung vergibt die Kennung der Abfahrt ([AbfahrtKennung]) und
	## erhöht den Zähler. Bei unbekannter oder aufgelöster Linie (Fehlaufruf, E steigt), bei
	## erschöpftem Zähler oder unbekannter Taktstufe (beides Fehlaufrufe, Fehlerart
	## [constant FEHLER_RESERVIEREN_TAKT_STUFE] bei der Stufe) bleibt der Zustand; die Rückgabe ist
	## `t_bereit` ohne Kennung. [param t_bereit] liefert der Aufrufer in Spielzeit-Sekunden.
	func abfahrt_reservieren(linie: int, richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
		_aktiv_pruefen(linie)
		var ergebnis: Reservierung = Reservierung.new()
		ergebnis.t_abfahrt = t_bereit
		var z: LiniennetzZustand = _haus.zustand()
		if not z.hat(linie):
			return ergebnis
		var l: Linie = z.linie(linie)
		var takt: Taktstufen.Ergebnis = _haus._taktstufen.takt_s(l.takt_stufe)
		if l.status != Linie.Status.AKTIV:
			return ergebnis
		if not takt.ok:
			_haus.fehler_melden(FEHLER_RESERVIEREN_TAKT_STUFE, linie)
			return ergebnis
		var kennung: AbfahrtKennung = AbfahrtKennung.vergeben(l)
		if kennung == null:
			_haus.fehler_melden(FEHLER_ZAEHLER, linie)
			return ergebnis
		ergebnis.t_abfahrt = AbfahrtReservierung.reservieren(l.richtung(richtung), takt.wert, t_bereit)
		ergebnis.abfahrt = kennung
		ergebnis.kennung = kennung.zaehler
		return ergebnis


	## Meldet das tatsächliche Ablegen (Story 013): trägt den Abstand zur vorigen gefahrenen
	## Abfahrt ein und setzt `letzte_gefahren` ([AbfahrtGefahren]). Bei unbekannter oder
	## aufgelöster Linie bleibt der Zustand und E steigt um 1.
	func abfahrt_erfolgt(linie: int, richtung: Linie.Richtung, t_jetzt: int) -> void:
		if not _aktiv_pruefen(linie):
			return
		var l: Linie = _haus.zustand().linie(linie)
		AbfahrtGefahren.anwenden(l.richtung(richtung), l.takt_seit, t_jetzt,
				_haus._regeldaten.abstaende_fenster())


	## Liefert [param n] neue Abfahrtszeiten nach einem Taktwechsel (Story 015, [AbfahrtenNeu]) und
	## setzt `letzte_abfahrt` der Richtung auf die letzte. [param t_jetzt] ist die Kommandosekunde.
	## Bei unbekannter oder aufgelöster Linie, unbekannter Taktstufe oder negativem [param n] bleibt
	## der Zustand, die Liste ist leer und E steigt um 1 (Fehlerarten [constant FEHLER_LINIE],
	## [constant FEHLER_TAKT_STUFE], [constant FEHLER_ANZAHL]); `n = 0` liefert leer ohne Fehler.
	func abfahrten_neu(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]:
		var leer: Array[int] = []
		if not _aktiv_pruefen(linie):
			return leer
		if n < 0:
			_haus.fehler_melden(FEHLER_ANZAHL, linie)
			return leer
		var l: Linie = _haus.zustand().linie(linie)
		var takt: Taktstufen.Ergebnis = _haus._taktstufen.takt_s(l.takt_stufe)
		if not takt.ok:
			_haus.fehler_melden(FEHLER_TAKT_STUFE, linie)
			return leer
		return AbfahrtenNeu.anwenden(l.richtung(richtung), takt.wert, t_jetzt, n)


	## Storniert wartende Abfahrten (Story 017, [AbfahrtStorniert]): liefert [param n] neue Zeiten ab
	## der Sekunde [param t_jetzt] des Aufrufs und setzt `letzte_abfahrt` der Richtung auf die
	## letzte, bei `n = 0` auf `letzte_gefahren`. Der Zähler `abfahrt` und `abstaende` bleiben. Bei
	## unbekannter oder aufgelöster Linie, unbekannter Taktstufe oder negativem [param n] bleibt der
	## Zustand, die Liste ist leer und E steigt um 1.
	func abfahrt_storniert(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]:
		var leer: Array[int] = []
		if not _aktiv_pruefen(linie):
			return leer
		if n < 0:
			_haus.fehler_melden(FEHLER_STORNO_ANZAHL, linie)
			return leer
		var l: Linie = _haus.zustand().linie(linie)
		var takt: Taktstufen.Ergebnis = _haus._taktstufen.takt_s(l.takt_stufe)
		if not takt.ok:
			_haus.fehler_melden(FEHLER_STORNO_TAKT_STUFE, linie)
			return leer
		return AbfahrtStorniert.anwenden(l.richtung(richtung), takt.wert, t_jetzt, n)


	## Wirkungsfreie Prüfkette von `linie_anlegen` (Story 006); meldet keinen Fehler.
	func linie_anlegen_pruefen(besitzer: int, haefen: Array[int], stufe: int) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.grund = _haus._anlegen_pruefung.pruefen(_haus.zustand(), besitzer, haefen, stufe)
		ergebnis.angenommen = ergebnis.grund == &""
		return ergebnis


	## Wirkung von `linie_anlegen` (Story 007): prüft erneut; scheitert die Kette oder passt die
	## `quelle` nicht, bleibt der Zustand und der Fehlaufruf wird gemeldet. [param _t_jetzt] bleibt
	## ungenutzt: `takt_seit` startet bei −1.
	func linie_anlegen(quelle: int, besitzer: int, haefen: Array[int], stufe: int, _t_jetzt: int) -> void:
		var grund: StringName = _haus._anlegen_wirkung.anwenden(
				_haus.zustand(), _haus._fracht, quelle, besitzer, haefen, stufe)
		if grund != &"":
			_haus.fehler_melden(FEHLER_ANWENDEN, besitzer)


	## Wirkungsfreie Prüfkette von `linie_aufloesen` (Story 009); meldet keinen Fehler.
	func linie_aufloesen_pruefen(linie: int, besitzer: int) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.grund = _haus._aufloesen_pruefung.pruefen(_haus.zustand(), besitzer, linie)
		ergebnis.angenommen = ergebnis.grund == &""
		return ergebnis


	func linie_aufloesen(linie: int) -> void:
		_aktiv_pruefen(linie)


	# Wahr, wenn die Linie bekannt und aktiv ist; sonst meldet es den Fehlaufruf und ist falsch.
	func _aktiv_pruefen(quelle: int) -> bool:
		var z: LiniennetzZustand = _haus.zustand()
		if not z.hat(quelle) or z.linie(quelle).status != Linie.Status.AKTIV:
			_haus.fehler_melden(FEHLER_LINIE, quelle)
			return false
		return true
