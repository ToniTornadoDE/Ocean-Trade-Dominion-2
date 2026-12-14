## Prüft das Kommando `kredit_tilgen` von Wirtschaft (Story 012, GDD AC-18, AC-19).
extends GdUnitTestSuite

const T_JETZT: int = 10_800


## LesesichtRegister mit einstellbarer Weltsekunde.
class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


## Baut Wirtschaft mit Besitzer 1 (Spieler) und 2 (KI); `k_schiffe` Schiffe der Klasse 1 gehören
## Besitzer 1 und 2.
func _wirtschaft(port: FehlerPort, k_schiffe: int = 0) -> Wirtschaft:
	var besitzer: Array[int] = [1, 2]
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	if k_schiffe > 0:
		flotte.flotte_setzen(1, 1, k_schiffe)
		flotte.flotte_setzen(2, 1, k_schiffe)
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), flotte, besitzer)
	w.fehler_port_setzen(port)
	var zeit: ZeitRegister = ZeitRegister.new()
	zeit.sekunde = T_JETZT
	w.startzustand_anlegen(Gruendung.new(), zeit)
	return w


func _kommando(art: StringName, betrag: Variant, besitzer: int = 1) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = besitzer
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: betrag}
	return k


func _tilgen(betrag: Variant, besitzer: int = 1) -> Kommando:
	return _kommando(Wirtschaft.KOMMANDO_KREDIT_TILGEN, betrag, besitzer)


func _stand_setzen(w: Wirtschaft, besitzer: int, schuld: int, kasse: int) -> void:
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var k: Konto = w.konto(besitzer)
	seams.schuld_setzen(k, schuld)
	seams.kasse_setzen(k, kasse)


# AC-18: Tabelle der Gründe, wirkungsfrei
func test_pruefkette_nach_tabelle_und_wirkungsfrei() -> void:
	var faelle: Array = [
		[1_000_000, 10_000_000, 1_000_000, &"ok"],
		[0, 10_000_000, 0, &"betrag_ungueltig"],
		[0, 10_000_000, 100, &"keine_schuld"],
		[1_000_000, 500_000, 2_000_000, &"schuld_kleiner"],
		[1_000_000, 500_000, 600_000, &"kasse_reicht_nicht"],
		[200_000, -100_000, 100_000, &"kasse_reicht_nicht"],
	]
	for f: Array in faelle:
		var port: FehlerPort = FehlerPort.new()
		var w: Wirtschaft = _wirtschaft(port)
		_stand_setzen(w, 1, f[0], f[1])
		var k: Konto = w.konto(1)
		var ergebnis: PruefErgebnis = w.kommando_pruefen(_tilgen(f[2]))
		assert_str(String(ergebnis.grund)).is_equal(String(f[3]))
		assert_bool(ergebnis.angenommen).is_equal(f[3] == &"ok")
		assert_int(k.kasse).is_equal(f[1])
		assert_int(k.schuld).is_equal(f[0])
		assert_int(k.hauptbuch.size()).is_equal(0)
		assert_int(k.periode.tilgungen).is_equal(0)
		assert_int(port.wert()).is_equal(0)


# AC-18: je Grund ein Test, hier die Gründe einzeln mit klarer Ursache
func test_betrag_keine_ganzzahl_ist_ungueltig() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new())
	_stand_setzen(w, 1, 1_000_000, 10_000_000)
	assert_str(String(w.kommando_pruefen(_tilgen("x")).grund)).is_equal("betrag_ungueltig")
	assert_str(String(w.kommando_pruefen(_tilgen(-5)).grund)).is_equal("betrag_ungueltig")


# AC-18: bei mehreren Verstößen gilt der zuerst genannte Grund
func test_zwei_verstoesse_melden_den_ersten_grund() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new())
	# betrag_ungueltig vor keine_schuld
	_stand_setzen(w, 1, 0, 10_000_000)
	assert_str(String(w.kommando_pruefen(_tilgen(-1)).grund)).is_equal("betrag_ungueltig")
	# keine_schuld vor kasse_reicht_nicht
	_stand_setzen(w, 1, 0, 50)
	assert_str(String(w.kommando_pruefen(_tilgen(100)).grund)).is_equal("keine_schuld")
	# schuld_kleiner vor kasse_reicht_nicht (beide verletzt)
	_stand_setzen(w, 1, 1_000_000, 500_000)
	assert_str(String(w.kommando_pruefen(_tilgen(2_000_000)).grund)).is_equal("schuld_kleiner")
	# betrag_ungueltig vor kein_konto, kein_konto vor keine_schuld
	assert_str(String(w.kommando_pruefen(_tilgen(0, 3)).grund)).is_equal("betrag_ungueltig")
	assert_str(String(w.kommando_pruefen(_tilgen(5, 3)).grund)).is_equal("kein_konto")


