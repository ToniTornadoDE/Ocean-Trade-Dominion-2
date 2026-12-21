## Zeitraffer-Story 009: Logbuch-Haltung F7 und Kennzeichen „verworfen“ (AC-11), Ereigniszeile nach `nachlauf_s` und
## Spielstand ohne `logbuch` (AC-25). GDD `zeitraffer-rueckkehr-logbuch.md` Regel 18, F7, Edge Cases.
## Die Zusammenfassungen sind gefälscht: Zeilen kommen über [method LogbuchHaltung.eintraege_aufnehmen], wie später
## aus Story 010. Liest die echte Regeldatei des Zeitraffers wie `lauf_uhr_test.gd`.
extends GdUnitTestSuite

const PFAD: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## `besuch_pause_s` aus `assets/data/regeldaten/kern_klasse_b.json` (Kern, Klasse B).
const BESUCH_PAUSE_S: int = 300
## AC-11: Startwerte `logbuch_zeilen_max` und `logbuch_alter_s` (Grenzwerte des Kriteriums).
const AC11_ZEILEN_MAX: int = 128
const AC11_ALTER_S: int = 604800
## AC-11: 200 Zusammenfassungen über 10 Tage, gleichmäßig verteilt.
const AC11_ANZAHL: int = 200
const TAG_S: int = 86400
const AC11_ABSTAND_S: int = 10 * TAG_S / AC11_ANZAHL
## Erste Weltzeit der Testzeilen; ungleich 0, damit eine fehlende Grenze auffällt.
const T_START: int = 1_000_000
## Art der Testzeilen (vorläufig, Story 010 legt die Arten fest).
const ART_EREIGNIS: int = 2
## `nachlauf_s` von Ereignisse (klein); hier nur ein Testwert, die Regeldatei gehört dem fremden System.
const NACHLAUF_S: int = 3600

var _regeln: ZeitrafferRegeln


func before_test() -> void:
	_regeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD), BESUCH_PAUSE_S)


# [param anzahl] gefälschte Zusammenfassungen ab [param t_erste] im Abstand [param abstand_s], chronologisch.
func _zeilen(anzahl: int, t_erste: int, abstand_s: int) -> Array[LogbuchQuelle.Zeile]:
	var liste: Array[LogbuchQuelle.Zeile] = []
	for i: int in anzahl:
		liste.append(LogbuchQuelle.Zeile.new(t_erste + i * abstand_s, ART_EREIGNIS, i % 3, i))
	return liste


# Quelle mit gesetzter Besuchsgrenze [param neu_ab_s].
func _quelle(neu_ab_s: int) -> LogbuchQuelle:
	var q: LogbuchQuelle = LogbuchQuelle.new()
	q.zeiten_setzen(neu_ab_s, neu_ab_s)
	return q


# Nachweis-Double: ein [LesesichtPort] ohne Kern, dessen Nachweis-Lesesicht [param anzahl] Fenster trägt.
class NachweisPortDouble:
	extends LesesichtPort

	var fenster_anzahl: int = 0

	func snapshot() -> Snapshot:
		var s: Snapshot = Snapshot.new()
		s.snapshot_id = 1
		return s

	func kern_status() -> KernStatus:
		return KernStatus.new()

	func log_lesen(_ab_index: int, _max_n: int) -> Array[LogEintrag]:
		var leer: Array[LogEintrag] = []
		return leer

	func zusammenfassungen_lesen(_ab_folge: int, _max_n: int) -> PackedInt64Array:
		return PackedInt64Array()

	func zusammenfassungen_ende() -> int:
		return 0

	func zusammenfassungen_verworfen() -> int:
		return 0

	func nachweis_lesen(snapshot_: Snapshot) -> Lesesicht:
		var sicht: NachweisLesesicht = NachweisLesesicht.new()
		sicht.snapshot_id = snapshot_.snapshot_id
		for i: int in fenster_anzahl:
			var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
			f.beginn_s = (i + 1) * TAG_S
			f.zustand = NachweisZustand.Wert.BEREIT
			sicht.fenster.append(f)
		return sicht


func test_regeldatei_startwerte_entsprechen_ac11() -> void:
	assert_object(_regeln).is_not_null()
	assert_int(_regeln.logbuch_zeilen_max).is_equal(AC11_ZEILEN_MAX)
	assert_int(_regeln.logbuch_alter_s).is_equal(AC11_ALTER_S)


