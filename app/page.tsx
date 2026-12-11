const metrics = [
  { label: "Connected accounts", value: "0", detail: "Connect your channels to begin" },
  { label: "Scheduled posts", value: "0", detail: "Nothing queued yet" },
  { label: "Published this month", value: "0", detail: "Confirmed publishing only" },
];

export default function DashboardPage() {
  return (
    <main className="shell">
      <header className="topbar">
        <a className="brand" href="#home" aria-label="Web3Hausa Scheduler home">
          <span className="brand-mark">W</span>
          <span>Web3Hausa <span className="muted">Scheduler</span></span>
        </a>
        <nav aria-label="Main navigation">
          <a className="nav-active" href="#overview">Overview</a>
          <a href="#library">Content library</a>
          <a href="#calendar">Calendar</a>
          <a href="#accounts">Accounts</a>
        </nav>
        <button className="avatar" aria-label="Account menu">WH</button>
      </header>

      <section className="welcome" id="overview">
        <div>
          <p className="eyebrow">PUBLISH WITH PURPOSE</p>
          <h1>Your channels, in rhythm.</h1>
          <p className="intro">Plan and manage content across your social channels from one calm workspace.</p>
        </div>
        <a className="primary-button" href="#compose"><span aria-hidden="true">＋</span> Create post</a>
      </section>

      <section className="metrics" aria-label="Publishing overview">
        {metrics.map((metric) => (
          <article className="metric-card" key={metric.label}>
            <p>{metric.label}</p>
            <strong>{metric.value}</strong>
            <span>{metric.detail}</span>
          </article>
        ))}
      </section>

      <section className="workspace-grid">
        <article className="panel queue-panel">
          <div className="panel-heading">
            <div><p className="eyebrow">UP NEXT</p><h2>Publishing queue</h2></div>
            <a href="#queue">View queue <span aria-hidden="true">→</span></a>
          </div>
          <div className="empty-state">
            <div className="empty-icon" aria-hidden="true">◷</div>
            <h3>Your queue is ready when you are</h3>
            <p>Schedule a post and it will appear here, with a separate status for every destination.</p>
            <a className="secondary-button" href="#compose">Plan a post</a>
          </div>
        </article>

        <aside className="panel accounts-panel" id="accounts">
          <div className="panel-heading">
            <div><p className="eyebrow">YOUR CHANNELS</p><h2>Accounts</h2></div>
            <a href="#accounts">Manage <span aria-hidden="true">→</span></a>
          </div>
          <div className="platform-list">
            <div className="platform-row"><span className="platform-icon telegram">✈</span><span><strong>Telegram</strong><small>0 of 2 connected</small></span><span className="status-dot" /></div>
            <div className="platform-row"><span className="platform-icon youtube">▶</span><span><strong>YouTube</strong><small>0 of 2 connected</small></span><span className="status-dot" /></div>
            <div className="platform-row"><span className="platform-icon facebook">f</span><span><strong>Facebook</strong><small>0 of 2 connected</small></span><span className="status-dot" /></div>
            <div className="platform-row"><span className="platform-icon x-icon">𝕏</span><span><strong>X <small className="optional">OPTIONAL</small></strong><small>0 of 2 connected</small></span><span className="status-dot" /></div>
          </div>
          <a className="connect-link" href="#accounts">Connect an account <span aria-hidden="true">＋</span></a>
        </aside>
      </section>

      <footer><span>Web3Hausa Scheduler</span><span>Designed for your publishing workflow · Africa/Lagos</span></footer>
    </main>
  );
}
