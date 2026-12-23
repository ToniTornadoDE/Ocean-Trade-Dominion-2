## Modulhülle von Wirtschaft und Abrechnung (Story 008, ADR-0005 §1, §4, §5, §6, §8).
##
## Sitzt in der Systemordnung an der Stelle `wirtschaft`. Die Hülle hält die Konten, legt sie im
## Startzustand an und plant den ersten `stichtag`. Kommandoarten und Ereignisarten stehen nur als
## Namen da; die Fachlogik folgen die Stories 009 bis 019, bis dahin sind die Methoden Rümpfe.
## Fehlaufrufe gehen über [method Fachsystem.fehler_melden]; die Hülle hat keinen eigenen Zähler.
class_name Wirtschaft
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"wirtschaft"
## Besitzer des Spielers; ihn liefert der Register-Hook [method lesesicht].
const SPIELER_BESITZER: int = 1
## Version des Abschnitts `wirtschaft` (Format: [method abschnitt_schreiben]).
const VERSION: int = 1
## Kommandoart: Kredit aufnehmen.
const KOMMANDO_KREDIT_AUFNEHMEN: StringName = &"kredit_aufnehmen"
## Kommandoart: Kredit tilgen.
const KOMMANDO_KREDIT_TILGEN: StringName = &"kredit_tilgen"
## Ereignisart des Stichtags.
const EREIGNIS_STICHTAG: StringName = &"stichtag"
## Art der Fehlermeldung für ein Kommando fremder Art.
const FEHLER_KOMMANDOART: StringName = &"wirtschaft_unbekannte_kommandoart"
## Art der Fehlermeldung für ein Ereignis fremder Art.
const FEHLER_EREIGNISART: StringName = &"wirtschaft_unbekannte_ereignisart"
## Grund der Ablehnung eines Kommandos fremder Art.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"
## Antwort von [method kauf_pruefen]: der Kauf ist gedeckt.
const GRUND_OK: StringName = &"ok"
## Antwort von [method kauf_pruefen]: der Betrag ist 0 oder negativ.
const GRUND_BETRAG_UNGUELTIG: StringName = &"betrag_ungueltig"
## Antwort von [method kauf_pruefen]: der Besitzer hat kein Konto.
const GRUND_KEIN_KONTO: StringName = &"kein_konto"
## Antwort von [method kauf_pruefen]: die Kasse liegt unter dem Betrag.
const GRUND_KASSE_REICHT_NICHT: StringName = &"kasse_reicht_nicht"
## Ablehnung von `kredit_aufnehmen`: `schuld + betrag` läge über dem Kreditrahmen.
const GRUND_RAHMEN_UEBERSCHRITTEN: StringName = &"rahmen_ueberschritten"
## Ablehnung von `kredit_tilgen`: der Besitzer hat keine Schuld.
const GRUND_KEINE_SCHULD: StringName = &"keine_schuld"
## Ablehnung von `kredit_tilgen`: der Betrag liegt über der Schuld.
const GRUND_SCHULD_KLEINER: StringName = &"schuld_kleiner"
## Name der Invariante „Kaufmarken gegen Flotte“ (ADR-0005 §9).
const INVARIANTE_KAUFMARKEN: StringName = &"wirtschaft_kaufmarken_gegen_flotte"
## Schlüssel des Betrags in den Nutzdaten der Kredit-Kommandos.
const NUTZ_BETRAG: String = "betrag"
## Fehlaufruf: `kredit_aufnehmen` in der Wirkung trotz abgelehnter Prüfung.
const FEHLER_KREDIT: StringName = &"wirtschaft_kredit_abgelehnt"
## Fehlaufruf: `kredit_tilgen` in der Wirkung trotz abgelehnter Prüfung.
const FEHLER_TILGUNG: StringName = &"wirtschaft_tilgung_abgelehnt"
## Art der Fehlermeldung für einen unzulässigen Aufruf von [method kauf_buchen].
const FEHLER_KAUF: StringName = &"wirtschaft_kauf_ungueltig"
## Art der Fehlermeldung, wenn [method kauf_buchen] mit zu kleiner Kasse bucht (Programmfehler).
const FEHLER_KAUF_UNGEDECKT: StringName = &"wirtschaft_kauf_ungedeckt"
## Fehlaufruf: `fracht_abgeliefert` für einen Besitzer ohne Konto.
const FEHLER_ABLIEFERUNG: StringName = &"wirtschaft_ablieferung_ohne_konto"
## Fehlaufruf: `fracht_abgeliefert` für ein Paar ohne Distanz; der Erlös ist nur der Grundanteil.
const FEHLER_STRECKE: StringName = &"wirtschaft_ablieferung_ohne_strecke"
## Fehlaufruf: Der Stichtag rechnet zu einer anderen Sekunde als die Laufzeit des Registers; die
## Lesesicht
## der Flotte gilt nur für die Laufzeit, der Betrieb entfällt statt mit falscher Flotte zu rechnen.
const FEHLER_FLOTTE_ZEIT: StringName = &"wirtschaft_flotte_zeit"
## Fehlaufruf: Die Lesesicht `schiffe` hat keine Methode `flotte` (ADR-0005 §8).
const FEHLER_FLOTTE_SICHT: StringName = &"wirtschaft_flotte_ohne_sicht"
## Fehlaufruf: `stichtag` mit einer Quelle, die kein Konto hat.
const FEHLER_STICHTAG_OHNE_KONTO: StringName = &"wirtschaft_stichtag_ohne_konto"
## Kaufart Schiff, der einzige Sonderfall; andere Arten legen Investitionen und Netzstile fest.
const KAUF_ART_SCHIFF: int = 0

## Konten, aufsteigend nach Besitzer.
var konten: Array[Konto] = []

var _einstellungen: KernEinstellungen
var _regeldaten: WirtschaftRegeldaten
var _weltdaten: RefCounted
var _flotte_quelle: RefCounted
var _besitzer: Array[int]
var _api: WirtschaftApi = null
var _lesesichten: LesesichtRegister = null


