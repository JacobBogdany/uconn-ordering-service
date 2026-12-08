import { useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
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
    <section className="mx-auto max-w-4xl">
      <div className="mb-6 flex items-end justify-between gap-3">
        <div>
          <p className="hb-eyebrow">Your account</p>
          <h1 className="hb-page-title">Order history</h1>
          <p className="hb-page-description">Past pickups and current orders placed from this student account.</p>
        </div>
        <button
          type="button"
          onClick={() => void refreshOrderHistory()}
          disabled={orderHistoryLoading}
          className="hb-header-pill disabled:opacity-50"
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
        <div className="hb-empty-panel">
          <p className="font-semibold text-gray-800">No orders yet</p>
          <p className="mt-1 text-sm text-gray-500">Orders you place will appear here.</p>
          <button onClick={() => navigate('/locations')} className="mt-4 text-sm font-semibold text-blue-700 hover:underline">Browse locations</button>
        </div>
      ) : (
        <div className="space-y-3">
          {orders.map((order) => (
            <article key={order.order_id} className="hb-history-card">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div>
                  <div className="text-lg font-black text-[#000e2f]">{order.pickup_code}</div>
                  <div className="mt-1 text-sm font-bold text-gray-800">{order.location_name}</div>
                  <time className="text-xs text-gray-500" dateTime={order.created_at}>{formatDate(order.created_at)}</time>
                </div>
                <div className="text-right">
                  <span className={`hb-history-status ${order.status === 'CANCELLED' ? 'cancelled' : ''}`}>{STATUS_LABEL[order.status]}</span>
                  <div className="mt-2 font-bold text-[#000e2f]">${order.total_amount.toFixed(2)}</div>
                </div>
              </div>
              <p className="mt-3 text-sm text-gray-600">
                {order.items.map((item) => `${item.quantity}× ${item.item_name}`).join(', ')}
              </p>
              <button
                type="button"
                onClick={() => navigate(`/order/${order.order_id}`)}
                className="mt-3 border-0 bg-transparent p-0 text-xs font-bold text-[#000e2f] hover:underline"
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
