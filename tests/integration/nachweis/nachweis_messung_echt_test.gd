## Nachweis Story 025: Messung mit echtem Kern und echter Wirtschaft (GDD nachweis.md AC-50, AC-51, AC-58, Regeln 3 bis 5;
## TR-nachweis-003). Kern und Fachsysteme sind echt ([EchterKernAufbau]); Uhr, Scheibe und Speicher sind Fakes. Der echte
## [Nachweis] hängt wie beim Host am Kern. `fenster_max_s` ist 28 800 s, damit das Fenster nach acht Stunden endet (AC-2 Teil 2: ein Tag).
## Die Kontrolle ohne Eingriff liefert ein zweiter, bitgleicher Kern, der den Eingriff nie erhält: sein Hauptbuch ist die
## unabhängige Gegenprobe zum Wert, den der Nachweis aus dem Kontrollverlauf misst.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")
const TEXTE: String = "res://assets/data/darstellung/nachweis_texte.json"
const SPIELER: int = 1
const FENSTER_S: int = 28_800
const VORLAUF_S: int = 86_400
const SCHRITT_S: int = 3_600
const KEIN_VERSATZ: int = -1_000_000
## Soll-Schiffszahl des Eingriffs: Auf ein Schiff gemindert, misst der Nachweis ein Ergebnis ungleich 0 (auf 3 bleibt es im
## Aufbau 0, und ein Test 0 gleich 0 bewiese nichts).
const SOLL: int = 1
## Fensterlänge für AC-2 Teil 2: Im 8-Stunden-Fenster ab dem Stichtag bucht der Aufbau keinen Erlös mehr (Haupt und Kontrolle
## nur Betrieb, Ergebnis 0); über einen Tag wirkt die Minderung (gemessen +40 000, gleich der Hauptbuchdifferenz).
const FENSTER_STICHTAG_S: int = 86_400
const ERLOES: StringName = WirtschaftLesesicht.ART_ERLOES
const BETRIEB: StringName = WirtschaftLesesicht.ART_BETRIEB
## AC-3 (Szenario `KV-1`, Offsets ab Szenariobeginn): Besitzer der KI, Eingriff, sein Fenster und die Sekunde des KI-Zugs darin.
const KI: int = 2
const KI_EINGRIFF_S: int = 4000
const KI_FENSTER_S: int = 3600
const KI_ZUG_S: int = 7200
## Offset des Seams, der in `KV-1` für die Ladewirkung des Eingriffs steht.
const KI_SEAM_S: int = 5000
## Kasse von Besitzer 1: vor dem Eingriff zu knapp für ein Schiff (7 200 000), nach seiner Wirkung ausreichend; Kauf danach.
const KI_KASSE_KNAPP_S: int = 3700
const KASSE_KNAPP: int = 5_000_000
const KASSE_REICHT: int = 10_000_000
const KI_KAUF_S: int = 5100

var _eingaben: NachweisFertigstellen.FertigEingaben


## Ein Lauf: Kern, Nachweis und Zeit des Zwischenstands.
class Lauf extends RefCounted:
	var a: EchterKernAufbau
	var nachweis: Nachweis
	var t_z: int = -1
	var fenster_s: int = FENSTER_S
	var eingriff: PruefErgebnis = null


func before_test() -> void:
	_eingaben = NachweisFertigstellen.FertigEingaben.new()


# Hängt den echten Nachweis wie der Host an den Kern; muss vor der Gründung laufen.
func _nachweis_anbinden(a: EchterKernAufbau, nachweis: Nachweis, fenster_s: int) -> void:
	a.kern.nachweis_anmelden(nachweis)
	nachweis.planer_quelle_setzen(a.kern.kontroll_planer)
	nachweis.stellschrauben_setzen(a.befund.nachweis_stellschrauben)
	var p: PrognoseEinstellungen = a.befund.prognose_einstellungen
	var pm: Array[int] = [p.stufe_klein_pm, p.stufe_mittel_pm, p.stufe_gross_pm]
	nachweis.fenster_max_quelle_setzen(func() -> int: return fenster_s)
	nachweis.schwellen_quelle_setzen(func() -> Array[int]: return pm)
	_eingaben.messpunkte_s = p.messpunkte_s
	_eingaben.bk_min = 1
	_eingaben.erloes_grund = 1
	_eingaben.n_je_klasse = [1]
	_eingaben.kosten_tag_je_klasse = [1]
	nachweis.fertig_quelle_setzen(func() -> NachweisFertigstellen.FertigEingaben: return _eingaben)


