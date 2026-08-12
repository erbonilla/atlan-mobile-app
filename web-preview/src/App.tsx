import {
  ArrowLeft,
  ArrowRight,
  CalendarCheck,
  Check,
  ChevronRight,
  CircleHelp,
  Clock3,
  Gauge,
  Settings,
  HeartPulse,
  History as HistoryIcon,
  Home as HomeIcon,
  Languages,
  Minus,
  Pause,
  Play,
  Plus,
  RotateCcw,
  Signal,
  SkipForward,
  Timer,
  Wifi,
  BatteryCharging,
  X,
} from 'lucide-react'
import { useEffect, useMemo, useState, type ReactNode } from 'react'

type Language = 'en' | 'es'
type Tab = 'home' | 'plan' | 'history' | 'settings'
type Overlay = 'why-threshold' | 'why-consistency' | 'session' | 'wet' | 'coach' | 'summary' | null

const copy = {
  en: {
    greeting: 'Good morning', today: 'Today · Pool', threshold: 'Threshold · ~30 min', start: 'Start session',
    weekly: 'Weekly arc', onTrack: 'Load on track', load: 'Load', consistency: 'Consistency', recovery: 'Recovery',
    plan: 'Your week', planNav: 'Plan', planTitle: 'Structured, not rigid', history: 'History', historyTitle: 'What your training is becoming',
    settings: 'Settings', settingsTitle: 'How Atlan behaves', language: 'Language', notifications: 'Notifications',
    sessionReminders: 'Session reminders', swapper: 'Session Swapper', coachReplies: 'Coach replies', paceZones: 'Pace zones',
    useZones: 'Use my pace zones', timing: 'Timing', autoAdvance: 'Advance when the clock runs out', rest: 'Default rest',
    privacy: 'Privacy', shareData: 'Share anonymised training data', about: 'About', offline: 'Offline', full: 'Full',
    home: 'Home', completed: 'Completed', planned: 'Planned', adjusted: 'Adjusted', coach: 'Coach', sessions: 'Sessions',
    preview: 'Interactive preview', previewHint: 'Sample training data · no account required', replay: 'Replay onboarding',
    source: 'Faithful React adaptation of the SwiftUI app.', open: 'Open screen', close: 'Close', why: 'Why',
    startReady: 'Start when ready', ready: 'Ready · 8 × 100 m threshold', complete: 'Complete', skipRest: 'Skip rest',
    pause: 'Pause', resume: 'Resume', offlineCached: 'Offline · cached', next: 'Next · 100 m · target 1:35',
    sessionTitle: 'Threshold 8 × 100', targetPace: 'Target pace', sendOff: 'Send-off', warmup: 'Warm-up', mainSet: 'Main set', cooldown: 'Cool-down',
    finish: 'Finish preview', summary: 'Session complete', summaryBody: 'The set is recorded in this browser preview only.', backHome: 'Back to Home',
  },
  es: {
    greeting: 'Buenos días', today: 'Hoy · Piscina', threshold: 'Umbral · ~30 min', start: 'Empezar sesión',
    weekly: 'Arco semanal', onTrack: 'Carga en curso', load: 'Carga', consistency: 'Constancia', recovery: 'Recuperación',
    plan: 'Tu semana', planNav: 'Plan', planTitle: 'Estructurado, no rígido', history: 'Historial', historyTitle: 'En qué se convierte tu entrenamiento',
    settings: 'Ajustes', settingsTitle: 'Cómo se comporta Atlan', language: 'Idioma', notifications: 'Notificaciones',
    sessionReminders: 'Recordatorios de sesión', swapper: 'Ajuste de sesión', coachReplies: 'Respuestas de la entrenadora', paceZones: 'Zonas de ritmo',
    useZones: 'Usar mis zonas de ritmo', timing: 'Tiempos', autoAdvance: 'Avanzar cuando termine el reloj', rest: 'Descanso predeterminado',
    privacy: 'Privacidad', shareData: 'Compartir datos anónimos de entrenamiento', about: 'Acerca de', offline: 'Sin conexión', full: 'Completo',
    home: 'Inicio', completed: 'Completada', planned: 'Planeada', adjusted: 'Ajustada', coach: 'Entrenadora', sessions: 'Sesiones',
    preview: 'Vista previa interactiva', previewHint: 'Datos de muestra · no requiere cuenta', replay: 'Repetir introducción',
    source: 'Adaptación fiel en React de la app SwiftUI.', open: 'Abrir pantalla', close: 'Cerrar', why: 'Por qué',
    startReady: 'Empieza cuando quieras', ready: 'Lista · 8 × 100 m umbral', complete: 'Completar', skipRest: 'Saltar descanso',
    pause: 'Pausa', resume: 'Continuar', offlineCached: 'Sin conexión · guardado', next: 'Siguiente · 100 m · objetivo 1:35',
    sessionTitle: 'Umbral 8 × 100', targetPace: 'Ritmo objetivo', sendOff: 'Salida', warmup: 'Calentamiento', mainSet: 'Serie principal', cooldown: 'Vuelta a la calma',
    finish: 'Terminar vista previa', summary: 'Sesión completada', summaryBody: 'La serie se registra solo en esta vista previa del navegador.', backHome: 'Volver al inicio',
  },
} as const

