## Anschluss des Zeitraffers an den Host (Epic `production/epics/zeitraffer/`, GDD
## `design/gdd/zeitraffer-rueckkehr-logbuch.md`; Muster [HostOberflaeche]).
##
## Der Host liest beim echten Spielstart die Wertedateien des Zeitraffers ([method dateien_lesen]), prüft sie vor dem
## Ladebildschirm ([method aus_roh]; ungültig ist ein Startfehler wie bei der Oberfläche) und hängt Zeitraffer, Streifen,
## Halbblatt, Logbuch und Eingabe als Kinder des Hosts über der Oberfläche ein ([method anhaengen]). Ladebildschirm und
## Gründungsblatt kommen danach und liegen deshalb darüber.
##
## Je Bild ruft ein eigener Taktknoten ([HostZeitraffer.Takt], nach dem Host und vor Karte und Oberfläche)
## [method bild]: Übernahme der Kern-Zusammenfassungen ins Logbuch, Inhalte von Halbblatt und Logbuch (nur bei
## Änderung), [method Zeitraffer.bild_schritt] und der Stand des Streifens. Der Zeitraffer liest einen eigenen Snapshot
## über [method LesesichtPort.snapshot]: Die Karte gibt ihren nicht heraus, und weil der Host den Kern vor jedem
## Darstellungsknoten treibt, zeigen beide Snapshots dieselbe Spielzeit desselben Bildes.
class_name HostZeitraffer
extends RefCounted

## Werte von Streifen, Halbblatt und Logbuch ([ZeitrafferBildWerte]).
const PFAD_BILD: String = ZeitrafferBildWerte.PFAD
## Werte der Eingabe im Lauf ([LaufEingabeWerte]).
const PFAD_EINGABE: String = LaufEingabeWerte.PFAD
## Regeldaten des Zeitraffers ([ZeitrafferRegeln]); geprüft gegen `besuch_pause_s` aus Klasse B des Kerns.
const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## Alle Dateien in der Reihenfolge der Prüfung.
## Texte des Nachweises (Stufenwort, Geld, Dauer, Zusätze der Ergebniskarten der Nachweis-Fenster, [NachweisSatz]).
const PFAD_NACHWEIS_TEXTE: String = "res://assets/data/darstellung/nachweis_texte.json"
const PFADE: Array[String] = [PFAD_BILD, PFAD_EINGABE, PFAD_REGELN, PFAD_NACHWEIS_TEXTE]
const SZENE_STREIFEN: PackedScene = preload("res://src/anzeige/zeitraffer/logstreifen.tscn")
const SZENE_HALBBLATT: PackedScene = preload("res://src/anzeige/zeitraffer/rueckkehr_halbblatt.tscn")
const SZENE_LOGBUCH: PackedScene = preload("res://src/anzeige/zeitraffer/logbuch_blatt.tscn")
const _Z := ZeitrafferZustand.Zustand
## Schlüssel der Lesesicht von Ereignisse (klein), die der Zeitraffer beim Lauf-Beginn liest (ADR-0007 §3, Nachtrag
## 2026-12-22); [method Host.sichten_der_darstellung] meldet ihn an.
const SICHT_EREIGNISSE: StringName = &"ereignisse"
## Schlüssel der Lesesicht von Fracht und Nachfrage für die Summe abgelieferter TEU (Fracht AC-63); die Karte meldet ihn
## schon an ([method Karte.benoetigte_sichten]).
const SICHT_FRACHT: StringName = &"fracht"


## Ruft je Bild [method HostZeitraffer.bild]: nach dem Host ([constant Host.HOST_PRIORITAET]), also nach der Kern-Scheibe
## dieses Bildes, und vor der Karte (Standardpriorität 0). So gelten Lauf, `t_lauf` und Ende auf der Karte im selben Bild
## wie am Streifen; sonst stünden im ersten Bild des Laufs noch die Namen der Ruhe-Karte.
class Takt extends Node:
	const PRIORITAET: int = -1

	var _anschluss: HostZeitraffer = null

	func _init(anschluss: HostZeitraffer) -> void:
		_anschluss = anschluss
		name = &"ZeitrafferTakt"
		process_priority = PRIORITAET

	func _process(_delta: float) -> void:
		if _anschluss != null:
			_anschluss.bild()


## Ereignisstrom-Port, der bei jedem Aufruf den aktuellen Strom des Kerns nimmt ([method Kern.ereignisstrom]). Der Kern
## baut den Strom bei der Übernahme von Klasse B neu oder hat ohne `puffer_max` keinen; ohne Strom meldet `abonnieren`
## false und `entnehmen` nichts.
class StromVerweis extends EreignisstromPort:
	var _kern: Kern = null

	func _init(kern: Kern) -> void:
		_kern = kern

	func abonnieren(zeitraffer_us: int) -> bool:
		var s: EreignisstromPort = _kern.ereignisstrom()
		return s != null and s.abonnieren(zeitraffer_us)

	func t_lauf_melden(t_lauf: int) -> void:
		var s: EreignisstromPort = _kern.ereignisstrom()
		if s != null:
			s.t_lauf_melden(t_lauf)

	func entnehmen(max_n: int) -> PackedInt64Array:
		var s: EreignisstromPort = _kern.ereignisstrom()
		return s.entnehmen(max_n) if s != null else PackedInt64Array()

	func abmelden() -> void:
		var s: EreignisstromPort = _kern.ereignisstrom()
		if s != null:
			s.abmelden()


