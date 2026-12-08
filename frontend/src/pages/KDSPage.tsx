import { useCallback, useEffect, useRef, useState } from 'react';
import { useDemo } from '../context/DemoContext';
import type { Order, OrderStatus } from '../types';

const API_BASE_URL = (import.meta.env.VITE_API_URL ?? 'http://localhost:8000').replace(/\/$/, '');
type QueueResponse = { received: Order[]; prepping: Order[]; ready: Order[] };

function applyPendingMutations(orders: Order[], pending: Map<string, OrderStatus>): Order[] {
  if (pending.size === 0) return orders;
  return orders
    .filter((order) => !['COMPLETED', 'CANCELLED'].includes(pending.get(order.order_id) ?? ''))
    .map((order) => {
      const pendingStatus = pending.get(order.order_id);
      return pendingStatus ? { ...order, status: pendingStatus } : order;
    });
}

function timeElapsed(createdAt: string): string {
  const diff = Math.floor((Date.now() - new Date(createdAt).getTime()) / 60000);
  return diff < 1 ? 'just now' : `${diff}m ago`;
}

function OrderCard({ order, onAdvance, onCancel, busy }: { order: Order; onAdvance: () => void; onCancel: () => void; busy: boolean }) {
  const action: Partial<Record<OrderStatus, string>> = { RECEIVED: 'Start Prepping', PREPPING: 'Mark Ready', READY: 'Complete / Hand Off' };
  return (
    <article className="hb-kds-card">
      <div className="mb-3 flex items-start justify-between gap-3"><div><div className="hb-kds-code">{order.pickup_code}</div><div className="mt-1 text-xs font-semibold text-gray-700">{order.customer_name ?? 'Student'}</div></div><div className="hb-kds-meta text-right"><div>{timeElapsed(order.created_at)}</div><div className="mt-1">{order.location_name}</div></div></div>
      <div className="mb-3">{order.items.map((item) => <div key={item.id} className="hb-kds-line"><span className="font-bold">{item.quantity}× {item.item_name}</span>{item.selected_options.length > 0 && <div className="mt-1 text-[10px] text-gray-500">{item.selected_options.map((option) => option.name).join(' · ')}</div>}{item.notes && <div className="mt-1 text-[10px] text-gray-700"><strong>Note:</strong> {item.notes}</div>}</div>)}</div>
      {action[order.status] && <div className="flex flex-col gap-2">
        <button disabled={busy} onClick={onAdvance} className="hb-kds-action disabled:opacity-60">{busy ? 'Updating…' : action[order.status]}</button>
        {order.status === 'RECEIVED' && <button disabled={busy} onClick={onCancel} className="hb-kds-cancel disabled:opacity-60">Cancel pending order</button>}
      </div>}
    </article>
  );
}

function Column({ title, color, orders, busyIds, onAdvance, onCancel }: { title: string; color: string; orders: Order[]; busyIds: Set<string>; onAdvance: (orderId: string) => void; onCancel: (orderId: string) => void }) {
  return <section className={`hb-kds-column ${color}`}><div className="hb-kds-column-heading"><span>{title}</span><span className="hb-kds-count">{orders.length}</span></div>{orders.length ? orders.map((order) => <OrderCard key={order.order_id} order={order} busy={busyIds.has(order.order_id)} onAdvance={() => onAdvance(order.order_id)} onCancel={() => onCancel(order.order_id)} />) : <p className="py-7 text-center text-xs text-gray-500">Nothing in this stage</p>}</section>;
}

