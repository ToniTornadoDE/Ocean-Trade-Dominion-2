## Abgleich der Buchführung für die Läufe von Wirtschaft (Story 016, GDD AC-36, AC-37).
##
## Reine Hilfsfunktionen über einem [Konto]: je Art die Summe seit Spielbeginn plus die gehaltenen
## Zeilen, die Zeilenbeträge, die Kasse und die Schuld gegen ihren Anfangswert plus die Buchungen.
## Die Läufe rufen [method verstoesse] nach jedem Stichtag; eine leere Liste heißt „passt“.
class_name Buchfuehrung
extends RefCounted


## Summe aller Buchungen je Art (Index ist [enum HauptbuchZeile.Art]): Summe seit Spielbeginn plus
## alle gehaltenen Zeilen.
static func summe_je_art(k: Konto) -> Array[int]:
	var je_art: Array[int] = k.summe.betraege.duplicate()
	for z: HauptbuchZeile in k.hauptbuch:
		je_art[z.art] += z.betrag
	return je_art


## Abgelieferte TEU seit Spielbeginn: Summe plus die gehaltenen `erloes`-Zeilen.
static func teu_gesamt(k: Konto) -> int:
	var teu: int = k.summe.teu
	for z: HauptbuchZeile in k.hauptbuch:
		teu += z.teu
	return teu


## Verstöße gegen AC-37 als Texte; leer, wenn alles passt. [param kasse_anfang] und
## [param schuld_anfang] sind die Werte zu Beginn des Laufs nach allen Seams (ohne Seam
## `startkapital` und 0). AC-34 (Sättigung) gehört nicht in diesen Abgleich.
static func verstoesse(k: Konto, kasse_anfang: int, schuld_anfang: int) -> Array[String]:
	var meldungen: Array[String] = []
	for z: HauptbuchZeile in k.hauptbuch:
		if z.betrag <= 0:
			meldungen.append("Zeile %d/%d hat Betrag %d" % [z.periodennummer, z.art, z.betrag])
	var s: Array[int] = summe_je_art(k)
	var kasse: int = kasse_anfang + s[HauptbuchZeile.Art.ERLOES] + s[HauptbuchZeile.Art.KREDIT] \
			- s[HauptbuchZeile.Art.BETRIEB] - s[HauptbuchZeile.Art.ZINS] \
			- s[HauptbuchZeile.Art.KAUF] - s[HauptbuchZeile.Art.TILGUNG]
	if k.kasse != kasse:
		meldungen.append("kasse %d, erwartet %d" % [k.kasse, kasse])
	var schuld: int = schuld_anfang + s[HauptbuchZeile.Art.KREDIT] - s[HauptbuchZeile.Art.TILGUNG]
	if k.schuld != schuld:
		meldungen.append("schuld %d, erwartet %d" % [k.schuld, schuld])
	return meldungen
