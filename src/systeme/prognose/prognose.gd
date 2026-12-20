## Modulhülle der Prognose (Prognose Story 001, ADR-0006 §2, ADR-0005 §7): setzt den [PrognosePort] um, hält die
## Warteschlange der Anforderungen und legt beim Verarbeiten je Anforderung einen Fork des Hauptverlaufs an.
## Die Prognose ist kein registriertes Fachsystem und hält keinen Simulationszustand und keinen Abschnitt. Sie schreibt
## nie in Log, Journal oder Ereignisstrom. [method lauf_anfordern] rechnet und forkt nie im Aufruf; [method
## anforderungen_verarbeiten] ruft der Kern zu Beginn von `bild()` vor der Scheibe des Hauptverlaufs.
## Ein Lauf legt n + 1 Forks vom selben Stand an (Story 008, ADR-0006 §2): einen Basis-Fork ohne Kommando und je
## Kandidat einen Kandidaten-Fork, in dem das Kandidatenkommando in der Startsekunde über die Kommando-Schnittstelle des
## eigenen Forks wirkt. Alle Forks eines Laufs ziehen mit demselben [member Lauf.seed]. Höchstens
## [constant LAUF_FORKS_MAX] Lauf-Forks leben zugleich (ADR-0006 §4). Beim Bestätigen (Story 013) übernimmt ein
## [PrognoseAbschluss] den Basis-Fork und den Kandidaten-Fork der angenommenen Maßnahme; die Grenze `abschluesse_max` setzt
## [method abschluss_aufnehmen] durch (Story 014). Der Planer sieht die Prognose als [PrognoseRechnerVerbund] (Abschlüsse vor dem Lauf).
## Alle n + 1 Forks eines Laufs entstehen im selben Bild aus demselben Stand (ADR-0006 §2, Zeitregel); sie lassen sich
## nicht auf mehrere Bilder verteilen, ohne dass der Hauptverlauf dazwischen weiterrückt. Das Fork-Budget kommt mit
## Story 012: Bis dahin verarbeitet [method anforderungen_verarbeiten] je Bild höchstens [constant ANFORDERUNGEN_JE_BILD]
## Anforderung, der Rest bleibt in der Warteschlange. Je Fork entstehen die Brennpunkte-Adapter über der Fabrik des
## Hosts (AC-4).
class_name Prognose
extends PrognosePort

## Guardrail ADR-0006 §4: höchstens so viele Lauf-Forks zugleich (Basis-Fork und Kandidaten-Forks zusammen). Nach GDD Regel 2
## gibt es höchstens einen Lauf (jede Anforderung ersetzt den vorigen), die Grenze begrenzt also die Kandidaten je Lauf auf
## `LAUF_FORKS_MAX - 1`; `massnahmen_je_brennpunkt` hält sie ein, sonst wäre der Basis-Fork plus alle Kandidaten darüber.
const LAUF_FORKS_MAX: int = 4
## Anforderungen, die ein Bild verarbeitet (ADR-0006 §2, Zeitregel: Forks entstehen im Bild; Budget folgt mit Story 012).
const ANFORDERUNGEN_JE_BILD: int = 1
## Besitzer, dessen Wirtschaft die Prognose liest (ADR-0005 §7: Besitzer 1).
const BESITZER: int = 1
## `massnahmen_je_brennpunkt` (GDD prognose.md, P0: 3), solange die Klasse-B-Einstellungen der Prognose nicht in der
## Hülle verdrahtet sind (Story 002 liefert sie). Danach ersetzt der Wert aus den Einstellungen diese Konstante.
const MASSNAHMEN_JE_BRENNPUNKT_VORLAEUFIG: int = 3
## Zustandsschlüssel des Moduls Wirtschaft.
const SCHLUESSEL_WIRTSCHAFT: StringName = &"wirtschaft"
## `bk_min` aus dem GDD (prognose.md, Formel `basis_m`, Start 800 000), nur als Rückfall, solange der Host den Wert aus den
## Weltdaten nicht über [method bk_min_setzen] liefert; [method lesesicht] und der Rechner warnen dann einmal.
const BK_MIN_RUECKFALL: int = 800_000
## Anlass „Katalog neu lesen“ (Entscheidungs-Oberfläche Regel 15): Nur er kann der Sonderfall „doppelter Neustart“ sein.
const ANLASS_KATALOG_NEU: StringName = &"katalog_neu"
## Anlass des Laufs, den die Prognose nach dem Bestätigen selbst startet (kein Anlass einer Oberfläche).
const ANLASS_BESTAETIGT: StringName = &"bestaetigt"


## Eine eingereihte Anforderung.
class Anforderung extends RefCounted:
	var nummer: int = 0
	var quelle: StringName = &""
	var kandidaten: Array[Kommando] = []
	var anlass: StringName = &""
	## Wahr, wenn die Prognose den Lauf nach dem Bestätigen selbst gestartet hat (Sonderfall „doppelter Neustart“).
	var selbst_gestartet: bool = false


