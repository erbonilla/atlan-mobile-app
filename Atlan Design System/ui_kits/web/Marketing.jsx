// Marketing surface — Header, Hero, Pillars, Programs, Quote, Footer
const { useState } = React;
const { ArrowRight, Globe, Sun, Moon, Play, Flask, CalendarCheck, Mountains, HeartHalf, Waves, SwimmingPool, Medal, CheckCircle, Timer, Heartbeat, TrendUp } = window.Icons;

function Header({ active = "home", onNav }) {
  const links = [
    { id: "home", label: "Home" },
    { id: "programs", label: "Programs" },
    { id: "method", label: "The Method" },
    { id: "coaches", label: "Coaches" },
    { id: "about", label: "About" },
  ];
  return (
    <header className="atl-header">
      <nav className="atl-nav">
        <a className="atl-logo" href="#" onClick={(e) => { e.preventDefault(); onNav && onNav("home"); }}>
          <img src="../../assets/atlan_logo.png" alt="atlan" />
        </a>
        <ul className="atl-nav-links">
          {links.map((l) => (
            <li key={l.id}>
              <button className={`atl-nav-link ${active === l.id ? "active" : ""}`} onClick={() => onNav && onNav(l.id)}>{l.label}</button>
            </li>
          ))}
        </ul>
        <div className="atl-nav-actions">
          <button className="atl-iconbtn" aria-label="Language"><Globe size={20} /></button>
          <button className="atl-iconbtn" aria-label="Theme"><Sun size={20} /></button>
          <button className="atl-btn atl-btn-primary atl-btn-sm">Get Started <ArrowRight size={16} /></button>
        </div>
      </nav>
    </header>
  );
}

function Hero() {
  return (
    <section className="atl-hero">
      <div className="atl-hero-inner">
        <div>
          <div className="atl-eyebrow">Science-engineered coaching</div>
          <h1 className="atl-display">Built for the<br /><span className="accent">long swim.</span></h1>
          <p className="atl-lede">Plans engineered from biomechanics, not folklore — for real-world athletes with careers, families, and finish lines. We measure. You move.</p>
          <div className="atl-hero-cta">
            <button className="atl-btn atl-btn-primary">Get started today <ArrowRight size={16} /></button>
            <button className="atl-btn atl-btn-outline"><Play size={14} /> Watch the method</button>
          </div>
          <div className="atl-hero-meta">
            <div><strong>340+</strong>athletes coached</div>
            <div><strong>12</strong>Ironman finishers '25</div>
            <div><strong>8%</strong>avg pace improvement</div>
          </div>
        </div>
        <div className="atl-hero-visual" aria-hidden="true">
          <div className="atl-hero-floater atl-floater-1">
            <div className="lbl">Pace · this week</div>
            <div className="num">2:15<span style={{ fontSize: 14, opacity: 0.7 }}>/100m</span></div>
            <div className="sub">↓ 8% vs baseline</div>
          </div>
          <div className="atl-hero-floater atl-floater-2">
            <div className="lbl">Heart rate · Z3</div>
            <div className="num">148<span style={{ fontSize: 14, opacity: 0.7 }}> bpm</span></div>
            <div className="sub" style={{ color: "var(--accent-2)" }}>Threshold ready</div>
          </div>
        </div>
      </div>
    </section>
  );
}

function Pillars() {
  const items = [
    { icon: Flask, title: "Scientific Integrity", body: "We don't guess; we measure. Every protocol is backed by biomechanical proof." },
    { icon: CalendarCheck, title: "Structured Discipline", body: "Consistency outperforms intensity. Plans that respect your career and life." },
    { icon: Mountains, title: "Resilience", body: "Cultivate the capacity to endure, adapt, and overcome — for seasons, not weeks." },
    { icon: HeartHalf, title: "Athlete-Centric", body: "The plan fits you — your physiology, your context, your goals. Never the other way." },
  ];
  return (
    <section className="atl-section">
      <div className="atl-section-header">
        <div className="atl-eyebrow">Four pillars</div>
        <h2>How we engineer the complete endurance athlete</h2>
        <p>The Sage gives you the map; the Hero gives you the push. Every Atlan program is built on four non-negotiable principles.</p>
      </div>
      <div className="atl-pillars">
        {items.map((p, i) => {
          const Icon = p.icon;
          return (
            <div className="atl-pillar" key={i}>
              <div className="atl-pillar-icon"><Icon size={28} /></div>
              <h3>{p.title}</h3>
              <p>{p.body}</p>
            </div>
          );
        })}
      </div>
    </section>
  );
}

