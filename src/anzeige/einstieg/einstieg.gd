## Ablaufsteuerung des Einstiegs beim Start (einstieg/004; GDD Einstieg Regel 1 und 2, States „Laden“).
##
## Wartet auf das Ende des [Ladebildschirm] und wechselt genau einmal auf den Bildschirm, den [Verteilung]
## für das Ladeergebnis wählt. Ohne Knoten, damit die Logik headless testbar ist; wer die Bildschirme baut,
## hängt sich an [signal bildschirm_gewaehlt]. Tab oder App setzt der Host über [member ist_app] (aus der Lesesicht
## des Spielstands); der Einstieg ruft die Browser-Brücke nie selbst (ADR-0007 §1). Er gibt keine Kommandos.
class_name Einstieg
extends RefCounted

## Zustand "Ohne Speicher" nach L10 (GDD States and Transitions).
const ZUSTAND_OHNE_SPEICHER: StringName = &"ohne_speicher"
## Zustand "Teil 1" (die Führung selbst ist nicht Teil von einstieg/010).
const ZUSTAND_TEIL1: StringName = &"teil1"
## Zustand "Bereit" (Entscheidungs-Oberfläche in Ruhe).
const ZUSTAND_BEREIT: StringName = &"bereit"
## Teil 2 der Führung steht (Regeln 10 und 11).
const ZUSTAND_TEIL2: StringName = &"teil2"
## Zustand vor dem Ladeergebnis.
const ZUSTAND_LADEN: StringName = &"laden"

## Der Einstieg hat den Bildschirm gewählt; je Start genau einmal.
signal bildschirm_gewaehlt(wahl: Verteilung.Wahl)
## Der angezeigte Bildschirm hat gewechselt (L10: Sheet, Gründungsblatt, Karte); Wert aus [enum Verteilung.Bildschirm].
signal bildschirm_gewechselt(bildschirm: Verteilung.Bildschirm)
## Der Zustand des Einstiegs hat gewechselt.
signal zustand_gewechselt(zustand: StringName)
## Nach der Gründung beginnt Teil 1 (`teil1_fertig` false); die spätere Führung hängt sich hier an. Je Start höchstens einmal.
signal teil1_beginnt
## Die Entscheidungs-Oberfläche ist in Ruhe: nach der Gründung mit `teil1_fertig` true oder nach dem Ende von Teil 1.
signal ruhe_erreicht

## `true` in der installierten App, `false` im Tab. Vor dem Ladeergebnis zu setzen.
var ist_app: bool = false
## Bei einem Programmfehler (Code außerhalb von L1 bis L10 und L12, L2 im Tab, L3 in der App) bricht der Testbau mit einer Assertion ab (AC-3). Tests des
## Fehlerwegs schalten das aus, um den Zustand prüfen zu können.
var assert_bei_fehler: bool = true

var _wahl: Verteilung.Wahl = null
var _programmfehler: bool = false
var _bildschirm: Verteilung.Bildschirm = Verteilung.Bildschirm.KEINER
var _zustand: StringName = ZUSTAND_LADEN
var _sheet_offen: bool = false
var _hinweisband: String = ""
var _texte: EinstiegTexte = null
var _folge_bildschirm: Verteilung.Bildschirm = Verteilung.Bildschirm.KEINER
var _live: bool = false
var _welt_ok: bool = false
var _blatt_weg: bool = false
var _uebernommen: bool = false
var _welt_gescheitert: bool = false
var _wartender_code: StringName = &""
var _wartet_auf_anzeigeart: bool = false
var _teil2_bedingung: Teil2Bedingung = null
# Zustand vor Teil 1; dorthin führen Ende und Abbruch.
var _teil1_rueck: StringName = ZUSTAND_BEREIT
# „Einstieg wiederholen“ läuft: Beide Werte des Fortschritts bleiben, wie sie sind (Regel 13).
var _wiederholt: bool = false
var _teil1_wiederholen: bool = false
var _gruendungsfall: GruendungsblattZustand.Fall = GruendungsblattZustand.Fall.LEER
var _rueck_bildschirm: Verteilung.Bildschirm = Verteilung.Bildschirm.KEINER
var _rueck_zustand: StringName = &""
var _rueck_uebernommen: bool = false
var _rueck_blatt_weg: bool = false
var _streifen_bestaetigt: bool = false

