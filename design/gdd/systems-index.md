# Systems Index: Linienwerk mit Hausflagge (Arbeitstitel)

> **Status**: Approved (alle 20 MVP-Systeme Approved; Kopf nachgezogen 2026-11-22)
> **Created**: 2026-11-08
> **Last Updated**: 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: A12, A13, A16, W9); zuvor 2026-11-22 (Kopf auf Approved; Risikozeile Spielstand: Befund der 8-Tage-Nachprüfung aus Spike 3); zuvor 2026-11-21 (Blocker K1–K5, S1-a, S1-b aus `gdd-cross-review-2026-11-21.md` behoben; Systeme 1, 7, 8, 11, 13, 15, 16, 17 vom Nutzer wieder Approved)
> **Source Concept**: design/gdd/game-concept.md

---

## Overview

Linienwerk ist eine asynchrone Reederei-Simulation fürs Smartphone. Die Systeme dienen einer Kernschleife: Das Netz läuft selbst über reale Stunden, beim Öffnen spielt ein Zeitraffer die Abwesenheit ab, der Spieler greift an höchstens drei Brennpunkten mit Maßnahmen ein, sieht eine Prognose und beim nächsten Besuch den Nachweis. Fast alles hängt am Simulationskern; die Trennung von Simulation und Darstellung ist die wichtigste technische Bedingung des Konzepts. Das MVP umfasst 20 Systeme, Vertical Slice und MVP sind ein Build.

**Fundament und Kern.** Der Simulationskern liefert Uhr, Ereignisse, Determinismus, Nachholen und Kommando-Log; er muss headless laufen. Weltdaten halten Weltkarte, Regionen, Häfen, Distanzen und die Schiffsklassen-Daten. Liniennetz und Takt definieren Linien und Abstände, Fracht und Nachfrage erzeugen wartende Ladung, Schiffe und Reisen fahren über reale Stunden. Engpass und Grundsätze bremsen auf ein stabiles Niveau (Säule 4, Kurzer Besuch, volle Wirkung). Wirtschaft und Abrechnung rechnen an festen Zeitpunkten ab. Spielstand sichert das Ganze versioniert.

**Entscheiden.** Brennpunkte und Maßnahmen sind der Ort, an dem der Spieler eingreift; Prognose und Nachweis machen jeden Eingriff lesbar (Säule 3, Jeder Eingriff zeigt sich). Investitionen und Netzstile lassen unterschiedliche Netze entstehen (Säule 5, Meine Reederei). Die KI-Reederei nutzt dieselbe Kommando-API wie der Spieler. Kleine Ereignisse verschieben die Nachfrage, damit die 14 Tage Test nicht eintönig werden.

**Anzeige und Rahmen.** Karte und Netzdarstellung setzen die Art Bible um, Zeitraffer, Rückkehr und Logbuch tragen den Besuchsbeginn, die Entscheidungs-Oberfläche hält alles einhändig (Säule 2, Tiefe in einfacher Hand). Reederei-Identität legt im MVP nur Name, Hausfarbe und Heimathafen an. Der Einstieg führt in Spiel und Installation. Die Test-Messung protokolliert Rückkehr-Tage und Prognose-Trefferquote im Spielstand, damit die Abbruchkriterien ohne Server messbar sind.

**Verträge im Simulationskern (TD-PHASE-GATE).** Das GDD des Simulationskerns legt von Anfang an fest: billige Zustandskopie (Fork) mit PRNG-Zustand für Prognose und Kontrollverlauf; Eingriffs-IDs im Kommando und im Kommando-Log, über die Kontrollverläufe die Wirkung eines Eingriffs zuordnen (Tag-Listen entfallen im MVP, Entscheidung des Nutzers vom 2026-11-23); Besitzer-Zuordnung für Linien, Schiffe, Kaikapazität und Hauptbuch, damit die KI-Reederei nichts nachrüsten muss; Ereignisstrom für den Zeitraffer; Schema, mit dem Systeme ihren Zustand im Spielstand ablegen; Zeitscheiben für das Nachholen, weil der Web-Build keinen zweiten Thread nutzt.

