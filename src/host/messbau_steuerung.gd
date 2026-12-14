## Steuerung des Messbaus: Einziger Aufrufer des Messbau-Seams `zeichnen_erzwingen` außerhalb von
## `KarteSeams` (ADR-0003 §1, ADR-0008 §6 und §7, ADR-0007 §5).
##
## Der Host erzeugt die Steuerung nur, wenn das Feature-Tag `messbau` gesetzt ist; im Spieler-Lauf gibt
## es sie nicht und damit keinen Aufrufer. Die Steuerung liest weder Tags noch `KernEinstellungen` und
## ruft keine Testbau-Seams: Sie reicht nur das erzwungene Zeichnen weiter.
##
## Offen: `KarteSeams` liefert das Epic Karte. Bis dahin ist der Parameter als [RefCounted] typisiert und
## der Aufruf dynamisch; die Tests übergeben einen Fake mit derselben Methode. Mit dem Epic wird der
## Typ auf `KarteSeams` gesetzt (Vermerk technical-director 2026-12-14).
class_name MessbauSteuerung
extends RefCounted

var _karte_seams: RefCounted


## [param karte_seams] ist das Seam-Objekt der Karte (`KarteSeams`); es darf nicht `null` sein.
func _init(karte_seams: RefCounted) -> void:
	assert(karte_seams != null, "MessbauSteuerung braucht KarteSeams")
	_karte_seams = karte_seams


## Schaltet das erzwungene Zeichnen der Karte ein oder aus und reicht den Aufruf unverändert weiter.
func zeichnen_erzwingen(an: bool) -> void:
	_karte_seams.call(&"zeichnen_erzwingen", an)