## Quelle von Tab oder App, `func() -> bool` (`true` in der App); der Host setzt sie aus der Anzeigeart des Spielstands.
## Gilt für das Ladeergebnis und überschreibt dann [member ist_app]. Ohne gültige Quelle bleibt [member ist_app].
var ist_app_quelle: Callable = Callable()
## Quelle von iOS gegen anderes System, `func() -> bool` (`true` auf iOS); der Host setzt sie (ADR-0009 §6). Steuert nur den
## Text der Anleitung. Ohne gültige Quelle gilt "kein iOS".
var ist_ios_quelle: Callable = Callable()
## `func() -> bool`: die Anzeigeart ist beantwortet. Ist sie es beim Ladeergebnis noch nicht, wartet der Einstieg mit der
## Verteilung auf [method anzeigeart_gemeldet] (kein stiller Tab). Ohne gültige Quelle gilt sie als bekannt.
var anzeigeart_bekannt_quelle: Callable = Callable()
## Schließzeiten des Nachweises aus dem Lader (ADR-0013 Entscheidung 4, Story nachweis/001); der Host reicht sie beim Aufbau.
## Die Wartezeit und die Startbedingung von Teil 2 rechnet einstieg/009 daraus. Der Einstieg verändert das Objekt nie.
var nachweis_schliesszeiten: NachweisSchliesszeiten = null
## Eigenabschnitt mit `teil1_fertig`; der Host setzt ihn. Ohne ihn gilt `teil1_fertig` als false.
var fortschritt: EinstiegFortschritt = null


## [param texte] sind die festen Texte; ohne Angabe liest der Einstieg `einstieg_texte.json`. Fehlen sie, meldet
## [method kern_ist_live] einen Fehler und das Hinweisband bleibt leer.
func _init(texte: EinstiegTexte = null) -> void:
	_texte = texte if texte != null else EinstiegTexte.laden()
	if _texte == null:
		push_error("Einstieg: einstieg_texte.json fehlt oder ist ungültig.")


## Hängt den Einstieg an [param beendet] (`Ladebildschirm.beendet`, Parameter der Code `StringName`); danach verteilt er.
func ladebildschirm_verdrahten(beendet: Signal) -> void:
	beendet.connect(auf_ladeergebnis)


## Verteilt auf den Bildschirm für [param code]. Nach dem ersten Aufruf ohne Wirkung (genau ein Wechsel je Start).
## Ein Code außerhalb von L1 bis L10 und L12 oder L2 im Tab und L3 in der App ist ein Programmfehler: kein Bildschirm, [method ist_programmfehler] wird wahr.
func auf_ladeergebnis(code: StringName) -> void:
	if _wahl != null or _programmfehler:
		return
	if anzeigeart_bekannt_quelle.is_valid() and not (anzeigeart_bekannt_quelle.call() as bool):
		_wartender_code = code
		_wartet_auf_anzeigeart = true
		return
	if ist_app_quelle.is_valid():
		ist_app = ist_app_quelle.call()
	# Der Spielstand meldet "leer" als L2; im Tab ist es L3 (GDD Regel 2: L2 leer in der App, L3 leer im Tab).
	if code == &"L2" and not ist_app:
		code = &"L3"
	var w: Verteilung.Wahl = Verteilung.waehlen(code, ist_app)
	if w == null:
		_programmfehler = true
		push_error("Einstieg: Ladeergebnis %s passt nicht zu L1 bis L10 und L12 in %s." % [String(code), "der App" if ist_app else "dem Tab"])
		assert(not assert_bei_fehler, "Einstieg: Ladeergebnis passt nicht zu L1 bis L10 und L12 und dem Modus")
		return
	_wahl = w
	_bildschirm = w.bildschirm
	_zustand = w.zustand
	_sheet_offen = w.bildschirm == Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH
	_folge_bildschirm = w.folge_bildschirm
	bildschirm_gewaehlt.emit(w)