**Headless oder Snapshot.** Die Systeme 1 bis 7 und 9 bis 14 laufen headless und deterministisch. Spielstand (8) ist reine Persistenz. Die Systeme 15, 17 und 18 lesen den Kern nicht direkt, sondern Lesesichten der Fachsysteme, System 17 zusätzlich die Prognose (Entscheidung des Nutzers, 2026-11-08, abweichend vom TD-PHASE-GATE-Vertrag). System 16 liest den Ereignisstrom direkt vom Kern. Die Systeme 19 und 20 hängen an Spielstand, Prognose und Nachweis. Ausnahme: Reederei-Identität (18) legt bei der Anlage der Welt ihren Abschnitt `identitaet` headless und deterministisch an; nur das Gründungsblatt ist UI.

**Offen aus dem Design-Review:** Vor oder im GDD Wirtschaft und Abrechnung ist zu klären, was bei einem verpassten Abrechnungszeitpunkt passiert (Säule 4, kein ablaufendes Zeitfenster). Im GDD Brennpunkte und Maßnahmen ist „Maßnahme“ zu definieren.

---

## Systems Enumeration

| # | System Name | Category | Priority | Status | Design Doc | Depends On |
|---|-------------|----------|----------|--------|------------|------------|
| 1 | Simulationskern | Core | MVP | Approved | `design/gdd/simulationskern.md` | — |
| 2 | Weltdaten (inferred) | Core | MVP | Approved | `design/gdd/weltdaten.md` | — |
| 3 | Liniennetz und Takt | Gameplay | MVP | Approved | `design/gdd/liniennetz-und-takt.md` | Simulationskern, Weltdaten; weich: Schiffe und Reisen |
| 4 | Fracht und Nachfrage | Gameplay | MVP | Approved | `design/gdd/fracht-und-nachfrage.md` | Simulationskern, Weltdaten, Liniennetz und Takt |
| 5 | Schiffe und Reisen | Gameplay | MVP | Approved | `design/gdd/schiffe-und-reisen.md` | Simulationskern, Weltdaten, Liniennetz und Takt, Fracht und Nachfrage, Engpass und Grundsätze |
| 6 | Engpass und Grundsätze | Gameplay | MVP | Approved | `design/gdd/engpass-und-grundsaetze.md` | Simulationskern, Weltdaten, Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen; weich: Wirtschaft und Abrechnung |
| 7 | Wirtschaft und Abrechnung | Economy | MVP | Approved | `design/gdd/wirtschaft-und-abrechnung.md` | Simulationskern, Weltdaten, Fracht und Nachfrage, Schiffe und Reisen |
| 8 | Spielstand | Persistence | MVP | Approved | `design/gdd/spielstand.md` | Simulationskern (über `SpeicherPort`: der Kern definiert die Schnittstelle, der Spielstand setzt sie um, der Host verdrahtet beide; A15) |
| 9 | Brennpunkte und Maßnahmen | Gameplay | MVP | Approved | `design/gdd/brennpunkte-und-massnahmen.md` | Simulationskern, Liniennetz und Takt, Engpass und Grundsätze, Schiffe und Reisen, Fracht und Nachfrage, Weltdaten |
| 10 | Prognose | Gameplay | MVP | Approved | `design/gdd/prognose.md` | Simulationskern, Wirtschaft und Abrechnung, Brennpunkte und Maßnahmen, Nachweis, Weltdaten, Spielstand |
| 11 | Nachweis | Gameplay | MVP | Approved | `design/gdd/nachweis.md` | Simulationskern, Wirtschaft und Abrechnung, Brennpunkte und Maßnahmen, Weltdaten, Spielstand; weich: Prognose, Fracht und Nachfrage, Liniennetz und Takt, Investitionen und Netzstile |
| 12 | Investitionen und Netzstile | Economy | MVP | Approved | `design/gdd/investitionen-und-netzstile.md` | Simulationskern, Weltdaten, Liniennetz und Takt, Wirtschaft und Abrechnung, Schiffe und Reisen, Engpass und Grundsätze; weich: Reederei-Identität |
| 13 | KI-Reederei | Gameplay | MVP | Approved | `design/gdd/ki-reederei.md` | Simulationskern, Weltdaten, Liniennetz und Takt, Fracht und Nachfrage, Wirtschaft und Abrechnung, Investitionen und Netzstile, Schiffe und Reisen, Engpass und Grundsätze; weich: Reederei-Identität |
| 14 | Ereignisse (klein) | Gameplay | MVP | Approved | `design/gdd/ereignisse.md` | Simulationskern, Weltdaten, Fracht und Nachfrage |
| 15 | Karte und Netzdarstellung | UI | MVP | Approved | `design/gdd/karte-und-netzdarstellung.md` | Weltdaten, Liniennetz und Takt, Schiffe und Reisen, Engpass und Grundsätze, Brennpunkte und Maßnahmen, Prognose, Nachweis; weich: Fracht und Nachfrage, Ereignisse (klein), Reederei-Identität |
| 16 | Zeitraffer, Rückkehr, Logbuch | UI | MVP | Approved | `design/gdd/zeitraffer-rueckkehr-logbuch.md` | Simulationskern, Karte und Netzdarstellung, Nachweis, Spielstand, Entscheidungs-Oberfläche; weich: Wirtschaft und Abrechnung, Ereignisse (klein), KI-Reederei, Brennpunkte und Maßnahmen |
| 17 | Entscheidungs-Oberfläche (inferred) | UI | MVP | Approved | `design/gdd/entscheidungs-oberflaeche.md` | Simulationskern, Karte und Netzdarstellung, Brennpunkte und Maßnahmen, Prognose, Liniennetz und Takt, Schiffe und Reisen, Engpass und Grundsätze, Investitionen und Netzstile, Wirtschaft und Abrechnung, Spielstand; weich: Fracht und Nachfrage, Ereignisse (klein), KI-Reederei |
| 18 | Reederei-Identität (inferred) | UI | MVP | Approved | `design/gdd/reederei-identitaet.md` | Simulationskern, Weltdaten, Spielstand, Karte und Netzdarstellung; weich: KI-Reederei |
| 19 | Einstieg | Meta | MVP | Approved | `design/gdd/einstieg.md` | Spielstand, Karte und Netzdarstellung, Entscheidungs-Oberfläche, Reederei-Identität, Brennpunkte und Maßnahmen (Teil 2); weich: Zeitraffer, Rückkehr, Logbuch, Liniennetz und Takt, Schiffe und Reisen, Wirtschaft und Abrechnung, Investitionen und Netzstile, Nachweis |
| 20 | Test-Messung (inferred) | Meta | MVP | Approved | `design/gdd/test-messung.md` | Simulationskern, Spielstand, Prognose, Nachweis; weich: Investitionen und Netzstile |
| 21 | Fortschritt | Progression | Alpha | Not Started | — | Investitionen und Netzstile, Weltdaten |
| 22 | Chronik | Narrative | Alpha | Not Started | — | Nachweis, Zeitraffer, Rückkehr, Logbuch |
| 23 | Flagge | Meta | Alpha | Not Started | — | Reederei-Identität |
| 24 | Plakate | Meta | Alpha | Not Started | — | Reederei-Identität, Chronik |
| 25 | Zweite Sprache | Meta | Alpha | Not Started | — | Entscheidungs-Oberfläche |
| 26 | Audio | Audio | Alpha | Not Started | — | Karte und Netzdarstellung |
| 27 | Push | Meta | Alpha | Not Started | — | Spielstand |
| 28 | Monetarisierung | Meta | Alpha | Not Started | — | Reederei-Identität |
| 29 | Gemeinsame Welt | Meta | Full Vision | Not Started | — | Simulationskern, KI-Reederei |