## [param einstellungen] wird nur gelesen. [param regeldaten] sind die geprüften Regeldaten,
## [param weltdaten] die Weltdaten-API (`distanz`, `kaufpreis`, `betriebskosten_tag`) und
## [param flotte_quelle] die Lesesicht-Quelle der Flotte (`flotte(besitzer, klasse, sekunde)`); bei
## `null` liest Wirtschaft die Flotte aus der Lesesicht `schiffe` des Registers (ADR-0005 §8).
## [param besitzer] sind die Besitzer
## der Gründung (ab 1); Besitzer 0 und doppelte Einträge ergeben kein Konto.
func _init(einstellungen: KernEinstellungen, regeldaten: WirtschaftRegeldaten, weltdaten: RefCounted,
		flotte_quelle: RefCounted, besitzer: Array[int]) -> void:
	_einstellungen = einstellungen
	_regeldaten = regeldaten
	# Ein WeltLeser (so übergibt ihn der Host) kennt `kaufpreis` und `klasse_bekannt` nicht; die
	# Sicht übersetzt.
	_weltdaten = weltdaten
	if weltdaten is WeltLeser:
		_weltdaten = WirtschaftWeltsicht.new(weltdaten as WeltLeser)
	_flotte_quelle = flotte_quelle
	_besitzer = besitzer.duplicate()


## Das Konto von `besitzer`; null, wenn er keines hat (Besitzer 0 oder unbekannt).
func konto(besitzer: int) -> Konto:
	for k: Konto in konten:
		if k.besitzer == besitzer:
			return k
	return null


## Sekunde des frühesten geplanten Stichtags aller Konten; 0, solange keiner geplant ist.
func naechster_stichtag_s() -> int:
	var fruehester: int = 0
	for k: Konto in konten:
		if k.stichtag_s > 0 and (fruehester == 0 or k.stichtag_s < fruehester):
			fruehester = k.stichtag_s
	return fruehester


## Die Ereignisse, die der Kern einreiht (GDD Regel 9): je Konto genau ein `stichtag` mit dem Konto
## als Quelle, in der Reihenfolge der Konten (aufsteigend nach Besitzer). Die Reihenfolge innerhalb
## einer Sekunde ordnet die Warteschlange nach Phase und Quelle.
func geplante_ereignisse() -> Array[Ereignis]:
	var liste: Array[Ereignis] = []
	for k: Konto in konten:
		if k.stichtag_s > 0:
			var ereignis: Ereignis = Ereignis.new()
			ereignis.zeit = k.stichtag_s
			ereignis.art = EREIGNIS_STICHTAG
			ereignis.quelle = k.quelle
			liste.append(ereignis)
	return liste


## Prüft einen Kauf über `betrag` für `besitzer`; wirkungsfrei, ohne Fehlerzähler (GDD Regel 7).
## Reihenfolge: `betrag_ungueltig`, `kein_konto`, `kasse_reicht_nicht`, `ok`. Ein Dispo
## (`kasse` unter 0) reicht für keinen Betrag.
func kauf_pruefen(besitzer: int, betrag: int) -> StringName:
	if betrag <= 0:
		return GRUND_BETRAG_UNGUELTIG
	var k: Konto = konto(besitzer)
	if k == null:
		return GRUND_KEIN_KONTO
	if k.kasse < betrag:
		return GRUND_KASSE_REICHT_NICHT
	return GRUND_OK


## Bucht einen Kauf ohne Prüfung: der Betrag geht sofort von der Kasse ab und als Kaufzeile in die
## laufende Periode; bei [constant KAUF_ART_SCHIFF] legt es eine Kaufmarke (Klasse, aktuelle
## Weltsekunde) an. Betrag unter 1, Besitzer ohne Konto oder bei `schiff` eine unbekannte
## `klasse` buchen nichts und melden einen Fehler (false); der zählt nur beim Spieler in E, bei der KI
## nicht (ADR-0005 §4, Anwendung; Story 013, AC-B1). Eine zu kleine Kasse bucht trotzdem,
## meldet einen Fehler und lässt das Konto im Dispo (Programmfehler des Aufrufers).
func kauf_buchen(besitzer: int, betrag: int, art: int, klasse: int) -> bool:
	var k: Konto = konto(besitzer)
	if betrag <= 0 or k == null:
		_ablehnung_melden(FEHLER_KAUF, besitzer)
		return false
	var schiff: bool = art == KAUF_ART_SCHIFF
	if schiff and not _klasse_bekannt(klasse):
		_ablehnung_melden(FEHLER_KAUF, besitzer)
		return false
	var senke: FehlerPort = _fehler_port if _fehler_port != null else FehlerPort.new()
	if k.kasse < betrag:
		fehler_melden(FEHLER_KAUF_UNGEDECKT, besitzer)
	k.buchen(HauptbuchZeile.Art.KAUF, betrag, 0, senke)
	k.kasse_anwenden(HauptbuchZeile.Art.KAUF, betrag, senke)
	if schiff:
		var jetzt: int = _lesesichten.laufzeit_s() if _lesesichten != null else 0
		k.kaufmarken.append(Kaufmarke.neu(klassen_schluessel(klasse), jetzt))
	return true


## Erlös je TEU der Strecke `herkunft` nach `ziel` nach den Regeldaten und der Distanz der
## Weltdaten (0 bei gleichem Hafen oder fehlendem Paar: dann zählt nur der Grundanteil). Rein:
## ändert weder Konto noch Fehlerzähler.
func erloes_je_teu(herkunft: int, ziel: int) -> int:
	return WirtschaftFormeln.erloes_je_teu(_regeldaten.erloes_grund, _regeldaten.erloes_je_sm,
			_distanz(herkunft, ziel))


## Nimmt eine Ablieferung von `menge` TEU entgegen und bucht `menge · erloes_je_teu` sofort als
## Erlös in die laufende Periode von `besitzer`, nicht in die Kasse (GDD Regel 5 und 6). Liefert
## den gebuchten Erlös. Besitzer 0 oder ohne Konto bucht nichts (Rückgabe 0) und erhöht E um 1.
## Fehlt das Paar oder ist Herkunft gleich Ziel, zählt nur der Grundanteil; die Buchung erhöht E
## um 1, aber nur, wenn die Buchung zustande kommt. Eine Prüfung der Menge gibt es nicht;
## `menge` ≤ 0 bucht nichts und meldet nichts.
func fracht_abgeliefert(besitzer: int, herkunft: int, ziel: int, menge: int) -> int:
	var k: Konto = konto(besitzer)
	if k == null:
		fehler_melden(FEHLER_ABLIEFERUNG, besitzer)
		return 0
	var senke: FehlerPort = _fehler_port if _fehler_port != null else FehlerPort.new()
	var erloes: int = WirtschaftFormeln.erloes(menge, erloes_je_teu(herkunft, ziel))
	if not k.buchen(HauptbuchZeile.Art.ERLOES, erloes, menge, senke):
		return 0
	if _distanz(herkunft, ziel) <= 0:
		fehler_melden(FEHLER_STRECKE, besitzer)
	return erloes


