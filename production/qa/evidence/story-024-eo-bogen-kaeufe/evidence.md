# Beleg: Abrechnungsbogen, Hafenwahl, gesperrte Käufe (EO-Story 024)

Stand 2026-12-23, Web-Export (Godot 4.7.2), Chromium über Playwright, Faktor 2. Zwei Quellen:

- **Spiel**: Preset „Spieler“, echter Host mit echter Startwelt, bedient mit dem Tipplauf (`tools/web/tipplauf`), Safe Area 47/34 dp nachgestellt.
- **Szene**: Preset „Testbau“, `?szene=eo_oberflaeche&fall=…` (echte Oberfläche, Fake-Lesesichten, Fake-Karte ohne Bild), Safe Area 0.

| AC | Bild | Quelle | Befund |
|---|---|---|---|
| AC-37 | `eo-bogen-ist.png` | Spiel, nach 48 h Abwesenheit | **Nicht erfüllt.** Knochenweiß mit Petrol-Text stimmt. Es fehlen der Petrol-Kopf (nur ein Streifen in Hausfarbe), die feste Oberkante `bogen_oben` und die Petrol-Pille „Weiter“. Der Bogen beginnt bei 293 dp statt 231 dp; `OberflaecheMasse.bogen_oben` ruft im Spiel niemand auf. |
| AC-38 | `eo-hafenwahl.png` | Spiel | Drei gewählte Häfen mit Ziffer 1 bis 3, nicht erschlossene hohl. Das Sheet ist etwa 235 dp hoch statt 240 dp. |
| Investitionen AC-36 | `in-kauf-gesperrt-nachholen.png`, `in-kauf-gesperrt-pausiert.png` | Szene `kauf_nachholen`, `kauf_pausiert` | „Kaufen“ gesperrt mit „Netz holt auf“. Konsole: `Abbrechen:frei,Netz holt auf:gesperrt gesendet=0`. Die Szene tippt nicht auf den gesperrten Knopf. |
| Investitionen AC-37 | `in-haefen-hohl.png` | Spiel, Startzustand | Häfen 3 bis 12 hohl, Hamburg und Rotterdam gefüllt. |
| Investitionen AC-37 | `in-kasse-deckt-nicht.png` | Szene `kasse_knapp`, Kasse 2 999 999 | Beide Schiffe, Kai und Region gedimmt mit „fehlen N“, ohne Zinnober. „Neue Linie“ ist gedeckt. Der Preis der Region ist ein Beispielwert der Szene. |

Offen: AC-37, Freigabe durch `art-director`. Ein Tipp auf „Kai kaufen“ oder „Nächste Region“ ohne Deckung zeigt den Satz zur Kasse; die UX-Spec `investieren.md` (Zustand „Eintrag nicht gedeckt“) verlangt den Streifen mit gesperrtem „Kaufen“ wie bei den Schiffen.
