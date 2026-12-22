## Fortschreiben der Besuchsgrenze im Abschnitt `logbuch` (Zeitraffer-Story 008, TR-zeitraffer-007; GDD
## `zeitraffer-rueckkehr-logbuch.md` Regel 18a, F7 Variablen der Besuchsgrenze, AC-38; ADR-0002 §15, ADR-0005 §7).
##
## Die Klasse hält keinen eigenen Wert: Sie schreibt die vier Grenzwerte sofort in die [LogbuchQuelle] und liest sie von
## dort. Die Zeitpunkte erfährt sie so:
## [br]- „Öffnen“ ausgewertet: Wechsel von [enum ZeitrafferZustand.Zustand] RUHE nach LAUF, AUFHOLEN oder EINSETZEN
##   ([signal ZeitrafferZustand.zustand_geaendert]); nur das Öffnen führt aus RUHE dorthin. Dann gilt
##   `neu_ab_s` := `gesehen_bis_s` und `kasse_neu_ab` := `kasse_gesehen`, bevor der Lauf beginnt. Fehlen die Zeiten
##   (Abschnitt fehlte), gilt vorher `gesehen_bis_s` := `t0`. Zugleich fällt das Kennzeichen „verworfen“ (es gilt je
##   Besuch). `t0` ist [member ZeitrafferZustand.geladen_s], vor dem ersten Öffnen die Spielzeit des ersten
##   Snapshots nach Laden.
## [br]- „Rückkehr-Ansicht erscheint“: Eintritt in RUECKKEHR, oder ohne Halbblatt der Ruf
##   [method rueckkehr_ansicht_erschienen] am Ende der Einsetz-Folge. Dann `gesehen_bis_s` := Zielzeit
##   ([member ZeitrafferZustand.zielzeit_s]) und `kasse_gesehen` := `kasse` von Besitzer 1; einmal je Besuch.
## [br]- „Sichern“: [signal LogbuchQuelle.vor_abgabe] beim Platzschreiben. In RUHE und LOGBUCH (und ohne wartendes
##   Öffnen) `gesehen_bis_s` := Spielzeit des zuletzt hereingereichten Snapshots, `kasse_gesehen` mit; in Lauf, Warten,
##   Aufholen, Einsetzen und Rückkehr still.
##
## `kasse` von Besitzer 1 kommt aus der Lesesicht von Wirtschaft und Abrechnung: ohne injizierten Leser über
## [method Snapshot.sicht] mit [constant SICHT_WIRTSCHAFT] (der Schlüssel muss am `LesesichtPort` angemeldet sein,
## Story simulationskern/073), sonst über [param wirtschaft_leser] in [method _init]; nie über das `LesesichtRegister`. Ist sie nicht lesbar (keine Sicht, kein
## Konto), bleibt `kasse_gesehen` unverändert. `zuletzt_aktiv` des Spielstands spielt hier keine Rolle.
class_name Besuchsgrenze
extends RefCounted

## Besitzer, dessen `kasse` die Grenze mitführt: der Spieler (GDD Regel 18a, „Besitzer 1“).
const BESITZER_SPIELER: int = 1
## Zustandsschlüssel von Wirtschaft und Abrechnung; der Host meldet ihn mit `LesesichtPort.sichten_anmelden` an.
const SICHT_WIRTSCHAFT: StringName = &"wirtschaft"

const _Z := ZeitrafferZustand.Zustand

var _quelle: LogbuchQuelle
var _zustand: ZeitrafferZustand
var _wirtschaft_leser: Callable
var _snapshot: Snapshot = null
# Spielzeit des ersten hereingereichten Snapshots: `t0`, solange noch kein Öffnen ausgewertet ist; -1 davor.
var _erste_spielzeit_s: int = -1
var _oeffnen_ausgewertet: bool = false
# true, sobald in diesem Besuch die Rückkehr-Ansicht erschienen ist; ein neues Öffnen setzt es zurück.
var _gesehen_im_besuch: bool = false


