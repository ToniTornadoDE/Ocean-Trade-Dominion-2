## Prüft die Umlaufquelle von Schiffe und Reisen (Story 035): `umlauf_s` aus `reise_s` und
## `halt_s`, Bezugsklasse, Fehlerwert. Welt: Klasse 1 = K (1200, Kapazität 120), Klasse 2 = H
## (1800, Kapazität 300); `zeit_faktor_pm` 500, `grund_s` 1200, `je_teu_s` 6, `fuell_plan_pm` 500.
extends GdUnitTestSuite

const K: int = 1
const H: int = 2
const TAKT_S: int = 21600


## Welt mit eigenen Distanzen (Paare als [a, b, sm]) und den Klassenwerten der GDD.
func _quelle(distanzen: Array, zeit_faktor: int = 500) -> SchiffeUmlaufQuelle:
	var abschnitt: Dictionary = WeltMini.daten()
	var liste: Array = []
	for d: Array in distanzen:
		liste.append({"hafen_a": str(d[0]), "hafen_b": str(d[1]), "distanz": str(d[2])})
	abschnitt["distanzen"] = liste
	var klassen: Array = abschnitt["schiffsklassen"]
	(klassen[0] as Dictionary)["kapazitaet"] = "120"
	(klassen[1] as Dictionary)["kapazitaet"] = "300"
	var p: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.pruefen(zeit_faktor, 1200, 6, 500, 10, 600)
	return SchiffeUmlaufQuelle.new(WeltLeser.aus_abschnitt(abschnitt), p.regeldaten)


func _folge(werte: Array) -> Array[int]:
	var ergebnis: Array[int] = []
	for w: int in werte:
		ergebnis.append(w)
	return ergebnis


func _zahlen(k: int, h: int) -> Dictionary[int, int]:
	var z: Dictionary[int, int] = {}
	if k > 0:
		z[K] = k
	if h > 0:
		z[H] = h
	return z


func _bezug(q: SchiffeUmlaufQuelle, k: int, h: int) -> int:
	return Bezugsklasse.bestimmen(q.welt(), _zahlen(k, h))


func test_ab1_umlauf_und_bedarf_mit_bezugsklasse() -> void:
	var q: SchiffeUmlaufQuelle = _quelle([[1, 2, 670]])
	var u_k: int = q.umlauf_s(_folge([1, 2]), _bezug(q, 2, 1))
	assert_int(u_k).is_equal(204840)
	assert_int(SchiffeBedarf.bedarf(u_k, TAKT_S)).is_equal(10)
	var u_h: int = q.umlauf_s(_folge([1, 2]), _bezug(q, 1, 2))
	assert_int(u_h).is_equal(140000)
	assert_int(SchiffeBedarf.bedarf(u_h, TAKT_S)).is_equal(7)


func test_ac4_umweg_ersetzt_keinen_abschnitt() -> void:
	var q: SchiffeUmlaufQuelle = _quelle([[1, 3, 300], [1, 4, 100], [3, 4, 200]])
	assert_int(q.umlauf_s(_folge([1, 3]), H)).is_equal(66000)
	assert_int(q.umlauf_s(_folge([1, 4, 3]), H)).is_equal(72000)


func test_ac32_reise_s_und_umlauf() -> void:
	var q: SchiffeUmlaufQuelle = _quelle([[1, 2, 670]])
	assert_int(SchiffeFormeln.reise_s(670, 1800, 500, Fehlerzaehler.new())).is_equal(67000)
	assert_int(q.umlauf_s(_folge([1, 2]), H)).is_equal(140000)


func test_tabelle_folgen_fuer_die_planung() -> void:
	var q: SchiffeUmlaufQuelle = _quelle([[1, 2, 65], [3, 4, 670], [1, 3, 300], [2, 3, 240], [2, 4, 200]])
	# 4 Häfen mit 740 sm: 300 + 240 + 200.
	var faelle: Array = [
		[[1, 2], K, 23340], [[1, 2], H, 19000], [[3, 4], K, 204840], [[3, 4], H, 140000],
		[[1, 3, 2, 4], K, 233520], [[1, 3, 2, 4], H, 166000],
	]
	for f: Array in faelle:
		assert_int(q.umlauf_s(_folge(f[0]), f[1])).override_failure_message(str(f)).is_equal(f[2])


func test_ohne_klasse_nimmt_kuestenfrachter() -> void:
	var q: SchiffeUmlaufQuelle = _quelle([[1, 2, 670]])
	assert_int(q.umlauf_s(_folge([1, 2]), UmlaufQuelle.OHNE_KLASSE)).is_equal(204840)


# TD-006: Die Quelle merkt sich Ergebnisse. Klasse und Reihenfolge trennen die Einträge, und eine später geänderte Liste
# des Aufrufers verfälscht keinen.
func test_gemerkte_ergebnisse_haengen_nur_an_folge_und_klasse() -> void:
	var q: SchiffeUmlaufQuelle = _quelle([[1, 2, 670], [2, 3, 300], [1, 3, 900]])
	var folge: Array[int] = _folge([1, 2])
	var kurz: int = q.umlauf_s(folge, K)
	var schnell: int = q.umlauf_s(folge, H)
	folge.append(3)
	var lang: int = q.umlauf_s(folge, K)
	assert_int(schnell).is_less(kurz)
	assert_int(lang).is_greater(kurz)
	assert_int(q.umlauf_s(_folge([1, 2]), K)).is_equal(kurz)
	assert_int(q.umlauf_s(_folge([1, 2]), H)).is_equal(schnell)
	assert_int(q.umlauf_s(_folge([1, 2, 3]), K)).is_equal(lang)
	assert_int(q.umlauf_s(_folge([1, 3, 2]), K)).is_not_equal(lang)


func test_fehlerwert_ohne_zustandsaenderung() -> void:
	var q: SchiffeUmlaufQuelle = _quelle([[1, 2, 670]])
	var fehler: Array = [[], [1], [1, 99], [1, 3], [1, 1]]
	for f: Array in fehler:
		var folge: Array[int] = _folge(f)
		assert_int(q.umlauf_s(folge, K)).override_failure_message(str(f)).is_equal(UmlaufQuelle.KEINE)
		assert_array(folge).is_equal(_folge(f))
	assert_int(q.umlauf_s(_folge([1, 2]), 77)).is_equal(UmlaufQuelle.KEINE)
	assert_int(q.umlauf_s(_folge([1, 2]), K)).is_equal(204840)