# [param stichtag_versatz]: ohne Wert (`KEIN_VERSATZ`) beginnt der Eingriff nach dem Vorlauf; sonst rechnet der Lauf nach dem
# Vorlauf weiter bis zur Sekunde `naechster Stichtag + stichtag_versatz` und setzt den Eingriff dort.
func _lauf(mit_eingriff: bool, soll: int = 3, schiffe_zusatz: bool = true, stichtag_versatz: int = KEIN_VERSATZ,
		fenster_s: int = FENSTER_S) -> Lauf:
	var l: Lauf = Lauf.new()
	l.fenster_s = fenster_s
	l.a = EchterKernAufbau.bauen()
	assert_array(l.a.startfehler).is_empty()
	var kb: Dictionary = Fracht30Lauf.klasse_b_lesen()
	kb["fenster_max_s"] = str(fenster_s)
	assert_bool(l.a.kern.klasse_b_uebernehmen(kb)).is_true()
	l.nachweis = Nachweis.new()
	_nachweis_anbinden(l.a, l.nachweis, fenster_s)
	assert_bool(l.a.gruenden()).is_true()
	l.a.bestuecken()
	# Fünf Schiffe auf der Linie, damit `schiffszahl_setzen` mindern kann (der Aufbau legt nur eines an).
	var schiffe: SchiffeSystem = l.a.system(&"schiffe") as SchiffeSystem
	for nr: int in (range(2, 6) if schiffe_zusatz else []):
		schiffe.api().schiff_anlegen(SPIELER * 8388608 + nr, SPIELER, EchterKernAufbau.HEIMATHAFEN, EchterKernAufbau.KLASSE_K)
	if schiffe_zusatz:
		schiffe.schiffszahl_teilwirkung(SPIELER, EchterKernAufbau.LINIE, 5)
	l.a.abarbeiten()
	l.a.live(VORLAUF_S, SCHRITT_S)
	if stichtag_versatz != KEIN_VERSATZ:
		var t_s: int = (l.a.system(&"wirtschaft") as Wirtschaft).naechster_stichtag_s()
		assert_int(t_s + stichtag_versatz).is_greater(l.a.kern.spielzeit_s())
		l.a.live(t_s + stichtag_versatz - l.a.kern.spielzeit_s(), SCHRITT_S)
		assert_int(l.a.kern.spielzeit_s()).is_equal(t_s + stichtag_versatz)
	if mit_eingriff:
		l.t_z = l.a.kern.spielzeit_s()
		var k: Kommando = Kommando.new()
		k.art = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
		k.besitzer = SPIELER
		k.nutzdaten = {SchiffeSystem.NUTZ_LINIE: EchterKernAufbau.LINIE, SchiffeSystem.NUTZ_SOLL: soll,
				KommandoDienst.NUTZ_EINGRIFF: true}
		l.eingriff = l.a.kern.zwischenstand_ablauf().senden(k, l.t_z)
	return l


func _sicht(a: EchterKernAufbau) -> WirtschaftLesesicht:
	return (a.system(&"wirtschaft") as Wirtschaft).lesesicht_aufbauen(SPIELER)


# Rechnet bis zur Fenstergrenze `t_z + fenster_s` (Abwesenheit, Nachholen) und arbeitet ab. Das Fenster schließt der Kern
# erst, wenn die Zielzeit hinter der Grenze liegt; [method _fenster_schliessen] folgt danach.
func _bis_grenze(l: Lauf) -> void:
	l.a.uhr.vorwaerts(l.fenster_s)
	l.a.kern.zeit_pruefen()
	l.a.kern.auf_zielzeit_vorruecken()
	l.a.abarbeiten()


# Eine Sekunde weiter: Die Grenze liegt jetzt vor der Zielzeit, der Kern schließt das Fenster und der Nachweis sichert den
# Hauptwert in der Sekunde `t_ende`; die Kontrolle läuft bis zum Halt.
func _fenster_schliessen(l: Lauf) -> void:
	l.a.uhr.vorwaerts(1)
	l.a.kern.zeit_pruefen()
	l.a.kern.auf_zielzeit_vorruecken()
	l.a.abarbeiten()


