import { useCallback, useEffect, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { useDemo } from '../context/DemoContext';
import type { CartItem, DietaryTag, MenuItem } from '../types';
import CustomizationModal from '../components/CustomizationModal';
import { diningPhotoFor } from '../lib/diningPhotos';

const DIETARY_FILTERS: { label: string; tag: DietaryTag }[] = [
  { label: 'Vegan', tag: 'vegan' },
  { label: 'Vegetarian', tag: 'vegetarian' },
  { label: 'Gluten-free', tag: 'gluten-free' },
  { label: 'Dairy-free', tag: 'dairy-free' },
  { label: 'Halal', tag: 'halal' },
];

export default function MenuPage() {
  const { locationId } = useParams<{ locationId: string }>();
  const { locations, fetchMenuForLocation, addToCart, getMenuForLocation } = useDemo();
  const navigate = useNavigate();
  const location = locations.find((item) => item.id === locationId);
  const [search, setSearch] = useState('');
  const [activeTags, setActiveTags] = useState<DietaryTag[]>([]);
  const [selectedItem, setSelectedItem] = useState<MenuItem | null>(null);
  const [menuItems, setMenuItems] = useState<MenuItem[]>(() => getMenuForLocation(locationId ?? ''));
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const loadMenu = useCallback(async () => {
    if (!locationId) return;
    setLoading(true);
    setError(null);
    try { setMenuItems(await fetchMenuForLocation(locationId, activeTags)); }
    catch (cause) { setError(cause instanceof Error ? cause.message : 'Unable to load menu.'); }
    finally { setLoading(false); }
  }, [locationId, activeTags, fetchMenuForLocation]);

  useEffect(() => {
    let ignore = false;
    async function syncMenu() {
      if (!locationId) return;
      try {
        const items = await fetchMenuForLocation(locationId, activeTags);
        if (!ignore) setMenuItems(items);
      } catch (cause) {
        if (!ignore) setError(cause instanceof Error ? cause.message : 'Unable to load menu.');
      }
    }
    void syncMenu();
    return () => { ignore = true; };
  }, [locationId, activeTags, fetchMenuForLocation]);

  if (!location) return <div className="py-20 text-center"><p className="font-bold text-gray-700">Location not found.</p><button type="button" onClick={() => navigate('/locations')} className="mt-3 text-sm font-bold text-blue-800 underline">Return to locations</button></div>;

  const venuePhoto = diningPhotoFor(location.name);
  const toggleTag = (tag: DietaryTag) => setActiveTags((previous) => previous.includes(tag) ? previous.filter((item) => item !== tag) : [...previous, tag]);
  const query = search.trim().toLowerCase();
  const filtered = menuItems.filter((item) => {
    const matchesSearch = !query || item.name.toLowerCase().includes(query) || item.description.toLowerCase().includes(query);
    const matchesTags = activeTags.length === 0 || activeTags.every((tag) => item.dietary_tags.includes(tag));
    return matchesSearch && matchesTags;
  });
  const categories = [...new Set(filtered.map((item) => item.category))];

  return (
    <div>
      <button type="button" onClick={() => navigate('/locations')} className="mb-3 border-0 bg-transparent p-0 text-xs font-bold text-gray-600 hover:text-blue-950">← All locations</button>
      <section className="hb-menu-banner">
        <img src={venuePhoto.src} alt={venuePhoto.alt} className="hb-menu-photo" />
        <div className="hb-menu-copy"><p className="hb-eyebrow">{location.building} · UConn Dining</p><h1>{location.name}</h1><p>{location.hours} <span aria-hidden="true">·</span> {location.is_open ? 'Open now' : 'Currently closed'}</p></div>
      </section>
      <p className="-mt-3 mb-4 text-right text-[9px] text-gray-500">Photo: <a href={venuePhoto.sourceUrl} target="_blank" rel="noreferrer" className="underline">{venuePhoto.label} · UConn Dining Services</a></p>

      <div className="hb-section-heading"><div><h2>Today’s picks</h2><p>Choose an item to see available customizations.</p></div><span className="text-xs text-gray-500">{filtered.length} items</span></div>
      <div className="hb-menu-controls">
        <label htmlFor="menu-search" className="sr-only">Search menu</label>
        <input id="menu-search" type="search" placeholder="Search by item or ingredient…" value={search} onChange={(event) => setSearch(event.target.value)} className="hb-menu-search" />
        <button type="button" onClick={() => void loadMenu()} disabled={loading} className="hb-filter-button">{loading ? 'Updating…' : 'Refresh menu'}</button>
        {DIETARY_FILTERS.map(({ label, tag }) => <button key={tag} type="button" aria-pressed={activeTags.includes(tag)} onClick={() => toggleTag(tag)} className="hb-filter-button">{label}</button>)}
      </div>

      {error && <div role="alert" className="hb-alert mb-4">Could not refresh the menu: {error} <button type="button" onClick={() => void loadMenu()} className="ml-2 font-bold underline">Retry</button></div>}
      {loading && menuItems.length === 0 ? <p className="py-12 text-center text-sm text-gray-500">Loading menu…</p> : categories.length === 0 ? (
        <div className="border border-dashed border-gray-300 bg-white px-6 py-14 text-center"><p className="font-bold text-gray-800">No items found.</p><p className="mt-1 text-sm text-gray-500">Try another search or clear your filters.</p><button type="button" onClick={() => { setSearch(''); setActiveTags([]); }} className="mt-3 text-xs font-bold text-blue-900 underline">Clear filters</button></div>
      ) : categories.map((category) => <section key={category}>
        <h2 className="hb-menu-category">{category}</h2>
        <div className="hb-menu-grid">
          {filtered.filter((item) => item.category === category).map((item) => <MenuItemCard key={item.id} item={item} onSelect={() => setSelectedItem(item)} />)}
        </div>
      </section>)}

      <p className="mt-5 text-[10px] leading-relaxed text-gray-500">Menu descriptions and dietary labels are demo information, not official ingredient or allergen guidance. Confirm details with the venue.</p>
      {selectedItem && <CustomizationModal item={selectedItem} onClose={() => setSelectedItem(null)} onAddToCart={(cartItem: CartItem) => { const result = addToCart(cartItem); if (result.ok) setSelectedItem(null); return result; }} />}
    </div>
  );
}

function MenuItemCard({ item, onSelect }: { item: MenuItem; onSelect: () => void }) {
  return <button type="button" disabled={!item.is_available} onClick={onSelect} className="hb-menu-item">
    <span className="hb-menu-item-top"><span className="hb-menu-item-name">{item.name}</span><span className="hb-menu-item-price">${item.base_price.toFixed(2)}</span></span>
    <span className="hb-menu-item-description">{item.description}</span>
    <span className="hb-menu-item-tags">{item.dietary_tags.map((tag) => <span key={tag} className="hb-menu-item-tag">{tag.replace('-', ' ')}</span>)}{!item.is_available && <span className="hb-menu-item-tag">Sold out</span>}</span>
    {item.is_available && <span className="hb-menu-item-cta">Customize item&nbsp; →</span>}
  </button>;
}
