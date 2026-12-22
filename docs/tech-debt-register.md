## Technical Debt Register
Last updated: 2026-12-22
Total items: 1 | Estimated total effort: M

| ID | Category | Description | Files | Effort | Impact | Priority | Status | Added | Sprint |
|----|----------|-------------|-------|--------|--------|----------|--------|-------|--------|
| TD-001 | Performance | Der Spieler-Bau kodiert Platz und Zwischenstand in einem Zug statt in Scheiben (ADR-0002 §10, Kern AC-52). Grund: `host_klasse_b.gd` entfernt außerhalb des Messbaus `c_max_us` zusammen mit `messschwelle_us`, damit keine Kostensonde entsteht; der Kern verlangt beide Werte als Paar. Die Dauer auf dem Gerät ist nicht gemessen. Vorschlag: im Host nur `messschwelle_us` entfernen, im Kern `c_max_us` allein zulassen (Sonde nur mit beiden) und die Paar-Tests anpassen. Danach bleibt ein Fenster: Stürzt der Tab ohne Verstecken ab, während ein Zwischenstand noch in Scheiben entsteht, fehlt er (spielstand/052). Bewusst zurückgestellt bis nach dem nächsten Build. | `src/host/host_klasse_b.gd`, `src/kern/kern.gd`, `tests/integration/host/host_klasse_b_test.gd`, `tests/integration/simulationskern/simulationskern_kern_zusammenfuehrung_c_test.gd` | M | — | — | Open | 2026-12-22 | Backlog |
