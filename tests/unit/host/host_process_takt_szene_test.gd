## Prueft die Logik der Takt-Messszene (Host-Story 020): Proben, Median, Urteile, Plan, Ergebnis und
## Startparameter. Die Messung im Browser ist Beleg in production/qa/evidence/host-spike-process-takt-evidence.md.
extends GdUnitTestSuite

const Szene := preload("res://tests/web/process_takt_szene.gd")
const WebEinstieg := preload("res://tests/web/testgeruest_web.gd")
const SZENE_PFAD: String = "res://tests/web/process_takt_szene.tscn"


func _fall_mit_rate(rate: int, sekunden: int) -> ProzessTaktMessung:
	var f: ProzessTaktMessung = ProzessTaktMessung.new("t", true, 0, true)
	var jetzt: int = 5000
	var frames: int = 100
	f.probe(jetzt, frames, rate)
	for _i: int in sekunden + 1:
		jetzt += 1000
		frames += rate
		f.probe(jetzt, frames, frames)
	return f


func test_szene_ist_ueber_den_startparameter_erreichbar() -> void:
	assert_str(WebEinstieg.waehle_szene("?szene=takt")).is_equal(SZENE_PFAD)
	assert_bool(ResourceLoader.exists(SZENE_PFAD)).is_true()


func test_erste_probe_nach_dem_wechsel_zaehlt_nicht() -> void:
	var f: ProzessTaktMessung = ProzessTaktMessung.new("t", true, 0, true)
	assert_bool(f.probe(0, 0, -1)).is_false()
	assert_bool(f.probe(1000, 60, -1)).is_false()
	assert_int(f.raten.size()).is_equal(0)
	f.probe(2000, 120, -1)
	assert_int(f.raten.size()).is_equal(1)
	assert_float(f.raten[0]).is_equal_approx(60.0, 0.001)


func test_fall_endet_nach_der_mindestdauer() -> void:
	var f: ProzessTaktMessung = ProzessTaktMessung.new("t", true, 0, false)
	var jetzt: int = 0
	var frames: int = 0
	var fertig: bool = f.probe(jetzt, frames, -1)
	var sekunden: int = 0
	while not fertig:
		jetzt += 1000
		frames += 60
		sekunden += 1
		fertig = f.probe(jetzt, frames, -1)
	assert_int(f.raten.size()).is_equal(ProzessTaktMessung.DAUER_S)
	assert_int(ProzessTaktMessung.DAUER_S).is_greater_equal(10)
	assert_int(sekunden).is_greater_equal(10)


func test_rate_ist_je_volle_sekunde_nicht_je_aufruf() -> void:
	var f: ProzessTaktMessung = ProzessTaktMessung.new("t", true, 0, true)
	f.probe(0, 0, -1)
	f.probe(1000, 10, -1)
	f.probe(3000, 130, -1)
	assert_float(f.raten[0]).is_equal_approx(60.0, 0.001)


func test_median_und_spanne() -> void:
	var werte: Array[float] = [60.0, 10.0, 30.0]
	assert_float(ProzessTaktMessung.median(werte)).is_equal(30.0)
	var gerade: Array[float] = [10.0, 20.0, 30.0, 40.0]
	assert_float(ProzessTaktMessung.median(gerade)).is_equal(25.0)
	assert_float(ProzessTaktMessung.median([] as Array[float])).is_equal(0.0)
	assert_array(ProzessTaktMessung.spanne(werte)).is_equal([10.0, 60.0])
	assert_array(ProzessTaktMessung.spanne([] as Array[float])).is_equal([0.0, 0.0])


func test_urteil_voller_takt() -> void:
	assert_str(ProzessTaktMessung.urteil_voller_takt(60.0, 60.0)).is_equal("voller Takt")
	assert_str(ProzessTaktMessung.urteil_voller_takt(54.0, 60.0)).is_equal("voller Takt")
	assert_str(ProzessTaktMessung.urteil_voller_takt(30.0, 60.0)).is_equal("nicht voller Takt")
	assert_str(ProzessTaktMessung.urteil_voller_takt(30.0, 0.0)).is_equal("ohne Bezug")


func test_urteil_deckel() -> void:
	assert_str(ProzessTaktMessung.urteil_deckel(10.0, 60.0, 10)).is_equal("drosselt")
	assert_str(ProzessTaktMessung.urteil_deckel(58.0, 60.0, 10)).is_equal("drosselt nicht")
	assert_str(ProzessTaktMessung.urteil_deckel(10.0, 10.0, 10)).is_equal("drosselt nicht")
	assert_str(ProzessTaktMessung.urteil_deckel(60.0, 60.0, 0)).is_equal("kein Deckel")


func test_plan_hat_vier_faelle_mit_low_processor_mode_an() -> void:
	var plan: Array[ProzessTaktMessung] = ProzessTaktMessung.plan(10)
	assert_int(plan.size()).is_equal(4)
	var ohne_deckel: int = 0
	var zeichnen: int = 0
	for f: ProzessTaktMessung in plan:
		assert_bool(f.low_processor_mode).is_true()
		if f.max_fps == 0:
			ohne_deckel += 1
		else:
			assert_int(f.max_fps).is_equal(10)
		if f.zeichnen:
			zeichnen += 1
	assert_int(ohne_deckel).is_equal(2)
	assert_int(zeichnen).is_equal(2)


func test_ergebnis_urteilt_je_pruefung() -> void:
	var plan: Array[ProzessTaktMessung] = ProzessTaktMessung.plan(10)
	plan[0] = _fall_mit_rate(60, 12)
	plan[0].name = "low_an_ohne_zeichnen_max0"
	plan[1] = _fall_mit_rate(60, 12)
	plan[1].name = "low_an_mit_zeichnen_max0"
	plan[2] = _fall_mit_rate(10, 12)
	plan[2].name = "low_an_ohne_zeichnen_deckel"
	plan[3] = _fall_mit_rate(10, 12)
	plan[3].name = "low_an_mit_zeichnen_deckel"
	var ergebnis: Dictionary = Szene.ergebnis_bauen(plan, "chrome", 10)
	var u: Dictionary = ergebnis["urteile"]
	assert_str(str(u["low_an_ohne_zeichnen_max0"])).is_equal("voller Takt")
	assert_str(str(u["low_an_ohne_zeichnen_deckel"])).is_equal("drosselt")
	assert_int((ergebnis["faelle"] as Array).size()).is_equal(4)
	assert_str(Szene.anzeige_text(ergebnis)).contains("Urteil: voller Takt")
	# Das Ergebnis muss als JSON hochladbar sein.
	assert_str(JSON.stringify(ergebnis)).is_not_empty()


func test_weiche_fracht30_fuehrt_zur_fracht_szene() -> void:
	assert_str(WebEinstieg.waehle_szene("?szene=fracht30")).is_equal("res://tests/web/fracht30_szene.tscn")
	assert_bool(ResourceLoader.exists("res://tests/web/fracht30_szene.tscn")).is_true()
	assert_str(WebEinstieg.waehle_szene("?szene=unbekannt")).is_equal("")