const days = [
  ['MON', 'Recovery swim', '1,200 m', 'completed'],
  ['TUE', 'Easy run', '35 min', 'completed'],
  ['WED', 'Rest', 'Adapted', 'adjusted'],
  ['TODAY', 'Threshold 8 × 100', '1,000 m', 'planned'],
  ['FRI', 'Easy spin', '45 min', 'planned'],
  ['SAT', 'Long aerobic swim', '2,400 m', 'planned'],
  ['SUN', 'Open water', '3 × 600 m', 'planned'],
] as const

function App() {
  const [language, setLanguage] = useState<Language>('en')
  const [tab, setTab] = useState<Tab>('home')
  const [overlay, setOverlay] = useState<Overlay>(null)
  const [onboarding, setOnboarding] = useState(false)
  const [onboardingStep, setOnboardingStep] = useState(0)
  const [toast, setToast] = useState('')
  const t = copy[language]

  const openTab = (next: Tab) => {
    setTab(next)
    setOverlay(null)
  }

  const announce = (message: string) => {
    setToast(message)
    window.setTimeout(() => setToast(''), 2200)
  }

  return (
    <main className="preview-station">
      <aside className="preview-rail" aria-label="Preview controls">
        <div>
          <Wordmark />
          <p className="rail-title">{t.preview}</p>
          <p className="rail-copy">{t.previewHint}</p>
        </div>

        <nav className="rail-nav" aria-label="Open a preview screen">
          {(['home', 'plan', 'history', 'settings'] as Tab[]).map((item) => (
            <button className={tab === item ? 'active' : ''} key={item} onClick={() => openTab(item)}>
              <TabIcon tab={item} />
              <span>{item === 'home' ? t.home : item === 'plan' ? t.planNav : t[item]}</span>
              <ChevronRight size={15} aria-hidden="true" />
            </button>
          ))}
        </nav>

        <div className="rail-actions">
          <button onClick={() => { setOnboardingStep(0); setOnboarding(true) }}>
            <RotateCcw size={17} aria-hidden="true" /> {t.replay}
          </button>
          <button onClick={() => setLanguage(language === 'en' ? 'es' : 'en')}>
            <Languages size={17} aria-hidden="true" /> {language === 'en' ? 'Español' : 'English'}
          </button>
        </div>

        <p className="rail-footnote">{t.source}</p>
      </aside>

      <section className="device-stage" aria-label="Atlan app preview">
        <div className="device-shell">
          <div className="status-bar" aria-hidden="true"><span>9:41</span><span className="status-icons"><Signal/><Wifi/><BatteryCharging/></span></div>
          <div className="mobile-preview-note">{t.preview} · {language === 'en' ? 'sample data' : 'datos de muestra'}</div>
          <div className="app-viewport">
            {tab === 'home' && <HomeScreen language={language} onOverlay={setOverlay} />}
            {tab === 'plan' && <PlanScreen language={language} onOverlay={setOverlay} />}
            {tab === 'history' && <HistoryScreen language={language} onOverlay={setOverlay} />}
            {tab === 'settings' && <SettingsScreen language={language} setLanguage={setLanguage} announce={announce} />}
          </div>
          <TabBar tab={tab} onChange={openTab} language={language} />
          {onboarding && <Onboarding language={language} setLanguage={setLanguage} step={onboardingStep} setStep={setOnboardingStep} onFinish={() => setOnboarding(false)} />}
          {overlay && <OverlayHost overlay={overlay} language={language} setOverlay={setOverlay} />}
          <div className="home-indicator" aria-hidden="true" />
        </div>
      </section>
      <div className="sr-only" aria-live="polite">{toast}</div>
    </main>
  )
}

