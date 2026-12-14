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
# Fenster-Seam (Story 054 B): Grenze des offenen Fensters und Abschluss an dieser Grenze.
var _fenster_grenze: Callable = Callable()
var _fenster_beenden: Callable = Callable()
# Sicherungs-Seam (Story 048): Haken, Frist in ms, Journal-Weg und Stand der sichtbaren Zeit.
var _sicherung: Callable = Callable()
var _sicherung_frist_ms: int = 0
var _journal_weg: JournalWeg = null
var _sichtbar_ms: int = 0
var _sichtbar_bekannt: bool = false
var _sicherung_basis_ms: int = 0
var _sicherung_basis_da: bool = false
var _sicherungen: int = 0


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


## Hängt den Ereignisstrom an (Regel 24, Stories 024 und 025). Ohne Abnehmer gibt es keinen Gegendruck.
##
## Ist ein Abnehmer angemeldet und der Puffer voll ([method Ereignisstrom.gegendruck]), beginnt
## [method scheibe_rechnen] keinen Eintrag mehr: Das Rechnen wartet, die Spielzeit bleibt stehen.
##
## Hat der Abnehmer außerdem seine Rechengrenze gemeldet und die Spielzeit sie erreicht
## ([method Ereignisstrom.t_lauf_erreicht]), beginnt keine neue Scheibe; eine begonnene Scheibe rechnet zu
## Ende, der Kern liegt höchstens eine Scheibe über der Grenze. Das gilt auch zu Beginn einer Scheibe: Dann
## rechnet sie ausnahmsweise keinen Eintrag und zählt nicht als Scheibe. Abmelden hebt die Grenze auf.
##
## Prüfsumme und Zustand hängen nicht davon ab, wo Scheiben enden.
func strom_setzen(strom: Ereignisstrom) -> void:
	_strom = strom


## Hängt das offene Fenster an (Story 054 Teil B, GDD Regel 17). [param grenze]
## ([code]func() -> int[/code]) liefert die Spielzeit, an der das offene Fenster endet, -1 ohne offenes Fenster.
## Liegt sie vor der Zielzeit, rechnet eine Scheibe bis zu ihr (alle Ereignisse und Kommandos dieser Sekunde,
## kein späteres), ruft [param beenden] ([code]func(grenze_s: int) -> void[/code]) und rechnet weiter: Das Fenster
## endet im Nachholen an derselben Stelle wie live und gibt den Aufträgen ihren Halt.
func fenster_anbinden(grenze: Callable, beenden: Callable) -> void:
	_fenster_grenze = grenze
	_fenster_beenden = beenden


## Hängt den Sicherungs-Haken an (Story 048, GDD Edge Case Tab-Abbruch im Nachholen). [param haken]
## ([code]func(zeit_s: int) -> void[/code]) wird gerufen, sobald seit dem Beginn des Nachholens oder der
## letzten Sicherung mindestens [param frist_ms] sichtbare Zeit gemeldet wurden ([method sichtbare_zeit_setzen]),
## und zwar am nächsten Ereignisrand: nach einem ganzen Eintrag, ohne halb gerechnetes Ereignis.
## [param frist_ms] stammt aus Klasse B ([code]nachhol_sicherung_s[/code] mal 1000), nie als Zahl im Code.
## Wartet [param weg] auf die Bestätigung eines Journal-Eintrags, ruft das Nachholen den Haken nicht;
## die Sicherung bleibt fällig und folgt am ersten Ereignisrand nach der Bestätigung. Der Haken
## schreibt den Platz selbst (etwa über [method Laden.platz_sichern]) und ändert keinen Kernzustand.
## Ohne Haken oder mit [param frist_ms] unter 1 geschieht nichts.
func sicherung_anbinden(haken: Callable, frist_ms: int, weg: JournalWeg = null) -> void:
	_sicherung = haken
	_sicherung_frist_ms = frist_ms
	_journal_weg = weg


## Der Host meldet den Stand der sichtbaren Zeit in ms. Der Kern liest keine Uhr; er vergleicht nur
## diesen Wert mit dem Stand beim Beginn des Nachholens beziehungsweise bei der letzten Sicherung.
func sichtbare_zeit_setzen(ms: int) -> void:
	_sichtbar_ms = ms
	_sichtbar_bekannt = true
	if _laeuft and not _sicherung_basis_da:
		_sicherung_basis_ms = ms
		_sicherung_basis_da = true


## Baut den Platz-Kopf für eine Sicherung am Ereignisrand: Spielzeit des Ereignisrands und
## [code]journal_basis[/code] nach [method JournalWiedergabe.basis_berechnen] (GDD Regel 26).
## [param offene_generationen] sind die Generationen übernommener, noch nicht eingearbeiteter Einträge.
static func sicherung_kopf(zeit_s: int, eigene_generation: int, offene_generationen: Array[int],
		regeldaten_version: int = 0) -> PlatzKopf:
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = zeit_s
	kopf.regeldaten_version = regeldaten_version
	kopf.journal_basis = JournalWiedergabe.basis_berechnen(eigene_generation, offene_generationen)
	return kopf


