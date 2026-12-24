## Ablauf der Gründung einer neuen Welt im Kern (GDD States and Transitions, Regel 26 letzter Satz;
## ADR-0001 Entscheidung 7; Story 042).
##
## Der Host ruft [method welt_gruenden] mit den Angaben der [Gruendung] (Seed vom Host, in Tests aus
## der Fixture). Danach: alte Welt verwerfen, Zustand Laden mit Grund [constant GRUND_GRUENDUNG],
## Spielerkommandos lehnt der Zustand mit [code]nicht_live[/code] ab, [method Fachsystem.startzustand_anlegen]
## in Systemordnung (identitaet zuerst), danach [method Fachsystem.nach_laden_ableiten], dann
## [method SpeicherPort.welt_anlegen]. Der Startzustand entsteht ohne Eintrag im Kommando-Log.
##
## Die Welt entsteht um [member Gruendung.vorlauf_s] vor der Uhr (Story 079, ADR-0001 Nachtrag 2026-12-24).
##
## Antwort des Speichers: [code]ok[/code] geht über Nachholen bis Gründungssekunde plus Vorlauf nach Live, ohne Vorlauf mit
## 0 Scheiben; die Dauer des Schreibens zählt nicht zum Vorlauf;
## [code]nicht_verfuegbar[/code] ebenso, aber ohne Sicherung ([method ohne_sicherung]; das Journal
## lehnt Spielerkommandos dann mit [code]nicht_gesichert[/code] ab); [code]gescheitert[/code] und
## [code]woanders_geoeffnet[/code] lassen den Kern in Laden mit leeren Lesesichten und sperren
## weitere Gründungen bis [method neu_geladen].
##
## Die Teile des Kerns (Warteschlange, Log, Besitz, Zufall, Fehlerzähler) hält nicht dieser Ablauf;
## [param verwerfen] setzt sie zurück (VORLÄUFIG, bis die Zusammenführung des Kerns sie bündelt).
class_name GruendungAblauf
extends RefCounted

## Grund in [member KernStatus.grund] während der Gründung.
const GRUND_GRUENDUNG: StringName = &"gruendung"
## Grund nach gescheiterter Gründung.
const GRUND_GESCHEITERT: StringName = &"gruendung_gescheitert"
## Grund, wenn ein anderer Tab die Welt geöffnet hat.
const GRUND_WOANDERS: StringName = &"woanders_geoeffnet"

## Die Gründung ist beendet; [param ergebnis] ist die Antwort des Speichers.
signal abgeschlossen(ergebnis: StringName)

var _speicher: SpeicherPort
var _zustand: KernZustand
var _status: KernStatus
var _systeme: Array[Fachsystem]
var _nachweis: NachweisPort
var _nachholen: Nachholen
var _spielzeit: Spielzeit
var _uhr: UhrPort
var _regeln: Regeldaten
var _verwerfen: Callable
var _lesesichten: LesesichtRegister = null
var _offen: bool = false
var _gesperrt: bool = false
var _ohne_sicherung: bool = false
var _welt_seed: int = 0
var _vorlauf_s: int = 0
var _im_aufruf: bool = false
var _vorab: Array[StringName] = []
var _vor_nachholen: Callable = Callable()
var _kern_werte: Callable = Callable()
var _einreihen: Callable = Callable()
var _welt_besitz: Callable = Callable()
var _welt_fehler: Callable = Callable()


## [param systeme] in Systemordnung. [param verwerfen] ist [code]func(start_s: int) -> void[/code]
## und setzt Warteschlange, Log, Besitz, Zufall, Fehlerzähler und [param spielzeit] auf Anfang.
## [param regeln] darf null sein (dann bleibt die Regeldaten-Version des Kopfes 0).
func _init(speicher: SpeicherPort, zustand: KernZustand, status: KernStatus,
		systeme: Array[Fachsystem], nachweis: NachweisPort, nachholen: Nachholen,
		spielzeit: Spielzeit, uhr: UhrPort, regeln: Regeldaten, verwerfen: Callable,
		lesesichten: LesesichtRegister = null) -> void:
	_speicher = speicher
	_zustand = zustand
	_status = status
	_systeme = systeme
	_nachweis = nachweis
	_nachholen = nachholen
	_spielzeit = spielzeit
	_uhr = uhr
	_regeln = regeln
	_verwerfen = verwerfen
	_lesesichten = lesesichten if lesesichten != null else KernLesesichten.new(spielzeit, systeme)
	_speicher.welt_angelegt.connect(_auf_welt_angelegt)


