## Belegszene der Zeichenliste (Karte Story 002; AC-15, Regel 6 und 8). Zeichnet die Fixture `KN_M` mit allen Zeichenarten
## durch die echte [Karte] (`_draw` nur aus der Zeichenliste) in 390 × 844 und speichert einen Screenshot. Aufruf mit
## Nutzer-Argumenten nach `--`: `--bild=<absoluter Pfad.png>`, optional `--nah=1` (Positionen mal `nah_faktor`). Im Web-Testbau über
## `?szene=karte_zeichenliste` (Zusatz `&nah=1`); dort bleibt die Szene offen für den Screenshot. Mit `&fall=<fall>` zeigt
## sie stattdessen den Beleg der Stories 010 bis 013 (`karte_abdeckung_beleg.gd`), mit `&fall=r16_<fall>` den Beleg der
## Story 016 (`karte/karte_ruhebild_beleg.gd`), mit `&fall=r18_<fall>` den Beleg der Story 018 (`karte/karte_ruempfe_beleg.gd`),
## mit `&fall=r19_<fall>` den Beleg der Story 019 (`karte/karte_fracht_beleg.gd`), mit `&fall=r20_<fall>` den Beleg der Story 020 (`karte/karte_fracht_bewegung_beleg.gd`), mit `&fall=r25_<fall>` oder `r26_<fall>` den Beleg der Stories 025/026 (`karte/karte_engpass_beleg.gd`), mit `&fall=r21_<fall>` oder `r22_<fall>`
## den Beleg der Stories 021/022 (`karte/karte_bahnen_beleg.gd`), mit `&fall=kn_<fall>` die Belege mit `KN_M`/`KN_S1`
## (`karte/karte_kn_beleg.gd`), mit `&fall=kl_<fall>` die Leistungsmessung der Story 023 (`karte/karte_leistung_beleg.gd`),
## mit `&fall=r27_<fall>`, `r28_<fall>` oder `r37_<fall>` die Belege der Stories 027, 028 und 037 (`karte/karte_zier_beleg.gd`),
## `r29_` bis `r33_` und `r38_` bis `r42_` die der belebten Karte (`karte/karte_belebung_beleg.gd`).
## Maßstab 0,790 und Versatz (40,9, 71) sind die Werte von `KN_REF` (Story 003). Nur Testgerüst, kein Spielcode.
extends Control

const KN_M: GDScript = preload("res://tests/fixtures/karte/kn_m_zeichenarten.gd")
const TESTGERUEST: GDScript = preload("res://tests/web/testgeruest_web.gd")
const BELEG_010_013: GDScript = preload("res://tests/web/karte_abdeckung_beleg.gd")
const BELEG_016: GDScript = preload("res://tests/web/karte/karte_ruhebild_beleg.gd")
const BELEG_018: GDScript = preload("res://tests/web/karte/karte_ruempfe_beleg.gd")
const BELEG_019: GDScript = preload("res://tests/web/karte/karte_fracht_beleg.gd")
const BELEG_021: GDScript = preload("res://tests/web/karte/karte_bahnen_beleg.gd")
const BELEG_G: GDScript = preload("res://tests/web/karte/karte_gegenstuecke_beleg.gd")
const BELEG_025: GDScript = preload("res://tests/web/karte/karte_engpass_beleg.gd")
const BELEG_020: GDScript = preload("res://tests/web/karte/karte_fracht_bewegung_beleg.gd")
const BELEG_KN: GDScript = preload("res://tests/web/karte/karte_kn_beleg.gd")
const BELEG_ZIER: GDScript = preload("res://tests/web/karte/karte_zier_beleg.gd")
const BELEG_BELEBUNG: GDScript = preload("res://tests/web/karte/karte_belebung_beleg.gd")
const LEISTUNG: GDScript = preload("res://tests/web/karte/karte_leistung_beleg.gd")


## Karte mit fester Transformation `KN_REF` und den Elementen der Fixture.
class BelegKarte extends KarteFakes.KarteMitElementen:
	var faktor: float = 1.0

	func _transform_lesen(_b: KarteBild) -> KarteTransform:
		return KarteTransform.neu(0.790, Vector2(40.9, 71.0)).mit_faktor(faktor)


