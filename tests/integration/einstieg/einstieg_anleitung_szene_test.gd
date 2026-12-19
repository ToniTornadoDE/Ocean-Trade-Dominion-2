## Prüft die Web-Testszene der Installationsanleitung headless (einstieg/008): Route, Aufbau und Tipp. Die Konsolenzeilen und
## die Bilder belegt der Chromium-Lauf (`?szene=einstieg_anleitung&ua=ios|allgemein`).
extends GdUnitTestSuite

const SZENE: String = "res://tests/web/einstieg_anleitung_test.tscn"
const WebGeruest: GDScript = preload("res://tests/web/testgeruest_web.gd")


func test_parameter_wird_exakt_gelesen() -> void:
	assert_str(WebGeruest.parameter("?szene=x&ua=ios", "ua")).is_equal("ios")
	assert_str(WebGeruest.parameter("?szene=x&uaa=ios", "ua")).is_equal("")
	assert_str(WebGeruest.parameter("?szene=x&ua=", "ua")).is_equal("")
	assert_str(WebGeruest.parameter("?ua=allgemein", "ua")).is_equal("allgemein")


func test_produktroute_startet_den_host_ohne_weiteren_parameter() -> void:
	assert_str(WebGeruest.waehle_szene("?szene=einstieg_produkt")).is_equal("res://src/host/host.tscn")


func test_route_fuehrt_zur_szene_mit_beiden_ua_werten() -> void:
	for suche: String in ["?szene=einstieg_anleitung&ua=ios", "?ua=allgemein&szene=einstieg_anleitung"]:
		assert_str(WebGeruest.waehle_szene(suche)).is_equal(SZENE)


func test_szene_zeigt_die_anleitung_mit_einem_knopf_und_oeffnet_nach_dem_tipp_das_blatt() -> void:
	var szene: Node = load(SZENE).instantiate()
	add_child(szene)
	auto_free(szene)
	var anleitung: Anleitung = szene.anleitung()
	assert_object(anleitung).is_not_null()
	assert_int(anleitung.knoepfe().size()).is_equal(1)
	# Außerhalb des Web gibt es keine Suche: allgemeiner Text.
	assert_str(anleitung.variante()).is_equal("allgemein")
	anleitung.knoepfe()[0].pressed.emit()
	var einstieg: Einstieg = szene.einstieg()
	assert_int(einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
	assert_bool(szene.ist_fertig()).is_true()