function Wordmark() {
  return <img className="brand-logo" src="/assets/atlan-logo-bk.svg" alt="Atlan" width="72" height="72" />
}

function HomeScreen({ language, onOverlay }: { language: Language; onOverlay: (o: Overlay) => void }) {
  const t = copy[language]
  const date = new Intl.DateTimeFormat(language === 'en' ? 'en-US' : 'es-CR', { weekday: 'long', month: 'short', day: 'numeric' }).format(new Date())
  return (
    <div className="screen scroll-screen home-screen">
      <header className="home-header">
        <div className="header-line"><Wordmark /><span className="date">{date}</span></div>
        <h1>{t.greeting}</h1>
      </header>

      <section className="session-card surface">
        <div className="section-top"><span className="eyebrow">{t.today}</span><WhyButton label={t.why} onClick={() => onOverlay('why-threshold')} /></div>
        <button className="session-link" onClick={() => onOverlay('session')}>
          <span className="distance">1000 <small>m</small></span>
          <span className="secondary-line">{t.threshold}<ChevronRight size={16} /></span>
        </button>
        <PrimaryButton onClick={() => onOverlay('wet')}>{t.start}<ArrowRight size={20} /></PrimaryButton>
      </section>

      <section className="arc-card surface">
        <div className="section-top"><span className="eyebrow">{t.weekly}</span><WhyButton label={t.why} onClick={() => onOverlay('why-consistency')} /></div>
        <ArcChart />
        <p className="secondary-line">{t.onTrack}</p>
      </section>

      <div className="metric-grid">
        <Metric label={t.load} state={language === 'en' ? 'On track' : 'En curso'} detail={language === 'en' ? 'Week 18/24' : 'Semana 18/24'} onClick={() => onOverlay('why-threshold')} />
        <Metric label={t.consistency} state={language === 'en' ? '72 days' : '72 días'} detail={language === 'en' ? 'Sustainable' : 'Sostenible'} onClick={() => onOverlay('why-consistency')} />
        <Metric label={t.recovery} state={language === 'en' ? 'Good' : 'Buena'} detail={language === 'en' ? 'Sleep 7h32' : 'Sueño 7h32'} onClick={() => onOverlay('why-threshold')} />
      </div>
    </div>
  )
}

function ArcChart() {
  const points = '4,74 58,54 112,66 166,36 220,58 274,42 328,68'
  return (
    <svg className="arc-chart" viewBox="0 0 332 100" role="img" aria-label="Weekly load is on track">
      <line className="threshold-line" x1="4" x2="328" y1="48" y2="48" />
      <polyline className="load-line" points={points} />
      {[['4','74'],['58','54'],['112','66'],['166','36'],['220','58'],['274','42'],['328','68']].map(([cx,cy]) => <circle key={cx} cx={cx} cy={cy} r="4" />)}
    </svg>
  )
}

function Metric({ label, state, detail, onClick }: { label: string; state: string; detail: string; onClick: () => void }) {
  return <section className="metric surface-subtle"><WhyButton label={`Why ${label}`} onClick={onClick} /><span className="eyebrow">{label}</span><strong>{state}</strong><small>{detail}</small></section>
}

