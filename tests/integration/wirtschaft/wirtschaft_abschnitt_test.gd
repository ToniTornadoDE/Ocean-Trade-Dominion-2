## Prüft den Abschnitt `wirtschaft` Version 1: schreiben, lesen und kopieren (Story 019,
## ADR-0005 §2, ADR-0002 §8, GDD Regel 12; AC-38, AC-39). Ohne Kern: der Schreiber und der echte
## Wertbaum-Kodierer und -Dekodierer genügen; die Wiederherstellung der Warteschlange gehört dem
## Kern (Kern Story 030), hier zählt, dass Wirtschaft nach dem Laden genau einen Stichtag je Konto
## meldet und nichts neu rechnet.
extends GdUnitTestSuite

const T_W: int = WirtschaftSzenario.T_W


# Wirtschaft für Besitzer 1 und 2 (je ein Schiff Klasse 1) zum Start `start_s`.
func _wirtschaft(start_s: int = T_W) -> Wirtschaft:
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, 1, 1)
	flotte.flotte_setzen(2, 1, 1)
	var besitzer: Array[int] = [1, 2]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), flotte, besitzer)
	w.fehler_port_setzen(FehlerPort.new())
	var zeit: WirtschaftSzenario.ZeitRegister = WirtschaftSzenario.ZeitRegister.new()
	zeit.sekunde = start_s
	w.startzustand_anlegen(Gruendung.new(), zeit)
	return w


# Wirtschaft mit Zeilen, Kaufmarken und Summen: zwei Stichtage gerechnet, danach Erlöse und eine
# Marke in der laufenden Periode. Die Zeilen werden absichtlich nicht aufsteigend eingefügt.
func _gefuellt() -> Wirtschaft:
	var w: Wirtschaft = _wirtschaft()
	for besitzer: int in [1, 2]:
		var k: Konto = w.konto(besitzer)
		w.fracht_abgeliefert(besitzer, 1, 2, 20)
		w.stichtag_rechnen(k, k.stichtag_s)
		w.fracht_abgeliefert(besitzer, 1, 2, 7)
		w.stichtag_rechnen(k, k.stichtag_s)
		w.fracht_abgeliefert(besitzer, 1, 2, 5)
		var marken: Array[Kaufmarke] = [Kaufmarke.neu(Wirtschaft.klassen_schluessel(1), k.periode.beginn_s + 60)]
		WirtschaftSeams.new(true).kaufmarken_setzen(k, marken)
		WirtschaftSeams.new(true).summe_setzen(k, HauptbuchZeile.Art.ZINS, 1_234 * besitzer, 9 * besitzer)
	var k1: Konto = w.konto(1)
	k1.hauptbuch.reverse()
	return w


func _schreiben(w: Wirtschaft) -> AbschnittSchreiber:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = Wirtschaft.SCHLUESSEL
	s.version = w.version()
	w.abschnitt_schreiben(s)
	return s


func _p(w: Wirtschaft) -> int:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([_schreiben(w)])
	assert_bool(e.ok).is_true()
	return e.wert


# Schreiben, über den echten Kodierer und Dekodierer schicken, in eine frische Wirtschaft lesen.
func _rundlauf(w: Wirtschaft, ziel: Wirtschaft) -> bool:
	var kodiert: WertbaumKodierer.Ergebnis = _schreiben(w).kodieren()
	assert_bool(kodiert.ok).is_true()
	var dekodiert: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(kodiert.bytes)
	assert_bool(dekodiert.ok).is_true()
	return ziel.abschnitt_lesen(AbschnittLeser.new(dekodiert.wert as Array), 1)


# AC-39: Name und Version
func test_ac39_abschnitt_heisst_wirtschaft_version_1() -> void:
	var w: Wirtschaft = _wirtschaft()
	assert_str(String(w.schluessel())).is_equal("wirtschaft")
	assert_int(w.version()).is_equal(1)