## Gründet eine neue Welt aus [param gruendung]. Liefert die Auftrags-ID des Speichers oder -1,
## wenn schon eine Gründung läuft oder eine gescheitert ist (dann ändert sich nichts).
func welt_gruenden(gruendung: Gruendung) -> int:
	if _offen or _gesperrt:
		return -1
	_offen = true
	_ohne_sicherung = false
	_welt_seed = gruendung.welt_seed
	_alte_welt_verwerfen(gruendung)
	if _welt_besitz.is_valid() and _welt_fehler.is_valid():
		gruendung.binden(_welt_besitz.call() as Besitz, _welt_fehler.call() as FehlerPort)
	_startzustand_anlegen(gruendung)
	gruendung.loesen()
	if _einreihen.is_valid():
		_einreihen.call()
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = _spielzeit.sekunden()
	kopf.gruendungszeit_s = kopf.spielzeit_s
	if _regeln != null:
		kopf.regeldaten_version = _regeln.version()
	return _platz_anlegen(_abschnitte_sammeln(), kopf)


# Alte Welt verwerfen; der Zustand geht nach Laden (Grund Gründung). Die neue Welt beginnt um den Vorlauf vor der Uhr; der
# wirksame Wert geht in die Gründung zurück, bevor ein Hook sie liest.
func _alte_welt_verwerfen(gruendung: Gruendung) -> void:
	if _nachweis != null:
		_nachweis.zuruecksetzen(null)
	var uhr_s: int = _uhr.jetzt_s()
	var gueltig: bool = Spielzeit.ist_gueltig(uhr_s)
	_vorlauf_s = gruendung.vorlauf_s if gueltig and gruendung.vorlauf_s >= 0 and gruendung.vorlauf_s <= uhr_s else 0
	gruendung.vorlauf_s = _vorlauf_s
	_verwerfen.call(uhr_s - _vorlauf_s if gueltig else 0)
	# Eine Gründung gilt als neuer Kern: Sie verlässt auch „Sichern hängt“ (Story 051, AC-6).
	_zustand.zur_gruendung()
	_status.grund = GRUND_GRUENDUNG


# Startzustand der Fachsysteme in Systemordnung, danach das Ableiten.
func _startzustand_anlegen(gruendung: Gruendung) -> void:
	for system: Fachsystem in _systeme:
		system.startzustand_anlegen(gruendung, _lesesichten)
	for system: Fachsystem in _systeme:
		system.nach_laden_ableiten(_lesesichten)


# Die Abschnitte des ersten Platzes: `kern` (wenn gebunden) und je ein Abschnitt je Fachsystem.
func _abschnitte_sammeln() -> Dictionary:
	var abschnitte: Dictionary = {}
	if _kern_werte.is_valid():
		abschnitte[String(KernAbschnitt.SCHLUESSEL)] = _kern_werte.call()
	for system: Fachsystem in _systeme:
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = system.schluessel()
		schreiber.version = system.version()
		system.abschnitt_schreiben(schreiber)
		abschnitte[String(schreiber.schluessel)] = schreiber.werte()
	return abschnitte


