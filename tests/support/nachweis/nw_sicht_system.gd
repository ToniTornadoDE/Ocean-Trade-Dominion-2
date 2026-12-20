## Leerstub eines Fachsystems, dessen Hook [method lesesicht] eine feste Lesesicht liefert (Story nachweis/002).
## Damit liest der Nachweis ein Double über [method LesesichtRegister.sicht] wie jede echte Lesesicht (ADR-0005 §3).
## Per `preload` laden; kein `class_name`.
extends TestSystemBasis

var _sicht: Lesesicht


## [param schluessel_] ist der Zustandsschlüssel des echten Systems, [param sicht] die Sicht, die der Hook liefert.
func _init(schluessel_: StringName, sicht: Lesesicht) -> void:
	super._init(schluessel_)
	_sicht = sicht


func lesesicht(_register: LesesichtRegister) -> Lesesicht:
	return _sicht