func _be(a: EchterKernAufbau) -> int:
	var s: WirtschaftLesesicht = _sicht(a)
	var t: int = a.kern.spielzeit_s()
	return s.wert_kumuliert(ERLOES, t) - s.wert_kumuliert(BETRIEB, t)


# Sicht des Registers über die echten Systeme zur aktuellen Spielzeit; `betriebskosten` liest der Nachweis über
# [method NachweisMessung.messwerte_lesen] (Abweichung, siehe Story: ohne Schiffe-Sicht zur Sekunde ist `gueltig` falsch,
# der Wert selbst wird trotzdem gelesen).
func _betrieb_nachweis(a: EchterKernAufbau) -> int:
	var t: int = a.kern.spielzeit_s()
	var reg: LesesichtRegister = LesesichtRegister.new(Spielzeit.new(t), a.kern.module_in_ordnung())
	return NachweisMessung.messwerte_lesen(reg, t).betriebskosten


func test_ac2_betriebskosten_springen_am_stichtag_nicht() -> void:
	var l: Lauf = _lauf(false, 3, false)
	var w: Wirtschaft = l.a.system(&"wirtschaft") as Wirtschaft
	var t_s: int = w.naechster_stichtag_s()
	assert_int(t_s).is_greater(l.a.kern.spielzeit_s() + 1)
	l.a.live(t_s - 1 - l.a.kern.spielzeit_s(), SCHRITT_S)
	assert_int(l.a.kern.spielzeit_s()).is_equal(t_s - 1)
	var davor: int = _betrieb_nachweis(l.a)
	l.a.live(1, 1)
	var im_stichtag: int = _betrieb_nachweis(l.a)
	l.a.live(1, 1)
	var danach: int = _betrieb_nachweis(l.a)
	# Bei einem K (800 000 je Tag) wächst der Betrieb um höchstens 10 je Sekunde und nie rückwärts.
	# Obergrenze je Sekunde aus der Flotte: Σ Schiffe × `betriebskosten_tag` / 86 400, aufgerundet (bei einem K höchstens 10).
	var sicht: WirtschaftLesesicht = _sicht(l.a)
	var je_tag: int = 0
	for klasse: Variant in sicht.flotte:
		je_tag += (sicht.flotte[klasse] as int) * (sicht.betriebskosten_tag[klasse] as int)
	var grenze: int = (je_tag + 86_399) / 86_400
	assert_int(grenze).is_greater(0)
	assert_int(im_stichtag - davor).is_between(0, grenze)
	assert_int(danach - im_stichtag).is_between(0, grenze)
	# Kein Sprung: Beide Schritte unterscheiden sich um höchstens 1 (Rundung).
	assert_int(absi((danach - im_stichtag) - (im_stichtag - davor))).is_less_equal(1)


# AC-1: Bis zur Fork-Korrektur (dd25ff5d) lieferte der Kontrollverlauf im Fenster keinen Erlös, der unabhängige Kern ohne
# Eingriff aber 232 500; `ergebnis_BE` wich um genau diesen Betrag ab (siehe Completion Notes der Story).
func test_ac1_ergebnis_be_gleicht_der_hauptbuchdifferenz_von_haupt_und_kontrolle() -> void:
	var l: Lauf = _lauf(true, SOLL)
	assert_str(String(l.eingriff.grund)).is_equal("")
	assert_bool(l.eingriff.angenommen).is_true()
	var be_zwischen: int = _be(l.a)
	_bis_grenze(l)
	var kontrolle: Lauf = _lauf(false, SOLL)
	var kontrolle_zwischen: int = _be(kontrolle.a)
	_bis_grenze(kontrolle)
	assert_int(l.a.kern.spielzeit_s()).is_equal(l.t_z + FENSTER_S)
	var haupt_delta: int = _be(l.a) - be_zwischen
	var kontroll_delta: int = _be(kontrolle.a) - kontrolle_zwischen
	_fenster_schliessen(l)
	assert_bool(l.nachweis.fenster_freigegeben(l.t_z)).is_true()
	var eintrag: NachweisEintrag = l.nachweis.eintrag_finden(l.eingriff.eingriff_id)
	assert_object(eintrag).is_not_null()
	assert_str(String(eintrag.grund)).is_equal("")
	assert_bool(eintrag.fertig).is_true()
	assert_int(haupt_delta - kontroll_delta).is_not_equal(0)
	assert_int(eintrag.ergebnis).is_equal(haupt_delta - kontroll_delta)