Ereignisse (klein) ist im MVP nur ein kleiner Ausschnitt, etwa Nachfrage-Verschiebungen. Der volle Umfang wird in demselben GDD für Stufe 1 ergänzt.

---

## Categories

| Category | Description | Systems in this game |
|----------|-------------|-----------------|
| **Core** | Fundament, auf dem alles steht | Simulationskern, Weltdaten |
| **Gameplay** | Was das Spiel ausmacht | Netz, Fracht, Schiffe, Engpass, Brennpunkte, Prognose, Nachweis, KI, Ereignisse |
| **Progression** | Wachstum über lange Zeit | Fortschritt |
| **Economy** | Geld und Investitionen | Wirtschaft und Abrechnung, Investitionen und Netzstile |
| **Persistence** | Speichern und Fortbestand | Spielstand |
| **UI** | Anzeigen und Bedienung | Karte, Zeitraffer, Oberfläche, Identität |
| **Audio** | Klang | Audio |
| **Narrative** | Erzählung aus Daten | Chronik |
| **Meta** | Außerhalb der Kernschleife | Einstieg, Test-Messung, Flagge, Plakate, Zweite Sprache, Push, Monetarisierung, Gemeinsame Welt |

---

## Priority Tiers

| Tier | Definition | Target Milestone | Design Urgency |
|------|------------|------------------|----------------|
| **MVP** | Trägt die Kernschleife und macht den Echtzeit-Test messbar. | MVP-Build, ein Build mit dem Vertical Slice; Deckel 300 Stunden Bau, Stopp 31. Oktober 2027 | Design FIRST |
| **Vertical Slice** | Mit dem MVP zu einem Build zusammengelegt, keine eigenen Systeme. | wie MVP | — |
| **Alpha** | Stufe 1 (Web-Release): Chronik, Flagge, Plakate, DE/EN, Fortschritt. Wird erst nach bestandenem MVP-Test entschieden. | Web-Release | Design THIRD |
| **Full Vision** | Stufe 2: gemeinsame Welt mit Server. | Mehrjahresziel | Design as needed |