## Lesesicht je Konto zur Laufzeit (Story 024; GDD Regel 13): Werte und tiefe Kopien, null ohne
## Konto. Liest nur: ändert weder Konto noch Fehlerzähler (eigene Senke für die Rechnung). Jeder
## Aufruf baut neu; die Sicht gilt nur für diesen Zeitpunkt.
func lesesicht_aufbauen(besitzer: int) -> WirtschaftLesesicht:
	var k: Konto = konto(besitzer)
	if k == null:
		return null
	var jetzt: int = _lesesichten.laufzeit_s() if _lesesichten != null else 0
	var tabelle: Dictionary[StringName, int] = _betriebskosten_tabelle()
	# Einmal für alle Konten: Der Bau der Schiffe-Sicht kopiert ihren ganzen Abschnitt. Sie gilt nur in diesem Aufruf (ADR-0005 §3).
	var schiffe: Lesesicht = _schiffe_sicht(_lesesichten)
	var flotte_jetzt: Dictionary[StringName, int] = _flotte_lesen(schiffe, besitzer, jetzt)
	var s: WirtschaftLesesicht = WirtschaftLesesicht.new()
	s.snapshot_id = -1
	s.gueltig_ab_s = jetzt
	s.besitzer = besitzer
	s.kasse = k.kasse
	s.schuld = k.schuld
	s.rahmen = _kreditrahmen(besitzer, schiffe)
	s.zustand = k.zustand()
	s.erloese = k.periode.erloese
	s.teu = k.periode.teu
	s.betrieb_aufgelaufen = WirtschaftFormeln.betrieb_periode(
			flotte_jetzt, k.kaufmarken, k.periode.beginn_s, jetzt, tabelle, FehlerPort.new())
	s.naechster_stichtag_s = k.stichtag_s
	s.periode_nummer = k.periode.nummer
	s.periode_beginn_s = k.periode.beginn_s
	s.flotte = flotte_jetzt.duplicate()
	for m: Kaufmarke in k.kaufmarken:
		s.kaufmarken.append(m.kopie())
	s.betriebskosten_tag = tabelle.duplicate()
	for z: HauptbuchZeile in k.hauptbuch:
		s.hauptbuch.append(z.kopie())
	s.summe = k.summe.kopie()
	var klassen: Array = []
	if _weltdaten != null and _weltdaten.has_method(&"klassen"):
		klassen = _weltdaten.call(&"klassen")
	for klasse: int in klassen:
		s.deckung[klasse] = kauf_pruefen(besitzer, _weltdaten.call(&"kaufpreis", klasse)) == GRUND_OK
	# Alle Konten (GDD Regel 13: Die KI-Reederei hat dieselbe Lesesicht); die Deckung rechnet `kauf_pruefen`.
	for andere: Konto in konten:
		s.kassen[andere.besitzer] = andere.kasse
		s.rahmen_je_besitzer[andere.besitzer] = _kreditrahmen(andere.besitzer, schiffe)
		s.schuld_je_besitzer[andere.besitzer] = andere.schuld
		s.zustand_je_besitzer[andere.besitzer] = andere.zustand()
		var je_klasse: Dictionary = {}
		for klasse: int in klassen:
			je_klasse[klasse] = kauf_pruefen(andere.besitzer, _weltdaten.call(&"kaufpreis", klasse)) == GRUND_OK
		s.deckung_je_besitzer[andere.besitzer] = je_klasse
	return s


## Schlüssel einer Klassenkennung in Flotte, Kaufmarken und Kostentabellen: die Kennung als Text
## (Klasse 1 wird `&"1"`). Alle Stellen von Wirtschaft nutzen diese eine Zuordnung.
static func klassen_schluessel(klasse: int) -> StringName:
	return StringName(str(klasse))


## Schritte 1 bis 4 des Stichtags `t_e` für [param k] (GDD Regel 9): Betrieb aus Flotte und
## Kaufmarken, Saldo (Erlöse minus Betrieb) auf die Kasse, Zinsen aus Schuld und Kasse nach dem
## Saldo, Tilgung aus dem Saldo. Die Flotte je Klasse liest es zur Sekunde `t_e` aus der
## Lesesicht-Quelle; Regeldaten und Weltdaten gelten wie beim Stichtag. Ändert Kasse und Schuld,
## legt Zeilen ab, faltet, beginnt die neue Periode und setzt den nächsten Stichtag (Schritte 5
## und 6, Story 015). Ohne Konto liefert es null.
func stichtag_rechnen(k: Konto, t_e: int) -> StichtagErgebnis:
	if k == null:
		return null
	var senke: FehlerPort = _fehler_port if _fehler_port != null else FehlerPort.new()
	var ergebnis: StichtagErgebnis = StichtagErgebnis.new()
	ergebnis.betrieb = WirtschaftFormeln.betrieb_periode(
			_flotte_zu(k.besitzer, t_e, _lesesichten, true), k.kaufmarken,
			k.periode.beginn_s, t_e, _betriebskosten_tabelle(), senke)
	ergebnis.saldo = GeldRechnung.geld_subtrahieren(k.periode.erloese, ergebnis.betrieb, senke)
	k.kasse = GeldRechnung.geld_addieren(k.kasse, ergebnis.saldo, senke)
	ergebnis.kasse_nach_saldo = k.kasse
	ergebnis.zinsen = WirtschaftFormeln.zinsen(k.schuld, k.kasse, k.periode.erloese,
			_regeldaten.zins_bp, _regeldaten.zinsdeckel_pm, senke.zaehler())
	k.kasse = GeldRechnung.geld_subtrahieren(k.kasse, ergebnis.zinsen, senke)
	ergebnis.kasse_nach_zinsen = k.kasse
	ergebnis.tilgung = WirtschaftFormeln.tilgung(ergebnis.saldo, k.schuld, k.kasse,
			_regeldaten.tilgung_pm, senke.zaehler())
	k.kasse = GeldRechnung.geld_subtrahieren(k.kasse, ergebnis.tilgung, senke)
	k.schuld = GeldRechnung.geld_subtrahieren(k.schuld, ergebnis.tilgung, senke)
	_hauptbuch_ablegen(k, ergebnis, t_e, senke)
	_neue_periode_beginnen(k, t_e)
	return ergebnis


