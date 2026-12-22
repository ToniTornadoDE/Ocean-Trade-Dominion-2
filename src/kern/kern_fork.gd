## Fork des Kerns: unabhängige tiefe Kopie des Zustands (GDD Regel 25, ADR-0001 Entscheidung 4).
##
## Der Fork hat eigene Fachsystem-Kopien, Warteschlange, Spielzeit, Fehlerzähler E, Besitz-Zähler,
## Zufallszustand, [KommandoLog], [KommandoPort]- und [LesesichtPort]-Instanz und ein eigenes
## [LesesichtRegister]. Er kennt weder Journal, Speicher, Ereignisstrom noch [NachweisPort]; sein Log
## wird nie gespeichert. Kommandos tragen die Art als Namen (K1). Abgeleitete unveränderliche
## Objekte teilt der Fork als Referenz (er ruft [method Fachsystem.nach_laden_ableiten]).
##
## Ersatz-Seed: [method ziehen] nimmt den Ersatz-Seed statt des Welt-Seeds, wenn einer gesetzt ist.
## [method prognose_seed] leitet ihn als reine Funktion ab.
##
## VORLÄUFIG: [Kern] hält Warteschlange, Log, Besitz und Zufallszustand noch nicht; der Fork entsteht
## deshalb aus einem [Verlauf]. [code]Kern.fork[/code] ruft [method erzeugen], sobald der Kern diese
## Teile hält.
class_name KernFork
extends RefCounted

## Reservierte Ereignisart für den Ersatz-Seed der Prognose (GDD Regel 25). Kein System meldet sie an.
const ART_PROGNOSE_SEED: int = 65535
## Wert von [code]seed_ersatz[/code], der "kein Ersatz-Seed" heißt.
const KEIN_ERSATZ: int = 0
## Art des Fehlers, den der Fork meldet, wenn eine Kopie ihre APIs nicht bekommt (Schlüssel: Index des Systems).
const FEHLER_VERDRAHTUNG_FEHLT: StringName = &"fork_verdrahtung_fehlt"


## Die Teile eines Verlaufs, aus denen ein Fork entsteht. Der Fork liest sie nur.
class Verlauf extends RefCounted:
	var systeme: Array[Fachsystem] = []
	var schlange: EreignisWarteschlange
	var lauf: EreignisLauf
	var spielzeit: Spielzeit
	var fehler: Fehlerzaehler
	var besitz: Besitz
	var log: KommandoLog
	## Log-Index, ab dem der laufende Besuch beginnt; der Fork übernimmt ihn beim Erzeugen.
	var besuch_log_beginn: int = 0
	var zufall: ZufallZustand
	var welt_seed: int = 0
	## Angebot der APIs und Port-Objekte (Schlüssel aus [method ApiRegister.angebot_schluessel]), das der Kern beim
	## Start verdrahtet hat. Leer: Der Fork verdrahtet die Kopien nicht neu.
	var angebot: Dictionary = {}


## Lesesicht des Forks; liest dessen aktuellen Stand, ändert nichts. Sie hält die Teile des Forks, nicht den Fork
## selbst: So bildet sie mit [member KernFork.lesesichten] keinen Referenzzyklus (Story simulationskern/068).
class ForkLesesicht extends LesesichtPort:
	var _spielzeit: Spielzeit
	var _log: KommandoLog
	var _register: LesesichtRegister
	var _naechste_id: int = 1

	## Bindet die Sicht an [param spielzeit], [param log] und [param register] des Forks.
	func _init(spielzeit: Spielzeit, log: KommandoLog, register: LesesichtRegister) -> void:
		_spielzeit = spielzeit
		_log = log
		_register = register

	## Neuer Snapshot mit fortlaufender ID und der Spielzeit des Forks.
	func snapshot() -> Snapshot:
		var s: Snapshot = Snapshot.new()
		s.snapshot_id = _naechste_id
		_naechste_id += 1
		s.spielzeit_s = _spielzeit.sekunden()
		return s

	## Status des Forks: immer [code]live[/code].
	func kern_status() -> KernStatus:
		var status: KernStatus = KernStatus.new()
		status.zustand = &"live"
		return status

	## Höchstens [param max_n] Einträge des Fork-Logs ab [param ab_index].
	func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
		return _log.lesen(ab_index, max_n)

	## Der Wert des Hauptverlaufs beim Erzeugen des Forks.
	func besuch_log_beginn() -> int:
		return _register.besuch_log_beginn()

	## Ein Fork führt keine Logbuch-Zusammenfassungen (ADR-0007 §3a Punkt 1, ADR-0001 Entscheidung 4): immer leer.
	func zusammenfassungen_lesen(_ab_folge: int, _max_n: int) -> PackedInt64Array:
		return PackedInt64Array()

	## Ein Fork führt keine Logbuch-Zusammenfassungen: immer 0.
	func zusammenfassungen_ende() -> int:
		return 0

	## Ein Fork führt keine Logbuch-Zusammenfassungen: immer 0.
	func zusammenfassungen_verworfen() -> int:
		return 0


