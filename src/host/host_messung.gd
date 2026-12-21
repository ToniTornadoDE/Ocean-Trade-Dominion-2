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

## Zustand des Kerns, in dem ein ausstehender Satz geschrieben wird.
const ZUSTAND_LIVE: StringName = &"live"

var _quelle: MessungQuelle = null
var _besuche: MessungBesuche = null
var _eingriffe: MessungEingriffe = null
var _ausstehend: bool = false


## [param eingaben] liefert `MessungBesuche.Eingaben` (Wanduhr, Offset, Build, Stilmaß, Regionen), [param person] das
## Pseudonym, [param build_kennung] die Kennung des Builds, [param vollstaendig] `func(id: int) -> int` aus der
## Prognose-Ablage und [param log_lesen] den Leseweg `LesesichtPort.log_lesen` (ungültig: kein Status 3).
func _init(quelle: MessungQuelle, eingaben: Callable, person: Callable, build_kennung: Callable, vollstaendig: Callable,
		log_lesen: Callable) -> void:
	_quelle = quelle
	_besuche = MessungBesuche.new(quelle, eingaben, person)
	_eingriffe = MessungEingriffe.new(quelle, build_kennung, vollstaendig, log_lesen)


## Die Quelle des Abschnitts.
func quelle() -> MessungQuelle:
	return _quelle


## Eine neue Welt ist bestätigt; der Satz folgt beim nächsten Bild im Zustand Live.
func welt_angelegt() -> void:
	_ausstehend = true


## Ein Import ist geladen; der Satz folgt mit dem Öffnen des Kerns oder beim nächsten Bild im Zustand Live.
func import_geladen() -> void:
	_ausstehend = true


## Einmal je Bild: Öffnen prüfen, ausstehenden Satz schreiben, Eingriffe aus [param sicht] übernehmen ([param sicht]
## darf `null` sein, wenn kein Nachweis angemeldet ist).
func bild(status: KernStatus, sicht: NachweisLesesicht) -> void:
	if status != null:
		if _besuche.status_pruefen(status):
			_ausstehend = false
		elif _ausstehend and status.zustand == ZUSTAND_LIVE:
			_ausstehend = false
			_besuche.besuch_aus_eingaben()
	if sicht != null:
		_eingriffe.lesesicht_pruefen(sicht)
