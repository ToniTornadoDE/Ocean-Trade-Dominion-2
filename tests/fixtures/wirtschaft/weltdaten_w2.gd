## Fixture `W2`: die neue Regeldaten-Version aus GDD AC-33 (Wirtschaft Story 023). Wie `W1`, nur hat
## die Klasse K (Kennung 1) `kaufpreis` 6 000 000 und `betriebskosten_tag` 864 000; H bleibt wie in `W1`.
## Ohne `class_name`: der Test lädt sie per `preload`.
extends WeltdatenW1

## Kaufpreis K nach der neuen Version (Rohzahl).
const KAUFPREIS_K_NEU: int = 6_000_000
## Betriebskosten je Tag für K nach der neuen Version (Rohzahl).
const BETRIEBSKOSTEN_TAG_K_NEU: int = 864_000


## Kaufpreis der Klasse; K trägt den neuen Wert.
func kaufpreis(klasse: int) -> int:
	if klasse == 1:
		return KAUFPREIS_K_NEU
	return super(klasse)


## Betriebskosten je Tag der Klasse; K trägt den neuen Wert.
func betriebskosten_tag(klasse: int) -> int:
	if klasse == 1:
		return BETRIEBSKOSTEN_TAG_K_NEU
	return super(klasse)