## Art des Forks, zum Beispiel &"prognose" oder &"kontrolle".
var art: StringName = &""
## Eigene Kommando-Schnittstelle; wirkt nur auf den Fork.
var kommandos: KommandoPort
## Eigene Lesesicht.
var lesesichten: LesesichtPort
## Eigenes Register für das Lesen mitten in der Rechnung.
var register: LesesichtRegister = LesesichtRegister.new()  # erzeugen() ersetzt es durch das Register über die Kopien

var _systeme: Array[Fachsystem] = []
var _schlange: EreignisWarteschlange
var _lauf: EreignisLauf
var _spielzeit: Spielzeit
var _fehler: Fehlerzaehler
var _fehler_port: FehlerPort
var _besitz: Besitz
var _log: KommandoLog
var _zufall: ZufallZustand
var _welt_seed: int = 0
var _seed_ersatz: int = KEIN_ERSATZ
var _halt: HaltMarke = null
# Angebot dieses Forks mit den APIs seiner Kopien; ein Fork aus [method als_verlauf] verdrahtet seine Kopien daraus.
var _angebot: Dictionary = {}


## Erzeugt den Fork aus [param verlauf]. [param seed_ersatz] [constant KEIN_ERSATZ] (0) heißt, der
## Fork zieht mit dem Welt-Seed. Der Verlauf bleibt unberührt.
static func erzeugen(fork_art: StringName, seed_ersatz: int, verlauf: Verlauf) -> KernFork:
	var fork: KernFork = KernFork.new()
	fork.art = fork_art
	fork._welt_seed = verlauf.welt_seed
	fork._seed_ersatz = seed_ersatz
	for system: Fachsystem in verlauf.systeme:
		fork._systeme.append(system.kopieren())
	fork._schlange = verlauf.schlange.duplizieren()
	fork._spielzeit = verlauf.spielzeit.duplizieren()
	fork.register = KernLesesichten.new(fork._spielzeit, fork._systeme)
	fork._fehler = verlauf.fehler.duplizieren()
	fork._fehler_port = FehlerPort.new(fork._fehler)
	for system: Fachsystem in fork._systeme:
		system.fehler_port_setzen(fork._fehler_port)
	fork._besitz = verlauf.besitz.duplizieren()
	fork._log = verlauf.log.duplizieren()
	fork.register.log_binden(fork._log)
	fork.register.besuch_log_beginn_setzen(verlauf.besuch_log_beginn)
	fork._zufall = verlauf.zufall.duplizieren()
	fork._lauf = verlauf.lauf.duplizieren(fork._schlange, fork._spielzeit, fork._fehler, fork._systeme)
	# Ein Journal-Kommando, das noch in der Schlange wartet, prüft der Fork wie der Hauptverlauf, aber ohne
	# Nachweis: Verwurf und Log-Marke bleiben im Fork (Story 055 AC-B4).
	fork._lauf.journal_pruefung_setzen(RegelWechsel.fork_pruefung(fork._systeme, fork._log))
	fork.kommandos = KommandoDienst.new(fork._systeme, fork._lauf, fork._spielzeit, fork._besitz,
			fork._log, fork._fehler)
	fork.lesesichten = ForkLesesicht.new(fork._spielzeit, fork._log, fork.register)
	for system: Fachsystem in fork._systeme:
		system.fork_verdrahten(fork.kommandos)
	fork._apis_verdrahten(verlauf)
	# Zufallsquellen je Fork neu binden (fracht/026 AC-B2): Die Kopie trägt sonst die Bindung an den Hauptverlauf.
	for system: Fachsystem in fork._systeme:
		if system.has_method(&"zufall_setzen") and system.has_method(&"zufall_rein_setzen"):
			system.call(&"zufall_setzen", fork.ziehen)
			system.call(&"zufall_rein_setzen", fork.zufall_rein)
	for system: Fachsystem in fork._systeme:
		system.nach_laden_ableiten(fork.register)
	return fork


