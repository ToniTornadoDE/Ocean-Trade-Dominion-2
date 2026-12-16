## Prüft Wirtschaft im Fork der Prognose und im Kontrollverlauf des Nachweises (Story 022, GDD
## AC-46 und AC-47, ADR-0001 Entscheidung 4, ADR-0005 §2 und §3). Der Hauptverlauf ist ein echter
## [EreignisLauf] mit Stichtagen (Phase des Stichtags aus den Regeln); der Fork entsteht über
## [method KernFork.erzeugen], der Kontrollverlauf über [Kontrollverlauf]. Beide Prüfungen schreiben
## den Hauptverlauf nicht und lesen die Lesesicht ihres Verlaufs ([method Wirtschaft.lesesicht_aufbauen]
## der Kopie, die das Register ihres Forks als Zeitquelle trägt).
extends GdUnitTestSuite

const InDoubleSkript := preload("res://tests/support/wirtschaft/in_double.gd")

const T_W: int = WirtschaftSzenario.T_W
const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const KLASSE: int = 1
const KAUFPREIS_K: int = 7_200_000
const T_EINGRIFF: int = T_W + 10_800
const T_STICHTAG_1: int = T_W + 21_600
const T_STICHTAG_2: int = T_W + 64_800
const WELT_SEED: int = 20261216
const KREDIT: int = 1_000_000
const BETRIEB: int = HauptbuchZeile.Art.BETRIEB
const KREDIT_ART: int = HauptbuchZeile.Art.KREDIT
const ZINS: int = HauptbuchZeile.Art.ZINS
const TILGUNG: int = HauptbuchZeile.Art.TILGUNG
## Eingriffs-ID, die im Log nicht vorkommt: [method Kontrollverlauf._wird_uebernommen] lässt nur
## Kommandos mit `eingriff_id == ohne_eingriff` weg (Vergleich mit `!=`), hier also keines.
const EINGRIFF_OHNE_TREFFER: int = 9_999


## Wirtschaft, deren Fork-Kopie eine eigene Flotten-Quelle bekommt (der `SR-Lesesicht-Double` des
## Forks); ohne [member fork_flotte] verhält sie sich wie [Wirtschaft].
class ForkFlottenWirtschaft extends Wirtschaft:
	var fork_flotte: RefCounted = null

	func kopieren() -> Fachsystem:
		var kopie: Wirtschaft = super.kopieren() as Wirtschaft
		if fork_flotte != null:
			kopie._flotte_quelle = fork_flotte
		return kopie


## `IN-Double`, dessen Kopie wieder ein Kauf-Double ist (die Basis kopiert sich als Leerstub); der
## Test bindet die Wirkung der Kopie an die Wirtschaft ihres Forks.
class KaufDouble extends InDoubleSkript:
	func kopieren() -> Fachsystem:
		return KaufDouble.new(version())


## Ein Hauptverlauf mit seinen Teilen.
class Aufbau extends RefCounted:
	var wirtschaft: ForkFlottenWirtschaft
	var kauf: KaufDouble
	var verlauf: KernFork.Verlauf
	var dienst: KommandoDienst
	var strom: Ereignisstrom


# Baut den Hauptverlauf ab T_W: 1 K, ohne Erlöse, Stichtag +21 600, Strom abonniert. [param flotte] ist
# die Flotte des Hauptverlaufs, [param fork_flotte] die der Fork-Kopie (null: dieselbe Quelle).
func _bauen(flotte: SrLesesichtDouble, fork_flotte: SrLesesichtDouble = null) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	var besitzer: Array[int] = [SPIELER]
	a.wirtschaft = ForkFlottenWirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), flotte, besitzer)
	a.wirtschaft.fork_flotte = fork_flotte
	a.kauf = KaufDouble.new()
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = [a.wirtschaft, a.kauf] as Array[Fachsystem]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(T_W)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.welt_seed = WELT_SEED
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	a.wirtschaft.fehler_port_setzen(FehlerPort.new(v.fehler))
	var register: EreignisseAufbau.ZeitRegister = EreignisseAufbau.ZeitRegister.new()
	register.spielzeit = v.spielzeit
	a.wirtschaft.startzustand_anlegen(Gruendung.new(), register)
	var phase: int = EreignisseAufbau.regeln_befund().regeln.ereignisphasen()[Wirtschaft.EREIGNIS_STICHTAG]
	v.lauf.phasen_setzen({Wirtschaft.EREIGNIS_STICHTAG: phase})
	v.lauf.folgeplan_setzen([Wirtschaft.SCHLUESSEL] as Array[StringName])
	for e: Ereignis in a.wirtschaft.geplante_ereignisse():
		assert_bool(v.lauf.ereignis_planen(e, phase)).is_true()
	a.strom = Ereignisstrom.new({Wirtschaft.EREIGNIS_STICHTAG: 7}, {}, 1_000_000)
	a.strom.abonnieren(1000)
	v.lauf.strom_setzen(a.strom)
	a.dienst = KommandoDienst.new(v.systeme, v.lauf, v.spielzeit, v.besitz, v.log, v.fehler)
	a.verlauf = v
	return a