## Ein verarbeiteter Lauf: Basis-Fork, Kandidaten-Forks, Adapter und die Daten der Anforderung.
class Lauf extends RefCounted:
	var nummer: int = 0
	var quelle: StringName = &""
	var kandidaten: Array[Kommando] = []
	var anlass: StringName = &""
	## Wahr, wenn die Prognose den Lauf nach dem Bestätigen selbst gestartet hat.
	var selbst_gestartet: bool = false
	## Der Basis-Fork: dieselbe Lage ohne Kandidatenkommando.
	var fork: KernFork = null
	## Je Kandidat (gleicher Index wie [member kandidaten]) sein Fork mit dem Kandidatenkommando in der Startsekunde.
	## null, wenn der Fork das Kommando abgelehnt hat: Der Kandidat ist dann nicht prognostizierbar (GDD Edge Cases).
	var kandidaten_forks: Array[KernFork] = []
	## Die Adapter der Fabrik je Kandidaten-Fork (gleicher Index; null ohne Fork oder ohne Fabrik).
	var kandidaten_brennpunkte: Array[RefCounted] = []
	## Spielzeit des Hauptverlaufs, aus dem der Fork entstand.
	var start_s: int = 0
	## Ersatz-Seed des Forks ([method KernFork.prognose_seed]).
	var seed: int = 0
	## Die Adapter der Fabrik des Hosts (im Produktionsstart ein `HostBrennpunkte.Adapter`); null ohne Fabrik. Reiner
	## Verdrahtungsnachweis (AC-4): Die Prognose liest sie heute nicht, ein Leser folgt mit einer späteren Story.
	var brennpunkte: RefCounted = null
	## Kopie der Messpunkte des Laufs in Sekunden ab Start; die Zahl der erreichbaren Stufen je Kandidat. Der Rechner und die
	## Lesesicht lesen nur diese Kopie, nie die Einstellungen (ein Wechsel mitten im Lauf ändert ihn nicht).
	var messpunkte_s: Array[int] = []
	## Sprachschlüssel „lohnt …“ je Messpunkt (Kopie) und die Schwellen sowie `bk_min` der Messung bei Laufbeginn.
	var lohnt_schluessel: Array[StringName] = []
	var stufe_klein_pm: int = 0
	var stufe_mittel_pm: int = 0
	var stufe_gross_pm: int = 0
	var bk_min: int = 0
	## Wahr, wenn ein Fork stehenblieb (Halt, kein Fortschritt): Der Lauf rechnet nicht weiter, kein Endloslauf.
	var fehlerhaft: bool = false
	## Wahr, wenn ein Wert am nächsten Messpunkt ungültig war (gesättigte Summe, GDD Edge Case): Der Lauf misst dort und danach
	## nicht mehr, `erreicht` zählt nur die gültigen Messpunkte, der Ablage-Eintrag trägt „ungültig“ und „unvollständig“.
	var ungueltig: bool = false
	## Erreichte Messpunkte (0 bis [member messpunkte_s]).
	var erreicht: int = 0
	## Wert-Quelle des Basis-Forks und je Kandidat (gleicher Index wie [member kandidaten]; null bei Ablehnung); werden beim
	## ersten Messen gebaut.
	var basis_quelle: PrognoseWertQuelle = null
	var kandidaten_quellen: Array[PrognoseWertQuelle] = []
	## Je Kandidat die Stufen der erreichten Messpunkte (leer bei Ablehnung).
	var stufen: Array[Array] = []
	## Je Kandidat `delta` der erreichten Messpunkte (nur für den Abschluss und die Ablage; die Lesesicht trägt es nie).
	var deltas: Array[Array] = []
	## `erl(Basis)` der erreichten Messpunkte.
	var erl_basis: Array[int] = []

	## Der Basis-Fork und die angenommenen Kandidaten-Forks.
	func aktive_forks() -> Array[KernFork]:
		var forks: Array[KernFork] = [fork]
		for f: KernFork in kandidaten_forks:
			if f != null:
				forks.append(f)
		return forks

	## Wahr, solange ein Messpunkt aussteht und mindestens ein Kandidat prognostizierbar ist.
	func hat_arbeit() -> bool:
		if fehlerhaft or ungueltig or erreicht >= messpunkte_s.size():
			return false
		for f: KernFork in kandidaten_forks:
			if f != null:
				return true
		return false

	## Ob der Fork Kandidat [param index] angenommen hat. Ein Index außerhalb ist nie prognostizierbar.
	func ist_prognostizierbar(index: int) -> bool:
		return index >= 0 and index < kandidaten_forks.size() and kandidaten_forks[index] != null


var _naechste_nummer: int = 1
var _warteschlange: Array[Anforderung] = []
var _laeufe: Array[Lauf] = []
var _forks_angelegt: int = 0
var _fork_fabrik: Callable
var _rechner: PrognoseLaufRechner
var _verbund: PrognoseRechnerVerbund
## Die laufenden Abschlüsse je Eingriffs-ID (Story 013).
var _abschluesse: Dictionary = {}
var _ablage: PrognoseAblage = null
## `func(kommando: Kommando) -> bool`: Hat die angenommene Maßnahme einen eigenen Nachweis? Ungültig heißt: nein.
var _nachweis_quelle: Callable
## Kommandoart (StringName) auf Nummer für die Ablage; fehlt die Art, gilt 0.
var _art_nummern: Dictionary = {}
var _art_gewarnt: Dictionary = {}
var _letzte_nummer: int = 0
var _einstellungen: PrognoseEinstellungen = null
var _bk_min: int = 0
var _ohne_messung_gewarnt: bool = false
var _bk_min_gewarnt: bool = false
var _quelle_fabrik: Callable
var _strich_quelle: PrognoseStrichQuelle = null
var _uhr_us: Callable
## Spielsekunden je Rechenschritt eines Forks ([constant PrognoseLaufRechner.SCHEIBE_S]); Tests setzen kleine Werte.
var scheibe_s: int = PrognoseLaufRechner.SCHEIBE_S