## Pfad der ersten ungültigen Datei; leer, wenn alle gültig sind.
var fehler_pfad: String = ""
## Der eingehängte Zeitraffer; `null` vor [method anhaengen].
var zeitraffer: Zeitraffer = null
## Der Logstreifen; `null` vor [method anhaengen].
var streifen: Logstreifen = null
## Das Rückkehr-Halbblatt; `null` vor [method anhaengen].
var halbblatt: RueckkehrHalbblatt = null
## Das Logbuch-Blatt; `null` vor [method anhaengen].
var logbuch: LogbuchBlatt = null
## Die Eingabe im Lauf; `null` vor [method anhaengen].
var eingabe: LaufEingabe = null
## Übernahme der Kern-Zusammenfassungen in den Abschnitt `logbuch`; `null` vor [method anhaengen].
var uebernahme: LogbuchUebernahme = null
## Taktknoten für [method bild]; `null` vor [method anhaengen].
var takt: Takt = null

var _bild_werte: ZeitrafferBildWerte = null
var _eingabe_werte: LaufEingabeWerte = null
var _regeln: ZeitrafferRegeln = null
var _karte_werte: ErgebniskarteWerte = null
var _zustand: ZeitrafferZustand = null
var _grenze: Besuchsgrenze = null
var _abnehmer: ZeitrafferAbnehmer = null
var _lauf_uhr: LaufUhr = null
var _quelle: LogbuchQuelle = null
var _kern: Kern = null
var _lauf_beginnt: Callable = Callable()
## Ortszeit aller gezeigten Zeiten ([method ortszeit_setzen]).
var ortszeit: Ortszeit = Ortszeit.new()
# Spielzeit des geladenen Stands (`t0_s` der Übernahme, Regel 18a); als Kasten, damit Callables kein `self` halten.
var _t0_s: Array[int] = [0]
# true, solange der Abschnitt `logbuch` geladen ist, `_t0_s` aber noch nicht aus dem fertig geladenen Kern stammt.
var _t0_offen: Array[bool] = [false]
# Abgelieferte TEU des Spielers beim geladenen Stand (Fracht AC-63); −1 vor dem ersten Lauf-Beginn.
var _teu_t0: int = -1
# Abgelieferte TEU im zuletzt gezeigten Bild des laufenden Laufs; Beginn der Zählung, wenn ein neues Öffnen ihn abbricht.
var _teu_gezeigt: int = -1
# true von der Rückkehr nach RUHE aus einem laufenden Lauf (nur ein neues Öffnen tut das) bis zum nächsten Lauf-Beginn.
var _lauf_abgebrochen: bool = false
var _snapshot: Snapshot = null
# Spielzeit und abgelieferte TEU vor der Kern-Scheibe dieses Bilds ([method vor_scheibe]); -1 ohne geladenen Stand.
var _vor_s: int = -1
var _teu_vor: int = -1
# `oeffnen_seit` beim letzten [method vor_scheibe].
var _oeffnen_gesehen: int = ZeitrafferZustand.KEIN_OEFFNEN
var _abw_s: int = 0
var _inhalt_schluessel: Array = []
var _liste_hat_eintraege: Array[bool] = [false]
var _bild_quelle: Callable = Callable()
var _port: LesesichtPort = null
var _satz: NachweisSatz = null
var _fenster_max_s: int = -1
var _texte: Callable = Callable()
# Namen, Takt-Leser und Kontingente der Ergebniskarten ([method fenster_quellen_setzen]); den Takt-Leser setzt jedes Bild.
var _bausteine: ErgebniskarteDatenAusFenster.Bausteine = ErgebniskarteDatenAusFenster.Bausteine.new()


# Namen für Zeilen und Ergebniskarten; `null` ohne [method namen_quellen_setzen] (dann steht der Ersatz der Blätter).
var _namen: HostZeitrafferNamen = null


## Liest die Texte aller Wertedateien des Zeitraffers, Schlüssel ist der Pfad. Eine fehlende Datei liefert `""`.
static func dateien_lesen() -> Dictionary:
	var roh: Dictionary = {}
	for pfad: String in PFADE:
		roh[pfad] = FileAccess.get_file_as_string(pfad) if FileAccess.file_exists(pfad) else ""
	return roh