function PlanScreen({ language, onOverlay }: { language: Language; onOverlay: (o: Overlay) => void }) {
  const t = copy[language]
  return (
    <div className="screen scroll-screen">
      <header className="screen-header"><span className="eyebrow">{t.plan}</span><h1>{t.planTitle}</h1><p>{language === 'en' ? 'Week 18 of 24 · Build' : 'Semana 18 de 24 · Desarrollo'}</p></header>
      <div className="week-strip" aria-label="Week progress">{['M','T','W','T','F','S','S'].map((d, i) => <span className={i === 3 ? 'today' : i < 3 ? 'done' : ''} key={`${d}${i}`}>{d}</span>)}</div>
      <section className="day-list surface-subtle">
        {days.map(([day,title,value,state]) => (
          <button key={day} className="day-row" onClick={() => title.includes('Threshold') && onOverlay('session')}>
            <span className="day-label">{day}</span><span className="day-copy"><strong>{title}</strong><small>{value}</small></span>
            <span className={`state ${state}`}>{state === 'completed' ? <Check size={13}/> : state === 'adjusted' ? '—' : <ChevronRight size={15}/>}</span>
          </button>
        ))}
      </section>
    </div>
  )
}

function HistoryScreen({ language, onOverlay }: { language: Language; onOverlay: (o: Overlay) => void }) {
  const t = copy[language]
  return (
    <div className="screen scroll-screen">
      <header className="screen-header"><span className="eyebrow">{t.history}</span><h1>{t.historyTitle}</h1></header>
      <section className="history-section"><h2>{t.coach}</h2><div className="surface-subtle list-group">
        <button className="message-row" onClick={() => onOverlay('coach')}><span className="unread"/><span><strong>Thursday's threshold set</strong><small>Marta · yesterday</small></span><ChevronRight size={15}/></button>
        <button className="message-row" onClick={() => onOverlay('coach')}><span/><span><strong>Open water on Sunday</strong><small>Marta · 3 days ago</small></span><ChevronRight size={15}/></button>
      </div></section>
      <section className="history-section"><h2>{t.sessions}</h2><div className="surface-subtle list-group">
        {['Aerobic 3 × 600','Easy run · 35 min','Recovery swim · 1,200 m'].map((name, i) => <div className="completed-row" key={name}><Check size={16}/><span><strong>{name}</strong><small>{i + 2} days ago</small></span><span className="duration">{['42:18','34:51','28:09'][i]}</span></div>)}
      </div></section>
    </div>
  )
}

function SettingsScreen({ language, setLanguage, announce }: { language: Language; setLanguage: (l: Language) => void; announce: (m: string) => void }) {
  const t = copy[language]
  const [settings, setSettings] = useState({ reminders: true, swaps: true, coach: true, zones: false, advance: true, share: false })
  const [rest, setRest] = useState(20)
  const toggle = (key: keyof typeof settings) => setSettings({ ...settings, [key]: !settings[key] })
  return (
    <div className="screen scroll-screen settings-screen">
      <header className="screen-header"><span className="eyebrow">{t.settings}</span><h1>{t.settingsTitle}</h1></header>
      <SettingSection title={t.language}><div className="language-control"><button className={language === 'en' ? 'selected' : ''} onClick={() => setLanguage('en')}>English</button><button className={language === 'es' ? 'selected' : ''} onClick={() => setLanguage('es')}>Español</button></div></SettingSection>
      <SettingSection title={t.notifications}>
        <ToggleRow label={t.sessionReminders} detail={language === 'en' ? 'Before planned sessions' : 'Antes de sesiones planeadas'} value={settings.reminders} onChange={() => toggle('reminders')} />
        <ToggleRow label={t.swapper} detail={language === 'en' ? 'When the week needs a change' : 'Cuando la semana necesita un cambio'} value={settings.swaps} onChange={() => toggle('swaps')} />
        <ToggleRow label={t.coachReplies} detail={language === 'en' ? 'When Marta replies' : 'Cuando Marta responde'} value={settings.coach} onChange={() => toggle('coach')} />
      </SettingSection>
      <SettingSection title={t.paceZones}><ToggleRow label={t.useZones} detail={language === 'en' ? 'Use calibrated thresholds' : 'Usar umbrales calibrados'} value={settings.zones} onChange={() => toggle('zones')} /></SettingSection>
      <SettingSection title={t.timing}>
        <ToggleRow label={t.autoAdvance} detail={language === 'en' ? 'Work becomes rest automatically' : 'El trabajo pasa a descanso automáticamente'} value={settings.advance} onChange={() => toggle('advance')} />
        <div className="stepper-row"><span>{t.rest}</span><button aria-label="Decrease rest" onClick={() => setRest(Math.max(0, rest - 5))}><Minus size={16}/></button><strong>{rest}s</strong><button aria-label="Increase rest" onClick={() => setRest(Math.min(300, rest + 5))}><Plus size={16}/></button></div>
      </SettingSection>
      <SettingSection title={t.privacy}><ToggleRow label={t.shareData} detail={language === 'en' ? 'Off by default' : 'Desactivado de forma predeterminada'} value={settings.share} onChange={() => toggle('share')} /></SettingSection>
      <SettingSection title={t.about}><button className="setting-row plain" onClick={() => announce('Atlan preview 0.1.0')}><span>Version</span><strong>0.1.0</strong></button><div className="setting-row plain"><span>{t.offline}</span><strong>{t.full}</strong></div></SettingSection>
    </div>
  )
}

