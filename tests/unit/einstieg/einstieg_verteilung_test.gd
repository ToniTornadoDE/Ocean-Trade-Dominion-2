## Prüft [Verteilung] und [Einstieg] (einstieg/004, AC-1 bis AC-3; GDD Einstieg Regel 2, AC-2):
## Zuordnung L1 bis L10 und L12 je Tab und App auf Bildschirm, Zustand und Knöpfe; genau ein Wechsel je Start.
extends GdUnitTestSuite

const FakeSpeicherKlasse: GDScript = preload("res://tests/support/fakes/fake_speicher.gd")

const ALLE: Array[StringName] = [&"L1", &"L2", &"L3", &"L4", &"L5", &"L6", &"L7", &"L8", &"L9", &"L10", &"L12"]


## `true`, wenn der Code in diesem Modus vorkommen darf (GDD Regel 2: L2 nur App, L3 nur Tab).
func _gueltig(code: StringName, app: bool) -> bool:
	if code == &"L2":
		return app
	if code == &"L3":
		return not app
	return true


func _ergebnis(code: StringName) -> LadeErgebnis:
	var le: LadeErgebnis = LadeErgebnis.new()
	le.code = code
	return le


## Ein Einstieg am Fake-Speicher, mit Ladebildschirm; liefert [Einstieg, Ladebildschirm, SpeicherPort, Array der Wahlen].
func _aufbau(ist_app: bool) -> Array:
	var speicher: SpeicherPort = auto_free(FakeSpeicherKlasse.new())
	var bild: Ladebildschirm = Ladebildschirm.new()
	bild.einrichten(LadebildschirmWerte.aus_text(
			FileAccess.get_file_as_string("res://assets/data/darstellung/ladebildschirm.json")))
	bild.verdrahten(speicher.geladen)
	add_child(bild)
	var einstieg: Einstieg = Einstieg.new()
	einstieg.ist_app = ist_app
	einstieg.ladebildschirm_verdrahten(bild.beendet)
	var wahlen: Array = []
	einstieg.bildschirm_gewaehlt.connect(func(w: Verteilung.Wahl) -> void: wahlen.append(w))
	return [einstieg, bild, speicher, wahlen]


# AC-1: Bildschirm und Zustand je Zeile der Tabelle, in Tab und App.
func test_ac1_bildschirm_und_zustand_je_zeile_in_tab_und_app() -> void:
	var erwartet: Dictionary = {
		&"L1": [Verteilung.Bildschirm.KARTE, &"bereit"],
		&"L2": [Verteilung.Bildschirm.GRUENDUNGSBLATT, &"gruendung"],
		&"L3": [Verteilung.Bildschirm.ANLEITUNG, &"anleitung"],
		&"L4": [Verteilung.Bildschirm.MELDUNG, &"meldung"],
		&"L5": [Verteilung.Bildschirm.MELDUNG, &"meldung"],
		&"L6": [Verteilung.Bildschirm.MELDUNG, &"meldung"],
		&"L7": [Verteilung.Bildschirm.MELDUNG, &"meldung"],
		&"L8": [Verteilung.Bildschirm.UHR_RUECKFRAGE, &"meldung"],
		&"L9": [Verteilung.Bildschirm.UHR_RUECKFRAGE, &"meldung"],
		&"L10": [Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH, &"gruendung"],
		&"L12": [Verteilung.Bildschirm.MELDUNG, &"meldung"],
	}
	for code: StringName in ALLE:
		for app: bool in [false, true]:
			if not _gueltig(code, app):
				continue
			var w: Verteilung.Wahl = Verteilung.waehlen(code, app)
			assert_object(w).is_not_null()
			assert_int(w.bildschirm).is_equal(erwartet[code][0])
			assert_str(String(w.zustand)).is_equal(String(erwartet[code][1]))
			assert_str(String(w.code)).is_equal(String(code))
			assert_bool(w.ist_app).is_equal(app)


# AC-1: L2 (App) trägt den Import-Link, L10 zeigt danach das Gründungsblatt, L3 (Tab) hat keinen Link.
func test_ac1_import_link_und_folgebildschirm() -> void:
	assert_bool(Verteilung.waehlen(&"L2", true).import_link).is_true()
	assert_bool(Verteilung.waehlen(&"L3", false).import_link).is_false()
	for app: bool in [false, true]:
		assert_bool(Verteilung.waehlen(&"L10", app).import_link).is_false()
		assert_int(Verteilung.waehlen(&"L10", app).folge_bildschirm).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
		assert_int(Verteilung.waehlen(&"L1", app).folge_bildschirm).is_equal(Verteilung.Bildschirm.KEINER)