## `true` auf iOS (nach [member ist_ios_quelle]); ohne Quelle `false`. Wählt den Text der Installationsanleitung.
func ist_ios() -> bool:
	return ist_ios_quelle.is_valid() and (ist_ios_quelle.call() as bool)


## Meldet, dass die Anzeigeart (Tab oder App) beantwortet ist. Wartete ein Ladeergebnis darauf, wird es jetzt verteilt.
func anzeigeart_gemeldet() -> void:
	if not _wartet_auf_anzeigeart:
		return
	_wartet_auf_anzeigeart = false
	auf_ladeergebnis(_wartender_code)


## Verlässt die Installationsanleitung (L3, Tab) mit "Im Browser probieren": Zustand Gründung, Gründungsblatt.
## Liefert `false`, wenn die Anleitung nicht steht.
func anleitung_verlassen() -> bool:
	if _zustand != &"anleitung":
		return false
	_zustand = &"gruendung"
	_bildschirm = Verteilung.Bildschirm.GRUENDUNGSBLATT
	zustand_gewechselt.emit(_zustand)
	bildschirm_gewechselt.emit(_bildschirm)
	return true


## `true`, sobald der Einstieg einen Bildschirm gewählt hat.
func ist_verteilt() -> bool:
	return _wahl != null


## `true`, wenn das Ladeergebnis keinen bekannten Code trug.
func ist_programmfehler() -> bool:
	return _programmfehler


## Die gewählte Zeile; `null` vor dem Ergebnis und nach einem Programmfehler.
func wahl() -> Verteilung.Wahl:
	return _wahl


## Der Bildschirm, der gerade steht; `KEINER` vor dem Ladeergebnis.
func bildschirm() -> Verteilung.Bildschirm:
	return _bildschirm


## Zustand des Einstiegs: `&"laden"`, danach der Zustand der gewählten Zeile, nach L10 und Live `&"ohne_speicher"`.
func zustand() -> StringName:
	return _zustand


## Text des Hinweisbands über der Karte; leer, wenn keins steht.
func hinweisband() -> String:
	return _hinweisband


## Schließt das Sheet "Speichern nicht möglich" und zeigt den Folgebildschirm (L10: das Gründungsblatt; nach einem
## gescheiterten Schreiben der neuen Welt: der Ladebildschirm mit Hinweisband). Liefert `false`, wenn kein Sheet offen ist.
## Hat der Host Live schon bei offenem Sheet gemeldet ([method kern_ist_live]), gilt die Meldung jetzt (Reihenfolge-Regel).
func sheet_schliessen() -> bool:
	if not _sheet_offen or _wahl == null:
		return false
	_sheet_offen = false
	_bildschirm = _folge_bildschirm
	if _zustand == ZUSTAND_OHNE_SPEICHER and _welt_gescheitert:
		_hinweisband = _texte.hinweisband_ohne_speicher if _texte != null else ""
	bildschirm_gewechselt.emit(_bildschirm)
	_uebernehmen_pruefen()
	return true


## Meldet, dass der Kern nach der Gründung in Live ist (der Host meldet es der Darstellung; der Einstieg fragt den Kern nie).
## Nach L10 und geschlossenem Sheet geht der Einstieg in "Ohne Speicher": Karte mit Hinweisband, bis zum Neuladen.
## Nach "leer" (L2) übernimmt er, sobald auch die Welt bestätigt ([method welt_angelegt]) und das Blatt abgeglitten ist
## ([method gruendung_blatt_abgeglitten]). Eine Meldung bei offenem Sheet bleibt vorgemerkt. Liefert `true`, wenn der Zustand wechselte.
func kern_ist_live() -> bool:
	_live = true
	return _uebernehmen_pruefen()