# AC-11
func test_200_zusammenfassungen_ueber_10_tage_haelt_neueste_128_und_setzt_verworfen() -> void:
	# Arrange: letzter Besuch vor der ersten Zeile.
	var q: LogbuchQuelle = _quelle(T_START - 1)
	var haltung: LogbuchHaltung = LogbuchHaltung.new(q, _regeln)
	var neue: Array[LogbuchQuelle.Zeile] = _zeilen(AC11_ANZAHL, T_START, AC11_ABSTAND_S)
	var jetzt_s: int = neue[AC11_ANZAHL - 1].zeit

	# Act: Besuch beginnt.
	var gefallen: int = haltung.eintraege_aufnehmen(neue, jetzt_s, 0)
	var liste: LogbuchListe = LogbuchListe.bauen(q, null, null, LogbuchHaltung.grenze_s(q, 0))

	# Assert
	assert_int(q.zeilen_anzahl()).is_equal(AC11_ZEILEN_MAX)
	assert_int(gefallen).is_equal(AC11_ANZAHL - AC11_ZEILEN_MAX)
	var gehalten: Array[LogbuchQuelle.Zeile] = q.zeilen()
	for i: int in gehalten.size():
		assert_int(gehalten[i].zeit).is_greater_equal(jetzt_s - AC11_ALTER_S)
		assert_int(gehalten[i].zeit).is_equal(neue[AC11_ANZAHL - AC11_ZEILEN_MAX + i].zeit)
	assert_bool(q.verworfen()).is_true()
	assert_bool(liste.verlauf[0].ist_hinweis()).is_true()
	assert_str(String(liste.verlauf[0].text_schluessel)).is_equal(String(LogbuchListe.HINWEIS_NICHT_GEHALTEN))
	assert_int(liste.verlauf_zeilen_anzahl()).is_equal(AC11_ZEILEN_MAX)


# AC-11 (F7, Alter): Unter der Obergrenze fällt trotzdem jede Zeile älter als `logbuch_alter_s`.
func test_wenige_zeilen_aelter_als_alter_fallen_trotz_platz() -> void:
	var q: LogbuchQuelle = _quelle(T_START - 1)
	var haltung: LogbuchHaltung = LogbuchHaltung.new(q, _regeln)
	var neue: Array[LogbuchQuelle.Zeile] = _zeilen(3, T_START, TAG_S)
	var jetzt_s: int = T_START + 2 * TAG_S + _regeln.logbuch_alter_s - TAG_S + 1

	var gefallen: int = haltung.eintraege_aufnehmen(neue, jetzt_s, 0)

	assert_int(gefallen).is_equal(2)
	assert_int(q.zeilen_anzahl()).is_equal(1)
	assert_int(q.zeile(0).zeit).is_equal(T_START + 2 * TAG_S)
	assert_bool(q.verworfen()).is_true()


# AC-11 (F7, Grenze): `t_zeile = jetzt − logbuch_alter_s` bleibt.
func test_zeile_genau_an_der_altersgrenze_bleibt() -> void:
	var q: LogbuchQuelle = _quelle(T_START - 1)
	var haltung: LogbuchHaltung = LogbuchHaltung.new(q, _regeln)
	var neue: Array[LogbuchQuelle.Zeile] = _zeilen(1, T_START, 0)

	var gefallen: int = haltung.eintraege_aufnehmen(neue, T_START + _regeln.logbuch_alter_s, 0)

	assert_int(gefallen).is_equal(0)
	assert_int(q.zeilen_anzahl()).is_equal(1)
	assert_bool(q.verworfen()).is_false()


# AC-11 (Kennzeichen): Fallen nur Zeilen bis einschließlich `neu_ab_s`, bleibt „verworfen“ aus und kein Hinweis.
func test_nur_zeilen_vor_dem_letzten_besuch_fallen_verworfen_bleibt_aus() -> void:
	var neue: Array[LogbuchQuelle.Zeile] = _zeilen(AC11_ANZAHL, T_START, AC11_ABSTAND_S)
	var erste_gehaltene: int = AC11_ANZAHL - AC11_ZEILEN_MAX
	# Grenze genau auf der letzten fallenden Zeile: `t_zeile > neu_ab_s` ist streng.
	var q: LogbuchQuelle = _quelle(neue[erste_gehaltene - 1].zeit)
	var haltung: LogbuchHaltung = LogbuchHaltung.new(q, _regeln)

	haltung.eintraege_aufnehmen(neue, neue[AC11_ANZAHL - 1].zeit, 0)
	var liste: LogbuchListe = LogbuchListe.bauen(q, null, null, LogbuchHaltung.grenze_s(q, 0))

	assert_int(q.zeilen_anzahl()).is_equal(AC11_ZEILEN_MAX)
	assert_bool(q.verworfen()).is_false()
	assert_bool(liste.verlauf[0].ist_hinweis()).is_false()