## [param fork_fabrik] (`func(fork: KernFork) -> RefCounted`) baut die Adapter eines Forks; der Host reicht sie ein,
## weil der Kern den Host nie ruft. Ungültig heißt: keine Adapter.
func _init(fork_fabrik: Callable = Callable()) -> void:
	_fork_fabrik = fork_fabrik
	_rechner = PrognoseLaufRechner.new(self)
	_verbund = PrognoseRechnerVerbund.new(_rechner)


## Setzt die Klasse-B-Einstellungen der Prognose (Story 002: Messpunkte mit Sprachschlüsseln, Schwellen). Der Host reicht
## sie ein, die Prognose liest keine Datei. Gilt für Läufe, die danach entstehen. Streng steigende Messpunkte und
## Schwellen prüft der Lader beim Laden; hier sichert ein `assert` sie als Programmfehler ab.
func einstellungen_setzen(einstellungen: PrognoseEinstellungen) -> void:
	assert(einstellungen != null, "Prognose: Einstellungen fehlen")
	var m: Array[int] = einstellungen.messpunkte_s
	assert(not m.is_empty() and m[0] > 0, "Prognose: Messpunkte müssen positiv sein")
	for i: int in range(1, m.size()):
		assert(m[i] > m[i - 1], "Prognose: Messpunkte müssen streng steigen")
	assert(einstellungen.stufe_klein_pm < einstellungen.stufe_mittel_pm
			and einstellungen.stufe_mittel_pm < einstellungen.stufe_gross_pm, "Prognose: Schwellen müssen streng steigen")
	assert(PrognoseLesesicht.schluessel_passen(m, einstellungen.messpunkte_lohnt), "Weniger Sprachschlüssel als Messpunkte")
	_einstellungen = einstellungen
	if _ablage == null:
		_ablage = PrognoseAblage.new(einstellungen.ablage_max)


## Verdrahtet den Nachweis (Story 013): [param eigener_nachweis] (`func(kommando: Kommando) -> bool`) sagt zur Annahme, ob die
## Maßnahme einen eigenen Nachweis hat (Brennpunkte und Maßnahmen; bis zum Nachweis-Epic liefert der Host oder der Test die
## Antwort), [param art_nummern] bildet die Kommandoart auf ihre Nummer in der Ablage ab (Klasse-A-Tabelle). Ohne Aufruf
## gilt „kein eigener Nachweis“, also kein Abschluss.
func nachweis_verdrahten(eigener_nachweis: Callable, art_nummern: Dictionary = {}) -> void:
	_nachweis_quelle = eigener_nachweis
	_art_nummern = art_nummern.duplicate()


## Die Ablage der Prognose (im Speicher); null, bevor [method einstellungen_setzen] lief.
func ablage() -> PrognoseAblage:
	return _ablage


## Ersetzt die Ablage durch [param neu] (Story 016: der Host reicht die aus dem Spielstand geladene Ablage ein). Laufende
## Abschlüsse schreiben danach in die neue Ablage; ihre Einträge stehen dort nur, wenn [param neu] sie enthält.
func ablage_ersetzen(neu: PrognoseAblage) -> void:
	assert(neu != null, "Prognose: Ablage fehlt")
	_ablage = neu


## Der Abschluss zur Eingriffs-ID [param eingriffs_id]; null, wenn keiner läuft.
func abschluss(eingriffs_id: int) -> PrognoseAbschluss:
	return _abschluesse.get(eingriffs_id) as PrognoseAbschluss


## Die Eingriffs-IDs der laufenden Abschlüsse, aufsteigend.
func abschluss_ids() -> Array[int]:
	return _verbund.abschluss_ids()


## Zahl der Forks der laufenden Abschlüsse (Guardrail ADR-0006 §4: höchstens 6, Story 014).
func abschluss_forks() -> int:
	var summe: int = 0
	for a: PrognoseAbschluss in _abschluesse.values():
		summe += a.forks()
	return summe


## Meldung eines Abschlusses, dass er endete (vollständig oder unvollständig): Er verlässt den Verbund.
func abschluss_beendet(abschluss_: PrognoseAbschluss) -> void:
	if _abschluesse.get(abschluss_.eingriffs_id) == abschluss_:
		_abschluesse.erase(abschluss_.eingriffs_id)
		_verbund.abschluss_entfernen(abschluss_.eingriffs_id)


## Setzt `bk_min`, das kleinste `betriebskosten_tag` der Weltdaten (GDD, Formel `basis_m`); der Host liefert es. Gilt für
## Läufe, die danach entstehen. Ohne Aufruf gilt [constant BK_MIN_RUECKFALL] mit einer Warnung.
func bk_min_setzen(wert: int) -> void:
	assert(wert >= 1, "Prognose: bk_min muss mindestens 1 sein")
	_bk_min = wert


## Verdrahtet die Messung des Lauf-Rechners: [param quelle_fabrik] (`func(fork: KernFork) -> PrognoseWertQuelle`) baut die
## Wert-Quelle eines Forks (Story 020: die echte Lesesicht der Wirtschaft), [param uhr_us] (`func() -> int`) liefert die
## Mikrosekunden für das Budget (im Host der Messer des ScheibenPorts, im Test eine Zählung). Ohne Quelle-Fabrik hat der
## Rechner keine Arbeit.
func messung_verdrahten(quelle_fabrik: Callable, uhr_us: Callable) -> void:
	_quelle_fabrik = quelle_fabrik
	_uhr_us = uhr_us


