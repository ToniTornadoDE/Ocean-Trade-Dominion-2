## Modulhülle von Engpass und Grundsätze (Engpass Story 003, ADR-0005 §1, §4, §8, TR-engpass-002,
## TR-engpass-005, TR-engpass-007).
##
## Sitzt an der Stelle `engpass` der Systemordnung (vierte Stelle) und tritt beim Kern nur als
## [Fachsystem] auf. Einzige Kommandoart ist `grundsatz_setzen`, nur als Name; `kais_setzen` ist
## Teil von `kai_kaufen`, kein Kommando. Keine eigenen Ereignisarten. Fehlaufrufe gehen über
## [method Fachsystem.fehler_melden] an E des Kerns, ohne eigenen Zähler.
##
## [SchiffeApi] holt die Hülle im Hook `apis_verdrahten` über das [ApiRegister] (ADR-0005 §1,
## Nachtrag 2026-12-12), nicht im Konstruktor. Die Methoden der [EngpassApi] halten eine kleine
## Fassade ([Aufrufe]); sie sind Rümpfe, die Fachlogik folgt in den Stories 005 bis 023.
## Der Abschnitt `engpass` wird in `abschnitt_schreiben` und `abschnitt_lesen` geführt (Story 006).
class_name Engpass
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"engpass"
## Version des Abschnitts `engpass`.
const VERSION: int = 1
## Kommandoart: Grundsatz setzen.
const ART_GRUNDSATZ_SETZEN: StringName = &"grundsatz_setzen"
## Ablehnungsgrund von `kais_setzen_pruefen`: der Hafen ist den Weltdaten unbekannt.
const GRUND_HAFEN_UNBEKANNT: StringName = &"hafen_unbekannt"
## Ablehnungsgrund von `kais_setzen_pruefen`: die Zahl liegt unter 1 oder über `kais_max`.
const GRUND_KAIS_UNGUELTIG: StringName = &"kais_ungueltig"
## Ablehnungsgrund von `kais_setzen_pruefen`: die Zahl ist die geltende.
const GRUND_KAIS_UNVERAENDERT: StringName = &"kais_unveraendert"
## Vorbelegung von `kais_max` (Regeldaten `E0`/`IN0`), bis Investitionen und Netzstile den Wert über
## [method kais_max_setzen] liefert; der Wert gehört nach dem GDD Investitionen (Regel 13).
const KAIS_MAX_VORGABE: int = 4
## Ablehnungsgrund: das Fach gibt es nicht.
const GRUND_FACH_UNBEKANNT: StringName = &"fach_unbekannt"
## Ablehnungsgrund: die Wahl gibt es im Fach nicht.
const GRUND_WAHL_UNBEKANNT: StringName = &"wahl_unbekannt"
## Ablehnungsgrund: der Besitzer liegt nicht zwischen 1 und 255. Der Kern lässt so ein Kommando nicht ein
## (`RegelWechsel._vorab_gueltig`); der Grund ist eine Schutzprüfung und steht nicht im GDD.
const GRUND_BESITZER_UNGUELTIG: StringName = &"besitzer_ungueltig"
## Ablehnungsgrund: die Wahl gilt schon.
const GRUND_WAHL_UNVERAENDERT: StringName = &"wahl_unveraendert"
## Schlüssel `fach` in den Nutzdaten von `grundsatz_setzen`.
const NUTZ_FACH: String = "fach"
## Schlüssel `wahl` in den Nutzdaten von `grundsatz_setzen`.
const NUTZ_WAHL: String = "wahl"
## Ablehnungsgrund für eine fremde Kommandoart.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"
## Fehlerart: ein Kommando wird ohne Annahme angewendet.
const FEHLER_ANWENDEN: StringName = &"engpass_anwenden_ohne_pruefung"
## Fehlerart: `kai_anfragen` im Rückruf `kai_zugewiesen` für dasselbe Paar (ADR-0005 §8).
const FEHLER_ANFRAGE_IM_RUECKRUF: StringName = &"engpass_anfrage_im_rueckruf"
## Fehlerart: ein Aufrufbaum erreicht die fünfte Ebene (ADR-0005 §8); der Aufruf bricht ab.
const FEHLER_TIEFE: StringName = &"engpass_aufrufbaum_zu_tief"
## Tiefengrenze: höchstens so viele ineinander liegende `kai_freigeben` (Schiffe, Engpass, Schiffe,
## Engpass sind vier Ebenen; ein drittes `kai_freigeben` wäre die fünfte).
const FREIGABE_TIEFE_MAX: int = 2
## Fehlerart: `kai_anfragen` für ein Schiff, das schon in der Warteschlange des Paars steht.
const FEHLER_ANFRAGE_DOPPELT: StringName = &"engpass_anfrage_doppelt"
## Fehlerart: `kai_freigeben` ohne Eintrag, bei `belegt` 0 oder für ein wartendes Schiff.
const FEHLER_FREIGABE_OHNE_KAI: StringName = &"engpass_freigabe_ohne_kai"
## Fehlerart: `kai_verlassen` für ein Schiff, das nicht wartet.
const FEHLER_VERLASSEN_OHNE_WARTEN: StringName = &"engpass_verlassen_ohne_warten"
## Fehlerart: `kais_setzen` fällt in der wiederholten Prüfung durch (Story 012).
const FEHLER_ANFRAGE_AM_KAI: StringName = &"engpass_anfrage_am_kai"
const FEHLER_KAIS_SETZEN_ABGELEHNT: StringName = &"engpass_kais_setzen_abgelehnt"
## Fehlerart: ein Ereignis erreicht Engpass, das keine eigenen Ereignisarten hat.
const FEHLER_EREIGNIS: StringName = &"engpass_ereignis_unerwartet"
## Name der Invariante `belegt` gegen die Schiffe Am Kai (Story 022; ADR-0005 §9).
const INVARIANTE_BELEGT: StringName = &"engpass_belegt_gleich_schiffe_am_kai"
## Fehlerart: die Lesesicht von Fracht fehlt im Register; die wartende Ladung von b zählt dann 0 (Story 036).
const FEHLER_FRACHT_SICHT_FEHLT: StringName = &"engpass_fracht_sicht_fehlt"
## Fehlerart: für die Ordnung Am Kai fehlt die Lesesicht von Liniennetz oder Schiffe im Register; der Takt gilt dann als
## unbekannt, die Lösch-Menge als 0 (Story 038).
const FEHLER_ORDNUNG_SICHT_FEHLT: StringName = &"engpass_ordnung_sicht_fehlt"
## Schlüssel von Liniennetz im Lesesicht-Register (ADR-0005 §3).
const LINIENNETZ_SICHT: StringName = &"liniennetz"
## Schlüssel von Fracht im Lesesicht-Register (ADR-0005 §3).
const FRACHT_SICHT: StringName = &"fracht"
## Schlüssel von Schiffe im Lesesicht-Register (ADR-0005 §3).
const SCHIFFE_SICHT: StringName = &"schiffe"

var _einstellungen: KernEinstellungen
var _regeldaten: EngpassRegeldaten
var _welt: WeltLeser
var _api: EngpassApi
var _schiffe: SchiffeApi = null
## Wirtschaft für `wert_ersatz` (lesend); gesetzt im Hook `apis_verdrahten`. Null nur in Tests, die Engpass ohne
## Register bauen; im Spielerbau lehnt der Kern den Start ohne sie ab.
var _wirtschaft: WirtschaftApi = null
## Lesesichten des Verlaufs; liefert die Laufzeit für `anfrage_t` und `stau_seit` (Story 008).
var _lesesichten: LesesichtRegister = null
var _zustand: EngpassZustand = EngpassZustand.new()
# Quelle eines Tests für `takt_h` und Lösch-Menge der Ordnungen von Am Kai; im Spiel null, dann liest
# [RegisterOrdnung] die Lesesichten des Verlaufs (Stories 013 und 038).
var _ordnung_quelle: EngpassOrdnung.Quelle = null
# Woher die Lesesicht je Paar die wartende Ladung von b und die Linien am Hafen liest (Story 019).
var _sicht_quelle: EngpassPaarSicht.Quelle = null
# Obergrenze der Kais je Besitzer und Hafen; Besitz von Investitionen und Netzstile, hier nur gelesen.
var _kais_max: int = KAIS_MAX_VORGABE
# Paarschlüssel, deren Rückruf `kai_zugewiesen` gerade läuft; flüchtig, nicht im Abschnitt.
var _im_rueckruf: Dictionary[int, bool] = {}
# Zahl der ineinander liegenden `kai_freigeben`; flüchtig, nicht im Abschnitt.
var _freigabe_tiefe: int = 0


