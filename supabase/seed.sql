-- HuskyBite Idempotent Catalog & Demo Seed Data
-- Owner: Jacob Bogdany (Catalog and Slice 1)
--
-- Populates:
--   1. Demo auth.users and public.profiles (two Students & one Operator)
--   2. Three illustrative ordering venues plus public UConn retail directory entries
--   3. Representative menu items (>= 4 per venue, 14 total) with dietary tags
--   4. Relational modifier groups and modifier options (satisfying selection constraints)
--
-- Safe to re-run multiple times on an empty or existing Supabase database.
-- NOTE: All menu items, pricing, hours, and balances are illustrative sample data
--       and do not represent verified real-time UConn dining data.

begin;

-- ============================================================================
-- 1. DEMO AUTH USERS & PROFILES
-- ============================================================================
-- Uses the UUIDs defined in app.config:
--   Demo Student:  00000000-0000-4000-8000-000000000001
--   Demo Student 2: 00000000-0000-4000-8000-000000000003
--   Demo Operator: 00000000-0000-4000-8000-000000000002

-- Insert into auth.users if missing (needed for foreign key in public.profiles)
insert into auth.users (
  id,
  instance_id,
  aud,
  role,
  email,
  encrypted_password,
  email_confirmed_at,
  raw_app_meta_data,
  raw_user_meta_data,
  created_at,
  updated_at
)
values
  (
    '00000000-0000-4000-8000-000000000001'::uuid,
    '00000000-0000-0000-0000-000000000000'::uuid,
    'authenticated',
    'authenticated',
    'demo.student@uconn.edu',
    '',
    now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"display_name":"Demo Student"}'::jsonb,
    now(),
    now()
  ),
  (
    '00000000-0000-4000-8000-000000000003'::uuid,
    '00000000-0000-0000-0000-000000000000'::uuid,
    'authenticated',
    'authenticated',
    'demo.student2@uconn.edu',
    '',
    now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"display_name":"Demo Student 2"}'::jsonb,
    now(),
    now()
  ),
  (
    '00000000-0000-4000-8000-000000000002'::uuid,
    '00000000-0000-0000-0000-000000000000'::uuid,
    'authenticated',
    'authenticated',
    'demo.operator@uconn.edu',
    '',
    now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"display_name":"Demo Operator"}'::jsonb,
    now(),
    now()
  )
on conflict (id) do update set
  email = excluded.email,
  updated_at = now();

-- Insert or update public.profiles
insert into public.profiles (
  id,
  display_name,
  email,
  role,
  huskybucks_balance,
  flex_passes,
  dining_points,
  created_at,
  updated_at
)
values
  (
    '00000000-0000-4000-8000-000000000001'::uuid,
    'Demo Student',
    'demo.student@uconn.edu',
    'student',
    50.00,
    10,
    120,
    now(),
    now()
  ),
  (
    '00000000-0000-4000-8000-000000000003'::uuid,
    'Demo Student 2',
    'demo.student2@uconn.edu',
    'student',
    30.00,
    5,
    80,
    now(),
    now()
  ),
  (
    '00000000-0000-4000-8000-000000000002'::uuid,
    'Demo Operator',
    'demo.operator@uconn.edu',
    'staff',
    50.00,
    10,
    120,
    now(),
    now()
  )
on conflict (id) do update set
  display_name = excluded.display_name,
  email = excluded.email,
  role = excluded.role,
  huskybucks_balance = excluded.huskybucks_balance,
  flex_passes = excluded.flex_passes,
  dining_points = excluded.dining_points,
  updated_at = now();

-- ============================================================================
-- 2. LOCATIONS (3 venues)
-- ============================================================================
insert into public.locations (id, slug, name, building, hours_text, is_open)
values
  (
    '10000000-0000-4000-8000-000000000001'::uuid,
    'beanery',
    'The Beanery',
    'Benton Center',
    '7:30 AM – 4:00 PM',
    true
  ),
  (
    '10000000-0000-4000-8000-000000000002'::uuid,
    'bookworms',
    'Bookworms Cafe',
    'Homer Babbidge Library',
    '8:00 AM – 8:00 PM',
    true
  ),
  (
    '10000000-0000-4000-8000-000000000003'::uuid,
    'putnam',
    'Putnam Grab-and-Go',
    'Putnam Dining Hall',
    '7:00 AM – 2:00 PM',
    false
  )
on conflict (slug) do update set
  name = excluded.name,
  building = excluded.building,
  hours_text = excluded.hours_text,
  is_open = excluded.is_open,
  updated_at = now();