## `besuch_pause_s` aus dem Text von `kern_klasse_b.json` ([param roh]); -1, wenn er fehlt oder keine Ganzzahl ist.
static func besuch_pause_aus(roh: String) -> int:
	if roh == "":
		return -1
	var l: HostKlasseB.Lesung = HostKlasseB.lesen(roh, false)
	if l == null:
		return -1
	var g: GanzzahlErgebnis = Ganzzahl.lesen(l.block.get("besuch_pause_s"))
	return g.wert if g.ok else -1


## Kontingente der Ergebniskarten aus dem Text von `kern_klasse_b.json` (ADR-0015 Nachtrag 2026-12-22):
## `eingriffe_nachweis_max`, `investitionen_nachweis_max`, `kontroll_versuche_max`; fehlende oder ungültige Werte bleiben 0.
## Nie null.
static func bausteine_aus(roh: String) -> ErgebniskarteDatenAusFenster.Bausteine:
	var b: ErgebniskarteDatenAusFenster.Bausteine = ErgebniskarteDatenAusFenster.Bausteine.new()
	var l: HostKlasseB.Lesung = HostKlasseB.lesen(roh, false) if roh != "" else null
	if l == null:
		return b
	b.eingriffe_max = _ganzzahl_oder_null(l.block.get("eingriffe_nachweis_max"))
	b.investitionen_max = _ganzzahl_oder_null(l.block.get("investitionen_nachweis_max"))
	b.versuche_max = _ganzzahl_oder_null(l.block.get("kontroll_versuche_max"))
	return b


static func _ganzzahl_oder_null(wert: Variant) -> int:
	var g: GanzzahlErgebnis = Ganzzahl.lesen(wert)
	return g.wert if g.ok and g.wert > 0 else 0


## Leser des Takts einer Linie `func(linie: int) -> int` aus der Liniennetz-Lesesicht im [param snapshot]
## (`LinienSicht.takt_s`); −1 ohne Snapshot, ohne Sicht, ohne Linie oder ohne Takt.
static func linien_takt_leser(snapshot: Snapshot) -> Callable:
	var sicht: LiniennetzLesesicht = snapshot.sicht(Karte.SICHT_LINIENNETZ) as LiniennetzLesesicht \
			if snapshot != null else null
	return func(linie: int) -> int:
		var ls: LiniennetzLesesicht.LinienSicht = sicht.linie(linie) if sicht != null else null
		return ls.takt_s if ls != null and ls.takt_s > 0 else -1


## Baut die Werte aus [param roh] (Ergebnis von [method dateien_lesen]), den Regeln geprüft gegen
## [param besuch_pause_s] und den Werten der Ergebniskarte [param karte_werte_roh] (dieselbe Datei wie für die
## Oberfläche). Ist eine Datei ungültig, steht ihr Pfad in [member fehler_pfad] und nichts wird gebaut.
static func aus_roh(roh: Dictionary, besuch_pause_s: int, karte_werte_roh: String) -> HostZeitraffer:
	var a: HostZeitraffer = HostZeitraffer.new()
	a._bild_werte = ZeitrafferBildWerte.aus_text(String(roh.get(PFAD_BILD, "")))
	a._eingabe_werte = LaufEingabeWerte.aus_text(String(roh.get(PFAD_EINGABE, "")))
	a._regeln = ZeitrafferRegeln.aus_text(String(roh.get(PFAD_REGELN, "")), besuch_pause_s)
	a._karte_werte = ErgebniskarteWerte.aus_text(karte_werte_roh)
	a._satz = NachweisSatz.aus_text(String(roh.get(PFAD_NACHWEIS_TEXTE, "")))
	if a._bild_werte == null:
		a.fehler_pfad = PFAD_BILD
	elif a._eingabe_werte == null:
		a.fehler_pfad = PFAD_EINGABE
	elif a._regeln == null:
		a.fehler_pfad = PFAD_REGELN
	elif a._karte_werte == null:
		a.fehler_pfad = HostOberflaeche.PFAD_ERGEBNISKARTE
	elif a._satz == null:
		a.fehler_pfad = PFAD_NACHWEIS_TEXTE
	return a


## Setzt die Ortszeit [param o] für Streifen, Halbblatt und Logbuch; jedes „Öffnen“ liest ihren Versatz neu.
func ortszeit_setzen(o: Ortszeit) -> void:
	ortszeit = o
	_bild_werte.ortszeit = o