PR-SCOPE, TD-SYSTEM-BOUNDARY und CD-SYSTEMS wurden im Lean-Modus übersprungen. Geschätzter Design-Aufwand der MVP-Systeme: grob 45 Sitzungen. Tiefe geht zuerst an Simulationskern, Prognose und Nachweis.

**Stundenbudget (Entscheidungen des Nutzers, 2026-11-08):** Design-Stunden zählen zusätzlich und sind auf 90 begrenzt, der Deckel von 300 Stunden gilt nur für den Bau, Spikes eingerechnet. Harter Stopp am 31. Oktober 2027. Das MVP rutscht dadurch grob 6 bis 11 Wochen über Anfang August 2027 hinaus. Schätzung des producer, Konfidenz niedrig.

**Reihenfolge zum Headless-Spike (TD-PHASE-GATE):** Zuerst den Entwurf des Simulationskern-GDD schreiben, dann den Spike gegen diesen Vertrag laufen lassen, im Web-Build auf dem iPhone messen, erst danach das GDD freigeben. Der Prognose-Entwurf darf parallel laufen; Budgets und Formeln von Prognose und Nachweis warten auf die Messwerte. Die Definition „Ergebnis je Eingriff“ steht vor dem Spike-Code, der Spike entscheidet zwischen Kausal-Tags und Kontrollverlauf oder legt ihre Kombination fest. Die übrigen GDDs nicht vor dem Spike abarbeiten.

Simulationskern, Prognose und Nachweis laufen mit `workflow: full` (`project.yaml`, `workflow_overrides.system_overrides`). Ihre GDDs müssen deshalb exakt `design/gdd/simulationskern.md`, `design/gdd/prognose.md` und `design/gdd/nachweis.md` heißen, sonst greift der Override nicht.

---

## Dependency Map