export default function KDSPage() {
  const { orders: mockOrders, advanceOrderStatus, cancelOrder, locations, demoAuth } = useDemo();
  const [locationFilter, setLocationFilter] = useState('');
  const [queue, setQueue] = useState<Order[]>([]);
  const [busyIds, setBusyIds] = useState<Set<string>>(() => new Set());
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [lastRefreshedAt, setLastRefreshedAt] = useState<Date>(() => new Date());
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  useEffect(() => {
    const selectionIsValid = locations.some((location) => location.id === locationFilter && location.ordering_ready);
    if (selectionIsValid) return;
    setLocationFilter(locations.find((location) => location.ordering_ready)?.id ?? '');
  }, [locations, locationFilter]);

  const mockOrdersRef = useRef(mockOrders);
  useEffect(() => {
    mockOrdersRef.current = mockOrders;
  }, [mockOrders]);

  const pollSeqRef = useRef(0);
  const mutationEpochRef = useRef(0);
  const inFlightPollRef = useRef(false);
  const pendingMutationsRef = useRef<Map<string, OrderStatus>>(new Map());

  const loadQueue = useCallback(async (force = false) => {
    if (!demoAuth || !locationFilter) {
      setQueue([]);
      return;
    }
    if (!force && inFlightPollRef.current) return;

    const seq = ++pollSeqRef.current;
    const epochAtStart = mutationEpochRef.current;
    inFlightPollRef.current = true;
    setIsRefreshing(true);

    try {
      const url = `${API_BASE_URL}/api/orders/queue?location_id=${encodeURIComponent(locationFilter)}`;
      const response = await fetch(url, {
        headers: { Authorization: `Bearer ${demoAuth.access_token}` },
      });

      if (seq !== pollSeqRef.current) return;

      if (response.status === 503) {
        if (epochAtStart !== mutationEpochRef.current) return;
        const local = mockOrdersRef.current.filter(
          (order) =>
            order.location_id === locationFilter &&
            ['RECEIVED', 'PREPPING', 'READY'].includes(order.status)
        );
        setQueue(applyPendingMutations(local, pendingMutationsRef.current));
      } else if (!response.ok) {
        throw new Error(`Queue refresh failed (${response.status}).`);
      } else {
        const result = await response.json() as QueueResponse;
        if (seq !== pollSeqRef.current) return;
        if (epochAtStart !== mutationEpochRef.current) return;
        const serverOrders = [...result.received, ...result.prepping, ...result.ready];
        setQueue(applyPendingMutations(serverOrders, pendingMutationsRef.current));
      }

      setLastRefreshedAt(new Date());
      setError(null);
    } catch (cause) {
      if (seq === pollSeqRef.current) {
        setError(cause instanceof Error ? cause.message : 'Unable to refresh the queue.');
      }
    } finally {
      if (seq === pollSeqRef.current) {
        inFlightPollRef.current = false;
        setIsRefreshing(false);
      }
    }
  }, [demoAuth, locationFilter]);

  useEffect(() => {
    let ignore = false;
    const run = async (force = false) => {
      if (!ignore) await loadQueue(force);
    };
    // Immediate refresh on mount / filter change
    void run(true);
    // Periodic refresh every 5 seconds (skips if a poll is already in flight)
    const timer = window.setInterval(() => void run(false), 5000);
    return () => {
      ignore = true;
      window.clearInterval(timer);
    };
  }, [loadQueue]);

  async function advance(orderId: string) {
    const order = queue.find((item) => item.order_id === orderId);
    if (!order || !demoAuth || busyIds.has(orderId)) return;
    const next: Partial<Record<OrderStatus, OrderStatus>> = { RECEIVED: 'PREPPING', PREPPING: 'READY', READY: 'COMPLETED' };
    const nextStatus = next[order.status];
    if (!nextStatus) return;

    // Mark mutation epoch & pending status so any in-flight poll cannot revert this card
    mutationEpochRef.current += 1;
    pendingMutationsRef.current.set(orderId, nextStatus);

    // Optimistic UI update: instantly update status or remove completed order
    if (nextStatus === 'COMPLETED') {
      setQueue((prev) => prev.filter((item) => item.order_id !== orderId));
    } else {
      setQueue((prev) =>
        prev.map((item) => (item.order_id === orderId ? { ...item, status: nextStatus } : item))
      );
    }
    // Also advance in context / localStorage immediately
    advanceOrderStatus(orderId);

    setBusyIds((prev) => new Set(prev).add(orderId));
    try {
      const response = await fetch(`${API_BASE_URL}/api/orders/${encodeURIComponent(orderId)}/status`, {
        method: 'PATCH',
        headers: {
          Authorization: `Bearer ${demoAuth.access_token}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ status: nextStatus }),
      });
      if (response.status === 503) {
        // Mock fallback already applied optimistically
      } else if (!response.ok) {
        throw new Error(`Order update failed (${response.status}).`);
      }
      setError(null);
    } catch (cause) {
      // Revert only this order on failure
      setQueue((prev) => {
        if (nextStatus === 'COMPLETED') {
          return prev.some((item) => item.order_id === orderId) ? prev : [...prev, order];
        }
        return prev.map((item) => (item.order_id === orderId ? { ...item, status: order.status } : item));
      });
      setError(cause instanceof Error ? cause.message : 'Unable to update the order.');
    } finally {
      pendingMutationsRef.current.delete(orderId);
      mutationEpochRef.current += 1;
      setBusyIds((prev) => {
        const nextSet = new Set(prev);
        nextSet.delete(orderId);
        return nextSet;
      });
    }
  }

  async function cancelPending(orderId: string) {
    const order = queue.find((item) => item.order_id === orderId);
    if (!order || order.status !== 'RECEIVED' || !demoAuth || busyIds.has(orderId)) return;
    if (!window.confirm(`Cancel order ${order.pickup_code}? The student will be refunded if they paid with HuskyBucks.`)) return;

    setNotice(null);
    mutationEpochRef.current += 1;
    pendingMutationsRef.current.set(orderId, 'CANCELLED');
    setQueue((prev) => prev.filter((item) => item.order_id !== orderId));
    setBusyIds((prev) => new Set(prev).add(orderId));
    try {
      const response = await fetch(`${API_BASE_URL}/api/orders/${encodeURIComponent(orderId)}/status`, {
        method: 'PATCH',
        headers: { Authorization: `Bearer ${demoAuth.access_token}`, 'Content-Type': 'application/json' },
        body: JSON.stringify({ status: 'CANCELLED' }),
      });
      if (response.status === 503) {
        cancelOrder(orderId);
        setNotice(`Order ${order.pickup_code} cancelled in demo mode. The local HuskyBucks balance was updated when applicable.`);
      } else if (!response.ok) {
        throw new Error(`Order cancellation failed (${response.status}).`);
      } else {
        const result = await response.json() as { refunded_amount?: number };
        const refunded = Number(result.refunded_amount ?? 0);
        setNotice(refunded > 0
          ? `Order ${order.pickup_code} cancelled. $${refunded.toFixed(2)} HuskyBucks refunded.`
          : `Order ${order.pickup_code} cancelled. No HuskyBucks refund was reported for this payment method.`);
      }
      setError(null);
    } catch (cause) {
      pendingMutationsRef.current.delete(orderId);
      setQueue((prev) => prev.some((item) => item.order_id === orderId) ? prev : [...prev, order]);
      setError(cause instanceof Error ? cause.message : 'Unable to cancel the order.');
    } finally {
      pendingMutationsRef.current.delete(orderId);
      mutationEpochRef.current += 1;
      setBusyIds((prev) => { const nextSet = new Set(prev); nextSet.delete(orderId); return nextSet; });
    }
  }

  const received = queue.filter((order) => order.status === 'RECEIVED');
  const prepping = queue.filter((order) => order.status === 'PREPPING');
  const ready = queue.filter((order) => order.status === 'READY');

  return (
    <div>
      <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
        <div>
          <p className="hb-eyebrow">Operator workspace</p>
          <h1 className="hb-page-title">Order queue</h1>
          <p className="hb-page-description">Updates every 5 seconds · Last checked {lastRefreshedAt.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}</p>
        </div>
        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={() => void loadQueue(true)}
            disabled={isRefreshing}
            className="hb-header-pill disabled:opacity-50"
            aria-label="Refresh orders"
          >
            <span>{isRefreshing ? 'Updating…' : 'Refresh queue'}</span>
          </button>
          <label className="sr-only" htmlFor="operator-location">Choose operating location</label>
          <select
            id="operator-location"
            value={locationFilter}
            onChange={(event) => setLocationFilter(event.target.value)}
            className="hb-header-pill"
          >
            {!locationFilter && <option value="">Choose a location</option>}
            {locations.filter((location) => location.ordering_ready).map((location) => (
              <option key={location.id} value={location.id}>{location.name}</option>
            ))}
          </select>
        </div>
      </div>
      {error && <p role="alert" className="mb-4 rounded-lg bg-red-50 p-3 text-sm text-red-700">{error}</p>}
      {notice && <p role="status" className="mb-4 rounded-lg bg-emerald-50 p-3 text-sm font-medium text-emerald-800">{notice}</p>}
      {!locationFilter ? (
        <div className="hb-empty-panel">
          <h2>No order-ready locations</h2>
          <p>Choose a location after its menu is configured.</p>
        </div>
      ) : queue.length === 0 ? (
        <div className="hb-empty-panel">
          <h2>No active orders</h2>
          <p>New orders for this location will appear here.</p>
        </div>
      ) : (
        <div className="hb-kds-board">
          <Column title="New Orders" orders={received} color="border-blue-400" busyIds={busyIds} onAdvance={advance} onCancel={cancelPending} />
          <Column title="In Preparation" orders={prepping} color="border-orange-400" busyIds={busyIds} onAdvance={advance} onCancel={cancelPending} />
          <Column title="Ready for Pickup" orders={ready} color="border-green-500" busyIds={busyIds} onAdvance={advance} onCancel={cancelPending} />
        </div>
      )}
    </div>
  );
}
