## Wurzelknoten der Hauptszene und Besitzer der Hauptschleife (ADR-0003 §2).
##
## Der Host ruft in [method _process] genau einmal [method Kern.bild] auf und ist der einzige Knoten,
## der das tut. Seine [member Node.process_priority] liegt unter der jedes Darstellungsknotens, damit
## die Kern-Scheibe eines Bildes vor der Darstellung läuft und diese den Snapshot dieses Bildes liest.
## `application/run/low_processor_mode=true` steht dauerhaft in `project.godot`.
##
## Schleifenreihenfolge (ADR-0003, Diagramm): Takt messen, Budget, [code]Kern.bild()[/code]. Die Schritte
## Sichtbarkeit und Lücke, Drossel-Fenster, Fristen und Leerlauf ergänzen die Stories 012 bis 017 an
## den mit "Platz für Story" markierten Stellen.
##
## Verdrahtung von Kern, Ports und Spielstand ist Story 009: [method starten] baut sie aus [Eingaben]
## und ruft [method verdrahten]. Bis dahin tut [method _process] nichts. Die Meldung bei einem Verstoß
## in Klasse A ist Datenlieferung ([constant MELDUNG_DATEN_BESCHAEDIGT]); den Bildschirm dazu baut
## das Einstieg-Epic (`design/ux/einstieg.md`).
class_name Host
extends Node

## Priorität des Hosts. Darstellungsknoten behalten die Standardpriorität 0 oder höher.
const HOST_PRIORITAET: int = -1000

## Wörtliche Meldung bei einem Verstoß der Klasse A (Weltdaten GDD, ADR-0004 Abschnitt 5).
const MELDUNG_DATEN_BESCHAEDIGT: String = "Spieldaten beschädigt. Dein Spielstand ist unberührt. Hilft neu laden nicht, behebt es ein Update."
## Fehlerart: Regeldaten mit Verstoß in Klasse A.
const FEHLER_DATEN: StringName = &"daten_beschaedigt"
## Fehlerart: Feature-Tags `testbau` und `messbau` zugleich (Programmfehler).
const FEHLER_TAGS: StringName = &"tags_widerspruch"
## Fehlerart: Werte des Scheibenbudgets fehlen oder sind ungültig.
const FEHLER_SCHEIBEN: StringName = &"scheiben_werte"
const TAG_TESTBAU: StringName = &"testbau"
const TAG_MESSBAU: StringName = &"messbau"
## Feature-Tag des Web-Builds; er wählt den [IdbAdapter].
const TAG_WEB: StringName = &"web"
## Fehlerart: Eine Anmeldung beim Spielstand ist gescheitert (anderer Schlüssel oder zweite Quelle).
const FEHLER_ANMELDUNG: StringName = &"anmeldung_gescheitert"
## Fehlerart: Der Nachweis wurde ein zweites Mal angemeldet (Programmfehler).
const FEHLER_NACHWEIS: StringName = &"nachweis_doppelt"


## Quellen der Verdrahtung. Alles Außenwelt kommt als Text oder Callable herein, damit der Test es ersetzt.
class Eingaben extends RefCounted:
	## Texte der Regeldaten-Dateien (Klasse A, Vorgaben und Stellschrauben der Klasse B, Darstellung).
	var regeldaten_roh: String = ""
	var vorgaben_roh: String = ""
	var stellschrauben_roh: String = ""
	var darstellung_roh: String = ""
	var hausfarben_roh: String = ""
	## Klasse-B-Werte des Scheibenbudgets. Eine Quelle in `LadeBefund` gibt es noch nicht (offen).
	var scheiben_werte: HostScheiben.Werte = null
	## Speicher für den Kern; der Spielstand-Adapter folgt in Story 010.
	var speicher: SpeicherPort = null
	## Zeitquelle der [HostUhr] in Sekunden (float); ungültig heißt Systemzeit.
	var uhr_quelle: Callable = Callable()
	## Zeitquelle der [HostScheiben] in Mikrosekunden; ungültig heißt Systemuhr.
	var scheiben_zeit: Callable = Callable()
	## `func(name: StringName) -> bool`; ungültig heißt `OS.has_feature`.
	var tag_quelle: Callable = Callable()
	## Baut den Kern mit den Parametern von `Kern._init`; ungültig heißt `Kern.new`.
	var kern_fabrik: Callable = Callable()
	## Baut den Spielstand (`func() -> Spielstand`); ungültig heißt `Spielstand.new`.
	var spielstand_fabrik: Callable = Callable()
	## Quelle des Eigenabschnitts `einstieg`; `null` meldet nichts an.
	var einstieg_quelle: EigenabschnittQuelle = null
	## Quelle des Eigenabschnitts `logbuch` (Zeitraffer, Rückkehr, Logbuch); nur im Web-Build angemeldet.
	var logbuch_quelle: EigenabschnittQuelle = null
	## Quelle des Eigenabschnitts `messung` (Test-Messung); `null` meldet nichts an.
	var messung_quelle: EigenabschnittQuelle = null
	## Der Nachweis; der Host meldet ihn vor dem Laden genau einmal beim Kern an. `null` meldet nichts an.
	var nachweis: NachweisPort = null
	## `func(v: Verstoss) -> void` für das Entwicklerprotokoll des Laders (Stufe 5/6, Prüfung 7);
	## ungültig heißt `push_warning`.
	var protokoll_senke: Callable = Callable()
	## Klasse-B-Werte der Drosselung. `null` lässt die Drosselung aus (Datei unter `assets/data/` fehlt noch).
	var drossel_werte: Drosselung.Werte = null
	## Seam-Objekt der Karte (`KarteSeams`) für die [MessbauSteuerung]; `null` heißt: keine Steuerung,
	## auch bei gesetztem Tag `messbau` (das Epic Karte liefert die Klasse noch nicht).
	var karte_seams: RefCounted = null