## [param quelle] ist der Abschnitt `logbuch`, [param zustand] die Darstellungsmaschine, deren Wechsel die Grenze
## treiben. [param wirtschaft_leser] ist ein Callable `func(snapshot: Snapshot) -> Lesesicht`, das die Lesesicht von
## Wirtschaft und Abrechnung ([WirtschaftLesesicht]) zum Snapshot liefert, oder `null`, wenn es keine gibt. Ohne
## Leser (Standard) liest die Grenze [code]snapshot.sicht(SICHT_WIRTSCHAFT)[/code].
func _init(quelle: LogbuchQuelle, zustand: ZeitrafferZustand, wirtschaft_leser: Callable = Callable()) -> void:
	_quelle = quelle
	_zustand = zustand
	_wirtschaft_leser = wirtschaft_leser
	_zustand.zustand_geaendert.connect(_bei_wechsel)
	_quelle.vor_abgabe.connect(_bei_sichern)


## Je Bild mit dem [param snapshot], den der besitzende Knoten in diesem Bild gelesen hat; vor
## [method ZeitrafferZustand.bild] aufrufen, damit Rückkehr und Sichern aus dem Snapshot dieses Bildes lesen. Die Klasse
## ruft [method LesesichtPort.snapshot] nie selbst. Solange der Kern in Laden steht, zählt der Snapshot nicht (er zeigt noch
## nicht den geladenen Stand); Sichern bleibt dann bis zum ersten Bild danach still.
func bild(snapshot: Snapshot) -> void:
	if snapshot == null:
		push_error("Besuchsgrenze.bild: kein Snapshot")
		return
	# Nach dem Laden kann der Kern vor dem nächsten Bild sichern; ein Snapshot aus Laden schriebe dann Spielzeit 0.
	if _zustand.kern_laedt():
		_snapshot = null
		return
	_snapshot = snapshot
	if _erste_spielzeit_s < 0:
		_erste_spielzeit_s = snapshot.spielzeit_s


## Lesung für die Entscheidungs-Oberfläche: `neu_ab_s` in Spielsekunden, die Grenze „seit dem letzten Besuch“. Fehlen die
## Zeiten im Abschnitt, gilt `t0` (Spielzeit des geladenen Stands, Regel 18a; vor dem ersten Öffnen die des ersten Snapshots).
func neu_ab_s() -> int:
	if _quelle.zeiten_fehlen():
		return _t0_s()
	return _quelle.neu_ab_s()


## Lesung: `gesehen_bis_s` in Spielsekunden; bei fehlenden Zeiten `t0` wie [method neu_ab_s].
func gesehen_bis_s() -> int:
	if _quelle.zeiten_fehlen():
		return _t0_s()
	return _quelle.gesehen_bis_s()


## true, wenn `kasse_neu_ab` fehlt; dann entfällt die Angabe „Saldo seit letztem Besuch“ (Regel 18a).
func kasse_neu_ab_fehlt() -> bool:
	return _quelle.kasse_neu_ab_fehlt()


## Lesung für die Entscheidungs-Oberfläche: `kasse_neu_ab` (Geld, roh) als `int`, oder `null`, wenn der Wert fehlt
## (unterscheidbar von 0). Saldo seit letztem Besuch = `kasse` − `kasse_neu_ab`.
func kasse_neu_ab() -> Variant:
	if _quelle.kasse_neu_ab_fehlt():
		return null
	return _quelle.kasse_neu_ab()


## Ende der Einsetz-Folge ohne Halbblatt (beide Blöcke leer, Regel 12): die Rückkehr-Ansicht gilt als erschienen.
## Wirkt einmal je Besuch und nur in EINSETZEN oder RUECKKEHR; sonst ohne Wirkung. true, wenn gesetzt wurde.
func rueckkehr_ansicht_erschienen() -> bool:
	var z: ZeitrafferZustand.Zustand = _zustand.zustand()
	if z != _Z.EINSETZEN and z != _Z.RUECKKEHR:
		return false
	return _gesehen_setzen_einmal()