## Wahr, wenn Einstellungen und Quelle-Fabrik verdrahtet sind: Nur dann startet ein Lauf.
func messung_bereit() -> bool:
	return _einstellungen != null and _quelle_fabrik.is_valid()


func quelle_bauen(fork: KernFork) -> PrognoseWertQuelle:
	return _quelle_fabrik.call(fork) as PrognoseWertQuelle


## Mikrosekunden der Uhr der Prognose; 0 ohne Uhr (dann rechnet der Rechner den Lauf in einem Aufruf zu Ende).
func uhr_us() -> int:
	return int(_uhr_us.call()) if _uhr_us.is_valid() else 0


## Der jüngste Lauf; null ohne Lauf.
func juengster_lauf() -> Lauf:
	return _laeufe.back() if not _laeufe.is_empty() else null


## Lesesicht der Prognose ([method PrognosePort.lesesicht], gelesen über [method LesesichtPort.prognose_lesen]): der jüngste Lauf, sonst Wartet (eine
## Anforderung wartet auf das nächste Bild), sonst Ruht mit der zuletzt vergebenen Nummer; dazu die stehenden Strichelungen
## ([method strich_quelle_verdrahten]). Reine Funktion des Zustands.
func lesesicht() -> Lesesicht:
	return PrognoseLesesicht.mit_strichen(_lesesicht_ohne_striche(), _striche())


func _lesesicht_ohne_striche() -> PrognoseLesesicht:
	if not _warteschlange.is_empty():
		var a: Anforderung = _warteschlange.back()
		return PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_WARTET, a.nummer, a.kandidaten.size())
	var lauf: Lauf = juengster_lauf()
	if lauf == null:
		return PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, _letzte_nummer)
	if lauf.nummer < _letzte_nummer:
		return PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, _letzte_nummer)
	if lauf.fehlerhaft:
		return PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, lauf.nummer, lauf.kandidaten.size())
	var keine: Array[bool] = []
	for f: KernFork in lauf.kandidaten_forks:
		keine.append(f == null)
	var stufen: Array[Array] = lauf.stufen.duplicate(true)
	return PrognoseLesesicht.aus_lauf(lauf.nummer, stufen, lauf.messpunkte_s, lauf.lohnt_schluessel, 0, keine)


## Verdrahtet die Eingabe der stehenden Strichelung (Story 017): Spielzeit, Annahmezeit `t_i` und Fensterende `t_ende` je
## Maßnahme, bis zum Nachweis-Epic vom Host oder vom Test geliefert. Ohne Aufruf steht nie ein Strich. Die Prognose hält die
## Quelle stark: Hält die Quelle (der spätere Nachweis) selbst die Prognose oder den Kern, entsteht ein RefCounted-Zyklus; im
## Nachweis-Epic prüfen.
func strich_quelle_verdrahten(quelle: PrognoseStrichQuelle) -> void:
	_strich_quelle = quelle


# Die stehenden Strichelungen (GDD Regel 14, Formel `strich_m`), aufsteigend nach Eingriffs-ID. Eine Maßnahme hat einen Strich,
# wenn ihr Eintrag einen eigenen Nachweis hat, ihr Abschluss läuft oder vollständig endete (nach „Abgelegt unvollständig“ und
# nach dem Laden eines solchen Eintrags entfällt er) und `strich_m` einen Messpunkt mit Stufe ungleich 0 trifft. Die Stufe
# folgt aus `delta` und `erl(Basis)` des Eintrags, damit sie auch nach dem Laden stimmt. Reine Funktion: ändert weder Ablage
# noch Zähler (eigener Fehlerzähler).
func _striche() -> Array[PrognoseLesesicht.Strich]:
	var liste: Array[PrognoseLesesicht.Strich] = []
	if _strich_quelle == null or _ablage == null or _einstellungen == null:
		return liste
	var ids: Array[int] = _strich_quelle.eingriffs_ids().duplicate()
	ids.sort()
	var t_s: int = _strich_quelle.spielzeit_s()
	var m_s: Array[int] = _einstellungen.messpunkte_s
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	# Lesepfad ohne Warnung und ohne Flag und ohne GDD-Rückfall: `bk_min` nur lesen. Ist es noch nicht gesetzt (Zeitfenster nach
	# dem Laden, vor `bk_min_setzen`), steht für frühere Messpunkte kein Strich; der späteste trägt die gespeicherte Stufe.
	var bk_min: int = _bk_min
	for id: int in ids:
		var e: PrognoseAblage.Eintrag = _ablage.eintrag(id)
		if e == null or not e.eigener_nachweis:
			continue
		if not (e.vollstaendig or _abschluesse.has(id)):
			continue
		var j: int = PrognoseStrichM.messpunkt_idx(m_s, e.erreicht, t_s, _strich_quelle.annahme_s(id),
				_strich_quelle.fensterende_s(id))
		if j == PrognoseStrichM.KEIN_STRICH:
			continue
		# Der späteste Messpunkt trägt die gespeicherte Stufe des Eintrags (nie neu gerechnet). Frühere Messpunkte kennt die
		# Ablage nur als `delta` und `erl(Basis)`; ihre Stufe folgt aus den Schwellen und `bk_min`. Beide sind je Welt konstant (der Host setzt sie einmal in
		# host_start._prognose_verdrahten); die Stufe stimmt dann mit der des Laufs überein. Ein Versionswechsel der Regeldaten
		# zwischen Speichern und Laden kann sie verschieben. Ohne `bk_min` entfällt der Strich.
		var stufe: int = e.stufe_idx
		if j < e.erreicht - 1:
			if bk_min < 1:
				continue
			var bezug: int = PrognoseMessung.basis_m(m_s[j], e.erl_basis[j], bk_min, fehler)
			stufe = PrognoseStufe.stufe_idx(e.delta[j], bezug, _einstellungen.stufe_klein_pm, _einstellungen.stufe_mittel_pm,
					_einstellungen.stufe_gross_pm)
		if stufe != 0:
			liste.append(PrognoseLesesicht.Strich.neu(id, stufe, j))
	return liste


