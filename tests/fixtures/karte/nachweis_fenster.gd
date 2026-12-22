## Fixtures der Schließ-Folge (Karte Story 015): Schließzeiten mit den Grenzwerten der ACs (Halten 400 ms, zwei Fenster
## 1 600 ms) und eine Lesesicht des Nachweises mit bereiten Fenstern, je eine Zeile mit Bahn auf einer Linie.
extends RefCounted

## Halten (AC-74: 400 ms) und Obergrenzen ab Schritt 2 für ein und zwei Fenster (1 000 ms, 1 600 ms).
const HALTEN_MS: int = 400
const MAX_EIN_MS: int = 1000
const MAX_ZWEI_MS: int = 1600


static func schliesszeiten() -> NachweisSchliesszeiten:
	return NachweisSchliesszeiten.new(HALTEN_MS, MAX_EIN_MS, MAX_ZWEI_MS)


## Lesesicht mit je einem Fenster je Eintrag von [param fenster] (`{t_z: linie}`, nach `t_z` geordnet), alle im Zustand
## [param zustand], Ergebnisse frei, eine Zeile `takt` mit Bahn auf der Linie und Vorstrich +2.
static func sicht(fenster: Dictionary, zustand: int = NachweisZustand.Wert.BEREIT) -> NachweisLesesicht:
	var s: NachweisLesesicht = NachweisLesesicht.new()
	var beginne: Array = fenster.keys()
	beginne.sort()
	for t_z: int in beginne:
		var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
		f.beginn_s = t_z
		f.zustand = zustand
		f.ergebnisse_da = true
		var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
		z.eingriff_id = t_z
		z.art = &"takt"
		z.ziel = int(fenster[t_z])
		z.zustand = zustand
		z.ermittelt = true
		z.hat_bahn = true
		# Mit Vorstrich: Prognose +2 an `strich_m` (Story 021: die Strichelung steht bis zur Folge).
		z.abstand_da = true
		z.sp = 2
		f.zeilen.append(z)
		s.fenster.append(f)
	return s
