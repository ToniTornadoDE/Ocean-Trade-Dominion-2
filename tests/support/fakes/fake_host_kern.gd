## Fake-Kern für Host-Tests: hält das Budget der Scheibe je Bild fest, lässt `arbeit_offen` und die
## Ereigniszahl der letzten Scheibe vom Test setzen. Geteilt von `host_leerlauf_test` und `host_dienste_test`.
class_name FakeHostKern
extends Kern

## Scheiben, deren Budget `bild()` festhält; vom Test gesetzt.
var scheiben: HostScheiben
## Wert von `arbeit_offen()`.
var offen: bool = false
## Wert, auf den `bild()` den Status umschaltet; `null` lässt ihn.
var offen_nach_bild: Variant = null
## Budget der Scheibe zu Beginn jedes `bild()`-Aufrufs in µs.
var budgets_us: Array[int] = []
## Rückgabe von `ereignisse_letzte_scheibe()`.
var ereignisse: int = 0


func _init() -> void:
	super._init(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(), null, KernEinstellungen.new())


func bild() -> void:
	budgets_us.append(scheiben.budget_us())
	if offen_nach_bild != null:
		offen = offen_nach_bild


func arbeit_offen() -> bool:
	return offen


func ereignisse_letzte_scheibe() -> int:
	return ereignisse