function SettingSection({ title, children }: { title: string; children: ReactNode }) { return <section className="setting-section"><h2>{title}</h2><div className="surface-subtle settings-group">{children}</div></section> }

function ToggleRow({ label, detail, value, onChange }: { label: string; detail: string; value: boolean; onChange: () => void }) {
  return <button role="switch" aria-checked={value} className="setting-row" onClick={onChange}><span><strong>{label}</strong><small>{detail}</small></span><i className={`switch ${value ? 'on' : ''}`}><b/></i></button>
}

function TabBar({ tab, onChange, language }: { tab: Tab; onChange: (t: Tab) => void; language: Language }) {
  const t = copy[language]
  return <nav className="tab-bar" aria-label="Main navigation">{(['home','plan','history','settings'] as Tab[]).map(item => <button className={tab === item ? 'active' : ''} onClick={() => onChange(item)} key={item}><TabIcon tab={item}/><span>{item === 'home' ? t.home : item === 'plan' ? t.planNav : t[item]}</span></button>)}</nav>
}

function TabIcon({ tab }: { tab: Tab }) {
  const Icon = { home: HomeIcon, plan: CalendarCheck, history: HistoryIcon, settings: Settings }[tab]
  return <Icon size={22} strokeWidth={1.8} aria-hidden="true" />
}

function WhyButton({ label, onClick }: { label: string; onClick: () => void }) { return <button className="why-button" aria-label={label} onClick={onClick}><CircleHelp size={17}/></button> }
function PrimaryButton({ children, onClick }: { children: ReactNode; onClick: () => void }) { return <button className="primary-button" onClick={onClick}>{children}</button> }

function OverlayHost({ overlay, language, setOverlay }: { overlay: NonNullable<Overlay>; language: Language; setOverlay: (o: Overlay) => void }) {
  if (overlay === 'wet') return <WetMode language={language} onExit={() => setOverlay('summary')} onClose={() => setOverlay(null)} />
  if (overlay === 'summary') return <Summary language={language} onClose={() => setOverlay(null)} />
  if (overlay === 'session') return <SessionDetail language={language} onStart={() => setOverlay('wet')} onClose={() => setOverlay(null)} />
  if (overlay === 'coach') return <CoachSheet language={language} onClose={() => setOverlay(null)} />
  return <WhySheet kind={overlay} language={language} onClose={() => setOverlay(null)} />
}

function Sheet({ children, onClose, label }: { children: ReactNode; onClose: () => void; label: string }) {
  return <div className="overlay-backdrop" role="presentation" onMouseDown={(e) => e.target === e.currentTarget && onClose()}><section className="sheet" role="dialog" aria-modal="true" aria-label={label}><div className="grabber"/><button className="close-button" onClick={onClose} aria-label="Close"><X size={20}/></button>{children}</section></div>
}