Der Simulationskern ist Basis fast aller Systeme. Innerhalb einer Schicht können Systeme aufeinander aufbauen; die Reihenfolge steht unter Recommended Design Order.

### Foundation Layer (no dependencies)

1. Simulationskern — Uhr, Ereignisse, Determinismus und Kommando-Log; muss headless laufen, alles andere nutzt ihn; legt die Verträge fest (siehe oben).
2. Weltdaten — Weltkarte, Regionen, Häfen, Distanzen und Schiffsklassen-Daten als reine Daten.

### Core Layer (depends on foundation)

1. Liniennetz und Takt — depends on: Simulationskern, Weltdaten. Flaschenhals.
2. Fracht und Nachfrage — depends on: Simulationskern, Weltdaten, Liniennetz und Takt. Flaschenhals.
3. Schiffe und Reisen — depends on: Simulationskern, Weltdaten, Liniennetz und Takt, Fracht und Nachfrage.
4. Engpass und Grundsätze — depends on: Simulationskern, Weltdaten, Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen.
5. Wirtschaft und Abrechnung — depends on: Simulationskern, Weltdaten, Fracht und Nachfrage, Schiffe und Reisen. Flaschenhals.
6. Spielstand — depends on: Simulationskern. Rückt wegen dieser Abhängigkeit aus dem Fundament in den Kern.

### Feature Layer (depends on core)

1. Brennpunkte und Maßnahmen — depends on: Simulationskern, Liniennetz und Takt, Engpass und Grundsätze.
2. Prognose — depends on: Simulationskern, Wirtschaft und Abrechnung, Brennpunkte und Maßnahmen. Flaschenhals.
3. Nachweis — depends on: Simulationskern, Wirtschaft und Abrechnung. Die Zuordnung läuft über Hauptbuch und Kommando-Log; den Vergleich mit der Prognose macht der Nachweis; die Test-Messung rechnet daraus die Trefferquote.
4. Investitionen und Netzstile — depends on: Simulationskern, Weltdaten, Liniennetz und Takt, Wirtschaft und Abrechnung.
5. KI-Reederei — depends on: Simulationskern, Weltdaten, Liniennetz und Takt, Fracht und Nachfrage, Wirtschaft und Abrechnung, Investitionen und Netzstile, Schiffe und Reisen, Engpass und Grundsätze; weich: Reederei-Identität. Gemeinsame Welt baut auf ihr auf; Spielstand legt ihren Zustand ab; Nachweis und Prognose rechnen sie im Kontrollverlauf und im Fork mit.
6. Ereignisse (klein) — depends on: Simulationskern, Weltdaten, Fracht und Nachfrage. Hart hängt nur Spielstand daran; die übrigen Kanten sind weich oder indirekt.

### Presentation Layer (depends on features)

1. Karte und Netzdarstellung — depends on: Weltdaten, Liniennetz und Takt, Schiffe und Reisen, Engpass und Grundsätze, Brennpunkte und Maßnahmen, Prognose, Nachweis. Flaschenhals.
2. Zeitraffer, Rückkehr, Logbuch — depends on: Simulationskern, Karte und Netzdarstellung, Nachweis, Spielstand, Entscheidungs-Oberfläche; weich: Wirtschaft und Abrechnung, Ereignisse (klein), KI-Reederei, Brennpunkte und Maßnahmen. Hat UI (Lauf, Rückkehr, Logbuch): vor den Epics `/ux-design`.
3. Entscheidungs-Oberfläche — depends on: Simulationskern, Karte und Netzdarstellung, Brennpunkte und Maßnahmen, Prognose, Liniennetz und Takt, Schiffe und Reisen, Engpass und Grundsätze, Investitionen und Netzstile, Wirtschaft und Abrechnung, Spielstand; weich: Fracht und Nachfrage, Ereignisse (klein), KI-Reederei. Hat UI (Leiste, Sheets, Kontor, Investieren): vor den Epics `/ux-design` (sechs UX-Specs, GDD UI Requirements).
4. Reederei-Identität — depends on: Simulationskern, Weltdaten, Spielstand, Karte und Netzdarstellung; weich: KI-Reederei. Hat UI (Gründungsblatt): vor den Epics `/ux-design`.

