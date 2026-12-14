## [HostScheiben], die jede Meldung an die Drosselung festhalten und dann weiterreichen.
## Geteilt von `host_leerlauf_test` und `host_kern_ereignisse_test`.
class_name FakeAufzeichnendeScheiben
extends HostScheiben

## Je Messung ein Paar (Scheibenzeit in µs, Ereignisse).
var meldungen: Array[Vector2i] = []
## Nur die Ereigniszahlen der Messungen in Reihenfolge.
var ereignisse: Array[int] = []


func scheibe_gemessen(scheibe_us: int, ereignisse_: int) -> void:
	meldungen.append(Vector2i(scheibe_us, ereignisse_))
	ereignisse.append(ereignisse_)
	super.scheibe_gemessen(scheibe_us, ereignisse_)