## Schritt 5: legt Betrieb, Zinsen und automatische Tilgung als Zeilen der endenden Periode ab
## (Beträge von 0 entfallen; `tilgung` teilt die Zeile mit der manuellen Tilgung), nummeriert die
## Zeilen der Periode nach `periode_nr(t_e)` und faltet dann alles bis `periode_nr − perioden_max`
## je Art in die Summe seit Spielbeginn. Erlös, Kauf, Kredit und manuelle Tilgung stehen schon
## als Zeilen, weil ihre Buchung sie anlegt.
func _hauptbuch_ablegen(k: Konto, ergebnis: StichtagErgebnis, t_e: int, senke: FehlerPort) -> void:
	var nummer: int = WirtschaftFormeln.periode_nr(t_e, senke.zaehler())
	for z: HauptbuchZeile in k.hauptbuch:
		if z.periodennummer == k.periode.nummer:
			z.periodennummer = nummer
	k.periode.nummer = nummer
	k.buchen(HauptbuchZeile.Art.BETRIEB, ergebnis.betrieb, 0, senke)
	k.buchen(HauptbuchZeile.Art.ZINS, ergebnis.zinsen, 0, senke)
	k.buchen(HauptbuchZeile.Art.TILGUNG, ergebnis.tilgung, 0, senke)
	_falten(k, nummer - _regeldaten.perioden_max, senke)


## Faltet alle Zeilen mit Periodennummer bis [param grenze] in die Summe seit Spielbeginn, nach
## aufsteigender Periodennummer und Art, und löscht sie aus dem Hauptbuch.
func _falten(k: Konto, grenze: int, senke: FehlerPort) -> void:
	var alt: Array[HauptbuchZeile] = []
	var bleibt: Array[HauptbuchZeile] = []
	for z: HauptbuchZeile in k.hauptbuch:
		if z.periodennummer <= grenze:
			alt.append(z)
		else:
			bleibt.append(z)
	alt.sort_custom(func(a: HauptbuchZeile, b: HauptbuchZeile) -> bool:
		return a.periodennummer < b.periodennummer \
				or (a.periodennummer == b.periodennummer and a.art < b.art))
	for z: HauptbuchZeile in alt:
		k.summe.addieren(z.art, z.betrag, z.teu, senke)
	k.hauptbuch = bleibt


## Schritt 6: leere Periode ab [param t_e] mit der nächsten Nummer, Kaufmarken leer, nächster
## Stichtag aus `naechster_stichtag(t_e)`.
func _neue_periode_beginnen(k: Konto, t_e: int) -> void:
	k.periode = Periode.neu(k.periode.nummer + 1, t_e)
	k.kaufmarken.clear()
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	k.stichtag_s = WirtschaftFormeln.naechster_stichtag(t_e, zaehler)


## Das Objekt für die Rolle `WirtschaftApi`; dieselbe Instanz bei jedem Aufruf.
func api() -> WirtschaftApi:
	if _api == null:
		_api = Zugang.new(self)
	return _api


## Hook des Registers (ADR-0005 §3 und §7): die Lesesicht des Spielers (Besitzer 1) zum Stand des Verlaufs, den das
## Register vertritt; die Prognose liest sie im Fork. Liest nur und baut bei jedem Aufruf neu; null ohne Konto.
## Die Sicht anderer Besitzer liefert weiter [method lesesicht_aufbauen].
func lesesicht(_register: LesesichtRegister) -> Lesesicht:
	return lesesicht_aufbauen(SPIELER_BESITZER)


func schluessel() -> StringName:
	return SCHLUESSEL


func version() -> int:
	return VERSION


## Schreibt den Abschnitt `wirtschaft` Version 1 (Story 019, ADR-0005 §2). Alles sind Ganzzahlen
## außer der Klasse einer Kaufmarke (Text). Nichts Abgeleitetes steht darin: Zustand (Gedeckt oder
## Dispo), Kreditrahmen, Betrieb der laufenden Periode und der Terminkalender kommen beim Laden nicht
## aus dem Abschnitt, sondern aus den Feldern oder vom Kern.
##
## `stichtag_s` steht im Abschnitt, obwohl ADR-0005 §2 Abgeleitetes ausschließt: Es ist Zustand, nicht
## Ableitung. Es folgt aus dem Verlauf der Stichtage (Beginn der Periode und Regeldaten zur Zeit des
## Stichtags) und lässt sich beim Laden nicht sicher neu rechnen; AC-38 verlangt es als Teil von P.
##
## Feste Feldreihenfolge:
## 1. Anzahl der Konten n, aufsteigend nach `quelle` (damit nach Besitzer).
## 2. Je Konto:
##    a. `besitzer`, `kasse`, `schuld`, `stichtag_s` (Sekunde des nächsten Stichtags).
##    b. Laufende Periode: `nummer`, `beginn_s`, `erloese`, `teu`, `kaeufe`, `kredite`, `tilgungen`.
##    c. Kaufmarken: Anzahl, dann je Marke `klasse` (Text) und `kaufsekunde`, in Buchungsreihenfolge.
##    d. Hauptbuch (höchstens `perioden_max` · 6 Zeilen): Anzahl, dann je Zeile `periodennummer`,
##       `art`, `betrag`, `teu`, aufsteigend nach Periodennummer und Art.
##    e. Summe seit Spielbeginn: sechs Beträge in Reihenfolge von [enum HauptbuchZeile.Art], dann `teu`.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	var sortiert: Array[Konto] = konten.duplicate()
	sortiert.sort_custom(func(a: Konto, b: Konto) -> bool: return a.quelle < b.quelle)
	schreiber.ganzzahl(sortiert.size())
	for k: Konto in sortiert:
		schreiber.ganzzahl(k.besitzer)
		schreiber.ganzzahl(k.kasse)
		schreiber.ganzzahl(k.schuld)
		schreiber.ganzzahl(k.stichtag_s)
		schreiber.ganzzahl(k.periode.nummer)
		schreiber.ganzzahl(k.periode.beginn_s)
		schreiber.ganzzahl(k.periode.erloese)
		schreiber.ganzzahl(k.periode.teu)
		schreiber.ganzzahl(k.periode.kaeufe)
		schreiber.ganzzahl(k.periode.kredite)
		schreiber.ganzzahl(k.periode.tilgungen)
		schreiber.ganzzahl(k.kaufmarken.size())
		for m: Kaufmarke in k.kaufmarken:
			schreiber.text(String(m.klasse))
			schreiber.ganzzahl(m.kaufsekunde)
		var zeilen: Array[HauptbuchZeile] = k.hauptbuch.duplicate()
		zeilen.sort_custom(func(a: HauptbuchZeile, b: HauptbuchZeile) -> bool:
			return a.periodennummer < b.periodennummer \
					or (a.periodennummer == b.periodennummer and a.art < b.art))
		schreiber.ganzzahl(zeilen.size())
		for z: HauptbuchZeile in zeilen:
			schreiber.ganzzahl(z.periodennummer)
			schreiber.ganzzahl(z.art)
			schreiber.ganzzahl(z.betrag)
			schreiber.ganzzahl(z.teu)
		for art: int in HauptbuchZeile.ART_ANZAHL:
			schreiber.ganzzahl(k.summe.betraege[art])
		schreiber.ganzzahl(k.summe.teu)