## Ergebnis von [method Host.starten]. `fehler` ist leer, wenn der Start gelang.
class Ergebnis extends RefCounted:
	var fehler: StringName = &""
	## Meldung für den Spieler (nur bei [constant FEHLER_DATEN]).
	var meldung: String = ""
	## Erster Verstoß der Klasse A mit Art und Kennung für das Protokoll.
	var verstoss: Verstoss = null
	## Befund des Laders; `null` vor dem ersten Start.
	var befund: LadeBefund = null
	## Darstellung samt Hausfarben (nur bei gültigen Regeldaten).
	var darstellung: Darstellung = null
	## Uhr des Hosts, dieselbe Instanz wie im Kern.
	var uhr: HostUhr = null
	## Scheibenbudget, dieselbe Instanz wie im Kern.
	var scheiben: HostScheiben = null
	## Einstellungen, mit denen der Kern gebaut wurde.
	var einstellungen: KernEinstellungen = null
	## Gebauter Kern; `null`, wenn der Start scheiterte.
	var kern: Kern = null
	## Gebauter Spielstand; `null`, wenn der Start scheiterte.
	var spielstand: Spielstand = null
	## Speicher-Adapter des Spielstands: [IdbAdapter] im Web-Build, sonst [FakeAdapter].
	var adapter: SpeicherAdapter = null
	## Klasse-B-Regeln von Brennpunkte und Maßnahmen (dieselbe Instanz wie in `befund`); `null`, wenn
	## kein Text der Klasse B vorlag. Die Fachsysteme erhalten sie per Konstruktor, sobald der Kern sie
	## durchreicht (Bahn K).
	var brennpunkte_regeln: BrennpunkteRegeln = null
	## Regeln von Ereignisse (dieselbe Instanz wie in `befund`); `null`, wenn der Abschnitt fehlt.
	var ereignis_regeln: EreignisRegeln = null
	## Meldungen des Laders, die den Start nicht blockieren (dieselbe Liste wie in `befund`).
	var protokoll: Array[Verstoss] = []
	## Drosselung, falls [member Eingaben.drossel_werte] gesetzt war; sonst `null`.
	var drosselung: Drosselung = null
	## Der Nachweis wurde angemeldet.
	var nachweis_angemeldet: bool = false
	## `laden_starten` lief für diesen Start.
	var laden_gestartet: bool = false
	## Steuerung des Messbaus: genau eine bei gesetztem Tag `messbau` und gelieferten Seams, sonst `null`.
	var messbau_steuerung: MessbauSteuerung = null


var _kern: Kern
var _startmeldung: String = ""
var _scheiben: HostScheiben
## Zeitstempel der vorigen Iteration in Mikrosekunden; -1 bis zur ersten Iteration.
var _letzter_takt_us: int = -1
## Sichtbarkeit des Tabs; `true` bis zur ersten Meldung (Story 013 meldet).
var _sichtbar: bool = true


## Setzt [member Node.process_priority] auf [constant HOST_PRIORITAET].
func _init() -> void:
	process_priority = HOST_PRIORITAET


## Übergibt Kern und Scheiben. [param kern] und [param scheiben] dürfen nicht `null` sein; die
## Scheiben sind dieselbe Instanz, die der Kern als [ScheibenPort] erhielt.
func verdrahten(kern: Kern, scheiben: HostScheiben) -> void:
	assert(kern != null and scheiben != null, "Host braucht Kern und HostScheiben")
	_kern = kern
	_scheiben = scheiben
	_letzter_takt_us = -1