## Der Rechner für [method RechenPlaner.prognose_setzen]: der Verbund aus den Abschlüssen und dem sichtbaren Lauf.
func rechner() -> RechenPlaner.PrognoseRechner:
	return _verbund


## Der Rechner des sichtbaren Laufs allein.
func lauf_rechner() -> PrognoseLaufRechner:
	return _rechner


## Fordert einen Lauf an. Zuerst filtert [PrognoseKandidaten] die gelieferten Kandidaten (ohne Prognose verwerfen, auf
## `massnahmen_je_brennpunkt` begrenzen). Sonderfall „doppelter Neustart“ (ADR-0006 §2): Ein [constant ANLASS_KATALOG_NEU]
## mit derselben gefilterten Liste wie der Lauf, den die Prognose nach dem Bestätigen selbst gestartet hat (laufend oder
## wartend), vergibt keine Nummer, reiht nichts ein und gibt dessen Nummer zurück. Sonst wird die Nummer immer vergeben
## (ADR-0006 §2). Bleibt nach dem Filtern kein Kandidat übrig, gibt es weder Anforderung noch Fork noch Lauf. Jede
## Anforderung ersetzt den laufenden und den wartenden Lauf samt Forks (GDD Regel 2: höchstens ein Lauf); die Oberfläche
## zeigt dann eine andere Lage, der alte Lauf wäre veraltet. Die Prognose prüft die Kandidaten nie selbst (GDD Regel 1).
func lauf_anfordern(quelle: StringName, kandidaten: Array[Kommando], anlass: StringName) -> int:
	assert(MASSNAHMEN_JE_BRENNPUNKT_VORLAEUFIG + 1 <= LAUF_FORKS_MAX,
			"massnahmen_je_brennpunkt + 1 Forks dürfen LAUF_FORKS_MAX (ADR-0006 §4) nicht übersteigen")
	var rechnet: Array[Kommando] = PrognoseKandidaten.filtern(kandidaten, MASSNAHMEN_JE_BRENNPUNKT_VORLAEUFIG)
	if anlass == ANLASS_KATALOG_NEU and not rechnet.is_empty():
		var selbst: int = _selbst_gestartete_nummer(rechnet)
		if selbst > 0:
			return selbst
	var nummer: int = _naechste_nummer
	_naechste_nummer += 1
	_letzte_nummer = nummer
	# Jede Anforderung ersetzt den laufenden und den wartenden Lauf (GDD Regel 2), auch ohne verdrahtete Messung.
	_warteschlange.clear()
	_laeufe.clear()
	if not messung_bereit():
		# Ohne Einstellungen und Wert-Quelle gibt es nichts zu messen: Der Lauf startet nicht, die Sicht bleibt Ruht
		# (der GDD kennt nur fünf Zustände; „Rechnet“ ohne Aussicht auf Stufen wäre falsch). Story 020 verdrahtet es.
		if not _ohne_messung_gewarnt:
			_ohne_messung_gewarnt = true
			push_warning("Prognose: Messung nicht verdrahtet (einstellungen_setzen, messung_verdrahten), kein Lauf")
		return nummer
	if rechnet.is_empty():
		return nummer
	var a: Anforderung = Anforderung.new()
	a.nummer = nummer
	a.quelle = quelle
	a.kandidaten = rechnet
	a.anlass = anlass
	_warteschlange.append(a)
	return a.nummer


