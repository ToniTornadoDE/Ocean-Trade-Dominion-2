## Modulhülle von Fracht und Nachfrage (Fracht Story 002, ADR-0005 §1, §5, §8 und §13,
## TR-fracht-001, TR-fracht-007).
##
## Sitzt an der Stelle `fracht` der Systemordnung. Die Hülle hält den [FrachtZustand], nennt die
## vier Ereignisarten nur als Namen (IDs und Phasen stehen in den Regeldaten) und besitzt keine
## Kommandoart. Fehlaufrufe gehen über [method Fachsystem.fehler_melden] an E des Kerns; Fracht
## führt keinen eigenen Fehlerzähler F (ADR-0005 §13, Fracht Story 030). Das GDD nennt noch F.
##
## Die APIs anderer Systeme holt die Hülle später im Hook `apis_verdrahten` (ADR-0005 §1,
## Nachtrag 2026-12-12), nicht per Konstruktor. Rümpfe: Abschnitt (Story 003), Ereignisse
## (Stories 011 und 012), Einplanung (013), Wegplan (015, 017), API-Methoden (018 bis 021).
class_name Fracht
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"fracht"
## Version des Abschnitts `fracht`.
const VERSION: int = 1
## Ereignisart: Nachfrage wächst und wandert, einmal je Spieltag.
const EREIGNIS_NACHFRAGE_WANDEL: StringName = &"nachfrage_wandel"
## Ereignisart: an einem Hafen entsteht Fracht.
const EREIGNIS_FRACHT_ENTSTEHT: StringName = &"fracht_entsteht"
## Ereignisart: erste Einplanung von `fracht_entsteht` (Quelle der Zufallsziehung beim Start).
const EREIGNIS_FRACHT_START: StringName = &"fracht_start"
## Ereignisart: Phase der Nachfragewellen (Quelle der Zufallsziehung).
const EREIGNIS_NACHFRAGE_PHASE: StringName = &"nachfrage_phase"
## Ereignisart-ID von `fracht_start` im Zufall (ADR-0005 §5, Liste der Arten).
const ART_ID_START: int = 3
## Ereignisart-ID von `nachfrage_phase` im Zufall (ADR-0005 §5, Liste der Arten).
const ART_ID_PHASE: int = 4
## Grund der Ablehnung: Fracht besitzt keine Kommandoart.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"
## Fehlerart: ein Kommando wird angewendet, obwohl Fracht keines besitzt.
const FEHLER_KOMMANDO: StringName = &"fracht_kommando_ohne_besitz"
## Fehlerart: ein Ereignis erreicht die Hülle, bevor die Behandlung steht (Stories 011, 012).
const FEHLER_EREIGNIS: StringName = &"fracht_ereignis_nicht_behandelt"

## Fehlerart: Posten ohne fahrende Ladung dieser Kennung (Story 020, AC-35; Schlüssel = Kennung).
const FEHLER_POSTEN_UNBEKANNT: StringName = &"fracht_posten_unbekannt"
## Fehlerart: zwei eingereihte `fracht_entsteht` an einem Hafen im geladenen Stand (Schlüssel = Hafen).
const FEHLER_ENTSTEHT_DOPPELT: StringName = &"fracht_entsteht_doppelt"
## Fehlerart: die Zufallsquelle liefert keine Ganzzahl (Schlüssel = Quelle der Ziehung, Story 026 AC-B1).
const FEHLER_ZUFALL_KEINE_GANZZAHL: StringName = &"fracht_zufall_keine_ganzzahl"

var _einstellungen: KernEinstellungen
var _regeln: FrachtRegeln
var _zustand: FrachtZustand = FrachtZustand.new()
var _api: FrachtApi
## Lesesichten des Verlaufs; liefert die Laufzeit für `nachfrage_faktor`. Story 013 setzt sie in
## `startzustand_anlegen` und `nach_laden_ableiten` über [method lesesichten_setzen].
var _lesesichten: LesesichtRegister = null
## Phase je Paar der Regeldaten (Reihenfolge von [method FrachtRegeln.paare]); Story 013 zieht sie
## bei der Gründung und setzt sie über [method phasen_setzen]. Abgeleitet, nicht im Abschnitt.
var _phasen: Array[int] = []
## Weltzeit des nächsten `nachfrage_wandel`; 0, solange keines geplant ist (Story 013 plant das erste).
var _wandel_s: int = 0
## Weltzeit des nächsten `fracht_entsteht` je Hafen; fehlt der Hafen, ist keines geplant (Story 013).
var _entsteht_s: Dictionary[int, int] = {}
## Region je Hafenkennung für die Zielwahl; Story 013 setzt sie aus den Weltdaten.
var _regionen: Dictionary[int, int] = {}
## Zufallsquelle `Callable(quelle, art, index) -> int`; Story 013 bindet sie an den Kern.
var _zufall: Callable = Callable()
## Reine Zufallsquelle für Werte mit festem Index 0 (Phasen), auch nach dem Laden wiederholbar; ohne
## sie gilt [member _zufall]. Der Kern bindet sie an `Zufall.zufall_wert` ohne `ZufallZustand`.
var _zufall_rein: Callable = Callable()
## Quelle als Objekt (Story 026 AC-B1): hält sie am Leben, und der Fork bekommt eine eigene Kopie.
## Ohne sie teilt der Fork die Callables des Originals.
var _zufall_quelle: FrachtZufallsQuelle = null
## Wegplan je Besitzer als abgeleiteter Cache (Story 015); nicht im Abschnitt, nach Fork und Laden neu.
var _wegplan: WegplanCache = WegplanCache.new()
## [EngpassApi] für `lade_regeln` (Story 019); `null` heißt Standard-Regeln. Gesetzt im Hook `apis_verdrahten`.
var _engpass: EngpassApi = null
## Wirtschaft für `fracht_abgeliefert` (ADR-0005 §8); `null` meldet nichts.
var _wirtschaft: WirtschaftApi = null


