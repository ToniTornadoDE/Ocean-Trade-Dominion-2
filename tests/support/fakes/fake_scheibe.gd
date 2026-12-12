## Zählende Fake-Scheibe (ADR-0008 §3, Story 009).
##
## Arbeitet ereigniszählend, nicht zeitmessend: messen_us() liefert eine
## virtuelle Zeit, die je Aufruf und je gemeldetem Ereignis um einen vom Test
## gesetzten Betrag wächst. Sie liest keine echte Uhr; zwei Läufe mit gleicher
## Einstellung liefern dieselbe Folge (Kern AC-30).
class_name FakeScheibe
extends ScheibenPort

## Virtuelle Zeit in Mikrosekunden.
var _jetzt_us: int = 0
## Zuwachs je Aufruf von messen_us().
var _je_aufruf_us: int = 100
## Zuwachs je gemeldetem Ereignis.
var _je_ereignis_us: int = 0
## Fester Budgetwert.
var _budget_us: int = 8667
## Gemeldeter Drosselzustand.
var _gedrosselt: bool = false


## Erzeugt eine Scheibe mit Budget und Zuwachs je Aufruf; beide vom Test gewählt.
func _init(budget_us_wert: int = 8667, je_aufruf_us: int = 100, je_ereignis_us: int = 0) -> void:
	_budget_us = budget_us_wert
	_je_aufruf_us = je_aufruf_us
	_je_ereignis_us = je_ereignis_us


## Liefert das feste Budget.
func budget_us() -> int:
	return _budget_us


## Liefert die virtuelle Zeit; sie wächst je Aufruf um den eingestellten Betrag.
func messen_us() -> int:
	_jetzt_us += _je_aufruf_us
	return _jetzt_us


## Liefert den eingestellten Drosselzustand.
func gedrosselt() -> bool:
	return _gedrosselt


## Meldet [param anzahl] verarbeitete Ereignisse; die virtuelle Zeit wächst um je_ereignis_us je Ereignis.
func ereignis_melden(anzahl: int = 1) -> void:
	_jetzt_us += _je_ereignis_us * anzahl


## Setzt den Drosselzustand.
func gedrosselt_setzen(wert: bool) -> void:
	_gedrosselt = wert


## Setzt das feste Budget.
func budget_setzen(wert_us: int) -> void:
	_budget_us = wert_us


## Setzt Zuwachs je Aufruf und je Ereignis.
func zuwachs_setzen(je_aufruf_us: int, je_ereignis_us: int) -> void:
	_je_aufruf_us = je_aufruf_us
	_je_ereignis_us = je_ereignis_us


## Setzt die virtuelle Zeit zurück auf 0.
func zuruecksetzen() -> void:
	_jetzt_us = 0