func _ready() -> void:
	var argumente: Dictionary = {}
	for arg: String in OS.get_cmdline_user_args():
		var teile: PackedStringArray = arg.trim_prefix("--").split("=", true, 1)
		if teile.size() == 2:
			argumente[teile[0]] = teile[1]
	if OS.has_feature("web"):
		argumente["nah"] = TESTGERUEST.parameter(TESTGERUEST.startsuche, "nah")
		argumente["fall"] = TESTGERUEST.parameter(TESTGERUEST.startsuche, "fall")
	if str(argumente.get("fall", "")).begins_with("kl_"):
		# Leistungsmessung der Karte (Story 023).
		LEISTUNG.zeigen(self, str(argumente["fall"]))
		return
	if str(argumente.get("fall", "")).begins_with("kn_"):
		# Belege mit den Fixtures KN_M und KN_S1 (Story 017 und folgende).
		BELEG_KN.zeigen(self, str(argumente["fall"]))
		return
	if str(argumente.get("fall", "")).begins_with("r16_") or str(argumente.get("fall", "")).begins_with("r17_"):
		# Beleg der Story 016 (Ruhebild, Fokus, KI-Linie, Brennpunkt-Bild).
		BELEG_016.zeigen(self, str(argumente["fall"]))
		return
	if str(argumente.get("fall", "")).begins_with("r20_"):
		# Beleg der Story 020 (Frachtpunkte: Linienfilter, Schwinden, reduzierte Bewegung, Lauf).
		BELEG_020.zeigen(self, str(argumente["fall"]))
		return
	if str(argumente.get("fall", "")).begins_with("r25_") or str(argumente.get("fall", "")).begins_with("r26_"):
		# Beleg der Stories 025 und 026 (Engpass-Marke).
		BELEG_025.zeigen(self, str(argumente["fall"]))
		return
	if str(argumente.get("fall", "")).begins_with("r21_") or str(argumente.get("fall", "")).begins_with("r22_"):
		# Beleg der Stories 021 und 022 (Bahnen, Nachweislinie, Kerbe).
		BELEG_021.zeigen(self, str(argumente["fall"]))
		return
	if str(argumente.get("fall", "")).left(4) in ["r27_", "r28_", "r37_"]:
		# Belege der Zier und der Vorschau (Stories 027, 028, 037).
		BELEG_ZIER.zeigen(self, str(argumente["fall"]))
		return
	if str(argumente.get("fall", "")).left(4) in ["r29_", "r30_", "r31_", "r32_", "r33_", "r38_", "r39_", "r40_", "r41_", "r42_"]:
		# Belege der belebten Karte auf der echten Weltkarte (Stories 029 bis 033 und 038 bis 042).
		BELEG_BELEBUNG.zeigen(self, str(argumente["fall"]))
		return
	if str(argumente.get("fall", "")).begins_with("g_"):
		# Belege mit Karte und Entscheidungs-Oberfläche in einem Bild (Stories 016, 017, 022, 025).
		BELEG_G.zeigen(self, str(argumente["fall"]))
		return
	if str(argumente.get("fall", "")).begins_with("r19_"):
		# Beleg der Story 019 (Frachtpunkte).
		BELEG_019.zeigen(self, str(argumente["fall"]))
		return
	if str(argumente.get("fall", "")).begins_with("r18_"):
		# Beleg der Story 018 (Rümpfe je Zustand, Heckwelle).
		BELEG_018.zeigen(self, str(argumente["fall"]))
		return
	if not str(argumente.get("fall", "")).is_empty():
		# Beleg der Stories 010 bis 013 (Ausschnitt, Abdeckung, Einstieg) mit einer kleinen Fake-Welt.
		BELEG_010_013.zeigen(self, str(argumente["fall"]))
		return
	var werte: KarteWerte = KarteFakes.werte()
	var karte: BelegKarte = BelegKarte.new()
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if argumente.get("nah", "0") == "1":
		karte.faktor = werte.nah_faktor
	karte.elemente = _gefaerbt(werte)
	add_child(karte)
	var lage_quelle: Callable = func() -> PlattformLage: return null
	karte.einrichten(KarteFakes.FakePort.new(), lage_quelle, NachweisSchliesszeiten.new(400, 1000, 1600), Callable(),
			KarteSeams.new(), KarteHostPort.new(), werte)
	# Ein Timer statt frame_post_draw: im Leerlaufmodus (low_processor_mode) bleibt das Signal ohne neues Zeichnen aus.
	await get_tree().create_timer(0.3).timeout
	await get_tree().process_frame
	var bild: String = argumente.get("bild", "")
	if not bild.is_empty():
		var fehler: Error = get_viewport().get_texture().get_image().save_png(bild)
		print("KARTE_BILD ", bild, " ", error_string(fehler))
	var anzahl: int = karte.bild().zeichenliste.anzahl() if karte.bild() != null else -1
	print("KARTE_ZEICHENLISTE eintraege=%d faktor=%.3f" % [anzahl, karte.faktor])
	if not OS.has_feature("web"):
		get_tree().quit()


# Farben je Ebene nach Art Bible (Petrol-Grund, Knochenweiß, Minze, Fremd, Messing); die Abdeckung nur schwach.
func _gefaerbt(werte: KarteWerte) -> Array[Zeichenliste.Element]:
	var farben: Dictionary = {
		Zeichenliste.EBENE_MEER: werte.petrol,
		Zeichenliste.EBENE_LAND: Color("#ECE4D4"),
		Zeichenliste.EBENE_FREMDE_LINIEN: Color("#9C9888"),
		Zeichenliste.EBENE_EIGENE_ROUTEN: werte.hausfarbe_rueckfall,
		Zeichenliste.EBENE_HAFEN: Color("#ECE4D4"),
		Zeichenliste.EBENE_BAHNEN: Color("#C8A050"),
		Zeichenliste.EBENE_STEHENDE_RUEMPFE: Color("#ECE4D4"),
		Zeichenliste.EBENE_FAHRENDE_FREMDE: Color("#9C9888"),
		Zeichenliste.EBENE_FAHRENDE_EIGENE: werte.hausfarbe_rueckfall,
		Zeichenliste.EBENE_FRACHTPUNKTE: Color("#ECE4D4"),
		Zeichenliste.EBENE_BESCHRIFTUNG: Color("#ECE4D4"),
		Zeichenliste.EBENE_ENGPASS: Color("#E07050"),
		Zeichenliste.EBENE_ABDECKUNG: Color(werte.petrol, 0.0),
		Zeichenliste.EBENE_FUEHRUNGSRING: Color("#C8A050"),
	}
	var elemente: Array[Zeichenliste.Element] = KN_M.elemente()
	for el: Zeichenliste.Element in elemente:
		el.farbe = farben[el.ebene]
	return elemente
