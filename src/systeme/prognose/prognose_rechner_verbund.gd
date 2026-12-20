## Rechner der Prognose im Planer (Story 012; GDD prognose.md Regel 11, ADR-0006 §1): Der [RechenPlaner] hat genau einen
## Prognose-Platz. Dieser Verbund füllt ihn und legt die Reihenfolge innerhalb der Prognose fest: zuerst die Abschlüsse, der
## älteste (kleinste Eingriffs-ID) zuerst, danach der sichtbare Lauf. Was ein Rechner nicht verbraucht, geht an den nächsten.
## Die Aufteilung zwischen Hauptverlauf, Kodieren, Prognose und Kontrollverläufen bleibt beim Planer; der Verbund hat kein
## eigenes Budget und keine Uhr. Er rechnet nur, wenn der Planer ihn aufruft, also nur in einer zugeteilten Scheibe.
## Der Platz im Planer heißt [code]RechenPlaner.PrognoseRechner[/code] (die Schnittstelle); ein globales `PrognoseRechner` ginge nicht,
## weil es den Namen der inneren Klasse verdeckt. Die Abschlüsse selbst folgen mit Story 013.
class_name PrognoseRechnerVerbund
extends RechenPlaner.PrognoseRechner

var _lauf: RechenPlaner.PrognoseRechner
# Eingriffs-ID zu Abschluss-Rechner; Schlüssel stets aufsteigend sortiert in `_ids`.
var _abschluesse: Dictionary = {}
var _ids: Array[int] = []


## [param lauf] ist der Rechner des sichtbaren Laufs, meist ein [PrognoseLaufRechner].
func _init(lauf: RechenPlaner.PrognoseRechner) -> void:
	_lauf = lauf


## Meldet den Abschluss der Eingriffs-ID [param eingriffs_id] an. Ein Abschluss mit derselben ID wird ersetzt.
func abschluss_setzen(eingriffs_id: int, rechner: RechenPlaner.PrognoseRechner) -> void:
	if not _abschluesse.has(eingriffs_id):
		_ids.append(eingriffs_id)
		_ids.sort()
	_abschluesse[eingriffs_id] = rechner


## Nimmt den Abschluss der Eingriffs-ID [param eingriffs_id] heraus (fertig oder abgelegt). Unbekannte IDs tun nichts.
func abschluss_entfernen(eingriffs_id: int) -> void:
	_abschluesse.erase(eingriffs_id)
	_ids.erase(eingriffs_id)


## Die Eingriffs-IDs der angemeldeten Abschlüsse, aufsteigend.
func abschluss_ids() -> Array[int]:
	return _ids.duplicate()


## Zahl der angemeldeten Abschlüsse.
func abschluss_zahl() -> int:
	return _ids.size()


## Wahr, wenn ein Abschluss oder der sichtbare Lauf Arbeit hat.
func hat_arbeit() -> bool:
	return _abschluss_hat_arbeit() or _lauf.hat_arbeit()


## Rechnet zuerst die Abschlüsse, den ältesten zuerst, dann den sichtbaren Lauf, mit höchstens [param budget_us]. Gibt die
## verbrauchten Mikrosekunden zurück (nie mehr als das Budget).
func rechnen(budget_us: int) -> int:
	var rest: int = budget_us
	for id: int in _ids.duplicate():
		if rest <= 0:
			break
		var abschluss: RechenPlaner.PrognoseRechner = _abschluesse[id]
		if abschluss.hat_arbeit():
			rest -= _verbrauch(abschluss, rest)
	if rest > 0 and _lauf.hat_arbeit():
		rest -= _verbrauch(_lauf, rest)
	return budget_us - maxi(0, rest)


## Wahr, wenn der sichtbare Lauf seine erste Stufe hat oder nur Abschlüsse laufen (der Lauf also keine Arbeit hat). Die
## Erstanzeige gilt je Lauf: Mit dem Neustart steht der neue Lauf wieder vor seiner ersten Stufe.
func erstanzeige() -> bool:
	if _lauf.erstanzeige():
		return true
	return not _lauf.hat_arbeit() and _abschluss_hat_arbeit()


## Rückfall nach Nachholen: Lauf und alle Abschlüsse verwerfen ihre Forks.
func verwerfen() -> void:
	_lauf.verwerfen()
	for id: int in _ids.duplicate():
		var abschluss: RechenPlaner.PrognoseRechner = _abschluesse[id]
		abschluss.verwerfen()


func _abschluss_hat_arbeit() -> bool:
	for id: int in _ids.duplicate():
		var abschluss: RechenPlaner.PrognoseRechner = _abschluesse[id]
		if abschluss.hat_arbeit():
			return true
	return false


# Ruft den Rechner mit dem Budget auf und begrenzt den gemeldeten Verbrauch auf 0 bis Budget.
func _verbrauch(rechner: RechenPlaner.Rechner, budget_us: int) -> int:
	return clampi(rechner.rechnen(budget_us), 0, budget_us)