## Baut Regeldaten, Uhr, Scheiben, Einstellungen, Kern und Spielstand in der Reihenfolge von ADR-0003 §2
## und verdrahtet sie. Verletzen die Regeldaten Klasse A, entsteht kein Kern, kein Spielstand und der
## Speicher bleibt unberührt; [method startmeldung] nennt dann den Wortlaut. Melden die Tags `testbau` und
## `messbau` zugleich, scheitert der Start. Der Host übergibt `testbau` immer als `false`.
func starten(eingaben: Eingaben) -> Ergebnis:
	var e: Ergebnis = Ergebnis.new()
	_startmeldung = ""
	e.befund = RegeldatenLader.new().laden(eingaben.regeldaten_roh, eingaben.vorgaben_roh,
			eingaben.stellschrauben_roh, eingaben.darstellung_roh)
	if not e.befund.ist_gueltig():
		e.fehler = FEHLER_DATEN
		e.verstoss = e.befund.verstoss_a
		e.meldung = MELDUNG_DATEN_BESCHAEDIGT
		_startmeldung = e.meldung
		return e
	e.darstellung = Darstellung.aus_text(eingaben.darstellung_roh, e.befund.regeln.welt, eingaben.hausfarben_roh)
	var tag: Callable = eingaben.tag_quelle if eingaben.tag_quelle.is_valid() else _feature_tag
	var testbau_tag: bool = tag.call(TAG_TESTBAU)
	var messbau_tag: bool = tag.call(TAG_MESSBAU)
	if testbau_tag and messbau_tag:
		e.fehler = FEHLER_TAGS
		return e
	if eingaben.scheiben_werte == null:
		e.fehler = FEHLER_SCHEIBEN
		return e
	e.uhr = HostUhr.new(eingaben.uhr_quelle)
	e.scheiben = HostScheiben.new(eingaben.scheiben_werte, eingaben.scheiben_zeit)
	e.einstellungen = KernEinstellungen.new()
	e.einstellungen.testbau = false
	e.einstellungen.messbau = messbau_tag
	var fabrik: Callable = eingaben.kern_fabrik if eingaben.kern_fabrik.is_valid() else _kern_neu
	e.kern = fabrik.call(e.uhr, e.scheiben, eingaben.speicher, e.befund.regeln,
			e.darstellung.hausfarben(), e.einstellungen)
	if messbau_tag and eingaben.karte_seams != null:
		e.messbau_steuerung = MessbauSteuerung.new(eingaben.karte_seams)
	_befunde_verteilen(e, eingaben)
	e.spielstand = eingaben.spielstand_fabrik.call() if eingaben.spielstand_fabrik.is_valid() else Spielstand.new()
	e.adapter = IdbAdapter.new() if tag.call(TAG_WEB) else FakeAdapter.new()
	_anmelden(e, eingaben, tag.call(TAG_WEB))
	verdrahten(e.kern, e.scheiben)
	return e


## Meldet [param nachweis] beim Kern an, genau einmal je Start. Ein zweiter Versuch ist ein
## Programmfehler: Er erreicht den Kern nicht, setzt [constant FEHLER_NACHWEIS] und liefert `false`;
## [method laden_beginnen] startet dann nicht.
func nachweis_anmelden(e: Ergebnis, nachweis: NachweisPort) -> bool:
	if e.kern == null or e.nachweis_angemeldet:
		e.fehler = FEHLER_NACHWEIS
		return false
	e.nachweis_angemeldet = true
	e.kern.nachweis_anmelden(nachweis)
	return true


## Ruft `Kern.laden_starten` höchstens einmal je Start und nur, wenn der Start gelang (keine Anmeldefehler,
## kein doppelter Nachweis). Die Anmeldungen liegen bereits in [method starten] davor.
## Liefert `true`, wenn der Kern das Laden begann.
func laden_beginnen(e: Ergebnis, stand_quelle: Callable) -> bool:
	if e.kern == null or e.fehler != &"" or e.laden_gestartet:
		return false
	e.laden_gestartet = true
	return e.kern.laden_starten(stand_quelle)


## Baut den Platzschreiber des Spielstands über dem Adapter des Starts und derselben [HostUhr], die der
## Kern erhielt (ADR-0003 §2, Uhrweg I1). Aufruf nach dem Laden, wenn Generation und Sicherungsnummern bekannt sind.
func platz_schreiber_bauen(e: Ergebnis, platz_frist_ms: int, generation: int, nummer_a: int,
		nummer_b: int) -> PlatzSchreiber:
	return e.spielstand.platz_schreiber_bauen(e.adapter, e.uhr, platz_frist_ms, generation, nummer_a, nummer_b)


## Reicht jede Meldung des Entwicklerprotokolls an [param senke] (`func(v: Verstoss) -> void`).
static func protokoll_weiterreichen(protokoll: Array[Verstoss], senke: Callable) -> void:
	for v: Verstoss in protokoll:
		senke.call(v)


