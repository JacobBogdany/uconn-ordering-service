import { Link, NavLink, Outlet, useNavigate } from 'react-router-dom';
import { useState } from 'react';
import { useDemo } from '../context/DemoContext';
import CartDrawer from './CartDrawer';
import StudentSettingsPanel from './StudentSettingsPanel';

export default function Layout() {
  const { viewRole, demoAuth, logoutDemo, session, cart, orders } = useDemo();
  const [cartOpen, setCartOpen] = useState(false);
  const [settingsOpen, setSettingsOpen] = useState(false);
  const navigate = useNavigate();
  const cartCount = cart.reduce((sum, item) => sum + item.quantity, 0);
  const activeOrder = orders.find((order) => ['RECEIVED', 'PREPPING', 'READY'].includes(order.status));
  const navClass = ({ isActive }: { isActive: boolean }) => `hb-nav-link${isActive ? ' is-active' : ''}`;

  return (
    <div className="hb-shell flex flex-col">
      <div className="hb-demo-strip">
        <span>HuskyBite demo</span><span aria-hidden="true">·</span>
        <span>Signed in as {demoAuth?.display_name ?? (viewRole === 'staff' ? 'Operator' : 'Student')}</span>
        <button type="button" onClick={() => { logoutDemo(); navigate('/login'); }}>Switch demo account</button>
      </div>

      <header className="hb-header">
        <div className="hb-header-inner">
          <Link to={viewRole === 'staff' ? '/staff/kds' : '/locations'} className="hb-brand" aria-label="HuskyBite home">
            <span className="hb-brand-mark" aria-hidden="true">H</span>
            <span><span className="hb-brand-name block">HuskyBite</span><span className="hb-brand-subtitle block">UConn campus dining</span></span>
          </Link>

          <nav className="hb-nav" aria-label={viewRole === 'staff' ? 'Operator navigation' : 'Student navigation'}>
            {viewRole === 'student' ? <>
              <NavLink to="/locations" className={navClass}>Locations</NavLink>
              <NavLink to="/orders/history" className={navClass}>Order history</NavLink>
            </> : <>
              <NavLink to="/staff/kds" className={navClass}>Order queue</NavLink>
              <NavLink to="/staff/history" className={navClass}>Order history</NavLink>
              <NavLink to="/staff/inventory" className={navClass}>Menu availability</NavLink>
            </>}
          </nav>

          <div className="hb-header-actions">
            {viewRole === 'student' ? <>
              <button type="button" onClick={() => setSettingsOpen(true)} className="hb-header-pill" aria-label={`Settings, HuskyBucks $${session.huskybucks_balance.toFixed(2)}`}>
                <span>HuskyBucks</span><strong>${session.huskybucks_balance.toFixed(2)}</strong>
              </button>
              {activeOrder && <button type="button" onClick={() => navigate(`/order/${activeOrder.order_id}`)} className="hb-header-pill">Track order</button>}
              <button type="button" onClick={() => setCartOpen(true)} className="hb-header-pill hb-header-primary">
                Cart{cartCount > 0 && <span aria-label={`${cartCount} items`}>({cartCount})</span>}
              </button>
            </> : <span className="hb-header-pill">Operator workspace</span>}
          </div>
        </div>
      </header>

      <main className="hb-main"><Outlet /></main>

      <footer className="hb-footer">
        <div className="hb-footer-inner">
          <span><strong>HuskyBite</strong> · A campus pickup ordering demo</span>
          <span>UConn Dining Services venue photography · Demo menus and payments</span>
        </div>
      </footer>

      {cartOpen && <CartDrawer onClose={() => setCartOpen(false)} />}
      {settingsOpen && <StudentSettingsPanel onClose={() => setSettingsOpen(false)} />}
    </div>
  );
}
