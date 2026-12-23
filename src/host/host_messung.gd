## Verdrahtung der Test-Messung im Host (GDD `test-messung.md` Regel 3; ADR-0005 §7, ADR-0002 §15/§16, ADR-0003 §2).
##
## Die Messung ist eine Messschicht auf der Host-Seite: Sie liest je Bild den [KernStatus] und die Nachweis-Lesesicht und
## schreibt nur in den eigenen Abschnitt `messung` ([MessungQuelle]). Auslöser eines Besuchssatzes:
## - Öffnen des Kerns (neuer Wert von [member KernStatus.oeffnen_seit]), auch beim Laden;
## - Live nach einer bestätigten neuen Welt ([method welt_angelegt], nach `laden(neue_welt_wert())` der Gründung);
## - ein geladener Import ([method import_geladen]), auch wenn der Kern dabei kein Öffnen meldet.
## Je Laden oder Weltstart entsteht höchstens ein Satz: Ein Öffnen nach dem Auslöser löst den ausstehenden Satz ab. Der
## Merker liegt im Laufzustand, nicht im Abschnitt. Der Host ruft [method bild] in jedem Bild, auch beim Nachholen, damit der
## Satz vor dem Sicherungspunkt am Ende des Nachholens steht.
class_name HostMessung
extends RefCounted


## Inhalt von „Messung teilen“: der `LWME`-Text und der Name der Datei.
class TeilenText extends RefCounted:
	var dateiname: String = ""
	var text: String = ""


## Zustand des Kerns, in dem ein ausstehender Satz geschrieben wird.
const ZUSTAND_LIVE: StringName = &"live"

var _quelle: MessungQuelle = null
var _besuche: MessungBesuche = null
var _eingriffe: MessungEingriffe = null
var _ausstehend: bool = false
var _gruendung: bool = false
## Kern und Nachweis für [method host_bild]; `null` im Baustein-Test.
var _kern: Kern = null
var _nachweis: Nachweis = null
var _uhr: Callable = Callable()
# Für [method teilen]: Offset der Ortszeit in Minuten und `test_tage`.
var _offset_min: Callable = Callable()
var _test_tage: int = 0
var _gelesen_s: int = -1
var _gelesen_zustand: StringName = &""


## Baut die Messung des Hosts aus den Klasse-B-[param einstellungen]: Quelle mit Grenzen und Schalter, Wanduhr aus
## [param uhr], Offset und Build-Kennung aus [param eingaenge], `hub_pm` und Regionen des Spielers aus der
## Investitionen-Lesesicht des Kerns (fehlt sie, gilt 0), `person` aus dem Zufall des Hosts (nie aus dem Kern).
static func fuer_host(einstellungen: MessungEinstellungen, uhr: HostUhr, eingaenge: HostEingaenge, kern: Kern,
		nachweis: Object) -> HostMessung:
	var quelle: MessungQuelle = MessungQuelle.new(einstellungen.grenzen(), einstellungen.aktiv)
	# Lambdas halten [param uhr] und [param eingaenge]; ein Methoden-Callable hielte das Objekt nicht am Leben.
	var wand: Callable = func() -> int: return uhr.jetzt_s()
	var build: Callable = func() -> String: return eingaenge.build_kennung()
	quelle.wanduhr_setzen(wand)
	var eingaben: Callable = func() -> MessungBesuche.Eingaben:
		var e: MessungBesuche.Eingaben = MessungBesuche.Eingaben.new()
		e.wand_utc_s = wand.call()
		e.offset_min = eingaenge.zeitzone_versatz_s() / 60
		e.build_kennung = build.call()
		var b: InvestitionenLesesicht.BesitzerSicht = _investitionen(kern)
		e.hub_pm = b.hub_pm if b != null else 0
		e.regionen = b.regionen.size() if b != null else 0
		return e
	var person: Callable = func() -> int:
		var z: RandomNumberGenerator = RandomNumberGenerator.new()
		z.randomize()
		return z.randi()
	# Regel 5: Flag des Ablage-Eintrags der Prognose; ohne Prognose oder Eintrag 0. Je Aufruf gelesen, weil der Host die
	# Prognose anmeldet und ihre Ablage beim Laden ersetzt.
	var vollstaendig: Callable = func(id: int) -> int:
		var p: Prognose = kern.prognose as Prognose if kern != null else null
		var e: PrognoseAblage.Eintrag = p.ablage().eintrag(id) if p != null else null
		return 1 if e != null and e.vollstaendig else 0
	# Der Kern hält seinen Port nicht; die Lambda holt ihn je Aufruf.
	var log_lesen: Callable = Callable()
	if kern != null:
		log_lesen = func(ab_index: int, max_n: int) -> Array[LogEintrag]: return kern.lesesicht_port().log_lesen(ab_index, max_n)
	var h: HostMessung = HostMessung.new(quelle, eingaben, person, build, vollstaendig, log_lesen)
	h._kern = kern
	h._nachweis = nachweis as Nachweis
	h._uhr = wand
	h._offset_min = func() -> int: return eingaenge.zeitzone_versatz_s() / 60
	h._test_tage = einstellungen.test_tage
	return h