## [param einstellungen] wird nur gelesen; [param regeldaten] und [param welt] (für `start_kais`)
## sind unveränderliche Lesesichten.
func _init(einstellungen: KernEinstellungen, regeldaten: EngpassRegeldaten, welt: WeltLeser) -> void:
	_einstellungen = einstellungen
	_regeldaten = regeldaten
	_welt = welt
	_api = Aufrufe.new(self)


## Holt [SchiffeApi] für `kai_zugewiesen` (ADR-0005 §1, Nachtrag 2026-12-12) und [WirtschaftApi] für `wert_ersatz`
## (Nachtrag 2026-12-16, §8). Der Kern ruft den Hook auch an Fork-Kopien auf; `kopieren()` übernimmt die APIs nicht.
func apis_verdrahten(register: ApiRegister) -> void:
	_schiffe = register.api(&"schiffe", &"SchiffeApi") as SchiffeApi
	_wirtschaft = register.api(&"wirtschaft", &"WirtschaftApi") as WirtschaftApi


## Test-Naht: setzt die [WirtschaftApi], aus der `wert_ersatz` `erloes_je_teu` liest, ohne [ApiRegister]; `null`
## heißt: `wert_ersatz` ist 0. Erlaubt nach ADR-0005 Nachtrag 2026-12-16 (§1 „Keine Setzmethode des Hosts“, §8): eine Test-Naht
## ohne Register, die nur Tests rufen. Im Spiel holt [method apis_verdrahten] sie, die der Host (`HostStart`) angemeldet hat.
func wirtschaft_setzen(wirtschaft: WirtschaftApi) -> void:
	_wirtschaft = wirtschaft