## Meldet das Ergebnis des Anlegens der neuen Welt (`welt_angelegt` von [SpielstandGruendung]): `ok` und `nicht_verfuegbar`
## merken die Bestätigung (bei `nicht_verfuegbar` geht der Kern nach ADR-0002 §16 sofort nach Live); nach der Übernahme
## ändert sich nichts mehr; `gescheitert` zeigt das Sheet "Speichern nicht möglich", danach den Ladebildschirm mit Hinweisband,
## und kein Bedienelement öffnet das Gründungsblatt bis zum Neuladen. `woanders_geoeffnet` regelt der Spielstand (Sperre),
## nicht der Einstieg.
func welt_angelegt(ergebnis: StringName) -> void:
	if _wahl == null or _uebernommen:
		return
	if ergebnis == &"ok" or ergebnis == &"nicht_verfuegbar":
		_welt_ok = true
		_uebernehmen_pruefen()
	elif ergebnis == &"gescheitert" and not _welt_gescheitert and _zustand != ZUSTAND_OHNE_SPEICHER:
		_welt_gescheitert = true
		_gruendungsfall = GruendungsblattZustand.Fall.LEER
		_zustand = ZUSTAND_OHNE_SPEICHER
		_sheet_offen = true
		_folge_bildschirm = Verteilung.Bildschirm.LADEBILDSCHIRM
		_bildschirm = Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH
		zustand_gewechselt.emit(_zustand)
		bildschirm_gewechselt.emit(_bildschirm)


## Meldet, dass das Gründungsblatt nach der Bestätigung abgeglitten ist (die Oberfläche von Reederei-Identität ruft es).
func gruendung_blatt_abgeglitten() -> void:
	_blatt_weg = true
	_uebernehmen_pruefen()


## `true`, wenn ein Bedienelement das Gründungsblatt öffnen darf: nie ohne Ladeergebnis, nie bei offenem Sheet
## (L10: erst [method sheet_schliessen]) und nie ohne Speicher (bis zum Neuladen).
func darf_gruendungsblatt_oeffnen() -> bool:
	return _wahl != null and not _sheet_offen and not _ist_ohne_speicher()


## Öffnet das Gründungsblatt, wenn [method darf_gruendungsblatt_oeffnen]. Liefert `false` und ändert nichts, wenn nicht.
func gruendungsblatt_oeffnen() -> bool:
	if not darf_gruendungsblatt_oeffnen():
		return false
	_sheet_offen = false
	if _bildschirm != Verteilung.Bildschirm.GRUENDUNGSBLATT:
		# Dieser Weg kennt keinen Abbrechen-Fall: ein übrig gebliebener Fall gäbe einen Knopf ohne Rückweg.
		_gruendungsfall = GruendungsblattZustand.Fall.LEER
	_bildschirm = Verteilung.Bildschirm.GRUENDUNGSBLATT
	bildschirm_gewechselt.emit(_bildschirm)
	return true


## Der Fall, in dem das Gründungsblatt gerade öffnet oder steht (GDD Reederei-Identität Regel 2): `LEER` nach „leer“ (L2) und
## in jedem Zustand ohne Blatt, `LADEN_GESCHEITERT` nach [method neue_welt_waehlen], `BESTEHENDE_WELT` nach
## [method neue_welt_bei_bestehender_welt]. Der Host liest ihn beim Bau des Blatts; er ist beim Wechsel des Bildschirms schon gesetzt.
func gruendungsfall() -> GruendungsblattZustand.Fall:
	return _gruendungsfall


## Der Spieler wählt in der Meldung des Spielstands (L4 bis L6) „neue Welt“: Zustand Gründung, das Blatt öffnet mit „Abbrechen“
## ([constant GruendungsblattZustand.Fall.LADEN_GESCHEITERT]). Nichts wird geschrieben und kein Dienst gerufen. Liefert `false` und
## ändert nichts, wenn keine Meldung mit dem Knopf „neue Welt“ steht (L7, Uhr-Rückfrage und jeder andere Bildschirm), bei offenem Sheet
## und nach einem gescheiterten Schreiben.
func neue_welt_waehlen() -> bool:
	if _wahl == null or _sheet_offen or _welt_gescheitert or _uebernommen or _bildschirm != Verteilung.Bildschirm.MELDUNG \
			or not _wahl.hat_knopf(&"neue_welt"):
		return false
	_gruendung_beginnen(GruendungsblattZustand.Fall.LADEN_GESCHEITERT)
	return true