## Baut alle Teile und hängt Zeitraffer, Streifen, Halbblatt, Logbuch, Live-Region, Eingabe und Takt in dieser Reihenfolge
## als Kinder von [param host] an. [param kern] liefert Lesesicht, Ereignisstrom und Spielzeit, [param uhr] die Wanduhr der
## Zustandsmaschine, [param karte] die Karte, [param oberflaeche] die EO (verbunden über `zeitraffer_verbinden`; ihr
## `lauf_beginnt` kommt beim Verlassen von RUHE), [param quelle] der Abschnitt `logbuch`, [param plattform] der
## Ansage-Kanal, [param befund] die Nummern-Tabellen der Ereignisarten, [param gruendung] die Gründung (setzt die
## Übernahme zurück). Ohne gültige Werte oder zweiter Aufruf geschieht nichts.
func anhaengen(host: Node, kern: Kern, uhr: UhrPort, karte: Karte, oberflaeche: Oberflaeche, quelle: LogbuchQuelle,
		plattform: PlattformPort, befund: LadeBefund, gruendung: HostGruendung) -> void:
	if fehler_pfad != "" or zeitraffer != null or kern == null or karte == null:
		return
	_kern = kern
	_quelle = quelle
	var k: Kern = kern
	if _port == null:
		_port = kern.lesesicht_port()
	var port: LesesichtPort = _port
	if host.is_inside_tree():
		var sicht: Viewport = host.get_viewport()
		_bild_quelle = func() -> Vector2i: return Vector2i(sicht.get_visible_rect().size)
		sicht.size_changed.connect(bild_neu_lesen)
	else:
		_bild_quelle = func() -> Vector2i: return Vector2i(DisplayServer.window_get_size())
	var bild: Vector2i = _bild_quelle.call()
	_zustand = ZeitrafferZustand.new(port, uhr, _regeln)
	_lauf_uhr = LaufUhr.new(_regeln, Fehlerzaehler.new(), func() -> int: return Time.get_ticks_msec(),
			func() -> int: return k.spielzeit_s())
	_abnehmer = ZeitrafferAbnehmer.new(StromVerweis.new(kern), _zustand, _lauf_uhr, _regeln, Fehlerzaehler.new())
	_grenze = Besuchsgrenze.new(quelle, _zustand)
	zeitraffer = Zeitraffer.new()
	zeitraffer.name = &"Zeitraffer"
	host.add_child(zeitraffer)
	streifen = SZENE_STREIFEN.instantiate() as Logstreifen
	host.add_child(streifen)
	streifen.einrichten(_bild_werte, _regeln.punkt_abstand_dp)
	halbblatt = SZENE_HALBBLATT.instantiate() as RueckkehrHalbblatt
	host.add_child(halbblatt)
	halbblatt.einrichten(_bild_werte, _karte_werte, _regeln.blatt_hoehe_max, bild)
	logbuch = SZENE_LOGBUCH.instantiate() as LogbuchBlatt
	host.add_child(logbuch)
	logbuch.einrichten(_bild_werte, _karte_werte, bild, _regeln.blatt_hoehe_max)
	logbuch.visible = false
	var hat: Array[bool] = _liste_hat_eintraege
	zeitraffer.einrichten(port, _zustand, _abnehmer, _lauf_uhr, _grenze, streifen, halbblatt, karte, bild.y,
			Callable(), func() -> bool: return hat[0], logbuch)
	zeitraffer.bahn_quelle_setzen(func(snapshot: Snapshot, bezug: Variant) -> Array[PackedVector2Array]:
		return bahnen_zum_eingriff(snapshot, port.nachweis_lesen(snapshot) as NachweisLesesicht, karte.weltdaten(),
				int(bezug)))
	if oberflaeche != null:
		oberflaeche.zeitraffer_verbinden(zeitraffer)
		_lauf_beginnt = oberflaeche.lauf_beginnt
	_zustand.zustand_geaendert.connect(_bei_wechsel)
	# Live-Region des Lauf-Satzes (nur Desktop spricht über sie); unsichtbar gezeichnet, aber im Baum sichtbar.
	var live: Label = Label.new()
	live.name = &"ZeitrafferLiveRegion"
	live.self_modulate = Color(1, 1, 1, 0)
	live.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(live)
	eingabe = LaufEingabe.new()
	eingabe.name = &"LaufEingabe"
	host.add_child(eingabe)
	if oberflaeche != null:
		eingabe.einrichten(_zustand, plattform, oberflaeche.eingabe_sperre(), _eingabe_werte, live)
		eingabe.leiste_anbinden(oberflaeche.leiste())
	else:
		eingabe.einrichten(_zustand, plattform, EingabeSperre.new(), _eingabe_werte, live)
	eingabe.streifen_anbinden(streifen)
	eingabe.karte_anbinden(karte.tipp_im_lauf)
	eingabe.rand_anbinden(karte.kartenflaeche)
	var t0: Array[int] = _t0_s
	var ids: Dictionary = befund.regeln.ereignisart_ids() if befund != null and befund.regeln != null else {}
	var nummern: Dictionary = befund.regeln.kommandoart_nummern() if befund != null and befund.regeln != null else {}
	zeitraffer.zeichen_ids_setzen(ids)
	uebernahme = LogbuchUebernahme.new(quelle, LogbuchHaltung.new(quelle, _regeln), port, ids, nummern,
			func() -> int: return k.spielzeit_s(), func() -> int: return t0[0])
	# Der Abschnitt kommt vor dem Kern an; [method bild] setzt `t0` nach, sobald der Kern den Stand geladen hat.
	var t0_offen: Array[bool] = _t0_offen
	quelle.geladen.connect(func() -> void:
		t0[0] = k.spielzeit_s()
		t0_offen[0] = true)
	if gruendung != null:
		var u: LogbuchUebernahme = uebernahme
		gruendung.welt_angelegt.connect(func(_id: int, ergebnis: StringName) -> void:
			if ergebnis == &"ok":
				u.zuruecksetzen()
				t0[0] = k.spielzeit_s())
	takt = Takt.new(self)
	host.add_child(takt)


