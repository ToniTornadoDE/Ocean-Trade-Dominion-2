## Lesesicht je Konto von Wirtschaft und Abrechnung (Story 024, GDD Regel 13, AC-40,
## TR-wirtschaft-009, ADR-0005 §3 und §7).
##
## Die Sicht trägt nur Werte und tiefe Kopien (Hauptbuch-Zeilen und Summe sind eigene Objekte),
## keine Referenz auf Zustandsobjekte. Sie ist eine reine Funktion des Kontos, der Flotte zur
## Laufzeit und der Regeldaten; der Bau schreibt nichts und meldet nichts an den Fehlerzähler des
## Kerns. Eine Sicht gilt nur für den Zeitpunkt `gueltig_ab_s`; der Aufrufer legt sie nicht ab.
## Die Kassenänderung seit der Besuchsgrenze bildet der Zeitraffer aus `kasse`.
##
## Story 030: [method wert_kumuliert] und [method wert_gueltig] lesen die kumulierten Flüsse
## `erloes`, `teu`, `betrieb` und `betriebsergebnis` zu einer ausdrücklich übergebenen Sekunde
## (ADR-0006 §3); `t` darf nicht vor `gueltig_ab_s` liegen (Flotte und Marken gelten ab dem Bau). Rein: ändert nichts und meldet nichts an den Fehlerzähler eines Verlaufs.
class_name WirtschaftLesesicht
extends Lesesicht

## Fluss Erlöse (Rohzahl Geld).
const ART_ERLOES: StringName = &"erloes"
## Fluss abgelieferte TEU.
const ART_TEU: StringName = &"teu"
## Fluss Betriebskosten (Rohzahl Geld).
const ART_BETRIEB: StringName = &"betrieb"
## Betriebsergebnis: `wert_kumuliert(erloes) − wert_kumuliert(betrieb)`.
const ART_BETRIEBSERGEBNIS: StringName = &"betriebsergebnis"

## Besitzer des Kontos.
var besitzer: int = 0
## Bargeld (Rohzahl Geld); unter 0 steht das Konto im Dispo.
var kasse: int = 0
## Offene Schuld.
var schuld: int = 0
## Kreditrahmen aus dem Flottenwert zur Laufzeit.
var rahmen: int = 0
## Gedeckt oder im Dispo.
var zustand: Konto.Zustand = Konto.Zustand.GEDECKT
## Erlöse der laufenden Periode.
var erloese: int = 0
## Abgelieferte TEU der laufenden Periode.
var teu: int = 0
## Bisher aufgelaufene Betriebskosten der laufenden Periode bis `gueltig_ab_s`.
var betrieb_aufgelaufen: int = 0
## Sekunde des nächsten Stichtags; 0, solange keiner geplant ist.
var naechster_stichtag_s: int = 0
## Hauptbuch-Zeilen der letzten Perioden (Kopien).
var hauptbuch: Array[HauptbuchZeile] = []
## Summen seit Spielbeginn je Art (Kopie).
var summe: SummeSeitBeginn = SummeSeitBeginn.new()
## Je Schiffsklasse: deckt die Kasse den `kaufpreis`? Schlüssel ist die Klassenkennung.
var deckung: Dictionary[int, bool] = {}
## Kasse aller Konten (Besitzer -> Kasse), auch der anderen Besitzer (GDD Regel 13: Die KI-Reederei hat dieselbe Lesesicht).
var kassen: Dictionary[int, int] = {}
## Je Konto die Deckung je Schiffsklasse (Besitzer -> Klasse -> gedeckt), gerechnet über `kauf_pruefen` des Kontos.
var deckung_je_besitzer: Dictionary[int, Dictionary] = {}
## Kreditrahmen je Konto (Besitzer -> Rahmen), aus der Flotte des jeweiligen Besitzers zur Laufzeit (Story 031).
var rahmen_je_besitzer: Dictionary[int, int] = {}
## Offene Schuld je Konto (Besitzer -> Schuld) (Story 031).
var schuld_je_besitzer: Dictionary[int, int] = {}
## Zustand je Konto (Besitzer -> [enum Konto.Zustand]) (Story 031).
var zustand_je_besitzer: Dictionary[int, Konto.Zustand] = {}
## Nummer der laufenden Periode; ihre Zeilen im Hauptbuch zählen als laufende Erlöse, nicht doppelt.
var periode_nummer: int = 0
## Beginn `t_s` der laufenden Periode.
var periode_beginn_s: int = 0
## Flotte je Klassenschlüssel zur Laufzeit (Kopie), Grundlage von `betrieb_periode`.
var flotte: Dictionary[StringName, int] = {}
## Kaufmarken der laufenden Periode (Kopien).
var kaufmarken: Array[Kaufmarke] = []
## Betriebskosten je Tag und Klassenschlüssel (Kopie der Weltdaten).
var betriebskosten_tag: Dictionary[StringName, int] = {}


## Ob die Kasse den `kaufpreis` der Klasse deckt; false für eine unbekannte Klasse und im Dispo.
func deckt(klasse: int) -> bool:
	return deckung.get(klasse, false)


## Ob die Sicht ein Konto für [param besitzer_] trägt.
func hat_konto(besitzer_: int) -> bool:
	return kassen.has(besitzer_)


## Kasse des Kontos [param besitzer_]; 0 ohne Konto (siehe [method hat_konto]).
func kasse_von(besitzer_: int) -> int:
	return kassen.get(besitzer_, 0)


## Kreditrahmen des Kontos [param besitzer_]; 0 ohne Konto (siehe [method hat_konto]).
func rahmen_von(besitzer_: int) -> int:
	return rahmen_je_besitzer.get(besitzer_, 0)