-- Public UConn retail listings captured from the Dining Retail Hours page.
-- These entries without seeded menu rows remain directory-only. The Coop,
-- SAMBAZON, and Union Street Market below have a representative public menu
-- snapshot; listed items/prices can change and should be refreshed before a
-- production launch.
-- Stable UUIDs use uuid5(URL namespace, 'huskybite-uconn-retail:' || slug).
insert into public.locations (id, slug, name, building, hours_text, is_open)
values
  ('61bc431d-574e-5a4e-83c9-1ba9f264d366'::uuid, 'crossroads', 'CrossRoads Cafe', 'Wilbur Cross Building, main level', 'Monday-Friday: 7:30am-3pm; Saturday & Sunday: Closed', false),
  ('1e630439-f1a3-5322-9daf-22e62a9844e0'::uuid, 'nanobyte', 'nanoByte Cafe', 'Science 1 Building, entrance level', 'Monday-Friday: 7:45am-2:45pm; Saturday & Sunday: Closed', false),
  ('f240ac39-314f-51e0-a455-60af1d43a641'::uuid, 'market-cafe', 'Market Cafe', 'Student Union, lower level', 'Monday-Friday: 7:30am-4pm; Saturday: 9am-4pm; Sunday: 10am-4pm', false),
  ('657c3b42-fc78-52f3-912d-78f387fb6a28'::uuid, 'union-central-exchange', 'Union Central Exchange C-Store', 'Student Union, second floor', 'Monday-Friday: 9am-9:30pm; Saturday & Sunday: Noon-9pm', false),
  ('f707a3d3-da77-5186-a3ea-b9aa25f853c0'::uuid, 'earth-wok-and-fire', 'Earth, Wok & Fire', 'Student Union, lower level', 'Monday-Thursday: 11:30am-7pm; Friday: 11am-5pm; Saturday & Sunday: Closed', false),
  ('eec62073-f311-5828-b712-469a59089c53'::uuid, 'sambazon-acai', 'SAMBAZON Açaí Bowls', 'Student Union, lower level', 'Monday-Thursday: 9am-7pm; Friday: 9am-6pm; Saturday: 9am-4pm; Sunday: 10am-4pm', false),
  ('c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'the-coop', 'The Coop', 'Student Union, mall level', 'Monday-Friday: 11:30am-7pm; Saturday & Sunday: Closed', false),
  ('73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'union-street-market', 'Union Street Market', 'Student Union, lower level', 'Monday-Thursday: 10:30am-9pm; Friday: 10:30am-11pm; Saturday: 11am-10pm; Sunday: 11:30am-9pm', false),
  ('ea5252f3-a53c-5aba-aa4e-8e89919c7f07'::uuid, 'dairy-bar', 'Dairy Bar', '17 Manter Road, Storrs', 'Check UConn Dairy Bar for current hours', false),
  ('ad806271-3455-5456-826f-7443f1f5ea9b'::uuid, 'food-truck', 'Food Truck', 'Mobile; weekly location varies', 'Closed for the season in the source snapshot; schedule and menu change weekly', false),
  ('f40f1138-69ad-5344-9127-f44bcb27c2f9'::uuid, 'mango', 'Mango', 'Rec Center, entrance level', 'Monday-Thursday: 8am-8pm; Friday: 8am-6pm; Saturday & Sunday: 11am-4pm (smoothies only on weekends)', false),
  ('914ffe5d-724f-5c1c-909a-c0b304c1d77a'::uuid, 'morts-cafe', 'Mort''s Cafe', 'Student Center', 'Monday-Thursday: 7:30am-6pm; Friday: 7:30am-3pm; Saturday & Sunday: Closed', false),
  ('1ee64252-4f37-5e01-b0bb-fc0c15362988'::uuid, 'brown-family-campus-center-cafe', 'Brown Family Campus Center Cafe', 'Thomas J. Meskill Law Library', 'Monday-Thursday: 8:30am-6:30pm; Friday-Sunday: Closed', false),
  ('a1f6aa34-41db-50b2-9d4d-6e2c00191068'::uuid, 'hartford-times-cafe', 'Hartford Times Cafe', 'Hartford Times Building', 'Monday-Thursday: 7:30am-7pm; Friday: 7:30am-5pm; Saturday: 7:30am-3pm; Sunday: Closed', false)
on conflict (slug) do nothing;

-- ============================================================================
-- 3. MENU ITEMS
-- ============================================================================

-- Clean out existing modifier options and groups for seeded items so re-running is clean
delete from public.modifier_groups
where menu_item_id in (
  select id from public.menu_items
  where location_id in (
    '10000000-0000-4000-8000-000000000001'::uuid,
    '10000000-0000-4000-8000-000000000002'::uuid,
    '10000000-0000-4000-8000-000000000003'::uuid
  )
);

-- THE BEANERY (5 items)
insert into public.menu_items (id, location_id, name, description, category, base_price, dietary_tags, is_available)
values
  (
    '20000000-0000-4000-8000-000000000101'::uuid,
    '10000000-0000-4000-8000-000000000001'::uuid,
    'Iced Vanilla Latte',
    'Espresso with cold milk and sweet Madagascar vanilla syrup.',
    'Beverages',
    4.75,
    array['vegetarian', 'gluten-free']::text[],
    true
  ),
  (
    '20000000-0000-4000-8000-000000000102'::uuid,
    '10000000-0000-4000-8000-000000000001'::uuid,
    'Cold Brew Coffee',
    'Smooth, slow-steeped cold brew served over ice.',
    'Beverages',
    3.75,
    array['vegan', 'gluten-free', 'dairy-free']::text[],
    true
  ),
  (
    '20000000-0000-4000-8000-000000000103'::uuid,
    '10000000-0000-4000-8000-000000000001'::uuid,
    'Drip Coffee',
    'Fresh-brewed house blend, served hot.',
    'Beverages',
    2.50,
    array['vegan', 'gluten-free', 'dairy-free']::text[],
    true
  ),
  (
    '20000000-0000-4000-8000-000000000104'::uuid,
    '10000000-0000-4000-8000-000000000001'::uuid,
    'Asiago Bagel Sandwich',
    'Toasted asiago bagel with egg, cheddar, and your choice of protein.',
    'Sandwiches',
    5.50,
    array['vegetarian']::text[],
    true
  ),
  (
    '20000000-0000-4000-8000-000000000105'::uuid,
    '10000000-0000-4000-8000-000000000001'::uuid,
    'Blueberry Muffin',
    'Freshly baked, bursting with wild blueberries.',
    'Bakery',
    2.75,
    array['vegetarian']::text[],
    true
  )
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  base_price = excluded.base_price,
  dietary_tags = excluded.dietary_tags,
  is_available = excluded.is_available,
  updated_at = now();

-- BOOKWORMS CAFE (5 items)
insert into public.menu_items (id, location_id, name, description, category, base_price, dietary_tags, is_available)
values
  (
    '20000000-0000-4000-8000-000000000201'::uuid,
    '10000000-0000-4000-8000-000000000002'::uuid,
    'Turkey Avocado Wrap',
    'Sliced turkey, creamy avocado, romaine lettuce and tomato in a whole-wheat wrap.',
    'Sandwiches',
    7.25,
    array['dairy-free']::text[],
    true
  ),
  (
    '20000000-0000-4000-8000-000000000202'::uuid,
    '10000000-0000-4000-8000-000000000002'::uuid,
    'Hummus & Veggie Plate',
    'House-made hummus with sliced cucumber, carrots, and pita chips.',
    'Snacks',
    4.50,
    array['vegan', 'dairy-free', 'halal']::text[],
    true
  ),
  (
    '20000000-0000-4000-8000-000000000203'::uuid,
    '10000000-0000-4000-8000-000000000002'::uuid,
    'Matcha Latte',
    'Ceremonial grade matcha whisked with steamed milk.',
    'Beverages',
    5.00,
    array['vegetarian', 'gluten-free']::text[],
    true
  ),
  (
    '20000000-0000-4000-8000-000000000204'::uuid,
    '10000000-0000-4000-8000-000000000002'::uuid,
    'Dark Chocolate Almond Kind Bar',
    'Almond & dark chocolate flavored snack bar.',
    'Snacks',
    2.25,
    array['vegan', 'gluten-free']::text[],
    true
  ),
  (
    '20000000-0000-4000-8000-000000000205'::uuid,
    '10000000-0000-4000-8000-000000000002'::uuid,
    'Iced Spiced Chai Latte',
    'Black tea infused with cardamom, cinnamon, clove, ginger, and honey.',
    'Beverages',
    4.95,
    array['vegetarian', 'gluten-free']::text[],
    true
  )
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  base_price = excluded.base_price,
  dietary_tags = excluded.dietary_tags,
  is_available = excluded.is_available,
  updated_at = now();

-- PUTNAM GRAB-AND-GO (4 items)
insert into public.menu_items (id, location_id, name, description, category, base_price, dietary_tags, is_available)
values
  (
    '20000000-0000-4000-8000-000000000301'::uuid,
    '10000000-0000-4000-8000-000000000003'::uuid,
    'Overnight Oats with Chia',
    'Creamy oats with chia seeds, banana, and honey.',
    'Grab-and-Go',
    3.50,
    array['vegetarian', 'gluten-free']::text[],
    true
  ),
  (
    '20000000-0000-4000-8000-000000000302'::uuid,
    '10000000-0000-4000-8000-000000000003'::uuid,
    'Greek Yogurt Berry Parfait',
    'Layered greek yogurt with house granola and mixed berry compote.',
    'Grab-and-Go',
    4.00,
    array['vegetarian', 'gluten-free']::text[],
    true
  ),
  (
    '20000000-0000-4000-8000-000000000303'::uuid,
    '10000000-0000-4000-8000-000000000003'::uuid,
    'Fresh Seasonal Fruit Cup',
    'Seasonal mixed fruit, freshly cut daily.',
    'Grab-and-Go',
    2.75,
    array['vegan', 'gluten-free', 'dairy-free', 'halal']::text[],
    true
  ),
  (
    '20000000-0000-4000-8000-000000000304'::uuid,
    '10000000-0000-4000-8000-000000000003'::uuid,
    'Protein Bistro Box',
    'Hard-boiled egg, sharp cheddar cheese slices, apple slices, and peanut butter.',
    'Grab-and-Go',
    5.25,
    array['vegetarian', 'gluten-free']::text[],
    true
  )
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  base_price = excluded.base_price,
  dietary_tags = excluded.dietary_tags,
  is_available = excluded.is_available,
  updated_at = now();

-- COMPLETE PUBLIC MENU SNAPSHOT: THE COOP, SAMBAZON, UNION STREET MARKET
-- The supplied UConn pages serve dated menus; offerings and prices may change.
-- Dietary tags are left empty rather than inferred from icons/allergen notes.
insert into public.menu_items (id, location_id, name, description, category, base_price, dietary_tags, is_available)
values
  ('20000000-0000-4000-8000-000000000402'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'BBQ Chicken Wrap & Fries', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Combos', 10.50, array[]::text[], true),
  ('341535e0-991f-5805-8bbc-b45676317fd5'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Buffalo Chicken Wrap & Fries', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Combos', 10.50, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000401'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Flex Meal Chicken Tenders & Fries', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Combos', 7.00, array[]::text[], true),
  ('4e5d36d1-6e47-56df-9cba-fed64a2f0169'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Honey Mustard Chicken Wrap & Fries', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Combos', 10.50, array[]::text[], true),
  ('924bd50a-e431-5162-800e-f98c4445e57e'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Large Chicken Tender Meal', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Combos', 11.50, array[]::text[], true),
  ('271ca319-9d65-58e2-8839-a36e88b95514'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Large Chicken Tenders & Fries', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Combos', 13.50, array[]::text[], true),
  ('d13ae147-a7cb-5db1-b817-af81c1b62d3a'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Small Chicken Tender Meal', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Combos', 6.50, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000403'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Small Chicken Tenders & Fries', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Combos', 8.50, array[]::text[], true),
  ('487ac4bd-2e2e-50ec-a352-4ec8619bc653'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'BBQ Crispy Chicken Wrap', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Wraps', 9.50, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000404'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Buffalo Crispy Chicken Wrap', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Wraps', 9.50, array[]::text[], true),
  ('13733197-908a-5418-a1ad-7f6e34a6175d'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Honey Mustard Crispy Chicken Wrap', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Wraps', 9.50, array[]::text[], true),
  ('61871f31-46b1-5d12-9ab2-eabeb1d43b36'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Order of Fries', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Sides', 3.50, array[]::text[], true),
  ('289ef847-abf8-53e0-b578-8dd3dbc6d91e'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free BBQ Chicken Wrap & Fries', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Gluten Free Wraps', 11.50, array[]::text[], true),
  ('d0d66812-ed71-5a89-a375-a538c2308370'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free BBQ Crispy Chicken Wrap', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Gluten Free Wraps', 11.00, array[]::text[], true),
  ('b1068183-2aa9-57a1-8362-c96c8305b830'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free Buffalo Chicken Wrap & Fries', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Gluten Free Wraps', 11.50, array[]::text[], true),
  ('3fc42a22-4bf1-50cd-a870-1cf94f8c0369'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free Buffalo Crispy Chicken Wrap', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Gluten Free Wraps', 11.00, array[]::text[], true),
  ('3d57a4fb-f48a-521f-a59c-bb6d1b61231e'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free Honey Mustard Chicken Wrap & Fries', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Gluten Free Wraps', 11.50, array[]::text[], true),
  ('3af5e588-fd69-5b8a-b8ba-38790d43f951'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free Honey Mustard Crispy Chicken Wrap', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Gluten Free Wraps', 11.00, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000411'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Huskies Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola, banana, blueberries, and coconut.', 'Açaí Bowls', 13.50, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000412'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Berry Açaí Bowl (Small)', 'SAMBAZON açaí topped with granola, banana, strawberries, and blueberries.', 'Açaí Bowls', 10.00, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000413'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Berry Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola, banana, strawberries, and blueberries.', 'Açaí Bowls', 13.00, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000414'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Protein Açaí Bowl (Small)', 'Açaí and peanut butter topped with granola, banana, almonds, cashews, cacao nibs, and coconut.', 'Açaí Bowls', 11.50, array[]::text[], true),
  ('9052f0a8-7944-5c5c-ab12-567cc0dd8b9d'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Protein Açaí Bowl (Regular)', 'Açaí and peanut butter topped with granola, banana, almonds, cashews, cacao nibs, and coconut.', 'Açaí Bowls', 13.50, array[]::text[], true),
  ('8c43201d-c866-57d1-abf8-b492ff7e0691'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Coconut Mango Açaí Bowl (Small)', 'SAMBAZON açaí topped with granola, banana, mango, and coconut.', 'Açaí Bowls', 8.00, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000415'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Coconut Mango Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola, banana, mango, and coconut.', 'Açaí Bowls', 11.00, array[]::text[], true),
  ('b80d0b59-ab65-5454-a6ed-9c4497340608'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Strawberry Sunrise Açaí Bowl (Small)', 'SAMBAZON açaí topped with granola, strawberries, mango, and honey.', 'Açaí Bowls', 8.00, array[]::text[], true),
  ('7ae4dbc3-3b34-52f2-87cd-a739b29b7b1e'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Strawberry Sunrise Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola, strawberries, mango, and honey.', 'Açaí Bowls', 11.00, array[]::text[], true),
  ('5452f9ea-97aa-59ba-b87c-e423f14150aa'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Chocolate PB Açaí Bowl (Small)', 'SAMBAZON açaí topped with granola, banana, peanut butter, chocolate chunks, and sauce.', 'Açaí Bowls', 9.00, array[]::text[], true),
  ('0c15f50e-7dba-57d1-b4b0-657b2612e7df'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Chocolate PB Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola, banana, peanut butter, chocolate chunks, and sauce.', 'Açaí Bowls', 12.00, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000416'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Create Your Own Açaí Bowl (Small)', 'SAMBAZON açaí topped with granola and banana; extra toppings cost more.', 'Açaí Bowls', 7.00, array[]::text[], true),
  ('86cf1b2a-0165-5482-826c-e5f2f69399c5'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Create Your Own Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola and banana; extra toppings cost more.', 'Açaí Bowls', 10.00, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000428'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Garden Side Salad', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Express', 4.00, array[]::text[], true),
  ('5f1e8d18-a256-5a86-8476-d4bc53cad737'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Gluten Free Ham & Cheese Sandwich', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Express', 5.75, array[]::text[], true),
  ('89dbb71e-cbf3-53ec-a7ae-1550584ffba6'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Greek Blueberry Yogurt w/ Granola Parfait', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Express', 4.75, array[]::text[], true),
  ('d4a3ddc7-2940-5332-ac1a-fcfcc95f9a1f'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Husky Peanut Butter & Jelly', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Express', 2.50, array[]::text[], true),
  ('b6a57196-ab50-589b-8125-7e69367cca9e'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Red Grapes By The Bunch', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Express', 4.25, array[]::text[], true),
  ('5ae6db14-3ac3-50da-b3c2-5f46c4839a4a'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Turkey and Cheese Sandwich', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Express', 4.25, array[]::text[], true),
  ('9fad3f63-4526-5c9a-a8e2-023e10d921dc'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '12oz Coffee', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.30, array[]::text[], true),
  ('19ee19dc-5882-5d2a-93b5-047bd9119811'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '12oz Milk', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 1.75, array[]::text[], true),
  ('31dc4c35-5e9e-55ab-b9c7-162d8adf424d'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '12oz Tea', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 1.55, array[]::text[], true),
  ('eb635595-305b-537d-be43-00fef02ba0b4'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '16oz Coffee', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.50, array[]::text[], true),
  ('ace7ce69-e21c-59e9-aa99-06ae37aae02d'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '16oz Hot Chai', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 4.00, array[]::text[], true),
  ('bbe24eb1-4e2e-5c04-85d7-04c67a9e51a7'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '16oz Tea', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 1.75, array[]::text[], true),
  ('b5e6bfcb-0888-535d-a6ba-434878b1f6a2'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '20oz Coffee', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.70, array[]::text[], true),
  ('6f2b23ba-1db3-502e-bc77-2f618c9a5d6a'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '20oz Iced Coffee', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.90, array[]::text[], true),
  ('e9b41a01-d74a-5d08-b862-c7a0b0ca70e4'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '20oz Iced Tea', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.50, array[]::text[], true),
  ('232b9e5f-1348-5733-98b0-9df2c5894e51'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Bacon Egg and Cheese Bagel', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 6.00, array[]::text[], true),
  ('e9bf636c-1b56-50e1-8fe9-c8d791ec1187'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Banana Bread', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.25, array[]::text[], true),
  ('e7ec4f6a-fc15-5c00-8e75-138dc0544f19'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Blueberry Muffin', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.25, array[]::text[], true),
  ('9665e53b-4e76-570a-b663-801fc233cdea'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chocolate Chip Muffin', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.25, array[]::text[], true),
  ('87863ed4-5c81-5115-8f87-bf5d06c8a8e5'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chocolate Croissant', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.50, array[]::text[], true),
  ('e8e02f8c-82d4-5d40-bb05-8fcf651b3e8b'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Cold Chai', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 4.00, array[]::text[], true),
  ('7b372309-7d8a-526f-9c59-c76fd5a874c7'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Croissant', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.50, array[]::text[], true),
  ('fa0313e3-0ade-54cf-9cf2-e26470787642'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Egg and Cheese Bagel', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 5.00, array[]::text[], true),
  ('aabf7388-32d1-5d54-8e26-ff366f9d68f8'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Gluten Free Egg And Cheese Bagel', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 6.00, array[]::text[], true),
  ('639b2b64-241a-5316-a284-d9a244482b16'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Hot Chocolate', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 3.00, array[]::text[], true),
  ('39583c84-558f-579c-8477-1df50738bb99'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Hot Cocoa', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 3.00, array[]::text[], true),
  ('856390cb-0b99-5d73-9af2-09e370d84c02'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Hot Matcha', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 4.00, array[]::text[], true),
  ('6f91048c-9c38-574d-a3cf-58ada5b8b50d'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Iced Matcha', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 4.00, array[]::text[], true),
  ('c985a2b2-963c-52a8-a14e-3962ebea4999'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Italian Soda', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.75, array[]::text[], true),
  ('ebd997e9-b4ce-5cc2-a422-2c9d9bae73c5'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Large Chocolate Chip Cookie', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.25, array[]::text[], true),
  ('93f5b25e-df58-580e-ab6c-ae8c4312391d'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Large Cocoa Coffee', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.75, array[]::text[], true),
  ('314a6330-fda9-5b8d-baae-22e584dc1f60'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Large Milk Steamer', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 3.00, array[]::text[], true),
  ('8d848827-44e2-5414-807d-81a55ddb7bdf'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Medium Milk Steamer', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.50, array[]::text[], true),
  ('da3ac76f-2f8a-5fd2-a04e-bf971a5589a3'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Monin Syrup Option', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 0.95, array[]::text[], true),
  ('27ff11d2-e5a5-58cd-9cd7-fa6537a8020d'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Raspberry Croissant', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.50, array[]::text[], true),
  ('20606e5b-3089-5339-8e35-3ee0aabdf9c7'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Sausage Egg and Cheese Biscuit', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 6.00, array[]::text[], true),
  ('a7570ed1-6db6-56eb-a944-ab76c78a5b43'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Small Milk Steamer', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.00, array[]::text[], true),
  ('90dd0c2c-6bd9-51e6-b549-4f5f3faee4a2'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Spritzer', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.75, array[]::text[], true),
  ('06f574ac-702c-56c9-a007-72dc20f2848a'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Wrapped Brownie', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 2.25, array[]::text[], true),
  ('db09e784-0ad0-5d9b-863b-5bfde2aa93c4'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Vegan Egg And Cheese On Bagel', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe', 6.00, array[]::text[], true),
  ('4ec8bb83-8064-56df-8330-96f93c02a043'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Asiago Cheese Bagel', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe Bakery', 1.95, array[]::text[], true),
  ('db225c2a-67cf-512d-a5ea-4cda79fed360'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Cinnamon Raisin Bagel', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe Bakery', 1.95, array[]::text[], true),
  ('a5d92e9a-977d-5ba4-a845-dca2838959b4'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Everything Bagel', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe Bakery', 1.95, array[]::text[], true),
  ('fe94f5fa-5762-5263-b379-d2e1d43633ef'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Gluten Free Brownies', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe Bakery', 2.25, array[]::text[], true),
  ('3b74e7b7-474f-5cc7-8386-5e24df7792a7'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Jalapeno Cheddar Bagel', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe Bakery', 1.95, array[]::text[], true),
  ('0cc005fc-a963-5d83-b86d-3533981d4960'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Plain Bagel', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe Bakery', 1.95, array[]::text[], true),
  ('80a77035-679d-5175-943c-ea5cf2d5b188'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Vegan Chocolate Chip Cookie', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe Bakery', 2.25, array[]::text[], true),
  ('3602164e-36d0-56bd-8913-2b9efeb917fb'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'California Chicken and Avocado Baguette', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe Sandwiches', 7.45, array[]::text[], true),
  ('d0e2defb-f543-54b5-971b-2117eecf3fe8'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Caprese Baguette', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe Sandwiches', 6.25, array[]::text[], true),
  ('6abc8dc6-0e0f-5b61-9230-8ab587019761'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Italian Combo', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Market Cafe Sandwiches', 5.95, array[]::text[], true),
  ('ba3f1c9a-ab99-55fd-bea8-4b4025f465b0'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Beef Burrito', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Burritos', 8.75, array[]::text[], true),
  ('892da8d5-0539-555b-86e5-e7d154f2e499'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Beyond Beef Burrito', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Burritos', 8.75, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000421'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chicken Burrito', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Burritos', 8.55, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000422'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Veggie Bean Burrito', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Burritos', 8.75, array[]::text[], true),
  ('b58fa2ae-0b28-5a83-a75e-af161c4fefdf'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Beef Taco Salad', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Salads', 9.75, array[]::text[], true),
  ('9b8e8139-5445-563e-b807-e141fac62e06'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Beyond Beef Taco Salad', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Salads', 9.75, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000423'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chicken Taco Salad', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Salads', 9.75, array[]::text[], true),
  ('ea896a7d-1e13-58b2-bb5e-bf1fed6363da'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Veggie Bean Taco Salad', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Salads', 9.75, array[]::text[], true),
  ('d50f09b6-a5ff-5a57-998f-dcb048ad0a25'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chips and Guacamole', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada', 5.25, array[]::text[], true),
  ('3475782a-a5bc-5aa3-bf4b-c5294aee20a1'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chips and Salsa', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada', 4.75, array[]::text[], true),
  ('2fffebd2-145a-5ca5-b6e5-6d577eebcfa3'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Queso & Chips', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada', 4.25, array[]::text[], true),
  ('6ad9a5ad-3224-5705-af98-4029e02b44b0'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Tortilla Chips (Side)', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada', 2.75, array[]::text[], true),
  ('3403ecb7-1d99-58f9-899a-5d585acbe4ce'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Beyond Beef Naked Burrito Bowl', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Naked Burritos', 8.75, array[]::text[], true),
  ('81e55f27-643a-562a-8af7-3605c7fcc450'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Naked Beef Bowl', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Naked Burritos', 8.75, array[]::text[], true),
  ('c360cf92-910a-5c77-bf7a-73559d06fc2a'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Naked Chicken Bowl', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Naked Burritos', 8.75, array[]::text[], true),
  ('93d442c1-2bff-54bc-8177-622db5dd6e34'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Naked Veggie Bean Bowl', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Tostada Naked Burritos', 8.75, array[]::text[], true),
  ('bf865e63-dbef-522a-8b53-c69ab2d8cd7a'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chef Special Bowl w/o Borders', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Bowls Without Borders', 9.99, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000424'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Build Your Own Salad', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Good Earth Salads', 6.75, array[]::text[], true),
  ('9e2dc29a-b95d-5b73-b40a-b9ab4550c5f4'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Build Your Own Salad Wrap', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Good Earth Wraps', 7.00, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000425'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Cheese Pizza', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Pompeii Pizza', 3.75, array[]::text[], true),
  ('78951518-b2f3-51e3-9b86-2f1c3fa83422'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Gluten Free Pizza', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Pompeii Pizza', 8.75, array[]::text[], true),
  ('22cbac4c-6826-51b4-9658-0d5607b7a7db'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Pepperoni Pizza', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Pompeii Pizza', 4.25, array[]::text[], true),
  ('115f010e-7ecb-5e57-9f99-310dac783e29'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '3 Garlic Knots with Dipping Sauce', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Pompeii Subs and Pasta', 5.50, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000426'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chicken Parm Sub', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Pompeii Subs and Pasta', 7.75, array[]::text[], true),
  ('b77cb3d8-bd7a-5a1d-a474-543b337b1a4f'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chicken Parmesan', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Pompeii Subs and Pasta', 3.40, array[]::text[], true),
  ('6670c436-db30-5d83-ae97-3ea9d0a41869'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Gluten Free Pasta w/ Marinara', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Pompeii Subs and Pasta', 8.50, array[]::text[], true),
  ('f6fc5c0a-8c65-57dc-8d59-9689ed7ad755'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Pasta & Alfredo Sauce', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Pompeii Subs and Pasta', 6.75, array[]::text[], true),
  ('fb63986e-bdf2-5f1f-8aab-e7c37589152e'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Pasta and Grinder Extras', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Pompeii Subs and Pasta', 0.95, array[]::text[], true),
  ('26642e37-4235-500b-b942-4f1997498305'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Pasta and Marinara', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Pompeii Subs and Pasta', 6.75, array[]::text[], true),
  ('0baddba0-6e7e-542f-9e66-aa7a9803421f'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Steamed Broccoli', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Pompeii Subs and Pasta', 1.50, array[]::text[], true),
  ('bb89239e-0f0e-58d3-aeba-37e012ae6982'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Large Chicken Tortilla Soup', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Soups / Mac and Cheese', 8.25, array[]::text[], true),
  ('867e4034-7c76-55ed-b355-6af23ed1f9b9'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Large White Mac & Cheese', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Soups / Mac and Cheese', 8.25, array[]::text[], true),
  ('b010e64b-ced7-5f7e-b7db-2268a2853416'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Small Chicken Tortilla Soup', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Soups / Mac and Cheese', 6.25, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000427'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Small White Mac & Cheese', 'UConn menu listing; see the official menu for current ingredients and availability.', 'Soups / Mac and Cheese', 6.25, array[]::text[], true)
on conflict (id) do update set
  location_id = excluded.location_id,
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  base_price = excluded.base_price,
  dietary_tags = excluded.dietary_tags,
  is_available = excluded.is_available,
  updated_at = now();

-- ============================================================================
-- 4. MODIFIER GROUPS & MODIFIER OPTIONS
-- ============================================================================
-- Selection constraints from migration:
--   check (min_select <= max_select)
--   check (not is_required or min_select > 0)
-- When is_required = true, min_select must be >= 1.

-- ----------------------------------------------------------------------------
-- Item: Iced Vanilla Latte (item-101)
-- ----------------------------------------------------------------------------
-- Group 1: Size (Required, pick 1)
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000101'::uuid,
  '20000000-0000-4000-8000-000000000101'::uuid,
  'Size',
  true,
  1,
  1,
  1
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000101'::uuid, '30000000-0000-4000-8000-000000000101'::uuid, 'Medium (16oz)', 0.00, true, 1),
  ('40000000-0000-4000-8000-000000000102'::uuid, '30000000-0000-4000-8000-000000000101'::uuid, 'Large (20oz)', 0.75, true, 2);

-- Group 2: Milk Alternative (Optional, pick up to 1)
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000102'::uuid,
  '20000000-0000-4000-8000-000000000101'::uuid,
  'Milk Alternative',
  false,
  0,
  1,
  2
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000103'::uuid, '30000000-0000-4000-8000-000000000102'::uuid, 'Whole Milk', 0.00, true, 1),
  ('40000000-0000-4000-8000-000000000104'::uuid, '30000000-0000-4000-8000-000000000102'::uuid, 'Oat Milk', 0.80, true, 2),
  ('40000000-0000-4000-8000-000000000105'::uuid, '30000000-0000-4000-8000-000000000102'::uuid, 'Almond Milk', 0.80, true, 3);

-- Group 3: Add-ons (Optional, pick up to 3)
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000103'::uuid,
  '20000000-0000-4000-8000-000000000101'::uuid,
  'Add-ons',
  false,
  0,
  3,
  3
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000106'::uuid, '30000000-0000-4000-8000-000000000103'::uuid, 'Extra Espresso Shot', 1.00, true, 1),
  ('40000000-0000-4000-8000-000000000107'::uuid, '30000000-0000-4000-8000-000000000103'::uuid, 'Vanilla Syrup', 0.50, true, 2),
  ('40000000-0000-4000-8000-000000000108'::uuid, '30000000-0000-4000-8000-000000000103'::uuid, 'Caramel Drizzle', 0.50, true, 3);

-- ----------------------------------------------------------------------------
-- Item: Cold Brew Coffee (item-102)
-- ----------------------------------------------------------------------------
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000104'::uuid,
  '20000000-0000-4000-8000-000000000102'::uuid,
  'Size',
  true,
  1,
  1,
  1
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000109'::uuid, '30000000-0000-4000-8000-000000000104'::uuid, 'Medium (16oz)', 0.00, true, 1),
  ('40000000-0000-4000-8000-000000000110'::uuid, '30000000-0000-4000-8000-000000000104'::uuid, 'Large (20oz)', 0.60, true, 2);

-- ----------------------------------------------------------------------------
-- Item: Drip Coffee (item-103)
-- ----------------------------------------------------------------------------
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000105'::uuid,
  '20000000-0000-4000-8000-000000000103'::uuid,
  'Size',
  true,
  1,
  1,
  1
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000111'::uuid, '30000000-0000-4000-8000-000000000105'::uuid, 'Small (12oz)', 0.00, true, 1),
  ('40000000-0000-4000-8000-000000000112'::uuid, '30000000-0000-4000-8000-000000000105'::uuid, 'Medium (16oz)', 0.60, true, 2),
  ('40000000-0000-4000-8000-000000000113'::uuid, '30000000-0000-4000-8000-000000000105'::uuid, 'Large (20oz)', 1.10, true, 3);

-- ----------------------------------------------------------------------------
-- Item: Asiago Bagel Sandwich (item-104)
-- ----------------------------------------------------------------------------
-- Group 1: Bagel Choice (Required, pick 1)
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000106'::uuid,
  '20000000-0000-4000-8000-000000000104'::uuid,
  'Bagel',
  true,
  1,
  1,
  1
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000114'::uuid, '30000000-0000-4000-8000-000000000106'::uuid, 'Asiago', 0.00, true, 1),
  ('40000000-0000-4000-8000-000000000115'::uuid, '30000000-0000-4000-8000-000000000106'::uuid, 'Everything', 0.00, true, 2),
  ('40000000-0000-4000-8000-000000000116'::uuid, '30000000-0000-4000-8000-000000000106'::uuid, 'Plain', 0.00, true, 3);

-- Group 2: Protein (Optional, pick up to 1)
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000107'::uuid,
  '20000000-0000-4000-8000-000000000104'::uuid,
  'Protein',
  false,
  0,
  1,
  2
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000117'::uuid, '30000000-0000-4000-8000-000000000107'::uuid, 'Bacon', 1.25, true, 1),
  ('40000000-0000-4000-8000-000000000118'::uuid, '30000000-0000-4000-8000-000000000107'::uuid, 'Sausage', 1.25, true, 2),
  ('40000000-0000-4000-8000-000000000119'::uuid, '30000000-0000-4000-8000-000000000107'::uuid, 'No Protein', 0.00, true, 3);

-- Group 3: Toast (Optional, pick up to 1)
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000108'::uuid,
  '20000000-0000-4000-8000-000000000104'::uuid,
  'Toast',
  false,
  0,
  1,
  3
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000120'::uuid, '30000000-0000-4000-8000-000000000108'::uuid, 'Toasted', 0.00, true, 1),
  ('40000000-0000-4000-8000-000000000121'::uuid, '30000000-0000-4000-8000-000000000108'::uuid, 'Not Toasted', 0.00, true, 2);

-- ----------------------------------------------------------------------------
-- Item: Turkey Avocado Wrap (item-201)
-- ----------------------------------------------------------------------------
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000201'::uuid,
  '20000000-0000-4000-8000-000000000201'::uuid,
  'Wrap',
  true,
  1,
  1,
  1
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000201'::uuid, '30000000-0000-4000-8000-000000000201'::uuid, 'Whole Wheat', 0.00, true, 1),
  ('40000000-0000-4000-8000-000000000202'::uuid, '30000000-0000-4000-8000-000000000201'::uuid, 'Spinach', 0.00, true, 2),
  ('40000000-0000-4000-8000-000000000203'::uuid, '30000000-0000-4000-8000-000000000201'::uuid, 'Plain Flour', 0.00, true, 3);

-- ----------------------------------------------------------------------------
-- Item: Matcha Latte (item-203)
-- ----------------------------------------------------------------------------
-- Group 1: Milk (Required, pick 1)
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000202'::uuid,
  '20000000-0000-4000-8000-000000000203'::uuid,
  'Milk',
  true,
  1,
  1,
  1
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000204'::uuid, '30000000-0000-4000-8000-000000000202'::uuid, 'Whole Milk', 0.00, true, 1),
  ('40000000-0000-4000-8000-000000000205'::uuid, '30000000-0000-4000-8000-000000000202'::uuid, 'Oat Milk', 0.75, true, 2),
  ('40000000-0000-4000-8000-000000000206'::uuid, '30000000-0000-4000-8000-000000000202'::uuid, 'Almond Milk', 0.75, true, 3);

-- Group 2: Sweetness (Optional, pick up to 1)
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000203'::uuid,
  '20000000-0000-4000-8000-000000000203'::uuid,
  'Sweetness',
  false,
  0,
  1,
  2
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000207'::uuid, '30000000-0000-4000-8000-000000000203'::uuid, 'Unsweetened', 0.00, true, 1),
  ('40000000-0000-4000-8000-000000000208'::uuid, '30000000-0000-4000-8000-000000000203'::uuid, 'Lightly Sweet', 0.00, true, 2),
  ('40000000-0000-4000-8000-000000000209'::uuid, '30000000-0000-4000-8000-000000000203'::uuid, 'Sweet', 0.00, true, 3);

-- ----------------------------------------------------------------------------
-- Item: Iced Spiced Chai Latte (item-205)
-- ----------------------------------------------------------------------------
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order)
values (
  '30000000-0000-4000-8000-000000000204'::uuid,
  '20000000-0000-4000-8000-000000000205'::uuid,
  'Milk Choice',
  true,
  1,
  1,
  1
);
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order)
values
  ('40000000-0000-4000-8000-000000000210'::uuid, '30000000-0000-4000-8000-000000000204'::uuid, 'Whole Milk', 0.00, true, 1),
  ('40000000-0000-4000-8000-000000000211'::uuid, '30000000-0000-4000-8000-000000000204'::uuid, 'Oat Milk', 0.80, true, 2),
  ('40000000-0000-4000-8000-000000000212'::uuid, '30000000-0000-4000-8000-000000000204'::uuid, 'Almond Milk', 0.80, true, 3);

commit;