func _flotte_k(n: int) -> SrLesesichtDouble:
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(SPIELER, KLASSE, n)
	return flotte


# AC-46: Hauptverlauf n_K = 1, Fork n_K = 2 ab dem Kauf.
func _aufbau_ac46() -> Aufbau:
	var fork_flotte: SrLesesichtDouble = _flotte_k(1)
	fork_flotte.flotte_ab(SPIELER, KLASSE, T_EINGRIFF, 2)
	return _bauen(_flotte_k(1), fork_flotte)


func _system(fork: KernFork, schluessel: StringName) -> Fachsystem:
	for system: Fachsystem in fork.systeme():
		if system.schluessel() == schluessel:
			return system
	return null


# Bindet das Kauf-Double des Forks an die Wirtschaft desselben Forks (Prüfung und Wirkung).
func _kauf_im_fork_binden(fork: KernFork) -> void:
	var w: Wirtschaft = _system(fork, Wirtschaft.SCHLUESSEL) as Wirtschaft
	var kauf: KaufDouble = _system(fork, &"investitionen") as KaufDouble
	kauf.pruefer = func(k: Kommando) -> bool:
		return w.kauf_pruefen(k.besitzer, KAUFPREIS_K) == Wirtschaft.GRUND_OK
	kauf.buchen = func(k: Kommando) -> int:
		return KAUFPREIS_K if w.kauf_buchen(k.besitzer, KAUFPREIS_K, Wirtschaft.KAUF_ART_SCHIFF, KLASSE) else 0


func _kauf_kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = InDoubleSkript.ART
	k.besitzer = SPIELER
	return k


func _kredit_eingriff() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
	k.besitzer = SPIELER
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: KREDIT, KommandoDienst.NUTZ_EINGRIFF: true}
	return k


func _summe(w: Wirtschaft) -> String:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	schreiber.schluessel = w.schluessel()
	schreiber.version = w.version()
	w.abschnitt_schreiben(schreiber)
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([schreiber] as Array[AbschnittSchreiber])
	assert_bool(e.ok).is_true()
	return e.als_text()


func _betraege(w: Wirtschaft, art: int) -> Array[int]:
	var liste: Array[int] = []
	for z: HauptbuchZeile in w.konto(SPIELER).hauptbuch:
		if z.art == art:
			liste.append(z.betrag)
	return liste


func _halt(t_s: int) -> HaltMarke:
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = t_s
	return halt


# Zustand des Hauptverlaufs, der durch Fork und Kontrollverlauf nicht wechseln darf.
func _stand(a: Aufbau) -> Array:
	return [_summe(a.wirtschaft), a.strom.eintraege(), a.verlauf.schlange.groesse(),
			a.verlauf.fehler.wert, a.verlauf.log.groesse(), a.verlauf.spielzeit.sekunden(),
			a.wirtschaft.konto(SPIELER).kasse, a.wirtschaft.konto(SPIELER).schuld]