## Meldung des Kerns, dass er [param kommando] angenommen hat (ADR-0006 §2 „Bestätigen“; Aufruf nach der Wirkung, vom Kern
## aus dem Haken des Laufs). Trifft das Kommando einen Kandidaten des aktuellen Laufs (Art, Besitzer 1 und alle Werte des
## Kandidaten in `nutzdaten`, etwa Ziel und neuer Wert), fällt der Lauf weg, und sind noch Kandidaten offen, vergibt die
## Prognose die nächste Nummer und reiht den neuen Lauf mit den offenen Kandidaten ein (Start im nächsten Bild, mit dem
## Stand dann). Ist keiner offen, geht der Lauf nach Ruht, ohne neue Nummer. Trifft es keinen, ändert sich nichts. Die
## Prognose schreibt dabei nichts in Log, Journal oder Ereignisstrom. Zuvor übernimmt sie die Forks des angenommenen
## Kandidaten (Story 013, Regel 12): Hat die Maßnahme Eingriffs-ID und eigenen Nachweis ([method nachweis_verdrahten]),
## rechnen sein Kandidaten-Fork und der Basis-Fork als [PrognoseAbschluss] weiter; ohne eigenen Nachweis entsteht nur der
## unvollständige Ablage-Eintrag mit den bis dahin erreichten Messpunkten. Ein Kandidat ohne Fork, ein wartender Lauf und
## ein Kommando ohne Eingriffs-ID ergeben weder Abschluss noch Eintrag.
func kommando_angenommen(kommando: Kommando) -> void:
	if kommando == null or kommando.besitzer != BESITZER or not messung_bereit():
		return
	var aktuell: Array[Kommando] = []
	var quelle: StringName = &""
	var lauf: Lauf = juengster_lauf()
	if not _warteschlange.is_empty():
		var wartend: Anforderung = _warteschlange.back()
		aktuell = wartend.kandidaten
		quelle = wartend.quelle
	elif lauf != null and lauf.nummer == _letzte_nummer:
		aktuell = lauf.kandidaten
		quelle = lauf.quelle
	var treffer: int = -1
	for i: int in aktuell.size():
		if _trifft(aktuell[i], kommando):
			treffer = i
			break
	if treffer < 0:
		return
	var offen: Array[Kommando] = aktuell.duplicate()
	offen.remove_at(treffer)
	if _warteschlange.is_empty() and lauf != null and lauf.nummer == _letzte_nummer:
		_abschluss_bilden(lauf, treffer, kommando)
	_warteschlange.clear()
	_laeufe.clear()
	if offen.is_empty():
		return
	var a: Anforderung = Anforderung.new()
	a.nummer = _naechste_nummer
	_naechste_nummer += 1
	_letzte_nummer = a.nummer
	a.quelle = quelle
	a.kandidaten = offen
	a.anlass = ANLASS_BESTAETIGT
	a.selbst_gestartet = true
	_warteschlange.append(a)


## Der Kern ist nach Pausiert gegangen (ADR-0006 §2 „Verwerfen“): Alle Läufe und ihre Forks fallen weg, und jeder laufende
## Abschluss endet als „Abgelegt unvollständig“ (seine Messpunkte bleiben in der Ablage). Eine wartende Anforderung bleibt
## (in Wartet ändert Pausiert nichts).
func pausiert() -> void:
	_laeufe.clear()
	_abschluesse_beenden()


# Nummer der Kommandoart für die Ablage. Eine Art ohne Nummer in der Tabelle ist ein Verdrahtungsfehler des Hosts: Der
# Eintrag entsteht trotzdem mit Nummer 0, und die Prognose warnt einmal je Art.
func _art_nummer(art: StringName) -> int:
	if _art_nummern.has(art):
		return int(_art_nummern[art])
	if not _art_gewarnt.has(art):
		_art_gewarnt[art] = true
		push_warning("Prognose: Kommandoart %s ohne Nummer in der Ablage-Tabelle, Eintrag mit Nummer 0" % art)
	return 0


# Beendet alle laufenden Abschlüsse als „Abgelegt unvollständig“.
func _abschluesse_beenden() -> void:
	for a: PrognoseAbschluss in _abschluesse.values():
		a.verwerfen()


# Übernimmt die Forks des angenommenen Kandidaten [param index] aus [param lauf] (Regel 12). Der Lauf fällt danach weg; die
# übrigen Forks gibt der Aufrufer frei, indem er [member _laeufe] leert.
func _abschluss_bilden(lauf: Lauf, index: int, kommando: Kommando) -> void:
	if kommando.eingriff_id <= 0 or _ablage == null or not lauf.ist_prognostizierbar(index):
		return
	var eigen: bool = _nachweis_quelle.is_valid() and bool(_nachweis_quelle.call(kommando))
	var art_nummer: int = _art_nummer(kommando.art)
	if not PrognoseAbschluss.eintrag_aus_lauf(_ablage, lauf, index, kommando.eingriff_id, art_nummer, eigen):
		return
	if not eigen:
		return
	var neu: PrognoseAbschluss = PrognoseAbschluss.aus_lauf(self, lauf, index, kommando.eingriff_id)
	abschluss_aufnehmen(neu)


## Nimmt den laufenden Abschluss [param neu] in den Verbund auf (Story 014, GDD Regel 12). Vorbedingungen: Die Einstellungen
## sind gesetzt ([method einstellungen_setzen]), [param neu] gehört zu dieser Prognose ([method PrognoseAbschluss.gehoert_zu]),
## seine Eingriffs-ID ist größer als 0 und noch keinem laufenden Abschluss vergeben; sonst meldet die Prognose den Fehler und
## nimmt den Abschluss nicht auf (ein eigener, laufender Abschluss endet dann unvollständig, damit seine Forks frei werden).
## Laufen schon `abschluesse_max` Abschlüsse, endet zuerst der älteste (kleinste Eingriffs-ID) als „Abgelegt unvollständig“
## und gibt seine Forks frei; seine Messpunkte bleiben in der Ablage. Ein Abschluss, der nicht läuft, wird nicht aufgenommen
## und verdrängt keinen.
func abschluss_aufnehmen(neu: PrognoseAbschluss) -> void:
	if neu == null or not neu.hat_arbeit():
		return
	var fehler: String = ""
	if _einstellungen == null:
		fehler = "Einstellungen fehlen"
	elif not neu.gehoert_zu(self):
		fehler = "Abschluss einer anderen Prognose"
	elif neu.eingriffs_id <= 0:
		fehler = "Eingriffs-ID %d ungültig" % neu.eingriffs_id
	elif _abschluesse.has(neu.eingriffs_id):
		fehler = "Eingriffs-ID %d läuft schon" % neu.eingriffs_id
	if not fehler.is_empty():
		push_error("Prognose.abschluss_aufnehmen: %s, Abschluss nicht aufgenommen" % fehler)
		if neu.gehoert_zu(self):
			neu.verwerfen()
		return
	var grenze: int = _einstellungen.abschluesse_max
	while _abschluesse.size() >= grenze and not _abschluesse.is_empty():
		var aeltester: PrognoseAbschluss = _abschluesse[abschluss_ids()[0]] as PrognoseAbschluss
		var vorher: int = _abschluesse.size()
		aeltester.verwerfen()
		if _abschluesse.size() >= vorher:
			break
	_abschluesse[neu.eingriffs_id] = neu
	_verbund.abschluss_setzen(neu.eingriffs_id, neu)