## [param einstellungen] wird nur gelesen, [param regeln] sind die geprüften Regeldaten.
func _init(einstellungen: KernEinstellungen, regeln: FrachtRegeln) -> void:
	_einstellungen = einstellungen
	_regeln = regeln
	_api = Aufrufe.new(self)


## Der Zustand, zum Lesen für Tests und Lesesichten.
func zustand() -> FrachtZustand:
	return _zustand


## Holt die [EngpassApi] (ADR-0005 §1 und §8: Fracht ruft `lade_regeln` lesend). Der Kern ruft den Hook
## auch an Fork-Kopien auf.
func apis_verdrahten(register: ApiRegister) -> void:
	_engpass = register.api(&"engpass", &"EngpassApi") as EngpassApi
	_wirtschaft = register.api(&"wirtschaft", &"WirtschaftApi") as WirtschaftApi


## Test-Naht: setzt die [EngpassApi] ohne [ApiRegister]; `null` stellt den Standard wieder her.
func engpass_setzen(engpass: EngpassApi) -> void:
	_engpass = engpass


## Test-Naht: setzt die [WirtschaftApi] für `fracht_abgeliefert` ohne [ApiRegister]; `null` meldet keine
## Ablieferung. Im Spiel holt [method apis_verdrahten] sie, die der Host (`HostStart`) angemeldet hat.
func wirtschaft_setzen(wirtschaft: WirtschaftApi) -> void:
	_wirtschaft = wirtschaft


## Setzt die Weltdaten, aus denen der Wegplan die Distanzen liest (Story 015). Verwirft den Cache.
func welt_setzen(welt: WeltLeser) -> void:
	_wegplan.welt_setzen(welt)


## Wegplan von [param besitzer] (Story 015, GDD Regel 8). Bei gesetzter Schmutzmarke rechnet Fracht vor
## der Antwort neu, aber nur für Besitzer, deren Menge aktiver und bedienter Linien sich geändert hat.
## Ein Besitzer ohne solche Linie erhält einen leeren Plan.
func wegplan_lesen(besitzer: int) -> Wegplan:
	_wegplan_aktualisieren()
	return _wegplan.plan(besitzer)


## Test-Seam `wegplan_rechnungen` (ADR-0008): Zahl der Wegplan-Neuberechnungen, je Besitzer gezählt.
func wegplan_rechnungen() -> int:
	return _wegplan.rechnungen()


## Hook (ADR-0005 §2): rechnet eine übrig gebliebene Schmutzmarke nach dem Kommando oder Ereignis
## genau einmal ab.
func abschluss_nach_aufruf() -> void:
	_wegplan_aktualisieren()


# Rechnet bei gesetzter Marke neu und lässt die Ladung der betroffenen Besitzer ohne Weg zu Welt-Ladung werden (Story
# 016, Regel 7); der Rückfall läuft nur nach einer Rechnung. Ohne Marke liest es das Liniennetz nicht: Dessen Bau ist
# teuer, und der Hook läuft nach jedem Ereignis und jedem Kommando.
func _wegplan_aktualisieren() -> void:
	if not _wegplan.ist_schmutzig():
		return
	for besitzer: int in _wegplan.aktualisieren(_liniennetz_sicht(), _zustand.bediente_linien()):
		BesitzRueckfall.anwenden(_zustand, besitzer, _wegplan.plan(besitzer))


# Lesesicht des Liniennetzes; null, solange keine angemeldet ist.
func _liniennetz_sicht() -> LiniennetzLesesicht:
	if _lesesichten == null:
		return null
	return _lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht


