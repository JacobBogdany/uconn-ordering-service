import { useState, type FormEvent } from 'react';
import { useNavigate } from 'react-router-dom';
import { useDemo } from '../context/DemoContext';
import type { PresetDemoPersona } from '../types';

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
    <main className="min-h-screen bg-gradient-to-b from-blue-950 via-blue-900 to-slate-50 px-4 py-12 sm:py-20">
      <section className="mx-auto max-w-3xl">
        <div className="mb-10 text-center text-white">
          <div className="mb-3 text-5xl" aria-hidden="true">🐾</div>
          <p className="text-sm font-semibold uppercase tracking-[0.2em] text-blue-200">UConn Campus Dining</p>
          <h1 className="mt-2 text-4xl font-extrabold tracking-tight sm:text-5xl">Welcome to HuskyBite</h1>
          <p className="mx-auto mt-4 max-w-xl text-blue-100">
            Choose a demo account to explore the student ordering experience or the dining operator workspace.
          </p>
        </div>

        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          <button
            type="button"
            onClick={() => void enterDemo('student')}
            disabled={pendingPersona !== null || isCreatingTester}
            className="group rounded-3xl border border-white/70 bg-white p-6 text-left shadow-xl transition hover:-translate-y-1 hover:shadow-2xl disabled:cursor-wait disabled:opacity-70 sm:p-8"
          >
            <span className="mb-5 flex h-12 w-12 items-center justify-center rounded-2xl bg-blue-100 text-2xl" aria-hidden="true">🎓</span>
            <span className="block text-xl font-bold text-blue-950">Log in as Student</span>
            <span className="mt-2 block text-sm leading-6 text-slate-600">Browse campus menus, customize an order, and follow it to pickup.</span>
            <span className="mt-6 inline-flex rounded-full bg-blue-800 px-4 py-2 text-sm font-semibold text-white group-hover:bg-blue-900">
              {pendingPersona === 'student' ? 'Signing in…' : 'Open student view'}
            </span>
          </button>

          <button
            type="button"
            onClick={() => void enterDemo('student2')}
            disabled={pendingPersona !== null || isCreatingTester}
            className="group rounded-3xl border border-white/70 bg-white p-6 text-left shadow-xl transition hover:-translate-y-1 hover:shadow-2xl disabled:cursor-wait disabled:opacity-70 sm:p-8"
          >
            <span className="mb-5 flex h-12 w-12 items-center justify-center rounded-2xl bg-violet-100 text-2xl" aria-hidden="true">🧑‍🎓</span>
            <span className="block text-xl font-bold text-blue-950">Log in as Student 2</span>
            <span className="mt-2 block text-sm leading-6 text-slate-600">A separate student account with its own demo profile and balance.</span>
            <span className="mt-6 inline-flex rounded-full bg-violet-700 px-4 py-2 text-sm font-semibold text-white group-hover:bg-violet-800">
              {pendingPersona === 'student2' ? 'Signing in…' : 'Open second student view'}
            </span>
          </button>

          <button
            type="button"
            onClick={() => void enterDemo('operator')}
            disabled={pendingPersona !== null || isCreatingTester}
            className="group rounded-3xl border border-white/70 bg-white p-6 text-left shadow-xl transition hover:-translate-y-1 hover:shadow-2xl disabled:cursor-wait disabled:opacity-70 sm:p-8"
          >
            <span className="mb-5 flex h-12 w-12 items-center justify-center rounded-2xl bg-amber-100 text-2xl" aria-hidden="true">🍽️</span>
            <span className="block text-xl font-bold text-blue-950">Log in as Operator</span>
            <span className="mt-2 block text-sm leading-6 text-slate-600">Manage incoming orders and update item availability for a venue.</span>
            <span className="mt-6 inline-flex rounded-full bg-amber-500 px-4 py-2 text-sm font-semibold text-amber-950 group-hover:bg-amber-400">
              {pendingPersona === 'operator' ? 'Signing in…' : 'Open operator view'}
            </span>
          </button>
        </div>

        <form onSubmit={(event) => void createTester(event)} className="mx-auto mt-6 max-w-2xl rounded-3xl border border-white/70 bg-white p-6 shadow-xl sm:p-8">
          <div className="flex items-start gap-4">
            <span className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-emerald-100 text-2xl" aria-hidden="true">✨</span>
            <div>
              <h2 className="text-xl font-bold text-blue-950">Create or resume a tester account</h2>
              <p className="mt-1 text-sm leading-6 text-slate-600">Enter a name to create a student profile, or enter an existing name to sign back into that account. No email or password needed.</p>
            </div>
          </div>
          <label htmlFor="tester-name" className="mt-5 block text-sm font-semibold text-slate-700">Name shown on your orders</label>
          <div className="mt-2 flex flex-col gap-3 sm:flex-row">
            <input
              id="tester-name"
              value={testerName}
              onChange={(event) => setTesterName(event.target.value)}
              minLength={2}
              maxLength={60}
              autoComplete="name"
              required
              className="min-w-0 flex-1 rounded-xl border border-slate-300 px-4 py-3 text-sm text-slate-900 outline-none focus:border-blue-600 focus:ring-2 focus:ring-blue-100"
              placeholder="e.g. Alex Husky"
              disabled={isCreatingTester || pendingPersona !== null}
            />
            <button
              type="submit"
              disabled={isCreatingTester || pendingPersona !== null || testerName.trim().length < 2}
              className="rounded-xl bg-emerald-700 px-5 py-3 text-sm font-bold text-white transition hover:bg-emerald-800 disabled:cursor-wait disabled:opacity-60"
            >
              {isCreatingTester ? 'Creating account…' : 'Create and start ordering'}
            </button>
          </div>
        </form>

        {error && (
          <div role="alert" className="mx-auto mt-6 max-w-2xl rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-800">
            {error}
          </div>
        )}

        <p className="mt-8 text-center text-xs text-blue-100">Demo access only · No real campus payments are processed</p>
      </section>
    </main>
  );
}
