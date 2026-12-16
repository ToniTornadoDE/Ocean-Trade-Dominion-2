## Szenario AC-30 von Wirtschaft (Story 020, geteilt mit Story 015): 1 K, `FA-Double` mit einer
## Ablieferung (1, 1, 2, 20) zu jeder vollen Stunde, je 140 000. Anders als [WirtschaftSzenario]
## läuft es im echten [EreignisLauf]: Ablieferung (Phase 30) vor Stichtag (Phase 50) derselben
## Sekunde, also zählt die Ablieferung zur Stunde +21 600 noch zur endenden Periode. Der Aufbau
## liefert [method live] (in Schritten) und [method nachholen] (ein Auftrag über [Nachholen]).
class_name SzenarioStundenAblieferung
extends RefCounted

## Weltsekunde "+0" der GDD-Szenarien.
const T_W: int = WirtschaftSzenario.T_W
## Länge des Laufs: 30 Stunden.
const DAUER_S: int = 108_000
## Abstand der Ablieferungen.
const ABSTAND_S: int = 3_600
## Zeit je Ereignis im Testbudget des Nachholens (µs).
const JE_EREIGNIS_US: int = 1_000

var wirtschaft: Wirtschaft
var fa: FaDouble
var lauf: EreignisLauf
var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
var zeit: Spielzeit
## Hauptbuch- und Summenabgleich nach jedem Stichtag: gesammelte Verstöße (Story 016).
var verstoesse: Array[String] = []
## Anzahl der behandelten Stichtage.
var stichtage: int = 0
## Fehlerport der Wirtschaft.
var port: FehlerPort = FehlerPort.new()


## Baut den Lauf ab [param start_s] (Weltsekunde): die erste Ablieferung fällt auf die nächste
## volle Stunde nach dem Start, die letzte auf T_W + [constant DAUER_S].
static func bauen(start_s: int) -> SzenarioStundenAblieferung:
	var s: SzenarioStundenAblieferung = SzenarioStundenAblieferung.new()
	s.zeit = Spielzeit.new(start_s)
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, 1, 1)
	var besitzer: Array[int] = [1]
	var w: Wirtschaft = StichtagsZaehler.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), flotte, besitzer)
	w.fehler_port_setzen(s.port)
	var register: WirtschaftSzenario.ZeitRegister = WirtschaftSzenario.ZeitRegister.new()
	register.sekunde = start_s
	w.startzustand_anlegen(Gruendung.new(), register)
	s.wirtschaft = w
	var erste: int = T_W + ((start_s - T_W) / ABSTAND_S + 1) * ABSTAND_S
	var anzahl: int = (T_W + DAUER_S - erste) / ABSTAND_S + 1
	s.fa = FaDouble.new(FaDouble.stuendlich(erste, anzahl), 1, 1, 2, 20)
	s.fa.empfaenger = func(b: int, h: int, z: int, m: int) -> void: w.fracht_abgeliefert(b, h, z, m)
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	var phase: int = befund.regeln.ereignisphasen()[Wirtschaft.EREIGNIS_STICHTAG]
	var systeme: Array[Fachsystem] = [s.fa, w]
	s.lauf = EreignisLauf.new(s.schlange, s.zeit, Fehlerzaehler.new(), systeme, 100)
	s.lauf.phasen_setzen({Wirtschaft.EREIGNIS_STICHTAG: phase})
	s.lauf.folgeplan_setzen([Wirtschaft.SCHLUESSEL])
	for e: Ereignis in s.fa.geplante_ereignisse():
		s.lauf.ereignis_planen(e, FaDouble.PHASE)
	for e: Ereignis in w.geplante_ereignisse():
		s.lauf.ereignis_planen(e, phase)
	(w as StichtagsZaehler).szenario = s
	return s