# AC-46: Kauf im Fork: kasse im Fork 2 500 000; der Hauptverlauf hat bei +21 600 kasse 9 800 000;
# P und Ereignisstrom des Hauptverlaufs bleiben unberührt.
func test_ac46_kauf_im_fork_aendert_den_hauptverlauf_nicht() -> void:
	# Referenz: derselbe Hauptverlauf ganz ohne Fork.
	var bezug: Aufbau = _aufbau_ac46()
	bezug.verlauf.lauf.bis(T_STICHTAG_1)

	var a: Aufbau = _aufbau_ac46()
	a.verlauf.lauf.bis(T_EINGRIFF)
	var vorher: Array = _stand(a)
	var fork: KernFork = KernFork.erzeugen(&"prognose", KernFork.KEIN_ERSATZ, a.verlauf)
	_kauf_im_fork_binden(fork)

	var antwort: PruefErgebnis = fork.kommandos.kommando_senden(_kauf_kommando())
	assert_bool(antwort.angenommen).is_true()
	fork.bis(T_STICHTAG_1)

	# Im Fork: Lesesicht der Kopie desselben Forks, gültig zur Zeit des Forks.
	var w_fork: Wirtschaft = _system(fork, Wirtschaft.SCHLUESSEL) as Wirtschaft
	var sicht: WirtschaftLesesicht = w_fork.lesesicht_aufbauen(SPIELER)
	assert_int(sicht.gueltig_ab_s).is_equal(T_STICHTAG_1)
	assert_int(sicht.kasse).is_equal(2_500_000)  # 10 000 000 - 7 200 000 - 300 000
	assert_array(_betraege(w_fork, BETRIEB)).is_equal([300_000])
	assert_int(fork.fehler_wert()).is_equal(0)
	# Der Hauptverlauf ist beim Rechnen des Forks unberührt.
	assert_array(_stand(a)).is_equal(vorher)
	assert_int(a.wirtschaft.konto(SPIELER).kasse).is_equal(10_000_000)
	assert_array(_betraege(a.wirtschaft, BETRIEB)).is_empty()

	# Hauptverlauf rechnet weiter bis +21 600.
	a.verlauf.lauf.bis(T_STICHTAG_1)
	var haupt: WirtschaftLesesicht = a.wirtschaft.lesesicht_aufbauen(SPIELER)
	assert_int(haupt.kasse).is_equal(9_800_000)
	assert_array(_betraege(a.wirtschaft, BETRIEB)).is_equal([200_000])
	# P und Ereignisstrom wie im Lauf ohne Fork.
	assert_str(_summe(a.wirtschaft)).is_equal(_summe(bezug.wirtschaft))
	assert_int(a.strom.eintraege()).is_equal(bezug.strom.eintraege())
	assert_array(Array(a.strom.entnehmen(100))).is_equal(Array(bezug.strom.entnehmen(100)))
	assert_int(a.verlauf.fehler.wert).is_equal(0)
	assert_int(a.verlauf.log.groesse()).is_equal(0)


# AC-46, ADR-0005 §3: Die Kopie trägt eigene Konten, Hauptbuch und Kaufmarken; ein Fehler im Fork
# zählt in E des Forks, nicht in E des Hauptverlaufs.
func test_ac46_fork_hat_eigenen_zustand_und_eigene_fehlersenke() -> void:
	var a: Aufbau = _aufbau_ac46()
	a.verlauf.lauf.bis(T_EINGRIFF)
	var fork: KernFork = KernFork.erzeugen(&"prognose", KernFork.KEIN_ERSATZ, a.verlauf)
	var w_fork: Wirtschaft = _system(fork, Wirtschaft.SCHLUESSEL) as Wirtschaft
	var vorher: Array = _stand(a)

	assert_bool(w_fork == a.wirtschaft).is_false()
	assert_bool(w_fork.konto(SPIELER) == a.wirtschaft.konto(SPIELER)).is_false()
	# Fehler im Fork: Kauf einer unbekannten Klasse (Spieler: zählt in E des Forks).
	assert_bool(w_fork.kauf_buchen(SPIELER, 1, Wirtschaft.KAUF_ART_SCHIFF, 9999)).is_false()
	assert_int(fork.fehler_wert()).is_greater(0)
	assert_int(a.verlauf.fehler.wert).is_equal(0)
	# Zustandsänderung im Fork lässt den Hauptverlauf unberührt.
	assert_bool(w_fork.kauf_buchen(SPIELER, KAUFPREIS_K, Wirtschaft.KAUF_ART_SCHIFF, KLASSE)).is_true()
	assert_int(w_fork.konto(SPIELER).kaufmarken.size()).is_equal(1)
	assert_int(a.wirtschaft.konto(SPIELER).kaufmarken.size()).is_equal(0)
	assert_array(_stand(a)).is_equal(vorher)


