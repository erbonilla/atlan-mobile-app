// Athlete dashboard surface — Sidebar, MetricGrid, PaceChart, Schedule, CoachFeedback
const { useState: useState_d } = React;
const I = window.Icons;

function Sidebar({ active = "dashboard", onNav }) {
  const items = [
    { id: "dashboard", icon: "House", label: "Dashboard" },
    { id: "plan", icon: "CalendarCheck", label: "My Plan" },
    { id: "swim", icon: "SwimmingPool", label: "Swim" },
    { id: "openwater", icon: "Waves", label: "Open Water" },
    { id: "tri", icon: "Medal", label: "Triathlon" },
    { id: "metrics", icon: "TrendUp", label: "Metrics" },
  ];
  const lower = [
    { id: "coach", icon: "HeartHalf", label: "My Coach" },
    { id: "settings", icon: "Atom", label: "Protocols" },
  ];
  return (
    <aside className="atl-sidebar">
      <div className="atl-sidebar-brand">
        <img src="../../assets/atlan_logo.png" alt="atlan" />
      </div>
      <div className="atl-sidebar-section">Training</div>
      {items.map((it) => {
        const Ic = I[it.icon];
        return (
          <button key={it.id} className={`atl-sidebar-link ${active === it.id ? "active" : ""}`} onClick={() => onNav && onNav(it.id)}>
            <Ic size={18} /> {it.label}
          </button>
        );
      })}
      <div className="atl-sidebar-section">Engineering</div>
      {lower.map((it) => {
        const Ic = I[it.icon];
        return (
          <button key={it.id} className={`atl-sidebar-link ${active === it.id ? "active" : ""}`} onClick={() => onNav && onNav(it.id)}>
            <Ic size={18} /> {it.label}
          </button>
        );
      })}
      <div className="atl-sidebar-footer">
        <div className="atl-avatar-sm" />
        <div style={{ flex: 1, minWidth: 0 }}>
          <div className="name">M. Rivera</div>
          <div className="sub">70.3 · May block</div>
        </div>
      </div>
    </aside>
  );
}

function MetricGrid() {
  const m = [
    { lbl: "Pace · 100m", val: "2:15", delta: "↓ 8% vs base", up: true },
    { lbl: "Weekly load", val: "42.3", suf: " km", delta: "+ 5% wk", up: true },
    { lbl: "HR avg · Z3", val: "148", suf: " bpm", delta: "Threshold ready", up: true },
    { lbl: "Compliance", val: "94", suf: "%", delta: "8 / 9 sessions", up: true },
  ];
  return (
    <div className="atl-metrics">
      {m.map((x, i) => (
        <div key={i} className="atl-metric">
          <div className="label">{x.lbl}</div>
          <div className="value">{x.val}<span style={{ fontSize: 16, opacity: 0.6 }}>{x.suf}</span></div>
          <div className={`delta ${x.up ? "up" : "alert"}`}>{x.delta}</div>
        </div>
      ))}
    </div>
  );
}

function PaceChart() {
  // 8 weeks of pace data — lower is better.
  // We'll draw a teal line for pace + a dashed coral line for threshold.
  const W = 720, H = 220, P = 32;
  const pace = [147, 144, 141, 139, 138, 136, 134, 135]; // seconds /100m
  const threshold = 138;
  const xs = pace.map((_, i) => P + (i * (W - 2 * P)) / (pace.length - 1));
  const minY = 130, maxY = 150;
  const ys = pace.map((v) => H - P - ((v - minY) / (maxY - minY)) * (H - 2 * P));
  const linePath = xs.map((x, i) => `${i === 0 ? "M" : "L"}${x},${ys[i]}`).join(" ");

  const thY = H - P - ((threshold - minY) / (maxY - minY)) * (H - 2 * P);

  return (
    <div className="atl-panel" aria-label="Pace trend">
      <div className="atl-panel-head">
        <h3>Pace · Last 8 weeks</h3>
        <div className="meta">min/100m · lower is faster</div>
      </div>
      <div className="atl-chart">
        <svg viewBox={`0 0 ${W} ${H}`} preserveAspectRatio="none">
          {/* gridlines */}
          {[0.25, 0.5, 0.75].map((f, i) => (
            <line key={i} x1={P} x2={W - P} y1={P + f * (H - 2 * P)} y2={P + f * (H - 2 * P)}
              stroke="rgba(236,247,248,0.08)" strokeDasharray="2 4" />
          ))}
          {/* axes */}
          <line x1={P} x2={W - P} y1={H - P} y2={H - P} stroke="rgba(236,247,248,0.18)" />
          {/* Threshold (Coral dashed) */}
          <line x1={P} x2={W - P} y1={thY} y2={thY} stroke="#FF6A3D" strokeWidth="2" strokeDasharray="8 4" />
          <text x={W - P - 6} y={thY - 6} fontSize="10" fill="#FF6A3D" textAnchor="end" fontFamily="Roboto Mono">Threshold 2:18</text>
          {/* Area fill under pace */}
          <path d={`${linePath} L${xs[xs.length - 1]},${H - P} L${xs[0]},${H - P} Z`} fill="url(#tealFade)" />
          {/* Pace (Tide Teal solid) */}
          <path d={linePath} fill="none" stroke="#0E8A9A" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" />
          {/* dots + circles for color-blind protocol */}
          {xs.map((x, i) => (
            <circle key={i} cx={x} cy={ys[i]} r="4" fill="#0B2A3C" stroke="#0E8A9A" strokeWidth="2" />
          ))}
          {/* x-axis labels */}
          {xs.map((x, i) => (
            <text key={`l${i}`} x={x} y={H - 10} fontSize="10" fill="rgba(236,247,248,0.55)" textAnchor="middle" fontFamily="Roboto Mono">W{i + 1}</text>
          ))}
          <defs>
            <linearGradient id="tealFade" x1="0" x2="0" y1="0" y2="1">
              <stop offset="0%" stopColor="#0E8A9A" stopOpacity="0.40" />
              <stop offset="100%" stopColor="#0E8A9A" stopOpacity="0" />
            </linearGradient>
          </defs>
        </svg>
      </div>
      <div className="atl-chart-legend">
        <span className="leg"><span className="swatch" style={{ background: "#0E8A9A" }} /> Your pace (solid)</span>
        <span className="leg"><span className="swatch" style={{ background: "transparent", borderTop: "2px dashed #FF6A3D", borderRadius: 0, height: 0 }} /> Threshold (dashed)</span>
      </div>
    </div>
  );
}