## Offene Schuld des Kontos [param besitzer_]; 0 ohne Konto (siehe [method hat_konto]).
func schuld_von(besitzer_: int) -> int:
	return schuld_je_besitzer.get(besitzer_, 0)


## Zustand des Kontos [param besitzer_]; `GEDECKT` ohne Konto (siehe [method hat_konto]).
func zustand_von(besitzer_: int) -> Konto.Zustand:
	return zustand_je_besitzer.get(besitzer_, Konto.Zustand.GEDECKT)


## Ob die Kasse von [param besitzer_] den `kaufpreis` der Klasse deckt; false für eine unbekannte Klasse, ohne Konto und im Dispo.
func deckt_von(besitzer_: int, klasse: int) -> bool:
	return (deckung_je_besitzer.get(besitzer_, {}) as Dictionary).get(klasse, false)


## Ob die Kasse von [param besitzer_] [param betrag] deckt; wie `kauf_pruefen` (Betrag über 0 und Kasse mindestens so hoch),
## false ohne Konto.
func deckt_betrag(besitzer_: int, betrag: int) -> bool:
	return betrag > 0 and kassen.has(besitzer_) and kassen[besitzer_] >= betrag


## Kumulierter Wert des Flusses [param art] (`erloes`, `teu`, `betrieb`, `betriebsergebnis`) zur
## Sekunde [param t]: `S + Σ Z + L` mit `S` der Summe seit Beginn, `Z` den gehaltenen Zeilen
## abgeschlossener Perioden und `L` dem Wert der laufenden Periode; `L_betrieb` ist
## `betrieb_periode` mit Periodenende [param t]. Bei Summenüberlauf sättigt der Wert bei 2^63 − 1.
## Unbekannte Art und `t` außerhalb des berechenbaren Bereichs (siehe [method wert_gueltig]) liefern 0 (dann ist
## [method wert_gueltig] falsch). Kauf, Kredit, Zins und Tilgung gehen nicht ein.
func wert_kumuliert(art: StringName, t: int) -> int:
	return _wert(art, t).wert


## Ob [method wert_kumuliert] für [param art] und [param t] ein belastbarer Wert ist. Falsch bei
## gesättigtem Summanden (2^63 − 1) oder gesättigter Summe, bei unbekannter Art und bei [param t]
## außerhalb von `max(gueltig_ab_s, periode_beginn_s)` bis `naechster_stichtag_s` (nur die laufende
## Periode ist gehalten, Flotte und Marken gelten ab dem Bauzeitpunkt `gueltig_ab_s` und lassen sich
## davor nicht rekonstruieren; ohne geplanten Stichtag gilt keine obere Grenze). Der Leser baut die
## Sicht je Messpunkt bei dessen Sekunde und bildet Differenzen aus zwei Lesungen. `betriebsergebnis` prüft `erloes` und
## `betrieb`; ein gesättigter Summand von `teu` ändert beide nicht.
func wert_gueltig(art: StringName, t: int) -> bool:
	return _wert(art, t).gueltig


## Ergebnis einer Flussrechnung.
class _Wert extends RefCounted:
	var wert: int = 0
	var gueltig: bool = true


func _wert(art: StringName, t: int) -> _Wert:
	var r: _Wert = _Wert.new()
	if t < gueltig_ab_s or t < periode_beginn_s or (naechster_stichtag_s > 0 and t > naechster_stichtag_s):
		r.gueltig = false
		return r
	match art:
		ART_ERLOES, ART_TEU, ART_BETRIEB:
			return _fluss(art, t)
		ART_BETRIEBSERGEBNIS:
			var e: _Wert = _fluss(ART_ERLOES, t)
			var b: _Wert = _fluss(ART_BETRIEB, t)
			# Beide Flüsse liegen in 0..2^63−1; die Differenz läuft nicht über.
			r.wert = e.wert - b.wert
			r.gueltig = e.gueltig and b.gueltig
			return r
	r.gueltig = false
	return r


## `S + Σ Z + L` des Flusses [param fluss]. Summiert mit eigener Senke, damit ein Überlauf nur das
## Ergebnis ungültig macht und nie in den Fehlerzähler eines Verlaufs gelangt.
func _fluss(fluss: StringName, t: int) -> _Wert:
	var r: _Wert = _Wert.new()
	var senke: FehlerPort = FehlerPort.new()
	var art: int = HauptbuchZeile.Art.BETRIEB if fluss == ART_BETRIEB else HauptbuchZeile.Art.ERLOES
	var summanden: Array[int] = []
	if fluss == ART_TEU:
		summanden.append(summe.teu)
	else:
		summanden.append(summe.betraege[art])
	for z: HauptbuchZeile in hauptbuch:
		if z.art == art and z.periodennummer != periode_nummer:
			summanden.append(z.teu if fluss == ART_TEU else z.betrag)
	match fluss:
		ART_ERLOES:
			summanden.append(erloese)
		ART_TEU:
			summanden.append(teu)
		_:
			var betrieb_senke: FehlerPort = FehlerPort.new()
			summanden.append(WirtschaftFormeln.betrieb_periode(flotte, kaufmarken,
					periode_beginn_s, t, betriebskosten_tag, betrieb_senke))
			if betrieb_senke.wert() > 0:
				r.gueltig = false
	for s: int in summanden:
		if s >= GeldRechnung.GRENZE:
			r.gueltig = false
		r.wert = GeldRechnung.geld_addieren(r.wert, s, senke)
	if senke.wert() > 0:
		r.gueltig = false
	return r