## Liest den Abschnitt in der Reihenfolge von [method abschnitt_schreiben]. Kennt nur Version 1:
## jede andere Version liefert false, es gibt keine Migration (ADR-0002 §8, Story 019);
## jede andere Version, ein unlesbarer, zu kurzer oder zu langer Abschnitt, ein Besitzer ohne Konto,
## doppelte oder nicht aufsteigende Konten, eine ungültige Art, ein Betrag unter 1, eine negative TEU,
## doppelte oder nicht aufsteigende Zeilen (Periodennummer, Art) liefern
## false und lassen den Zustand unverändert. Rechnet nichts neu und plant keinen Stichtag.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var anzahl: int = leser.ganzzahl()
	var gelesen: Array[Konto] = []
	for i: int in maxi(anzahl, 0):
		var k: Konto = _konto_lesen(leser)
		if k == null or not leser.ok() or (not gelesen.is_empty() and k.quelle <= gelesen[-1].quelle):
			return false
		gelesen.append(k)
	if anzahl < 0 or not leser.ok() or not leser.am_ende():
		return false
	konten = gelesen
	return true


## Besitzer der Konten eines Abschnitts `wirtschaft` ([param werte] im Format von [method abschnitt_schreiben], Version
## [param version_]), aufsteigend; ändert nichts und braucht kein System. `null`, wenn der Abschnitt nicht lesbar ist
## (andere Version, zu kurz oder zu lang, ungültiges Konto, Konten nicht aufsteigend) - wie [method abschnitt_lesen].
## Die Migration der KI fragt damit, ob die Welt ein KI-Konto hält (ADR-0002 §8).
static func besitzer_aus_abschnitt(werte: Array, version_: int = VERSION) -> Variant:
	if version_ != VERSION:
		return null
	var leser: AbschnittLeser = AbschnittLeser.new(werte.duplicate(true))
	var anzahl: int = leser.ganzzahl()
	var besitzer_liste: Array[int] = []
	var letzte_quelle: int = -1
	for i: int in maxi(anzahl, 0):
		var k: Konto = _konto_lesen(leser)
		if k == null or not leser.ok() or (i > 0 and k.quelle <= letzte_quelle):
			return null
		letzte_quelle = k.quelle
		besitzer_liste.append(k.besitzer)
	if anzahl < 0 or not leser.ok() or not leser.am_ende():
		return null
	besitzer_liste.sort()
	return besitzer_liste


# Ein Konto in Feldreihenfolge; null bei Besitzer ohne Konto oder ungültigem Inhalt. Hält keinen Zustand.
static func _konto_lesen(leser: AbschnittLeser) -> Konto:
	var k: Konto = Konto.neu(leser.ganzzahl(), 0, 0)
	if k == null:
		return null
	k.kasse = leser.ganzzahl()
	k.schuld = leser.ganzzahl()
	k.stichtag_s = leser.ganzzahl()
	k.periode.nummer = leser.ganzzahl()
	k.periode.beginn_s = leser.ganzzahl()
	k.periode.erloese = leser.ganzzahl()
	k.periode.teu = leser.ganzzahl()
	k.periode.kaeufe = leser.ganzzahl()
	k.periode.kredite = leser.ganzzahl()
	k.periode.tilgungen = leser.ganzzahl()
	var marken: int = leser.ganzzahl()
	for i: int in maxi(marken, 0):
		var klasse: String = leser.text()
		var sekunde: int = leser.ganzzahl()
		if not leser.ok():
			return null
		k.kaufmarken.append(Kaufmarke.neu(StringName(klasse), sekunde))
	var zeilen: int = leser.ganzzahl()
	for i: int in maxi(zeilen, 0):
		var z: HauptbuchZeile = HauptbuchZeile.new()
		z.konto_quelle = k.quelle
		z.besitzer = k.besitzer
		z.periodennummer = leser.ganzzahl()
		z.art = leser.ganzzahl()
		z.betrag = leser.ganzzahl()
		z.teu = leser.ganzzahl()
		if not leser.ok() or not HauptbuchZeile.art_gueltig(z.art) or z.betrag <= 0 or z.teu < 0:
			return null
		if not k.hauptbuch.is_empty():
			var vorige: HauptbuchZeile = k.hauptbuch[-1]
			if z.periodennummer < vorige.periodennummer \
					or (z.periodennummer == vorige.periodennummer and z.art <= vorige.art):
				return null
		k.hauptbuch.append(z)
	for art: int in HauptbuchZeile.ART_ANZAHL:
		k.summe.betraege[art] = leser.ganzzahl()
	k.summe.teu = leser.ganzzahl()
	if marken < 0 or zeilen < 0:
		return null
	return k


## Tiefe Kopie für den Fork (Story 019): eigene Konten mit eigenen Arrays, Periode, Zeilen,
## Marken und Summe; geteilt werden nur die gelesenen Eingaben: Einstellungen, Regeldaten,
## Weltdaten und Flotten-Quelle (`_einstellungen`, `_regeldaten`, `_weltdaten`, `_flotte_quelle`).
func kopieren() -> Fachsystem:
	var kopie: Wirtschaft = Wirtschaft.new(_einstellungen, _regeldaten, _weltdaten, _flotte_quelle,
			_besitzer)
	for k: Konto in konten:
		kopie.konten.append(k.kopie())
	return kopie


