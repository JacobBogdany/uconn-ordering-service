import { useNavigate } from 'react-router-dom';
import { useDemo } from '../context/DemoContext';

const CAMPUS_DINING_PHOTO = 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2019/04/cafecover19.jpg';
const VENUE_PHOTOS = [
  { match: 'beanery', src: 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2016/10/beanery.jpg', caption: 'The Beanery' },
  { match: 'union street', src: 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2021/01/MarketCafe-1024x717.jpg', caption: 'Student Union cafés' },
  { match: 'coop', src: CAMPUS_DINING_PHOTO, caption: 'Campus dining' },
  { match: 'sambazon', src: CAMPUS_DINING_PHOTO, caption: 'Campus dining' },
];

function photoFor(name: string) {
  return VENUE_PHOTOS.find((photo) => name.toLowerCase().includes(photo.match)) ?? { src: CAMPUS_DINING_PHOTO, caption: 'Campus dining' };
}

export default function LocationsPage() {
  const { locations, locationsLoading, locationsError, refreshLocations } = useDemo();
  const navigate = useNavigate();
  const sortedLocations = [...locations].sort((a, b) => {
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

      {locationsLoading && locations.length === 0 ? <p className="py-12 text-center text-sm text-gray-500">Loading campus locations…</p> : locations.length === 0 ? (
        <div className="border border-dashed border-gray-300 bg-white px-6 py-14 text-center"><p className="font-bold text-gray-800">No locations are available.</p><p className="mt-1 text-sm text-gray-500">Try refreshing the venue list.</p></div>
      ) : (
        <div className="hb-location-grid">
          {sortedLocations.map((location) => {
            const canOrder = location.is_open && location.ordering_ready;
            const photo = photoFor(location.name);
            return <button key={location.id} type="button" onClick={() => canOrder && navigate(`/locations/${location.id}/menu`)} disabled={!canOrder} className="hb-location-card">
              <div role="img" aria-label={`${photo.caption}, UConn Dining Services`} className="hb-location-image" style={{ backgroundImage: `url("${photo.src}")` }}>
                <span className={`hb-location-status ${location.ordering_ready && location.is_open ? '' : 'closed'}`}>
                  {!location.ordering_ready ? 'Menu in progress' : location.is_open ? 'Open' : 'Closed'}
                </span>
                <span className="hb-location-image-caption">{photo.caption} · UConn</span>
              </div>
              <div className="hb-location-body">
                <h3>{location.name}</h3>
                <p className="hb-location-building">{location.building}</p>
                <p className="hb-location-hours">{location.hours}</p>
                {canOrder ? <div className="hb-location-foot"><span><strong>{location.active_orders_count}</strong> active orders</span><span>About <strong>{location.estimated_wait_minutes} min</strong></span></div> : <p className="hb-location-note">Demo directory entry. Hours are informational; online ordering is not set up for this location.</p>}
              </div>
            </button>;
          })}
        </div>
      )}
      <p className="mt-5 text-[10px] leading-relaxed text-gray-500">Venue and café photography from <a className="underline underline-offset-2" href="https://dining.uconn.edu/uc-cafes/" target="_blank" rel="noreferrer">UConn Dining Services</a>. Hours can vary by semester and special events.</p>
    </div>
  );
}
