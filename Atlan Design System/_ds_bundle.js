/* @ds-bundle: {"format":4,"namespace":"AtlanDesignSystem_aff45a","components":[],"sourceHashes":{"ui_kits/web/App.jsx":"2e8ca8364e26","ui_kits/web/Dashboard.jsx":"7106565d853b","ui_kits/web/Icons.jsx":"24eedd87dd0d","ui_kits/web/Marketing.jsx":"30d3bd15faca"},"inlinedExternals":[],"unexposedExports":[]} */

(() => {

const __ds_ns = (window.AtlanDesignSystem_aff45a = window.AtlanDesignSystem_aff45a || {});

const __ds_scope = {};

(__ds_ns.__errors = __ds_ns.__errors || []);

// ui_kits/web/App.jsx
try { (() => {
// App.jsx — surface switcher between Marketing and Dashboard
const {
  useState: useState_a
} = React;
function App() {
  const [surface, setSurface] = useState_a("marketing");
  const [active, setActive] = useState_a("home");
  const [dashActive, setDashActive] = useState_a("dashboard");
  return /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      position: "fixed",
      bottom: 16,
      right: 16,
      zIndex: 200,
      display: "flex",
      gap: 6,
      padding: 6,
      background: "rgba(11,42,60,0.85)",
      backdropFilter: "blur(12px)",
      WebkitBackdropFilter: "blur(12px)",
      border: "1px solid rgba(14,138,154,0.30)",
      borderRadius: 9999,
      fontFamily: "var(--font-heading)",
      fontSize: 11,
      fontWeight: 700,
      textTransform: "uppercase",
      letterSpacing: "0.08em"
    }
  }, [["marketing", "Marketing"], ["dashboard", "Dashboard"]].map(([id, lbl]) => /*#__PURE__*/React.createElement("button", {
    key: id,
    onClick: () => setSurface(id),
    style: {
      background: surface === id ? "var(--accent)" : "transparent",
      color: surface === id ? "#fff" : "var(--fg-1)",
      border: "none",
      padding: "8px 16px",
      borderRadius: 9999,
      cursor: "pointer",
      fontFamily: "inherit",
      fontSize: "inherit",
      fontWeight: "inherit",
      letterSpacing: "inherit",
      textTransform: "inherit"
    }
  }, lbl))), surface === "marketing" && /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement(Header, {
    active: active,
    onNav: setActive
  }), /*#__PURE__*/React.createElement(Hero, null), /*#__PURE__*/React.createElement(Pillars, null), /*#__PURE__*/React.createElement(Programs, null), /*#__PURE__*/React.createElement(Quote, null), /*#__PURE__*/React.createElement(Footer, null)), surface === "dashboard" && /*#__PURE__*/React.createElement("div", {
    className: "atl-app"
  }, /*#__PURE__*/React.createElement(Sidebar, {
    active: dashActive,
    onNav: setDashActive
  }), /*#__PURE__*/React.createElement("main", {
    className: "atl-main"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-page-head"
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    className: "eyebrow"
  }, "Block 04 \xB7 Threshold build"), /*#__PURE__*/React.createElement("h1", null, "Buenos d\xEDas, Mar\xEDa."), /*#__PURE__*/React.createElement("div", {
    className: "sub"
  }, "Wednesday's catch drill is next. Eight percent faster than last block.")), /*#__PURE__*/React.createElement("button", {
    className: "atl-btn atl-btn-primary"
  }, "Start next session")), /*#__PURE__*/React.createElement(MetricGrid, null), /*#__PURE__*/React.createElement("div", {
    className: "atl-row"
  }, /*#__PURE__*/React.createElement(PaceChart, null), /*#__PURE__*/React.createElement(CoachFeedback, null)), /*#__PURE__*/React.createElement(Schedule, null))));
}
const root = ReactDOM.createRoot(document.getElementById("root"));
root.render(/*#__PURE__*/React.createElement(App, null));
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/web/App.jsx", error: String((e && e.message) || e) }); }