## Die Besuchsgrenze (Regel 18a) für die Entscheidungs-Oberfläche: `neu_ab_s` und `kasse_neu_ab`; `null` vor
## [method anhaengen].
func besuchsgrenze() -> Besuchsgrenze:
	return _grenze


## Übernahme ins Logbuch für ein Bild: die Zusammenfassungen aus dem Ring, danach die Zeilen „Beendet“ abgelehnter
## Ereignisse aus der Lesesicht [constant SICHT_EREIGNISSE] des [param snapshot] (Ereignisse Edge Case „Fracht lehnt
## ab“, ZR AC-24).
func logbuch_uebernehmen(snapshot: Snapshot) -> void:
	if uebernahme == null:
		return
	uebernahme.uebernehmen()
	uebernahme.abgelehnte_beenden(ereignisse_der_sicht(snapshot))


## Der Host ruft dies je Bild unmittelbar vor der Kern-Scheibe. Es hält Spielzeit und abgelieferte TEU des Stands fest, von
## dem ein „Öffnen“ in diesem Bild ausgeht (Regel 2, F1): Nach der Scheibe zeigt der Snapshot schon nachgeholte Zeit.
func vor_scheibe() -> void:
	if zeitraffer == null or _kern == null:
		return
	var status: KernStatus = _port.kern_status()
	if status.zustand == ZeitrafferZustand.KERN_LADEN:
		_vor_s = -1
		_teu_vor = -1
	else:
		_vor_s = _kern.spielzeit_s()
		if status.oeffnen_seit != _oeffnen_gesehen:
			ortszeit.auffrischen()
		# Ein Snapshot kostet Bildzeit: nur beim „Öffnen“ einen eigenen, sonst gilt der des vorigen Bilds.
		_teu_vor = abgeliefert_teu(_port.snapshot() if status.oeffnen_seit != _oeffnen_gesehen else _snapshot)
	_oeffnen_gesehen = status.oeffnen_seit
	_zustand.stand_vor_scheibe_setzen(_vor_s)


## Ein Bild: eigener Snapshot, Übernahme ins Logbuch, Inhalte (bei Änderung), [method Zeitraffer.bild_schritt],
## Stand des Streifens. Die Inhalte kommen vor dem Schritt, damit „hat Einträge“ beim Öffnen des Halbblatts stimmt.
func bild() -> void:
	if zeitraffer == null or _kern == null:
		return
	_snapshot = _port.snapshot()
	if _t0_offen[0] and _port.kern_status().zustand != ZeitrafferZustand.KERN_LADEN:
		_t0_offen[0] = false
		_t0_s[0] = _vor_s if _vor_s >= 0 else _snapshot.spielzeit_s
	logbuch_uebernehmen(_snapshot)
	_inhalte_setzen(_snapshot)
	zeitraffer.bild_schritt(_snapshot)
	match _zustand.zustand():
		_Z.LAUF, _Z.WARTEN:
			streifen.stand_von(_lauf_uhr)
			_teu_gezeigt = abgeliefert_teu(_snapshot)
		_Z.AUFHOLEN:
			streifen.aufholen_von(_abnehmer)


## Setzt die Quellen der Ergebniskarten der Nachweis-Fenster: [param fenster_max_s] (Klasse B; ≤ 0: kein Zusatz
## „Fenster 48 h“), [param texte] (`func(StringName) -> String`, Wörter aus `oberflaeche_texte.json`) und
## [param bausteine] (Kontingente, [method bausteine_aus]; null: keine). Ohne Aufruf bleiben die Vergleichswörter leer.
func fenster_quellen_setzen(fenster_max_s: int, texte: Callable,
		bausteine: ErgebniskarteDatenAusFenster.Bausteine = null) -> void:
	_fenster_max_s = fenster_max_s
	_texte = texte
	_bausteine = bausteine if bausteine != null else ErgebniskarteDatenAusFenster.Bausteine.new()
	_inhalt_schluessel = []


## Setzt die Quellen der Namen in den Zeilen beider Blätter und auf den Ergebniskarten ([HostZeitrafferNamen]):
## [param befund] (Weltdaten und `ki_name`), [param texte] (`func(StringName) -> String`) und [param grundsaetze_roh], den
## Text von `grundsaetze_blatt.json`. Nach [method aus_roh] aufrufen; ohne Regeldaten fehlen nur die Weltnamen.
func namen_quellen_setzen(befund: LadeBefund, texte: Callable, grundsaetze_roh: String) -> void:
	_namen = HostZeitrafferNamen.new(befund.regeln.welt if befund != null and befund.regeln != null else null,
			befund.ki_name if befund != null else "", texte, _bild_werte, GrundsaetzeBlatt.Werte.aus_text(grundsaetze_roh))
	_inhalt_schluessel = []


