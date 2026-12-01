import { useCallback, useEffect, useState } from 'react';
import { useDemo } from '../context/DemoContext';
import type { Location, Order, OrderStatus } from '../types';

type Period = '7d' | '30d' | 'all' | 'custom';
type Filters = { from: string; to: string; locationId: string; period: Period };
const API_BASE_URL = (import.meta.env.VITE_API_URL ?? 'http://localhost:8000').replace(/\/$/, '');
const STATUS_LABEL: Record<OrderStatus, string> = {
  RECEIVED: 'Received', PREPPING: 'Preparing', READY: 'Ready', COMPLETED: 'Picked up', CANCELLED: 'Cancelled',
};

function localDate(daysAgo = 0) {
  const date = new Date();
  date.setDate(date.getDate() - daysAgo);
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
}

function dateRange(period: '7d' | '30d') {
  const days = period === '7d' ? 6 : 29;
  return { from: localDate(days), to: localDate() };
}

function formatDate(iso: string) {
  return new Date(iso).toLocaleString([], { month: 'short', day: 'numeric', year: 'numeric', hour: 'numeric', minute: '2-digit' });
}

export default function OperatorOrderHistoryPage() {
  const { demoAuth, locations } = useDemo();
  const [period, setPeriod] = useState<Period>('7d');
  const [draftFrom, setDraftFrom] = useState(() => dateRange('7d').from);
  const [draftTo, setDraftTo] = useState(() => localDate());
  const [draftLocation, setDraftLocation] = useState('');
  const [filters, setFilters] = useState<Filters>(() => ({ ...dateRange('7d'), locationId: '', period: '7d' }));
  const [orders, setOrders] = useState<Order[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const loadHistory = useCallback(async () => {
    if (!demoAuth || demoAuth.role !== 'staff') return;
    setLoading(true);
    setError(null);
    const params = new URLSearchParams();
    if (filters.period !== 'all') {
      if (filters.from) params.set('date_from', filters.from);
      if (filters.to) params.set('date_to', filters.to);
    }
    if (filters.locationId) params.set('location_id', filters.locationId);
    try {
      const response = await fetch(`${API_BASE_URL}/api/orders/history?${params}`, {
        headers: { Authorization: `Bearer ${demoAuth.access_token}` },
      });
      if (!response.ok) throw new Error(`Order history could not be loaded (${response.status}).`);
      const data = await response.json() as Order[];
      if (!Array.isArray(data)) throw new Error('The server returned an invalid order history.');
      setOrders(data);
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : 'Order history could not be loaded.');
    } finally {
      setLoading(false);
    }
  }, [demoAuth, filters]);

  useEffect(() => { void loadHistory(); }, [loadHistory]);

  function choosePeriod(next: Period) {
    setPeriod(next);
    if (next === '7d' || next === '30d') {
      const range = dateRange(next);
      setDraftFrom(range.from);
      setDraftTo(range.to);
      setFilters({ ...range, locationId: draftLocation, period: next });
    } else if (next === 'all') {
      setFilters({ from: '', to: '', locationId: draftLocation, period: next });
    }
  }

  function applyFilters() {
    if (draftFrom && draftTo && draftFrom > draftTo) {
      setError('Start date must be on or before end date.');
      return;
    }
    setFilters({ from: draftFrom, to: draftTo, locationId: draftLocation, period: 'custom' });
    setPeriod('custom');
  }

  const total = orders.reduce((sum, order) => sum + order.total_amount, 0);
  const completed = orders.filter((order) => order.status === 'COMPLETED').length;

  return (
    <section className="mx-auto max-w-5xl">
      <div className="mb-6 flex flex-wrap items-end justify-between gap-3">
        <div>
          <p className="text-xs font-bold uppercase tracking-wider text-blue-600">Operations</p>
          <h1 className="mt-1 text-2xl font-black text-blue-950 sm:text-3xl">Order history</h1>
          <p className="mt-1 text-sm text-gray-500">Review demo orders by date and location.</p>
        </div>
        <button type="button" onClick={() => void loadHistory()} disabled={loading} className="rounded-xl border border-gray-200 bg-white px-4 py-2 text-sm font-semibold text-gray-700 hover:bg-gray-50 disabled:opacity-50">
          {loading ? 'Refreshing…' : 'Refresh'}
        </button>
      </div>

      <div className="mb-5 rounded-2xl border border-gray-100 bg-white p-4 shadow-sm sm:p-5">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="inline-flex rounded-xl bg-gray-100 p-1" aria-label="Date range">
            {([['7d', '7 days'], ['30d', '30 days'], ['all', 'All time'], ['custom', 'Custom']] as const).map(([value, label]) => (
              <button key={value} type="button" onClick={() => choosePeriod(value)} aria-pressed={period === value} className={`rounded-lg px-3 py-2 text-xs font-semibold transition sm:text-sm ${period === value ? 'bg-white text-blue-800 shadow-sm' : 'text-gray-500 hover:text-gray-800'}`}>
                {label}
              </button>
            ))}
          </div>
          <label className="flex items-center gap-2 text-sm text-gray-600">
            <span>Location</span>
            <select value={draftLocation} onChange={(event) => {
              const locationId = event.target.value;
              setDraftLocation(locationId);
              if (period !== 'custom') setFilters((current) => ({ ...current, locationId }));
            }} className="max-w-48 rounded-lg border border-gray-200 bg-white px-3 py-2 text-sm text-gray-800">
              <option value="">All locations</option>
              {locations.map((location: Location) => <option key={location.id} value={location.id}>{location.name}</option>)}
            </select>
          </label>
        </div>

        {period === 'custom' && (
          <div className="mt-4 flex flex-wrap items-end gap-3 border-t border-gray-100 pt-4">
            <label className="grid gap-1 text-xs font-semibold text-gray-500">From<input type="date" value={draftFrom} onChange={(event) => setDraftFrom(event.target.value)} className="rounded-lg border border-gray-200 px-3 py-2 text-sm font-normal text-gray-800" /></label>
            <label className="grid gap-1 text-xs font-semibold text-gray-500">Through<input type="date" value={draftTo} onChange={(event) => setDraftTo(event.target.value)} className="rounded-lg border border-gray-200 px-3 py-2 text-sm font-normal text-gray-800" /></label>
            <button type="button" onClick={applyFilters} className="rounded-lg bg-blue-700 px-4 py-2 text-sm font-semibold text-white hover:bg-blue-800">Apply filters</button>
          </div>
        )}
      </div>

      <div className="mb-5 grid grid-cols-2 gap-3 sm:grid-cols-3">
        <div className="rounded-2xl bg-blue-900 p-4 text-white"><p className="text-xs text-blue-200">Orders in range</p><p className="mt-1 text-2xl font-black">{orders.length}</p></div>
        <div className="rounded-2xl border border-gray-100 bg-white p-4"><p className="text-xs text-gray-500">Picked up</p><p className="mt-1 text-2xl font-black text-gray-900">{completed}</p></div>
        <div className="col-span-2 rounded-2xl border border-gray-100 bg-white p-4 sm:col-span-1"><p className="text-xs text-gray-500">Demo order total</p><p className="mt-1 text-2xl font-black text-green-700">${total.toFixed(2)}</p></div>
      </div>

      {error && <p role="alert" className="mb-4 rounded-xl bg-red-50 p-3 text-sm text-red-700">{error}</p>}
      <div className="overflow-hidden rounded-2xl border border-gray-100 bg-white shadow-sm">
        <div className="hidden grid-cols-[1.1fr_1fr_1.4fr_0.8fr_0.8fr] gap-3 border-b border-gray-100 bg-gray-50 px-5 py-3 text-xs font-bold uppercase tracking-wide text-gray-500 sm:grid">
          <span>Order</span><span>Date</span><span>Items</span><span>Status</span><span className="text-right">Total</span>
        </div>
        {loading && orders.length === 0 ? <p className="p-10 text-center text-sm text-gray-500">Loading orders…</p> : orders.length === 0 ? (
          <p className="p-10 text-center text-sm text-gray-500">No orders in this date range.</p>
        ) : orders.map((order) => (
          <article key={order.order_id} className="grid gap-2 border-b border-gray-100 px-4 py-4 last:border-b-0 sm:grid-cols-[1.1fr_1fr_1.4fr_0.8fr_0.8fr] sm:items-center sm:gap-3 sm:px-5">
            <div><p className="font-black text-blue-900">{order.pickup_code}</p><p className="text-xs text-gray-500">{order.customer_name ?? 'Student'} · {order.location_name}</p></div>
            <time className="text-xs text-gray-500 sm:text-sm" dateTime={order.created_at}>{formatDate(order.created_at)}</time>
            <p className="text-sm text-gray-700">{order.items.map((item) => `${item.quantity}× ${item.item_name}`).join(', ')}</p>
            <span className="w-fit rounded-full bg-gray-100 px-2.5 py-1 text-xs font-semibold text-gray-700">{STATUS_LABEL[order.status]}</span>
            <p className="font-bold text-gray-900 sm:text-right">${order.total_amount.toFixed(2)}</p>
          </article>
        ))}
      </div>
    </section>
  );
}