## Zahl der Sicherungs-Haken-Aufrufe seit [method starten].
func sicherungen() -> int:
	return _sicherungen


## Beginnt das Nachholen bis [param ziel_s]. Liegt die Zielzeit nicht hinter der Spielzeit
## (Abwesenheit 0), gibt es 0 Scheiben und der Zustand geht sofort nach Live. Gibt true zurück,
## wenn Scheiben zu rechnen sind.
func starten(ziel_s: int) -> bool:
	_ziel_s = ziel_s
	_scheiben = 0
	_ereignisse = 0
	_je_scheibe.clear()
	_sicherungen = 0
	_sicherung_basis_ms = _sichtbar_ms
	_sicherung_basis_da = _sichtbar_bekannt
	_laeuft = ziel_s > _spielzeit.sekunden()
	if not _laeuft:
		_zustand.uhr_erreicht()
	return _laeuft


## true, solange Scheiben zu rechnen sind.
func laeuft() -> bool:
	return _laeuft


## true, wenn [method scheibe_rechnen] jetzt nichts beginnt, weil der Abnehmer die Rechengrenze [code]t_lauf[/code]
## erreicht hat oder der Puffer voll ist. Ein Aufrufer, der ohne Bild schleift, wartet dann auf den Abnehmer.
func wartet_auf_abnehmer() -> bool:
	if not _laeuft or _strom == null:
		return false
	return _strom.gegendruck() or _strom.t_lauf_erreicht(_spielzeit.sekunden())


## Rechnet eine Scheibe und gibt die Zahl der darin gelaufenen Ereignisse und Kommandos zurück;
## ohne laufendes Nachholen 0 und ohne Wirkung. Endet das Nachholen in dieser Scheibe, springt die
## Spielzeit auf die Zielzeit und der Zustand geht nach Live.
##
## [param budget_us] ist das Budget dieses Aufrufs in Mikrosekunden (Story 054 AC-B10, GDD Formel
## [code]scheiben_budget[/code]). Ein Wert unter 0 (Standard) nimmt das Budget des [ScheibenPort]. Der
## [RechenPlaner] übergibt seinen Anteil: Nach dem Anteil des Nachweis-Vorlaufs bleibt dem Hauptrechner nur
## der Rest, und er überzieht ihn höchstens um den letzten Eintrag (Ereignisrand). 0 gibt trotzdem einen Eintrag
## (Fortschritt), wie beim Budget des Ports.
func scheibe_rechnen(budget_us: int = -1) -> int:
	if not _laeuft:
		return 0
	# Rechengrenze (Story 025): Ab t_lauf beginnt keine neue Scheibe, und sie zählt nicht als Scheibe.
	if _strom != null and _strom.t_lauf_erreicht(_spielzeit.sekunden()):
		return 0
	var anfang_us: int = _scheibe.messen_us()
	if budget_us < 0:
		budget_us = _scheibe.budget_us()
	var gelaufen: int = 0
	var fertig: bool = false
	while true:
		if _strom != null and _strom.gegendruck():
			if gelaufen == 0:
				return 0
			break
		var grenze_s: int = _fenster_grenze.call() if _fenster_grenze.is_valid() else -1
		var bis_s: int = _ziel_s
		if grenze_s >= 0 and grenze_s < _ziel_s:
			bis_s = grenze_s
		var ergebnis: int = _lauf.schritt(bis_s)
		if ergebnis == EreignisLauf.SCHRITT_NICHTS:
			if bis_s < _ziel_s:
				# Fenstergrenze: Alles bis zu ihr ist gelaufen; das Fenster endet, dann geht es weiter.
				_spielzeit.vorruecken_auf(bis_s)
				_fenster_beenden.call(bis_s)
				if int(_fenster_grenze.call()) == grenze_s:
					# Das Fenster blieb offen: nicht endlos wiederholen, die Scheibe endet.
					break
				continue
			fertig = true
			break
		if ergebnis == EreignisLauf.SCHRITT_GELAUFEN:
			gelaufen += 1
			_ereignisse += 1
			_ereignis_nachbereiten()
		if _scheibe.messen_us() - anfang_us >= budget_us:
			break
	if fertig:
		_spielzeit.vorruecken_auf(_ziel_s)
		_laeuft = false
		_zustand.uhr_erreicht()
	_scheiben += 1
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
	_sicherung_pruefen()


# Ereignisrand: ruft den Haken, wenn die Frist erreicht ist und kein Journal-Eintrag offen ist.
func _sicherung_pruefen() -> void:
	if not _sicherung.is_valid() or _sicherung_frist_ms < 1 or not _sicherung_basis_da:
		return
	if _sichtbar_ms - _sicherung_basis_ms < _sicherung_frist_ms:
		return
	if _journal_weg != null and _journal_weg.wartet():
		return
	_sicherung_basis_ms = _sichtbar_ms
	_sicherungen += 1
	_sicherung.call(_spielzeit.sekunden())