# Nummer des selbst gestarteten Laufs (wartend, sonst der jüngste Lauf), dessen Kandidatenliste gleich [param liste] ist;
# 0 ohne Treffer.
func _selbst_gestartete_nummer(liste: Array[Kommando]) -> int:
	if not _warteschlange.is_empty():
		var a: Anforderung = _warteschlange.back()
		if a.selbst_gestartet and _listen_gleich(a.kandidaten, liste):
			return a.nummer
		return 0
	var lauf: Lauf = juengster_lauf()
	if lauf != null and lauf.nummer == _letzte_nummer and lauf.selbst_gestartet \
			and _listen_gleich(lauf.kandidaten, liste):
		return lauf.nummer
	return 0


# Gleiche Kommandos in gleicher Reihenfolge: Art, Besitzer und `nutzdaten` (nach Wert, nicht nach Objekt).
static func _listen_gleich(a: Array[Kommando], b: Array[Kommando]) -> bool:
	if a.size() != b.size():
		return false
	for i: int in a.size():
		if a[i].art != b[i].art or a[i].besitzer != b[i].besitzer or a[i].nutzdaten != b[i].nutzdaten:
			return false
	return true


# Trifft das angenommene Kommando den Kandidaten? Gleiche Art und Besitzer, und jeder Wert des Kandidaten steht gleich im
# angenommenen Kommando (der Kern ergänzt dessen `nutzdaten` um eigene Schlüssel).
static func _trifft(kandidat: Kommando, angenommen: Kommando) -> bool:
	if kandidat.art != angenommen.art or kandidat.besitzer != angenommen.besitzer:
		return false
	for schluessel: Variant in kandidat.nutzdaten:
		if not angenommen.nutzdaten.has(schluessel) or angenommen.nutzdaten[schluessel] != kandidat.nutzdaten[schluessel]:
			return false
	return true


## Verwirft Warteschlange und Läufe; die Nummer des Zählers bleibt unberührt.
func lauf_verwerfen(_anlass: StringName) -> void:
	_warteschlange.clear()
	_laeufe.clear()


func anforderungen_offen() -> bool:
	return not _warteschlange.is_empty()


## Verwirft die Läufe und behält die Warteschlange.
func laeufe_verwerfen() -> void:
	_laeufe.clear()


## Rückfall von Live nach Nachholen (Story 010, ADR-0006 §2 „Rückfall bei offener Oberfläche (W-A)“, GDD Regel 10): Alle
## Läufe und ihre Forks fallen weg. Jeder laufende Abschluss endet als „Abgelegt unvollständig“. War der jüngste Lauf noch der der letzten Anforderung (die Oberfläche ist offen, ihre
## Kandidaten gelten), stellt die Prognose ihn als wartende Anforderung wieder ein: gleiche Kandidaten, gleiche
## Anforderungsnummer, der Lauf steht auf Wartet und startet beim nächsten Wechsel auf Live vom dann aktuellen Stand neu.
## Eine neuere wartende Anforderung geht vor; ein Lauf einer überholten oder unterdrückten Anforderung kehrt nicht zurück.
## Wiederholte Aufrufe ohne Lauf ändern nichts.
func rueckfall() -> void:
	var lauf: Lauf = juengster_lauf()
	_laeufe.clear()
	_abschluesse_beenden()
	if lauf == null or lauf.nummer != _letzte_nummer or not _warteschlange.is_empty():
		return
	var a: Anforderung = Anforderung.new()
	a.nummer = lauf.nummer
	a.quelle = lauf.quelle
	a.kandidaten = lauf.kandidaten
	a.anlass = lauf.anlass
	a.selbst_gestartet = lauf.selbst_gestartet
	_warteschlange.append(a)


