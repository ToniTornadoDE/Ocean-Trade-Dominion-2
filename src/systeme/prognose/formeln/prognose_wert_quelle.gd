## Leseweg der Prognose auf `wert_kumuliert` der Wirtschaft-Lesesicht im Fork (GDD prognose.md Formeln `erl`/`be`).
## Der Port trennt die Formeln vom Leseweg: Story 004 rechnet gegen den `WA-Double`, Story 020 hängt die echte
## Lesesicht von Wirtschaft an (Prognose OQ-7: `wert_kumuliert` fehlt dort noch). Eine Quelle gehört zu genau einem Fork.
@abstract
class_name PrognoseWertQuelle
extends RefCounted

## Art der Erlöse in [method wert_kumuliert].
const ART_ERLOES: StringName = &"erloes"
## Art des Betriebsergebnisses in [method wert_kumuliert].
const ART_BETRIEBSERGEBNIS: StringName = &"betriebsergebnis"


## Kumulierter Wert der Art [param art] (`erloes` oder `betriebsergebnis`) zur Spielsekunde [param t] im Fork, nach
## allen Ereignissen dieser Sekunde (Formel des Nachweises). Wertebereich ±(2^63 − 1).
@abstract func wert_kumuliert(art: StringName, t: int) -> int


## Ist der Wert der Art [param art] zur Sekunde [param t] gültig (kein gesättigter Summand)?
@abstract func wert_gueltig(art: StringName, t: int) -> bool