## Meldung des letzten Starts; leer, wenn er gelang. Der Einstieg zeigt sie an (offen, Einstieg-Epic).
func startmeldung() -> String:
	return _startmeldung


## Meldet Zusatzkosten in Mikrosekunden für das nächste Bild (ADR-0003 §4; Darstellung, ADR-0007).
## Die Meldung greift im nächsten [method Kern.bild]. Der Host schließt sein Bild gleich nach
## [code]Kern.bild()[/code] ab; die Darstellung läuft danach und meldet damit für das Bild danach.
## Vor [method verdrahten] geht die Meldung verloren.
func bildkosten_anmelden(us: int) -> void:
	if _scheiben != null:
		_scheiben.bildkosten_anmelden(us)


## Meldet, ob das nächste Bild zeichnet ([code]true[/code]: `render_us`, sonst `render_leer_us`).
## Gilt wie [method bildkosten_anmelden] für das nächste Bild.
func zeichnen_angekuendigt(ja: bool) -> void:
	if _scheiben != null:
		_scheiben.zeichnen_angekuendigt(ja)


## Liefert `true`, solange der Tab sichtbar ist, und vor der ersten Meldung. Die Darstellung liest
## damit, ob sie zeichnen darf (ADR-0003, Key Interfaces).
func ist_sichtbar() -> bool:
	return _sichtbar


## Setzt den Sichtbarkeitszustand für [method ist_sichtbar]. Aufrufer ist die Sichtbarkeits-Erkennung
## des Hosts (Story 013); sie ruft getrennt `Kern.sichtbarkeit_setzen`.
func sichtbarkeit_melden(sichtbar: bool) -> void:
	_sichtbar = sichtbar


func _process(_delta: float) -> void:
	if _kern == null or _scheiben == null:
		return
	_takt_messen()
	# Platz für Story 013 bis 015: Sichtbarkeit und Lücke; Story 016 und 017: Drossel-Fenster.
	_kern_scheibe()
	# Platz für Story 014: Fristen; Story 012: arbeit_offen und Engine.max_fps.


## Meldet den Abstand zur vorigen Iteration an [HostScheiben]; das stößt dort die Auswertung der
## Überzugsregel alle 60 Abstände an. Die erste Iteration meldet nichts.
func _takt_messen() -> void:
	var jetzt_us: int = _scheiben.messen_us()
	if _letzter_takt_us >= 0:
		_scheiben.abstand_melden(jetzt_us - _letzter_takt_us)
	_letzter_takt_us = jetzt_us


## Genau ein [method Kern.bild] je Iteration, danach endet das Bild für die Scheiben.
func _kern_scheibe() -> void:
	_kern.bild()
	_scheiben.bild_abschliessen()


## Legt die Klasse-B-Befunde des Laders ins Ergebnis, reicht das Entwicklerprotokoll an die Senke und
## verbindet die Drosselung, wenn Werte vorliegen.
func _befunde_verteilen(e: Ergebnis, eingaben: Eingaben) -> void:
	e.brennpunkte_regeln = e.befund.brennpunkte_regeln
	e.ereignis_regeln = e.befund.ereignis_regeln
	e.protokoll = e.befund.protokoll
	var senke: Callable = eingaben.protokoll_senke if eingaben.protokoll_senke.is_valid() else _protokoll_warnen
	protokoll_weiterreichen(e.protokoll, senke)
	if eingaben.drossel_werte != null:
		e.drosselung = Drosselung.new(eingaben.drossel_werte)
		e.scheiben.drosselung_setzen(e.drosselung)


## Meldet die Quellen und den Nachweis vor dem Laden an. Anmeldefehler des Spielstands lassen den Start scheitern.
func _anmelden(e: Ergebnis, eingaben: Eingaben, web: bool) -> void:
	var quellen: Array[EigenabschnittQuelle] = [eingaben.einstieg_quelle]
	if web:
		quellen.append(eingaben.logbuch_quelle)
	quellen.append(eingaben.messung_quelle)
	for quelle: EigenabschnittQuelle in quellen:
		if quelle != null:
			e.spielstand.eigenabschnitt_anmelden(quelle)
	if eingaben.nachweis != null:
		nachweis_anmelden(e, eingaben.nachweis)
	if not e.spielstand.anmeldefehler().is_empty():
		e.fehler = FEHLER_ANMELDUNG


func _protokoll_warnen(v: Verstoss) -> void:
	push_warning("Regeldaten Stufe %d %s %s" % [v.stufe, v.art, v.kennung])


func _feature_tag(name: StringName) -> bool:
	return OS.has_feature(name)


func _kern_neu(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
		hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
	return Kern.new(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)