# Übergibt den Platz dem Speicher und wertet eine Antwort aus, die schon im Aufruf kam.
func _platz_anlegen(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
	_vorab.clear()
	_im_aufruf = true
	var id: int = _speicher.welt_anlegen(abschnitte, kopf)
	_im_aufruf = false
	if id < 0:
		_beenden(&"gescheitert")
		return -1
	if not _vorab.is_empty():
		var antwort: StringName = _vorab[0]
		_vorab.clear()
		_beenden(antwort)
	return id


## Bindet zwei Hilfen des Kerns (Story 054). [param vor_nachholen] ist [code]func() -> void[/code] und bemisst
## den Ereignisstrom, bevor das Nachholen nach der Gründung startet (AC-B18). [param kern_werte] ist
## [code]func() -> Array[/code] und liefert die Werte des Abschnitts `kern` (Version [constant KernAbschnitt.VERSION])
## mit Welt-Seed und Zufallszustand der neuen Welt für den ersten Platz (AC-B13). Beide dürfen leer bleiben.
func kern_hilfen_setzen(vor_nachholen: Callable, kern_werte: Callable) -> void:
	_vor_nachholen = vor_nachholen
	_kern_werte = kern_werte


## Bindet die Quellen für [method Gruendung.stammobjekt_vergeben] (Story 056): [param besitz] ist
## [code]func() -> Besitz[/code], [param fehler] ist [code]func() -> FehlerPort[/code]; beide liefern die Teile
## der neuen Welt und werden nach dem Verwerfen der alten Welt gerufen.
func welt_bindung_setzen(besitz: Callable, fehler: Callable) -> void:
	_welt_besitz = besitz
	_welt_fehler = fehler


## Bindet das Einreihen der geplanten Ereignisse ([code]func() -> void[/code]); es läuft nur bei der Gründung,
## nach dem Startzustand und vor dem ersten Platz, nie beim Laden (fracht/026 AC-B2).
func einreihen_setzen(einreihen: Callable) -> void:
	_einreihen = einreihen


## Tauscht das [Nachholen] aus, wenn der Kern seine Teile beim Verwerfen neu baut (Story 051).
func nachholen_setzen(nachholen: Nachholen) -> void:
	_nachholen = nachholen


## true, solange eine Gründung läuft.
func laeuft() -> bool:
	return _offen


## true, wenn die Gründung ohne Speicher nach Live ging (Antwort [code]nicht_verfuegbar[/code]).
func ohne_sicherung() -> bool:
	return _ohne_sicherung


## Der Welt-Seed der letzten Gründung; 0 vor der ersten.
func welt_seed() -> int:
	return _welt_seed


## Der wirksame Vorlauf der letzten Gründung in Sekunden; 0 vor der ersten und ohne Vorlauf.
func vorlauf_s() -> int:
	return _vorlauf_s


## Das Register des Verlaufs (ADR-0005 §3): immer dieselbe Instanz, auch nach einer gescheiterten oder
## wiederholten Gründung. Es liest nach dem Verwerfen die neuen Zustände derselben Module.
func lesesichten() -> LesesichtRegister:
	return _lesesichten


## Meldet das Ladeergebnis: Bei L11 `woanders_geoeffnet` sperrt es jede Gründung bis [method neu_geladen]
## (Story 045, AC-1). Jeder andere Code ändert nichts. Der Kern ruft das nach dem Laden.
func laden_ausgewertet(ergebnis: LadeErgebnis) -> void:
	if ergebnis != null and ergebnis.code == &"L11":
		_gesperrt = true


## Hebt die Sperre nach gescheiterter Gründung auf (Neuladen).
func neu_geladen() -> void:
	_gesperrt = false


func _auf_welt_angelegt(_auftrag_id: int, ergebnis: StringName) -> void:
	if not _offen:
		return
	if _im_aufruf:
		_vorab.append(ergebnis)
		return
	_beenden(ergebnis)


func _beenden(ergebnis: StringName) -> void:
	_offen = false
	if ergebnis == &"ok" or ergebnis == &"nicht_verfuegbar":
		_ohne_sicherung = ergebnis == &"nicht_verfuegbar"
		_status.grund = &""
		_zustand.geladen()
		if _vor_nachholen.is_valid():
			_vor_nachholen.call()
		# Ziel ist die Bestätigung, nicht die Uhr nach dem Schreiben. Ohne Vorlauf: 0 Scheiben, der Zustand geht sofort nach Live.
		_nachholen.starten(_spielzeit.sekunden() + _vorlauf_s)
	else:
		_gesperrt = true
		# Kein halber Startzustand hinter den Lesesichten (ADR-0001 Entscheidung 7).
		for system: Fachsystem in _systeme:
			system.startzustand_verwerfen()
		_status.grund = GRUND_WOANDERS if ergebnis == &"woanders_geoeffnet" else GRUND_GESCHEITERT
	abgeschlossen.emit(ergebnis)
