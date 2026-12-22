## Gründung des Produktionshosts (einstieg/006 Zusatz; ADR-0002 §16 und §17, ADR-0003 §2). Die [SpeicherBruecke] nimmt
## ihre [SpielstandGruendung] schon im Konstruktor, Adapter, Uhr und der Zustand "Ohne Speicher" stehen aber erst
## später fest (Adapter im Start, L10 nach dem Laden). Diese Hülle ist die Gründung der Brücke und baut die echte
## [SpielstandGruendung] erst beim Anlegen der Welt: `ohne_speicher` ist wahr, wenn der Spielstand dann "Ohne Speicher"
## meldet. Die Sicherungsnummern kommen vom Platzschreiber des Spielstands, damit die neue Welt über die bestehende
## hinauszählt (GDD Spielstand Regel 1); ohne ihn (leerer Speicher, Laden gescheitert, L10) sind sie
## [constant SicherungRegeln.UNGUELTIG].
## Sicherheit der Basisklasse: `SpielstandGruendung._init` liest mit null Adapter und null Uhr nur `spielstand.auftraege()`;
## alle öffentlichen Methoden der Basis (`welt_anlegen`, `sichtbare_zeit_setzen`,
## `frist_bild_max_setzen`, `offen`) sind hier überschrieben,
## die übrigen Funktionen der Basis sind privat und ungerufen.
class_name HostGruendung
extends SpielstandGruendung

var _spiel: Spielstand
var _roh_adapter: SpeicherAdapter = null
var _roh_uhr: UhrPort = null
var _frist_ms: int
var _echt: SpielstandGruendung = null
var _zeit_ms: int = 0
var _bild_max_ms: int = -1


func _init(spielstand: Spielstand, platz_frist_ms: int) -> void:
	super._init(spielstand, null, null, platz_frist_ms)
	_spiel = spielstand
	_frist_ms = platz_frist_ms


## Bindet Adapter und Uhr des Starts. Vor dem Binden lehnt [method welt_anlegen] ab (-1).
func binden(adapter: SpeicherAdapter, uhr: UhrPort) -> void:
	_roh_adapter = adapter
	_roh_uhr = uhr


## Legt eine neue Welt an: baut die echte [SpielstandGruendung] mit dem Stand "Ohne Speicher" von jetzt und gibt ihr den
## Auftrag. -1 vor [method binden] oder bei offener Gründung. [signal welt_angelegt] kommt von der echten Gründung.
func welt_anlegen(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
	if _roh_adapter == null or _roh_uhr == null or (_echt != null and _echt.offen()):
		return -1
	var nummern: Array[int] = [SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG]
	if _spiel.platz_schreiber() != null:
		nummern = _spiel.platz_schreiber().nummern()
	_echt = SpielstandGruendung.new(_spiel, _roh_adapter, _roh_uhr, _frist_ms, nummern[0], nummern[1],
			_spiel.status() == SpeicherStatus.Wert.OHNE_SPEICHER)
	_echt.welt_angelegt.connect(func(id: int, ergebnis: StringName) -> void: welt_angelegt.emit(id, ergebnis))
	_echt.frist_bild_max_setzen(_bild_max_ms)
	_echt.sichtbare_zeit_setzen(_zeit_ms)
	return _echt.welt_anlegen(abschnitte, kopf)


## Merkt den Zähler sichtbarer Zeit und reicht ihn an die offene Gründung weiter.
func sichtbare_zeit_setzen(ms: int) -> void:
	_zeit_ms = ms
	if _echt != null:
		_echt.sichtbare_zeit_setzen(ms)


## Merkt `frist_bild_max_ms` (Klasse B) und reicht ihn an die offene und jede spätere Gründung weiter.
func frist_bild_max_setzen(ms: int) -> void:
	_bild_max_ms = ms
	if _echt != null:
		_echt.frist_bild_max_setzen(ms)


## Ist eine Gründung offen?
func offen() -> bool:
	return _echt != null and _echt.offen()
