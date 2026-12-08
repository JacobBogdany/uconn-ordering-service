import { useState, type FormEvent } from 'react';
import { useNavigate } from 'react-router-dom';
import { useDemo } from '../context/DemoContext';
import type { ViewRole } from '../types';

type StudentMode = 'signin' | 'signup';

export default function DemoLoginPage() {
  const { loginWithCredentials, registerStudentAccount } = useDemo();
  const navigate = useNavigate();

  const [roleTab, setRoleTab] = useState<ViewRole>('student');
  const [studentMode, setStudentMode] = useState<StudentMode>('signin');
  const [displayName, setDisplayName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  function switchRoleTab(nextRole: ViewRole) {
    setRoleTab(nextRole);
    setError(null);
    if (nextRole === 'staff') {
      setStudentMode('signin');
    }
  }

  function switchStudentMode(nextMode: StudentMode) {
    setStudentMode(nextMode);
    setError(null);
  }

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSubmitting(true);
    setError(null);
    try {
      if (roleTab === 'student' && studentMode === 'signup') {
        await registerStudentAccount(displayName, email, password);
        navigate('/locations', { replace: true });
      } else {
        await loginWithCredentials(email, password, roleTab);
        navigate(roleTab === 'staff' ? '/staff/kds' : '/locations', { replace: true });
      }
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : 'Unable to sign in.');
    } finally {
      setSubmitting(false);
    }
  }

  const isStudentSignup = roleTab === 'student' && studentMode === 'signup';

  return (
    <main className="min-h-screen bg-gradient-to-b from-blue-950 via-blue-900 to-slate-50 px-4 py-12 sm:py-20">
      <section className="mx-auto max-w-md">
        <div className="mb-8 text-center text-white">
          <div className="mb-3 text-5xl" aria-hidden="true">🐾</div>
          <p className="text-sm font-semibold uppercase tracking-[0.2em] text-blue-200">UConn Campus Dining</p>
          <h1 className="mt-2 text-4xl font-extrabold tracking-tight sm:text-5xl">HuskyBite</h1>
          <p className="mx-auto mt-3 max-w-sm text-sm text-blue-100">
            Sign in to order campus dining or manage the kitchen queue.
          </p>
        </div>

        <div className="rounded-3xl border border-white/70 bg-white p-6 shadow-xl sm:p-8">
          {/* Role Switcher */}
          <div className="grid grid-cols-2 gap-2 rounded-2xl bg-slate-100 p-1" role="tablist" aria-label="Account role">
            <button
              type="button"
              role="tab"
              aria-selected={roleTab === 'student'}
              onClick={() => switchRoleTab('student')}
              className={`rounded-xl py-2.5 text-sm font-semibold transition ${
                roleTab === 'student'
                  ? 'bg-white text-blue-950 shadow-sm'
                  : 'text-slate-600 hover:text-slate-900'
              }`}
            >
              🎓 Student
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={roleTab === 'staff'}
              onClick={() => switchRoleTab('staff')}
              className={`rounded-xl py-2.5 text-sm font-semibold transition ${
                roleTab === 'staff'
                  ? 'bg-white text-blue-950 shadow-sm'
                  : 'text-slate-600 hover:text-slate-900'
              }`}
            >
              🍽️ Admin / Worker
            </button>
          </div>

          {roleTab === 'student' ? (
            <div className="mt-5 flex items-center justify-between border-b border-slate-100 pb-3">
              <h2 className="text-lg font-bold text-blue-950">
                {isStudentSignup ? 'Create student account' : 'Student sign in'}
              </h2>
              <button
                type="button"
                onClick={() => switchStudentMode(isStudentSignup ? 'signin' : 'signup')}
                className="text-xs font-semibold text-blue-700 hover:text-blue-900 hover:underline"
              >
                {isStudentSignup ? 'Already have an account? Sign in' : 'New here? Create account'}
              </button>
            </div>
          ) : (
            <div className="mt-5 border-b border-slate-100 pb-3">
              <h2 className="text-lg font-bold text-blue-950">Admin / Worker sign in</h2>
              <p className="mt-1 text-xs text-slate-500">
                Staff accounts are provisioned by the administrator in Supabase.
              </p>
            </div>
          )}

          <form onSubmit={(event) => void handleSubmit(event)} className="mt-5 space-y-4">
            {isStudentSignup && (
              <div>
                <label htmlFor="auth-name" className="block text-sm font-semibold text-slate-700">
                  Full name
                </label>
                <input
                  id="auth-name"
                  type="text"
                  value={displayName}
                  onChange={(event) => setDisplayName(event.target.value)}
                  minLength={2}
                  maxLength={60}
                  autoComplete="name"
                  required
                  placeholder="e.g. Alex Husky"
                  disabled={submitting}
                  className="mt-1.5 w-full rounded-xl border border-slate-300 px-4 py-2.5 text-sm text-slate-900 outline-none focus:border-blue-600 focus:ring-2 focus:ring-blue-100"
                />
              </div>
            )}

            <div>
              <label htmlFor="auth-email" className="block text-sm font-semibold text-slate-700">
                Email
              </label>
              <input
                id="auth-email"
                type="email"
                value={email}
                onChange={(event) => setEmail(event.target.value)}
                autoComplete="email"
                required
                placeholder={roleTab === 'staff' ? 'admin@uconn.edu' : 'student@uconn.edu'}
                disabled={submitting}
                className="mt-1.5 w-full rounded-xl border border-slate-300 px-4 py-2.5 text-sm text-slate-900 outline-none focus:border-blue-600 focus:ring-2 focus:ring-blue-100"
              />
            </div>

            <div>
              <label htmlFor="auth-password" className="block text-sm font-semibold text-slate-700">
                Password
              </label>
              <input
                id="auth-password"
                type="password"
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                minLength={isStudentSignup ? 6 : 1}
                maxLength={128}
                autoComplete={isStudentSignup ? 'new-password' : 'current-password'}
                required
                placeholder={isStudentSignup ? 'At least 6 characters' : 'Enter your password'}
                disabled={submitting}
                className="mt-1.5 w-full rounded-xl border border-slate-300 px-4 py-2.5 text-sm text-slate-900 outline-none focus:border-blue-600 focus:ring-2 focus:ring-blue-100"
              />
            </div>

            {error && (
              <p role="alert" className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
                {error}
              </p>
            )}

            <button
              type="submit"
              disabled={submitting}
              className={`w-full rounded-xl py-3 text-sm font-semibold text-white shadow-sm transition disabled:cursor-wait disabled:opacity-70 ${
                roleTab === 'staff'
                  ? 'bg-amber-600 hover:bg-amber-700'
                  : 'bg-blue-800 hover:bg-blue-900'
              }`}
            >
              {submitting
                ? 'Please wait…'
                : isStudentSignup
                  ? 'Create Student Account'
                  : roleTab === 'staff'
                    ? 'Sign in as Admin / Worker'
                    : 'Sign in as Student'}
            </button>
          </form>
        </div>
      </section>
    </main>
  );
}