// ui_kits/web/Dashboard.jsx
try { (() => {
// Athlete dashboard surface — Sidebar, MetricGrid, PaceChart, Schedule, CoachFeedback
const {
  useState: useState_d
} = React;
const I = window.Icons;
function Sidebar({
  active = "dashboard",
  onNav
}) {
  const items = [{
    id: "dashboard",
    icon: "House",
    label: "Dashboard"
  }, {
    id: "plan",
    icon: "CalendarCheck",
    label: "My Plan"
  }, {
    id: "swim",
    icon: "SwimmingPool",
    label: "Swim"
  }, {
    id: "openwater",
    icon: "Waves",
    label: "Open Water"
  }, {
    id: "tri",
    icon: "Medal",
    label: "Triathlon"
  }, {
    id: "metrics",
    icon: "TrendUp",
    label: "Metrics"
  }];
  const lower = [{
    id: "coach",
    icon: "HeartHalf",
    label: "My Coach"
  }, {
    id: "settings",
    icon: "Atom",
    label: "Protocols"
  }];
  return /*#__PURE__*/React.createElement("aside", {
    className: "atl-sidebar"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-sidebar-brand"
  }, /*#__PURE__*/React.createElement("img", {
    src: "../../assets/atlan_logo.png",
    alt: "atlan"
  })), /*#__PURE__*/React.createElement("div", {
    className: "atl-sidebar-section"
  }, "Training"), items.map(it => {
    const Ic = I[it.icon];
    return /*#__PURE__*/React.createElement("button", {
      key: it.id,
      className: `atl-sidebar-link ${active === it.id ? "active" : ""}`,
      onClick: () => onNav && onNav(it.id)
    }, /*#__PURE__*/React.createElement(Ic, {
      size: 18
    }), " ", it.label);
  }), /*#__PURE__*/React.createElement("div", {
    className: "atl-sidebar-section"
  }, "Engineering"), lower.map(it => {
    const Ic = I[it.icon];
    return /*#__PURE__*/React.createElement("button", {
      key: it.id,
      className: `atl-sidebar-link ${active === it.id ? "active" : ""}`,
      onClick: () => onNav && onNav(it.id)
    }, /*#__PURE__*/React.createElement(Ic, {
      size: 18
    }), " ", it.label);
  }), /*#__PURE__*/React.createElement("div", {
    className: "atl-sidebar-footer"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-avatar-sm"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "name"
  }, "M. Rivera"), /*#__PURE__*/React.createElement("div", {
    className: "sub"
  }, "70.3 \xB7 May block"))));
}
function MetricGrid() {
  const m = [{
    lbl: "Pace · 100m",
    val: "2:15",
    delta: "↓ 8% vs base",
    up: true
  }, {
    lbl: "Weekly load",
    val: "42.3",
    suf: " km",
    delta: "+ 5% wk",
    up: true
  }, {
    lbl: "HR avg · Z3",
    val: "148",
    suf: " bpm",
    delta: "Threshold ready",
    up: true
  }, {
    lbl: "Compliance",
    val: "94",
    suf: "%",
    delta: "8 / 9 sessions",
    up: true
  }];
  return /*#__PURE__*/React.createElement("div", {
    className: "atl-metrics"
  }, m.map((x, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    className: "atl-metric"
  }, /*#__PURE__*/React.createElement("div", {
    className: "label"
  }, x.lbl), /*#__PURE__*/React.createElement("div", {
    className: "value"
  }, x.val, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 16,
      opacity: 0.6
    }
  }, x.suf)), /*#__PURE__*/React.createElement("div", {
    className: `delta ${x.up ? "up" : "alert"}`
  }, x.delta))));
}
function PaceChart() {
  // 8 weeks of pace data — lower is better.
  // We'll draw a teal line for pace + a dashed coral line for threshold.
  const W = 720,
    H = 220,
    P = 32;
  const pace = [147, 144, 141, 139, 138, 136, 134, 135]; // seconds /100m
  const threshold = 138;
  const xs = pace.map((_, i) => P + i * (W - 2 * P) / (pace.length - 1));
  const minY = 130,
    maxY = 150;
  const ys = pace.map(v => H - P - (v - minY) / (maxY - minY) * (H - 2 * P));
  const linePath = xs.map((x, i) => `${i === 0 ? "M" : "L"}${x},${ys[i]}`).join(" ");
  const thY = H - P - (threshold - minY) / (maxY - minY) * (H - 2 * P);
  return /*#__PURE__*/React.createElement("div", {
    className: "atl-panel",
    "aria-label": "Pace trend"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-panel-head"
  }, /*#__PURE__*/React.createElement("h3", null, "Pace \xB7 Last 8 weeks"), /*#__PURE__*/React.createElement("div", {
    className: "meta"
  }, "min/100m \xB7 lower is faster")), /*#__PURE__*/React.createElement("div", {
    className: "atl-chart"
  }, /*#__PURE__*/React.createElement("svg", {
    viewBox: `0 0 ${W} ${H}`,
    preserveAspectRatio: "none"
  }, [0.25, 0.5, 0.75].map((f, i) => /*#__PURE__*/React.createElement("line", {
    key: i,
    x1: P,
    x2: W - P,
    y1: P + f * (H - 2 * P),
    y2: P + f * (H - 2 * P),
    stroke: "rgba(236,247,248,0.08)",
    strokeDasharray: "2 4"
  })), /*#__PURE__*/React.createElement("line", {
    x1: P,
    x2: W - P,
    y1: H - P,
    y2: H - P,
    stroke: "rgba(236,247,248,0.18)"
  }), /*#__PURE__*/React.createElement("line", {
    x1: P,
    x2: W - P,
    y1: thY,
    y2: thY,
    stroke: "#FF6A3D",
    strokeWidth: "2",
    strokeDasharray: "8 4"
  }), /*#__PURE__*/React.createElement("text", {
    x: W - P - 6,
    y: thY - 6,
    fontSize: "10",
    fill: "#FF6A3D",
    textAnchor: "end",
    fontFamily: "Roboto Mono"
  }, "Threshold 2:18"), /*#__PURE__*/React.createElement("path", {
    d: `${linePath} L${xs[xs.length - 1]},${H - P} L${xs[0]},${H - P} Z`,
    fill: "url(#tealFade)"
  }), /*#__PURE__*/React.createElement("path", {
    d: linePath,
    fill: "none",
    stroke: "#0E8A9A",
    strokeWidth: "2.5",
    strokeLinecap: "round",
    strokeLinejoin: "round"
  }), xs.map((x, i) => /*#__PURE__*/React.createElement("circle", {
    key: i,
    cx: x,
    cy: ys[i],
    r: "4",
    fill: "#0B2A3C",
    stroke: "#0E8A9A",
    strokeWidth: "2"
  })), xs.map((x, i) => /*#__PURE__*/React.createElement("text", {
    key: `l${i}`,
    x: x,
    y: H - 10,
    fontSize: "10",
    fill: "rgba(236,247,248,0.55)",
    textAnchor: "middle",
    fontFamily: "Roboto Mono"
  }, "W", i + 1)), /*#__PURE__*/React.createElement("defs", null, /*#__PURE__*/React.createElement("linearGradient", {
    id: "tealFade",
    x1: "0",
    x2: "0",
    y1: "0",
    y2: "1"
  }, /*#__PURE__*/React.createElement("stop", {
    offset: "0%",
    stopColor: "#0E8A9A",
    stopOpacity: "0.40"
  }), /*#__PURE__*/React.createElement("stop", {
    offset: "100%",
    stopColor: "#0E8A9A",
    stopOpacity: "0"
  }))))), /*#__PURE__*/React.createElement("div", {
    className: "atl-chart-legend"
  }, /*#__PURE__*/React.createElement("span", {
    className: "leg"
  }, /*#__PURE__*/React.createElement("span", {
    className: "swatch",
    style: {
      background: "#0E8A9A"
    }
  }), " Your pace (solid)"), /*#__PURE__*/React.createElement("span", {
    className: "leg"
  }, /*#__PURE__*/React.createElement("span", {
    className: "swatch",
    style: {
      background: "transparent",
      borderTop: "2px dashed #FF6A3D",
      borderRadius: 0,
      height: 0
    }
  }), " Threshold (dashed)")));
}
function Schedule() {
  const sessions = [{
    d: "09",
    m: "Mon",
    state: "done",
    ttl: "Threshold · 8×200",
    desc: "On 2:18 — descending sets 1→4 and 5→8.",
    stats: ["2.0 km", "Z4", "32 min"]
  }, {
    d: "10",
    m: "Tue",
    state: "done",
    ttl: "Bike · Z2 endurance",
    desc: "Steady aerobic. Hold 145–155 bpm. No surges.",
    stats: ["48 km", "Z2", "1h 40"]
  }, {
    d: "11",
    m: "Wed",
    state: "next",
    ttl: "Catch drill · 60 min",
    desc: "Early vertical forearm focus. Sculling, fist drill, 4×100 with check-ins.",
    stats: ["1.8 km", "Tech", "60 min"]
  }, {
    d: "12",
    m: "Thu",
    state: null,
    ttl: "Run · Tempo 4×6 min",
    desc: "Tempo intervals on flat. 90s float recovery.",
    stats: ["7 km", "Z3", "45 min"]
  }, {
    d: "13",
    m: "Fri",
    state: "miss",
    ttl: "Recovery swim",
    desc: "Aerobic 30 min. You can still log this before midnight.",
    stats: ["1.2 km", "Z1", "30 min"]
  }];
  return /*#__PURE__*/React.createElement("div", {
    className: "atl-panel"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-panel-head"
  }, /*#__PURE__*/React.createElement("h3", null, "This week's plan"), /*#__PURE__*/React.createElement("div", {
    className: "meta"
  }, "Block 04 / 12")), /*#__PURE__*/React.createElement("div", {
    className: "atl-tabs"
  }, /*#__PURE__*/React.createElement("button", {
    className: "atl-tab active"
  }, "This week"), /*#__PURE__*/React.createElement("button", {
    className: "atl-tab"
  }, "Next week"), /*#__PURE__*/React.createElement("button", {
    className: "atl-tab"
  }, "Full block")), /*#__PURE__*/React.createElement("div", {
    className: "atl-schedule"
  }, sessions.map((s, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    className: `atl-session ${s.state || ""}`
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-session-day"
  }, /*#__PURE__*/React.createElement("div", {
    className: "d"
  }, s.d), /*#__PURE__*/React.createElement("div", {
    className: "m"
  }, s.m)), /*#__PURE__*/React.createElement("div", {
    className: "atl-session-body"
  }, /*#__PURE__*/React.createElement("p", {
    className: "ttl"
  }, s.ttl), /*#__PURE__*/React.createElement("p", {
    className: "desc"
  }, s.desc), /*#__PURE__*/React.createElement("div", {
    className: "stats"
  }, s.stats.map((st, j) => /*#__PURE__*/React.createElement("span", {
    key: j
  }, st)))), s.state === "done" && /*#__PURE__*/React.createElement("span", {
    className: "atl-session-status done"
  }, "Done"), s.state === "next" && /*#__PURE__*/React.createElement("span", {
    className: "atl-session-status next"
  }, "Next"), s.state === "miss" && /*#__PURE__*/React.createElement("span", {
    className: "atl-session-status miss"
  }, "Open")))));
}
function CoachFeedback() {
  return /*#__PURE__*/React.createElement("div", {
    className: "atl-coach"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-coach-avatar"
  }, "EB"), /*#__PURE__*/React.createElement("div", {
    className: "atl-coach-body"
  }, /*#__PURE__*/React.createElement("div", {
    className: "from"
  }, "Edgar \xB7 Head Coach \xB7 2 hr ago"), /*#__PURE__*/React.createElement("p", {
    className: "msg"
  }, "Your swim pace was ", /*#__PURE__*/React.createElement("span", {
    className: "data"
  }, "2:15/100m"), " last week \u2014 ", /*#__PURE__*/React.createElement("span", {
    className: "data"
  }, "8% faster"), " than baseline. The data shows you're ready to add threshold work. Wednesday's catch drill is non-negotiable: I'm seeing the pull slip late in sets 6\u20138."), /*#__PURE__*/React.createElement("div", {
    className: "sign-off"
  }, "Let's push.")));
}
Object.assign(window, {
  Sidebar,
  MetricGrid,
  PaceChart,
  Schedule,
  CoachFeedback
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/web/Dashboard.jsx", error: String((e && e.message) || e) }); }

// ui_kits/web/Icons.jsx
try { (() => {
// Phosphor-style icons (recreations) — inline SVG so the kit is self-contained.
// Names + paths follow Phosphor regular weight conventions.

const ic = (paths, viewBox = "0 0 256 256") => ({
  size = 24,
  color = "currentColor",
  weight = "regular",
  style
}) => {
  const strokeProps = weight === "bold" ? {
    strokeWidth: 24
  } : {
    strokeWidth: 16
  };
  return /*#__PURE__*/React.createElement("svg", {
    width: size,
    height: size,
    viewBox: viewBox,
    fill: color,
    style: style,
    "aria-hidden": "true"
  }, paths);
};

// All paths are simplified Phosphor recreations
const Flask = ic(/*#__PURE__*/React.createElement("path", {
  d: "M168,80V40a8,8,0,0,0-8-8H96a8,8,0,0,0-8,8V80a32,32,0,0,0-16,27.7v92.6A23.7,23.7,0,0,0,95.7,224h64.6a23.7,23.7,0,0,0,23.7-23.7V107.7A32,32,0,0,0,168,80Zm-64-32h48V80H104Zm64,152.3a7.71,7.71,0,0,1-7.7,7.7H95.7a7.71,7.71,0,0,1-7.7-7.7V184h80Zm0-32H88V128h80Zm0-32H88V107.7A16,16,0,0,1,104,96h48a16,16,0,0,1,16,11.7Z"
}));
const CalendarCheck = ic(/*#__PURE__*/React.createElement("path", {
  d: "M208,32H184V24a8,8,0,0,0-16,0v8H88V24a8,8,0,0,0-16,0v8H48A16,16,0,0,0,32,48V208a16,16,0,0,0,16,16H208a16,16,0,0,0,16-16V48A16,16,0,0,0,208,32Zm0,176H48V96H208ZM48,80V48H208V80Zm125.66,53.66-48,48a8,8,0,0,1-11.32,0l-24-24a8,8,0,0,1,11.32-11.32L120,164.69l42.34-42.35a8,8,0,0,1,11.32,11.32Z"
}));
const Mountains = ic(/*#__PURE__*/React.createElement("path", {
  d: "M243.42,180.41l-58-93.18a16,16,0,0,0-27.18,0l-19.94,32-2-3.21a16,16,0,0,0-27.18,0l-12.6,20.2a8,8,0,1,0,13.58,8.46l12.6-20.21,3,4.74a8,8,0,0,0,13.58.42l26.13-42L226.6,189l-66.42-.65a8,8,0,0,0-.16,16l66.92.65A16,16,0,0,0,243.42,180.41ZM166.7,189.84,107.6,95a16,16,0,0,0-27.18,0L12.7,210.83A16,16,0,0,0,26.62,234.83l134.16,1.3A16,16,0,0,0,174.52,212L94,82.81l66.18,106.17Z"
}));
const HeartHalf = ic(/*#__PURE__*/React.createElement("path", {
  d: "M178,32c-20.65,0-38.73,8.88-50,23.89C116.73,40.88,98.65,32,78,32A62.07,62.07,0,0,0,16,94c0,70,103.79,126.66,108.21,129a8,8,0,0,0,7.58,0C136.21,220.66,240,164,240,94A62.07,62.07,0,0,0,178,32ZM128,206.8V48.05c10.46,0,20.39,4.16,28.13,11.78a45.93,45.93,0,0,1,11.13,18.27,8,8,0,0,0,15.16-5.18A61.93,61.93,0,0,0,162,40.62,46,46,0,0,1,178,48a46.06,46.06,0,0,1,46,46c0,53.81-78.4,102.27-96,112.8Z"
}));
const Waves = ic(/*#__PURE__*/React.createElement("path", {
  d: "M128,80a8,8,0,0,1,8-8h0a40,40,0,0,1,40,40v8a8,8,0,0,1-16,0v-8a24,24,0,0,0-24-24h0A8,8,0,0,1,128,80Zm91.07,109.36c-13.7,0-21.21-8.4-28.47-16.51-7.92-8.85-15.4-17.21-29.6-17.21s-21.68,8.36-29.6,17.21c-7.26,8.11-14.77,16.51-28.47,16.51S111.72,181,104.46,172.85c-7.92-8.85-15.4-17.21-29.6-17.21s-21.69,8.36-29.61,17.21C38,181,30.48,189.36,16.79,189.36a8,8,0,0,0,0,16c13.7,0,21.21-8.4,28.47-16.51,7.92-8.85,15.4-17.21,29.6-17.21s21.68,8.36,29.6,17.21c7.26,8.11,14.77,16.51,28.47,16.51s21.21-8.4,28.47-16.51c7.92-8.85,15.4-17.21,29.6-17.21s21.68,8.36,29.6,17.21c7.26,8.11,14.78,16.51,28.47,16.51a8,8,0,0,0,0-16ZM21.06,121.69C25.21,123.43,30,124,32,124a8,8,0,0,0,0-16c-1.36-.13-5-1.18-6.2-1.94a8.21,8.21,0,0,0-11.06,3.06A8,8,0,0,0,21.06,121.69ZM48,80c1.51,0,5.13.42,5.78.71a8.16,8.16,0,0,0,9.83-4.93,8,8,0,0,0-5.21-10A33.6,33.6,0,0,0,48,64a8,8,0,0,0,0,16Z"
}));
const SwimmingPool = ic(/*#__PURE__*/React.createElement("path", {
  d: "M243.16,84.42l-32-15A12,12,0,0,0,200,69V60a12,12,0,0,0-24,0v9H80V60a12,12,0,1,0-24,0v9.07a11.86,11.86,0,0,0-11.16.39l-32,15A12,12,0,1,0,23.16,106l24.82-11.64a12,12,0,0,0,8,0L80,105.36V128a64,64,0,0,0,128,0V105.36l23.16-10.86a12,12,0,0,0,8,0l24.82,11.64A12,12,0,0,0,243.16,84.42ZM144,128a16,16,0,1,1,16-16A16,16,0,0,1,144,128Zm-32-32a16,16,0,1,1-16,16A16,16,0,0,1,112,96Z"
}));
const PersonRun = ic(/*#__PURE__*/React.createElement("path", {
  d: "M168,40A20,20,0,1,1,148,20,20,20,0,0,1,168,40Zm56.51,103.93-31.69-15.84-15.59-31.18A39.86,39.86,0,0,0,141.42,74.6L99.13,86.68A24.06,24.06,0,0,0,84,103.34l-7.36,29.43A8,8,0,1,0,92.16,136.63l7.36-29.43A8,8,0,0,1,104.55,101.7L122,96.71l-19.34,55.07A24,24,0,0,0,107,179.84L141.06,222a8,8,0,0,0,12.34-10.27L121,170.32l28-14L155,176a32,32,0,0,0,30.36,21.91h.06l36-.07a8,8,0,1,0,0-16h-.06l-36,.07a16,16,0,0,1-15.21-11l-7.69-23.07L155,128.81l5,9.94a8,8,0,0,0,3.58,3.58l32,16a8,8,0,1,0,7.16-14.31Z"
}));
const Bicycle = ic(/*#__PURE__*/React.createElement("path", {
  d: "M208,104a39.79,39.79,0,0,0-12.36,2L165.69,52.31A16,16,0,0,0,151.69,32H134a8,8,0,0,0,0,16h17.69L172,80H100A40,40,0,1,0,84,128h64.39l-9.18,16H100a8,8,0,0,0-6.91,4l-7.27,12.59A40.07,40.07,0,1,0,99.93,168h39.81a16,16,0,0,0,13.84-8l25.66-44a40,40,0,1,0,28.76,68A8,8,0,0,0,202.82,170,24,24,0,1,1,208,128a8,8,0,0,0,0-16Zm-104,8H68.39l25.95-45A23.93,23.93,0,0,1,107.69,112ZM82.93,142A40.08,40.08,0,0,0,80.06,168H64A8,8,0,0,1,57.07,156.06ZM48,184a23.94,23.94,0,0,1,2.61-10.84L65.07,196a8,8,0,0,0,9.65,3.46L80,196.92A24,24,0,1,1,48,184Z"
}));
const Medal = ic(/*#__PURE__*/React.createElement("path", {
  d: "M232,72a32,32,0,0,1-58.83,17.56l-23,33.91a78.84,78.84,0,1,1-44.37,0L66.83,89.56A32,32,0,0,1,8,72a8,8,0,0,1,16,0,16,16,0,1,0,32,0,8,8,0,0,1,8-8,7.94,7.94,0,0,1,6.62,3.5l30.18,44.45A78.6,78.6,0,0,1,128,104a78.6,78.6,0,0,1,27.2,7.95l30.18-44.45a8,8,0,0,1,13.24,0A16,16,0,1,0,232,72,8,8,0,0,1,232,72Zm-40,112a64,64,0,1,1-64-64A64.07,64.07,0,0,1,192,184Zm-22.74-7.6a8,8,0,0,0-4.53-13.66l-15.4-2.23-6.89-13.95a8,8,0,0,0-14.35,0L121.2,160.51l-15.4,2.23a8,8,0,0,0-4.42,13.66l11.14,10.86-2.63,15.34a8,8,0,0,0,11.6,8.43L135,203.78l13.78,7.24a8,8,0,0,0,3.71.92,8,8,0,0,0,7.9-9.35L157.74,187.27Z"
}));
const Timer = ic(/*#__PURE__*/React.createElement("path", {
  d: "M128,72a64,64,0,1,0,64,64A64.07,64.07,0,0,0,128,72Zm0,112a48,48,0,1,1,48-48A48.05,48.05,0,0,1,128,184Zm.49-104a56,56,0,1,1-56,56A55.85,55.85,0,0,1,128.49,80Zm71.92-13.66a96.14,96.14,0,0,0-23.83-21.21l5.16-5.16a8,8,0,0,0-11.32-11.31l-5.6,5.59A95.86,95.86,0,0,0,128,32H120V16h16a8,8,0,0,1,0,16Zm-2.59,77.6,5.59-5.59a8,8,0,0,1,11.31,11.31L209.55,109.66ZM136,128a8,8,0,0,1-8,8H88a8,8,0,0,1,0-16h32V96a8,8,0,0,1,16,0Z"
}));
const Heartbeat = ic(/*#__PURE__*/React.createElement("path", {
  d: "M178,40c-20.65,0-38.73,8.88-50,23.89C116.73,48.88,98.65,40,78,40a62.07,62.07,0,0,0-62,62c0,70,103.79,126.66,108.21,129a8,8,0,0,0,7.58,0C136.21,228.66,240,172,240,102A62.07,62.07,0,0,0,178,40ZM128,214.8C109.74,204.16,32,155.69,32,102A46.06,46.06,0,0,1,78,56c19.45,0,35.78,10.36,42.6,27a8,8,0,0,0,14.8,0c6.82-16.67,23.15-27,42.6-27a46.06,46.06,0,0,1,46,46C224,155.61,146.24,204.15,128,214.8ZM176,120a8,8,0,0,1-8,8H140.94l-18.41,27.62a8,8,0,0,1-13.49-.55L91.61,120H88a8,8,0,0,1,0-16h8a8,8,0,0,1,7.16,4.42L116,134.31l17.34-26a8,8,0,0,1,6.66-3.56h28A8,8,0,0,1,176,120Z"
}));
const TrendUp = ic(/*#__PURE__*/React.createElement("path", {
  d: "M232,56v64a8,8,0,0,1-16,0V75.31L165.66,125.66a8,8,0,0,1-11.32,0L120,91.31l-50.34,50.35a8,8,0,0,1-11.32-11.32l56-56a8,8,0,0,1,11.32,0L160,108.69,204.69,64H160a8,8,0,0,1,0-16h64A8,8,0,0,1,232,56ZM216,200H40V72a8,8,0,0,0-16,0V200a16,16,0,0,0,16,16H216a8,8,0,0,0,0-16Z"
}));
const House = ic(/*#__PURE__*/React.createElement("path", {
  d: "M218.83,103.77l-80-75.48a1.14,1.14,0,0,1-.11-.11,16,16,0,0,0-21.53,0l-.11.11L37.17,103.77A16,16,0,0,0,32,115.55V208a16,16,0,0,0,16,16H96a16,16,0,0,0,16-16V160h32v48a16,16,0,0,0,16,16h48a16,16,0,0,0,16-16V115.55A16,16,0,0,0,218.83,103.77ZM208,208H160V160a16,16,0,0,0-16-16H112a16,16,0,0,0-16,16v48H48V115.55l.11-.1L128,40l79.9,75.43.11.1Z"
}));
const List = ic(/*#__PURE__*/React.createElement("path", {
  d: "M224,128a8,8,0,0,1-8,8H40a8,8,0,0,1,0-16H216A8,8,0,0,1,224,128ZM40,72H216a8,8,0,0,0,0-16H40a8,8,0,0,0,0,16ZM216,184H40a8,8,0,0,0,0,16H216a8,8,0,0,0,0-16Z"
}));
const X = ic(/*#__PURE__*/React.createElement("path", {
  d: "M205.66,194.34a8,8,0,0,1-11.32,11.32L128,139.31,61.66,205.66a8,8,0,0,1-11.32-11.32L116.69,128,50.34,61.66A8,8,0,0,1,61.66,50.34L128,116.69l66.34-66.35a8,8,0,0,1,11.32,11.32L139.31,128Z"
}));
const Sun = ic(/*#__PURE__*/React.createElement("path", {
  d: "M120,40V16a8,8,0,0,1,16,0V40a8,8,0,0,1-16,0Zm72,88a64,64,0,1,1-64-64A64.07,64.07,0,0,1,192,128Zm-16,0a48,48,0,1,0-48,48A48.05,48.05,0,0,0,176,128Zm-93.66-50.34a8,8,0,0,0,11.32-11.32l-16-16a8,8,0,0,0-11.32,11.32Zm0,116.68-16,16a8,8,0,0,0,11.32,11.32l16-16a8,8,0,0,0-11.32-11.32ZM192,72a8,8,0,0,0,5.66-2.34l16-16a8,8,0,0,0-11.32-11.32l-16,16A8,8,0,0,0,192,72Zm5.66,114.34a8,8,0,0,0-11.32,11.32l16,16a8,8,0,0,0,11.32-11.32ZM40,128a8,8,0,0,0-8-8H8a8,8,0,0,0,0,16H32A8,8,0,0,0,40,128Zm88,88a8,8,0,0,0-8,8v24a8,8,0,0,0,16,0V224A8,8,0,0,0,128,216Zm112-96H216a8,8,0,0,0,0,16h24a8,8,0,0,0,0-16Z"
}));
const Moon = ic(/*#__PURE__*/React.createElement("path", {
  d: "M233.54,142.23a8,8,0,0,0-8-2,88.08,88.08,0,0,1-109.8-109.8,8,8,0,0,0-10-10,104.84,104.84,0,0,0-52.91,37A104,104,0,0,0,136,224a103.09,103.09,0,0,0,62.52-20.88,104.84,104.84,0,0,0,37-52.91A8,8,0,0,0,233.54,142.23Z"
}));
const Globe = ic(/*#__PURE__*/React.createElement("path", {
  d: "M128,24A104,104,0,1,0,232,128,104.12,104.12,0,0,0,128,24Zm88,104a87.61,87.61,0,0,1-3.33,24H174.16a157.44,157.44,0,0,0,0-48h38.51A87.61,87.61,0,0,1,216,128ZM102,168h52a115.11,115.11,0,0,1-26,45A115.27,115.27,0,0,1,102,168Zm-3.9-16a140.84,140.84,0,0,1,0-48h59.88a140.84,140.84,0,0,1,0,48ZM40,128a87.61,87.61,0,0,1,3.33-24H81.84a157.44,157.44,0,0,0,0,48H43.33A87.61,87.61,0,0,1,40,128ZM154,88H102a115.11,115.11,0,0,1,26-45A115.27,115.27,0,0,1,154,88Zm52.33,0H170.71a135.28,135.28,0,0,0-22.3-45.6A88.29,88.29,0,0,1,206.37,88ZM107.59,42.4A135.28,135.28,0,0,0,85.29,88H49.63A88.29,88.29,0,0,1,107.59,42.4ZM49.63,168H85.29a135.28,135.28,0,0,0,22.3,45.6A88.29,88.29,0,0,1,49.63,168Zm98.78,45.6a135.28,135.28,0,0,0,22.3-45.6h35.66A88.29,88.29,0,0,1,148.41,213.6Z"
}));
const ArrowRight = ic(/*#__PURE__*/React.createElement("path", {
  d: "M221.66,133.66l-72,72a8,8,0,0,1-11.32-11.32L196.69,136H40a8,8,0,0,1,0-16H196.69L138.34,61.66a8,8,0,0,1,11.32-11.32l72,72A8,8,0,0,1,221.66,133.66Z"
}));
const Play = ic(/*#__PURE__*/React.createElement("path", {
  d: "M232.4,114.49,88.32,26.35a16,16,0,0,0-16.2-.3A15.86,15.86,0,0,0,64,39.87V216.13A15.94,15.94,0,0,0,80,232a16.07,16.07,0,0,0,8.36-2.35L232.4,141.51a15.81,15.81,0,0,0,0-27ZM80,215.94V40l143.83,88Z"
}));
const CheckCircle = ic(/*#__PURE__*/React.createElement("path", {
  d: "M173.66,98.34a8,8,0,0,1,0,11.32l-56,56a8,8,0,0,1-11.32,0l-24-24a8,8,0,0,1,11.32-11.32L112,148.69l50.34-50.35A8,8,0,0,1,173.66,98.34ZM232,128A104,104,0,1,1,128,24,104.11,104.11,0,0,1,232,128Z"
}));
const ChartLine = ic(/*#__PURE__*/React.createElement("path", {
  d: "M232,208a8,8,0,0,1-8,8H32a8,8,0,0,1-8-8V48a8,8,0,0,1,16,0V172.51l49.94-43a8,8,0,0,1,10.61.21l21.71,21.71L138.34,128A8,8,0,0,1,144,125.66l40,2.34a8,8,0,0,1,7.66,6.55l1.45,7.84,28-28A8,8,0,0,1,232,120Z"
}));
const Path = ic(/*#__PURE__*/React.createElement("path", {
  d: "M229.66,213.66l-21,21a8,8,0,0,1-11.32-11.32L210.69,210H120a48,48,0,0,1,0-96h16a32,32,0,0,0,0-64H48.6L62.34,33.66A8,8,0,0,1,51,22.34l-21,21a8,8,0,0,1,0,11.32l21,21a8,8,0,0,1,11.32-11.32L48.6,52H136a48,48,0,0,1,0,96H120a32,32,0,0,0,0,64h90.69l-13.65-13.66a8,8,0,1,1,11.32-11.32l21,21A8,8,0,0,1,229.66,213.66Z"
}));
const Atom = ic(/*#__PURE__*/React.createElement("g", {
  fill: "none",
  stroke: "currentColor",
  strokeWidth: "16",
  strokeLinecap: "round"
}, /*#__PURE__*/React.createElement("circle", {
  cx: "128",
  cy: "128",
  r: "24",
  fill: "currentColor",
  stroke: "none"
}), /*#__PURE__*/React.createElement("ellipse", {
  cx: "128",
  cy: "128",
  rx: "100",
  ry: "40"
}), /*#__PURE__*/React.createElement("ellipse", {
  cx: "128",
  cy: "128",
  rx: "100",
  ry: "40",
  transform: "rotate(60 128 128)"
}), /*#__PURE__*/React.createElement("ellipse", {
  cx: "128",
  cy: "128",
  rx: "100",
  ry: "40",
  transform: "rotate(-60 128 128)"
})));
window.Icons = {
  Flask,
  CalendarCheck,
  Mountains,
  HeartHalf,
  Waves,
  SwimmingPool,
  PersonRun,
  Bicycle,
  Medal,
  Timer,
  Heartbeat,
  TrendUp,
  ChartLine,
  Path,
  House,
  List,
  X,
  Sun,
  Moon,
  Globe,
  ArrowRight,
  Play,
  CheckCircle,
  Atom
};
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/web/Icons.jsx", error: String((e && e.message) || e) }); }

// ui_kits/web/Marketing.jsx
try { (() => {
// Marketing surface — Header, Hero, Pillars, Programs, Quote, Footer
const {
  useState
} = React;
const {
  ArrowRight,
  Globe,
  Sun,
  Moon,
  Play,
  Flask,
  CalendarCheck,
  Mountains,
  HeartHalf,
  Waves,
  SwimmingPool,
  Medal,
  CheckCircle,
  Timer,
  Heartbeat,
  TrendUp
} = window.Icons;
function Header({
  active = "home",
  onNav
}) {
  const links = [{
    id: "home",
    label: "Home"
  }, {
    id: "programs",
    label: "Programs"
  }, {
    id: "method",
    label: "The Method"
  }, {
    id: "coaches",
    label: "Coaches"
  }, {
    id: "about",
    label: "About"
  }];
  return /*#__PURE__*/React.createElement("header", {
    className: "atl-header"
  }, /*#__PURE__*/React.createElement("nav", {
    className: "atl-nav"
  }, /*#__PURE__*/React.createElement("a", {
    className: "atl-logo",
    href: "#",
    onClick: e => {
      e.preventDefault();
      onNav && onNav("home");
    }
  }, /*#__PURE__*/React.createElement("img", {
    src: "../../assets/atlan_logo.png",
    alt: "atlan"
  })), /*#__PURE__*/React.createElement("ul", {
    className: "atl-nav-links"
  }, links.map(l => /*#__PURE__*/React.createElement("li", {
    key: l.id
  }, /*#__PURE__*/React.createElement("button", {
    className: `atl-nav-link ${active === l.id ? "active" : ""}`,
    onClick: () => onNav && onNav(l.id)
  }, l.label)))), /*#__PURE__*/React.createElement("div", {
    className: "atl-nav-actions"
  }, /*#__PURE__*/React.createElement("button", {
    className: "atl-iconbtn",
    "aria-label": "Language"
  }, /*#__PURE__*/React.createElement(Globe, {
    size: 20
  })), /*#__PURE__*/React.createElement("button", {
    className: "atl-iconbtn",
    "aria-label": "Theme"
  }, /*#__PURE__*/React.createElement(Sun, {
    size: 20
  })), /*#__PURE__*/React.createElement("button", {
    className: "atl-btn atl-btn-primary atl-btn-sm"
  }, "Get Started ", /*#__PURE__*/React.createElement(ArrowRight, {
    size: 16
  })))));
}
function Hero() {
  return /*#__PURE__*/React.createElement("section", {
    className: "atl-hero"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-hero-inner"
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    className: "atl-eyebrow"
  }, "Science-engineered coaching"), /*#__PURE__*/React.createElement("h1", {
    className: "atl-display"
  }, "Built for the", /*#__PURE__*/React.createElement("br", null), /*#__PURE__*/React.createElement("span", {
    className: "accent"
  }, "long swim.")), /*#__PURE__*/React.createElement("p", {
    className: "atl-lede"
  }, "Plans engineered from biomechanics, not folklore \u2014 for real-world athletes with careers, families, and finish lines. We measure. You move."), /*#__PURE__*/React.createElement("div", {
    className: "atl-hero-cta"
  }, /*#__PURE__*/React.createElement("button", {
    className: "atl-btn atl-btn-primary"
  }, "Get started today ", /*#__PURE__*/React.createElement(ArrowRight, {
    size: 16
  })), /*#__PURE__*/React.createElement("button", {
    className: "atl-btn atl-btn-outline"
  }, /*#__PURE__*/React.createElement(Play, {
    size: 14
  }), " Watch the method")), /*#__PURE__*/React.createElement("div", {
    className: "atl-hero-meta"
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("strong", null, "340+"), "athletes coached"), /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("strong", null, "12"), "Ironman finishers '25"), /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("strong", null, "8%"), "avg pace improvement"))), /*#__PURE__*/React.createElement("div", {
    className: "atl-hero-visual",
    "aria-hidden": "true"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-hero-floater atl-floater-1"
  }, /*#__PURE__*/React.createElement("div", {
    className: "lbl"
  }, "Pace \xB7 this week"), /*#__PURE__*/React.createElement("div", {
    className: "num"
  }, "2:15", /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 14,
      opacity: 0.7
    }
  }, "/100m")), /*#__PURE__*/React.createElement("div", {
    className: "sub"
  }, "\u2193 8% vs baseline")), /*#__PURE__*/React.createElement("div", {
    className: "atl-hero-floater atl-floater-2"
  }, /*#__PURE__*/React.createElement("div", {
    className: "lbl"
  }, "Heart rate \xB7 Z3"), /*#__PURE__*/React.createElement("div", {
    className: "num"
  }, "148", /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 14,
      opacity: 0.7
    }
  }, " bpm")), /*#__PURE__*/React.createElement("div", {
    className: "sub",
    style: {
      color: "var(--accent-2)"
    }
  }, "Threshold ready")))));
}
function Pillars() {
  const items = [{
    icon: Flask,
    title: "Scientific Integrity",
    body: "We don't guess; we measure. Every protocol is backed by biomechanical proof."
  }, {
    icon: CalendarCheck,
    title: "Structured Discipline",
    body: "Consistency outperforms intensity. Plans that respect your career and life."
  }, {
    icon: Mountains,
    title: "Resilience",
    body: "Cultivate the capacity to endure, adapt, and overcome — for seasons, not weeks."
  }, {
    icon: HeartHalf,
    title: "Athlete-Centric",
    body: "The plan fits you — your physiology, your context, your goals. Never the other way."
  }];
  return /*#__PURE__*/React.createElement("section", {
    className: "atl-section"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-section-header"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-eyebrow"
  }, "Four pillars"), /*#__PURE__*/React.createElement("h2", null, "How we engineer the complete endurance athlete"), /*#__PURE__*/React.createElement("p", null, "The Sage gives you the map; the Hero gives you the push. Every Atlan program is built on four non-negotiable principles.")), /*#__PURE__*/React.createElement("div", {
    className: "atl-pillars"
  }, items.map((p, i) => {
    const Icon = p.icon;
    return /*#__PURE__*/React.createElement("div", {
      className: "atl-pillar",
      key: i
    }, /*#__PURE__*/React.createElement("div", {
      className: "atl-pillar-icon"
    }, /*#__PURE__*/React.createElement(Icon, {
      size: 28
    })), /*#__PURE__*/React.createElement("h3", null, p.title), /*#__PURE__*/React.createElement("p", null, p.body));
  })));
}
function Programs() {
  const items = [{
    tag: "Most popular",
    title: "Pool Masters",
    desc: "Stroke technique + threshold work for adult swimmers. 3–5 sessions/wk.",
    img: "swim",
    meta: [["Timer", "3–5 hr/wk"], ["TrendUp", "12 wk block"]]
  }, {
    tag: "Open Water",
    title: "Coastal Endurance",
    desc: "Sighting, navigation, drafting. From 1 km swims to 10 km crossings.",
    img: "openwater",
    meta: [["Timer", "4–7 hr/wk"], ["TrendUp", "16 wk block"]]
  }, {
    tag: "Triathlon",
    title: "70.3 Engineered",
    desc: "Full-spectrum 70.3 build — swim, bike, run, transition, race-week prep.",
    img: "tri",
    meta: [["Timer", "8–12 hr/wk"], ["TrendUp", "20 wk block"]]
  }];
  return /*#__PURE__*/React.createElement("section", {
    className: "atl-section",
    style: {
      paddingTop: 32
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-section-header"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-eyebrow"
  }, "Programs"), /*#__PURE__*/React.createElement("h2", null, "Pick your discipline. We engineer the rest."), /*#__PURE__*/React.createElement("p", null, "From your first 1 km swim to your tenth Ironman, every plan is custom-built and continuously calibrated.")), /*#__PURE__*/React.createElement("div", {
    className: "atl-programs"
  }, items.map((p, i) => /*#__PURE__*/React.createElement("article", {
    className: "atl-program",
    key: i
  }, /*#__PURE__*/React.createElement("div", {
    className: `atl-program-img ${p.img}`
  }), /*#__PURE__*/React.createElement("div", {
    className: "atl-program-body"
  }, /*#__PURE__*/React.createElement("span", {
    className: "atl-program-tag"
  }, p.tag), /*#__PURE__*/React.createElement("h3", null, p.title), /*#__PURE__*/React.createElement("p", null, p.desc), /*#__PURE__*/React.createElement("div", {
    className: "atl-program-meta"
  }, p.meta.map(([ic, txt], j) => {
    const I = window.Icons[ic];
    return /*#__PURE__*/React.createElement("span", {
      key: j
    }, /*#__PURE__*/React.createElement(I, {
      size: 14
    }), " ", txt);
  })))))));
}
function Quote() {
  return /*#__PURE__*/React.createElement("section", {
    className: "atl-section",
    style: {
      paddingTop: 32
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-quote"
  }, /*#__PURE__*/React.createElement("p", {
    className: "atl-quote-text"
  }, /*#__PURE__*/React.createElement("span", {
    className: "mark"
  }, "\""), "I'd been stuck at the same 5k swim time for two years. Atlan caught a catch-phase drop in week three and rebuilt my pull. Eight percent faster by the next test set.", /*#__PURE__*/React.createElement("span", {
    className: "mark"
  }, "\"")), /*#__PURE__*/React.createElement("div", {
    className: "atl-quote-attr"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-quote-avatar"
  }), /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    className: "name"
  }, "Mar\xEDa R."), /*#__PURE__*/React.createElement("div", {
    className: "role"
  }, "Age-group triathlete \xB7 Ironman 70.3 Cozumel")))));
}
function Footer() {
  return /*#__PURE__*/React.createElement("footer", {
    className: "atl-footer"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-footer-inner"
  }, /*#__PURE__*/React.createElement("div", {
    className: "atl-footer-brand"
  }, /*#__PURE__*/React.createElement("img", {
    src: "../../assets/atlan_logo.png",
    alt: "atlan"
  }), /*#__PURE__*/React.createElement("p", null, "Science-engineered coaching, born from the ocean. Built for athletes with finish lines and full lives.")), /*#__PURE__*/React.createElement("div", {
    className: "atl-footer-col"
  }, /*#__PURE__*/React.createElement("h4", null, "Programs"), /*#__PURE__*/React.createElement("ul", null, /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "Pool Masters")), /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "Open Water")), /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "Triathlon")), /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "Juniors")))), /*#__PURE__*/React.createElement("div", {
    className: "atl-footer-col"
  }, /*#__PURE__*/React.createElement("h4", null, "Company"), /*#__PURE__*/React.createElement("ul", null, /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "The Method")), /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "Coaches")), /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "Stories")), /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "Contact")))), /*#__PURE__*/React.createElement("div", {
    className: "atl-footer-col"
  }, /*#__PURE__*/React.createElement("h4", null, "Athletes"), /*#__PURE__*/React.createElement("ul", null, /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "Log in")), /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "Join the Squad")), /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "Resources")), /*#__PURE__*/React.createElement("li", null, /*#__PURE__*/React.createElement("a", {
    href: "#"
  }, "FAQ"))))), /*#__PURE__*/React.createElement("div", {
    className: "atl-footer-bottom"
  }, /*#__PURE__*/React.createElement("div", null, "\xA9 2026 Atlan Performance \xB7 Costa Rica"), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: "var(--font-heading)",
      fontWeight: 700,
      letterSpacing: "0.08em",
      textTransform: "uppercase",
      color: "var(--accent-2)"
    }
  }, "Relentless forward motion.")));
}
Object.assign(window, {
  Header,
  Hero,
  Pillars,
  Programs,
  Quote,
  Footer
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/web/Marketing.jsx", error: String((e && e.message) || e) }); }

})();