# AC-1: L10 geht nach dem Gründungsblatt in „Ohne Speicher“ (GDD Regel 2, Zeile L10); sonst gibt es keinen Folgezustand.
func test_ac1_l10_folgezustand_ohne_speicher() -> void:
	for app: bool in [false, true]:
		assert_str(String(Verteilung.waehlen(&"L10", app).folge_zustand)).is_equal("ohne_speicher")
		for code: StringName in ALLE:
			if code != &"L10" and _gueltig(code, app):
				assert_str(String(Verteilung.waehlen(code, app).folge_zustand)).is_equal("")


# AC-1: L2 gilt nur in der App, L3 (und damit die Anleitung) nur im Tab; die andere Kombination ist ein Programmfehler.
func test_ac1_l2_nur_app_und_l3_nur_tab() -> void:
	assert_bool(Verteilung.ist_gueltig(&"L2", true)).is_true()
	assert_bool(Verteilung.ist_gueltig(&"L2", false)).is_false()
	assert_bool(Verteilung.ist_gueltig(&"L3", false)).is_true()
	assert_bool(Verteilung.ist_gueltig(&"L3", true)).is_false()
	assert_object(Verteilung.waehlen(&"L2", false)).is_null()
	assert_object(Verteilung.waehlen(&"L3", true)).is_null()
	for code: StringName in ALLE:
		for app: bool in [false, true]:
			assert_bool(Verteilung.ist_gueltig(code, app)).is_equal(_gueltig(code, app))


# AC-2: „Neue Welt“ genau bei L4, L5, L6; L6 Rohexport statt Export; L7 ohne „Neue Welt“; L9 ohne „Ja“.
func test_ac2_knoepfe_der_meldung() -> void:
	for app: bool in [false, true]:
		var mit_neue_welt: Array[StringName] = []
		for code: StringName in ALLE:
			if not _gueltig(code, app):
				continue
			if Verteilung.waehlen(code, app).hat_knopf(&"neue_welt"):
				mit_neue_welt.append(code)
		assert_array(mit_neue_welt).is_equal([&"L4", &"L5", &"L6"])
		assert_array(Verteilung.waehlen(&"L4", app).knoepfe).is_equal([&"export", &"neu_laden", &"neue_welt"])
		assert_array(Verteilung.waehlen(&"L5", app).knoepfe).is_equal([&"export", &"neu_laden", &"neue_welt"])
		assert_array(Verteilung.waehlen(&"L6", app).knoepfe).is_equal([&"rohexport", &"neu_laden", &"neue_welt"])
		assert_bool(Verteilung.waehlen(&"L6", app).hat_knopf(&"export")).is_false()
		assert_array(Verteilung.waehlen(&"L7", app).knoepfe).is_equal([&"export", &"neu_laden"])
		# Lesen gescheitert: Es gibt nichts zu exportieren, und niemand soll einen heilen Stand ersetzen.
		assert_array(Verteilung.waehlen(&"L12", app).knoepfe).is_equal([&"neu_laden"])
		assert_array(Verteilung.waehlen(&"L8", app).knoepfe).is_equal([&"nein", &"ja"])
		assert_bool(Verteilung.waehlen(&"L9", app).hat_knopf(&"ja")).is_false()
		assert_array(Verteilung.waehlen(&"L9", app).knoepfe).is_empty()
		assert_array(Verteilung.waehlen(&"L1", app).knoepfe).is_empty()


# Die Wahl ist je Aufruf ein eigenes Objekt (Änderung am Knopf-Array wirkt nicht auf die Tabelle).
func test_wahl_teilt_keinen_zustand_mit_der_tabelle() -> void:
	var a: Verteilung.Wahl = Verteilung.waehlen(&"L4", false)
	a.knoepfe.clear()
	assert_array(Verteilung.waehlen(&"L4", false).knoepfe).has_size(3)