# AC-18: Wirkung bucht kasse, schuld und die Zeile tilgung
func test_anwenden_senkt_kasse_schuld_und_bucht_tilgungszeile() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port)
	_stand_setzen(w, 1, 1_000_000, 10_000_000)
	var wirkung: Wirkung = w.kommando_anwenden(_tilgen(1_000_000))
	var k: Konto = w.konto(1)
	assert_int(wirkung.betrag).is_equal(1_000_000)
	assert_int(k.kasse).is_equal(9_000_000)
	assert_int(k.schuld).is_equal(0)
	assert_int(k.hauptbuch.size()).is_equal(1)
	assert_int(k.hauptbuch[0].art).is_equal(HauptbuchZeile.Art.TILGUNG)
	assert_int(k.hauptbuch[0].betrag).is_equal(1_000_000)
	assert_int(k.periode.tilgungen).is_equal(1_000_000)
	assert_int(port.wert()).is_equal(0)


# Eine Zeile je Periode und Art: zwei Tilgungen summieren sich in einer Zeile
func test_zwei_tilgungen_teilen_eine_zeile() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new())
	_stand_setzen(w, 1, 1_000_000, 10_000_000)
	w.kommando_anwenden(_tilgen(300_000))
	w.kommando_anwenden(_tilgen(200_000))
	var k: Konto = w.konto(1)
	assert_int(k.hauptbuch.size()).is_equal(1)
	assert_int(k.hauptbuch[0].betrag).is_equal(500_000)
	assert_int(k.schuld).is_equal(500_000)
	assert_int(k.kasse).is_equal(9_500_000)


# AC-18: die Wirkung wiederholt die Prüfung; Ablehnung ändert nichts und zählt als Fehlaufruf
func test_anwenden_wiederholt_pruefung_und_aendert_bei_ablehnung_nichts() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port)
	_stand_setzen(w, 1, 1_000_000, 500_000)
	var wirkung: Wirkung = w.kommando_anwenden(_tilgen(600_000))
	var k: Konto = w.konto(1)
	assert_int(wirkung.betrag).is_equal(0)
	assert_int(k.kasse).is_equal(500_000)
	assert_int(k.schuld).is_equal(1_000_000)
	assert_int(k.hauptbuch.size()).is_equal(0)
	assert_int(port.wert()).is_equal(1)


# Die Kasse darf bis genau 0 sinken
func test_tilgen_bis_kasse_null_ist_angenommen() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new())
	_stand_setzen(w, 1, 1_000_000, 600_000)
	assert_bool(w.kommando_pruefen(_tilgen(600_000)).angenommen).is_true()
	w.kommando_anwenden(_tilgen(600_000))
	assert_int(w.konto(1).kasse).is_equal(0)
	assert_int(w.konto(1).schuld).is_equal(400_000)


# AC-19: Spieler (1) und KI (2) mit gleichem Zustand, gleiche Kommandos aus AC-17 und AC-18
func test_spieler_und_ki_erhalten_gleiche_ergebnisse_und_kontowerte() -> void:
	var tilgen_faelle: Array = [
		[1_000_000, 10_000_000, 1_000_000],
		[0, 10_000_000, 0],
		[0, 10_000_000, 100],
		[1_000_000, 500_000, 2_000_000],
		[1_000_000, 500_000, 600_000],
		[200_000, -100_000, 100_000],
	]
	for f: Array in tilgen_faelle:
		var w: Wirtschaft = _wirtschaft(FehlerPort.new())
		for b: int in [1, 2]:
			_stand_setzen(w, b, f[0], f[1])
		var p: PruefErgebnis = w.kommando_pruefen(_tilgen(f[2], 1))
		var ki: PruefErgebnis = w.kommando_pruefen(_tilgen(f[2], 2))
		assert_str(String(ki.grund)).is_equal(String(p.grund))
		assert_bool(ki.angenommen).is_equal(p.angenommen)
		w.kommando_anwenden(_tilgen(f[2], 1))
		w.kommando_anwenden(_tilgen(f[2], 2))
		_konten_gleich(w.konto(1), w.konto(2))
	# kredit_aufnehmen (AC-17) mit je 1 K Flotte
	var aufnehmen_faelle: Array = [[0, 10_000_000, 3_600_000], [1_000_000, 10_000_000, 2_600_001],
			[0, 10_000_000, 0], [0, 10_000_000, -5]]
	for f: Array in aufnehmen_faelle:
		var w: Wirtschaft = _wirtschaft(FehlerPort.new(), 1)
		for b: int in [1, 2]:
			_stand_setzen(w, b, f[0], f[1])
		var art: StringName = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
		var p: PruefErgebnis = w.kommando_pruefen(_kommando(art, f[2], 1))
		var ki: PruefErgebnis = w.kommando_pruefen(_kommando(art, f[2], 2))
		assert_str(String(ki.grund)).is_equal(String(p.grund))
		w.kommando_anwenden(_kommando(art, f[2], 1))
		w.kommando_anwenden(_kommando(art, f[2], 2))
		_konten_gleich(w.konto(1), w.konto(2))


func _konten_gleich(a: Konto, b: Konto) -> void:
	assert_int(b.kasse).is_equal(a.kasse)
	assert_int(b.schuld).is_equal(a.schuld)
	assert_int(b.hauptbuch.size()).is_equal(a.hauptbuch.size())
	assert_int(b.periode.tilgungen).is_equal(a.periode.tilgungen)
	assert_int(b.periode.kredite).is_equal(a.periode.kredite)