# AC-47: Hauptverlauf mit Eingriff i, Kontrollverlauf ohne i.
func test_ac47_kontrollverlauf_ohne_eingriff_hat_keinen_kredit_und_gleiche_betriebskosten() -> void:
	var a: Aufbau = _bauen(_flotte_k(1))
	a.verlauf.lauf.bis(T_EINGRIFF)
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, a.verlauf)

	var eingriff: PruefErgebnis = a.dienst.kommando_senden(_kredit_eingriff())
	assert_bool(eingriff.angenommen).is_true()
	assert_int(eingriff.eingriff_id).is_greater(0)
	a.verlauf.lauf.bis(T_STICHTAG_2)
	var haupt_vorher: Array = _stand(a)

	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, a.verlauf.log, eingriff.eingriff_id, null)
	assert_bool(kontrolle.rechnen(_halt(T_STICHTAG_2))).is_true()

	# Hauptverlauf: kasse 10 400 000, schuld 1 000 000.
	var haupt: WirtschaftLesesicht = a.wirtschaft.lesesicht_aufbauen(SPIELER)
	assert_int(haupt.kasse).is_equal(10_400_000)
	assert_int(haupt.schuld).is_equal(KREDIT)
	assert_array(_betraege(a.wirtschaft, BETRIEB)).is_equal([200_000, 400_000])
	assert_array(_betraege(a.wirtschaft, KREDIT_ART)).is_equal([KREDIT])
	# Kontrollverlauf: kasse 9 400 000, schuld 0, kein Kreditposten, gleiche Betriebskosten.
	var w_kontrolle: Wirtschaft = _system(fork, Wirtschaft.SCHLUESSEL) as Wirtschaft
	var kontrolle_sicht: WirtschaftLesesicht = w_kontrolle.lesesicht_aufbauen(SPIELER)
	assert_int(kontrolle_sicht.gueltig_ab_s).is_equal(T_STICHTAG_2)
	assert_int(kontrolle_sicht.kasse).is_equal(9_400_000)
	assert_int(kontrolle_sicht.schuld).is_equal(0)
	assert_array(_betraege(w_kontrolle, BETRIEB)).is_equal([200_000, 400_000])
	assert_array(_betraege(w_kontrolle, KREDIT_ART)).is_empty()
	assert_int(kontrolle.angenommen_anzahl()).is_equal(0)
	# Ausschluss, keine Ablehnung: Der Eingriff wurde gar nicht erst übernommen.
	assert_array(kontrolle.abgelehnte_indizes()).is_empty()
	assert_int(fork.fehler_wert()).is_equal(0)
	# Voraussetzung der Erwartungen: ohne Erlöse bleibt der Zins am Deckel bei 0, und bei negativem
	# Saldo tilgt nichts automatisch (WA0 hat zins_bp 100, zinsdeckel_pm 150, tilgung_pm 300).
	assert_array(_betraege(a.wirtschaft, ZINS)).is_empty()
	assert_array(_betraege(a.wirtschaft, TILGUNG)).is_empty()
	# Das Rechnen des Kontrollverlaufs ändert den Hauptverlauf nicht.
	assert_array(_stand(a)).is_equal(haupt_vorher)
	assert_int(a.verlauf.fehler.wert).is_equal(0)


# AC-47: Ein Kontrollverlauf ohne Ausschluss (kein Eingriff dieser Kennung im Log) hat dieselbe P
# wie der Hauptverlauf.
func test_ac47_kontrollverlauf_ohne_ausschluss_hat_dieselbe_pruefsumme_wie_der_hauptverlauf() -> void:
	var a: Aufbau = _bauen(_flotte_k(1))
	a.verlauf.lauf.bis(T_EINGRIFF)
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, a.verlauf)
	var eingriff: PruefErgebnis = a.dienst.kommando_senden(_kredit_eingriff())
	assert_bool(eingriff.angenommen).is_true()
	a.verlauf.lauf.bis(T_STICHTAG_2)

	assert_int(eingriff.eingriff_id).is_not_equal(EINGRIFF_OHNE_TREFFER)
	var kontrolle: Kontrollverlauf = Kontrollverlauf.new(fork, a.verlauf.log, EINGRIFF_OHNE_TREFFER, null)
	assert_bool(kontrolle.rechnen(_halt(T_STICHTAG_2))).is_true()

	var w_kontrolle: Wirtschaft = _system(fork, Wirtschaft.SCHLUESSEL) as Wirtschaft
	assert_int(kontrolle.angenommen_anzahl()).is_equal(1)
	assert_str(_summe(w_kontrolle)).is_equal(_summe(a.wirtschaft))
	assert_int(w_kontrolle.konto(SPIELER).kasse).is_equal(10_400_000)
	assert_int(w_kontrolle.konto(SPIELER).schuld).is_equal(KREDIT)
	assert_array(kontrolle.abgelehnte_indizes()).is_empty()
	# Kein Fehler im Fork und keiner im Hauptverlauf (beide E gleich 0, nicht nur gleich).
	assert_int(fork.fehler_wert()).is_equal(0)
	assert_int(a.verlauf.fehler.wert).is_equal(0)


# kopieren() auf plain Wirtschaft: die Flotten-Quelle (gelesene Eingabe) wird geteilt, Konten nicht.
func test_kopieren_teilt_flotten_quelle_per_identitaet_aber_keine_konten() -> void:
	var flotte: SrLesesichtDouble = _flotte_k(1)
	var besitzer: Array[int] = [SPIELER]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), flotte, besitzer)
	var register: EreignisseAufbau.ZeitRegister = EreignisseAufbau.ZeitRegister.new()
	register.spielzeit = Spielzeit.new(T_W)
	w.startzustand_anlegen(Gruendung.new(), register)

	var kopie: Wirtschaft = w.kopieren() as Wirtschaft

	assert_object(kopie.get(&"_flotte_quelle")).is_same(flotte)
	assert_object(kopie.konto(SPIELER)).is_not_same(w.konto(SPIELER))
	assert_object(kopie.konto(SPIELER).periode).is_not_same(w.konto(SPIELER).periode)