# AC-38: je ein Feld geändert -> P ändert sich
func test_ac38_jedes_einzelne_feld_aendert_die_pruefsumme() -> void:
	var aenderungen: Dictionary = {
		"kasse": func(k: Konto) -> void: k.kasse += 1,
		"schuld": func(k: Konto) -> void: k.schuld += 1,
		"erloese_laufende_periode": func(k: Konto) -> void: k.periode.erloese += 1,
		"kaufmarke": func(k: Konto) -> void: k.kaufmarken[0].kaufsekunde += 1,
		"summe_seit_beginn": func(k: Konto) -> void: k.summe.betraege[HauptbuchZeile.Art.ZINS] += 1,
		"summe_teu": func(k: Konto) -> void: k.summe.teu += 1,
		"stichtag_s": func(k: Konto) -> void: k.stichtag_s += 43_200,
		"hauptbuchzeile": func(k: Konto) -> void: k.hauptbuch[0].betrag += 1,
	}
	var basis: int = _p(_gefuellt())
	for name: String in aenderungen:
		var w: Wirtschaft = _gefuellt()
		(aenderungen[name] as Callable).call(w.konto(2))
		assert_bool(_p(w) != basis).override_failure_message("Feld %s ändert P nicht" % name).is_true()


# AC-39 und Rundlauf: gleicher Zustand, gleiches P, gleicher nächster Stichtag je Konto
func test_ac39_rundlauf_liefert_gleichen_zustand_pruefsumme_und_stichtag() -> void:
	var w: Wirtschaft = _gefuellt()
	var p: int = _p(w)
	var frisch: Wirtschaft = _wirtschaft(T_W + 999_999)
	assert_bool(_rundlauf(w, frisch)).is_true()
	assert_int(_p(frisch)).is_equal(p)
	assert_int(frisch.konten.size()).is_equal(2)
	for i: int in 2:
		var a: Konto = w.konten[i]
		var b: Konto = frisch.konten[i]
		assert_int(b.quelle).is_equal(a.quelle)
		assert_int(b.besitzer).is_equal(a.besitzer)
		assert_int(b.kasse).is_equal(a.kasse)
		assert_int(b.schuld).is_equal(a.schuld)
		assert_int(b.stichtag_s).is_equal(a.stichtag_s)
		assert_int(b.periode.nummer).is_equal(a.periode.nummer)
		assert_int(b.periode.beginn_s).is_equal(a.periode.beginn_s)
		assert_int(b.periode.erloese).is_equal(a.periode.erloese)
		assert_int(b.hauptbuch.size()).is_equal(a.hauptbuch.size())
		assert_int(b.kaufmarken.size()).is_equal(1)
		assert_str(String(b.kaufmarken[0].klasse)).is_equal(String(a.kaufmarken[0].klasse))
		assert_int(b.kaufmarken[0].kaufsekunde).is_equal(a.kaufmarken[0].kaufsekunde)
		assert_array(b.summe.betraege).is_equal(a.summe.betraege)
		assert_int(b.summe.teu).is_equal(a.summe.teu)
		assert_int(frisch.konto(a.besitzer).stichtag_s).is_equal(a.stichtag_s)
		for z: HauptbuchZeile in a.hauptbuch:
			var g: HauptbuchZeile = b.zeile_suchen(z.periodennummer, z.art)
			assert_object(g).is_not_null()
			assert_int(g.betrag).is_equal(z.betrag)
			assert_int(g.teu).is_equal(z.teu)
			assert_int(g.konto_quelle).is_equal(a.quelle)
			assert_int(g.besitzer).is_equal(a.besitzer)
	assert_int(frisch.naechster_stichtag_s()).is_equal(w.naechster_stichtag_s())


