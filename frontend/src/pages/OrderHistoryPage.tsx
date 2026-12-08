import { useEffect } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useDemo } from '../context/DemoContext';
import type { OrderStatus } from '../types';

const STATUS_LABEL: Record<OrderStatus, string> = {
  RECEIVED: 'Received',
  PREPPING: 'Being prepared',
  READY: 'Ready for pickup',
  COMPLETED: 'Picked up',
  CANCELLED: 'Cancelled',
};

function formatDate(iso: string) {
  return new Date(iso).toLocaleString([], {
    month: 'short', day: 'numeric', year: 'numeric', hour: 'numeric', minute: '2-digit',
  });
}

export default function OrderHistoryPage() {
  const { orders, orderHistoryLoading, orderHistoryError, refreshOrderHistory, refreshBalance } = useDemo();
  const navigate = useNavigate();

  useEffect(() => {
    void refreshOrderHistory();
    void refreshBalance();
    const timer = window.setInterval(() => {
      if (!document.hidden) void refreshOrderHistory(true);
    }, 15000);
    return () => window.clearInterval(timer);
  }, [refreshOrderHistory, refreshBalance]);

  return (
    <section className="mx-auto max-w-2xl">
      <div className="mb-5 flex items-center justify-between gap-3">
        <div>
          <Link to="/locations" className="text-sm font-semibold text-blue-700 hover:underline">← Back to dining</Link>
          <h1 className="mt-2 text-2xl font-black text-blue-950">Order history</h1>
          <p className="mt-1 text-sm text-gray-500">Your orders for this student account.</p>
        </div>
        <button
          type="button"
          onClick={() => void refreshOrderHistory()}
          disabled={orderHistoryLoading}
          className="rounded-lg border border-gray-200 bg-white px-3 py-2 text-sm font-semibold text-blue-800 hover:bg-blue-50 disabled:opacity-50"
        >
          {orderHistoryLoading ? 'Refreshing…' : 'Refresh'}
        </button>
      </div>

      {orderHistoryError && (
        <p role="status" className="mb-4 rounded-lg bg-amber-50 p-3 text-sm text-amber-800">{orderHistoryError}</p>
      )}

      {orderHistoryLoading && orders.length === 0 ? (
        <p className="py-12 text-center text-gray-500">Loading your orders…</p>
      ) : orders.length === 0 ? (
        <div className="rounded-2xl border border-dashed border-gray-300 bg-white px-6 py-12 text-center">
          <p className="font-semibold text-gray-800">No orders yet</p>
          <p className="mt-1 text-sm text-gray-500">Orders you place will appear here.</p>
          <button onClick={() => navigate('/locations')} className="mt-4 text-sm font-semibold text-blue-700 hover:underline">Browse locations</button>
        </div>
      ) : (
        <div className="space-y-3">
          {orders.map((order) => (
            <article key={order.order_id} className="rounded-2xl border border-gray-100 bg-white p-4 shadow-sm">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div>
                  <div className="text-lg font-black text-blue-900">{order.pickup_code}</div>
                  <div className="text-sm font-semibold text-gray-800">{order.location_name}</div>
                  <time className="text-xs text-gray-500" dateTime={order.created_at}>{formatDate(order.created_at)}</time>
                </div>
                <div className="text-right">
                  <div className="text-sm font-semibold text-gray-800">{STATUS_LABEL[order.status]}</div>
                  <div className="mt-1 font-bold text-blue-900">${order.total_amount.toFixed(2)}</div>
                </div>
              </div>
              <p className="mt-3 text-sm text-gray-600">
                {order.items.map((item) => `${item.quantity}× ${item.item_name}`).join(', ')}
              </p>
              <button
                type="button"
                onClick={() => navigate(`/order/${order.order_id}`)}
                className="mt-3 text-sm font-semibold text-blue-700 hover:underline"
              >
                View order details →
              </button>
            </article>
          ))}
        </div>
      )}
    </section>
  );
}