## „Neue Welt“ bei gültiger Welt (GDD Reederei-Identität Regel 2, zweiter Fall): Zustand Gründung, das Blatt öffnet vor jeder
## Bestätigung mit „Abbrechen“ ([constant GruendungsblattZustand.Fall.BESTEHENDE_WELT]). Das Menü, das den Aufruf auslöst, gehört
## der Entscheidungs-Oberfläche. Liefert `false` und ändert nichts, wenn nicht die Karte mit einer Welt (Bereit oder Teil 1) steht.
func neue_welt_bei_bestehender_welt() -> bool:
	if _wahl == null or _sheet_offen or _welt_gescheitert or _bildschirm != Verteilung.Bildschirm.KARTE \
			or (_zustand != ZUSTAND_BEREIT and _zustand != ZUSTAND_TEIL1) or _ist_ohne_speicher():
		return false
	_gruendung_beginnen(GruendungsblattZustand.Fall.BESTEHENDE_WELT)
	return true


## Der Bestätigungsstreifen „Neue Welt“ von Spielstand (GDD Reederei-Identität Regel 7; UX-Spec `spielstand.md`, SP4) ist bestätigt.
## Den Streifen baut eine spätere Story (Spielstand, Entscheidungs-Oberfläche); sie ruft das hier nach „Bestätigen“. Wirkt nur,
## solange das Blatt in einem Fall mit Abbrechen steht ([method neue_welt_waehlen], [method neue_welt_bei_bestehender_welt]).
## Liefert `false` und ändert nichts sonst.
func neue_welt_streifen_bestaetigt() -> bool:
	if _gruendungsfall == GruendungsblattZustand.Fall.LEER or _bildschirm != Verteilung.Bildschirm.GRUENDUNGSBLATT or _zustand != &"gruendung":
		return false
	_streifen_bestaetigt = true
	return true


## `true`, wenn „Reederei gründen“ die neue Generation beanspruchen darf: bei leerem Speicher (Fall `LEER`, die Bestätigung
## ist der Tipp selbst) immer, in den Fällen mit Abbrechen nur nach [method neue_welt_streifen_bestaetigt], weil die neue Welt
## dann eine bestehende ersetzt oder das Laden gescheitert war. Der Host fragt es vor `gruendung_bestaetigen`.
func gruenden_erlaubt() -> bool:
	return _gruendungsfall == GruendungsblattZustand.Fall.LEER or _streifen_bestaetigt


## „Abbrechen“ auf dem Gründungsblatt (GDD Reederei-Identität Regel 7): der Zustand vor „neue Welt“ gilt wieder (Meldung mit
## ihren Knöpfen oder die Karte mit der alten Welt). Der Einstieg ruft keinen Dienst; Plätze und Generation bleiben unberührt.
## Liefert `false` und ändert nichts im Fall „leer“ (kein Abbrechen), nach der Bestätigung der Welt und nach einem gescheiterten Schreiben.
func gruendung_abbrechen() -> bool:
	if _gruendungsfall == GruendungsblattZustand.Fall.LEER or _bildschirm != Verteilung.Bildschirm.GRUENDUNGSBLATT \
			or _zustand != &"gruendung" or _welt_ok or _welt_gescheitert or _uebernommen:
		return false
	_gruendungsfall = GruendungsblattZustand.Fall.LEER
	_zustand = _rueck_zustand
	_bildschirm = _rueck_bildschirm
	_uebernommen = _rueck_uebernommen
	_blatt_weg = _rueck_blatt_weg
	_streifen_bestaetigt = false
	zustand_gewechselt.emit(_zustand)
	bildschirm_gewechselt.emit(_bildschirm)
	return true


## Baut die Startbedingung von Teil 2 (einstieg/009) mit [member fortschritt], [member nachweis_schliesszeiten] und dem
## Zustand dieses Einstiegs (Bereit). Der Einstieg hält die Instanz und baut sie nur einmal; weitere Aufrufe liefern
## dieselbe (die [param quellen] des ersten Aufrufs gelten). Liefert `null` mit Fehlermeldung, wenn eins von beiden fehlt.
func teil2_bedingung_bauen(quellen: Teil2Quellen) -> Teil2Bedingung:
	if _teil2_bedingung != null:
		return _teil2_bedingung
	if fortschritt == null or nachweis_schliesszeiten == null:
		push_error("Einstieg: Teil 2 braucht fortschritt und nachweis_schliesszeiten.")
		return null
	_teil2_bedingung = Teil2Bedingung.new(fortschritt, nachweis_schliesszeiten, quellen, func() -> bool:
		return _zustand == ZUSTAND_BEREIT and not _teil1_wiederholen)
	return _teil2_bedingung