## Setzt die Lesesichten, aus denen Engpass die Laufzeit liest (Story 008).
func lesesichten_setzen(lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten


## Beginnt mit einem leeren Zustand (ADR-0005 §1; über einer laufenden Welt blieben sonst deren Kais, Warteschlangen und
## Grundsätze). Der Kern gibt hier die Lesesichten des Verlaufs; Engpass merkt sie sich für die Laufzeit.
func startzustand_anlegen(_gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	_zustand = EngpassZustand.new()
	lesesichten_setzen(lesesichten)


## Verwirft den Startzustand einer gescheiterten Gründung: der Zustand ist wieder leer (keine Kais, keine Grundsätze).
func startzustand_verwerfen() -> void:
	_zustand = EngpassZustand.new()


## Nach dem Laden merkt sich Engpass die Lesesichten; es leitet nichts ab.
func nach_laden_ableiten(lesesichten: LesesichtRegister) -> void:
	lesesichten_setzen(lesesichten)


## Hook `nach_laden` (Story 023; GDD Edge Case „neue Regeldaten ändern `start_kais`“, Regel 4; ADR-0002 §9
## Schritt 9): Steigt `start_kais` eines Hafens, liegt `belegt` unter der geltenden Kaizahl, obwohl Wartende
## stehen; der Zustand speichert den alten Wert nicht, also zeigt genau dieser Widerspruch die Steigerung.
## Je Paar in Schlüsselordnung weist [method zuweisen] zu (Ordnung nach Story 013 und 014, je Schiff ein
## `kai_zugewiesen`). Eine gespeicherte Abweichung gilt über [method kais_von]; sinkt die Zahl unter `belegt`,
## bleibt alles, wie es ist. Ohne Wartende oder ohne Platz ändert sich nichts.
func nach_laden(_ladekontext: Ladekontext) -> void:
	for schluessel_: int in _zustand.paar_schluessel():
		var besitzer: int = EngpassZustand.schluessel_besitzer(schluessel_)
		var hafen: int = EngpassZustand.schluessel_hafen(schluessel_)
		var p: EngpassZustand.EngpassPaar = _zustand.paar_zu_schluessel(schluessel_)
		if p == null or p.warteschlange.is_empty() or p.belegt >= kais_von(besitzer, hafen):
			continue
		zuweisen(besitzer, hafen)
		eintrag_bereinigen(besitzer, hafen)


## Setzt `kais_max` aus den Regeldaten von Investitionen und Netzstile (GDD Regel 6, Regel 13 dort).
func kais_max_setzen(kais_max: int) -> void:
	_kais_max = kais_max


## Test-Naht: setzt eine feste Quelle für `takt_h` und Lösch-Menge der Ordnungen (Story 013). Im Spiel ruft sie niemand
## (ADR-0005 §1 „Keine Setzmethode des Hosts“): Ohne gesetzte Quelle liest [RegisterOrdnung] die Lesesichten des Verlaufs.
func ordnung_quelle_setzen(quelle: EngpassOrdnung.Quelle) -> void:
	_ordnung_quelle = quelle


## Teilprüfung von `kais_setzen` (Story 011; GDD Regel 6): wirkungsfrei, liest nur. Erster Grund gilt:
## `hafen_unbekannt` (Weltdaten kennen den Hafen nicht), `kais_ungueltig` (Zahl unter 1 oder über
## `kais_max`; auch bei einem Besitzer außerhalb 1 bis 255, der keine Kais hat),
## `kais_unveraendert` (Zahl gleich der geltenden von [param besitzer], siehe [method kais_von]).
func kais_setzen_pruefen(besitzer: int, hafen: int, zahl: int) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.grund = _kais_setzen_grund(besitzer, hafen, zahl)
	ergebnis.angenommen = ergebnis.grund == &""
	return ergebnis


## Wahr, sobald [SchiffeApi] verdrahtet ist.
func schiffe_verdrahtet() -> bool:
	return _schiffe != null


## Die API, die der Host unter `engpass` und der Rolle `EngpassApi` beim Kern anmeldet.
func api() -> EngpassApi:
	return _api


## Zustandsschlüssel `engpass`.
func schluessel() -> StringName:
	return SCHLUESSEL


## Version des Abschnitts.
func version() -> int:
	return VERSION


## Schreibt den Abschnitt in fester Feldreihenfolge (Story 006, GDD Regel 17). Nur Ganzzahlen und
## Namen als Text, nichts Abgeleitetes:
## 1. Zahl der Besitzer mit abweichenden Grundsätzen; je Besitzer aufsteigend: Besitzer,
##    `am_kai`, `beim_laden`, `bei_stau` (Namen als Text). Besitzer mit Standardwahl fehlen.
## 2. Zahl der Paare; je Paar aufsteigend nach (Besitzer, Hafen): Besitzer, Hafen, `kais`
##    (Abweichung von `start_kais` oder `KEINE`), `belegt`, `stau_seit` (oder `KEINE`),
##    Länge der Warteschlange; je Anfrage aufsteigend nach (`quelle`, Schiff): `quelle`,
##    Schiff, `anfrage_t`. Die Einreihfolge zählt nicht.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	var besitzer_liste: Array[int] = []
	for besitzer: int in _zustand.grundsatz_besitzer():
		if not _ist_standard(_zustand.grundsaetze(besitzer)):
			besitzer_liste.append(besitzer)
	schreiber.ganzzahl(besitzer_liste.size())
	for besitzer: int in besitzer_liste:
		var g: EngpassZustand.EngpassGrundsaetze = _zustand.grundsaetze(besitzer)
		schreiber.ganzzahl(besitzer)
		schreiber.text(String(g.am_kai))
		schreiber.text(String(g.beim_laden))
		schreiber.text(String(g.bei_stau))
	var schluessel_liste: Array[int] = _zustand.paar_schluessel()
	schreiber.ganzzahl(schluessel_liste.size())
	for schluessel_: int in schluessel_liste:
		var p: EngpassZustand.EngpassPaar = _zustand.paar_zu_schluessel(schluessel_)
		schreiber.ganzzahl(EngpassZustand.schluessel_besitzer(schluessel_))
		schreiber.ganzzahl(EngpassZustand.schluessel_hafen(schluessel_))
		schreiber.ganzzahl(p.kais)
		schreiber.ganzzahl(p.belegt)
		schreiber.ganzzahl(p.stau_seit)
		var wartende: Array[EngpassZustand.EngpassAnfrage] = p.warteschlange.duplicate()
		wartende.sort_custom(_anfrage_vor)
		schreiber.ganzzahl(wartende.size())
		for a: EngpassZustand.EngpassAnfrage in wartende:
			schreiber.ganzzahl(a.quelle)
			schreiber.ganzzahl(a.schiff)
			schreiber.ganzzahl(a.anfrage_t)


## Liest den Abschnitt auf einer Kopie; der Zustand ändert sich nur bei Erfolg. Nichts wird
## neu berechnet. Scheitert (false): Version unbekannt, Form falsch oder abgeschnitten, Rest
## übrig, Besitzer oder Paare nicht aufsteigend, Besitzer außerhalb 1 bis 255, unbekannter
## Grundsatzname, `kais` unter 1 (außer `KEINE`), negative `belegt`, `stau_seit` unter `KEINE`,
## Warteschlange nicht streng aufsteigend nach (`quelle`, Schiff), ein Schiff doppelt in einer Warteschlange
## (GDD Regel 17). Nicht-Kanonisches, das `abschnitt_schreiben` nie erzeugt, scheitert ebenfalls: ein Besitzer
## mit lauter Standardwahlen und `kais` gleich `start_kais` des Hafens (Regel 1; nur mit Weltdaten).
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var neu: EngpassZustand = EngpassZustand.new()
	var zahl_besitzer: int = leser.ganzzahl()
	if zahl_besitzer < 0:
		return false
	var vorige_besitzer: int = 0
	for i: int in zahl_besitzer:
		var besitzer: int = leser.ganzzahl()
		var g: EngpassZustand.EngpassGrundsaetze = EngpassZustand.EngpassGrundsaetze.new()
		g.am_kai = StringName(leser.text())
		g.beim_laden = StringName(leser.text())
		g.bei_stau = StringName(leser.text())
		if not leser.ok() or not EngpassZustand.besitzer_gueltig(besitzer) or besitzer <= vorige_besitzer:
			return false
		if not (EngpassZustand.AM_KAI_WAHLEN.has(g.am_kai) \
				and EngpassZustand.BEIM_LADEN_WAHLEN.has(g.beim_laden) \
				and EngpassZustand.BEI_STAU_WAHLEN.has(g.bei_stau)):
			return false
		if _ist_standard(g):
			return false
		vorige_besitzer = besitzer
		neu.grundsaetze_setzen(besitzer, g)
	var zahl_paare: int = leser.ganzzahl()
	if zahl_paare < 0:
		return false
	var vorige_schluessel: int = -1
	for i: int in zahl_paare:
		var besitzer: int = leser.ganzzahl()
		var hafen: int = leser.ganzzahl()
		var p: EngpassZustand.EngpassPaar = _paar_lesen(leser)
		if p == null or not EngpassZustand.besitzer_gueltig(besitzer):
			return false
		if hafen < 0 or hafen >= EngpassZustand.PAAR_FAKTOR:
			return false
		if _welt != null and p.kais != EngpassZustand.KEINE and _welt.hat_kennung(WeltLeser.ART_HAFEN, hafen) \
				and p.kais == _welt.feld(WeltLeser.ART_HAFEN, hafen, &"start_kais"):
			return false
		var schluessel_: int = besitzer * EngpassZustand.PAAR_FAKTOR + hafen
		if schluessel_ <= vorige_schluessel:
			return false
		vorige_schluessel = schluessel_
		neu.paar_setzen(besitzer, hafen, p)
	if not leser.ok() or not leser.am_ende():
		return false
	_zustand = neu
	return true


## Zahl der Kais von [param besitzer] an [param hafen] (Story 007; GDD Regel 1): die gespeicherte
## Abweichung des Paars, sonst `start_kais` des Hafens aus den Weltdaten. Die Kaikapazität hat keine
## eigene `quelle`. Besitzer 0 (Welt), ein Besitzer außerhalb 1 bis 255 und ein unbekannter Hafen
## haben 0 Kais. Liest nur: legt keinen Eintrag an und ändert weder Zustand noch Zähler.
func kais_von(besitzer: int, hafen: int) -> int:
	if not EngpassZustand.besitzer_gueltig(besitzer) or not _welt.hat_kennung(WeltLeser.ART_HAFEN, hafen):
		return 0
	var p: EngpassZustand.EngpassPaar = _zustand.paar(besitzer, hafen)
	if p != null and p.kais != EngpassZustand.KEINE:
		return p.kais
	return _welt.feld(WeltLeser.ART_HAFEN, hafen, &"start_kais")


## Wahr, wenn das Paar einen freien Kai hat: `belegt < kais` (GDD Regel 3). Bei `belegt` über der
## Kaizahl (nach neuen Regeldaten) bleibt `belegt` unverändert und neue Zuweisungen gibt es erst
## wieder bei `belegt < kais`. Ein Paar ohne Eintrag hat `belegt` 0. Liest nur.
func kai_frei(besitzer: int, hafen: int) -> bool:
	var p: EngpassZustand.EngpassPaar = _zustand.paar(besitzer, hafen)
	var belegt: int = 0 if p == null else p.belegt
	return belegt < kais_von(besitzer, hafen)


## Setzt die Quelle für wartende Ladung und Linien der Lesesicht je Paar (Story 019). Ohne gesetzte Quelle
## liest `wartend_b` aus der Lesesicht `fracht` des Registers (Story 036); fehlt sie, meldet Engpass
## [constant FEHLER_FRACHT_SICHT_FEHLT]. Die Linien am Hafen kommen aus den Lesesichten `liniennetz` und `schiffe`; ohne
## diese Sichten gibt es keine Linien (Story entscheidung/016, ADR-0005 §7).
func sicht_quelle_setzen(quelle: EngpassPaarSicht.Quelle) -> void:
	_sicht_quelle = quelle


## Die gesetzte Quelle, sonst die Register-Quelle, sonst die leere Standardquelle (Story 036).
func _quelle_waehlen() -> EngpassPaarSicht.Quelle:
	if _sicht_quelle != null:
		return _sicht_quelle
	if _lesesichten != null:
		return RegisterQuelle.new(self, _lesesichten)
	return EngpassPaarSicht.Quelle.new()


## Quelle aus dem [LesesichtRegister]: `wartend_b` aus der Lesesicht `fracht` (Story 036, ADR-0005 §3 und §7).
## Fehlt die Sicht, steigt E um 1 und der Wert ist 0. Die Quelle lebt nur für den Aufruf, der sie wählt; darin liest sie
## die Sicht einmal, denn ihr Bau durchläuft die ganze wartende Ladung und die Sicht je Besitzer fragt jeden Hafen ab.
## Die Linien am Hafen (GDD Formel `kai_last_pm`) nimmt sie aus der Lesesicht `liniennetz`, die geplante Liegezeit und
## die Linie eines Schiffs aus der Lesesicht `schiffe`; beide liest sie höchstens einmal und erst bei Bedarf. Fehlt eine
## davon, gibt es keine Linien: Das sind reine Anzeigewerte, die Ordnung am Kai meldet eine fehlende Sicht selbst.
class RegisterQuelle extends EngpassPaarSicht.Quelle:
	var _haus: Engpass
	var _register: LesesichtRegister
	var _fracht: FrachtLesesicht = null
	var _liniennetz: LiniennetzLesesicht = null
	var _schiffe: SchiffeLesesicht = null

	func _init(haus: Engpass, register: LesesichtRegister) -> void:
		_haus = haus
		_register = register

	func wartend_b(besitzer: int, hafen: int) -> int:
		if _fracht == null:
			_fracht = _register.sicht(FRACHT_SICHT) as FrachtLesesicht
		if _fracht == null:
			_haus.fehler_melden(FEHLER_FRACHT_SICHT_FEHLT, hafen)
			return 0
		return _fracht.wartend_besitzer(hafen, besitzer)

	func linien_am_hafen(besitzer: int, hafen: int) -> Array[EngpassPaarSicht.LinienAnlauf]:
		var anlaeufe: Array[EngpassPaarSicht.LinienAnlauf] = []
		if _liniennetz == null:
			_liniennetz = _register.sicht(LINIENNETZ_SICHT) as LiniennetzLesesicht
		if _liniennetz == null:
			return anlaeufe
		for quelle: int in _liniennetz.linien_je_hafen(hafen):
			var linie: LiniennetzLesesicht.LinienSicht = _liniennetz.linie(quelle)
			if linie.besitzer != besitzer or not _schiffe_lesen():
				continue
			var wendehafen: bool = linie.haefen[0] == hafen or linie.haefen[-1] == hafen
			anlaeufe.append(EngpassPaarSicht.LinienAnlauf.neu(
					EngpassPaarSicht.BESUCHE_WENDEHAFEN if wendehafen else EngpassPaarSicht.BESUCHE_ZWISCHENHAFEN,
					linie.takt_s, _schiffe.halt_plan_s(quelle)))
		return anlaeufe

	func linie_von(schiff: int) -> int:
		var s: SchiffeLesesicht.SchiffSicht = _schiffe.schiff(schiff) if _schiffe_lesen() else null
		return s.linie if s != null else 0

	# Wahr, wenn die Sicht von Schiffe da ist.
	func _schiffe_lesen() -> bool:
		if _schiffe == null:
			_schiffe = _register.sicht(SCHIFFE_SICHT) as SchiffeLesesicht
		return _schiffe != null


## Die gesetzte Quelle eines Tests, sonst eine neue Quelle aus dem Register des Verlaufs; null ohne Register (Story 038).
func _ordnung_waehlen() -> EngpassOrdnung.Quelle:
	if _ordnung_quelle != null or _lesesichten == null:
		return _ordnung_quelle
	return RegisterOrdnung.new(self, _lesesichten)


## Quelle der Ordnungen Am Kai aus dem [LesesichtRegister] (Story 038, ADR-0005 §3 und §8): `takt_h` der Linie aus der
## Lesesicht `liniennetz`, Linie und Lösch-Menge des Schiffs aus der Lesesicht `schiffe`. Jeder Verlauf hat sein eigenes
## Register, eine Fork-Kopie liest also ihre eigenen Systeme. Die Quelle lebt nur für eine Wahl; darin liest sie jede Sicht
## höchstens einmal und erst bei Bedarf, `zuerst_da` liest keine. Fehlt eine Sicht, steigt E je Quelle um 1.
class RegisterOrdnung extends EngpassOrdnung.Quelle:
	var _haus: Engpass
	var _register: LesesichtRegister
	var _schiffe: SchiffeLesesicht = null
	var _liniennetz: LiniennetzLesesicht = null
	var _gemeldet: bool = false

	func _init(haus: Engpass, register: LesesichtRegister) -> void:
		_haus = haus
		_register = register

	func takt_h_von(schiff: int) -> int:
		if not _schiffe_lesen(schiff):
			return LiniennetzLesesicht.KEINE
		if _liniennetz == null:
			_liniennetz = _register.sicht(LINIENNETZ_SICHT) as LiniennetzLesesicht
		if _liniennetz == null:
			_fehlt(schiff)
			return LiniennetzLesesicht.KEINE
		var s: SchiffeLesesicht.SchiffSicht = _schiffe.schiff(schiff)
		var linie: LiniennetzLesesicht.LinienSicht = _liniennetz.linie(s.linie) if s != null else null
		return linie.takt_h if linie != null else LiniennetzLesesicht.KEINE

	func loesch_menge_von(schiff: int, hafen: int) -> int:
		return _schiffe.loesch_menge(schiff, hafen) if _schiffe_lesen(schiff) else 0

	# Wahr, wenn die Sicht von Schiffe da ist.
	func _schiffe_lesen(schiff: int) -> bool:
		if _schiffe == null:
			_schiffe = _register.sicht(SCHIFFE_SICHT) as SchiffeLesesicht
		if _schiffe == null:
			_fehlt(schiff)
		return _schiffe != null

	func _fehlt(schiff: int) -> void:
		if not _gemeldet:
			_gemeldet = true
			_haus.fehler_melden(FEHLER_ORDNUNG_SICHT_FEHLT, schiff)


## Lesesicht je (Besitzer, Hafen) zur Laufzeit (Story 019; GDD Regel 15): eine neue [EngpassPaarSicht]
## aus Werten. Liest nur: legt keinen Eintrag an und ändert weder Zustand noch Zähler. Jeder Aufruf
## baut neu; die Sicht gilt nur für diesen Zeitpunkt.
func paar_sicht(besitzer: int, hafen: int) -> EngpassPaarSicht:
	var jetzt: int = _lesesichten.laufzeit_s() if _lesesichten != null else 0
	var paar: EngpassZustand.EngpassPaar = _zustand.paar(besitzer, hafen)
	var sicht: EngpassPaarSicht = EngpassPaarSicht.bauen(paar, kais_von(besitzer, hafen),
			besitzer, hafen, jetzt, _regeldaten, _quelle_waehlen())
	if paar != null and not paar.warteschlange.is_empty():
		sicht.warteschlange = _folge(besitzer, hafen, paar, jetzt)
		sicht.vorgehend = ueber_alter(paar, jetzt)
	return sicht


## Lesesicht je Besitzer (Story 021; GDD Regeln 13 und 14): die drei Grundsätze, die Engpassliste
## mit Gründen und Schwere und die Gesamtzahl. Die Häfen kommen aus den Weltdaten, denn ein
## Umstieg-Grund braucht keinen Eintrag im Zustand. Fremde Warteschlangen zählen nicht. Liest nur:
## legt keinen Eintrag an und ändert weder Zustand noch Zähler.
func besitzer_sicht(besitzer: int) -> EngpassBesitzerSicht:
	var jetzt: int = _lesesichten.laufzeit_s() if _lesesichten != null else 0
	var s: EngpassBesitzerSicht = EngpassBesitzerSicht.new()
	s.snapshot_id = -1
	s.gueltig_ab_s = jetzt
	s.am_kai = _geltende_wahl(besitzer, &"am_kai")
	s.beim_laden = _geltende_wahl(besitzer, &"beim_laden")
	s.bei_stau = _geltende_wahl(besitzer, &"bei_stau")
	if _regeldaten == null:
		return s
	var q: EngpassPaarSicht.Quelle = _quelle_waehlen()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var alle: Array[EngpassBesitzerSicht.Eintrag] = []
	for hafen: int in _welt.haefen():
		var paar: EngpassZustand.EngpassPaar = _zustand.paar(besitzer, hafen)
		var nicht_leer: bool = paar != null and not paar.warteschlange.is_empty()
		var alter: int = jetzt - paar.stau_seit if nicht_leer else 0
		var e: EngpassBesitzerSicht.Eintrag = EngpassBesitzerSicht.eintrag_bauen(hafen, nicht_leer,
				alter, q.wartend_b(besitzer, hafen), _regeldaten, fehler)
		if e != null:
			alle.append(e)
	s.liste_setzen(alle)
	return s


## Hook [method Fachsystem.lesesicht] (Story 036 und Brennpunkte Story 020; ADR-0005 §3): eine
## [EngpassRegisterLesesicht], die dieses Modul hält. Die Sichten je Besitzer und je Paar brauchen Parameter;
## die Fassade baut sie bei jedem Aufruf neu, ohne Zwischenspeicher. [param register] bleibt ungenutzt:
## Laufzeit und Fracht-Sicht liest das Modul aus den Lesesichten, die es vom Kern erhielt.
func lesesicht(_register: LesesichtRegister) -> Lesesicht:
	return EngpassRegisterLesesicht.new(self)


## Wartende Schiffe je Linie (Story 020; GDD Regel 15): wie viele Schiffe von [param besitzer] in
## Warteschlangen stehen, über alle seine Häfen, je Linie nach der Quelle. Schiffe ohne Linie
## (Linie 0) zählen nicht; eine Linie ohne Wartende fehlt im Ergebnis ([method wartende_auf_linie]
## liefert dafür 0). Liest nur.
func wartende_je_linie(besitzer: int) -> Dictionary[int, int]:
	var je_linie: Dictionary[int, int] = {}
	var q: EngpassPaarSicht.Quelle = _quelle_waehlen()
	for key: int in _zustand.paar_schluessel():
		if EngpassZustand.schluessel_besitzer(key) != besitzer:
			continue
		for a: EngpassZustand.EngpassAnfrage in _zustand.paar_zu_schluessel(key).warteschlange:
			var linie: int = q.linie_von(a.schiff)
			if linie != 0:
				je_linie[linie] = je_linie.get(linie, 0) + 1
	return je_linie


## Zahl der Schiffe von [param besitzer] auf [param linie] in Warteschlangen; 0 ohne Wartende.
## Damit unterscheidet ein Leser `unterbesetzt` ohne Wartende (Schiffsmangel) von `unterbesetzt`
## mit Wartenden (Stau).
func wartende_auf_linie(besitzer: int, linie: int) -> int:
	return wartende_je_linie(besitzer).get(linie, 0)


# Die Folge der nächsten Zuweisungen: `naechstes_schiff` wiederholt auf einer Kopie des Paars, ohne
# zweiten Ordnungscode. Der Zustand bleibt unberührt.
func _folge(besitzer: int, hafen: int, paar: EngpassZustand.EngpassPaar, jetzt: int) -> Array[int]:
	var kopie: EngpassZustand.EngpassPaar = paar.kopieren()
	var folge: Array[int] = []
	# Der Stand ändert sich hier nicht: eine Quelle für die ganze Folge.
	var ordnung: EngpassOrdnung.Quelle = _ordnung_waehlen()
	while not kopie.warteschlange.is_empty():
		var naechste: EngpassZustand.EngpassAnfrage = naechstes_schiff(besitzer, hafen, kopie, jetzt, ordnung)
		kopie.warteschlange.erase(naechste)
		folge.append(naechste.schiff)
	return folge


## Entfernt den Eintrag des Paars, wenn er nichts hält: `belegt` 0, leere Warteschlange, keine
## Abweichung von `start_kais`, kein Stau (GDD Regel 2). So bleibt der Zustand bitgleich zum neuen
## Zustand. Ohne Eintrag oder mit Inhalt geschieht nichts. Die Stories 008 bis 012 rufen es nach
## jeder Änderung des Paars.
func eintrag_bereinigen(besitzer: int, hafen: int) -> void:
	var p: EngpassZustand.EngpassPaar = _zustand.paar(besitzer, hafen)
	if p == null:
		return
	if p.belegt == 0 and p.warteschlange.is_empty() and p.kais == EngpassZustand.KEINE \
			and p.stau_seit == EngpassZustand.KEINE:
		_zustand.paar_entfernen(besitzer, hafen)


## `kai_anfragen` (Story 008; GDD Regel 3). Der Besitzer des Schiffs folgt aus seiner `quelle`; ein
## Schiff belegt nur Kais seines Besitzers. Ist `belegt < kais`, steigt `belegt` um 1 und die Antwort
## ist `AM_KAI`. Steht das Schiff schon in der Warteschlange, ist das ein Fehlaufruf (Story 010):
## nichts ändert sich, E steigt. Ein Schiff, das schon am Kai liegt, erkennt Engpass nicht: der Zustand
## führt dafür keine Liste (offener Punkt von Story 010). Sonst kommt das Schiff mit `anfrage_t` gleich der Laufzeit in die Warteschlange
## seines Besitzers; war sie leer, gilt `stau_seit` gleich der Laufzeit. Ohne Besitzer (ungültige
## `quelle`) oder ohne Kais am Hafen ändert sich nichts, die Antwort ist `WARTEN`.
func kai_anfragen(schiff: int, hafen: int) -> EngpassApi.Antwort:
	var besitzer: int = Kennungen.besitzer_von(schiff)
	if kais_von(besitzer, hafen) == 0:
		return EngpassApi.Antwort.WARTEN
	if _im_rueckruf.has(besitzer * EngpassZustand.PAAR_FAKTOR + hafen):
		fehler_melden(FEHLER_ANFRAGE_IM_RUECKRUF, schiff)
		return EngpassApi.Antwort.WARTEN
	if _liegt_am_kai(schiff, hafen) == 1:
		fehler_melden(FEHLER_ANFRAGE_AM_KAI, schiff)
		return EngpassApi.Antwort.WARTEN
	var jetzt: int = _lesesichten.laufzeit_s() if _lesesichten != null else 0
	var p: EngpassZustand.EngpassPaar = _zustand.paar(besitzer, hafen)
	if p == null:
		p = EngpassZustand.EngpassPaar.new()
		_zustand.paar_setzen(besitzer, hafen, p)
	if _wartet(p, schiff):
		fehler_melden(FEHLER_ANFRAGE_DOPPELT, schiff)
		return EngpassApi.Antwort.WARTEN
	if p.belegt < kais_von(besitzer, hafen):
		p.belegt += 1
		return EngpassApi.Antwort.AM_KAI
	if p.warteschlange.is_empty():
		p.stau_seit = jetzt
	p.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(schiff, schiff, jetzt))
	return EngpassApi.Antwort.WARTEN


## Die Schiffe-Sicht des Registers; `null`, wenn kein Register oder keine Sicht da ist (Unit-Tests).
func _schiffe_sicht(lesesichten: LesesichtRegister) -> SchiffeLesesicht:
	return lesesichten.sicht(SCHIFFE_SICHT) as SchiffeLesesicht if lesesichten != null else null


## Liegt [param schiff] laut Sicht von Schiffe am Kai von [param hafen]? 1 ja, 0 nein, -1 unbekannt (keine
## Sicht: das alte Verhalten gilt). Story 022, AC-B1: Schiffe ruft vor dem Zustandswechsel (TD 2026-12-14).
func _liegt_am_kai(schiff: int, hafen: int) -> int:
	var sicht: SchiffeLesesicht = _schiffe_sicht(_lesesichten)
	if sicht == null:
		return -1
	var s: SchiffeLesesicht.SchiffSicht = sicht.schiff(schiff)
	return 1 if s != null and sicht.am_kai(schiff) and s.hafen == hafen else 0


## Invariante `belegt` gleich der Zahl der Schiffe Am Kai je (Besitzer, Hafen) (Story 022; GDD Edge Case
## "Spielstand geladen", ADR-0005 §9). Eine Invariante für alle Paare: ein Verstoß ist eine Meldung.
## Die Prüfung liest nur die Lesesicht von Schiffe und den eigenen Zustand, sie ändert nichts.
func invarianten() -> Array[Invariante]:
	var inv: Invariante = Invariante.new()
	inv.name = INVARIANTE_BELEGT
	inv.pruefung = func(lesesichten: LesesichtRegister) -> bool:
		return belegt_verstoesse(lesesichten).is_empty()
	return [inv]


## Paare (x = Besitzer, y = Hafen), deren `belegt` von der Zahl der Schiffe Am Kai abweicht, aufsteigend
## nach Besitzer und Hafen. Ohne Sicht von Schiffe: leer (nichts zu prüfen). Ein Schiff Am Kai ohne
## Eintrag zählt gegen `belegt` 0. Ändert weder Zustand noch Zähler.
func belegt_verstoesse(lesesichten: LesesichtRegister) -> Array[Vector2i]:
	var verstoesse: Array[Vector2i] = []
	var sicht: SchiffeLesesicht = _schiffe_sicht(lesesichten)
	if sicht == null:
		return verstoesse
	var am_kai: Dictionary[int, int] = {}
	for s: SchiffeLesesicht.SchiffSicht in sicht.schiffe():
		if sicht.am_kai(s.quelle):
			var k: int = s.besitzer * EngpassZustand.PAAR_FAKTOR + s.hafen
			am_kai[k] = am_kai.get(k, 0) + 1
	var schluessel: Dictionary[int, bool] = {}
	for k: int in am_kai.keys():
		schluessel[k] = true
	for k: int in _zustand.paar_schluessel():
		schluessel[k] = true
	var geordnet: Array[int] = []
	geordnet.assign(schluessel.keys())
	geordnet.sort()
	for k: int in geordnet:
		var p: EngpassZustand.EngpassPaar = _zustand.paar_zu_schluessel(k)
		var belegt: int = p.belegt if p != null else 0
		if belegt != am_kai.get(k, 0):
			verstoesse.append(Vector2i(EngpassZustand.schluessel_besitzer(k), EngpassZustand.schluessel_hafen(k)))
	return verstoesse


## Teilwirkung von `kais_setzen` (Story 012; GDD Regel 6, ADR-0005 §4, §8): wiederholt die volle
## Prüfung [method kais_setzen_pruefen]. Fällt sie durch (auch `kais_unveraendert`), ändert sich nichts,
## E steigt. Sonst gilt die Zahl für [param besitzer]; gleich `start_kais` löscht die Abweichung (nie
## gespeichert, ein leerer Eintrag fällt weg). Danach weist dieselbe Schleife wie bei `kai_freigeben` zu
## ([method zuweisen]). Eine Senkung unter `belegt` lässt Schiffe und `stau_seit` unberührt; neue
## Zuweisungen gibt es erst bei `belegt < kais` (nur im Test, im Spiel steigt die Zahl nur).
func kais_setzen(besitzer: int, hafen: int, zahl: int) -> void:
	if not kais_setzen_pruefen(besitzer, hafen, zahl).angenommen:
		fehler_melden(FEHLER_KAIS_SETZEN_ABGELEHNT, besitzer)
		return
	var p: EngpassZustand.EngpassPaar = _zustand.paar(besitzer, hafen)
	if p == null:
		p = EngpassZustand.EngpassPaar.new()
		_zustand.paar_setzen(besitzer, hafen, p)
	var start: int = _welt.feld(WeltLeser.ART_HAFEN, hafen, &"start_kais")
	p.kais = EngpassZustand.KEINE if zahl == start else zahl
	zuweisen(besitzer, hafen)
	eintrag_bereinigen(besitzer, hafen)


## `kai_freigeben` (Story 009; GDD Regel 4): `belegt` sinkt um 1, danach weist [method zuweisen] zu.
## Ohne Eintrag, bei `belegt` 0 oder für ein wartendes Schiff ändert sich nichts und E steigt
## (Story 010; so auch die zweite von zwei Freigaben desselben Schiffs, wenn sonst niemand am Kai
## liegt). Eine fünfte Ebene im Aufrufbaum bricht ab: E steigt, der Zustand bleibt (ADR-0005 §8).
func kai_freigeben(schiff: int, hafen: int) -> void:
	if _freigabe_tiefe >= FREIGABE_TIEFE_MAX:
		fehler_melden(FEHLER_TIEFE, schiff)
		return
	var besitzer: int = Kennungen.besitzer_von(schiff)
	var p: EngpassZustand.EngpassPaar = _zustand.paar(besitzer, hafen)
	if p == null or p.belegt <= 0 or _wartet(p, schiff) or _liegt_am_kai(schiff, hafen) == 0:
		fehler_melden(FEHLER_FREIGABE_OHNE_KAI, schiff)
		return
	_freigabe_tiefe += 1
	p.belegt -= 1
	zuweisen(besitzer, hafen)
	eintrag_bereinigen(besitzer, hafen)
	_freigabe_tiefe -= 1


## `kai_verlassen` (Story 010; GDD Regel 5): das wartende Schiff verlässt die Warteschlange seines
## Besitzers, `belegt` bleibt. Ist sie danach leer, gilt `stau_seit` gleich `KEINE`. Wartet das Schiff
## nicht (auch ohne Eintrag), ändert sich nichts und E steigt. Kein `kai_zugewiesen`.
func kai_verlassen(schiff: int, hafen: int) -> void:
	var besitzer: int = Kennungen.besitzer_von(schiff)
	var p: EngpassZustand.EngpassPaar = _zustand.paar(besitzer, hafen)
	var anfrage: EngpassZustand.EngpassAnfrage = null if p == null else _anfrage_von(p, schiff)
	if anfrage == null:
		fehler_melden(FEHLER_VERLASSEN_OHNE_WARTEN, schiff)
		return
	p.warteschlange.erase(anfrage)
	if p.warteschlange.is_empty():
		p.stau_seit = EngpassZustand.KEINE
	eintrag_bereinigen(besitzer, hafen)


## Weist Wartende Schiff für Schiff zu, solange `belegt < kais` und die Warteschlange nicht leer ist
## (GDD Regel 4). Je Schiff: [method naechstes_schiff] wählen, aus der Warteschlange nehmen, `belegt`
## um 1 erhöhen, erst dann `kai_zugewiesen` rufen; das Schiff sieht also die noch Wartenden und
## einen konsistenten Zustand. Danach die nächste Wahl. Ist die Warteschlange leer, gilt `stau_seit`
## gleich `KEINE`. Auch Story 012 (`kais_setzen`) ruft es.
func zuweisen(besitzer: int, hafen: int) -> void:
	var p: EngpassZustand.EngpassPaar = _zustand.paar(besitzer, hafen)
	if p == null:
		return
	var jetzt: int = _lesesichten.laufzeit_s() if _lesesichten != null else 0
	var schluessel_: int = besitzer * EngpassZustand.PAAR_FAKTOR + hafen
	while not p.warteschlange.is_empty() and p.belegt < kais_von(besitzer, hafen):
		var naechste: EngpassZustand.EngpassAnfrage = naechstes_schiff(besitzer, hafen, p, jetzt)
		p.warteschlange.erase(naechste)
		p.belegt += 1
		if p.warteschlange.is_empty():
			p.stau_seit = EngpassZustand.KEINE
		if _schiffe != null:
			# Ein verschachteltes `zuweisen` desselben Paars darf die Marke des äußeren Rückrufs nicht löschen.
			var war_im_rueckruf: bool = _im_rueckruf.has(schluessel_)
			_im_rueckruf[schluessel_] = true
			_schiffe.kai_zugewiesen(naechste.schiff)
			if not war_im_rueckruf:
				_im_rueckruf.erase(schluessel_)


## Wahl des nächsten Schiffs aus der nicht leeren Warteschlange von [param paar] (Stories 009, 013,
## 014): zuerst die Alterssicherung ([method ueber_alter], früheste `anfrage_t`, dann `quelle`), sonst
## die Ordnung des Grundsatzes Am Kai von [param besitzer] ([EngpassOrdnung]); beides gerechnet mit
## den Werten im Moment der Zuweisung. Ohne Regeldaten (nur in Tests) gibt es keine Alterssicherung.
## [param ordnung] ist die Quelle für `takt_h` und Lösch-Menge; ohne sie entsteht je Wahl eine neue (Story 038). Wartet nur
## ein Schiff, gibt es nichts zu ordnen und nichts zu lesen.
func naechstes_schiff(besitzer: int, hafen: int, paar: EngpassZustand.EngpassPaar,
		jetzt: int, ordnung: EngpassOrdnung.Quelle = null) -> EngpassZustand.EngpassAnfrage:
	if paar.warteschlange.size() == 1:
		return paar.warteschlange[0]
	if _regeldaten != null:
		var alte: Array[EngpassZustand.EngpassAnfrage] = EngpassOrdnung.ueber_alter(
				paar.warteschlange, jetzt, _regeldaten.stau_dauer_s)
		if not alte.is_empty():
			return alte[0]
	var wahl: StringName = _geltende_wahl(besitzer, &"am_kai")
	return EngpassOrdnung.waehlen(wahl, paar.warteschlange, hafen, ordnung if ordnung != null else _ordnung_waehlen())


## Die Schiffe der Warteschlange von [param paar], die zur Zeit [param jetzt] über die Alterssicherung
## vorgehen (Wartezeit ab `stau_dauer_s`), als `quelle`-Werte in der Reihenfolge `anfrage_t`, `quelle`.
## Liest nur; leer ohne Regeldaten.
func ueber_alter(paar: EngpassZustand.EngpassPaar, jetzt: int) -> Array[int]:
	var liste: Array[int] = []
	if _regeldaten == null:
		return liste
	for a: EngpassZustand.EngpassAnfrage in EngpassOrdnung.ueber_alter(
			paar.warteschlange, jetzt, _regeldaten.stau_dauer_s):
		liste.append(a.schiff)
	return liste


## Der Zustand, den dieser Abschnitt schreibt und liest.
func zustand() -> EngpassZustand:
	return _zustand


## Unverdrahtete Kopie mit tiefer Kopie des Zustands. Die Lesesichten übernimmt sie nicht; die Kopie erhält die ihres
## eigenen Verlaufs. Nur die Quelle eines Tests für die Ordnung geht mit.
func kopieren() -> Fachsystem:
	var kopie: Engpass = Engpass.new(_einstellungen, _regeldaten, _welt)
	kopie._zustand = _zustand.kopieren()
	kopie._kais_max = _kais_max
	kopie._ordnung_quelle = _ordnung_quelle
	return kopie


# Erster Ablehnungsgrund von `grundsatz_setzen`; `&""` heißt angenommen. Liest nur, legt keinen
# Eintrag an.
func _grundsatz_grund(kommando: Kommando) -> StringName:
	var fach: StringName = _nutz_name(kommando, NUTZ_FACH)
	var wahlen: Array[StringName] = EngpassZustand.wahlen_des_fachs(fach)
	if wahlen.is_empty():
		return GRUND_FACH_UNBEKANNT
	var wahl: StringName = _nutz_name(kommando, NUTZ_WAHL)
	if not wahlen.has(wahl):
		return GRUND_WAHL_UNBEKANNT
	if not EngpassZustand.besitzer_gueltig(kommando.besitzer):
		return GRUND_BESITZER_UNGUELTIG
	if _geltende_wahl(kommando.besitzer, fach) == wahl:
		return GRUND_WAHL_UNVERAENDERT
	return &""


# Erster Ablehnungsgrund von `kais_setzen`; `&""` heißt angenommen. Liest nur.
func _kais_setzen_grund(besitzer: int, hafen: int, zahl: int) -> StringName:
	if not _welt.hat_kennung(WeltLeser.ART_HAFEN, hafen):
		return GRUND_HAFEN_UNBEKANNT
	if zahl < 1 or zahl > _kais_max or not EngpassZustand.besitzer_gueltig(besitzer):
		return GRUND_KAIS_UNGUELTIG
	if zahl == kais_von(besitzer, hafen):
		return GRUND_KAIS_UNVERAENDERT
	return &""


# Die geltende Wahl des Besitzers im Fach; ohne Eintrag gilt der Standard (erste Wahl).
func _geltende_wahl(besitzer: int, fach: StringName) -> StringName:
	var wahlen: Array[StringName] = EngpassZustand.wahlen_des_fachs(fach)
	if not _zustand.grundsatz_besitzer().has(besitzer):
		return wahlen[0]
	var g: EngpassZustand.EngpassGrundsaetze = _zustand.grundsaetze(besitzer)
	match fach:
		&"am_kai":
			return g.am_kai
		&"beim_laden":
			return g.beim_laden
		_:
			return g.bei_stau


# Liest einen Namen aus den Nutzdaten (Text oder Name); fehlt er oder hat er eine andere Art, `&""`.
func _nutz_name(kommando: Kommando, schluessel: String) -> StringName:
	var wert: Variant = kommando.nutzdaten.get(schluessel, &"")
	if wert is String or wert is StringName:
		return StringName(wert as String)
	return &""


# Wahr, wenn alle drei Wahlen der Standard sind (dann wird der Besitzer nicht geschrieben).
func _ist_standard(g: EngpassZustand.EngpassGrundsaetze) -> bool:
	return g.am_kai == EngpassZustand.AM_KAI_WAHLEN[0] \
			and g.beim_laden == EngpassZustand.BEIM_LADEN_WAHLEN[0] \
			and g.bei_stau == EngpassZustand.BEI_STAU_WAHLEN[0]


# Wahr, wenn [param schiff] in der Warteschlange von [param paar] steht.
func _wartet(paar: EngpassZustand.EngpassPaar, schiff: int) -> bool:
	return _anfrage_von(paar, schiff) != null


# Die Anfrage des Schiffs in der Warteschlange; null, wenn es nicht wartet.
func _anfrage_von(paar: EngpassZustand.EngpassPaar, schiff: int) -> EngpassZustand.EngpassAnfrage:
	for a: EngpassZustand.EngpassAnfrage in paar.warteschlange:
		if a.schiff == schiff:
			return a
	return null


# Ordnung der Warteschlange: nach `quelle`, bei Gleichstand nach Schiff.
func _anfrage_vor(a: EngpassZustand.EngpassAnfrage, b: EngpassZustand.EngpassAnfrage) -> bool:
	if a.quelle != b.quelle:
		return a.quelle < b.quelle
	return a.schiff < b.schiff


# Liest `kais`, `belegt`, `stau_seit` und die Warteschlange; null bei Scheitern, auch bei einer Warteschlange
# nicht streng aufsteigend nach (`quelle`, Schiff) oder mit doppeltem Schiff.
func _paar_lesen(leser: AbschnittLeser) -> EngpassZustand.EngpassPaar:
	var p: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p.kais = leser.ganzzahl()
	p.belegt = leser.ganzzahl()
	p.stau_seit = leser.ganzzahl()
	var laenge: int = leser.ganzzahl()
	if not leser.ok() or laenge < 0:
		return null
	if (p.kais != EngpassZustand.KEINE and p.kais < 1) or p.belegt < 0 or p.stau_seit < EngpassZustand.KEINE:
		return null
	for i: int in laenge:
		var quelle: int = leser.ganzzahl()
		var schiff: int = leser.ganzzahl()
		var anfrage_t: int = leser.ganzzahl()
		if not leser.ok():
			return null
		var anfrage: EngpassZustand.EngpassAnfrage = EngpassZustand.EngpassAnfrage.neu(schiff, quelle, anfrage_t)
		if i > 0 and not _anfrage_vor(p.warteschlange[i - 1], anfrage):
			return null
		if _wartet(p, schiff):
			return null
		p.warteschlange.append(anfrage)
	return p


## Keine eigenen Ereignisse.
func ereignisarten() -> Array[StringName]:
	return []


## Genau `grundsatz_setzen`; `kais_setzen` ist Teil von `kai_kaufen`.
func kommandoarten() -> Array[StringName]:
	return [ART_GRUNDSATZ_SETZEN]


## Prüft ein Kommando; wirkungsfrei (ADR-0005 §4, §8): ändert weder Zustand noch Fehlerzähler, eine
## Ablehnung zählt in E nur über den Kern und nur für den Spieler (ADR-0005 §13). `grundsatz_setzen`
## liest `fach` und `wahl` aus den Nutzdaten (Text oder Name) und lehnt in dieser Reihenfolge ab:
## `fach_unbekannt`, `wahl_unbekannt` (auch eine Wahl aus einem anderen Fach), `besitzer_ungueltig`
## (Schutzprüfung, der Kern lässt keinen solchen Besitzer ein), `wahl_unveraendert`.
## Eine fremde Art lehnt es mit `unbekannte_art` ab.
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	if kommando.art == ART_GRUNDSATZ_SETZEN:
		ergebnis.grund = _grundsatz_grund(kommando)
		ergebnis.angenommen = ergebnis.grund == &""
	else:
		ergebnis.angenommen = false
		ergebnis.grund = GRUND_UNBEKANNTE_ART
	return ergebnis


## Wiederholt die volle Prüfung (ADR-0005 §4, §8). Fällt sie durch, ändert sich nichts und E steigt.
## Sonst gilt die Wahl für den Besitzer des Kommandos ab der nächsten Entscheidung (GDD Regel 9): nur der
## Name im Fach ändert sich, Schiffe am Kai, ihre Liegezeit und geladene Posten bleiben unberührt. Die
## Wirkung schreibt über [method EngpassZustand.grundsaetze_setzen] eine Kopie; sind danach alle drei Wahlen
## der Standard, fällt der Eintrag weg (der Zustand ist dann bitgleich dem neuen).
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	if not kommando_pruefen(kommando).angenommen:
		fehler_melden(FEHLER_ANWENDEN, kommando.besitzer)
		return Wirkung.new()
	var fach: StringName = _nutz_name(kommando, NUTZ_FACH)
	var wahl: StringName = _nutz_name(kommando, NUTZ_WAHL)
	var g: EngpassZustand.EngpassGrundsaetze = EngpassZustand.EngpassGrundsaetze.new()
	if _zustand.grundsatz_besitzer().has(kommando.besitzer):
		g = _zustand.grundsaetze(kommando.besitzer).kopieren()
	# Alter Wert vor der Änderung, nur aus dem eigenen Zustand (ADR-0015 Lücke 1, Option 1a): `g` ist hier noch die
	# Kopie der alten Wahlen. Der Code ist der Index der Wahl in der Wahlliste ihres Fachs (Standard = 0).
	var wirkung: Wirkung = Wirkung.new()
	wirkung.alter_wert = _wahl_code(fach, g)
	match fach:
		&"am_kai":
			g.am_kai = wahl
		&"beim_laden":
			g.beim_laden = wahl
		_:
			g.bei_stau = wahl
	_zustand.grundsaetze_setzen(kommando.besitzer, g)
	if _ist_standard(g):
		_zustand.grundsaetze_entfernen(kommando.besitzer)
	return wirkung


## Code der Wahl von [param fach] in [param g]: ihr Index in der Wahlliste des Fachs, der Standard ist 0.
## Eine unbekannte Wahl liefert 0.
func _wahl_code(fach: StringName, g: EngpassZustand.EngpassGrundsaetze) -> int:
	var wahl: StringName = g.bei_stau
	match fach:
		&"am_kai":
			wahl = g.am_kai
		&"beim_laden":
			wahl = g.beim_laden
	return maxi(EngpassZustand.wahlen_des_fachs(fach).find(wahl), 0)


## Lade-Regeln für Fracht (Story 017; GDD Regel 10 bis 12). Lesend und wirkungsfrei: legt keinen Eintrag an,
## hält keinen Bremszustand. Wahl Beim Laden und Wahl Bei Stau stammen aus den Grundsätzen von
## [param besitzer] (Standard ohne Eintrag). Die Höchstmenge ist `kurz_teu` bei `kurz_laden`, wenn im Paar
## (`besitzer`, `hafen`) mindestens ein Schiff wartet; die Warteschlange gehört dem Besitzer, fremde Wartende
## zählen nicht. Sonst [constant LadeRegeln.KEINE]. Die Grenze ist `umstieg_grenze_teu` der Regeldaten.
func lade_regeln(besitzer: int, hafen: int) -> LadeRegeln:
	var regeln: LadeRegeln = LadeRegeln.new()
	var g: EngpassZustand.EngpassGrundsaetze = _zustand.grundsaetze_lesen(besitzer)
	if g != null:
		match g.beim_laden:
			&"direkt":
				regeln.wahl = LadeRegeln.Wahl.DIREKT
			&"wertvoll":
				regeln.wahl = LadeRegeln.Wahl.WERTVOLL
			_:
				regeln.wahl = LadeRegeln.Wahl.AELTESTE
	if _regeldaten == null:
		return regeln
	regeln.umstieg_grenze_teu = _regeldaten.umstieg_grenze_teu
	var p: EngpassZustand.EngpassPaar = _zustand.paar(besitzer, hafen)
	if g != null and g.bei_stau == &"kurz_laden" and p != null and not p.warteschlange.is_empty():
		regeln.hoechstmenge_teu = _regeldaten.kurz_teu
	return regeln


## Ordnungswert bei `wertvoll` (Story 018; GDD Formel `wert_ersatz`): `erloes_je_teu(herkunft, ziel)`
## der Wirtschaft. Es zählt die Herkunft der Ladung, nicht der aktuelle Hafen. Lesend und
## wirkungsfrei; ohne angeschlossene Wirtschaft 0.
func wert_ersatz(herkunft: int, ziel: int) -> int:
	if _wirtschaft == null:
		return 0
	return _wirtschaft.erloes_je_teu(herkunft, ziel)


## Engpass hat keine Ereignisarten; jedes Ereignis ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	fehler_melden(FEHLER_EREIGNIS, ereignis.quelle)


## Rümpfe der [EngpassApi]; die Fachlogik folgt in den Stories 008 bis 023.
class Aufrufe:
	extends EngpassApi

	var _haus: Engpass


	func _init(haus: Engpass) -> void:
		_haus = haus


	func kai_anfragen(schiff: int, hafen: int) -> Antwort:
		return _haus.kai_anfragen(schiff, hafen)


	func kai_freigeben(schiff: int, hafen: int) -> void:
		_haus.kai_freigeben(schiff, hafen)


	func kai_verlassen(schiff: int, hafen: int) -> void:
		_haus.kai_verlassen(schiff, hafen)


	func kais_setzen_pruefen(besitzer: int, hafen: int, zahl: int) -> PruefErgebnis:
		return _haus.kais_setzen_pruefen(besitzer, hafen, zahl)


	func kais_setzen(besitzer: int, hafen: int, zahl: int) -> void:
		_haus.kais_setzen(besitzer, hafen, zahl)


	func kais_setzen_zuwachs(besitzer: int, hafen: int, zahl: int) -> int:
		return zahl - _haus.kais_von(besitzer, hafen)


	func lade_regeln(besitzer: int, hafen: int) -> LadeRegeln:
		return _haus.lade_regeln(besitzer, hafen)


	func wert_ersatz(herkunft: int, ziel: int) -> int:
		return _haus.wert_ersatz(herkunft, ziel)