# AC-39: nach dem Laden nichts neu gerechnet, kein zweiter Stichtag, kein Fehler
func test_ac39_laden_rechnet_nichts_neu_und_geplante_ereignisse_haben_je_konto_einen_stichtag() -> void:
	var w: Wirtschaft = _wirtschaft(T_W + 21_600)
	var k: Konto = w.konto(1)
	w.fracht_abgeliefert(1, 1, 2, 20)
	assert_int(k.stichtag_s).is_equal(T_W + 64_800)
	var p: int = _p(w)
	var frisch: Wirtschaft = _wirtschaft(T_W + 70_000)
	var fehler: FehlerPort = FehlerPort.new()
	frisch.fehler_port_setzen(fehler)
	assert_bool(_rundlauf(w, frisch)).is_true()
	assert_int(_p(frisch)).is_equal(p)
	assert_int(fehler.zaehler().wert).is_equal(0)
	var geplant: Array[Ereignis] = frisch.geplante_ereignisse()
	assert_int(geplant.size()).is_equal(2)
	var bei_64800: int = 0
	for e: Ereignis in geplant:
		assert_str(String(e.art)).is_equal("stichtag")
		if e.quelle == frisch.konto(1).quelle and e.zeit == T_W + 64_800:
			bei_64800 += 1
	assert_int(bei_64800).is_equal(1)
	assert_int(frisch.konto(1).periode.erloese).is_equal(w.konto(1).periode.erloese)


# Bitverlust: 2^63 − 1 läuft ohne JS-Zahl und ohne Rundung durch Kodierer und Dekodierer
func test_int64_grenzwerte_sind_nach_dem_rundlauf_bitgleich() -> void:
	var w: Wirtschaft = _wirtschaft()
	var k: Konto = w.konto(1)
	var max64: int = 9223372036854775807
	k.kasse = max64
	k.schuld = max64 - 1
	k.summe.betraege[HauptbuchZeile.Art.ERLOES] = max64 - 2
	k.summe.betraege[HauptbuchZeile.Art.KAUF] = max64
	k.summe.teu = max64 - 3
	w.konto(2).kasse = -max64
	var frisch: Wirtschaft = _wirtschaft()
	assert_bool(_rundlauf(w, frisch)).is_true()
	var g: Konto = frisch.konto(1)
	assert_int(g.kasse).is_equal(max64)
	assert_int(g.schuld).is_equal(max64 - 1)
	assert_int(g.summe.betraege[HauptbuchZeile.Art.ERLOES]).is_equal(max64 - 2)
	assert_int(g.summe.betraege[HauptbuchZeile.Art.KAUF]).is_equal(max64)
	assert_int(g.summe.teu).is_equal(max64 - 3)
	assert_int(frisch.konto(2).kasse).is_equal(-max64)


# Größe: perioden_max 14, volle Hauptbücher -> höchstens 84 Zeilen plus sechs Summen je Konto
func test_volle_hauptbuecher_haben_hoechstens_84_zeilen_und_sechs_summen() -> void:
	var w: Wirtschaft = _wirtschaft()
	assert_int(RegeldatenWa0.regeldaten().perioden_max).is_equal(14)
	for besitzer: int in [1, 2]:
		var k: Konto = w.konto(besitzer)
		var seams: WirtschaftSeams = WirtschaftSeams.new(true)
		seams.kasse_setzen(k, 500_000_000)
		seams.schuld_setzen(k, 3_600_000)
		for i: int in 20:
			w.fracht_abgeliefert(besitzer, 1, 2, 6)
			w.kauf_buchen(besitzer, 1_000, 1, 0)
			w.kommando_anwenden(_kredit(besitzer, "kredit_aufnehmen", 1_000))
			w.kommando_anwenden(_kredit(besitzer, "kredit_tilgen", 500))
			w.stichtag_rechnen(k, k.stichtag_s)
		assert_int(k.hauptbuch.size()).is_less_equal(84)
		assert_int(k.hauptbuch.size()).is_greater(60)
	var frisch: Wirtschaft = _wirtschaft()
	assert_bool(_rundlauf(w, frisch)).is_true()
	for besitzer: int in [1, 2]:
		assert_int(frisch.konto(besitzer).hauptbuch.size()).is_equal(w.konto(besitzer).hauptbuch.size())
		assert_array(frisch.konto(besitzer).summe.betraege).has_size(6)
	assert_int(_p(frisch)).is_equal(_p(w))


