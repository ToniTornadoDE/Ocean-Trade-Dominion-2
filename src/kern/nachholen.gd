## Nachholen in Zeitscheiben (GDD simulationskern Regeln 10, 20 bis 22; ADR-0001 Entscheidung 3).
##
## Rechnet von der Spielzeit bis zur Zielzeit, vollständig und mit denselben Regeln wie live:
## jedes Ereignis läuft über den [EreignisLauf]. Eine Scheibe rechnet, bis das Budget des
## [ScheibenPort] verbraucht ist, und gibt dann die Kontrolle ab. Das Budget wird nur an
## Ereignisrändern geprüft, also nach einem ganzen Eintrag; eine Scheibe endet nie mitten in
## einem Ereignis, und jede Scheibe rechnet mindestens einen Eintrag (Fortschritt).
##
## Die Prüfsumme hängt nicht davon ab, wo Scheiben enden: der Zustand ändert sich nur durch
## Einträge, und die Spielzeit springt erst, wenn kein Eintrag bis zur Zielzeit mehr fällig ist.
## Abwesenheit 0 (Zielzeit nicht hinter der Spielzeit) ergibt 0 Scheiben, der Kern geht sofort
## nach Live. Bei leerer Warteschlange und Abwesenheit über 0 springt eine Scheibe zur Zielzeit.
##
## Testbau: Ist [member KernEinstellungen.testbau] gesetzt, prüft das Nachholen nach jedem
## Ereignis alle übergebenen [Invariante]n (ADR-0005 §9); Verstöße stehen in [method verstoesse].
## Die Echtzeit misst der Host über den Port; dieser Code kennt nur dessen Mikrosekundenwerte.
class_name Nachholen
extends RefCounted

var _lauf: EreignisLauf
var _spielzeit: Spielzeit
var _scheibe: ScheibenPort
var _zustand: KernZustand
var _einstellungen: KernEinstellungen
var _invarianten: Array[Invariante]
var _sichten: LesesichtRegister
var _nach_ereignis: Callable
var _ziel_s: int = 0
var _laeuft: bool = false
var _scheiben: int = 0
var _ereignisse: int = 0
var _je_scheibe: Array[int] = []
var _pruefungen: int = 0
var _verstoesse: Array[String] = []
var _strom: Ereignisstrom = null


## [param lauf] und [param spielzeit] gehören dem Aufrufer (dem Zustand); [param zustand] wechselt am
## Ende von Nachholen nach Live. [param invarianten] und [param sichten] speisen die Prüfung im
## Testbau. [param nach_ereignis] ist ein optionaler Seam ([code]func(zeit_s: int) -> void[/code]),
## gerufen nach jedem gelaufenen Ereignis und nach der Invariantenprüfung.
func _init(lauf: EreignisLauf, spielzeit: Spielzeit, scheibe: ScheibenPort, zustand: KernZustand,
		einstellungen: KernEinstellungen, invarianten: Array[Invariante] = [],
		sichten: LesesichtRegister = null, nach_ereignis: Callable = Callable()) -> void:
	_lauf = lauf
	_spielzeit = spielzeit
	_scheibe = scheibe
	_zustand = zustand
	_einstellungen = einstellungen
	_invarianten = invarianten
	_sichten = sichten if sichten != null else LesesichtRegister.new()
	_nach_ereignis = nach_ereignis


## Hängt den Ereignisstrom an (Regel 24, Story 024). Ist ein Abnehmer angemeldet und der Puffer
## voll ([method Ereignisstrom.gegendruck]), beginnt [method scheibe_rechnen] keinen Eintrag mehr:
## Das Rechnen wartet, die Spielzeit bleibt stehen. Das gilt auch zu Beginn einer Scheibe, dann
## rechnet sie ausnahmsweise keinen Eintrag und zählt nicht als Scheibe. Ohne Abnehmer gibt es
## keinen Gegendruck.
func strom_setzen(strom: Ereignisstrom) -> void:
	_strom = strom


## Beginnt das Nachholen bis [param ziel_s]. Liegt die Zielzeit nicht hinter der Spielzeit
## (Abwesenheit 0), gibt es 0 Scheiben und der Zustand geht sofort nach Live. Gibt true zurück,
## wenn Scheiben zu rechnen sind.
func starten(ziel_s: int) -> bool:
	_ziel_s = ziel_s
	_scheiben = 0
	_ereignisse = 0
	_je_scheibe.clear()
	_laeuft = ziel_s > _spielzeit.sekunden()
	if not _laeuft:
		_zustand.uhr_erreicht()
	return _laeuft


## true, solange Scheiben zu rechnen sind.
func laeuft() -> bool:
	return _laeuft


## Rechnet eine Scheibe und gibt die Zahl der darin gelaufenen Ereignisse und Kommandos zurück;
## ohne laufendes Nachholen 0 und ohne Wirkung. Endet das Nachholen in dieser Scheibe, springt die
## Spielzeit auf die Zielzeit und der Zustand geht nach Live.
func scheibe_rechnen() -> int:
	if not _laeuft:
		return 0
	var anfang_us: int = _scheibe.messen_us()
	var budget_us: int = _scheibe.budget_us()
	var gelaufen: int = 0
	var fertig: bool = false
	while true:
		if _strom != null and _strom.gegendruck():
			if gelaufen == 0:
				return 0
			break
		var ergebnis: int = _lauf.schritt(_ziel_s)
		if ergebnis == EreignisLauf.SCHRITT_NICHTS:
			fertig = true
			break
		if ergebnis == EreignisLauf.SCHRITT_GELAUFEN:
			gelaufen += 1
			_ereignis_nachbereiten()
		if _scheibe.messen_us() - anfang_us >= budget_us:
			break
	if fertig:
		_spielzeit.vorruecken_auf(_ziel_s)
		_laeuft = false
		_zustand.uhr_erreicht()
	_scheiben += 1
	_ereignisse += gelaufen
	_je_scheibe.append(gelaufen)
	return gelaufen


## Zahl der bisher gerechneten Scheiben seit [method starten].
func scheiben() -> int:
	return _scheiben


## Zahl der seit [method starten] gelaufenen Ereignisse und Kommandos.
func ereignisse() -> int:
	return _ereignisse


## Gelaufene Ereignisse je Scheibe, in Reihenfolge.
func ereignisse_je_scheibe() -> Array[int]:
	return _je_scheibe


## Zahl der Invariantenaufrufe im Testbau.
func pruefungen() -> int:
	return _pruefungen


## Verstöße im Testbau als Text mit Invariante und Zeit; leer, wenn keiner auftrat.
func verstoesse() -> Array[String]:
	return _verstoesse


func _ereignis_nachbereiten() -> void:
	if _einstellungen.testbau:
		for invariante: Invariante in _invarianten:
			_pruefungen += 1
			if not bool(invariante.pruefung.call(_sichten)):
				_verstoesse.append("%s bei Spielzeit %d" % [invariante.name, _spielzeit.sekunden()])
	if _nach_ereignis.is_valid():
		_nach_ereignis.call(_spielzeit.sekunden())