## Die Namensquelle aus [method namen_quellen_setzen], auch für die Ergebniskarten auf der Karte; `null` davor.
func namen() -> HostZeitrafferNamen:
	return _namen


## Abgelieferte TEU des Spielers gesamt laut Lesesicht [constant SICHT_FRACHT] im [param snapshot]; −1 ohne Snapshot oder
## ohne Sicht.
static func abgeliefert_teu(snapshot: Snapshot) -> int:
	var sicht: FrachtLesesicht = snapshot.sicht(SICHT_FRACHT) as FrachtLesesicht if snapshot != null else null
	return sicht.abgeliefert_gesamt(KommandoDienst.BESITZER_SPIELER) if sicht != null else -1


## In der Abwesenheit abgelieferte TEU (Fracht AC-63): Wert im [param snapshot] minus [param teu_t0], dem Wert beim
## geladenen Stand; −1, wenn einer der beiden fehlt.
static func abgeliefert_seit(snapshot: Snapshot, teu_t0: int) -> int:
	var jetzt: int = abgeliefert_teu(snapshot)
	if teu_t0 < 0 or jetzt < 0:
		return -1
	return maxi(0, jetzt - teu_t0)


## Ereignisse der Lesesicht [constant SICHT_EREIGNISSE] im [param snapshot]; leer ohne Snapshot oder ohne Sicht.
static func ereignisse_der_sicht(snapshot: Snapshot) -> Array[EreignisseLesesicht.EreignisSicht]:
	var sicht: EreignisseLesesicht = snapshot.sicht(SICHT_EREIGNISSE) as EreignisseLesesicht if snapshot != null else null
	if sicht == null:
		return [] as Array[EreignisseLesesicht.EreignisSicht]
	return sicht.ereignisse()


## Verteilt die Nachweis-Fenster [param fenster] (älteres zuerst) auf die Einträge der Blätter, je Ergebniskarte einer
## ([ErgebniskarteDatenAusFenster], ADR-0013-Nachtrag §4): `halbblatt` mit `{daten, rechnet, bezug}`, ein noch rechnendes Fenster
## als `{daten: null, rechnet: true}` an seinem Platz; `logbuch` mit `{daten, beginn_s, bezug}` nur für Fenster mit
## Ergebnissen. `bezug` ist in beiden die Eingriffs-ID der Zeile ([method bahnen_zum_eingriff]). `halbblatt` hält nur Fenster, die nach [param neu_ab_s] neu sind
## ([method LogbuchListe.fenster_neu]); `logbuch` hält alle und sagt es mit `neu` für den Filter „Neu“. Mit [param zeit_text] (`func(t_s: int) -> String`) trägt der erste
## Eintrag jedes Fensters `kopf` ([method ErgebniskarteDatenAusFenster.kopf]). [param bausteine] gehen an den Adapter.
## Ohne [param satz] beide leer.
static func fenster_eintraege(fenster: Array[NachweisLesesicht.FensterSicht], satz: NachweisSatz, skala_geld: int,
		fenster_max_s: int, texte: Callable, zeit_text: Callable = Callable(),
		bausteine: ErgebniskarteDatenAusFenster.Bausteine = null, neu_ab_s: int = -1) -> Dictionary:
	var hb: Array = []
	var lb: Array = []
	if satz != null:
		for f: NachweisLesesicht.FensterSicht in fenster:
			var kopf: String = ErgebniskarteDatenAusFenster.kopf(f, satz, zeit_text, texte)
			var neu: bool = LogbuchListe.fenster_neu(f, neu_ab_s)
			if ErgebniskarteDatenAusFenster.rechnet(f):
				var r: Dictionary = {"daten": null, "rechnet": true}
				if kopf != "":
					r["kopf"] = kopf
				hb.append(r)
				continue
			var erste: bool = true
			var karten: Array[Ergebniskarte.Daten] = ErgebniskarteDatenAusFenster.daten(f, satz, skala_geld,
					fenster_max_s, texte, bausteine)
			for i: int in karten.size():
				var d: Ergebniskarte.Daten = karten[i]
				# Je Zeile des Fensters eine Karte, in derselben Reihenfolge.
				var bezug: int = f.zeilen[i].eingriff_id
				var h: Dictionary = {"daten": d, "rechnet": false, "bezug": bezug}
				var l: Dictionary = {"daten": d, "beginn_s": f.beginn_s, "bezug": bezug, "neu": neu}
				if erste and kopf != "":
					h["kopf"] = kopf
					l["kopf"] = kopf
				erste = false
				if neu:
					hb.append(h)
				lb.append(l)
	return {"halbblatt": hb, "logbuch": lb}