# Verdrahtet die Kopien neu (ADR-0005 §3): Jede Kopie holt ihre APIs über ein eigenes [ApiRegister] aus dem Angebot
# des Forks. Dort steht statt der API eines Systems die API seiner Kopie; andere Einträge (Host-Objekte, Doubles)
# bleiben. Ein Register-Fehler oder eine Kopie ohne API ist ein benannter Fehler im Fork. Ohne Angebot im Verlauf
# gibt es nichts zu verdrahten.
func _apis_verdrahten(verlauf: Verlauf) -> void:
	if verlauf.angebot.is_empty():
		return
	var angebot: Dictionary = {}
	for schluessel: Variant in verlauf.angebot:
		angebot[schluessel] = _kopie_des_angebots(verlauf.systeme, _systeme, verlauf.angebot[schluessel] as RefCounted)
	_angebot = angebot
	for i: int in _systeme.size():
		var register: ApiRegister = ApiRegister.new(_systeme[i].schluessel(), angebot)
		_systeme[i].apis_verdrahten(register)
		if not register.fehler().is_empty():
			_fehler_port.melden(FEHLER_VERDRAHTUNG_FEHLT, i)


# Die API der Kopie aus [param kopien], wenn [param objekt] die API des Systems an derselben Stelle in [param originale]
# ist; sonst [param objekt] selbst.
static func _kopie_des_angebots(originale: Array[Fachsystem], kopien: Array[Fachsystem], objekt: RefCounted) -> RefCounted:
	for i: int in originale.size():
		var original: Fachsystem = originale[i]
		if original.has_method(&"api") and original.call(&"api") == objekt:
			var kopie: Variant = kopien[i].call(&"api")
			return kopie as RefCounted if kopie != null else objekt
	return objekt


## Baut einen eingefrorenen Fork aus einem dekodierten Zwischenstand (ADR-0015 Lücke 4, Regel 4). Zustand, Zufall,
## Besitz, Warteschlange und Fehlerzähler stammen aus [param stand], nie aus dem laufenden Kern; [param vorlage] liefert
## nur Systemarten, Lauf-Einstellungen und Angebot. Das Log besteht aus Platzhaltern bis [member LadeStand.log_ende].
## Gibt null zurück, wenn ein Abschnitt fehlt oder nicht lesbar ist.
static func aus_stand(stand: LadeStand, vorlage: Verlauf) -> KernFork:
	if stand == null or vorlage == null or stand.besitz == null or stand.schlange == null \
			or stand.zufall == null or stand.fehler_wert < 0:
		return null
	var teile: Verlauf = Verlauf.new()
	for system: Fachsystem in vorlage.systeme:
		var abschnitt: LadeStand.Abschnitt = stand.abschnitte.get(String(system.schluessel())) as LadeStand.Abschnitt
		if abschnitt == null:
			return null
		var kopie: Fachsystem = system.kopieren()
		if not kopie.abschnitt_lesen(AbschnittLeser.new(abschnitt.werte.duplicate(true)), abschnitt.version):
			return null
		teile.systeme.append(kopie)
	teile.schlange = stand.schlange
	teile.spielzeit = Spielzeit.new(stand.kopf.spielzeit_s)
	teile.fehler = Fehlerzaehler.new()
	teile.fehler.wert = stand.fehler_wert
	teile.besitz = stand.besitz
	teile.log = KommandoLog.new()
	for _i: int in stand.log_ende:
		teile.log.anhaengen(Kommando.platzhalter_neu())
	teile.besuch_log_beginn = stand.besuch_log_beginn if stand.besuch_log_beginn >= 0 \
			else mini(vorlage.besuch_log_beginn, stand.log_ende)
	teile.zufall = stand.zufall
	teile.welt_seed = stand.welt_seed if stand.welt_seed >= 0 else vorlage.welt_seed
	teile.lauf = vorlage.lauf
	# Das Angebot muss die APIs der gelesenen Systeme tragen, nicht die der Vorlage: [method erzeugen] ersetzt nur APIs, die
	# zu `teile.systeme` gehören. Sonst läse und änderte der Fork die Systeme des Hauptverlaufs (Story 075).
	for schluessel: Variant in vorlage.angebot:
		teile.angebot[schluessel] = _kopie_des_angebots(vorlage.systeme, teile.systeme,
				vorlage.angebot[schluessel] as RefCounted)
	# [method erzeugen] kopiert Lauf, Systeme und Fehlerzähler; der Fork teilt nichts mit dem Hauptverlauf. Die Kommandos
	# des Laufs stammen nicht aus der Vorlage, sondern gehören zu den Schlüsseln der gespeicherten Warteschlange.
	var fork: KernFork = erzeugen(&"zwischenstand", KEIN_ERSATZ, teile)
	fork._lauf.kommandos_leeren()
	fork._wartende_kommandos_bereithalten(stand.schlange, stand.wartende_kommandos)
	return fork