# AC-11 (Kennzeichen): Die Haltung löscht ein gesetztes „verworfen“ nie; das gehört zur Besuchsgrenze.
func test_gesetztes_verworfen_bleibt_ohne_neuen_verlust() -> void:
	var q: LogbuchQuelle = _quelle(T_START - 1)
	q.verworfen_setzen(true)
	var haltung: LogbuchHaltung = LogbuchHaltung.new(q, _regeln)

	haltung.eintraege_aufnehmen(_zeilen(2, T_START, 60), T_START + 60, 0)

	assert_bool(q.verworfen()).is_true()


# F7 bei fehlenden Zeiten: `t0` ist die Grenze, nicht 0.
func test_ohne_zeiten_gilt_t0_als_grenze_fuer_verworfen() -> void:
	var q: LogbuchQuelle = LogbuchQuelle.new()
	var haltung: LogbuchHaltung = LogbuchHaltung.new(q, _regeln)
	var neue: Array[LogbuchQuelle.Zeile] = _zeilen(AC11_ANZAHL, T_START, AC11_ABSTAND_S)

	haltung.eintraege_aufnehmen(neue, neue[AC11_ANZAHL - 1].zeit, neue[AC11_ANZAHL - 1].zeit)

	assert_int(q.zeilen_anzahl()).is_equal(AC11_ZEILEN_MAX)
	assert_bool(q.verworfen()).is_false()


# Eingang: Eine ungültige Zeile ändert nichts.
func test_ungueltige_zeile_wird_abgelehnt_ohne_aenderung() -> void:
	var q: LogbuchQuelle = _quelle(T_START - 1)
	var haltung: LogbuchHaltung = LogbuchHaltung.new(q, _regeln)
	haltung.eintraege_aufnehmen(_zeilen(2, T_START, 60), T_START + 60, 0)
	var schlecht: Array[LogbuchQuelle.Zeile] = [LogbuchQuelle.Zeile.new(T_START + 120, LogbuchQuelle.ART_MAX + 1, 0, 0)]

	var ergebnis: int = haltung.eintraege_aufnehmen(schlecht, T_START + 120, 0)

	assert_int(ergebnis).is_equal(LogbuchHaltung.UNGUELTIG)
	assert_int(q.zeilen_anzahl()).is_equal(2)


# AC-25 Teil 1
func test_ereignis_laenger_als_nachlauf_vorbei_zeile_bleibt_im_logbuch() -> void:
	# Arrange: Ereigniszeile, später nur F7 beim Schreiben des Schlüssels.
	var q: LogbuchQuelle = _quelle(T_START - 1)
	var haltung: LogbuchHaltung = LogbuchHaltung.new(q, _regeln)
	haltung.eintraege_aufnehmen(_zeilen(1, T_START, 0), T_START, 0)
	var jetzt_s: int = T_START + NACHLAUF_S + TAG_S

	# Act
	var gefallen: int = haltung.halten(jetzt_s, 0)
	var liste: LogbuchListe = LogbuchListe.bauen(q, null, null, LogbuchHaltung.grenze_s(q, 0))

	# Assert
	assert_int(gefallen).is_equal(0)
	assert_int(q.zeilen_anzahl()).is_equal(1)
	assert_int(q.zeile(0).art).is_equal(ART_EREIGNIS)
	assert_int(liste.verlauf_zeilen_anzahl()).is_equal(1)
	assert_int(liste.verlauf[0].zeile.zeit).is_equal(T_START)


# AC-25 Teil 2
func test_spielstand_ohne_logbuch_logbuch_leer_und_nachweis_fenster_stehen() -> void:
	# Arrange: Spielstand ohne Schlüssel `logbuch` lädt den leeren Wert.
	var q: LogbuchQuelle = LogbuchQuelle.new()
	q.laden(q.leer())
	var haltung: LogbuchHaltung = LogbuchHaltung.new(q, _regeln)
	var port: NachweisPortDouble = NachweisPortDouble.new()
	port.fenster_anzahl = 2

	# Act
	var gefallen: int = haltung.halten(T_START, T_START)
	var liste: LogbuchListe = LogbuchListe.bauen(q, port, port.snapshot(), LogbuchHaltung.grenze_s(q, T_START))

	# Assert
	assert_int(gefallen).is_equal(0)
	assert_int(q.zeilen_anzahl()).is_equal(0)
	assert_bool(q.verworfen()).is_false()
	assert_int(liste.verlauf.size()).is_equal(0)
	assert_int(liste.nachweis_fenster.size()).is_equal(2)
	assert_int(liste.nachweis_fenster[0].beginn_s).is_equal(TAG_S)
	assert_int(liste.nachweis_fenster[1].beginn_s).is_equal(2 * TAG_S)