## Legt für die ältesten Anforderungen, höchstens [constant ANFORDERUNGEN_JE_BILD], je einen Fork aus dem Stand von
## [param kern] an, in Aufrufreihenfolge. Ohne Kern oder ohne Fork des Kerns bleibt die Warteschlange unverändert.
func anforderungen_verarbeiten(kern: Kern) -> void:
	if kern == null:
		return
	var verarbeitet: int = 0
	while not _warteschlange.is_empty() and verarbeitet < ANFORDERUNGEN_JE_BILD:
		verarbeitet += 1
		var a: Anforderung = _warteschlange[0]
		var start_s: int = kern.spielzeit_s()
		var seed_wert: int = KernFork.prognose_seed(kern.welt_seed(), start_s, kern.log_laenge())
		var lauf: Lauf = _lauf_anlegen(kern, a, start_s, seed_wert)
		if lauf == null:
			return
		_warteschlange.remove_at(0)
		_laeufe.append(lauf)
		# Sicherheitsnetz für ADR-0006 §4: Mit höchstens einem Lauf (Regel 2) greift die Schleife nie; sie hielte die Obergrenze
		# von LAUF_FORKS_MAX Lauf-Forks auch dann, wenn mehrere Läufe nebeneinander stünden.
		while _laeufe.size() > 1 and _lauf_forks() > LAUF_FORKS_MAX:
			_laeufe.remove_at(0)


## Legt den Basis-Fork und je Kandidat einen Kandidaten-Fork aus dem Stand von [param kern] an, alle mit
## [param seed_wert]. Das Kandidatenkommando geht als Prognose-Kommando in die Kommando-Schnittstelle des eigenen Forks;
## lehnt der Fork es ab, wird dessen Fork verworfen. null, wenn der Kern keinen Fork liefert.
func _lauf_anlegen(kern: Kern, a: Anforderung, start_s: int, seed_wert: int) -> Lauf:
	var basis: KernFork = _fork_anlegen(kern, seed_wert)
	if basis == null:
		return null
	var lauf: Lauf = Lauf.new()
	lauf.nummer = a.nummer
	lauf.quelle = a.quelle
	lauf.kandidaten = a.kandidaten
	lauf.anlass = a.anlass
	lauf.selbst_gestartet = a.selbst_gestartet
	lauf.fork = basis
	lauf.start_s = start_s
	lauf.seed = seed_wert
	lauf.messpunkte_s = _einstellungen.messpunkte_s
	lauf.lohnt_schluessel = _einstellungen.messpunkte_lohnt
	lauf.stufe_klein_pm = _einstellungen.stufe_klein_pm
	lauf.stufe_mittel_pm = _einstellungen.stufe_mittel_pm
	lauf.stufe_gross_pm = _einstellungen.stufe_gross_pm
	lauf.bk_min = _bk_min_lesen()
	if _fork_fabrik.is_valid():
		lauf.brennpunkte = _fork_fabrik.call(basis) as RefCounted
	for kandidat: Kommando in a.kandidaten:
		var fork: KernFork = _fork_anlegen(kern, seed_wert)
		if fork != null and not fork.kommandos.kommando_senden(kandidat).angenommen:
			fork = null
		lauf.kandidaten_forks.append(fork)
		var adapter: RefCounted = null
		if fork != null and _fork_fabrik.is_valid():
			adapter = _fork_fabrik.call(fork) as RefCounted
		lauf.kandidaten_brennpunkte.append(adapter)
		lauf.stufen.append([] as Array)
		lauf.deltas.append([] as Array)
	_quellen_bauen(lauf)
	return lauf


# Baut die Wert-Quellen aller Forks des Laufs, solange sie in der Startsekunde stehen (nach dem Senden der Kandidaten-
# Kommandos, die erst im ersten `bis` wirken): Eine Quelle liest die Startsekunde nur im Konstruktor (Story 020).
func _quellen_bauen(lauf: Lauf) -> void:
	if not _quelle_fabrik.is_valid():
		return
	lauf.basis_quelle = quelle_bauen(lauf.fork)
	for fork: KernFork in lauf.kandidaten_forks:
		lauf.kandidaten_quellen.append(quelle_bauen(fork) if fork != null else null)


# `bk_min` des Hosts; ohne Wert der benannte Rückfall aus dem GDD, mit einer Warnung (einmal).
func _bk_min_lesen() -> int:
	if _bk_min >= 1:
		return _bk_min
	if not _bk_min_gewarnt:
		_bk_min_gewarnt = true
		push_warning("Prognose: bk_min nicht gesetzt, es gilt der GDD-Rückfall %d" % BK_MIN_RUECKFALL)
	return BK_MIN_RUECKFALL


func _fork_anlegen(kern: Kern, seed_wert: int) -> KernFork:
	var fork: KernFork = kern.fork(&"prognose", seed_wert)
	if fork != null:
		_forks_angelegt += 1
	return fork


## Zahl der lebenden Lauf-Forks (Basis-Forks und angenommene Kandidaten-Forks).
func _lauf_forks() -> int:
	var summe: int = 0
	for lauf: Lauf in _laeufe:
		summe += 1
		for fork: KernFork in lauf.kandidaten_forks:
			if fork != null:
				summe += 1
	return summe


## Die Läufe, älteste zuerst.
func laeufe() -> Array[Lauf]:
	return _laeufe


## Zahl der Forks, die die Prognose seit ihrer Anlage erzeugt hat.
func forks_angelegt() -> int:
	return _forks_angelegt


## Lesesicht der Wirtschaft von Besitzer 1 im Fork des Laufs, zum Stand des Forks (nur lesend), über das Register des
## Forks ([LesesichtRegisterLesend], Hook `lesesicht` der Wirtschaft); null ohne Lauf, Fork oder Wirtschaft.
func wirtschaft_lesen(lauf: Lauf) -> Lesesicht:
	if lauf == null or lauf.fork == null:
		return null
	return LesesichtRegisterLesend.new(lauf.fork.register).sicht(SCHLUESSEL_WIRTSCHAFT)