### Polish Layer (depends on everything)

1. Einstieg — depends on: Spielstand, Karte und Netzdarstellung, Entscheidungs-Oberfläche.
2. Test-Messung — depends on: Simulationskern, Spielstand, Prognose, Nachweis; weich: Investitionen und Netzstile.

---

## Recommended Design Order

| Order | System | Priority | Layer | Agent(s) | Est. Effort |
|-------|--------|----------|-------|----------|-------------|
| 1 | Simulationskern | MVP | Foundation | systems-designer, technical-director | L |
| 2 | Weltdaten | MVP | Foundation | systems-designer | S |
| 3 | Liniennetz und Takt | MVP | Core | game-designer, systems-designer | M |
| 4 | Fracht und Nachfrage | MVP | Core | systems-designer, economy-designer | M |
| 5 | Schiffe und Reisen | MVP | Core | game-designer, systems-designer | M |
| 6 | Engpass und Grundsätze | MVP | Core | game-designer, systems-designer | M |
| 7 | Wirtschaft und Abrechnung | MVP | Core | economy-designer | M |
| 8 | Spielstand | MVP | Core | systems-designer, godot-specialist | M |
| 9 | Brennpunkte und Maßnahmen | MVP | Feature | game-designer | M |
| 10 | Prognose | MVP | Feature | systems-designer, game-designer | L |
| 11 | Nachweis | MVP | Feature | systems-designer, game-designer | L |
| 12 | Investitionen und Netzstile | MVP | Feature | economy-designer, game-designer | M |
| 13 | KI-Reederei | MVP | Feature | ai-programmer, game-designer | M |
| 14 | Ereignisse (klein) | MVP | Feature | game-designer | S |
| 15 | Karte und Netzdarstellung | MVP | Presentation | ux-designer, art-director | M |
| 16 | Zeitraffer, Rückkehr, Logbuch | MVP | Presentation | ux-designer | M |
| 17 | Entscheidungs-Oberfläche | MVP | Presentation | ux-designer | M |
| 18 | Reederei-Identität | MVP | Presentation | art-director | S |
| 19 | Einstieg | MVP | Polish | ux-designer | S |
| 20 | Test-Messung | MVP | Polish | qa-lead, analytics-engineer | S |
| 21 | Fortschritt | Alpha | Feature | game-designer, economy-designer | L |
| 22 | Chronik | Alpha | Feature | narrative-director | M |
| 23 | Flagge | Alpha | Presentation | art-director | S |
| 24 | Plakate | Alpha | Presentation | art-director | M |
| 25 | Zweite Sprache | Alpha | Polish | localization-lead | S |
| 26 | Audio | Alpha | Polish | audio-director | S |
| 27 | Push | Alpha | Polish | ux-designer | M |
| 28 | Monetarisierung | Alpha | Polish | economy-designer | M |
| 29 | Gemeinsame Welt | Full Vision | Foundation | technical-director, network-programmer | L |

---

## Circular Dependencies

- Schiffe und Reisen <-> Engpass und Grundsätze: Schiffe laden nach den Reederei-Grundsätzen, Engpass liest den Zustand der Schiffe. Auflösung: Schiffe und Reisen definiert eine Lade-Schnittstelle, Engpass und Grundsätze füllt sie.
- Liniennetz und Takt <-> Schiffe und Reisen: Schiffe rufen die Abfahrts-Schnittstelle von Liniennetz und Takt, Liniennetz und Takt liest nur `schiffe_zugeteilt` für `lage`. Auflösung: Die Rückrichtung ist weich und nur lesend zur Laufzeit; bis zum GDD Schiffe und Reisen ersetzt sie in Tests das `SR-Double`.
- Zeitraffer, Rückkehr, Logbuch <-> Entscheidungs-Oberfläche: Zeitraffer, Rückkehr, Logbuch meldet das Ende der Rückkehr (Knopf oder Wischen), die Entscheidungs-Oberfläche führt danach die Folge (Abrechnungsbogen bei Stichtag, dann Brennpunkt-Liste) und ruft „Logbuch öffnen“ aus dem Kontor (Abgleich 2026-11-18). Auflösung: nur benannte Rufe; die Schnittstelle besitzt das System, das das Blatt zeigt.
- Prognose <-> Nachweis: Prognose liest Messwert und Form der Basis des Nachweises, Nachweis liest die Ablage der Prognose für `vergleich`. Auflösung: Die Stufen-Schwellen gehören Prognose, der Messwert gehört Nachweis; jede Seite liest die andere nur über ihre Lesesicht (Cross-Review A16).

