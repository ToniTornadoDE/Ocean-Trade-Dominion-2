## Prüft die iOS-Erkennung des Hosts (einstieg/008; ADR-0009 §6). Außerhalb des Web-Builds gibt es keine Browser-Brücke:
## Die Erkennung liefert `false` und ruft nichts. Der Ausdruck selbst läuft im Chromium-Lauf (`?szene=einstieg_produkt`).
extends GdUnitTestSuite


func test_ausserhalb_des_web_liefert_die_erkennung_false() -> void:
	assert_bool(OS.has_feature("web")).is_false()
	assert_bool(HostIos.erkennen()).is_false()


func test_ausdruck_nennt_die_drei_wege_aus_der_adr() -> void:
	assert_str(HostIos.AUSDRUCK).contains("navigator.standalone")
	assert_str(HostIos.AUSDRUCK).contains("iPhone|iPad|iPod")
	assert_str(HostIos.AUSDRUCK).contains("maxTouchPoints > 1")
