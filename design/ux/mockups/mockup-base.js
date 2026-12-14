// Gemeinsame Bausteine der Zustands-Mockups: Statuszeile, Seekarte, Kerbe, Nachweis-Zeichen.
// data-Attribute an .map: data-num="Rotterdam:1,Dakar:2", data-hohl="Santos,Durban",
// data-ring="Rotterdam", data-namen="Santos,Durban" (hohle Häfen mit Namen), data-filter="nord".
(function () {
  const H = {
    Hamburg: [150, 120], Rotterdam: [138, 160], "New York": [52, 205], Savannah: [40, 250],
    Dakar: [128, 290], Santos: [170, 470], Durban: [272, 492], Singapur: [300, 330], Schanghai: [310, 225],
  };
  const erschlossen = ["Hamburg", "Rotterdam", "New York", "Dakar", "Singapur", "Schanghai"];
  const land = [
    "M95,70 L190,60 L205,140 L160,200 L110,175 Z",
    "M0,180 L30,170 L60,260 L20,330 L0,320 Z",
    "M95,250 L160,240 L175,330 L140,400 L105,340 Z",
    "M150,420 L230,400 L290,440 L260,560 L170,540 Z",
    "M220,150 L390,140 L390,260 L300,250 L250,210 Z",
  ];
  function karte(m) {
    const num = Object.fromEntries((m.dataset.num || "").split(",").filter(Boolean).map(s => s.split(":")));
    const hohl = (m.dataset.hohl || "Savannah,Santos,Durban").split(",");
    const namen = (m.dataset.namen || "").split(",");
    const ring = (m.dataset.ring || "").split(",");
    const filter = m.dataset.filter;
    let s = `<svg width="390" height="844" viewBox="0 0 390 844" xmlns="http://www.w3.org/2000/svg">`;
    s += `<rect width="390" height="844" fill="#0C3440"/>`;
    land.forEach(d => s += `<path d="${d}" fill="#184C58" stroke="#648084" stroke-width="1"/>`);
    const linie = (pts, col, w, dash) => s += `<polyline points="${pts.map(p => H[p].join(",")).join(" ")}" fill="none" stroke="${col}" stroke-width="${w}" ${dash ? `stroke-dasharray="${dash}"` : ""}/>`;
    const dimm = filter ? 0.25 : 1;
    s += `<g opacity="${filter === "nord" ? 1 : dimm}">`; linie(["Hamburg", "Rotterdam", "Dakar"], "#40D0B0", 3); s += `</g>`;
    s += `<g opacity="${dimm}">`; linie(["New York", "Rotterdam"], "#40D0B0", 3); linie(["Schanghai", "Singapur"], "#40D0B0", 3); s += `</g>`;
    s += `<g opacity="${filter ? 0.25 : 1}">`; linie(["Savannah", "New York", "Dakar"], "#9C9888", 2); s += `</g>`;
    // Schiffe als kleine Rümpfe
    [[144, 140], [133, 225], [343, 280], [95, 183]].forEach(([x, y]) => s += `<rect x="${x - 2}" y="${y - 6}" width="4" height="12" fill="#ECE4D4" transform="rotate(25 ${x} ${y})"/>`);
    // Engpass-Marke
    s += `<rect x="113" y="146" width="10" height="10" fill="#EC4C20" transform="rotate(45 118 151)"/>`;
    for (const [n, [x, y]] of Object.entries(H)) {
      const isHohl = hohl.includes(n) && !erschlossen.includes(n) || hohl.includes(n);
      if (isHohl) s += `<circle cx="${x}" cy="${y}" r="6" fill="none" stroke="#C8C0B0" stroke-width="1.5"/>`;
      else s += `<circle cx="${x}" cy="${y}" r="6" fill="#0C3440" stroke="#ECE4D4" stroke-width="2"/><circle cx="${x}" cy="${y}" r="2.5" fill="#C8C0B0"/>`;
      if (ring.includes(n)) s += `<circle cx="${x}" cy="${y}" r="13" fill="none" stroke="#ECE4D4" stroke-width="2.5"/>`;
      if (num[n]) s += `<circle cx="${x + 13}" cy="${y - 12}" r="9" fill="#ECE4D4"/><text x="${x + 13}" y="${y - 8}" font-size="12" font-weight="700" text-anchor="middle" fill="#0C3440">${num[n]}</text>`;
      if (!isHohl || namen.includes(n) || hohl.length < 9) s += `<text x="${x + 10}" y="${y + 4}" font-size="11" fill="#C8C0B0">${n}</text>`;
    }
    return s + `</svg>`;
  }
  const KERBE = `<svg class="kerbe" viewBox="0 0 16 10"><path d="M1,1 L5,1 L8,8 L11,1 L15,1" fill="none" stroke="#C8C0B0" stroke-width="1.8"/></svg>`;
  const NACHWEIS = `<svg class="nachweis" viewBox="0 0 18 12"><path d="M1,6 L7,6 L9,10 L11,2 L13,6 L17,6" fill="none" stroke="#ECE4D4" stroke-width="1.8"/></svg>`;
  document.querySelectorAll(".phone").forEach(p => {
    const sb = document.createElement("div"); sb.className = "statusbar"; sb.innerHTML = "<span>9:41</span><span>●●● ▮</span>";
    p.prepend(sb);
  });
  document.querySelectorAll(".map").forEach(m => m.innerHTML = karte(m));
  document.querySelectorAll("x-kerbe").forEach(e => e.outerHTML = KERBE);
  document.querySelectorAll("x-nw").forEach(e => e.outerHTML = NACHWEIS);
  // Kopf endet an daumen_oben: was nicht passt, scrollt (hier abgeschnitten wie im Ruhezustand bzw. am Ende).
  document.querySelectorAll(".phone").forEach(p => {
    const dl = p.querySelector(".dl"); const h = p.querySelector(".abs.head"); if (!dl || !h) return;
    const top = parseFloat(h.style.top), d = parseFloat(dl.style.top);
    h.style.height = (d - top) + "px"; h.style.overflow = "hidden";
    if (h.dataset.ende !== undefined) { h.style.display = "flex"; h.style.flexDirection = "column"; h.style.justifyContent = "flex-end"; }
  });
  document.querySelectorAll(".dl").forEach(d => d.innerHTML = `<span>daumen_oben ${d.style.top.replace("px", "")}</span>`);
})();
