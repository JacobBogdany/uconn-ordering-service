import { useState } from 'react';
import { Link } from 'react-router-dom';
import { useDemo } from '../context/DemoContext';

const TOP_UP_AMOUNTS = [10, 25, 50] as const;

export default function StudentSettingsPanel({ onClose }: { onClose: () => void }) {
  const { session, depositDemoFunds } = useDemo();
  const [busyAmount, setBusyAmount] = useState<number | null>(null);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  async function addFunds(amount: typeof TOP_UP_AMOUNTS[number]) {
    setBusyAmount(amount);
    setMessage(null);
    setError(null);
    try {
      await depositDemoFunds(amount);
      setMessage(`$${amount} demo funds added to your HuskyBucks balance.`);
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : 'Unable to add demo funds.');
    } finally {
      setBusyAmount(null);
    }
  }

  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center bg-slate-950/45 p-0 sm:items-center sm:p-4" onMouseDown={(event) => { if (event.target === event.currentTarget) onClose(); }}>
      <section role="dialog" aria-modal="true" aria-labelledby="settings-title" className="w-full max-w-md rounded-t-3xl bg-white p-5 shadow-2xl sm:rounded-3xl sm:p-6">
        <div className="flex items-start justify-between gap-4">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-blue-600">Student account</p>
            <h2 id="settings-title" className="mt-1 text-2xl font-black text-blue-950">Settings</h2>
          </div>
          <button type="button" onClick={onClose} aria-label="Close settings" className="rounded-full px-3 py-1 text-xl text-gray-500 hover:bg-gray-100">×</button>
        </div>

        <div className="mt-5 rounded-2xl bg-green-50 p-4">
          <p className="text-sm font-medium text-green-900">HuskyBucks balance</p>
          <p className="mt-1 text-3xl font-black text-green-800">${session.huskybucks_balance.toFixed(2)}</p>
          <p className="mt-1 text-xs text-green-800">Demo funds only. No payment is collected.</p>
        </div>

        <div className="mt-5">
          <h3 className="font-bold text-gray-900">Add demo funds</h3>
          <p className="mt-1 text-sm text-gray-500">Choose a simulated top-up amount.</p>
          <div className="mt-3 grid grid-cols-3 gap-2">
            {TOP_UP_AMOUNTS.map((amount) => (
              <button key={amount} type="button" disabled={busyAmount !== null} onClick={() => void addFunds(amount)} className="rounded-xl border border-blue-200 bg-white px-3 py-3 font-bold text-blue-800 hover:border-blue-500 hover:bg-blue-50 disabled:opacity-50">
                {busyAmount === amount ? 'Adding…' : `+$${amount}`}
              </button>
            ))}
          </div>
        </div>

        {message && <p role="status" className="mt-3 rounded-lg bg-green-50 p-3 text-sm text-green-800">{message}</p>}
        {error && <p role="alert" className="mt-3 rounded-lg bg-red-50 p-3 text-sm text-red-700">{error}</p>}

        <Link to="/orders/history" onClick={onClose} className="mt-5 flex items-center justify-between rounded-xl border border-gray-200 px-4 py-3 text-sm font-semibold text-gray-800 hover:bg-gray-50">
          <span>Order history</span><span aria-hidden="true">→</span>
        </Link>
      </section>
    </div>
  );
}
