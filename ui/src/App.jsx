import { useEffect, useState, useDeferredValue, startTransition } from 'react';

const TOTAL_PLANNED_SCENARIOS = 17;

function App() {
  const [scenarios, setScenarios] = useState([]);
  const [query, setQuery] = useState('');
  const [activeCategory, setActiveCategory] = useState('All');
  const [busyAction, setBusyAction] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [result, setResult] = useState(null);
  const [activeScenario, setActiveScenario] = useState(null);
  const [activeLabSession, setActiveLabSession] = useState(null);

  const deferredQuery = useDeferredValue(query);

  useEffect(() => {
    let cancelled = false;

    async function loadScenarios() {
      try {
        setLoading(true);
        const response = await fetch('/api/scenarios');

        if (!response.ok) {
          throw new Error(`Scenario load failed with status ${response.status}`);
        }

        const data = await response.json();

        if (!cancelled) {
          startTransition(() => {
            setScenarios(data);
          });
          setError('');
        }
      } catch (requestError) {
        if (!cancelled) {
          setError(requestError.message);
        }
      } finally {
        if (!cancelled) {
          setLoading(false);
        }
      }
    }

    loadScenarios();

    return () => {
      cancelled = true;
    };
  }, []);

  const categories = ['All', ...new Set(scenarios.map((scenario) => scenario.category))];
  const normalizedQuery = deferredQuery.trim().toLowerCase();
  const filteredScenarios = scenarios.filter((scenario) => {
    const matchesCategory = activeCategory === 'All' || scenario.category === activeCategory;
    const matchesText =
      normalizedQuery.length === 0 ||
      scenario.title.toLowerCase().includes(normalizedQuery) ||
      scenario.description.toLowerCase().includes(normalizedQuery) ||
      scenario.objectives.some((objective) => objective.toLowerCase().includes(normalizedQuery));

    return matchesCategory && matchesText;
  });

  const configuredCount = scenarios.length;
  const remainingCount = Math.max(0, TOTAL_PLANNED_SCENARIOS - configuredCount);

  async function provisionScenario(scenario) {
    const actionKey = `scenario-${scenario.id}`;

    setBusyAction(actionKey);
    setResult(null);
    setError('');

    try {
      const response = await fetch(`/api/scenarios/${scenario.id}/provision`, { method: 'POST' });
      const payload = await response.json();

      if (!response.ok) {
        throw new Error(payload.message || `Request failed with status ${response.status}`);
      }

      setResult(payload);

      if (payload.labSession) {
        setActiveScenario(scenario);
        setActiveLabSession(payload.labSession);
      }
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusyAction('');
    }
  }

  return (
    <main className="app-shell">
      <section className="hero-panel">
        <div className="hero-copy">
          <p className="eyebrow">SSH First Lab Bank</p>
          <h1>CKA Practice Hub</h1>
          <p className="lede">
            Build a bank of 17 CKA scenario labs, keep one local lab VM, and SSH into it for every attempt. Each
            scenario only resets the Kubernetes state and exercise files you need for that question.
          </p>
        </div>

        <div className="hero-stats">
          <article className="stat-card accent">
            <span className="stat-label">Planned total</span>
            <strong>{TOTAL_PLANNED_SCENARIOS}</strong>
            <span className="stat-detail">SSH-based scenario labs</span>
          </article>
          <article className="stat-card">
            <span className="stat-label">Available now</span>
            <strong>{configuredCount}</strong>
            <span className="stat-detail">configured scenarios</span>
          </article>
          <article className="stat-card">
            <span className="stat-label">Remaining</span>
            <strong>{remainingCount}</strong>
            <span className="stat-detail">scenario slots to add</span>
          </article>
        </div>
      </section>

      {activeLabSession && activeScenario && (
        <section className="lab-console">
          <article className="lab-brief">
            <div className="panel-head">
              <div>
                <p className="eyebrow">Active Lab</p>
                <h2>{activeScenario.title}</h2>
              </div>
              <span className="panel-badge">{activeScenario.difficulty}</span>
            </div>
            <p className="panel-copy">{activeScenario.description}</p>
            <ul className="objective-list">
              {activeScenario.objectives.map((objective) => (
                <li key={objective}>{objective}</li>
              ))}
            </ul>
            <div className="lab-notes">
              <div className="note-card">
                <span className="access-label">Terminal</span>
                <p>{activeLabSession.terminalHint}</p>
              </div>
              <div className="note-card">
                <span className="access-label">Files</span>
                <p>{activeLabSession.filesHint}</p>
              </div>
              <div className="note-card">
                <span className="access-label">VM</span>
                <p>{activeLabSession.machineHint}</p>
              </div>
            </div>
          </article>

          <article className="lab-access">
            <div className="panel-head">
              <div>
                <p className="eyebrow">Single Lab VM</p>
                <h2>SSH Into The Server</h2>
              </div>
              <span className="panel-badge">localhost:2222</span>
            </div>
            <p className="panel-copy">
              Open your own terminal on this machine and connect to the shared lab server. Each scenario reprovisions
              the same VM with a new task state.
            </p>
            <div className="ssh-grid">
              <div className="ssh-card">
                <span className="access-label">SSH Command</span>
                <code className="ssh-code">{activeLabSession.sshCommand}</code>
              </div>
              <div className="ssh-card">
                <span className="access-label">Password</span>
                <code className="ssh-code">{activeLabSession.sshPassword}</code>
              </div>
            </div>
            <div className="lab-links">
              <button
                type="button"
                className="action-btn primary"
                disabled={busyAction !== ''}
                onClick={() => provisionScenario(activeScenario)}
              >
                {busyAction === `scenario-${activeScenario.id}` ? 'Working...' : 'Rebuild scenario'}
              </button>
              <a className="action-link muted" href={activeLabSession.docsUrl} target="_blank" rel="noreferrer">
                Kubernetes docs
              </a>
            </div>
          </article>
        </section>
      )}

      {(result || error) && (
        <section className="feedback-wrap">
          <article className={`feedback ${error ? 'is-error' : 'is-ok'}`}>
            <div className="feedback-head">
              <h2>{error ? 'Action failed' : result.title}</h2>
              <span>{error ? 'Check output' : result.success ? 'Success' : 'Failed'}</span>
            </div>
            <pre className="feedback-copy">{error || result.message}</pre>
            {!error && <code>{result.command}</code>}
          </article>
        </section>
      )}

      <section className="panel filters-panel">
        <div className="panel-head compact">
          <div>
            <p className="eyebrow">Scenario Catalog</p>
            <h2>One VM, one question at a time</h2>
          </div>
          <span className="panel-badge">{filteredScenarios.length} visible</span>
        </div>
        <div className="filters-row">
          <label className="search-shell" htmlFor="scenario-search">
            <span>Search</span>
            <input
              id="scenario-search"
              type="search"
              value={query}
              onChange={(event) => setQuery(event.target.value)}
              placeholder="storage, rbac, scheduling..."
            />
          </label>

          <div className="chip-row" role="tablist" aria-label="Scenario category filter">
            {categories.map((category) => (
              <button
                key={category}
                type="button"
                className={`chip-btn ${activeCategory === category ? 'active' : ''}`}
                onClick={() => setActiveCategory(category)}
              >
                {category}
              </button>
            ))}
          </div>
        </div>
      </section>

      {loading ? (
        <section className="empty-state">
          <p>Loading scenario catalog...</p>
        </section>
      ) : error && scenarios.length === 0 ? (
        <section className="empty-state error-state">
          <p>{error}</p>
          <button type="button" className="action-btn primary" onClick={() => window.location.reload()}>
            Reload
          </button>
        </section>
      ) : filteredScenarios.length === 0 ? (
        <section className="empty-state">
          <p>
            {scenarios.length === 0
              ? 'No scenarios are configured yet. Add the next lab and it will appear here.'
              : 'No scenarios match the current filters.'}
          </p>
        </section>
      ) : (
        <section className="scenario-grid">
          {filteredScenarios.map((scenario) => (
            <article className="scenario-card" key={scenario.id}>
              <div className="card-top">
                <span className="category-tag">{scenario.category}</span>
                <span className={`difficulty-pill ${scenario.difficulty.toLowerCase()}`}>{scenario.difficulty}</span>
              </div>
              <h3>{scenario.title}</h3>
              <p className="scenario-meta">
                <span>{scenario.estimatedTimeMinutes} min</span>
                <span>{scenario.automated ? 'SSH-ready' : 'Draft only'}</span>
              </p>
              <p className="scenario-copy">{scenario.description}</p>
              <ul className="objective-list">
                {scenario.objectives.map((objective) => (
                  <li key={objective}>{objective}</li>
                ))}
              </ul>
              <div className="card-bottom">
                {scenario.automated ? (
                  <button
                    type="button"
                    className="action-btn primary"
                    disabled={busyAction !== ''}
                    onClick={() => provisionScenario(scenario)}
                  >
                    {busyAction === `scenario-${scenario.id}` ? 'Launching...' : 'Launch lab'}
                  </button>
                ) : (
                  <span className="manual-hint">Add the automation script when this scenario is ready.</span>
                )}
              </div>
            </article>
          ))}
        </section>
      )}
    </main>
  );
}

export default App;