func _bei_wechsel(alt: ZeitrafferZustand.Zustand, neu: ZeitrafferZustand.Zustand) -> void:
	if alt == _Z.RUHE and (neu == _Z.LAUF or neu == _Z.AUFHOLEN or neu == _Z.EINSETZEN):
		_oeffnen()
	elif neu == _Z.RUECKKEHR:
		_gesehen_setzen_einmal()


# Regel 18a: bei „Öffnen“, vor dem Lauf.
func _oeffnen() -> void:
	_gesehen_im_besuch = false
	_oeffnen_ausgewertet = true
	var gesehen: int = _t0_s() if _quelle.zeiten_fehlen() else _quelle.gesehen_bis_s()
	_quelle.zeiten_setzen(gesehen, gesehen)
	# „Ältere Einträge nicht gehalten“ gilt je Besuch („seit dem letzten Besuch“, Edge Cases); die Haltung (Story 009)
	# setzt das Kennzeichen danach gegen das neue `neu_ab_s` wieder.
	_quelle.verworfen_setzen(false)
	# Fehlt `kasse_gesehen`, fehlt auch `kasse_neu_ab` weiter (beide fehlen nur gemeinsam im leeren Abschnitt).
	if not _quelle.kasse_gesehen_fehlt():
		_quelle.kasse_neu_ab_setzen(_quelle.kasse_gesehen())


func _gesehen_setzen_einmal() -> bool:
	if _gesehen_im_besuch:
		return false
	_gesehen_im_besuch = true
	_gesehen_setzen(_zustand.zielzeit_s)
	return true


# Regel 18a: Sichern in Ruhe und Logbuch rückt auf die aktuelle Spielzeit vor; sonst still.
func _bei_sichern() -> void:
	var z: ZeitrafferZustand.Zustand = _zustand.zustand()
	if z != _Z.RUHE and z != _Z.LOGBUCH:
		return
	# Ein Öffnen wartet auf das Ende von Laden: Die Spielzeit ist die des alten Stands, die Grenze steht still.
	if _zustand.oeffnen_wartet() or _snapshot == null:
		return
	_gesehen_setzen(_snapshot.spielzeit_s)


# `gesehen_bis_s` und `kasse_gesehen` rücken nur gemeinsam vor; `neu_ab_s` bleibt.
func _gesehen_setzen(zeit_s: int) -> void:
	var neu_ab: int = _t0_s() if _quelle.zeiten_fehlen() else _quelle.neu_ab_s()
	_quelle.zeiten_setzen(zeit_s, neu_ab)
	var kasse: Variant = _kasse_lesen()
	if kasse == null:
		push_warning("Besuchsgrenze: kasse von Besitzer 1 nicht lesbar; kasse_gesehen bleibt")
		return
	_quelle.kasse_gesehen_setzen(kasse as int)


# `t0` (Regel 18a): Spielzeit des geladenen Stands. Nach einem ausgewerteten Öffnen [member ZeitrafferZustand.geladen_s],
# davor die Spielzeit des ersten Snapshots dieses Laufs (Laden ohne Öffnen, neue Welt); 0 vor dem ersten Bild.
func _t0_s() -> int:
	if _oeffnen_ausgewertet:
		return _zustand.geladen_s
	return maxi(_erste_spielzeit_s, 0)


func _kasse_lesen() -> Variant:
	if _snapshot == null:
		return null
	var roh: Lesesicht = _wirtschaft_leser.call(_snapshot) if _wirtschaft_leser.is_valid() \
			else _snapshot.sicht(SICHT_WIRTSCHAFT)
	var sicht: WirtschaftLesesicht = roh as WirtschaftLesesicht
	if sicht == null or not sicht.hat_konto(BESITZER_SPIELER):
		return null
	return sicht.kasse_von(BESITZER_SPIELER)
