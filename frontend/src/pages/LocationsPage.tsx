import { useNavigate } from 'react-router-dom';
import { useDemo } from '../context/DemoContext';
import { diningPhotoFor } from '../lib/diningPhotos';

export default function LocationsPage() {
  const { locations, locationsLoading, locationsError, refreshLocations } = useDemo();
  const navigate = useNavigate();
  // Hide directory-only entries, while retaining the two venues being prepared
  // for the next demo menu pass.
  const visibleLocations = locations.filter((location) =>
    location.ordering_ready || /crossroads|earth,\s*wok\s*&\s*fire/i.test(location.name)
  );
  const sortedLocations = [...visibleLocations].sort((a, b) => {
    const rank = (location: typeof a) => location.is_open && location.ordering_ready ? 0 : location.ordering_ready ? 1 : 2;
    const difference = rank(a) - rank(b);
    return difference !== 0 ? difference : a.name.localeCompare(b.name);
  });

  return (
    <div>
      <section className="hb-location-hero">
        <div>
          <p className="hb-eyebrow text-white/75">Storrs campus · Order ahead</p>
          <h1>Make the most of<br />your break.</h1>
          <p>Find a café or market, choose what you’re craving, and pick up on your way across campus.</p>
        </div>
        <span className="hb-location-hero-caption">Photo: UConn Dining Services</span>
      </section>

      <div className="hb-section-heading">
        <div><h2>Dining locations</h2><p>Choose a venue to explore its demo menu and pickup flow.</p></div>
        <button type="button" onClick={() => void refreshLocations()} disabled={locationsLoading} className="hb-header-pill">
          {locationsLoading ? 'Updating…' : 'Refresh venues'}
        </button>
      </div>

      {locationsError && <div role="alert" className="hb-alert mb-4">{locationsError} <button type="button" onClick={() => void refreshLocations()} className="ml-2 font-bold underline">Try again</button></div>}

      {locationsLoading && locations.length === 0 ? <p className="py-12 text-center text-sm text-gray-500">Loading campus locations…</p> : visibleLocations.length === 0 ? (
        <div className="hb-empty-panel"><h2>No menus are ready yet</h2><p>Dining locations will appear here after their ordering menus are configured.</p></div>
      ) : (
        <div className="hb-location-grid">
          {sortedLocations.map((location) => {
            const canOrder = location.is_open && location.ordering_ready;
            const photo = diningPhotoFor(location.name);
            return <button key={location.id} type="button" onClick={() => canOrder && navigate(`/locations/${location.id}/menu`)} disabled={!canOrder} className="hb-location-card">
              <div role="img" aria-label={photo.alt} className="hb-location-image" style={{ backgroundImage: `url("${photo.src}")` }}>
                <span className={`hb-location-status ${location.ordering_ready && location.is_open ? '' : 'closed'}`}>
                  {!location.ordering_ready ? 'Menu in progress' : location.is_open ? 'Open' : 'Closed'}
                </span>
                <span className="hb-location-image-caption">{photo.label} · UConn Dining</span>
              </div>
              <div className="hb-location-body">
                <h3>{location.name}</h3>
                <p className="hb-location-building">{location.building}</p>
                <p className="hb-location-hours">{location.hours}</p>
                {canOrder ? <div className="hb-location-foot"><span><strong>{location.active_orders_count}</strong> active orders</span><span>About <strong>{location.estimated_wait_minutes} min</strong></span></div> : <p className="hb-location-note">{location.ordering_ready ? 'Online ordering is currently unavailable at this venue.' : 'We’re preparing this venue’s demo menu.'}</p>}
              </div>
            </button>;
          })}
        </div>
      )}
      <p className="mt-5 text-[10px] leading-relaxed text-gray-500">Venue photos from <a className="underline underline-offset-2" href="https://dining.uconn.edu/" target="_blank" rel="noreferrer">UConn Dining Services</a>. Hours can vary by semester and special events.</p>
    </div>
  );
}