## Rechnet live in Schritten zu [param schritt_s] Sekunden bis T_W + [constant DAUER_S].
func live(schritt_s: int) -> void:
	var ziel: int = T_W + DAUER_S
	while zeit.sekunden() < ziel:
		lauf.bis(mini(zeit.sekunden() + schritt_s, ziel))


## Rechnet als ein einziger Nachholauftrag bis T_W + [constant DAUER_S], in Scheiben zu
## [param je_scheibe] Ereignissen. Liefert die Zahl der Scheiben, -1 wenn der Auftrag nicht
## startet oder an der Grenze von 1 000 000 Scheiben abbricht.
func nachholen(je_scheibe: int) -> int:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	sz.scheibe.zuwachs_setzen(0, JE_EREIGNIS_US)
	sz.scheibe.budget_setzen(je_scheibe * JE_EREIGNIS_US)
	var kz: KernZustand = KernZustand.new(KernStatus.new())
	kz.geladen()
	var melden: Callable = func(_zeit_s: int) -> void: sz.scheibe.ereignis_melden(1)
	var n: Nachholen = Nachholen.new(lauf, zeit, sz.scheibe, kz, KernEinstellungen.new(),
			[] as Array[Invariante], null, melden)
	if not n.starten(T_W + DAUER_S):
		return -1
	var scheiben: int = 0
	while n.laeuft() and scheiben < 1_000_000:
		n.scheibe_rechnen()
		scheiben += 1
	if n.laeuft():
		return -1
	return scheiben


## Prüfsumme P des Kerns ([Pruefsumme.ueber_abschnitte]) über die Abschnitte des Laufs: den
## Kern-Abschnitt (Fehlerzähler, Besitz, Ereigniswarteschlange mit den Planungen), `fracht`
## (FaDouble, Zähler und Zeiten) und `wirtschaft`. Der echte [Kern] ist im Szenario nicht gebaut;
## die Abschnitte entstehen wie in [method Kern.abschnitte_schreiben], ohne Log und Seed
## (Prüfsummen-Sicht). Leer, wenn die Prüfsumme nicht entsteht.
func pruefsumme() -> String:
	var kern: AbschnittSchreiber = AbschnittSchreiber.new()
	kern.schluessel = KernAbschnitt.SCHLUESSEL
	kern.version = KernAbschnitt.VERSION
	KernAbschnitt.schreiben(kern, port.wert(), Besitz.new(), schlange)
	var abschnitte: Array[AbschnittSchreiber] = [kern]
	for modul: Fachsystem in [fa, wirtschaft] as Array[Fachsystem]:
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = modul.schluessel()
		schreiber.version = modul.version()
		modul.abschnitt_schreiben(schreiber)
		abschnitte.append(schreiber)
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(abschnitte)
	return e.als_text() if e.ok else ""


## Das Hauptbuch des Kontos 1 als Zeilen (Periode, Art, Betrag, TEU), in Buchungsreihenfolge.
func hauptbuch() -> Array:
	var zeilen: Array = []
	for z: HauptbuchZeile in wirtschaft.konto(1).hauptbuch:
		zeilen.append([z.periodennummer, z.art, z.betrag, z.teu])
	return zeilen


## Die Beträge der Zeilen der Art [param art] in Buchungsreihenfolge.
func betraege(art: int) -> Array[int]:
	var liste: Array[int] = []
	for z: HauptbuchZeile in wirtschaft.konto(1).hauptbuch:
		if z.art == art:
			liste.append(z.betrag)
	return liste


## Wirtschaft, die nach jedem behandelten Stichtag den Abgleich aus Story 016 ruft.
class StichtagsZaehler extends Wirtschaft:
	var szenario: SzenarioStundenAblieferung

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		super.ereignis_behandeln(ereignis)
		if szenario != null and ereignis.art == Wirtschaft.EREIGNIS_STICHTAG:
			szenario.stichtage += 1
			var k: Konto = konto(1)
			szenario.verstoesse.append_array(Buchfuehrung.verstoesse(k,
					RegeldatenWa0.regeldaten().startkapital, 0))