# AC-3: Ein Code außerhalb von L1 bis L10 und L12 hat keine Wahl.
func test_ac3_unbekannter_code_hat_keine_wahl() -> void:
	for code: StringName in [&"", &"L0", &"L11", &"L13", &"l1", &"X"]:
		assert_bool(Verteilung.ist_bekannt(code)).is_false()
		assert_object(Verteilung.waehlen(code, false)).is_null()
		assert_bool(Verteilung.ist_gueltig(code, true)).is_false()
	for code: StringName in ALLE:
		assert_bool(Verteilung.ist_bekannt(code)).is_true()


# AC-1 und AC-3: Je Code ein Wechsel nach dem Ladeergebnis, Tab und App, über den echten Signalweg.
func test_ac1_einstieg_wechselt_je_code_und_modus_einmal() -> void:
	for code: StringName in ALLE:
		for app: bool in [false, true]:
			if not _gueltig(code, app):
				continue
			var a: Array = _aufbau(app)
			var einstieg: Einstieg = a[0]
			var speicher: SpeicherPort = a[2]
			var wahlen: Array = a[3]
			assert_bool(einstieg.ist_verteilt()).is_false()
			assert_array(wahlen).is_empty()
			speicher.geladen.emit(_ergebnis(code))
			assert_array(wahlen).has_size(1)
			assert_bool(einstieg.ist_verteilt()).is_true()
			var w: Verteilung.Wahl = wahlen[0]
			assert_str(String(w.code)).is_equal(String(code))
			assert_bool(w.ist_app).is_equal(app)
			assert_object(einstieg.wahl()).is_same(w)


# AC-3: Ein zweites Ergebnis oder ein zweiter Ruf erzeugt keinen zweiten Wechsel.
func test_ac3_zweites_ergebnis_wechselt_nicht_nochmal() -> void:
	var a: Array = _aufbau(false)
	var einstieg: Einstieg = a[0]
	var wahlen: Array = a[3]
	einstieg.auf_ladeergebnis(&"L1")
	einstieg.auf_ladeergebnis(&"L4")
	(a[2] as SpeicherPort).geladen.emit(_ergebnis(&"L7"))
	assert_array(wahlen).has_size(1)
	assert_str(String(einstieg.wahl().code)).is_equal("L1")


# AC-3: Vor dem Ergebnis wechselt nichts.
func test_ac3_ohne_ergebnis_kein_wechsel() -> void:
	var a: Array = _aufbau(true)
	assert_array(a[3]).is_empty()
	assert_object((a[0] as Einstieg).wahl()).is_null()


# AC-3: Ein Code außerhalb L1 bis L10 und L12 ist ein Programmfehler: kein Bildschirm, Fehler vermerkt.
func test_ac3_unbekannter_code_ist_programmfehler_und_kein_bildschirm() -> void:
	var a: Array = _aufbau(false)
	var einstieg: Einstieg = a[0]
	einstieg.assert_bei_fehler = false
	(a[2] as SpeicherPort).geladen.emit(_ergebnis(&"L11"))
	assert_array(a[3]).is_empty()
	assert_bool(einstieg.ist_programmfehler()).is_true()
	assert_bool(einstieg.ist_verteilt()).is_false()
	assert_object(einstieg.wahl()).is_null()


# AC-3: Auch ein Ladebildschirm ohne Ergebnis-Objekt (leerer Code) zählt als Programmfehler.
func test_ac3_leerer_code_ist_programmfehler() -> void:
	var a: Array = _aufbau(false)
	var einstieg: Einstieg = a[0]
	einstieg.assert_bei_fehler = false
	einstieg.auf_ladeergebnis(&"")
	assert_bool(einstieg.ist_programmfehler()).is_true()
	assert_array(a[3]).is_empty()


# AC-3 (Regel 2): L3 in der App ist ein Programmfehler des Einstiegs: kein Bildschirm. (L2 im Tab ist "leer im Tab": L3.)
func test_ac3_widerspruch_code_und_modus_ist_programmfehler() -> void:
	for fall: Array in [[&"L3", true]]:
		var a: Array = _aufbau(fall[1])
		var einstieg: Einstieg = a[0]
		einstieg.assert_bei_fehler = false
		einstieg.auf_ladeergebnis(fall[0])
		assert_bool(einstieg.ist_programmfehler()).is_true()
		assert_bool(einstieg.ist_verteilt()).is_false()
		assert_array(a[3]).is_empty()