# Stellt die wartenden Kommandos aus dem Datensatz wieder her (ADR-0015 Regel 9): [param zeilen] sind Wertbaum-Zeilen mit
# dem Log-Index unter "index"; jede gehört zu einem Kommando-Eintrag der Warteschlange. Eine unlesbare Zeile bleibt weg;
# [method kommandos_pruefsumme] weicht dann vom gespeicherten Wert ab.
func _wartende_kommandos_bereithalten(_schlange: EreignisWarteschlange, zeilen: Array) -> void:
	for zeile: Variant in zeilen:
		var kommando: Kommando = JournalWiedergabe.kommando_lesen(zeile)
		if kommando == null or not (zeile as Dictionary).get("index") is int:
			continue
		_lauf.kommando_bereithalten(kommando, (zeile as Dictionary)["index"] as int)


## Die wartenden Kommandos dieses Forks als Wertbaum-Zeilen (Kommando-Einträge der Warteschlange mit Kommando, in der
## Reihenfolge der Warteschlange; ADR-0015 Regel 9).
func wartende_kommandos_baum() -> Array:
	var zeilen: Array = []
	var phasen: PackedInt64Array = _schlange.phasen()
	var eintraege: Array[Ereignis] = _schlange.eintraege_kopieren()
	for i: int in eintraege.size():
		if phasen[i] != EreignisSchluessel.PHASE_KOMMANDO:
			continue
		var kommando: Kommando = _lauf.wartendes_kommando(eintraege[i].nummer)
		if kommando != null:
			zeilen.append(KommandoLog.zeile_von(kommando, eintraege[i].nummer))
	return zeilen


## Prüfsumme über die wartenden Kommandos ([method wartende_kommandos_baum]); -1, wenn das Kodieren scheitert. Sie
## ergänzt [method zustand_pruefsumme], die wartende Kommandos nicht enthält: Zusammen bilden beide den Abdruck eines
## Zwischenstands (ADR-0015 Regel 9).
func kommandos_pruefsumme() -> int:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	schreiber.liste(wartende_kommandos_baum())
	var kodiert: WertbaumKodierer.Ergebnis = schreiber.kodieren()
	if not kodiert.ok:
		return -1
	return Pruefsumme.ueber_woerter(Pruefsumme.woerter_aus_bytes(kodiert.bytes))


## Der Zustand dieses Forks als Abschnitte im Platzformat (ADR-0015 Lücke 4, Regel 1): Schlüssel (Text) auf Werte, für
## [method SpeicherPort.zwischenstand_schreiben_in_scheiben]. Enthält `kern` (Fehlerzähler, Besitz, Warteschlange,
## Log-Grenzen auf die Log-Größe, Welt-Seed, Zufall) und die Abschnitte der Fachsysteme; keine Eigenabschnitte, kein
## `fenster`, kein `log`. Ändert nichts. Die Log-Grenzen im Abschnitt `kern` sind beide die Log-Größe (das Log eines
## Zwischenstands besteht nur aus Platzhaltern); `log_beginn` wird beim Laden des Zwischenstands nicht benutzt.
func platz_abschnitte() -> Dictionary:
	var abschnitte: Dictionary = {}
	var kern: AbschnittSchreiber = AbschnittSchreiber.new()
	kern.schluessel = KernAbschnitt.SCHLUESSEL
	kern.version = KernAbschnitt.VERSION
	KernAbschnitt.schreiben(kern, _fehler.wert, _besitz, _schlange, _log.groesse(), _log.groesse(),
			_welt_seed, _zufall, wartende_kommandos_baum(), register.besuch_log_beginn())
	abschnitte[String(kern.schluessel)] = kern.werte()
	for system: Fachsystem in _systeme:
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = system.schluessel()
		schreiber.version = system.version()
		system.abschnitt_schreiben(schreiber)
		abschnitte[String(schreiber.schluessel)] = schreiber.werte()
	return abschnitte