func _kredit(besitzer: int, art: String, betrag: int) -> Kommando:
	var kommando: Kommando = Kommando.new()
	kommando.art = StringName(art)
	kommando.besitzer = besitzer
	kommando.nutzdaten = {Wirtschaft.NUTZ_BETRAG: betrag}
	return kommando


# kopieren(): tiefe Kopie, geteilt wird nichts
func test_kopieren_ist_tief_und_aenderungen_beruehren_das_original_nicht() -> void:
	var w: Wirtschaft = _gefuellt()
	var p: int = _p(w)
	var kopie: Wirtschaft = w.kopieren() as Wirtschaft
	assert_int(_p(kopie)).is_equal(p)
	assert_bool(is_same(kopie.konten, w.konten)).is_false()
	for i: int in w.konten.size():
		var a: Konto = w.konten[i]
		var b: Konto = kopie.konten[i]
		assert_bool(a == b).is_false()
		assert_bool(is_same(a.periode, b.periode)).is_false()
		assert_bool(is_same(a.summe, b.summe)).is_false()
		assert_bool(is_same(a.hauptbuch, b.hauptbuch)).is_false()
		assert_bool(is_same(a.kaufmarken, b.kaufmarken)).is_false()
		assert_bool(is_same(a.summe.betraege, b.summe.betraege)).is_false()
		assert_bool(is_same(a.hauptbuch[0], b.hauptbuch[0])).is_false()
		assert_bool(is_same(a.kaufmarken[0], b.kaufmarken[0])).is_false()
	# Änderungen an der Kopie: jede Ebene
	var k: Konto = kopie.konto(1)
	k.kasse += 5
	k.schuld += 5
	k.stichtag_s += 43_200
	k.periode.erloese += 5
	k.hauptbuch[0].betrag += 5
	k.hauptbuch.append(HauptbuchZeile.new())
	k.kaufmarken[0].kaufsekunde += 5
	k.kaufmarken.append(Kaufmarke.new())
	k.summe.betraege[0] += 5
	k.summe.teu += 5
	kopie.konten.clear()
	assert_int(_p(w)).is_equal(p)
	# Änderungen am Original wirken nicht auf eine frische Kopie
	var zweite: Wirtschaft = w.kopieren() as Wirtschaft
	var p2: int = _p(zweite)
	w.konto(2).summe.betraege[3] += 7
	w.konto(2).kaufmarken[0].klasse = &"9"
	w.konto(2).hauptbuch[0].teu += 1
	assert_int(_p(zweite)).is_equal(p2)


# kopieren(): der geschriebene Abschnitt der Kopie ändert sich nicht, wenn das Original läuft
func test_kopieren_abschnitt_der_kopie_bleibt_nach_aenderung_des_originals_gleich() -> void:
	var w: Wirtschaft = _gefuellt()
	var kopie: Wirtschaft = w.kopieren() as Wirtschaft
	var vorher: Array = _schreiben(kopie).werte().duplicate(true)
	var k: Konto = w.konto(1)
	w.stichtag_rechnen(k, k.stichtag_s)
	w.fracht_abgeliefert(1, 1, 2, 3)
	assert_array(_schreiben(kopie).werte()).is_equal(vorher)
	assert_int(_p(kopie)).is_not_equal(_p(w))


# Ablehnung: andere Version, abgeschnittene und überlange Werte, falsche Art, unbekannter Besitzer
func test_lesen_lehnt_unpassende_abschnitte_ab_und_aendert_nichts() -> void:
	var w: Wirtschaft = _gefuellt()
	var werte: Array = _schreiben(w).werte().duplicate(true)
	var ziel: Wirtschaft = _wirtschaft()
	var p: int = _p(ziel)
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(werte), 2)).is_false()
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(werte), 0)).is_false()
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(werte.slice(0, werte.size() - 1)), 1)).is_false()
	var zuviel: Array = werte.duplicate()
	zuviel.append(0)
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(zuviel), 1)).is_false()
	var falsch: Array = werte.duplicate()
	falsch[1] = "x"
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(falsch), 1)).is_false()
	var fremd: Array = werte.duplicate()
	fremd[1] = 0
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(fremd), 1)).is_false()
	var negativ: Array = werte.duplicate()
	negativ[0] = -1
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(negativ), 1)).is_false()
	var riesig: Array = [9223372036854775807]
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(riesig), 1)).is_false()
	assert_int(_p(ziel)).is_equal(p)
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(werte), 1)).is_true()
	assert_int(_p(ziel)).is_equal(_p(w))