## Bahn des Eingriffs [param eingriff_id] als Polylinien im Referenzraum der Karte (ZR AC-26; Nachweis, Game Feel „Liste →
## Karte“): die Route der Linie `ziel` der Zeile mit Kerbe in [param sicht], beim Grundsatz die Lage des Heimathafens, um
## den sein Bogen steht. Linien und Heimathafen kommen aus [param snapshot], die Geometrie aus [param welt]. Leer ohne
## Kerbe, ohne aktive Linie und ohne Sicht oder Weltdaten.
static func bahnen_zum_eingriff(snapshot: Snapshot, sicht: NachweisLesesicht, welt: KarteWeltdaten,
		eingriff_id: int) -> Array[PackedVector2Array]:
	var aus: Array[PackedVector2Array] = []
	if snapshot == null or sicht == null or welt == null:
		return aus
	for f: NachweisLesesicht.FensterSicht in sicht.fenster:
		for z: NachweisLesesicht.Zeile in f.zeilen:
			if z.eingriff_id != eingriff_id or not z.kerbe:
				continue
			if z.art == NachweisSatz.ART_GRUNDSATZ:
				var ich: IdentitaetLesesicht = snapshot.sicht(Karte.SICHT_IDENTITAET) as IdentitaetLesesicht
				var lage: Variant = welt.hafen_lage(ich.heimathafen) if ich != null else null
				if lage is Vector2:
					aus.append(PackedVector2Array([lage, lage]))
				continue
			var netz: LiniennetzLesesicht = snapshot.sicht(Karte.SICHT_LINIENNETZ) as LiniennetzLesesicht
			if netz == null:
				continue
			for ls: LiniennetzLesesicht.LinienSicht in netz.linien():
				if ls.quelle != z.ziel or ls.status != Linie.Status.AKTIV:
					continue
				var r: EbeneLinien.Route = EbeneLinien.Route.new()
				r.haefen = ls.haefen.duplicate()
				var punkte: PackedVector2Array = EbeneLinien.polylinie(r, welt.bogen, welt.hafen_lage)
				if punkte.size() >= 2:
					aus.append(punkte)
	return aus


## Setzt den Lesesicht-Port vor [method anhaengen] (der Host gibt die gemeinsame [BildLesesichtPort]-Hülle, ein
## Snapshot je Bild, ADR-0007 §1). Ohne Aufruf liest der Zeitraffer den Port des Kerns.
func lesesicht_setzen(port: LesesichtPort) -> void:
	_port = port


## Der Lesesicht-Port, über den der Zeitraffer liest; `null` vor [method anhaengen] ohne [method lesesicht_setzen].
func lesesicht() -> LesesichtPort:
	return _port


## Ersetzt die Quelle des Bildmaßes (dp; Standard: sichtbares Rechteck des Viewports). Für Tests.
func bild_quelle_setzen(quelle: Callable) -> void:
	_bild_quelle = quelle


## Liest das Bildmaß neu (am `size_changed` des Viewports): Halbblatt und Logbuch ordnen sich neu an, der Zeitraffer
## meldet die neue Bildhöhe für „Halbblatt zu“ an die Karte. Vor [method anhaengen] geschieht nichts.
func bild_neu_lesen() -> void:
	if zeitraffer == null or not _bild_quelle.is_valid():
		return
	var bild: Vector2i = _bild_quelle.call()
	halbblatt.einrichten(_bild_werte, _karte_werte, _regeln.blatt_hoehe_max, bild)
	logbuch.einrichten(_bild_werte, _karte_werte, bild, _regeln.blatt_hoehe_max)
	zeitraffer.bild_hoehe_setzen(bild.y)


## Bindet die Textgröße (EO Regel 25: Halbblatt und Logbuch) und „Bewegung reduzieren“ an die Geräte-Einstellungen der EO
## ([param geraete], Story 012, GDD Regel 7): Wert beim
## Aufruf und jede Änderung gehen an die Eingabe im Lauf, die ihn an Streifen und Zustandsmaschine weitergibt. Ohne Eingabe
## oder ohne Einstellungen geschieht nichts.
func geraete_anbinden(geraete: GeraeteEinstellungen) -> void:
	if eingabe == null or geraete == null:
		return
	for ziel: Callable in [eingabe.bewegung_reduziert_setzen, halbblatt.bewegung_reduziert_setzen,
			logbuch.bewegung_reduziert_setzen]:
		ziel.call(geraete.bewegung_reduziert())
		if not geraete.bewegung_geaendert.is_connected(ziel):
			geraete.bewegung_geaendert.connect(ziel)
	for ziel: Callable in [halbblatt.schrift_setzen, logbuch.schrift_setzen]:
		ziel.call(geraete.schrift_faktor_pm())
		if not geraete.schrift_geaendert.is_connected(ziel):
			geraete.schrift_geaendert.connect(ziel)


## Ersetzt das Ziel des Rufs „Lauf beginnt“ (Standard `Oberflaeche.lauf_beginnt`); Naht für Tests.
func lauf_beginnt_ziel_setzen(ziel: Callable) -> void:
	_lauf_beginnt = ziel