## Ersatz-Seed der Prognose nach der zweistufigen GDD-Formel (Prognose Regel 4): reine Funktion von [param welt_seed],
## der Startsekunde [param start_s] und der Log-Länge [param log_laenge] des Stands, unter [constant ART_PROGNOSE_SEED]
## in zwei Stufen, weil `index` nur 32 Bit fasst: `s1 = zufall_wert(welt_seed, start_s >> 32, ART, start_s & 0xFFFFFFFF)`, dann
## `zufall_wert(s1, 0, ART, log_laenge)`. Kein Index-Zähler, kein E, keine neue Hash-Konstante (GDD Regel 25).
static func prognose_seed(welt_seed: int, start_s: int, log_laenge: int) -> int:
	var s1: int = Zufall.zufall_wert(welt_seed, start_s >> 32, ART_PROGNOSE_SEED, start_s & 0xFFFFFFFF)
	return Zufall.zufall_wert(s1, 0, ART_PROGNOSE_SEED, log_laenge)


## Seed, mit dem der Fork zieht: Ersatz-Seed, sonst Welt-Seed.
func seed_wirksam() -> int:
	return _welt_seed if _seed_ersatz == KEIN_ERSATZ else _seed_ersatz


## Reine Ziehung ohne Indexzähler und ohne E mit dem wirksamen Seed (Werte mit festem Index, etwa Phasen).
func zufall_rein(quelle: int, ereignisart: int, index: int) -> int:
	return Zufall.zufall_wert(seed_wirksam(), quelle, ereignisart, index)


## Zieht im Fork (Regel 9) mit dem wirksamen Seed; Zähler und E gehören dem Fork.
func ziehen(quelle: int, ereignisart: int, index: int) -> int:
	return _zufall.ziehen(seed_wirksam(), quelle, ereignisart, index, _fehler)


## Fachsysteme des Forks in Systemordnung.
func systeme() -> Array[Fachsystem]:
	return _systeme


## Fehlerzähler E des Forks.
func fehler_wert() -> int:
	return _fehler.wert


## Fehler-Port des Forks: meldet in den Zähler E des Forks, nie in den des Hauptverlaufs.
func fehler_port() -> FehlerPort:
	return _fehler_port


## Spielzeit des Forks in Sekunden.
func spielzeit_s() -> int:
	return _spielzeit.sekunden()


## Anzahl Einträge im Log des Forks.
func log_groesse() -> int:
	return _log.groesse()


## Anzahl wartender Ereignisse im Fork.
func warteschlange_groesse() -> int:
	return _schlange.groesse()


## Zufallszustand des Forks (zum Prüfen von Zählern).
func zufall_zustand() -> ZufallZustand:
	return _zufall


## Besitz-Zähler des Forks.
func besitz() -> Besitz:
	return _besitz


## Setzt die Grenze des Forks; er rechnet nie darüber hinaus.
func halt_setzen(marke: HaltMarke) -> void:
	_halt = marke


## Wahr, wenn eine Marke gesetzt ist und die Spielzeit des Forks sie erreicht hat.
func am_halt() -> bool:
	return _halt != null and _spielzeit.sekunden() >= _halt.t_s


## Rechnet bis [param zielzeit_s], höchstens bis zur Halt-Marke. Gibt die Zahl gelaufener Einträge
## zurück; am Halt 0.
func bis(zielzeit_s: int) -> int:
	if am_halt():
		return 0
	var ziel: int = zielzeit_s if _halt == null else mini(zielzeit_s, _halt.t_s)
	return _lauf.bis(ziel)