# Ablehnung nach Muster: eine Stelle des geschriebenen Abschnitts verändern -> false, Zustand gleich.
# Layout je Konto: 4 Kopfwerte, 7 Periode, Markenzahl, je Marke 2, Zeilenzahl, je Zeile 4, 7 Summe.
func _ablehnen(aendern: Callable) -> void:
	var w: Wirtschaft = _gefuellt()
	var werte: Array = _schreiben(w).werte().duplicate(true)
	aendern.call(werte)
	var ziel: Wirtschaft = _wirtschaft()
	var p: int = _p(ziel)
	assert_bool(ziel.abschnitt_lesen(AbschnittLeser.new(werte), 1)).is_false()
	assert_int(_p(ziel)).is_equal(p)


# Index des ersten Wertes von Konto 1 (nach der Kontozahl) und des Hauptbuchs von Konto 1.
func _hauptbuch_start(werte: Array) -> int:
	var marken: int = werte[1 + 11]
	return 1 + 12 + marken * 2 + 1


func _konto_laenge(werte: Array) -> int:
	var zeilen: int = werte[_hauptbuch_start(werte) - 1]
	return 12 + (werte[12] as int) * 2 + 1 + zeilen * 4 + 7


func test_lesen_lehnt_nicht_aufsteigende_konten_ab() -> void:
	_ablehnen(func(werte: Array) -> void:
		var laenge: int = _konto_laenge(werte)
		var erstes: Array = werte.slice(1, 1 + laenge)
		var zweites: Array = werte.slice(1 + laenge, 1 + 2 * laenge)
		werte.resize(1)
		werte.append_array(zweites)
		werte.append_array(erstes))


func test_lesen_lehnt_doppeltes_konto_ab() -> void:
	_ablehnen(func(werte: Array) -> void:
		var laenge: int = _konto_laenge(werte)
		var erstes: Array = werte.slice(1, 1 + laenge)
		werte.resize(1)
		werte.append_array(erstes)
		werte.append_array(erstes))


func test_lesen_lehnt_ungueltige_art_ab() -> void:
	_ablehnen(func(werte: Array) -> void: werte[_hauptbuch_start(werte) + 1] = 6)


func test_lesen_lehnt_doppelte_hauptbuchzeile_ab() -> void:
	_ablehnen(func(werte: Array) -> void:
		var start: int = _hauptbuch_start(werte)
		werte[start + 4] = werte[start]
		werte[start + 5] = werte[start + 1])


func test_lesen_lehnt_nicht_aufsteigende_hauptbuchzeilen_ab() -> void:
	_ablehnen(func(werte: Array) -> void:
		var start: int = _hauptbuch_start(werte)
		var erste: Array = werte.slice(start, start + 4)
		var zweite: Array = werte.slice(start + 4, start + 8)
		for i: int in 4:
			werte[start + i] = zweite[i]
			werte[start + 4 + i] = erste[i])


func test_lesen_lehnt_betrag_null_ab() -> void:
	_ablehnen(func(werte: Array) -> void: werte[_hauptbuch_start(werte) + 2] = 0)


func test_lesen_lehnt_negativen_betrag_ab() -> void:
	_ablehnen(func(werte: Array) -> void: werte[_hauptbuch_start(werte) + 2] = -5)


func test_lesen_lehnt_negative_teu_einer_zeile_ab() -> void:
	_ablehnen(func(werte: Array) -> void: werte[_hauptbuch_start(werte) + 3] = -1)
