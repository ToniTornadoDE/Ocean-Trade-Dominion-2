## Lädt die echten Unicode-Tabellen der Namen für Tests, die Fachsysteme über [HostSysteme] bauen (identitaet/007).
class_name UnicodeFixture
extends RefCounted


## Die geprüften Tabellen aus [constant UnicodeNamen.PFAD_TABELLEN]; bei einem Fehler `null` und ein Fehlerprotokoll.
static func tabellen() -> UnicodeTabellen:
	var p: UnicodeTabellen.Pruefung = UnicodeTabellen.aus_text(FileAccess.get_file_as_string(UnicodeNamen.PFAD_TABELLEN))
	if not p.ok():
		push_error("UnicodeFixture: Tabellen ungültig: %s" % [p.fehler])
	return p.tabellen