function WhySheet({ kind, language, onClose }: { kind: 'why-threshold' | 'why-consistency'; language: Language; onClose: () => void }) {
  const threshold = kind === 'why-threshold'
  const content = threshold ? {
    eyebrow: language === 'en' ? 'Depth · Threshold' : 'Profundidad · Umbral',
    title: language === 'en' ? 'Why threshold' : 'Por qué umbral',
    mechanism: language === 'en' ? 'Threshold intervals develop lactate clearance—the rate at which your body processes accumulating lactate during sustained efforts.' : 'Los intervalos de umbral desarrollan la eliminación de lactato: la velocidad con la que el cuerpo procesa el lactato acumulado durante esfuerzos sostenidos.',
    bullets: language === 'en' ? ['Increased mitochondrial density','Elevated capillarization','Improved aerobic enzyme activity'] : ['Mayor densidad mitocondrial','Mayor capilarización','Mejor actividad enzimática aeróbica'],
    prescription: language === 'en' ? 'The standard prescription is 4–6 repetitions of 5–15 minutes at threshold pace, with short recoveries—the partial recovery is the point.' : 'La prescripción estándar es de 4 a 6 repeticiones de 5 a 15 minutos a ritmo de umbral, con recuperaciones cortas.',
    citation: 'Maglischo, E. W. (2003). Swimming Fastest (2nd ed.). Human Kinetics, pp. 348–356.',
  } : {
    eyebrow: language === 'en' ? 'Depth · Consistency' : 'Profundidad · Constancia',
    title: language === 'en' ? 'Why consistency, not streaks' : 'Por qué constancia, no rachas',
    mechanism: language === 'en' ? 'Consistency counts weeks in which you completed most of what was planned. It does not count unbroken days.' : 'La constancia cuenta las semanas en las que completaste la mayor parte de lo planeado. No cuenta días ininterrumpidos.',
    bullets: language === 'en' ? ['A swapped session counts as adherence','A skipped day resets nothing','No comparison against other athletes'] : ['Una sesión cambiada cuenta como adherencia','Un día omitido no reinicia nada','Sin comparación con otras personas'],
    prescription: language === 'en' ? 'The metric reports a sustainable pattern rather than a scoreboard.' : 'La métrica informa un patrón sostenible en lugar de un marcador.',
    citation: 'Teixeira et al. (2012). International Journal of Behavioral Nutrition and Physical Activity, 9, Article 78.',
  }
  return <Sheet onClose={onClose} label={content.title}><div className="sheet-content"><span className="eyebrow">{content.eyebrow}</span><h2>{content.title}</h2><p>{content.mechanism}</p><ul>{content.bullets.map(b => <li key={b}>{b}</li>)}</ul><p>{content.prescription}</p><div className="citation"><strong>{language === 'en' ? 'Source' : 'Fuente'}</strong><p>{content.citation}</p></div></div></Sheet>
}

function SessionDetail({ language, onStart, onClose }: { language: Language; onStart: () => void; onClose: () => void }) {
  const t = copy[language]
  return <div className="full-overlay session-detail"><header className="overlay-header"><button onClick={onClose} aria-label="Back"><ArrowLeft/></button><span className="eyebrow">{t.today}</span></header><div className="detail-scroll"><h1>{t.sessionTitle}</h1><p className="detail-meta">1,000 m · ~30 min</p><div className="targets"><div><span className="eyebrow">{t.targetPace}</span><strong>1:35 / 100 m</strong></div><div><span className="eyebrow">{t.sendOff}</span><strong>2:00</strong></div></div><SetBlock label={t.warmup} value="200 m easy"/><SetBlock label={t.mainSet} value="8 × 100 m · 20s rest" active/><SetBlock label={t.cooldown} value="200 m easy"/></div><div className="sticky-action"><PrimaryButton onClick={onStart}>{t.start}<ArrowRight size={20}/></PrimaryButton></div></div>
}
function SetBlock({ label, value, active = false }: { label: string; value: string; active?: boolean }) { return <section className={`set-block ${active ? 'active' : ''}`}><span className="eyebrow">{label}</span><strong>{value}</strong></section> }