# Ergebnis des fertigen Eintrags für denselben Eingriff, gesetzt in Sekunde `Stichtag + versatz`.
func _ergebnis_um_stichtag(versatz: int) -> int:
	var l: Lauf = _lauf(true, SOLL, true, versatz, FENSTER_STICHTAG_S)
	assert_bool(l.eingriff.angenommen).is_true()
	_bis_grenze(l)
	_fenster_schliessen(l)
	assert_bool(l.nachweis.fenster_freigegeben(l.t_z)).is_true()
	var eintrag: NachweisEintrag = l.nachweis.eintrag_finden(l.eingriff.eingriff_id)
	assert_object(eintrag).is_not_null()
	assert_str(String(eintrag.grund)).is_equal("")
	assert_bool(eintrag.fertig).is_true()
	return eintrag.ergebnis


# AC-2 Teil 2 (GDD AC-51): Dieselbe Maßnahme 1 s vor und 1 s nach dem Stichtag, gleiche Fensterlänge, unveränderte Lage:
# gleiches `ergebnis_BE`. Liegt der Stichtag im Fenster, darf seine Buchung das Ergebnis nicht verschieben.
func test_ac2_massnahme_vor_und_nach_dem_stichtag_misst_gleich() -> void:
	var vor: int = _ergebnis_um_stichtag(-1)
	var nach: int = _ergebnis_um_stichtag(1)
	# Ein Ergebnis 0 bewiese nichts (siehe [constant SOLL], [constant FENSTER_STICHTAG_S]).
	assert_int(vor).is_not_equal(0)
	assert_int(nach).is_equal(vor)


# Szenario `KV-1` (Eingriff: Taktwechsel der Startlinie) mit einem Ergebnis ungleich 0: Seams stehen für die Wirkung des Eingriffs
# und laufen nur im Hauptverlauf. Neben der geladenen Welt-Ladung bringt er Geld, von dem Besitzer 1 später ein Schiff kauft (ID 0).
# Ohne den Eingriff scheitert dieser Kauf an der Kasse (GDD Edge Case „`schiff_kaufen` (ID 0) im Kontrollverlauf“): Der Betrieb des
# Schiffs steckt im Ergebnis und ist keine Ursache. [param mit_eingriff] false ist der Lauf ohne Eingriff und ohne seine Wirkung.
func _ki_szenario(mit_eingriff: bool) -> Szenarien.Szenario:
	var s: Szenarien.Szenario = Szenarien.kv_1()
	s.seams.insert(0, {"offset": KI_KASSE_KNAPP_S, "art": Szenarien.SEAM_KASSE, "besitzer": SPIELER, "betrag": KASSE_KNAPP})
	s.seams.append({"offset": KI_SEAM_S, "art": Szenarien.SEAM_KASSE, "besitzer": SPIELER, "betrag": KASSE_REICHT})
	if not mit_eingriff:
		s.spieler_kommandos = []
		s.seams = s.seams.filter(func(seam: Dictionary) -> bool: return (seam["offset"] as int) != KI_SEAM_S)
	s.spieler_kommandos.append({"offset": KI_KAUF_S, "art": &"schiff_kaufen", "nutzdaten": InvestitionenKauf.schiff_nutzdaten(1, 1)})
	return s


# Baut das Szenario mit angemeldetem Nachweis und Fenster [constant KI_FENSTER_S]; der Lauf steht am Szenariobeginn.
func _ki_aufbauen(s: Szenarien.Szenario, nachweis: Nachweis) -> Szenarien.Lauf:
	s.vor_gruendung = func(a: EchterKernAufbau) -> void:
		var kb: Dictionary = Fracht30Lauf.klasse_b_lesen()
		kb["fenster_max_s"] = str(KI_FENSTER_S)
		assert_bool(a.kern.klasse_b_uebernehmen(kb)).is_true()
		_nachweis_anbinden(a, nachweis, KI_FENSTER_S)
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	return l


