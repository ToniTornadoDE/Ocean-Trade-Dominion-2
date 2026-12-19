// PROTOTYPE - NOT FOR PRODUCTION (Spike P6, identitaet/013). Wird einmal per eval geladen.
(function () {
  if (window.spike13) { return; }
  var s = window.spike13 = { hoehe: 0, wert: "", feld: null, ereignisse: 0 };
  function log(m) { s.ereignisse++; console.log("SPIKE13 " + m); }
  s.log = log;
  function cps(v) {
    var a = [];
    for (var ch of v) { a.push("U+" + ch.codePointAt(0).toString(16).toUpperCase().padStart(4, "0")); }
    return a.join(" ");
  }
  function aktiv() {
    var a = document.activeElement;
    var c = document.querySelector("canvas");
    return a ? (a === c ? "CANVAS" : a.tagName) : "keins";
  }
  s.aktiv = aktiv;
  function messen(grund) {
    var vv = window.visualViewport;
    if (!vv) { log("kein_visualViewport"); return; }
    var h = Math.round(window.innerHeight - vv.height - vv.offsetTop);
    s.hoehe = Math.max(0, h);
    log("tastatur_hoehe=" + h + " grund=" + grund + " inner=" + window.innerWidth + "x" + window.innerHeight +
      " vv=" + Math.round(vv.width) + "x" + Math.round(vv.height) + " offsetTop=" + Math.round(vv.offsetTop) +
      " scale=" + vv.scale);
  }
  s.messen = messen;
  if (window.visualViewport) {
    window.visualViewport.addEventListener("resize", function () { messen("vv_resize"); });
    window.visualViewport.addEventListener("scroll", function () { messen("vv_scroll"); });
  }
  s.info = function () {
    var c = document.querySelector("canvas");
    var r = c ? c.getBoundingClientRect() : { left: 0, top: 0, width: 0, height: 0 };
    log("start ua=" + navigator.userAgent + " dpr=" + window.devicePixelRatio + " canvas=" + Math.round(r.left) + "," +
      Math.round(r.top) + "," + Math.round(r.width) + "x" + Math.round(r.height) +
      " standalone=" + (window.navigator.standalone === true || window.matchMedia("(display-mode: standalone)").matches));
    messen("start");
  };
  s.oeffnen = function (typ, x, y, w, h) {
    s.schliessen(true);
    var c = document.querySelector("canvas");
    var r = c.getBoundingClientRect();
    var f = r.width / 390;
    var el = document.createElement(typ === "textarea" ? "textarea" : "input");
    if (typ !== "textarea") { el.type = "text"; }
    el.setAttribute("autocapitalize", "words");
    el.setAttribute("autocorrect", "off");
    el.setAttribute("spellcheck", "false");
    el.setAttribute("autocomplete", "off");
    el.style.cssText = "position:fixed;left:" + (r.left + x * f) + "px;top:" + (r.top + y * f) + "px;width:" +
      (w * f) + "px;height:" + (h * f) + "px;font-size:16px;z-index:10;box-sizing:border-box;";
    el.addEventListener("input", function (e) {
      s.wert = el.value;
      log("eingabe typ=" + typ + " wert=\"" + el.value + "\" len=" + el.value.length + " codepoints=" + cps(el.value) +
        " inputType=" + e.inputType + " data=" + JSON.stringify(e.data));
    });
    el.addEventListener("compositionstart", function () { log("composition_start"); });
    el.addEventListener("compositionend", function (e) { log("composition_ende data=" + JSON.stringify(e.data)); });
    el.addEventListener("paste", function (e) {
      var t = e.clipboardData ? e.clipboardData.getData("text") : "";
      log("einfuegen len=" + t.length);
    });
    el.addEventListener("focus", function () { log("feld_fokus aktiv=" + aktiv()); });
    el.addEventListener("blur", function () {
      log("feld_blur im_dom=" + el.isConnected);
      setTimeout(function () { log("feld_blur_nach_200ms im_dom=" + el.isConnected + " aktiv=" + aktiv()); }, 200);
    });
    document.body.appendChild(el);
    s.feld = el;
    el.focus();
    log("feld_offen typ=" + typ + " autocapitalize=" + el.getAttribute("autocapitalize") + " autocorrect=" +
      el.getAttribute("autocorrect") + " spellcheck=" + el.getAttribute("spellcheck") + " aktiv=" + aktiv());
    messen("nach_oeffnen");
  };
  s.schliessen = function (still) {
    if (!s.feld) { return; }
    var wert = s.feld.value;
    s.feld.remove();
    s.feld = null;
    var c = document.querySelector("canvas");
    c.focus();
    if (!still) { log("feld_geschlossen wert=\"" + wert + "\" aktiv=" + aktiv()); }
  };
  s.feld_da = function () { return !!(s.feld && s.feld.isConnected); };
})();