## Teil 1 ist zu Ende („Los geht’s“ oder „Überspringen“, GDD Regel 8): `teil1_fertig` gilt sofort im Speicher, gesichert
## wird es mit dem nächsten Platz. Aus dem Zustand Teil 1 geht der Einstieg nach Bereit, ohne Speicher zurück nach „Ohne
## Speicher“; danach prüft er Teil 2 (Regel 9).
func teil1_beenden() -> void:
	if _wiederholt:
		# Ohne passenden Brennpunkt endet die Wiederholung hier; sonst gilt sie bis zum Ende von Teil 2.
		_teil1_wiederholen = false
		if _teil2_bedingung == null or _teil2_bedingung.ersten_passenden_brennpunkt() < 0 or _ist_ohne_speicher():
			_wiederholung_beenden()
		else:
			_teil2_bedingung.wiederholen_setzen(true)
	elif fortschritt != null:
		fortschritt.teil1_setzen(true)
	if _teil1_verlassen():
		ruhe_erreicht.emit()
	if _teil2_bedingung != null:
		_teil2_bedingung.teil1_beendet()


## „Einstieg wiederholen“ (Regel 13, AC-13): Teil 1 steht wieder an, danach Teil 2, wenn ein passender Brennpunkt besteht.
## `teil1_fertig` und `teil2_fertig` ändern sich dabei nicht. Liefert `false`, wenn keine Karte mit einer Welt steht.
func wiederholen() -> bool:
	if fortschritt == null or not _teil1_moeglich():
		return false
	_wiederholt = true
	_teil1_wiederholen = true
	return true


## T2-1 erscheint: Der Zustand wird Teil 2. Liefert `false` außerhalb von Bereit.
func teil2_beginnen() -> bool:
	if _zustand != ZUSTAND_BEREIT:
		return false
	_zustand = ZUSTAND_TEIL2
	zustand_gewechselt.emit(_zustand)
	return true


## Teil 2 ist zu Ende („Verstanden“ oder „Überspringen“, Regel 11): `teil2_fertig` gilt sofort im Speicher, außer beim
## Wiederholen.
func teil2_beenden() -> void:
	if _wiederholt:
		_wiederholung_beenden()
	elif fortschritt != null:
		fortschritt.teil2_setzen(true)
	_teil2_verlassen()


## Der Brennpunkt ist verschwunden oder eine Unterbrechung hat den Schritt beendet: `teil2_fertig` bleibt, und Regel 9 wird
## neu geprüft.
func teil2_abbrechen() -> void:
	_teil2_verlassen()
	if _teil2_bedingung != null:
		_teil2_bedingung.zuruecksetzen()
		_teil2_bedingung.brennpunktliste_geaendert()


## `true`, wenn Teil 1 beginnen soll: `teil1_fertig` ist false und die Karte einer Welt steht, nach der Gründung, nach dem
## Laden (GDD Edge Case „`teil1_fertig` false lädt“) oder ohne Speicher (Regel 4, Entscheidung des Nutzers 2026-12-22). Ruhe
## der Oberfläche und ein gezeichnetes Bild prüft der Aufrufer.
func teil1_steht_an() -> bool:
	return fortschritt != null and (_teil1_wiederholen or not fortschritt.teil1_fertig()) and _teil1_moeglich()


## Schritt 1 erscheint: Der Zustand wird Teil 1; der bisherige kommt mit dem Ende oder dem Abbruch zurück. Liefert `false`
## und ändert nichts, wenn keine Karte mit einer Welt steht.
func teil1_beginnen() -> bool:
	if not _teil1_moeglich():
		return false
	if _zustand != ZUSTAND_TEIL1:
		_teil1_rueck = _zustand
		_zustand = ZUSTAND_TEIL1
		zustand_gewechselt.emit(_zustand)
	return true


