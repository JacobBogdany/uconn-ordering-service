import { useState, type FormEvent } from 'react';
import { useNavigate } from 'react-router-dom';
import { useDemo } from '../context/DemoContext';
import type { PresetDemoPersona } from '../types';

const DEMO_OPTIONS: { persona: PresetDemoPersona; mark: string; title: string; detail: string; action: string }[] = [
  { persona: 'student', mark: 'S', title: 'Student account', detail: 'Browse menus, customize an order, and follow pickup progress.', action: 'Enter student view' },
  { persona: 'student2', mark: '2', title: 'Second student', detail: 'A separate account with its own demo balance and order history.', action: 'Enter second student' },
  { persona: 'operator', mark: 'O', title: 'Operator view', detail: 'Choose a venue, manage incoming orders, and update availability.', action: 'Enter operator view' },
];

export default function DemoLoginPage() {
  const { loginAsPersona, createTesterAccount } = useDemo();
  const navigate = useNavigate();
  const [pendingPersona, setPendingPersona] = useState<PresetDemoPersona | null>(null);
  const [testerName, setTesterName] = useState('');
  const [isCreatingTester, setIsCreatingTester] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function enterDemo(persona: PresetDemoPersona) {
    setPendingPersona(persona);
    setError(null);
    try {
      await loginAsPersona(persona);
      navigate(persona === 'operator' ? '/staff/kds' : '/locations', { replace: true });
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : 'Unable to start the demo session.');
    } finally {
      setPendingPersona(null);
    }
  }

  async function createTester(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setIsCreatingTester(true);
    setError(null);
    try {
      await createTesterAccount(testerName);
      navigate('/locations', { replace: true });
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : 'Unable to create the tester account.');
    } finally {
      setIsCreatingTester(false);
    }
  }

  return (
    <main className="hb-login">
      <aside className="hb-login-photo" aria-label="UConn campus dining café">
        <div className="hb-login-photo-copy">
          <p className="hb-photo-credit"><a href="https://dining.uconn.edu/uc-cafes/" target="_blank" rel="noreferrer">UConn Dining Services · campus cafés</a></p>
          <h1>Good food.<br />Between everything.</h1>
          <p>Find a campus favorite, make it yours, and pick it up when it fits your day.</p>
        </div>
      </aside>
      <section className="hb-login-panel">
        <div className="hb-login-content">
          <p className="hb-login-kicker">University of Connecticut · Storrs</p>
          <h2 className="hb-login-title">Welcome to HuskyBite</h2>
          <p className="hb-login-lede">Choose a demo view to explore ordering and pickup around campus.</p>

          <div className="hb-login-options">
            {DEMO_OPTIONS.map(({ persona, mark, title, detail, action }) => (
              <button key={persona} type="button" onClick={() => void enterDemo(persona)} disabled={pendingPersona !== null || isCreatingTester} className="hb-login-option">
                <span className="hb-login-icon" aria-hidden="true">{mark}</span>
                <span className="hb-login-option-label">{title}</span>
                <span className="hb-login-option-description">{detail}</span>
                <span className="hb-login-option-action">{pendingPersona === persona ? 'Opening view…' : action} →</span>
              </button>
            ))}
          </div>

          <form onSubmit={(event) => void createTester(event)} className="hb-tester-panel">
            <h2>Try it with your own name</h2>
            <p>Create a demo student account or resume one by entering the same name. No email or password required.</p>
            <label htmlFor="tester-name" className="sr-only">Name shown on orders</label>
            <div className="hb-tester-form">
              <input id="tester-name" value={testerName} onChange={(event) => setTesterName(event.target.value)} minLength={2} maxLength={60} autoComplete="name" required placeholder="Name shown on your orders" disabled={isCreatingTester || pendingPersona !== null} />
              <button type="submit" className="hb-button-navy" disabled={isCreatingTester || pendingPersona !== null || testerName.trim().length < 2}>{isCreatingTester ? 'Starting…' : 'Start ordering'}</button>
            </div>
          </form>

          {error && <div role="alert" className="hb-alert mt-4">{error}</div>}
          <p className="hb-login-footnote">Demo access only. HuskyBucks and orders in this project are simulated and are not connected to real campus payments.</p>
        </div>
      </section>
    </main>
  );
}
