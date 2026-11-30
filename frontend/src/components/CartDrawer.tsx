import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useDemo } from '../context/DemoContext';
import { formatMoney, MAX_QUANTITY_PER_LINE } from '../features/checkout/rules';

interface Props {
  onClose: () => void;
}

export default function CartDrawer({ onClose }: Props) {
  const {
    cart, session, cartTotal, cartLocationId, removeFromCart, updateCartQty, placeOrder, clearCart, locations, refreshBalance,
    cartQuote, cartQuoteLoading, cartPriceNotices, removeUnavailableLines,
  } = useDemo();
  const navigate = useNavigate();

  const [loading, setLoading] = useState(false);
  const [checkoutError, setCheckoutError] = useState('');

  // Show the server's current balance whenever the drawer opens.
  useEffect(() => {
    void refreshBalance();
  }, [refreshBalance]);

  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [onClose]);

  // Pickup location is the cart's location; one order = one location.
  const pickupLocation = locations.find((l) => l.id === cartLocationId);
  // No sales tax is modeled (master contract). Display estimate; server re-prices.
  // Prefer the server's quote (same pricing and balance checkout will use); fall back to the local estimate.
  const canAfford = cartQuote ? cartQuote.sufficient_funds : session.huskybucks_balance >= cartTotal;
  const problemLines = cartQuote ? cartQuote.lines.filter((l) => l.status !== 'OK') : [];
  const hasProblems = problemLines.length > 0;
  const locationOpen = Boolean(pickupLocation?.is_open) && (cartQuote?.location_open ?? true);

  async function handleCheckout() {
    if (loading) return; // guard against double submit
    setCheckoutError('');
    setLoading(true);
    try {
      const order = await placeOrder();
      onClose();
      navigate(`/order/${order.order_id}`);
    } catch (cause) {
      setCheckoutError(cause instanceof Error ? cause.message : 'Could not place order. Please try again.');
    } finally {
      setLoading(false);
    }
  }

  if (cart.length === 0) {
    return (
      <div className="fixed inset-0 z-50 flex justify-end">
        <div className="absolute inset-0 bg-black/40" onClick={onClose} aria-hidden="true" />
        <div
          role="dialog"
          aria-modal="true"
          aria-labelledby="empty-cart-title"
          className="relative bg-white w-full max-w-sm shadow-2xl flex flex-col"
        >
          <div className="p-5 border-b flex items-center justify-between">
            <h2 id="empty-cart-title" className="font-bold text-blue-900 text-lg">Your Cart</h2>
            <button
              type="button"
              onClick={onClose}
              aria-label="Close cart"
              className="text-gray-400 hover:text-gray-600 text-2xl w-8 h-8 flex items-center justify-center rounded-lg hover:bg-gray-100"
            >
              ×
            </button>
          </div>
          <div className="flex-1 flex flex-col items-center justify-center text-gray-400 gap-2">
            <span className="text-5xl" aria-hidden="true">🛒</span>
            <span className="text-sm">Your cart is empty</span>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="fixed inset-0 z-50 flex justify-end">
      <div className="absolute inset-0 bg-black/40" onClick={onClose} aria-hidden="true" />
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="cart-title"
        className="relative bg-white w-full max-w-sm shadow-2xl flex flex-col"
      >
        {/* Header */}
        <div className="p-5 border-b flex items-center justify-between">
          <h2 id="cart-title" className="font-bold text-blue-900 text-lg">Your Cart</h2>
          <div className="flex gap-2 items-center">
            <button
              type="button"
              onClick={() => { clearCart(); }}
              className="text-xs text-red-500 hover:text-red-700 font-semibold px-2 py-1 rounded hover:bg-red-50"
            >
              Clear
            </button>
            <button
              type="button"
              onClick={onClose}
              aria-label="Close cart"
              className="text-gray-400 hover:text-gray-600 text-2xl w-8 h-8 flex items-center justify-center rounded-lg hover:bg-gray-100 ml-1"
            >
              ×
            </button>
          </div>
        </div>

        {/* Cart Items */}
        <div className="flex-1 overflow-y-auto px-5 py-4 space-y-3">
          {hasProblems && (
            <div role="alert" className="bg-red-50 border border-red-200 rounded-xl p-3 text-xs text-red-700 space-y-2">
              <div className="font-semibold">
                {problemLines.length === 1 ? '1 item in your cart can no longer be ordered.' : `${problemLines.length} items in your cart can no longer be ordered.`}
              </div>
              <button
                type="button"
                onClick={removeUnavailableLines}
                className="font-semibold underline hover:text-red-900"
              >
                Remove unavailable {problemLines.length === 1 ? 'item' : 'items'}
              </button>
            </div>
          )}
          {cart.map((item, idx) => {
            const quoteLine = cartQuote?.lines[idx];
            const problem = quoteLine && quoteLine.status !== 'OK' ? quoteLine : null;
            const previousPrice = cartPriceNotices[item.line_id];
            return (
            <div
              key={item.line_id}
              className={`flex gap-3 items-start p-3 rounded-xl ${problem ? 'bg-red-50 border border-red-200' : 'bg-gray-50'}`}
            >
              <div className="flex-1 min-w-0">
                <div className="font-semibold text-sm text-gray-900 truncate">{item.name}</div>
                {problem && <div className="text-xs text-red-600 font-medium mt-0.5">{problem.message ?? 'No longer available.'}</div>}
                {!problem && previousPrice !== undefined && (
                  <div className="text-xs text-amber-700 mt-0.5">
                    Price updated: now {formatMoney(item.unit_price)} each (was {formatMoney(previousPrice)}).
                  </div>
                )}
                {item.selected_options.length > 0 && (
                  <div className="text-xs text-gray-500 mt-0.5">{item.selected_options.map((o) => o.name).join(', ')}</div>
                )}
                {item.notes && <div className="text-xs text-orange-600 italic mt-0.5">"{item.notes}"</div>}
                <div className={`text-sm font-bold mt-1 ${problem ? 'text-gray-400 line-through' : 'text-blue-800'}`}>${(item.unit_price * item.quantity).toFixed(2)}</div>
              </div>
              <div className="flex items-center gap-1.5 shrink-0">
                <button onClick={() => updateCartQty(idx, item.quantity - 1)} className="w-7 h-7 rounded-full border border-gray-200 text-blue-700 font-bold hover:bg-blue-50 flex items-center justify-center text-sm">−</button>
                <span className="text-sm font-semibold w-4 text-center">{item.quantity}</span>
                <button onClick={() => updateCartQty(idx, item.quantity + 1)} disabled={item.quantity >= MAX_QUANTITY_PER_LINE} className="w-7 h-7 rounded-full border border-gray-200 text-blue-700 font-bold hover:bg-blue-50 disabled:opacity-40 flex items-center justify-center text-sm">+</button>
                <button onClick={() => removeFromCart(idx)} aria-label={`Remove ${item.name}`} className="w-7 h-7 rounded-full text-red-400 hover:bg-red-50 flex items-center justify-center text-sm ml-1">🗑</button>
              </div>
            </div>
            );
          })}
        </div>

        {/* Footer */}
        <div className="border-t border-gray-100 p-5 space-y-4">
          {/* Pickup + payment */}
          <div className="space-y-1 text-sm">
            <div className="flex justify-between text-gray-600">
              <span>Pickup at</span>
              <span className="font-semibold">{pickupLocation?.name ?? 'Unknown location'}</span>
            </div>
            {pickupLocation && !locationOpen && (
              <div className="text-xs text-red-500 text-right">This location is closed right now.</div>
            )}
            <div className="flex justify-between text-gray-600">
              <span>Payment</span>
              <span className="font-semibold">💳 HuskyBucks (simulated)</span>
            </div>
            <div className="text-xs text-gray-500 text-right">Balance: {formatMoney(session.huskybucks_balance)}</div>
          </div>

          {/* Totals */}
          <div className="flex justify-between font-bold text-blue-900 pt-2 border-t border-gray-100 text-sm">
            <span>Total</span><span>{formatMoney(cartTotal)}</span>
          </div>
          {!canAfford && !hasProblems && <div className="text-xs text-red-500 text-center">Not enough HuskyBucks for this order.</div>}

          {checkoutError && <div className="text-xs text-red-500 text-center">{checkoutError}</div>}

          <button
            onClick={handleCheckout}
            disabled={loading || cartQuoteLoading || hasProblems || !canAfford || !locationOpen}
            className="w-full bg-blue-700 text-white font-bold py-3.5 rounded-xl hover:bg-blue-800 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
          >
            {loading ? 'Placing Order...' : cartQuoteLoading ? 'Checking prices...' : `Place Order · ${formatMoney(cartTotal)}`}
          </button>
        </div>
      </div>
    </div>
  );
}
