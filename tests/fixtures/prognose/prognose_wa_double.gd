## `WA-Double` der Prognose (GDD prognose.md, Doubles und Fixtures): Lesesicht von Wirtschaft und Abrechnung im
## Fork. Liefert `wert_kumuliert(erloes|betriebsergebnis, t)` je Fork und Sekunde nach Skript oder linear;
## `wert_gueltig` ist einstellbar, Sättigung lässt sich erzwingen.
extends PrognoseWertQuelle

const SEKUNDEN_JE_TAG: int = 86_400

# Skript: Art auf (Sekunde auf Wert). Es gewinnt vor der linearen Verteilung.
var _skript: Dictionary = {}
var _linear: bool = false
var _erloes_tag: int = 0
var _betrieb_tag: int = 0
var _start_s: int = 0
var _ungueltig: Dictionary = {}
var _fehler: Fehlerzaehler = Fehlerzaehler.new()


## Linear nach den Tagesmitteln: Erlös `rund_div(erloes_tag · (t − start_s), 86 400)`, Betriebsergebnis Erlös
## minus `rund_div(betrieb_tag · (t − start_s), 86 400)`; vor und bei `start_s` ist der Wert 0.
static func linear(erloes_tag: int, betrieb_tag: int, start_s: int) -> PrognoseWertQuelle:
	var d: PrognoseWertQuelle = (load("res://tests/fixtures/prognose/prognose_wa_double.gd") as GDScript).new()
	d._linear = true
	d._erloes_tag = erloes_tag
	d._betrieb_tag = betrieb_tag
	d._start_s = start_s
	return d


## Nach Skript: `werte` ist `{art: {sekunde: wert}}`; nicht genannte Sekunden liefern 0.
static func skript(werte: Dictionary) -> PrognoseWertQuelle:
	var d: PrognoseWertQuelle = (load("res://tests/fixtures/prognose/prognose_wa_double.gd") as GDScript).new()
	d._skript = werte.duplicate(true)
	return d


## Markiert `art` zur Sekunde `t` als gesättigt (`wert_gueltig` falsch).
func saettigen(art: StringName, t: int) -> void:
	_ungueltig[[art, t]] = true


func wert_kumuliert(art: StringName, t: int) -> int:
	if _skript.has(art) and (_skript[art] as Dictionary).has(t):
		return (_skript[art] as Dictionary)[t]
	if not _linear or t <= _start_s:
		return 0
	var dt: int = t - _start_s
	var erloes: int = Festkomma.rund_div(_erloes_tag * dt, SEKUNDEN_JE_TAG, _fehler)
	if art == PrognoseWertQuelle.ART_ERLOES:
		return erloes
	return erloes - Festkomma.rund_div(_betrieb_tag * dt, SEKUNDEN_JE_TAG, _fehler)


func wert_gueltig(art: StringName, t: int) -> bool:
	return not _ungueltig.has([art, t])