# Arten der Kommandos der KI in der Sekunde ihres Zugs (Offset [constant KI_ZUG_S]).
func _ki_zug(log: KommandoLog, s0: int) -> Array[String]:
	var arten: Array[String] = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == KI and k.zeitstempel == s0 + KI_ZUG_S:
			arten.append(String(k.art))
	return arten


# AC-3 (GDD AC-58): Ohne den Eingriff handelt die KI im Kontrollverlauf anders als im Hauptverlauf. Das Ergebnis ist die
# Hauptbuchdifferenz zum Lauf ohne Eingriff und ungleich 0, kein Erklärwert erreicht die Schwelle: `ursache` 0, Satz nur mit dem Was.
func test_ac3_ki_reaktion_im_kontrollverlauf_ohne_ursache() -> void:
	var s: Szenarien.Szenario = _ki_szenario(true)
	var nachweis: Nachweis = Nachweis.new()
	var l: Szenarien.Lauf = _ki_aufbauen(s, nachweis)
	Szenarien.laufen(l, s, KI_EINGRIFF_S + KI_FENSTER_S)
	assert_int(l.spieler_ergebnisse.size()).is_equal(2)
	for ergebnis: PruefErgebnis in l.spieler_ergebnisse:
		assert_str(String(ergebnis.grund)).is_empty()
	var eingriff: int = l.spieler_ergebnisse[0].eingriff_id
	var haupt_be: int = _be(l.a)
	var ohne: Szenarien.Szenario = _ki_szenario(false)
	var r: Szenarien.Lauf = _ki_aufbauen(ohne, Nachweis.new())
	Szenarien.laufen(r, ohne, KI_EINGRIFF_S + KI_FENSTER_S)
	var ohne_be: int = _be(r.a)
	assert_int(r.spieler_ergebnisse.size()).is_equal(1)
	assert_bool(r.spieler_ergebnisse[0].angenommen).is_false()
	Szenarien.laufen(l, s, KI_EINGRIFF_S + KI_FENSTER_S + 1)

	# Voraussetzung: Im selben Zug handelt die KI in den beiden Verläufen verschieden.
	var z: KontrollVerwaltung.Zwischenstand = l.a.kern.kontroll_verwaltung().get(&"_zwischenstaende")[0]
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, z.fork.als_verlauf())
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = l.s0 + KI_EINGRIFF_S + KI_FENSTER_S
	var haupt_log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	assert_bool(Kontrollverlauf.new(fork, haupt_log, eingriff, null).rechnen(halt)).is_true()
	assert_array(_ki_zug(haupt_log, l.s0)).is_equal(["region_erschliessen"])
	assert_array(_ki_zug(fork.get(&"_log") as KommandoLog, l.s0)).is_equal(["linie_kaufen"])

	var e: NachweisEintrag = nachweis.eintrag_finden(eingriff)
	assert_object(e).is_not_null()
	assert_bool(nachweis.fenster_freigegeben(l.s0 + KI_EINGRIFF_S)).is_true()
	assert_bool(e.fertig).is_true()
	assert_str(String(e.grund)).is_empty()
	# Nur Betrieb: Das zweite Schiff kostet, eigene Fracht gibt es in keinem der beiden Verläufe.
	assert_int(e.ergebnis).is_less(0)
	assert_int(e.ergebnis).is_equal(haupt_be - ohne_be)
	assert_int(e.ursache).is_equal(0)
	assert_int(l.a.kern.fehler_wert()).is_equal(0)
	var sprache: NachweisSatz = NachweisSatz.aus_text(FileAccess.get_file_as_string(TEXTE))
	var was: String = sprache.was(e, "Startlinie")
	assert_str(was).is_not_empty()
	var warum: String = sprache.warum(e.ursache, e.ergebnis)
	assert_str(warum).is_empty()
	assert_str(sprache.satz(was, warum)).is_equal(sprache.satz(was, ""))
	# Gegenprobe: Mit einer Ursache bekäme derselbe Eintrag einen anderen Satz.
	assert_str(sprache.satz(was, sprache.warum(1, e.ergebnis))).is_not_equal(sprache.satz(was, warum))