---

## High-Risk Systems

| System | Risk Type | Risk Description | Mitigation |
|--------|-----------|-----------------|------------|
| Simulationskern | Technical | Determinismus über Browser und Catch-up über reale Stunden sind ungeprüft. | Headless-Spike gegen den GDD-Entwurf, Golden-Run über Safari und Chrome |
| Prognose | Design / Technical | Zu exakt nimmt sie die Abwägung, zu grob bringt sie nichts; Budget unter 100 ms auf günstigem Gerät. | Stufen statt Summen, Kalibrierung messen, Abbruchkriterium 2 |
| Nachweis | Design / Technical | Zuordnung zur Maßnahme bleibt für Testspieler unverständlich oder ist nicht definierbar. | Headless-Spike zur Zuordnung gegen den GDD-Entwurf; entscheidet zwischen vollem und begrenztem Kontrollverlauf, Kausal-Tags nur zur Vorsortierung |
| Spielstand | Technical | Löschung nach 7 Tagen im Safari-Tab einmal geprüft: nach 13 Tagen keine Löschung, auch ohne `persist()` (Spike 3, Nachprüfung 2026-11-22); eine Beobachtung auf einem Gerät, das Band im Tab bleibt. Tab und Home-Screen-App haben getrennte Speicher, `persist()` ist nur in der App true (Spike 3). Befunde zu `user://` und IndexedDB stehen in `prototypes/simulationskern-spike3-2026-11-09/SPIKE-NOTE.md`. | IndexedDB direkt fürs Journal (Regel 26 Simulationskern), Export und Import, Nachprüfung, Prüfpunkt A |
| Engpass und Grundsätze | Design | Rückfallregeln müssen auf ein stabiles Niveau bremsen, ohne Herausforderung zu nehmen. | Früher Test im Simulationskern |
| Karte und Netzdarstellung | Technical / Design | Lesbarkeit und einhändige Bedienung bei Stufe-1-Dichte, Beschriftungsregel auf der Karte. | Mockups, Gerätetest, Art Bible Section 3 |

---

**UX-Vermerk, Liniennetz und Takt:** Vor den Epics ist `/ux-design` für die Screens dieses Systems nötig (Linie anlegen, Takt ändern, Linie auflösen, Hafen).

**UX-Vermerk, Karte und Netzdarstellung:** Vor den Epics ist `/ux-design` für den Hauptbildschirm nötig (Leiste, Nah-Knopf, Zonen, Schriftgröße der Hafennamen).

## Progress Tracker

| Metric | Count |
|--------|-------|
| Total systems identified | 29 |
| Design docs started | 20 |
| Design docs reviewed | 20 |
| Design docs approved | 20 |
| MVP systems designed | 20/20 |
| Vertical Slice systems designed | 0/0 (mit MVP zusammengelegt) |

---

## Next Steps

- [ ] Review and approve this systems enumeration
- [ ] Design MVP-tier systems first (use `/design-system [system-name]`)
- [ ] Run `/design-review` on each completed GDD
- [ ] Run `/gate-check technical-setup` when MVP systems are designed
- [ ] Validate the highest-risk systems with `/vertical-slice` before committing to Production