function Schedule() {
  const sessions = [
    { d: "09", m: "Mon", state: "done", ttl: "Threshold · 8×200", desc: "On 2:18 — descending sets 1→4 and 5→8.", stats: ["2.0 km", "Z4", "32 min"] },
    { d: "10", m: "Tue", state: "done", ttl: "Bike · Z2 endurance", desc: "Steady aerobic. Hold 145–155 bpm. No surges.", stats: ["48 km", "Z2", "1h 40"] },
    { d: "11", m: "Wed", state: "next", ttl: "Catch drill · 60 min", desc: "Early vertical forearm focus. Sculling, fist drill, 4×100 with check-ins.", stats: ["1.8 km", "Tech", "60 min"] },
    { d: "12", m: "Thu", state: null, ttl: "Run · Tempo 4×6 min", desc: "Tempo intervals on flat. 90s float recovery.", stats: ["7 km", "Z3", "45 min"] },
    { d: "13", m: "Fri", state: "miss", ttl: "Recovery swim", desc: "Aerobic 30 min. You can still log this before midnight.", stats: ["1.2 km", "Z1", "30 min"] },
  ];
  return (
    <div className="atl-panel">
      <div className="atl-panel-head">
        <h3>This week's plan</h3>
        <div className="meta">Block 04 / 12</div>
      </div>
      <div className="atl-tabs">
        <button className="atl-tab active">This week</button>
        <button className="atl-tab">Next week</button>
        <button className="atl-tab">Full block</button>
      </div>
      <div className="atl-schedule">
        {sessions.map((s, i) => (
          <div key={i} className={`atl-session ${s.state || ""}`}>
            <div className="atl-session-day">
              <div className="d">{s.d}</div>
              <div className="m">{s.m}</div>
            </div>
            <div className="atl-session-body">
              <p className="ttl">{s.ttl}</p>
              <p className="desc">{s.desc}</p>
              <div className="stats">
                {s.stats.map((st, j) => <span key={j}>{st}</span>)}
              </div>
            </div>
            {s.state === "done" && <span className="atl-session-status done">Done</span>}
            {s.state === "next" && <span className="atl-session-status next">Next</span>}
            {s.state === "miss" && <span className="atl-session-status miss">Open</span>}
          </div>
        ))}
      </div>
    </div>
  );
}

function CoachFeedback() {
  return (
    <div className="atl-coach">
      <div className="atl-coach-avatar">EB</div>
      <div className="atl-coach-body">
        <div className="from">Edgar · Head Coach · 2 hr ago</div>
        <p className="msg">
          Your swim pace was <span className="data">2:15/100m</span> last week — <span className="data">8% faster</span> than baseline. The data shows you're ready to add threshold work. Wednesday's catch drill is non-negotiable: I'm seeing the pull slip late in sets 6–8.
        </p>
        <div className="sign-off">Let's push.</div>
      </div>
    </div>
  );
}

Object.assign(window, { Sidebar, MetricGrid, PaceChart, Schedule, CoachFeedback });