## Setzt die Lesesichten, aus denen Fracht die Laufzeit liest (Fracht Story 010).
func lesesichten_setzen(lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten


## Setzt die Phase je Paar für die Anziehung des Tages (Story 013 beim Gründen und Laden).
func phasen_setzen(phasen: Array[int]) -> void:
	_phasen = phasen.duplicate()


## Weltzeit des nächsten geplanten `nachfrage_wandel`; 0, solange keines geplant ist.
func naechster_wandel_s() -> int:
	return _wandel_s


## Merkt die Weltzeit des nächsten `nachfrage_wandel` (Story 013 beim Anlegen der Welt).
func wandel_planen(zeit_s: int) -> void:
	_wandel_s = zeit_s


## Setzt die Region je Hafenkennung für die Zielwahl (Story 013 beim Gründen und Laden).
func regionen_setzen(regionen: Dictionary[int, int]) -> void:
	_regionen = regionen.duplicate()


## Setzt die Zufallsquelle `Callable(quelle: int, art: int, index: int) -> int` (Story 013 bindet
## sie an `zufall_wert` des Kerns mit dem Seed der Welt; Tests binden den ZW-Stub). Ein Callable hält
## ein RefCounted-Ziel nicht am Leben: der Aufrufer behält das Objekt der Quelle.
func zufall_setzen(zufall: Callable) -> void:
	_zufall = zufall


## Setzt beide Zufallsquellen aus einem Objekt, das die Fracht hält. Der Fork erhält über
## [method FrachtZufallsQuelle.kopieren] eine eigene, gleich geseedete Quelle (Story 026 AC-B1).
func zufall_quelle_setzen(quelle: FrachtZufallsQuelle) -> void:
	_zufall_quelle = quelle
	_zufall = quelle.wert
	_zufall_rein = quelle.wert_rein


## Die Quelle als Objekt aus [method zufall_quelle_setzen]; null, wenn nur Callables gesetzt sind.
func zufall_quelle() -> FrachtZufallsQuelle:
	return _zufall_quelle


## Setzt die reine Zufallsquelle `Callable(quelle, art, index) -> int` ohne Indexzähler für die Phasen,
## die nach dem Laden erneut gezogen werden (Index 0 gilt im `ZufallZustand` nur einmal).
func zufall_rein_setzen(zufall: Callable) -> void:
	_zufall_rein = zufall


## Legt die Welt an (GDD Regel 3, Story 013), ab einem leeren Zustand und ohne gemerkte Wegpläne (ADR-0005 §1; über einer
## laufenden Welt blieben sonst deren Ladungen und Zähler): Lesesichten, Startwerte, Phase je Paar, n = 0 und das
## erste `fracht_entsteht` je Hafen mit `aufkommen` > 0 zu `jetzt + abstand_s` (`w2` aus `fracht_start`
## Index 0), das erste `nachfrage_wandel` auf den nächsten 00:00-Zeitpunkt. Ohne Zufallsquelle
## bleiben Phasen und Einplanung leer. Regionen setzt der Host vorher über [method regionen_setzen].
func startzustand_anlegen(_gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	lesesichten_setzen(lesesichten)
	_zustand = FrachtZustand.new()
	_zustand.fehler_port_setzen(_fehler_port)
	# Der Cache erkennt eine Linie an ihrer Kennung, und die Kennungen der neuen Welt beginnen von vorn.
	_wegplan.welt_setzen(_wegplan.welt())
	_entsteht_s.clear()
	_regeln.startwerte_laden(_zustand)
	for h: int in _regeln.haefen():
		_zustand.index_n_setzen(h, 0)
	var jetzt: int = lesesichten.laufzeit_s() if lesesichten != null else 0
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	_phasen_ableiten(zaehler)
	_wandel_s = _naechster_tag_s(jetzt, zaehler)
	if not _zufall.is_valid():
		return
	for h: int in _regeln.haefen():
		var auf_eff: int = NachfrageFaktor.auf_eff(_zustand, h, jetzt, zaehler)
		if auf_eff > 0:
			var w2: int = _ziehen(h, ART_ID_START, 0)
			entsteht_planen(h, jetzt + AbstandRechnung.abstand_s(auf_eff, w2, _regeln, zaehler))


## Verwirft den Startzustand einer gescheiterten Gründung: keine Fracht, keine Grundwerte, keine Termine, kein Wegplan.
func startzustand_verwerfen() -> void:
	_zustand = FrachtZustand.new()
	_zustand.fehler_port_setzen(_fehler_port)
	_wegplan.welt_setzen(_wegplan.welt())
	_entsteht_s.clear()
	_phasen.clear()
	_wandel_s = 0


## Nach Laden und Fork (Story 013): Lesesichten, Phasen je Paar (rein neu gezogen) und das nächste
## `nachfrage_wandel` auf 00:00 des folgenden Spieltags. Die geplanten `fracht_entsteht` stehen in der
## Warteschlange des Kerns, nicht im Abschnitt; sie stellt [method nach_laden] wieder her.
## Als Schritt 8 des Ladeablaufs (ADR-0002 §9) und nach dem Fork baut die Methode auch den Wegplan neu
## (Story 017, GDD Regel 13): Er steht nicht im Abschnitt, und vor dem ersten Ereignis ist er gültig.
func nach_laden_ableiten(lesesichten: LesesichtRegister) -> void:
	lesesichten_setzen(lesesichten)
	_wegplan.schmutz_setzen()
	_wegplan_aktualisieren()
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	_phasen_ableiten(zaehler)
	_wandel_s = _naechster_tag_s(lesesichten.laufzeit_s() if lesesichten != null else 0, zaehler)


## Nur beim Laden (fracht/026 AC-B4, Entscheidung TD 2026-12-14): stellt `_entsteht_s` aus den
## eingereihten `fracht_entsteht` der Warteschlange wieder her. Die Warteschlange ist die einzige Quelle;
## `_entsteht_s` steht nicht im Abschnitt `fracht`. Gilt die Invariante „genau ein `fracht_entsteht` je
## Hafen“ nicht, meldet Fracht [constant FEHLER_ENTSTEHT_DOPPELT] je überzähligem Ereignis und behält
## das früheste (die Schlange liefert in Schlüsselordnung). Eingereiht wird hier nichts: Die Schlange
## kommt aus dem Abschnitt `kern`, [method geplante_ereignisse] würde sie verdoppeln.
func nach_laden(ladekontext: Ladekontext) -> void:
	_entsteht_s.clear()
	var arten: Array[StringName] = [EREIGNIS_FRACHT_ENTSTEHT]
	for e: Ereignis in ladekontext.eingereihte_ereignisse(arten):
		if _entsteht_s.has(e.quelle):
			fehler_melden(FEHLER_ENTSTEHT_DOPPELT, e.quelle)
			continue
		entsteht_planen(e.quelle, e.zeit)


## Merkt die Weltzeit des nächsten `fracht_entsteht` von [param hafen]; 0 oder weniger löscht sie.
func entsteht_planen(hafen: int, zeit_s: int) -> void:
	if zeit_s > 0:
		_entsteht_s[hafen] = zeit_s
	else:
		_entsteht_s.erase(hafen)


## Weltzeit des nächsten `fracht_entsteht` von [param hafen]; 0, solange keines geplant ist.
func naechstes_entsteht_s(hafen: int) -> int:
	return _entsteht_s.get(hafen, 0)


## Die geplanten Ereignisse, die der Host einreiht: `nachfrage_wandel`, dann `fracht_entsteht` je
## Hafen aufsteigend nach Kennung (Quelle = Hafen); leer, solange keines geplant ist.
func geplante_ereignisse() -> Array[Ereignis]:
	var liste: Array[Ereignis] = []
	if _wandel_s > 0:
		var ereignis: Ereignis = Ereignis.new()
		ereignis.zeit = _wandel_s
		ereignis.art = EREIGNIS_NACHFRAGE_WANDEL
		liste.append(ereignis)
	var haefen: Array[int] = _entsteht_s.keys()
	haefen.sort()
	for h: int in haefen:
		var e: Ereignis = Ereignis.new()
		e.zeit = _entsteht_s[h]
		e.art = EREIGNIS_FRACHT_ENTSTEHT
		e.quelle = h
		liste.append(e)
	return liste


## Die Lesesicht `fracht` (Mengen, Ablieferungen, Wegplan-Teile) zur Zeit [param jetzt] (Story 022 und 023, GDD
## Regel 14). Außer der Neurechnung des Wegplan-Caches wirkungsfrei; auch ein Fork liest sie über seine Kopie.
## Der Hook [method lesesicht] ruft diese Methode mit der Laufzeit des Registers.
func lesesicht_aufbauen(jetzt: int) -> FrachtLesesicht:
	_wegplan_aktualisieren()
	# Ein Wegplan nennt nur Linien, aus denen er gerechnet ist: Die Sicht braucht das Liniennetz dafür nicht.
	var linien: Array[Vector2i] = []
	var plaene: Dictionary[int, Wegplan] = {}
	for b: int in _wegplan.besitzer():
		plaene[b] = _wegplan.plan(b)
		for quelle: int in _wegplan.linien_von(b):
			linien.append(Vector2i(quelle, b))
	return FrachtLesesicht.aufbauen(_zustand, jetzt, plaene, linien)


## Hook [method Fachsystem.lesesicht] (ADR-0005 §3, §8): die Lesesicht `fracht` zur Laufzeit des Registers.
## Baut bei jedem Aufruf neu über [method lesesicht_aufbauen]; das Register legt Fracht dabei nicht ab.
func lesesicht(register: LesesichtRegister) -> Lesesicht:
	return lesesicht_aufbauen(register.laufzeit_s())


## Die API, die der Host unter `fracht` und der Rolle `FrachtApi` beim Kern anmeldet.
func api() -> FrachtApi:
	return _api


func schluessel() -> StringName:
	return SCHLUESSEL


func version() -> int:
	return VERSION


## Schreibt den Abschnitt `fracht` Version 1 in fester Feldreihenfolge, nur Ganzzahlen. Jede
## Gruppe beginnt mit ihrer Länge; alle Gruppen laufen aufsteigend nach dem genannten Schlüssel.
## Der Wegplan gehört nicht hinein (GDD Regel 13), er wird nach dem Laden neu gerechnet.
## 1. Gewichte: n, je Hafen (aufsteigend): hafen, aufkommen, anziehung.
## 2. Faktoren: n, je Hafen (aufsteigend): hafen, faktor_pm, ende_s.
## 3. Kennungszähler: n, je Hafen (aufsteigend): hafen, zähler.
## 4. Index n: n, je Hafen (aufsteigend): hafen, wert.
## 5. Ladungen (wartende und fahrende, `hafen` 0 = fahrend), aufsteigend nach Kennung: n, je Ladung
##    kennung_quelle, kennung_zaehler, herkunft, ziel, menge, besitzer, hafen, warten_seit, lade_hafen.
## 6. Bediente Linien: n, je Linie (aufsteigend): quelle.
## 7. Abgeliefert gesamt: n, je Besitzer (aufsteigend): besitzer, teu.
## 8. Abgeliefert heute: n, je Paar (Besitzer, dann Zielhafen, aufsteigend): besitzer, ziel, teu.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	var z: FrachtZustand = _zustand
	_gewichte_schreiben(schreiber, z)
	_faktoren_schreiben(schreiber, z)
	_kennungszaehler_schreiben(schreiber, z)
	_index_schreiben(schreiber, z)
	_ladungen_schreiben(schreiber, z)
	_linien_schreiben(schreiber, z)
	_abgeliefert_gesamt_schreiben(schreiber, z)
	_abgeliefert_heute_schreiben(schreiber, z)


## Liest Abschnitt `fracht` Version 1 in die Reihenfolge von [method abschnitt_schreiben] in einen
## neuen Zustand; der eigene Zustand ändert sich nur bei Erfolg. Gibt false zurück bei jeder
## anderen Version (Regel 12 des Spielstands entscheidet der Spielstand, nicht Fracht), falscher
## Form, Resten am Ende, nicht aufsteigenden Schlüsseln oder negativen Werten, wo keine gelten.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var neu: FrachtZustand = FrachtZustand.new()
	if not _gruppen_lesen(leser, neu) or not leser.ok() or not leser.am_ende():
		return false
	neu.fehler_port_setzen(_fehler_port)
	_zustand = neu
	_wegplan.schmutz_setzen()
	return true


## Unverdrahtete Kopie mit tiefer Kopie des Zustands; den Fehler-Port setzt der Fork.
func kopieren() -> Fachsystem:
	var kopie: Fracht = Fracht.new(_einstellungen, _regeln)
	kopie._zustand = _zustand.kopieren()
	kopie._phasen = _phasen.duplicate()
	kopie._wandel_s = _wandel_s
	kopie._entsteht_s = _entsteht_s.duplicate()
	kopie._regionen = _regionen.duplicate()
	kopie._wegplan.welt_setzen(_wegplan.welt())
	if _zufall_quelle != null:
		kopie.zufall_quelle_setzen(_zufall_quelle.kopieren())
	else:
		kopie._zufall = _zufall
		kopie._zufall_rein = _zufall_rein
	return kopie


## Genau die vier Namen, ohne IDs und Phasen.
func ereignisarten() -> Array[StringName]:
	return [EREIGNIS_NACHFRAGE_WANDEL, EREIGNIS_FRACHT_ENTSTEHT, EREIGNIS_FRACHT_START,
			EREIGNIS_NACHFRAGE_PHASE]


## Fracht besitzt keine Kommandoart.
func kommandoarten() -> Array[StringName]:
	return []


## Wirkungsfrei: lehnt jede Art ab, der Kern ordnet Kommandos über `kommandoarten()` zu.
func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.angenommen = false
	ergebnis.grund = GRUND_UNBEKANNTE_ART
	return ergebnis


## Ein Kommando erreicht Fracht nie; der Aufruf ist ein Programmfehler, der Zustand bleibt.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	fehler_melden(FEHLER_KOMMANDO, kommando.besitzer)
	return Wirkung.new()


## `nachfrage_wandel` (Story 011) und `fracht_entsteht` (Story 012) wirken und merken ihr nächstes
## Ereignis; jede andere Art ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	if ereignis.art == EREIGNIS_FRACHT_ENTSTEHT:
		_entsteht_behandeln(ereignis)
		return
	if ereignis.art != EREIGNIS_NACHFRAGE_WANDEL:
		fehler_melden(FEHLER_EREIGNIS, ereignis.quelle)
		return
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	_wandel_s = NachfrageWandel.behandeln(_zustand, _regeln, _phasen, ereignis.zeit, zaehler)


# 00:00 des Spieltags nach [param jetzt_s].
func _naechster_tag_s(jetzt_s: int, fehler: Fehlerzaehler) -> int:
	return (AnziehungRechnung.spieltag_aus(jetzt_s, fehler) + 1) * AnziehungRechnung.SEKUNDEN_JE_TAG


# Phase je Paar aus `zufall_wert(quelle_a, nachfrage_phase, 0)`; ein Hafen a wird nur einmal gezogen.
# Ohne gültige Quelle bleiben die Phasen, wie sie sind.
func _phasen_ableiten(fehler: Fehlerzaehler) -> void:
	var rein: bool = _zufall_rein.is_valid()
	if not rein and not _zufall.is_valid():
		return
	var gezogen: Dictionary[int, int] = {}
	var phasen: Array[int] = []
	for p: FrachtRegeln.Paar in _regeln.paare():
		if not gezogen.has(p.a):
			gezogen[p.a] = _ziehen_aus(_zufall_rein if rein else _zufall, p.a, ART_ID_PHASE,
					AnziehungRechnung.PHASE_INDEX)
		phasen.append(AnziehungRechnung.phase(gezogen[p.a], p.periode, fehler))
	_phasen = phasen


# Ziehung aus `_zufall` mit Prüfung des Ergebnistyps; Ziel der Callables, die an die Regeln gehen.
func _ziehen(quelle: int, art: int, index: int) -> int:
	return _ziehen_aus(_zufall, quelle, art, index)


# Ein Ergebnis, das keine Ganzzahl ist (`int(null)` wäre still 0), meldet E und liefert 0.
func _ziehen_aus(zufall: Callable, quelle: int, art: int, index: int) -> int:
	var roh: Variant = zufall.call(quelle, art, index)
	if typeof(roh) != TYPE_INT:
		fehler_melden(FEHLER_ZUFALL_KEINE_GANZZAHL, quelle)
		return 0
	return roh as int


# Ohne Zufallsquelle oder für einen Hafen ohne Gewichte geschieht nichts außer dem Fehler in E.
func _entsteht_behandeln(ereignis: Ereignis) -> void:
	if not _zufall.is_valid() or not _zustand.gewichts_haefen().has(ereignis.quelle):
		fehler_melden(FEHLER_EREIGNIS, ereignis.quelle)
		return
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	var naechstes: int = FrachtEntsteht.behandeln(_zustand, _regeln, _regionen, ereignis.quelle,
			ereignis.zeit, Callable(self, &"_ziehen"), zaehler)
	entsteht_planen(ereignis.quelle, naechstes)


## Setzt den Port am System und am Zustand, damit beide an E des Verlaufs melden.
func fehler_port_setzen(port: FehlerPort) -> void:
	super.fehler_port_setzen(port)
	_zustand.fehler_port_setzen(port)


# Gruppe 1: Gewichte je Hafen.
func _gewichte_schreiben(schreiber: AbschnittSchreiber, z: FrachtZustand) -> void:
	var gewichte: Array[int] = z.gewichts_haefen()
	schreiber.ganzzahl(gewichte.size())
	for h: int in gewichte:
		schreiber.ganzzahl(h)
		schreiber.ganzzahl(z.aufkommen(h))
		schreiber.ganzzahl(z.anziehung(h))


# Gruppe 2: Nachfragefaktoren je Hafen.
func _faktoren_schreiben(schreiber: AbschnittSchreiber, z: FrachtZustand) -> void:
	var faktoren: Array[int] = z.faktor_haefen()
	schreiber.ganzzahl(faktoren.size())
	for h: int in faktoren:
		schreiber.ganzzahl(h)
		schreiber.ganzzahl(z.faktor_pm(h))
		schreiber.ganzzahl(z.faktor_ende_s(h))


# Gruppe 3: nächster Kennungszähler je Hafen.
func _kennungszaehler_schreiben(schreiber: AbschnittSchreiber, z: FrachtZustand) -> void:
	var zaehler: Array[int] = z.kennungszaehler_haefen()
	schreiber.ganzzahl(zaehler.size())
	for h: int in zaehler:
		schreiber.ganzzahl(h)
		schreiber.ganzzahl(z.naechster_kennungszaehler(h))


# Gruppe 4: Index n je Hafen.
func _index_schreiben(schreiber: AbschnittSchreiber, z: FrachtZustand) -> void:
	var indizes: Array[int] = z.index_haefen()
	schreiber.ganzzahl(indizes.size())
	for h: int in indizes:
		schreiber.ganzzahl(h)
		schreiber.ganzzahl(z.index_n(h))


# Gruppe 5: Ladungen, aufsteigend nach Kennung.
func _ladungen_schreiben(schreiber: AbschnittSchreiber, z: FrachtZustand) -> void:
	var ladungen: Array[Ladung] = z.ladungen()
	schreiber.ganzzahl(ladungen.size())
	for l: Ladung in ladungen:
		schreiber.ganzzahl(l.kennung_quelle)
		schreiber.ganzzahl(l.kennung_zaehler)
		schreiber.ganzzahl(l.herkunft)
		schreiber.ganzzahl(l.ziel)
		schreiber.ganzzahl(l.menge)
		schreiber.ganzzahl(l.besitzer)
		schreiber.ganzzahl(l.hafen)
		schreiber.ganzzahl(l.warten_seit)
		schreiber.ganzzahl(l.lade_hafen)


# Gruppe 6: bediente Linien.
func _linien_schreiben(schreiber: AbschnittSchreiber, z: FrachtZustand) -> void:
	var linien: Array[int] = z.bediente_linien()
	schreiber.ganzzahl(linien.size())
	for linie: int in linien:
		schreiber.ganzzahl(linie)


# Gruppe 7: abgelieferte TEU je Besitzer, gesamt.
func _abgeliefert_gesamt_schreiben(schreiber: AbschnittSchreiber, z: FrachtZustand) -> void:
	var besitzer: Array[int] = z.abgeliefert_besitzer()
	schreiber.ganzzahl(besitzer.size())
	for b: int in besitzer:
		schreiber.ganzzahl(b)
		schreiber.ganzzahl(z.abgeliefert_gesamt(b))


# Gruppe 8: heute abgelieferte TEU je Paar (Besitzer, Zielhafen).
func _abgeliefert_heute_schreiben(schreiber: AbschnittSchreiber, z: FrachtZustand) -> void:
	var paare: int = 0
	for b: int in z.abgeliefert_heute_besitzer():
		paare += z.abgeliefert_heute_ziele(b).size()
	schreiber.ganzzahl(paare)
	for b: int in z.abgeliefert_heute_besitzer():
		for ziel: int in z.abgeliefert_heute_ziele(b):
			schreiber.ganzzahl(b)
			schreiber.ganzzahl(ziel)
			schreiber.ganzzahl(z.abgeliefert_heute(b, ziel))

# Liest die Gruppen 1 bis 8 in `z`; false bei Formfehler oder Verstoß gegen die Ordnung.
func _gruppen_lesen(leser: AbschnittLeser, z: FrachtZustand) -> bool:
	return _gewichte_lesen(leser, z) \
			and _faktoren_lesen(leser, z) \
			and _kennungszaehler_lesen(leser, z) \
			and _index_lesen(leser, z) \
			and _ladungen_lesen(leser, z) \
			and _linien_lesen(leser, z) \
			and _abgeliefert_gesamt_lesen(leser, z) \
			and _abgeliefert_heute_lesen(leser, z)


# Gruppe 1: Gewichte, Häfen strikt aufsteigend ab 1, Werte nicht negativ.
func _gewichte_lesen(leser: AbschnittLeser, z: FrachtZustand) -> bool:
	var vorher: int = -1
	var n: int = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var h: int = leser.ganzzahl()
		var auf: int = leser.ganzzahl()
		var anz: int = leser.ganzzahl()
		if not leser.ok() or h <= vorher or h < 1 or auf < 0 or anz < 0:
			return false
		vorher = h
		z.aufkommen_setzen(h, auf)
		z.anziehung_setzen(h, anz)
	return n >= 0


# Gruppe 2: Nachfragefaktoren.
func _faktoren_lesen(leser: AbschnittLeser, z: FrachtZustand) -> bool:
	var vorher: int = -1
	var n: int = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var h: int = leser.ganzzahl()
		var pm: int = leser.ganzzahl()
		var ende: int = leser.ganzzahl()
		if not leser.ok() or h <= vorher or h < 1 or pm < 0 or ende < 0:
			return false
		vorher = h
		z.faktor_setzen(h, pm, ende)
	return n >= 0


# Gruppe 3: Kennungszähler.
func _kennungszaehler_lesen(leser: AbschnittLeser, z: FrachtZustand) -> bool:
	var vorher: int = -1
	var n: int = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var h: int = leser.ganzzahl()
		var w: int = leser.ganzzahl()
		if not leser.ok() or h <= vorher or h < 1 or w < 0:
			return false
		vorher = h
		z.kennungszaehler_setzen(h, w)
	return n >= 0


# Gruppe 4: Index n.
func _index_lesen(leser: AbschnittLeser, z: FrachtZustand) -> bool:
	var vorher: int = -1
	var n: int = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var h: int = leser.ganzzahl()
		var w: int = leser.ganzzahl()
		if not leser.ok() or h <= vorher or h < 1 or w < 0:
			return false
		vorher = h
		z.index_n_setzen(h, w)
	return n >= 0


# Gruppe 6: bediente Linien, strikt aufsteigend ab 1.
func _linien_lesen(leser: AbschnittLeser, z: FrachtZustand) -> bool:
	var vorher: int = -1
	var n: int = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var linie: int = leser.ganzzahl()
		if not leser.ok() or linie <= vorher or linie < 1:
			return false
		vorher = linie
		z.bedient_setzen(linie, true)
	return n >= 0


# Gruppe 7: abgelieferte TEU je Besitzer, strikt aufsteigend.
func _abgeliefert_gesamt_lesen(leser: AbschnittLeser, z: FrachtZustand) -> bool:
	var vorher: int = -1
	var n: int = leser.ganzzahl()
	for i: int in range(maxi(n, 0)):
		var b: int = leser.ganzzahl()
		var teu: int = leser.ganzzahl()
		if not leser.ok() or b <= vorher or b < 0 or teu < 0:
			return false
		vorher = b
		z.abgeliefert_gesamt_setzen(b, teu)
	return n >= 0


# Gruppe 8: heute abgeliefert, Paare (Besitzer, Ziel) strikt aufsteigend.
func _abgeliefert_heute_lesen(leser: AbschnittLeser, z: FrachtZustand) -> bool:
	var n: int = leser.ganzzahl()
	var letzter_b: int = -1
	var letztes_z: int = -1
	for i: int in range(maxi(n, 0)):
		var b: int = leser.ganzzahl()
		var ziel: int = leser.ganzzahl()
		var teu: int = leser.ganzzahl()
		if not leser.ok() or b < 0 or ziel < 1 or teu < 0:
			return false
		if b < letzter_b or (b == letzter_b and ziel <= letztes_z):
			return false
		letzter_b = b
		letztes_z = ziel
		z.abgeliefert_heute_setzen(b, ziel, teu)
	return n >= 0


# Gruppe 5: Ladungen, strikt aufsteigend nach Kennung, Menge mindestens 1.
func _ladungen_lesen(leser: AbschnittLeser, z: FrachtZustand) -> bool:
	var n: int = leser.ganzzahl()
	var vorige: Ladung = null
	for i: int in range(maxi(n, 0)):
		var quelle: int = leser.ganzzahl()
		var zaehler: int = leser.ganzzahl()
		var herkunft: int = leser.ganzzahl()
		var ziel: int = leser.ganzzahl()
		var menge: int = leser.ganzzahl()
		var besitzer: int = leser.ganzzahl()
		var hafen: int = leser.ganzzahl()
		var warten_seit: int = leser.ganzzahl()
		var l: Ladung = Ladung.neu(quelle, zaehler, herkunft, ziel, menge, besitzer, hafen, warten_seit)
		l.lade_hafen = leser.ganzzahl()
		if not leser.ok() or menge < 1 or hafen < 0 or l.lade_hafen < 0 or besitzer < 0 \
				or (vorige != null and Ladung.kennung_vergleichen(vorige, l) >= 0):
			return false
		vorige = l
		z.ladung_einfuegen(l)
	return n >= 0


## Rümpfe der [FrachtApi]; die Fachlogik folgt in den Stories 018 bis 021.
class Aufrufe:
	extends FrachtApi

	var _haus: Fracht


	func _init(haus: Fracht) -> void:
		_haus = haus


	## Lädt für das Schiff des Besitzers der [param linie] (Story 018). Ein Fehlaufruf (`frei` unter 1,
	## unbekannte oder aufgelöste Linie) liefert eine leere Liste und ändert nichts.
	func ladung_holen(hafen: int, linie: int, richtung: LiniennetzApi.Richtung, frei: int) -> Array[Posten]:
		var sicht: LiniennetzLesesicht = _haus._liniennetz_sicht()
		var ls: LiniennetzLesesicht.LinienSicht = sicht.linie(linie) if sicht != null else null
		if frei < 1 or ls == null or ls.status != LiniennetzApi.Status.AKTIV:
			var leer: Array[Posten] = []
			return leer
		var plan: Wegplan = _haus.wegplan_lesen(ls.besitzer)
		var regeln: LadeRegeln = null
		if _haus._engpass != null:
			regeln = _haus._engpass.lade_regeln(ls.besitzer, hafen)
		return FrachtLaden.holen(_haus._zustand, plan, ls.besitzer, hafen, linie, richtung, frei, regeln,
				_haus._engpass)


	## Gibt die Posten am tatsächlichen Hafen ab (Story 020, Regel 10): abgeliefert am Ziel, sonst wartend.
	## Ein Posten ohne fahrende Ladung dieser Kennung zählt in E des Kerns und wird verworfen, der Zustand bleibt.
	func ladung_abgeben(hafen: int, posten: Array[Posten]) -> void:
		_abgeben(hafen, posten, false)


	## Rückgabe eines unzugeteilten oder abgebrochenen Schiffs (Story 021, Regel 11): wie `ladung_abgeben`,
	## nur behält die Ladung am eigenen `lade_hafen` ihr `warten_seit`. Erzeugt keine Ereignisse.
	func ladung_zurueck(hafen: int, posten: Array[Posten]) -> void:
		_abgeben(hafen, posten, true)


	func _abgeben(hafen: int, posten: Array[Posten], zurueck: bool) -> void:
		var jetzt: int = _haus._lesesichten.laufzeit_s() if _haus._lesesichten != null else 0
		for p: Posten in posten:
			var l: Ladung = FrachtAblieferung.fahrende(_haus._zustand, p.kennung)
			if l == null:
				_haus.fehler_melden(FEHLER_POSTEN_UNBEKANNT, p.kennung)
				continue
			FrachtAblieferung.abgeben(_haus._zustand, _haus._wirtschaft, hafen, l, jetzt,
					_haus.wegplan_lesen(l.besitzer), zurueck)


	## Führt die Menge der bedienten Linien; nur eine Änderung setzt die Schmutzmarke (Regel 15).
	func linie_bedient(linie: int, bedient: bool) -> void:
		if _haus._zustand.ist_bedient(linie) == bedient:
			return
		_haus._zustand.bedient_setzen(linie, bedient)
		_haus._wegplan.schmutz_setzen()


	## Meldung des Liniennetzes: setzt nur die Schmutzmarke, gerechnet wird beim Lesen oder im Hook.
	func linie_angelegt(_linie: int) -> void:
		_haus._wegplan.schmutz_setzen()


	## Meldung des Liniennetzes: setzt nur die Schmutzmarke, gerechnet wird beim Lesen oder im Hook.
	func linie_aufgeloest(_linie: int) -> void:
		_haus._wegplan.schmutz_setzen()


	## Ablehnung (dauer_s unter 1, unbekannter Hafen) lässt den Zustand unverändert (Story 010);
	## sie zählt nicht in E, damit die Prüfsumme gleich bleibt (GDD AC-22, ADR-0005 §13).
	func nachfrage_faktor(hafen: int, faktor_pm: int, dauer_s: int) -> bool:
		var jetzt: int = _haus._lesesichten.laufzeit_s() if _haus._lesesichten != null else 0
		return NachfrageFaktor.setzen(_haus._zustand, hafen, faktor_pm, dauer_s, jetzt)


	## Fahrende Ladung des Startschiffs (Story 033, Regel 16). Der leere Abschnitt entsteht in der Systemordnung vor
	## Investitionen, die Ladung bleibt also stehen.
	func startladung(besitzer: int, hafen: int, ziel: int, menge: int) -> Posten:
		if menge < 1:
			return null
		var jetzt: int = _haus._lesesichten.laufzeit_s() if _haus._lesesichten != null else 0
		var l: Ladung = _haus._zustand.ladung_anlegen(hafen, ziel, menge, besitzer, 0, jetzt)
		l.lade_hafen = hafen
		return Posten.neu(FrachtLaden.posten_kennung(l.kennung_quelle, l.kennung_zaehler), menge, ziel)