## Rechnet alles, was in der Sekunde [param sekunde_s] vor deren Kommandos (Phase 255) liegt, und
## alles Frühere; rückt dann die Spielzeit auf [param sekunde_s]. So kann der Aufrufer in der Sekunde
## zuerst die neu entstandenen KI-Kommandos stehen lassen und danach Spielerkommandos senden
## (GDD Regel 17). Rechnet nie über die Halt-Marke hinaus. Gibt die Zahl gelaufener Einträge zurück.
func bis_vor_kommandos(sekunde_s: int) -> int:
	var ziel: int = sekunde_s if _halt == null else mini(sekunde_s, _halt.t_s)
	var gelaufen: int = 0
	while true:
		var vorschau: Ereignis = _schlange.vorschau()
		if vorschau == null or vorschau.zeit > ziel:
			break
		var phase: int = _schlange.naechster_schluessel().hoch & 255
		if vorschau.zeit == ziel and phase == EreignisSchluessel.PHASE_KOMMANDO:
			break
		var ergebnis: int = _lauf.schritt(ziel)
		if ergebnis == EreignisLauf.SCHRITT_NICHTS:
			break
		gelaufen += ergebnis
	_spielzeit.vorruecken_auf(ziel)
	return gelaufen


## Rechnet bis zur Halt-Marke einschließlich aller Ereignisse und Kommandos ihrer Sekunde, auch wenn
## [method bis_vor_kommandos] die Spielzeit schon auf diese Sekunde gerückt hat (dann gilt
## [method am_halt] schon vor den Kommandos der Sekunde). Ohne Marke tut es nichts. Gibt die Zahl
## gelaufener Einträge zurück.
func bis_halt() -> int:
	if _halt == null:
		return 0
	return _lauf.bis(_halt.t_s)


## Die Teile dieses Forks als [Verlauf], damit [method erzeugen] einen unabhängigen Fork daraus
## bauen kann. Die Teile sind die des Forks selbst, nicht kopiert; der Aufrufer liest sie nur und
## gibt sie nur an [method erzeugen]. So bleibt ein Fork am Zwischenstand unberührt und liefert für
## jeden Versuch eines Kontrollverlaufs einen frischen Fork.
func als_verlauf() -> Verlauf:
	var verlauf: Verlauf = Verlauf.new()
	verlauf.systeme = _systeme
	verlauf.schlange = _schlange
	verlauf.lauf = _lauf
	verlauf.spielzeit = _spielzeit
	verlauf.fehler = _fehler
	verlauf.besitz = _besitz
	verlauf.log = _log
	verlauf.besuch_log_beginn = register.besuch_log_beginn()
	verlauf.zufall = _zufall
	verlauf.welt_seed = _welt_seed
	verlauf.angebot = _angebot
	return verlauf


## Prüfsumme über den Zustand des Forks: Spielzeit, Log-Größe, Fehlerzähler E, Besitz-Zähler, die Indexliste
## des Zufalls (ohne Seed, entfällt ohne Ziehung; Story simulationskern/055 AC-B7) und die Abschnitte aller
## Fachsysteme in Systemordnung. Liest nur; ändert nichts. Gibt -1 zurück, wenn die
## Kodierung eines Abschnitts scheitert.
func zustand_pruefsumme() -> int:
	var woerter: PackedInt64Array = PackedInt64Array([_spielzeit.sekunden(), _log.groesse(), _fehler.wert])
	var besitz_schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	_besitz.abschnitt_schreiben(besitz_schreiber)
	var abschnitte: Array[AbschnittSchreiber] = [besitz_schreiber]
	var zufall_liste: Array = _zufall.als_liste()
	if not zufall_liste.is_empty():
		var zufall_schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		zufall_schreiber.liste(zufall_liste)
		abschnitte.append(zufall_schreiber)
	for system: Fachsystem in _systeme:
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = system.schluessel()
		schreiber.version = system.version()
		system.abschnitt_schreiben(schreiber)
		abschnitte.append(schreiber)
	for schreiber: AbschnittSchreiber in abschnitte:
		var kodiert: WertbaumKodierer.Ergebnis = schreiber.kodieren()
		if not kodiert.ok:
			return -1
		woerter.append_array(Pruefsumme.woerter_aus_bytes(kodiert.bytes))
	return Pruefsumme.ueber_woerter(woerter)