function WetMode({ language, onExit, onClose }: { language: Language; onExit: () => void; onClose: () => void }) {
  const t = copy[language]
  const [phase, setPhase] = useState<'ready' | 'running' | 'paused' | 'rest'>('ready')
  const [seconds, setSeconds] = useState(95)
  const [rep, setRep] = useState(1)
  useEffect(() => {
    if (phase !== 'running' && phase !== 'rest') return
    const id = window.setInterval(() => setSeconds(s => {
      if (s > 1) return s - 1
      if (phase === 'running') { setPhase('rest'); return 20 }
      setPhase('running'); setRep(r => Math.min(8, r + 1)); return 95
    }), 1000)
    return () => window.clearInterval(id)
  }, [phase])
  const clock = `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2,'0')}`
  const advance = () => {
    if (phase === 'rest') { setPhase('running'); setRep(r => Math.min(8, r + 1)); setSeconds(95); return }
    if (rep >= 8) { onExit(); return }
    setPhase('rest'); setSeconds(20)
  }
  return <div className="full-overlay wet-mode"><header className="wet-header"><button onClick={onClose} aria-label="Close Wet Mode"><ArrowLeft/></button><span className="offline-pill"><i/>{t.offlineCached}</span><span className="elapsed">08:42</span></header><div className="progress-track">{Array.from({length: 16},(_,i) => <i className={i < (rep - 1) * 2 ? 'done' : i === (rep - 1) * 2 ? 'current' : ''} key={i}/>)}</div><div className="wet-display"><span className="wet-label">{phase === 'ready' ? t.ready : phase === 'rest' ? `REST · ${rep} / 8` : `${language === 'en' ? 'WORK' : 'TRABAJO'} · ${rep} / 8`}</span><strong className="wet-clock">{phase === 'ready' ? '1:35' : clock}</strong><span className="wet-support">{phase === 'ready' ? t.startReady : phase === 'rest' ? t.next : '100 m · target 1:35'}</span>{phase !== 'ready' && <div className="time-adjust"><button onClick={() => setSeconds(Math.max(0, seconds - 15))}>−15s</button><button onClick={() => setSeconds(seconds + 15)}>+15s</button></div>}</div><div className="wet-controls">{phase === 'ready' ? <button className="start-zone" onClick={() => {setPhase('running'); setSeconds(95)}}><Play fill="currentColor"/><strong>{t.start}</strong><small>{language === 'en' ? 'Tap or sweep right' : 'Toca o desliza a la derecha'}</small></button> : <><button className="pause-zone" onClick={() => setPhase(phase === 'paused' ? 'running' : 'paused')}>{phase === 'paused' ? <Play/> : <Pause/>}<strong>{phase === 'paused' ? t.resume : t.pause}</strong><small>← {language === 'en' ? 'sweep' : 'desliza'}</small></button><button className="complete-zone" onClick={advance}>{phase === 'rest' ? <SkipForward/> : <Check/>}<strong>{phase === 'rest' ? t.skipRest : t.complete}</strong><small>{language === 'en' ? 'sweep' : 'desliza'} →</small></button></>}</div></div>
}

function Summary({ language, onClose }: { language: Language; onClose: () => void }) { const t = copy[language]; return <div className="full-overlay summary-screen"><div className="summary-mark"><Check/></div><span className="eyebrow">{t.finish}</span><h1>{t.summary}</h1><p>{t.summaryBody}</p><div className="summary-stats"><div><strong>8</strong><span>{language === 'en' ? 'reps' : 'repeticiones'}</span></div><div><strong>1,000 m</strong><span>{language === 'en' ? 'distance' : 'distancia'}</span></div></div><PrimaryButton onClick={onClose}>{t.backHome}<ArrowRight size={20}/></PrimaryButton></div> }

function CoachSheet({ language, onClose }: { language: Language; onClose: () => void }) { return <Sheet onClose={onClose} label="Coach message"><div className="sheet-content"><span className="eyebrow">Marta · {language === 'en' ? 'Yesterday' : 'Ayer'}</span><h2>Thursday's threshold set</h2><p>Saw you moved Wednesday. That's fine—the block still works, and I'd rather you arrive at Thursday's threshold set fresh than tick off a session you were too tired to hold pace in.</p><p>Keep the send-off at 2:00. If the last two reps drift past 1:40, stop the set there and tell me.</p></div></Sheet> }