function Programs() {
  const items = [
    { tag: "Most popular", title: "Pool Masters", desc: "Stroke technique + threshold work for adult swimmers. 3–5 sessions/wk.", img: "swim", meta: [["Timer", "3–5 hr/wk"], ["TrendUp", "12 wk block"]] },
    { tag: "Open Water", title: "Coastal Endurance", desc: "Sighting, navigation, drafting. From 1 km swims to 10 km crossings.", img: "openwater", meta: [["Timer", "4–7 hr/wk"], ["TrendUp", "16 wk block"]] },
    { tag: "Triathlon", title: "70.3 Engineered", desc: "Full-spectrum 70.3 build — swim, bike, run, transition, race-week prep.", img: "tri", meta: [["Timer", "8–12 hr/wk"], ["TrendUp", "20 wk block"]] },
  ];
  return (
    <section className="atl-section" style={{ paddingTop: 32 }}>
      <div className="atl-section-header">
        <div className="atl-eyebrow">Programs</div>
        <h2>Pick your discipline. We engineer the rest.</h2>
        <p>From your first 1 km swim to your tenth Ironman, every plan is custom-built and continuously calibrated.</p>
      </div>
      <div className="atl-programs">
        {items.map((p, i) => (
          <article className="atl-program" key={i}>
            <div className={`atl-program-img ${p.img}`}></div>
            <div className="atl-program-body">
              <span className="atl-program-tag">{p.tag}</span>
              <h3>{p.title}</h3>
              <p>{p.desc}</p>
              <div className="atl-program-meta">
                {p.meta.map(([ic, txt], j) => {
                  const I = window.Icons[ic];
                  return <span key={j}><I size={14} /> {txt}</span>;
                })}
              </div>
            </div>
          </article>
        ))}
      </div>
    </section>
  );
}

function Quote() {
  return (
    <section className="atl-section" style={{ paddingTop: 32 }}>
      <div className="atl-quote">
        <p className="atl-quote-text">
          <span className="mark">"</span>I'd been stuck at the same 5k swim time for two years. Atlan caught a catch-phase drop in week three and rebuilt my pull. Eight percent faster by the next test set.<span className="mark">"</span>
        </p>
        <div className="atl-quote-attr">
          <div className="atl-quote-avatar" />
          <div>
            <div className="name">María R.</div>
            <div className="role">Age-group triathlete · Ironman 70.3 Cozumel</div>
          </div>
        </div>
      </div>
    </section>
  );
}

function Footer() {
  return (
    <footer className="atl-footer">
      <div className="atl-footer-inner">
        <div className="atl-footer-brand">
          <img src="../../assets/atlan_logo.png" alt="atlan" />
          <p>Science-engineered coaching, born from the ocean. Built for athletes with finish lines and full lives.</p>
        </div>
        <div className="atl-footer-col">
          <h4>Programs</h4>
          <ul>
            <li><a href="#">Pool Masters</a></li>
            <li><a href="#">Open Water</a></li>
            <li><a href="#">Triathlon</a></li>
            <li><a href="#">Juniors</a></li>
          </ul>
        </div>
        <div className="atl-footer-col">
          <h4>Company</h4>
          <ul>
            <li><a href="#">The Method</a></li>
            <li><a href="#">Coaches</a></li>
            <li><a href="#">Stories</a></li>
            <li><a href="#">Contact</a></li>
          </ul>
        </div>
        <div className="atl-footer-col">
          <h4>Athletes</h4>
          <ul>
            <li><a href="#">Log in</a></li>
            <li><a href="#">Join the Squad</a></li>
            <li><a href="#">Resources</a></li>
            <li><a href="#">FAQ</a></li>
          </ul>
        </div>
      </div>
      <div className="atl-footer-bottom">
        <div>© 2026 Atlan Performance · Costa Rica</div>
        <div style={{ fontFamily: "var(--font-heading)", fontWeight: 700, letterSpacing: "0.08em", textTransform: "uppercase", color: "var(--accent-2)" }}>Relentless forward motion.</div>
      </div>
    </footer>
  );
}

Object.assign(window, { Header, Hero, Pillars, Programs, Quote, Footer });