func ereignisarten() -> Array[StringName]:
	return [EREIGNIS_STICHTAG]


func kommandoarten() -> Array[StringName]:
	return [KOMMANDO_KREDIT_AUFNEHMEN, KOMMANDO_KREDIT_TILGEN]


## Prüft ein Kommando von Wirtschaft; wirkungsfrei (ADR-0005 §4): ändert weder Konto noch
## Fehlerzähler noch Zufallsindex. `kredit_aufnehmen` lehnt in der Reihenfolge `betrag_ungueltig`
## (Betrag ≤ 0 oder keine Ganzzahl), `kein_konto`, `rahmen_ueberschritten` ab; `kredit_tilgen` in der
## Reihenfolge `betrag_ungueltig`, `kein_konto`, `keine_schuld`, `schuld_kleiner`,
## `kasse_reicht_nicht`. Andere Arten lehnt es mit `unbekannte_art` ab.
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	var grund: StringName = GRUND_UNBEKANNTE_ART
	if kommando.art == KOMMANDO_KREDIT_AUFNEHMEN:
		grund = _kredit_aufnehmen_grund(kommando)
	elif kommando.art == KOMMANDO_KREDIT_TILGEN:
		grund = _kredit_tilgen_grund(kommando)
	ergebnis.grund = grund
	ergebnis.angenommen = grund == GRUND_OK
	return ergebnis


## Wendet ein angenommenes Kommando an (Phase 255): wiederholt die volle Prüfung gegen den
## Zustand der Sekunde. `kredit_aufnehmen` erhöht `kasse` und `schuld` um den Betrag und bucht
## eine `kredit`-Zeile in die laufende Periode; `kredit_tilgen` senkt beide um den Betrag und bucht
## in die Zeile `tilgung` der Periode. [member Wirkung.betrag] trägt den Betrag. Eine
## Prüfung, die jetzt scheitert, ändert nichts und meldet einen Fehlaufruf; andere Arten ebenso.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	var wirkung: Wirkung = Wirkung.new()
	if kommando.art == KOMMANDO_KREDIT_TILGEN:
		return _kredit_tilgen_anwenden(kommando, wirkung)
	if kommando.art != KOMMANDO_KREDIT_AUFNEHMEN:
		fehler_melden(FEHLER_KOMMANDOART, kommando.besitzer)
		return wirkung
	if _kredit_aufnehmen_grund(kommando) != GRUND_OK:
		_ablehnung_melden(FEHLER_KREDIT, kommando.besitzer)
		return wirkung
	var betrag: int = _nutz_betrag(kommando)
	var k: Konto = konto(kommando.besitzer)
	var senke: FehlerPort = _fehler_port if _fehler_port != null else FehlerPort.new()
	k.buchen(HauptbuchZeile.Art.KREDIT, betrag, 0, senke)
	k.kasse_anwenden(HauptbuchZeile.Art.KREDIT, betrag, senke)
	k.schuld = GeldRechnung.geld_addieren(k.schuld, betrag, senke)
	wirkung.betrag = betrag
	return wirkung


## Behandelt ein Ereignis. Der `stichtag` rechnet alle sechs Schritte für das Konto, dessen `quelle`
## das Ereignis trägt, zur Sekunde des Ereignisses und plant den nächsten Stichtag des Kontos
## (Story 017, GDD Regel 9). Ein `stichtag` ohne Konto und jede andere Art sind Fehlaufrufe. Ein
## veraltetes `stichtag` (Zeit vor `stichtag_s` des Kontos) rechnet nichts und meldet nichts:
## es würde dieselbe Periode doppelt abrechnen; das GDD verlangt dafür keine Meldung. Ein späteres
## `stichtag` hat der Kern wegen `ereignisse_je_sekunde_max` nach hinten verschoben; es rechnet zur
## Sekunde, in der es läuft (`ereignis.zeit`), damit Flotte, Periodenbeginn und Nummer zur Laufzeit
## passen. Der nächste Stichtag folgt aus dieser Sekunde und bleibt derselbe wie ohne Verschiebung.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	if ereignis.art != EREIGNIS_STICHTAG:
		fehler_melden(FEHLER_EREIGNISART, ereignis.nummer)
		return
	var k: Konto = _konto_zu_quelle(ereignis.quelle)
	if k == null:
		fehler_melden(FEHLER_STICHTAG_OHNE_KONTO, ereignis.quelle)
		return
	if ereignis.zeit < k.stichtag_s:
		return
	stichtag_rechnen(k, ereignis.zeit)


## Hook [method Fachsystem.logbuch_werte] (ADR-0005 §7, ADR-0007 §3a Punkt 5): für einen eben gelaufenen `stichtag`
## `[saldo, 0]` der Periode, die er abgeschlossen hat. Der Saldo ist Erlöse minus Betrieb dieser Periode, gelesen aus
## ihren Hauptbuchzeilen (Nummer `periode.nummer − 1`; `perioden_max` ≥ 2 hält sie über das Falten hinaus), mit
## derselben Rechnung wie [method stichtag_rechnen]. Leer für andere Arten, ohne Konto und für einen veralteten
## Stichtag, der nichts gerechnet hat (die laufende Periode begann dann nicht zur Sekunde des Ereignisses).
## Liest nur: eigene Senke, kein Fehlerzähler, kein Zustand.
func logbuch_werte(ereignis: Ereignis) -> PackedInt64Array:
	if ereignis.art != EREIGNIS_STICHTAG:
		return PackedInt64Array()
	var k: Konto = _konto_zu_quelle(ereignis.quelle)
	if k == null or k.periode.beginn_s != ereignis.zeit:
		return PackedInt64Array()
	var geschlossen: int = k.periode.nummer - 1
	var erloese: int = 0
	var betrieb: int = 0
	for z: HauptbuchZeile in k.hauptbuch:
		if z.periodennummer != geschlossen:
			continue
		if z.art == HauptbuchZeile.Art.ERLOES:
			erloese = z.betrag
		elif z.art == HauptbuchZeile.Art.BETRIEB:
			betrieb = z.betrag
	return PackedInt64Array([GeldRechnung.geld_subtrahieren(erloese, betrieb, FehlerPort.new()), 0])


