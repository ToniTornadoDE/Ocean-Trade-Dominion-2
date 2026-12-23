# Tipplauf

Spielt einen fertigen Web-Bau (Preset „Spieler“) in Chrome durch und prüft das Ergebnis im gespeicherten Platz.

```bash
node tools/web/tipplauf/lauf.cjs build/web/spieler
```

- Der Lauf startet seinen eigenen Server auf einem freien Port. Der Bau wird nur gelesen; die Prüfsumme steht vorher und nachher im Bericht.
- `--teil kauf,kredit` wählt Teile, `--aus <Ordner>` den Ordner für `bericht.md` und Bilder (sonst ein neuer Ordner in `/tmp`).
- Ausgang 0: kein Punkt falsch. „nur Bild, ansehen“ im Bericht heißt: Der Lauf hat den Text **nicht** geprüft, ein Mensch muss das Bild ansehen.
- Braucht Google Chrome und Playwright. Playwright wird im npx-Zwischenspeicher gefunden; sonst `TIPPLAUF_PLAYWRIGHT` auf den Paketordner setzen.
  `TIPPLAUF_BROWSER` wählt einen anderen Kanal.

## Teile

| Phase | Teil | Inhalt |
|---|---|---|
| 0 | `welt` | gründet die Welt, die alle anderen Teile zurücklegen; gilt nur für denselben Bau |
| 1, zwei gleichzeitig | `kauf` | Kai, Region, Linie, Grundsatz, Schiffszahl, Neuladen, Linie auflösen; Schiff kaufen und der Linie geben |
| | `kredit` | Kredit, Tilgen bis 0 |
| | `neuewelt` | Neue Welt abbrechen und gründen, danach keine Fracht und keine Fahrt der alten Welt |
| | `dateien` | Export als Datei und Text, Alter der Welt, beide Importe, falscher Text |
| | `messung` | „Messung teilen“: Menü, Sheet, Text kopieren, Datei teilen (390 × 844, 320 × 568) |
| | `sperre` | zweites Fenster (390 × 844, 375 × 568), Speicher bestätigt nicht |
| | `laden` | L6, L8, L12 |
| | `absturz` | Platzsicherung nach 120 s, danach Absturz des Renderers |
| | `vergleich` | drei Rückkehren, der Vergleich bleibt stehen |
| | `appmodus` | erster Start als App und im Tab |
| | `griff` | jedes Blatt am Griff schließen |
| | `klein` | 375 × 568: gründen, Blätter, Grundsatz, Rückkehr |
| | `rueckkehrkauf` | erste Handlung nach der Rückkehr, sofort neu laden oder Absturz |
| | `rollen` | Kontor rollt so weit wie der Finger (375 × 568 und 390 × 844, Faktor 1, 2, 3) |
| | `zeitzeile` | Zeitzeile oben bei 390 × 844 und 320 × 568, Nahsicht, Kontor; im Tab steht dafür das Band |
| | `bogen` | Abrechnungsbogen nach der Rückkehr mit „Weiter“; „‹ Zurück“ auf Ebene 2 (390 × 844, 320 × 568) |
| | `systemgeste` | Zurück in Ebene 2, Ebene 1, in Ruhe und im Bogen der Folge mit offenen Brennpunkten |
| | `takt` | Takt im Linien-Panel wählen und setzen; „Ohne eigenen Nachweis“ nach drei Maßnahmen (390 × 844, 320 × 568) |
| | `umzug` | „Spielstand importieren“ auf dem Gründungsblatt: abbrechen, Stand einfügen, Karte (390 × 844, 320 × 568) |
| | `fahrt` | ein Schiff rückt auf der Karte weiter: drei Aufnahmen derselben Reise, dazu der Ausschnitt um die Linie |
| | `neuigkeiten` | „Was ist neu“ nach einem Update, nach der Rückkehr und aus dem Kontor (390 × 844, 320 × 568, 200 % Text) |
| | `amkai` | Grundsatz „Am Kai“ auf alle drei Werte |
| | `prognose` | Ergebniskarte mit Prognose („wie prognostiziert“) |
| 2, allein | `bremse` | Rückkehr nach 48 h bei 6-fach gebremster CPU |
| 3, allein, zuletzt | `bildzeit` | Bildzeit in junger Welt, Kontor, nach 48 h, beim Ziehen |

## Nachgestellt

App-Modus (`display-mode: standalone`), Safe Area, Verstecken (`visibilitychange`), Abwesenheit (Uhr der Seite per Versatz) und die
Speicherfehler. Der Browser zeichnet in Software. Der Lauf ersetzt keine Prüfung auf einem Telefon.

Ein ganzer Lauf dauert rund 25 Minuten, ein Teil 1 bis 5. Fremde Last auf dem Rechner verlängert ihn und verfälscht `bremse` und `bildzeit`.

Tipps gehen auf feste Lagen, meist von unten über der Safe Area gemessen (`u()` in `hilfe.cjs`). Ändert sich ein Blatt, muss die Lage im Teil
mitziehen; ein roter Punkt kann also auch am Skript liegen. Das Bild daneben zeigt es.
