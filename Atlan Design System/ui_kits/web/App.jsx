// App.jsx — surface switcher between Marketing and Dashboard
const { useState: useState_a } = React;

function App() {
  const [surface, setSurface] = useState_a("marketing");
  const [active, setActive] = useState_a("home");
  const [dashActive, setDashActive] = useState_a("dashboard");

  return (
    <div>
      {/* Surface switcher — sits above content (not a real Atlan component, just for the kit) */}
      <div style={{
        position: "fixed", bottom: 16, right: 16, zIndex: 200,
        display: "flex", gap: 6, padding: 6,
        background: "rgba(11,42,60,0.85)", backdropFilter: "blur(12px)", WebkitBackdropFilter: "blur(12px)",
        border: "1px solid rgba(14,138,154,0.30)", borderRadius: 9999,
        fontFamily: "var(--font-heading)", fontSize: 11, fontWeight: 700,
        textTransform: "uppercase", letterSpacing: "0.08em",
      }}>
        {[["marketing", "Marketing"], ["dashboard", "Dashboard"]].map(([id, lbl]) => (
          <button key={id} onClick={() => setSurface(id)} style={{
            background: surface === id ? "var(--accent)" : "transparent",
            color: surface === id ? "#fff" : "var(--fg-1)",
            border: "none", padding: "8px 16px", borderRadius: 9999, cursor: "pointer",
            fontFamily: "inherit", fontSize: "inherit", fontWeight: "inherit",
            letterSpacing: "inherit", textTransform: "inherit",
          }}>{lbl}</button>
        ))}
      </div>

      {surface === "marketing" && (
        <div>
          <Header active={active} onNav={setActive} />
          <Hero />
          <Pillars />
          <Programs />
          <Quote />
          <Footer />
        </div>
      )}

      {surface === "dashboard" && (
        <div className="atl-app">
          <Sidebar active={dashActive} onNav={setDashActive} />
          <main className="atl-main">
            <div className="atl-page-head">
              <div>
                <div className="eyebrow">Block 04 · Threshold build</div>
                <h1>Buenos días, María.</h1>
                <div className="sub">Wednesday's catch drill is next. Eight percent faster than last block.</div>
              </div>
              <button className="atl-btn atl-btn-primary">Start next session</button>
            </div>
            <MetricGrid />
            <div className="atl-row">
              <PaceChart />
              <CoachFeedback />
            </div>
            <Schedule />
          </main>
        </div>
      )}
    </div>
  );
}

const root = ReactDOM.createRoot(document.getElementById("root"));
root.render(<App />);