## Legt je Besitzer ab 1 ein Konto mit `startkapital` an und plant den ersten Stichtag nach der
## Laufzeit des Verlaufs.
func startzustand_anlegen(_gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten
	var t: int = lesesichten.laufzeit_s()
	konten.clear()
	var sortiert: Array[int] = _besitzer.duplicate()
	sortiert.sort()
	for besitzer: int in sortiert:
		if konto(besitzer) == null:
			var k: Konto = Konto.neu(besitzer, _regeldaten.startkapital, t)
			if k != null:
				konten.append(k)
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	for k: Konto in konten:
		k.stichtag_s = WirtschaftFormeln.naechster_stichtag(t, zaehler)


## Verwirft den Startzustand einer gescheiterten Gründung: kein Konto.
func startzustand_verwerfen() -> void:
	konten.clear()


## Invariante „je Konto und Klasse höchstens so viele Kaufmarken wie Schiffe“ (Story 016; GDD Core
## Rule 11, ADR-0005 §9). Die Prüfung liest nur die Lesesicht der Flotte und den eigenen Zustand und
## ändert nichts; ein Verstoß ist eine Meldung je Konto und Klasse.
func invarianten() -> Array[Invariante]:
	var inv: Invariante = Invariante.new()
	inv.name = INVARIANTE_KAUFMARKEN
	inv.pruefung = func(lesesichten: LesesichtRegister) -> bool:
		return kaufmarken_verstoesse(lesesichten).is_empty()
	return [inv]


## Paare (x = Besitzer, y = Klasse), deren Kaufmarken die Schiffe der Klasse zur Weltsekunde der
## [param lesesichten] übersteigen, aufsteigend nach Besitzer und Klasse. Ohne Flotte (weder Quelle
## noch Schiffe im Register): jede Kaufmarke ist ein Verstoß. Ändert weder Konto noch Fehlerzähler.
func kaufmarken_verstoesse(lesesichten: LesesichtRegister) -> Array[Vector2i]:
	var verstoesse: Array[Vector2i] = []
	if lesesichten == null:
		return verstoesse
	for k: Konto in konten:
		var flotte: Dictionary[StringName, int] = _flotte_zu(
				k.besitzer, lesesichten.laufzeit_s(), lesesichten)
		var marken: Dictionary[StringName, int] = {}
		for m: Kaufmarke in k.kaufmarken:
			marken[m.klasse] = marken.get(m.klasse, 0) + 1
		var klassen: Array[int] = []
		for klasse: StringName in marken.keys():
			if marken[klasse] > flotte.get(klasse, 0):
				klassen.append(String(klasse).to_int())
		klassen.sort()
		for klasse: int in klassen:
			verstoesse.append(Vector2i(k.besitzer, klasse))
	return verstoesse


## Merkt das Register des eigenen Verlaufs für die Kaufsekunde; der Kern ruft es nach Laden,
## Gründung und Fork, die Kopie eines Forks liest so die Zeit des Forks, nicht die des Originals.
func nach_laden_ableiten(lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten


## Das Konto mit der Kennung [param quelle]; null, wenn keines sie trägt.
func _konto_zu_quelle(quelle: int) -> Konto:
	for k: Konto in konten:
		if k.quelle == quelle:
			return k
	return null


## Kreditrahmen von [param besitzer] aus der Flotte der Lesesicht [param schiffe] und `kaufpreis` der Weltdaten;
## wirkungsfrei (eigene Senke statt des Fehlerzählers). 0 ohne Lesesicht-Quelle oder Weltdaten.
func _kreditrahmen(besitzer: int, schiffe: Lesesicht) -> int:
	if _weltdaten == null or not _weltdaten.has_method(&"klassen") \
			or not _weltdaten.has_method(&"kaufpreis"):
		return 0
	var jetzt: int = _lesesichten.laufzeit_s() if _lesesichten != null else 0
	var flotte: Dictionary[StringName, int] = {}
	var preise: Dictionary[StringName, int] = {}
	for klasse: int in _weltdaten.call(&"klassen"):
		var n: int = _flotte_n(schiffe, besitzer, klasse, jetzt)
		if n > 0:
			flotte[StringName(str(klasse))] = n
			preise[StringName(str(klasse))] = _weltdaten.call(&"kaufpreis", klasse)
	var senke: FehlerPort = FehlerPort.new()
	var wert: int = WirtschaftFormeln.flottenwert(flotte, preise, senke)
	return WirtschaftFormeln.kreditrahmen(wert, _regeldaten.rahmen_pm, senke.zaehler())


## Flotte von [param besitzer] je Klassenschlüssel zur Sekunde [param sekunde]; Klassen ohne
## Schiff fehlen. Leer ohne Quelle oder Weltdaten. Ohne übergebene Quelle liest es die Lesesicht
## `schiffe` aus [param register]; sie gilt nur für dessen Laufzeit. Weicht [param sekunde] davon
## ab,
## oder fehlt der Sicht `flotte`, ist die Flotte leer; mit [param melden] zählt das als Fehlaufruf.
func _flotte_zu(besitzer: int, sekunde: int, register: LesesichtRegister,
		melden: bool = false) -> Dictionary[StringName, int]:
	var flotte: Dictionary[StringName, int] = {}
	if _weltdaten == null or not _weltdaten.has_method(&"klassen"):
		return flotte
	var lesesicht: Lesesicht = null
	if _flotte_quelle == null and register != null:
		if sekunde != register.laufzeit_s():
			if melden:
				fehler_melden(FEHLER_FLOTTE_ZEIT, besitzer)
			return flotte
		lesesicht = _schiffe_sicht(register)
		if lesesicht != null and not lesesicht.has_method(&"flotte"):
			if melden:
				fehler_melden(FEHLER_FLOTTE_SICHT, besitzer)
			return flotte
	return _flotte_lesen(lesesicht, besitzer, sekunde)


## Flotte von [param besitzer] je Klassenschlüssel aus der übergebenen Quelle zur Sekunde [param sekunde], sonst aus
## [param lesesicht]; Klassen ohne Schiff fehlen. Leer ohne Weltdaten oder ohne beide Wege. Meldet nichts.
func _flotte_lesen(lesesicht: Lesesicht, besitzer: int, sekunde: int) -> Dictionary[StringName, int]:
	var flotte: Dictionary[StringName, int] = {}
	if _weltdaten == null or not _weltdaten.has_method(&"klassen"):
		return flotte
	for klasse: int in _weltdaten.call(&"klassen"):
		var n: int = _flotte_n(lesesicht, besitzer, klasse, sekunde)
		if n > 0:
			flotte[klassen_schluessel(klasse)] = n
	return flotte


## Lesesicht `schiffe` aus [param register]; null ohne Register, ohne Modul oder wenn eine Quelle
## übergeben ist.
func _schiffe_sicht(register: LesesichtRegister) -> Lesesicht:
	if _flotte_quelle != null or register == null:
		return null
	return register.sicht(&"schiffe")


## Zahl der Schiffe von [param besitzer] und [param klasse]: aus der übergebenen Quelle zur Sekunde
## [param sekunde], sonst aus [param lesesicht] (Stand der Laufzeit); 0 ohne beides.
func _flotte_n(lesesicht: Lesesicht, besitzer: int, klasse: int, sekunde: int) -> int:
	if _flotte_quelle != null:
		if not _flotte_quelle.has_method(&"flotte"):
			return 0
		return _flotte_quelle.call(&"flotte", besitzer, klasse, sekunde)
	if lesesicht == null or not lesesicht.has_method(&"flotte"):
		return 0
	var je_klasse: Dictionary = lesesicht.call(&"flotte", besitzer)
	return je_klasse.get(klassen_schluessel(klasse), 0)


## Betriebskosten je Tag nach Klassenschlüssel aus den Weltdaten; leer ohne Weltdaten.
func _betriebskosten_tabelle() -> Dictionary[StringName, int]:
	var tabelle: Dictionary[StringName, int] = {}
	if _weltdaten == null or not _weltdaten.has_method(&"klassen") \
			or not _weltdaten.has_method(&"betriebskosten_tag"):
		return tabelle
	for klasse: int in _weltdaten.call(&"klassen"):
		tabelle[klassen_schluessel(klasse)] = _weltdaten.call(&"betriebskosten_tag", klasse)
	return tabelle


## Erster Verstoß der Kette von `kredit_aufnehmen`, sonst [constant GRUND_OK]. Wirkungsfrei.
func _kredit_aufnehmen_grund(kommando: Kommando) -> StringName:
	var betrag: int = _nutz_betrag(kommando)
	if betrag <= 0:
		return GRUND_BETRAG_UNGUELTIG
	var k: Konto = konto(kommando.besitzer)
	if k == null:
		return GRUND_KEIN_KONTO
	if k.schuld + betrag > _kreditrahmen(kommando.besitzer, _schiffe_sicht(_lesesichten)):
		return GRUND_RAHMEN_UEBERSCHRITTEN
	return GRUND_OK


## Erster Verstoß der Kette von `kredit_tilgen`, sonst [constant GRUND_OK]. Wirkungsfrei; nur das
## Konto zählt, keine Weltdaten.
func _kredit_tilgen_grund(kommando: Kommando) -> StringName:
	var betrag: int = _nutz_betrag(kommando)
	if betrag <= 0:
		return GRUND_BETRAG_UNGUELTIG
	var k: Konto = konto(kommando.besitzer)
	if k == null:
		return GRUND_KEIN_KONTO
	if k.schuld <= 0:
		return GRUND_KEINE_SCHULD
	if betrag > k.schuld:
		return GRUND_SCHULD_KLEINER
	if k.kasse < betrag:
		return GRUND_KASSE_REICHT_NICHT
	return GRUND_OK


## Wirkung von `kredit_tilgen`: wiederholt die Prüfung, senkt `kasse` und `schuld`, bucht `tilgung`.
func _kredit_tilgen_anwenden(kommando: Kommando, wirkung: Wirkung) -> Wirkung:
	if _kredit_tilgen_grund(kommando) != GRUND_OK:
		_ablehnung_melden(FEHLER_TILGUNG, kommando.besitzer)
		return wirkung
	var betrag: int = _nutz_betrag(kommando)
	var k: Konto = konto(kommando.besitzer)
	var senke: FehlerPort = _fehler_port if _fehler_port != null else FehlerPort.new()
	k.buchen(HauptbuchZeile.Art.TILGUNG, betrag, 0, senke)
	k.kasse_anwenden(HauptbuchZeile.Art.TILGUNG, betrag, senke)
	k.schuld = GeldRechnung.geld_subtrahieren(k.schuld, betrag, senke)
	wirkung.betrag = betrag
	return wirkung


## Scheitert die wiederholte Prüfung in der Wirkung, zählt der Fehlaufruf nur beim Spieler in E;
## ein KI-Kommando ist ein stiller Verlust (ADR-0005 §4, Anwendung; wie Liniennetz).
func _ablehnung_melden(art: StringName, besitzer: int) -> void:
	if besitzer == KommandoDienst.BESITZER_SPIELER:
		fehler_melden(art, besitzer)


## Betrag aus den Nutzdaten; 0, wenn er fehlt oder keine Ganzzahl ist.
func _nutz_betrag(kommando: Kommando) -> int:
	var wert: Variant = kommando.nutzdaten.get(NUTZ_BETRAG, 0)
	return wert as int if typeof(wert) == TYPE_INT else 0


## Distanz der Weltdaten in sm; 0 ohne Weltdaten, bei gleichem Hafen oder fehlendem Paar.
func _distanz(herkunft: int, ziel: int) -> int:
	if _weltdaten == null or not _weltdaten.has_method(&"distanz") or herkunft == ziel:
		return 0
	return maxi(_weltdaten.call(&"distanz", herkunft, ziel), 0)


func _klasse_bekannt(klasse: int) -> bool:
	return _weltdaten != null and _weltdaten.has_method(&"klasse_bekannt") \
			and _weltdaten.call(&"klasse_bekannt", klasse)


## Zugang für andere Systeme; alle Methoden leiten an die Hülle.
class Zugang extends WirtschaftApi:
	var _huelle: Wirtschaft

	func _init(huelle: Wirtschaft) -> void:
		_huelle = huelle

	func kauf_pruefen(besitzer: int, betrag: int) -> bool:
		return _huelle.kauf_pruefen(besitzer, betrag) == GRUND_OK

	func kauf_buchen(besitzer: int, betrag: int, art: int, klasse: int) -> bool:
		return _huelle.kauf_buchen(besitzer, betrag, art, klasse)

	func erloes_je_teu(herkunft: int, ziel: int) -> int:
		return _huelle.erloes_je_teu(herkunft, ziel)

	func fracht_abgeliefert(besitzer: int, herkunft: int, ziel: int, menge: int) -> int:
		return _huelle.fracht_abgeliefert(besitzer, herkunft, ziel, menge)