## Die Darstellungsmaschine; `null` vor [method anhaengen].
func zustand() -> ZeitrafferZustand:
	return _zustand


# Verlassen von RUHE in einen Lauf (LAUF, AUFHOLEN oder EINSETZEN, mit der EO abgestimmt): genau ein Ruf
# `lauf_beginnt`; Folgewechsel im Lauf lösen nichts aus. Beim Eintritt in LAUF aus RUHE bekommt der Streifen den Lauf.
# `t0` und Dauer kommen aus der Darstellungsmaschine: Bricht ein neues Öffnen einen Lauf ab, gilt dort das letzte
# `t_lauf` (AC-28), nicht die Spielzeit des Snapshots. Die TEU zählen dann ab dem zuletzt gezeigten Bild.
func _bei_wechsel(alt: ZeitrafferZustand.Zustand, neu: ZeitrafferZustand.Zustand) -> void:
	if neu == _Z.RUHE and (alt == _Z.LAUF or alt == _Z.WARTEN):
		_lauf_abgebrochen = true
		return
	if alt != _Z.RUHE or not (neu in [_Z.LAUF, _Z.AUFHOLEN, _Z.EINSETZEN]):
		return
	var t0: int = _zustand.geladen_s
	_abw_s = maxi(0, _zustand.abw_s)
	if _lauf_abgebrochen:
		_teu_t0 = _teu_gezeigt
	else:
		_teu_t0 = _teu_vor if _teu_vor >= 0 else abgeliefert_teu(_snapshot)
	_teu_gezeigt = _teu_t0
	_lauf_abgebrochen = false
	if neu == _Z.LAUF:
		# Der Lauf beginnt leer; die Zeichen (Ankünfte, Ereignisse, Stichtage) hängt Zeitraffer.bild_schritt je Bild
		# aus dem Ereignisstrom an (Zeitraffer.zeichen_ids_setzen in anhaengen). Nur die Klammern der beim Laden schon
		# aktiven Ereignisse kommen aus der Lesesicht, weil ihr Beginn nicht im Strom steht (ADR-0007 §3, Nachtrag 2026-12-22).
		streifen.lauf_setzen(t0, _abw_s, PackedInt64Array(), PackedInt64Array(), PackedInt64Array(),
				PackedInt64Array())
		streifen.zeichen_anhaengen(StreifenZeichenQuelle.offene_klammern(ereignisse_der_sicht(_snapshot), t0))
	_inhalt_schluessel = []
	if _lauf_beginnt.is_valid():
		_lauf_beginnt.call()


# Setzt Halbblatt und Logbuch neu, wenn sich Zeilen, Grenze, Kennzeichen, Fenster oder Namen geändert haben.
func _inhalte_setzen(snapshot: Snapshot) -> void:
	var grenze: int = LogbuchHaltung.grenze_s(_quelle, _t0_s[0])
	var liste: LogbuchListe = LogbuchListe.bauen(_quelle, _port, snapshot, grenze)
	var schluessel: Array = [_quelle.zeilen_anzahl(), grenze, _quelle.verworfen(), liste.verlauf.size(),
			liste.nachweis_alle.size(), _abw_s, abgeliefert_seit(snapshot, _teu_t0), ortszeit.versatz_s]
	# Ein Fenster wechselt von „wird gerechnet“ zu Karten, ohne dass sich die Zahl der Fenster ändert.
	for f: NachweisLesesicht.FensterSicht in liste.nachweis_alle:
		schluessel.append_array([f.beginn_s, f.zustand, f.ergebnisse_da, f.zeilen.size()])
	schluessel.append_array(HostZeitrafferNamen.stand(snapshot))
	_liste_hat_eintraege[0] = not liste.verlauf.is_empty() or not liste.nachweis_fenster.is_empty()
	if schluessel == _inhalt_schluessel:
		return
	_inhalt_schluessel = schluessel
	var werte: ZeitrafferBildWerte = _bild_werte
	var namen: Callable = _namen.zeilen_namen(snapshot) if _namen != null else Callable()
	var text: Callable = func(z: LogbuchQuelle.Zeile) -> String: return LogbuchBlatt.zeilen_text(werte, z, namen)
	_bausteine.namen = _namen.karten_namen(snapshot) if _namen != null else Callable()
	_bausteine.linien_takt_s = linien_takt_leser(snapshot)
	var karten: Dictionary = fenster_eintraege(liste.nachweis_alle, _satz, liste.nachweis_skala_geld, _fenster_max_s,
			_texte, werte.zeit_text, _bausteine, grenze)
	halbblatt.inhalt_setzen(grenze, _abw_s, karten["halbblatt"], liste.verlauf, text, abgeliefert_seit(snapshot, _teu_t0))
	var alle: LogbuchListe = LogbuchListe.bauen(_quelle, _port, snapshot, -1)
	logbuch.inhalt_setzen(alle.verlauf, karten["logbuch"], grenze, snapshot.spielzeit_s, namen)