function Onboarding({ language, setLanguage, step, setStep, onFinish }: { language: Language; setLanguage: (l: Language) => void; step: number; setStep: (n: number) => void; onFinish: () => void }) {
  const [answers, setAnswers] = useState<number[]>([])
  const questions = language === 'en' ? ['What brings you to training?','How structured is your week?','How do you prefer feedback?','What changes most often?'] : ['¿Qué te trae al entrenamiento?','¿Qué tan estructurada es tu semana?','¿Cómo prefieres recibir comentarios?','¿Qué cambia con más frecuencia?']
  return <div className="full-overlay onboarding"><div className="onboarding-progress"><button disabled={step === 0} onClick={() => setStep(Math.max(0, step - 1))} aria-label="Back"><ArrowLeft/></button><div>{[0,1,2,3].map(i => <i className={i <= step ? 'done' : ''} key={i}/>)}</div></div>{step === 0 && <div className="onboarding-page"><img className="onboarding-logo" src="/assets/atlan-logo-bk.svg" alt="Atlan" width="96" height="96"/><h1>Choose your language<br/>Elige tu idioma</h1><button className="secondary-button" onClick={() => {setLanguage('en');setStep(1)}}>English</button><button className="secondary-button" onClick={() => {setLanguage('es');setStep(1)}}>Español</button></div>}{step === 1 && <div className="onboarding-page welcome"><span className="coral-label">{language === 'en' ? 'Training that moves with you' : 'Entrenamiento que se mueve contigo'}</span><h1>{language === 'en' ? 'A plan that adapts without keeping score.' : 'Un plan que se adapta sin llevar marcador.'}</h1><p>{language === 'en' ? 'Atlan keeps today clear, explains the work, and lets the week change without turning it into failure.' : 'Atlan mantiene claro el día de hoy, explica el trabajo y permite que la semana cambie sin convertirlo en fracaso.'}</p><PrimaryButton onClick={() => setStep(2)}>{language === 'en' ? 'Tune my plan' : 'Ajustar mi plan'}<ArrowRight size={20}/></PrimaryButton></div>}{step === 2 && <div className="onboarding-page calibration"><h1>{language === 'en' ? 'Make the plan yours' : 'Haz tuyo el plan'}</h1><p>{language === 'en' ? 'No scores. Four choices shape how Atlan behaves.' : 'Sin puntuaciones. Cuatro elecciones definen cómo se comporta Atlan.'}</p><div className="question-list">{questions.map((q,i) => <button className={answers.includes(i) ? 'picked' : ''} onClick={() => setAnswers(a => a.includes(i) ? a.filter(x => x !== i) : [...a,i])} key={q}><i/>{q}</button>)}</div><PrimaryButton onClick={() => setStep(3)}>{language === 'en' ? 'Continue' : 'Continuar'}<ArrowRight size={20}/></PrimaryButton></div>}{step === 3 && <div className="onboarding-page tuned"><span className="eyebrow">{language === 'en' ? 'Your starting point' : 'Tu punto de partida'}</span><h1>{language === 'en' ? 'Tuned, not locked.' : 'Ajustado, no bloqueado.'}</h1><p>{language === 'en' ? 'Atlan will start with a structured week, quiet reminders, and automatic rest timing. You can change any of it in Settings.' : 'Atlan comenzará con una semana estructurada, recordatorios tranquilos y tiempos de descanso automáticos. Puedes cambiarlo en Ajustes.'}</p><div className="tuned-list"><span><CalendarCheck/>4–6 {language === 'en' ? 'sessions each week' : 'sesiones por semana'}</span><span><Timer/>20s {language === 'en' ? 'default rest' : 'descanso predeterminado'}</span><span><Gauge/>{language === 'en' ? 'Pace zones off' : 'Zonas de ritmo desactivadas'}</span></div><PrimaryButton onClick={onFinish}>{language === 'en' ? 'Open Atlan' : 'Abrir Atlan'}<ArrowRight size={20}/></PrimaryButton></div>}</div>
}

export default App