## Eine Unterbrechung hat den Schritt beendet (Lauf, Uhr-Rückfrage, „woanders geöffnet“; GDD Edge Cases): Beide Werte
## bleiben, und Teil 1 steht beim nächsten Eintritt in Ruhe wieder an.
func teil1_abbrechen() -> void:
	_teil1_verlassen()


# Die Karte mit einer Welt steht, und nichts anderes liegt darüber.
func _teil1_moeglich() -> bool:
	return _bildschirm == Verteilung.Bildschirm.KARTE and not _welt_gescheitert \
			and _zustand in [ZUSTAND_TEIL1, ZUSTAND_BEREIT, ZUSTAND_OHNE_SPEICHER]


func _teil2_verlassen() -> void:
	if _zustand == ZUSTAND_TEIL2:
		_zustand = ZUSTAND_BEREIT
		zustand_gewechselt.emit(_zustand)


func _wiederholung_beenden() -> void:
	_wiederholt = false
	if _teil2_bedingung != null:
		_teil2_bedingung.wiederholen_setzen(false)


func _teil1_verlassen() -> bool:
	if _zustand != ZUSTAND_TEIL1:
		return false
	_zustand = _teil1_rueck
	zustand_gewechselt.emit(_zustand)
	return true


# Ohne Speicher gilt bis zum Neuladen, auch während Teil 1.
func _ist_ohne_speicher() -> bool:
	return _zustand == ZUSTAND_OHNE_SPEICHER or (_zustand == ZUSTAND_TEIL1 and _teil1_rueck == ZUSTAND_OHNE_SPEICHER)


# Wechselt in die Gründung mit dem Fall; Fall und Rückweg stehen vor den Signalen, damit der Host das Blatt richtig baut.
func _gruendung_beginnen(fall: GruendungsblattZustand.Fall) -> void:
	_gruendungsfall = fall
	_rueck_zustand = _zustand
	_rueck_bildschirm = _bildschirm
	# Die Übernahme einer früheren Gründung gilt nicht für die neue; Abbrechen stellt sie wieder her.
	_rueck_uebernommen = _uebernommen
	_rueck_blatt_weg = _blatt_weg
	_streifen_bestaetigt = false
	_uebernommen = false
	_welt_ok = false
	_blatt_weg = false
	_zustand = &"gruendung"
	_bildschirm = Verteilung.Bildschirm.GRUENDUNGSBLATT
	zustand_gewechselt.emit(_zustand)
	bildschirm_gewechselt.emit(_bildschirm)


# Wechselt, sobald alle Bedingungen gelten; `true`, wenn der Zustand wechselte.
func _uebernehmen_pruefen() -> bool:
	if _wahl == null or not _live or _sheet_offen or _uebernommen or _welt_gescheitert:
		return false
	if _wahl.folge_zustand == ZUSTAND_OHNE_SPEICHER:
		# Steht das Gründungsblatt (nach dem Sheet), wechselt der Einstieg erst nach seinem Abgleiten.
		if _bildschirm == Verteilung.Bildschirm.GRUENDUNGSBLATT and not _blatt_weg:
			return false
		_uebernommen = true
		_gruendungsfall = GruendungsblattZustand.Fall.LEER
		_zustand = ZUSTAND_OHNE_SPEICHER
		_bildschirm = Verteilung.Bildschirm.KARTE
		_hinweisband = _texte.hinweisband_ohne_speicher if _texte != null else ""
		zustand_gewechselt.emit(_zustand)
		bildschirm_gewechselt.emit(_bildschirm)
		return true
	if _zustand != &"gruendung" or not _welt_ok or not _blatt_weg:
		return false
	_uebernommen = true
	_gruendungsfall = GruendungsblattZustand.Fall.LEER
	_bildschirm = Verteilung.Bildschirm.KARTE
	if fortschritt != null and not fortschritt.teil1_fertig():
		_zustand = ZUSTAND_TEIL1
		_teil1_rueck = ZUSTAND_BEREIT
		zustand_gewechselt.emit(_zustand)
		bildschirm_gewechselt.emit(_bildschirm)
		teil1_beginnt.emit()
	else:
		_zustand = ZUSTAND_BEREIT
		zustand_gewechselt.emit(_zustand)
		bildschirm_gewechselt.emit(_bildschirm)
		ruhe_erreicht.emit()
	return true