## Einmal je Bild im Host und nach jedem Sichtbarkeitswechsel: Status jedes Mal, die Nachweis-Lesesicht höchstens einmal
## je Wanduhrsekunde oder bei einem Zustandswechsel des Kerns (die Sicht baut alle Fenster neu).
func host_bild() -> void:
	if _kern == null:
		return
	var status: KernStatus = _kern.kern_status()
	var sicht: NachweisLesesicht = null
	var s: int = int(_uhr.call()) if _uhr.is_valid() else 0
	if _nachweis != null and (s != _gelesen_s or status.zustand != _gelesen_zustand):
		_gelesen_s = s
		_gelesen_zustand = status.zustand
		sicht = _nachweis.lesesicht() as NachweisLesesicht
	bild(status, sicht)


static func _investitionen(kern: Kern) -> InvestitionenLesesicht.BesitzerSicht:
	if kern == null:
		return null
	var register: LesesichtRegister = kern.lesesicht_register()
	var ls: InvestitionenLesesicht = register.sicht(&"investitionen") as InvestitionenLesesicht if register != null else null
	return ls.besitzer_sicht(KommandoDienst.BESITZER_SPIELER) if ls != null else null


## [param eingaben] liefert `MessungBesuche.Eingaben` (Wanduhr, Offset, Build, Stilmaß, Regionen), [param person] das
## Pseudonym, [param build_kennung] die Kennung des Builds, [param vollstaendig] `func(id: int) -> int` aus der
## Prognose-Ablage und [param log_lesen] den Leseweg `LesesichtPort.log_lesen` (ungültig: kein Status 3).
func _init(quelle: MessungQuelle, eingaben: Callable, person: Callable, build_kennung: Callable, vollstaendig: Callable,
		log_lesen: Callable) -> void:
	_quelle = quelle
	_besuche = MessungBesuche.new(quelle, eingaben, person)
	# Der Besuchssatz der neuen Welt steht schon im Wert des Gründungsplatzes (ADR-0002 §15, Nachtrag 2026-12-22).
	# Schwache Referenz: Die Quelle hält die Lambda, die Besuche halten die Quelle; ein starker Griff wäre ein Kreis.
	var besuche: WeakRef = weakref(_besuche)
	quelle.neue_welt_besuch_setzen(func(s: MessungStand) -> void:
		var b: MessungBesuche = besuche.get_ref() as MessungBesuche
		if b != null:
			b.besuch_in_stand(s))
	_eingriffe = MessungEingriffe.new(quelle, build_kennung, vollstaendig, log_lesen)


## Text und Dateiname für „Messung teilen“ von jetzt (Story 011; GDD Regel 12). Beide nutzen dieselbe Wanduhrzeit. Nur
## nach [method fuer_host]; sonst `null`.
func teilen() -> TeilenText:
	if not _uhr.is_valid():
		return null
	var utc_s: int = _uhr.call()
	var offset_min: int = _offset_min.call()
	var t: TeilenText = TeilenText.new()
	t.dateiname = LwmeText.dateiname(utc_s, offset_min)
	t.text = LwmeText.bauen(_quelle.stand(), utc_s, offset_min, _test_tage)
	return t


## Die Quelle des Abschnitts.
func quelle() -> MessungQuelle:
	return _quelle


## Eine neue Welt ist bestätigt. Ihr Besuchssatz steht schon im Wert des Gründungsplatzes ([method MessungQuelle.neue_welt_wert],
## ADR-0002 §15, Nachtrag 2026-12-22); ein Öffnen, das der Kern bis zum ersten Bild in Live meldet, zählt nicht (Regel 3).
func welt_angelegt() -> void:
	_ausstehend = false
	_gruendung = true


## Ein Import ist geladen; der Satz folgt mit dem Öffnen des Kerns oder beim nächsten Bild im Zustand Live.
func import_geladen() -> void:
	_ausstehend = true


## Einmal je Bild: Öffnen prüfen, ausstehenden Satz schreiben, Eingriffe aus [param sicht] übernehmen ([param sicht]
## darf `null` sein, wenn kein Nachweis angemeldet ist).
func bild(status: KernStatus, sicht: NachweisLesesicht) -> void:
	if status != null:
		if _gruendung:
			_besuche.oeffnen_merken(status)
			if status.zustand == ZUSTAND_LIVE:
				_gruendung = false
		elif _besuche.status_pruefen(status):
			_ausstehend = false
		elif _ausstehend and status.zustand == ZUSTAND_LIVE:
			_ausstehend = false
			_besuche.besuch_aus_eingaben()
	if sicht != null:
		_eingriffe.lesesicht_pruefen(sicht)
