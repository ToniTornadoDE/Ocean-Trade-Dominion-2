"""Abhängigkeitsgraph der Stories unter production/epics/*/.
Aufruf: python3 -I story_graph.py <repo-wurzel> [--frei]
Ein ganzes Epic ("Epic `x`") zählt als alle Stories des Epics.
Gibt Beobachtungen aus: Zyklen (starke Zusammenhangskomponenten), die Epic-Kanten darin,
unaufgelöste Bezüge und mit --frei die Stories, deren Abhängigkeiten alle Complete sind."""
import sys, os, re, glob
root = sys.argv[1]
EP = os.path.join(root, 'production', 'epics')
epics = sorted(d for d in os.listdir(EP) if os.path.isdir(os.path.join(EP, d)))
stories, status, deps_line = {}, {}, {}
for e in epics:
    for p in sorted(glob.glob(os.path.join(EP, e, 'story-*.md'))):
        num = re.match(r'story-(\d{3})', os.path.basename(p)).group(1)
        sid = f'{e}/{num}'
        stories.setdefault(e, []).append(sid)
        txt = open(p, encoding='utf-8').read()
        m = re.search(r'^>\s*\*\*Status\*\*:\s*(.+)$', txt, re.M)
        status[sid] = m.group(1).strip() if m else '?'
        m = re.search(r'^- Depends on:(.*)$', txt, re.M)
        deps_line[sid] = (p, m.group(1) if m else '')
alias = {e.lower(): e for e in epics}
story_re = re.compile(r'(?:production/epics/([a-z-]+)/)?story-(\d{3})')
epic_re = re.compile(r'Epic\s+`?(?:production/epics/)?([A-Za-z-]+)')
edges, epic_edges, unresolved = {}, {}, []
for sid, (p, line) in deps_line.items():
    e0 = sid.split('/')[0]
    tgt = set()
    for m in story_re.finditer(line):
        t = f'{m.group(1) or e0}/{m.group(2)}'
        if t in status: tgt.add(t)
        else: unresolved.append((sid, t))
    for m in epic_re.finditer(line):
        en = alias.get(m.group(1).lower())
        if en is None:
            unresolved.append((sid, 'Epic ' + m.group(1))); continue
        epic_edges.setdefault(sid, set()).add(en)
        for t in stories[en]:
            if t != sid: tgt.add(t)
    edges[sid] = tgt
# Tarjan, iterativ
idx, low, onst, st, sccs, c = {}, {}, set(), [], [], [0]
for v0 in status:
    if v0 in idx: continue
    work = [(v0, iter(sorted(edges[v0])))]
    idx[v0] = low[v0] = c[0]; c[0] += 1; st.append(v0); onst.add(v0)
    while work:
        v, it = work[-1]
        nxt = next(it, None)
        if nxt is not None:
            if nxt not in idx:
                idx[nxt] = low[nxt] = c[0]; c[0] += 1; st.append(nxt); onst.add(nxt)
                work.append((nxt, iter(sorted(edges[nxt]))))
            elif nxt in onst: low[v] = min(low[v], idx[nxt])
        else:
            work.pop()
            if work: low[work[-1][0]] = min(low[work[-1][0]], low[v])
            if low[v] == idx[v]:
                comp = []
                while True:
                    w = st.pop(); onst.discard(w); comp.append(w)
                    if w == v: break
                if len(comp) > 1: sccs.append(sorted(comp))
print(f'Stories: {len(status)}; Epic-Kanten: {sum(len(v) for v in epic_edges.values())}')
print(f'Zyklen (Komponenten > 1): {len(sccs)}')
for comp in sccs:
    cs = set(comp)
    print(f'- Komponente mit {len(comp)} Stories')
    for s in comp:
        for en in sorted(epic_edges.get(s, ())):
            if any(t in cs for t in stories[en] if t != s):
                print(f'    Epic-Kante im Zyklus: {s} -> Epic {en}')
if unresolved:
    print('Unaufgelöste Bezüge:')
    for a, b in sorted(set(unresolved)): print(f'  {a} -> {b}')
if '--frei' in sys.argv:
    print('Freie Stories (nicht Complete, alle Abhängigkeiten Complete):')
    for e in epics:
        for s in stories.get(e, []):
            if status[s].startswith('Complete'): continue
            if all(status[t].startswith('Complete') for t in edges[s]): print(f'  {s} [{status[s]}]')
