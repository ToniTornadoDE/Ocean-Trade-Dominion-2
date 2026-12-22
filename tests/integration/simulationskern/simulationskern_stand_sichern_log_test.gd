## Prüft [method EchterKernAufbau.stand_sichern] gegen die echte Sicherung (`Kern._nachhol_sichern`): Der Platz
## trägt `log_beginn`, `log_ende` (Abschnitt `kern`) und das Log dazwischen (Abschnitt `log`). Der Stand aus dem
## Testhelfer muss dieselben drei Felder füllen, sonst lehnt der Kern ihn nach einer echten Sicherung mit
## `log_ende_unstimmig` ab (Folgearbeit aus production/session-state/active.md, Story simulationskern/066).
## Eine echte Sicherung zählt nur Journal-Einträge des geladenen Standes (GDD Regel 9); darum lädt der Test zuerst
## einen Stand mit zwei Journal-Kommandos und löst die Sicherung über das Verstecken des Tabs aus.
extends GdUnitTestSuite

const PUNKT_S: int = 3600
const ABSTAND_S: int = 60
const BETRAG: int = 1000


func _start() -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	a.abarbeiten()
	a.bestuecken()
	a.live(PUNKT_S, PUNKT_S)
	return a


func _kredit(zeit_s: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
	k.besitzer = EchterKernAufbau.BESITZER
	k.zeitstempel = zeit_s
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: BETRAG}
	return k


func _laden(stand: LadeStand, uhr_s: int, log_voll: bool) -> EchterKernAufbau:
	var b: EchterKernAufbau = EchterKernAufbau.bauen(uhr_s)
	assert_array(b.startfehler).is_empty()
	b.kern.log_voll = log_voll
	Laden.new(b.speicher).platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	assert_bool(b.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	b.abarbeiten()
	assert_str(String(b.kern.lade_grund())).is_empty()
	return b


# Lädt den Stand von [param a] mit zwei Journal-Kommandos nach dem Sicherungspunkt, lässt beide wirken und löst
# beim Verstecken eine echte Sicherung aus. Danach zählt `log_ende` die beiden Kommandos.
func _nach_echter_sicherung(log_voll: bool) -> EchterKernAufbau:
	var a: EchterKernAufbau = _start()
	var stand: LadeStand = a.stand_sichern()
	var t: int = a.kern.spielzeit_s()
	stand.eintraege = [
		JournalWiedergabe.Eintrag.aus_kommando(0, 1, _kredit(t + ABSTAND_S)),
		JournalWiedergabe.Eintrag.aus_kommando(1, 1, _kredit(t + 2 * ABSTAND_S)),
	] as Array[JournalWiedergabe.Eintrag]
	var b: EchterKernAufbau = _laden(stand, a.uhr.jetzt_s(), log_voll)
	b.live(PUNKT_S, PUNKT_S)
	assert_int(b.kern.log_laenge()).is_equal(2)
	b.kern.sichtbarkeit_setzen(false)
	b.abarbeiten()
	return b


# Mit `log_voll` beginnt das Log des Platzes bei 0: der Stand trägt beide Kommandos in Log-Reihenfolge.
func test_stand_traegt_das_log_der_echten_sicherung() -> void:
	# Arrange
	var b: EchterKernAufbau = _nach_echter_sicherung(true)

	# Act
	var stand: LadeStand = b.stand_sichern()

	# Assert
	assert_int(stand.log_ende).is_equal(2)
	assert_int(stand.log_beginn).is_equal(0)
	var arten: Array[String] = []
	var besitzer: Array[int] = []
	var abstaende: Array[int] = []
	for k: Kommando in stand.log:
		arten.append(String(k.art))
		besitzer.append(k.besitzer)
		abstaende.append(k.zeitstempel - stand.log[0].zeitstempel)
	var kredit: String = String(Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN)
	assert_array(arten).is_equal([kredit, kredit])
	assert_array(besitzer).is_equal([EchterKernAufbau.BESITZER, EchterKernAufbau.BESITZER])
	assert_array(abstaende).is_equal([0, ABSTAND_S])


# Der Stand lädt in einen neuen Kern: gleiches Log, gleiche Prüfsumme. Ohne das Log lehnte der Kern ihn ab.
func test_stand_mit_log_laedt_ohne_ablehnung() -> void:
	# Arrange
	var b: EchterKernAufbau = _nach_echter_sicherung(true)
	var stand: LadeStand = b.stand_sichern()

	# Act
	var c: EchterKernAufbau = _laden(stand, b.uhr.jetzt_s(), true)

	# Assert
	assert_int(c.kern.log_laenge()).is_equal(2)
	assert_str(c.summe()).is_equal(b.summe())


# Ohne `log_voll` und ohne Zwischenstand ist `log_beginn` gleich `log_ende` (GDD Regel 14): das Log des Platzes ist
# leer, der geladene Kern hält zwei Platzhalter.
func test_gekuerztes_log_ist_leer_und_laedt() -> void:
	# Arrange
	var b: EchterKernAufbau = _nach_echter_sicherung(false)

	# Act
	var stand: LadeStand = b.stand_sichern()
	var c: EchterKernAufbau = _laden(stand, b.uhr.jetzt_s(), false)

	# Assert
	assert_int(stand.log_ende).is_equal(2)
	assert_int(stand.log_beginn).is_equal(2)
	assert_array(stand.log).is_empty()
	assert_int(c.kern.log_laenge()).is_equal(2)
	assert_str(c.summe()).is_equal(b.summe())


# Vor jeder echten Sicherung sind beide Grenzen 0 und das Log ist leer, wie bisher.
func test_ohne_echte_sicherung_bleibt_das_log_leer() -> void:
	var a: EchterKernAufbau = _start()
	var stand: LadeStand = a.stand_sichern()
	assert_int(stand.log_ende).is_equal(0)
	assert_int(stand.log_beginn).is_equal(0)
	assert_array(stand.log).is_empty()
