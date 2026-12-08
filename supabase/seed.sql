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
  ('20000000-0000-4000-8000-000000000402'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'BBQ Chicken Wrap & Fries', 'A crispy chicken wrap with barbecue sauce and golden fries on the side.', 'Combos', 10.50, array[]::text[], true),
  ('341535e0-991f-5805-8bbc-b45676317fd5'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Buffalo Chicken Wrap & Fries', 'A crispy chicken wrap with buffalo sauce and golden fries on the side.', 'Combos', 10.50, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000401'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Flex Meal Chicken Tenders & Fries', 'A hearty serving of crispy chicken tenders with golden fries.', 'Combos', 7.00, array[]::text[], true),
  ('4e5d36d1-6e47-56df-9cba-fed64a2f0169'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Honey Mustard Chicken Wrap & Fries', 'A crispy chicken wrap with honey mustard sauce and golden fries on the side.', 'Combos', 10.50, array[]::text[], true),
  ('924bd50a-e431-5162-800e-f98c4445e57e'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Large Chicken Tender Meal', 'Crispy chicken tenders served as a filling meal.', 'Combos', 11.50, array[]::text[], true),
  ('271ca319-9d65-58e2-8839-a36e88b95514'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Large Chicken Tenders & Fries', 'A hearty serving of crispy chicken tenders with golden fries.', 'Combos', 13.50, array[]::text[], true),
  ('d13ae147-a7cb-5db1-b817-af81c1b62d3a'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Small Chicken Tender Meal', 'Crispy chicken tenders served as a filling meal.', 'Combos', 6.50, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000403'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Small Chicken Tenders & Fries', 'A hearty serving of crispy chicken tenders with golden fries.', 'Combos', 8.50, array[]::text[], true),
  ('487ac4bd-2e2e-50ec-a352-4ec8619bc653'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'BBQ Crispy Chicken Wrap', 'A crispy chicken wrap with barbecue sauce.', 'Wraps', 9.50, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000404'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Buffalo Crispy Chicken Wrap', 'A crispy chicken wrap with buffalo sauce.', 'Wraps', 9.50, array[]::text[], true),
  ('13733197-908a-5418-a1ad-7f6e34a6175d'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Honey Mustard Crispy Chicken Wrap', 'A crispy chicken wrap with honey mustard sauce.', 'Wraps', 9.50, array[]::text[], true),
  ('61871f31-46b1-5d12-9ab2-eabeb1d43b36'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Order of Fries', 'A warm, golden side of fries, ready to pair with a campus favorite.', 'Sides', 3.50, array[]::text[], true),
  ('289ef847-abf8-53e0-b578-8dd3dbc6d91e'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free BBQ Chicken Wrap & Fries', 'A chicken wrap on a gluten-free wrap with barbecue sauce and golden fries on the side.', 'Gluten Free Wraps', 11.50, array['gluten-free']::text[], true),
  ('d0d66812-ed71-5a89-a375-a538c2308370'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free BBQ Crispy Chicken Wrap', 'A chicken wrap on a gluten-free wrap with barbecue sauce.', 'Gluten Free Wraps', 11.00, array['gluten-free']::text[], true),
  ('b1068183-2aa9-57a1-8362-c96c8305b830'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free Buffalo Chicken Wrap & Fries', 'A chicken wrap on a gluten-free wrap with buffalo sauce and golden fries on the side.', 'Gluten Free Wraps', 11.50, array['gluten-free']::text[], true),
  ('3fc42a22-4bf1-50cd-a870-1cf94f8c0369'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free Buffalo Crispy Chicken Wrap', 'A chicken wrap on a gluten-free wrap with buffalo sauce.', 'Gluten Free Wraps', 11.00, array['gluten-free']::text[], true),
  ('3d57a4fb-f48a-521f-a59c-bb6d1b61231e'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free Honey Mustard Chicken Wrap & Fries', 'A chicken wrap on a gluten-free wrap with honey mustard sauce and golden fries on the side.', 'Gluten Free Wraps', 11.50, array['gluten-free']::text[], true),
  ('3af5e588-fd69-5b8a-b8ba-38790d43f951'::uuid, 'c9b44fb2-0bf3-508c-ad82-ba47124e8d30'::uuid, 'Gluten Free Honey Mustard Crispy Chicken Wrap', 'A chicken wrap on a gluten-free wrap with honey mustard sauce.', 'Gluten Free Wraps', 11.00, array['gluten-free']::text[], true),
  ('20000000-0000-4000-8000-000000000411'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Huskies Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola, banana, blueberries, and coconut.', 'Açaí Bowls', 13.50, array['vegetarian']::text[], true),
  ('20000000-0000-4000-8000-000000000412'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Berry Açaí Bowl (Small)', 'SAMBAZON açaí topped with granola, banana, strawberries, and blueberries.', 'Açaí Bowls', 10.00, array['vegetarian']::text[], true),
  ('20000000-0000-4000-8000-000000000413'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Berry Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola, banana, strawberries, and blueberries.', 'Açaí Bowls', 13.00, array['vegetarian']::text[], true),
  ('20000000-0000-4000-8000-000000000414'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Protein Açaí Bowl (Small)', 'Açaí and peanut butter topped with granola, banana, almonds, cashews, cacao nibs, and coconut.', 'Açaí Bowls', 11.50, array['vegetarian']::text[], true),
  ('9052f0a8-7944-5c5c-ab12-567cc0dd8b9d'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Protein Açaí Bowl (Regular)', 'Açaí and peanut butter topped with granola, banana, almonds, cashews, cacao nibs, and coconut.', 'Açaí Bowls', 13.50, array['vegetarian']::text[], true),
  ('8c43201d-c866-57d1-abf8-b492ff7e0691'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Coconut Mango Açaí Bowl (Small)', 'SAMBAZON açaí topped with granola, banana, mango, and coconut.', 'Açaí Bowls', 8.00, array['vegetarian']::text[], true),
  ('20000000-0000-4000-8000-000000000415'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Coconut Mango Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola, banana, mango, and coconut.', 'Açaí Bowls', 11.00, array['vegetarian']::text[], true),
  ('b80d0b59-ab65-5454-a6ed-9c4497340608'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Strawberry Sunrise Açaí Bowl (Small)', 'SAMBAZON açaí topped with granola, strawberries, mango, and honey.', 'Açaí Bowls', 8.00, array['vegetarian']::text[], true),
  ('7ae4dbc3-3b34-52f2-87cd-a739b29b7b1e'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Strawberry Sunrise Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola, strawberries, mango, and honey.', 'Açaí Bowls', 11.00, array['vegetarian']::text[], true),
  ('5452f9ea-97aa-59ba-b87c-e423f14150aa'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Chocolate PB Açaí Bowl (Small)', 'SAMBAZON açaí topped with granola, banana, peanut butter, chocolate chunks, and sauce.', 'Açaí Bowls', 9.00, array['vegetarian']::text[], true),
  ('0c15f50e-7dba-57d1-b4b0-657b2612e7df'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Chocolate PB Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola, banana, peanut butter, chocolate chunks, and sauce.', 'Açaí Bowls', 12.00, array['vegetarian']::text[], true),
  ('20000000-0000-4000-8000-000000000416'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Create Your Own Açaí Bowl (Small)', 'SAMBAZON açaí topped with granola and banana; extra toppings cost more.', 'Açaí Bowls', 7.00, array['vegetarian']::text[], true),
  ('86cf1b2a-0165-5482-826c-e5f2f69399c5'::uuid, 'eec62073-f311-5828-b712-469a59089c53'::uuid, 'Create Your Own Açaí Bowl (Regular)', 'SAMBAZON açaí topped with granola and banana; extra toppings cost more.', 'Açaí Bowls', 10.00, array['vegetarian']::text[], true),
  ('20000000-0000-4000-8000-000000000428'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Garden Side Salad', 'A fresh, crisp garden salad for a light meal or easy side.', 'Market Express', 4.00, array['vegetarian']::text[], true),
  ('5f1e8d18-a256-5a86-8476-d4bc53cad737'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Gluten Free Ham & Cheese Sandwich', 'A savory ham and cheese sandwich on a gluten-free bread option.', 'Market Express', 5.75, array['gluten-free']::text[], true),
  ('89dbb71e-cbf3-53ec-a7ae-1550584ffba6'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Greek Blueberry Yogurt w/ Granola Parfait', 'Creamy Greek-style yogurt layered with blueberries and crunchy granola.', 'Market Express', 4.75, array[]::text[], true),
  ('d4a3ddc7-2940-5332-ac1a-fcfcc95f9a1f'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Husky Peanut Butter & Jelly', 'A classic peanut butter and jelly sandwich, packed for an easy grab-and-go bite.', 'Market Express', 2.50, array[]::text[], true),
  ('b6a57196-ab50-589b-8125-7e69367cca9e'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Red Grapes By The Bunch', 'A refreshing bunch of red grapes, ready to enjoy on the go.', 'Market Express', 4.25, array[]::text[], true),
  ('5ae6db14-3ac3-50da-b3c2-5f46c4839a4a'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Turkey and Cheese Sandwich', 'Sliced turkey and cheese stacked in a convenient grab-and-go sandwich.', 'Market Express', 4.25, array[]::text[], true),
  ('9fad3f63-4526-5c9a-a8e2-023e10d921dc'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '12oz Coffee', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 2.30, array[]::text[], true),
  ('19ee19dc-5882-5d2a-93b5-047bd9119811'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '12oz Milk', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 1.75, array[]::text[], true),
  ('31dc4c35-5e9e-55ab-b9c7-162d8adf424d'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '12oz Tea', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 1.55, array[]::text[], true),
  ('eb635595-305b-537d-be43-00fef02ba0b4'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '16oz Coffee', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 2.50, array[]::text[], true),
  ('ace7ce69-e21c-59e9-aa99-06ae37aae02d'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '16oz Hot Chai', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 4.00, array[]::text[], true),
  ('bbe24eb1-4e2e-5c04-85d7-04c67a9e51a7'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '16oz Tea', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 1.75, array[]::text[], true),
  ('b5e6bfcb-0888-535d-a6ba-434878b1f6a2'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '20oz Coffee', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 2.70, array[]::text[], true),
  ('6f2b23ba-1db3-502e-bc77-2f618c9a5d6a'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '20oz Iced Coffee', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 2.90, array[]::text[], true),
  ('e9b41a01-d74a-5d08-b862-c7a0b0ca70e4'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '20oz Iced Tea', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 2.50, array[]::text[], true),
  ('232b9e5f-1348-5733-98b0-9df2c5894e51'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Bacon Egg and Cheese Bagel', 'A warm bagel sandwich with bacon egg and cheese bagel, made for a satisfying breakfast.', 'Market Cafe', 6.00, array['vegetarian']::text[], true),
  ('e9bf636c-1b56-50e1-8fe9-c8d791ec1187'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Banana Bread', 'A tender, bakery-style banana bread with a comforting fresh-baked finish.', 'Market Cafe', 2.25, array[]::text[], true),
  ('e7ec4f6a-fc15-5c00-8e75-138dc0544f19'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Blueberry Muffin', 'A tender, bakery-style blueberry muffin with a comforting fresh-baked finish.', 'Market Cafe', 2.25, array[]::text[], true),
  ('9665e53b-4e76-570a-b663-801fc233cdea'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chocolate Chip Muffin', 'A tender, bakery-style chocolate chip muffin with a comforting fresh-baked finish.', 'Market Cafe', 2.25, array[]::text[], true),
  ('87863ed4-5c81-5115-8f87-bf5d06c8a8e5'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chocolate Croissant', 'A tender, bakery-style chocolate croissant with a comforting fresh-baked finish.', 'Market Cafe', 2.50, array[]::text[], true),
  ('e8e02f8c-82d4-5d40-bb05-8fcf651b3e8b'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Cold Chai', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 4.00, array[]::text[], true),
  ('7b372309-7d8a-526f-9c59-c76fd5a874c7'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Croissant', 'A tender, bakery-style croissant with a comforting fresh-baked finish.', 'Market Cafe', 2.50, array[]::text[], true),
  ('fa0313e3-0ade-54cf-9cf2-e26470787642'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Egg and Cheese Bagel', 'A warm bagel sandwich with egg and cheese bagel, made for a satisfying breakfast.', 'Market Cafe', 5.00, array['vegetarian']::text[], true),
  ('aabf7388-32d1-5d54-8e26-ff366f9d68f8'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Gluten Free Egg And Cheese Bagel', 'A warm bagel sandwich with egg and cheese bagel, made for a satisfying breakfast.', 'Market Cafe', 6.00, array['gluten-free', 'vegetarian']::text[], true),
  ('639b2b64-241a-5316-a284-d9a244482b16'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Hot Chocolate', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 3.00, array[]::text[], true),
  ('39583c84-558f-579c-8477-1df50738bb99'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Hot Cocoa', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 3.00, array[]::text[], true),
  ('856390cb-0b99-5d73-9af2-09e370d84c02'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Hot Matcha', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 4.00, array[]::text[], true),
  ('6f91048c-9c38-574d-a3cf-58ada5b8b50d'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Iced Matcha', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 4.00, array[]::text[], true),
  ('c985a2b2-963c-52a8-a14e-3962ebea4999'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Italian Soda', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 2.75, array[]::text[], true),
  ('ebd997e9-b4ce-5cc2-a422-2c9d9bae73c5'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Large Chocolate Chip Cookie', 'A tender, bakery-style large chocolate chip cookie with a comforting fresh-baked finish.', 'Market Cafe', 2.25, array[]::text[], true),
  ('93f5b25e-df58-580e-ab6c-ae8c4312391d'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Large Cocoa Coffee', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 2.75, array[]::text[], true),
  ('314a6330-fda9-5b8d-baae-22e584dc1f60'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Large Milk Steamer', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 3.00, array[]::text[], true),
  ('8d848827-44e2-5414-807d-81a55ddb7bdf'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Medium Milk Steamer', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 2.50, array[]::text[], true),
  ('da3ac76f-2f8a-5fd2-a04e-bf971a5589a3'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Monin Syrup Option', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 0.95, array[]::text[], true),
  ('27ff11d2-e5a5-58cd-9cd7-fa6537a8020d'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Raspberry Croissant', 'A tender, bakery-style raspberry croissant with a comforting fresh-baked finish.', 'Market Cafe', 2.50, array[]::text[], true),
  ('20606e5b-3089-5339-8e35-3ee0aabdf9c7'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Sausage Egg and Cheese Biscuit', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 6.00, array[]::text[], true),
  ('a7570ed1-6db6-56eb-a944-ab76c78a5b43'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Small Milk Steamer', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 2.00, array[]::text[], true),
  ('90dd0c2c-6bd9-51e6-b549-4f5f3faee4a2'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Spritzer', 'A campus café favorite from the Market Cafe menu, prepared for a quick and satisfying bite.', 'Market Cafe', 2.75, array[]::text[], true),
  ('06f574ac-702c-56c9-a007-72dc20f2848a'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Wrapped Brownie', 'A tender, bakery-style wrapped brownie with a comforting fresh-baked finish.', 'Market Cafe', 2.25, array[]::text[], true),
  ('db09e784-0ad0-5d9b-863b-5bfde2aa93c4'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Vegan Egg And Cheese On Bagel', 'A warm bagel sandwich with egg and cheese on bagel, made for a satisfying breakfast.', 'Market Cafe', 6.00, array['vegan', 'vegetarian']::text[], true),
  ('4ec8bb83-8064-56df-8330-96f93c02a043'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Asiago Cheese Bagel', 'A fresh-baked asiago cheese bagel, a simple café classic for breakfast or a snack.', 'Market Cafe Bakery', 1.95, array['vegetarian']::text[], true),
  ('db225c2a-67cf-512d-a5ea-4cda79fed360'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Cinnamon Raisin Bagel', 'A fresh-baked cinnamon raisin bagel, a simple café classic for breakfast or a snack.', 'Market Cafe Bakery', 1.95, array['vegetarian']::text[], true),
  ('a5d92e9a-977d-5ba4-a845-dca2838959b4'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Everything Bagel', 'A fresh-baked everything bagel, a simple café classic for breakfast or a snack.', 'Market Cafe Bakery', 1.95, array['vegetarian']::text[], true),
  ('fe94f5fa-5762-5263-b379-d2e1d43633ef'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Gluten Free Brownies', 'A tender, bakery-style gluten free brownies with a comforting fresh-baked finish.', 'Market Cafe Bakery', 2.25, array['gluten-free']::text[], true),
  ('3b74e7b7-474f-5cc7-8386-5e24df7792a7'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Jalapeno Cheddar Bagel', 'A fresh-baked jalapeno cheddar bagel, a simple café classic for breakfast or a snack.', 'Market Cafe Bakery', 1.95, array[]::text[], true),
  ('0cc005fc-a963-5d83-b86d-3533981d4960'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Plain Bagel', 'A fresh-baked plain bagel, a simple café classic for breakfast or a snack.', 'Market Cafe Bakery', 1.95, array['vegetarian']::text[], true),
  ('80a77035-679d-5175-943c-ea5cf2d5b188'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Vegan Chocolate Chip Cookie', 'A tender, bakery-style vegan chocolate chip cookie with a comforting fresh-baked finish.', 'Market Cafe Bakery', 2.25, array['vegan', 'vegetarian']::text[], true),
  ('3602164e-36d0-56bd-8913-2b9efeb917fb'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'California Chicken and Avocado Baguette', 'A fresh café sandwich featuring california chicken and avocado baguette, made for an easy, satisfying lunch.', 'Market Cafe Sandwiches', 7.45, array[]::text[], true),
  ('d0e2defb-f543-54b5-971b-2117eecf3fe8'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Caprese Baguette', 'A fresh café sandwich featuring caprese baguette, made for an easy, satisfying lunch.', 'Market Cafe Sandwiches', 6.25, array['vegetarian']::text[], true),
  ('6abc8dc6-0e0f-5b61-9230-8ab587019761'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Italian Combo', 'A fresh café sandwich featuring italian combo, made for an easy, satisfying lunch.', 'Market Cafe Sandwiches', 5.95, array[]::text[], true),
  ('ba3f1c9a-ab99-55fd-bea8-4b4025f465b0'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Beef Burrito', 'A warm tortilla wrapped around a savory beef filling, built for a hearty campus lunch.', 'Tostada Burritos', 8.75, array[]::text[], true),
  ('892da8d5-0539-555b-86e5-e7d154f2e499'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Beyond Beef Burrito', 'A warm tortilla wrapped around a savory plant-based Beyond beef filling, built for a hearty campus lunch.', 'Tostada Burritos', 8.75, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000421'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chicken Burrito', 'A warm tortilla wrapped around a savory chicken filling, built for a hearty campus lunch.', 'Tostada Burritos', 8.55, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000422'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Veggie Bean Burrito', 'A warm tortilla wrapped around a savory seasoned veggie and bean filling, built for a hearty campus lunch.', 'Tostada Burritos', 8.75, array['vegetarian']::text[], true),
  ('b58fa2ae-0b28-5a83-a75e-af161c4fefdf'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Beef Taco Salad', 'A crisp taco-style salad topped with savory beef flavor and a satisfying mix of textures.', 'Tostada Salads', 9.75, array[]::text[], true),
  ('9b8e8139-5445-563e-b807-e141fac62e06'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Beyond Beef Taco Salad', 'A crisp taco-style salad topped with savory plant-based Beyond beef flavor and a satisfying mix of textures.', 'Tostada Salads', 9.75, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000423'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chicken Taco Salad', 'A crisp taco-style salad topped with savory chicken flavor and a satisfying mix of textures.', 'Tostada Salads', 9.75, array[]::text[], true),
  ('ea896a7d-1e13-58b2-bb5e-bf1fed6363da'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Veggie Bean Taco Salad', 'A crisp taco-style salad topped with savory seasoned veggie and bean flavor and a satisfying mix of textures.', 'Tostada Salads', 9.75, array['vegetarian']::text[], true),
  ('d50f09b6-a5ff-5a57-998f-dcb048ad0a25'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chips and Guacamole', 'Crunchy tortilla chips served with fresh-style guacamole.', 'Tostada', 5.25, array['vegetarian']::text[], true),
  ('3475782a-a5bc-5aa3-bf4b-c5294aee20a1'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chips and Salsa', 'Crunchy tortilla chips served with a bright salsa.', 'Tostada', 4.75, array['vegetarian']::text[], true),
  ('2fffebd2-145a-5ca5-b6e5-6d577eebcfa3'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Queso & Chips', 'Crunchy tortilla chips served with a creamy queso dip.', 'Tostada', 4.25, array[]::text[], true),
  ('6ad9a5ad-3224-5705-af98-4029e02b44b0'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Tortilla Chips (Side)', 'Crunchy tortilla chips served with a simple, shareable side.', 'Tostada', 2.75, array[]::text[], true),
  ('3403ecb7-1d99-58f9-899a-5d585acbe4ce'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Beyond Beef Naked Burrito Bowl', 'A hearty tortilla-free bowl built around plant-based Beyond beef, with room to tailor the finishing touches.', 'Tostada Naked Burritos', 8.75, array[]::text[], true),
  ('81e55f27-643a-562a-8af7-3605c7fcc450'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Naked Beef Bowl', 'A hearty tortilla-free bowl built around beef, with room to tailor the finishing touches.', 'Tostada Naked Burritos', 8.75, array[]::text[], true),
  ('c360cf92-910a-5c77-bf7a-73559d06fc2a'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Naked Chicken Bowl', 'A hearty tortilla-free bowl built around chicken, with room to tailor the finishing touches.', 'Tostada Naked Burritos', 8.75, array[]::text[], true),
  ('93d442c1-2bff-54bc-8177-622db5dd6e34'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Naked Veggie Bean Bowl', 'A hearty tortilla-free bowl built around seasoned veggie and bean, with room to tailor the finishing touches.', 'Tostada Naked Burritos', 8.75, array['vegetarian']::text[], true),
  ('bf865e63-dbef-522a-8b53-c69ab2d8cd7a'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chef Special Bowl w/o Borders', 'A filling, globally inspired bowl centered on chef special bowl w/o borders, with a customizable finishing touch.', 'Bowls Without Borders', 9.99, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000424'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Build Your Own Salad', 'A fresh starting point for a custom salad; choose available toppings to make it your own.', 'Good Earth Salads', 6.75, array[]::text[], true),
  ('9e2dc29a-b95d-5b73-b40a-b9ab4550c5f4'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Build Your Own Salad Wrap', 'A fresh starting point for a custom salad; choose available toppings to make it your own.', 'Good Earth Wraps', 7.00, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000425'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Cheese Pizza', 'A hot, oven-baked classic pizza with cheese, ready for a quick campus meal.', 'Pompeii Pizza', 3.75, array['vegetarian']::text[], true),
  ('78951518-b2f3-51e3-9b86-2f1c3fa83422'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Gluten Free Pizza', 'A hot, oven-baked gluten-free pizza with your favorite toppings, ready for a quick campus meal.', 'Pompeii Pizza', 8.75, array['gluten-free']::text[], true),
  ('22cbac4c-6826-51b4-9658-0d5607b7a7db'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Pepperoni Pizza', 'A hot, oven-baked classic pizza with pepperoni, ready for a quick campus meal.', 'Pompeii Pizza', 4.25, array[]::text[], true),
  ('115f010e-7ecb-5e57-9f99-310dac783e29'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, '3 Garlic Knots with Dipping Sauce', 'A shareable trio of warm garlic knots with dipping sauce.', 'Pompeii Subs and Pasta', 5.50, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000426'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chicken Parm Sub', 'A hearty chicken parmesan sub with savory Italian-inspired flavor.', 'Pompeii Subs and Pasta', 7.75, array[]::text[], true),
  ('b77cb3d8-bd7a-5a1d-a474-543b337b1a4f'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Chicken Parmesan', 'A comforting pasta dish finished with marinara sauce.', 'Pompeii Subs and Pasta', 3.40, array[]::text[], true),
  ('6670c436-db30-5d83-ae97-3ea9d0a41869'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Gluten Free Pasta w/ Marinara', 'A comforting pasta dish finished with marinara sauce.', 'Pompeii Subs and Pasta', 8.50, array['gluten-free']::text[], true),
  ('f6fc5c0a-8c65-57dc-8d59-9689ed7ad755'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Pasta & Alfredo Sauce', 'A comforting pasta dish finished with creamy Alfredo sauce.', 'Pompeii Subs and Pasta', 6.75, array[]::text[], true),
  ('fb63986e-bdf2-5f1f-8aab-e7c37589152e'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Pasta and Grinder Extras', 'An add-on selection to round out a pasta or grinder order.', 'Pompeii Subs and Pasta', 0.95, array[]::text[], true),
  ('26642e37-4235-500b-b942-4f1997498305'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Pasta and Marinara', 'A comforting pasta dish finished with marinara sauce.', 'Pompeii Subs and Pasta', 6.75, array[]::text[], true),
  ('0baddba0-6e7e-542f-9e66-aa7a9803421f'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Steamed Broccoli', 'A simple serving of tender steamed broccoli for a lighter side.', 'Pompeii Subs and Pasta', 1.50, array['vegetarian']::text[], true),
  ('bb89239e-0f0e-58d3-aeba-37e012ae6982'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Large Chicken Tortilla Soup', 'A warming chicken tortilla soup with a hearty, savory finish.', 'Soups / Mac and Cheese', 8.25, array[]::text[], true),
  ('867e4034-7c76-55ed-b355-6af23ed1f9b9'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Large White Mac & Cheese', 'A creamy white cheddar-style mac and cheese, served in a generous portion.', 'Soups / Mac and Cheese', 8.25, array['vegetarian']::text[], true),
  ('b010e64b-ced7-5f7e-b7db-2268a2853416'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Small Chicken Tortilla Soup', 'A warming chicken tortilla soup with a hearty, savory finish.', 'Soups / Mac and Cheese', 6.25, array[]::text[], true),
  ('20000000-0000-4000-8000-000000000427'::uuid, '73755edf-f89b-5673-9941-b3e777ebe497'::uuid, 'Small White Mac & Cheese', 'A creamy white cheddar-style mac and cheese, served in a generous portion.', 'Soups / Mac and Cheese', 6.25, array['vegetarian']::text[], true)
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


-- Curated-menu demo customizations (illustrative choices; venue stock may differ).
insert into public.modifier_groups (id, menu_item_id, name, is_required, min_select, max_select, sort_order) values
  ('6700a406-440a-5e37-ae20-c6e24ac49854'::uuid, '20000000-0000-4000-8000-000000000402'::uuid, 'Extras', false, 0, 5, 1),
  ('ba261997-4fa3-5ceb-82ca-a9ab9c7ede0c'::uuid, '341535e0-991f-5805-8bbc-b45676317fd5'::uuid, 'Extras', false, 0, 5, 1),
  ('c9b9e975-c24c-50f3-948c-575cc2c9ab52'::uuid, '4e5d36d1-6e47-56df-9cba-fed64a2f0169'::uuid, 'Extras', false, 0, 5, 1),
  ('f7503345-9c74-54ca-a095-5909a635696d'::uuid, '487ac4bd-2e2e-50ec-a352-4ec8619bc653'::uuid, 'Extras', false, 0, 5, 1),
  ('a5427638-3d1d-57b9-a2d2-e9025bdb529b'::uuid, '20000000-0000-4000-8000-000000000404'::uuid, 'Extras', false, 0, 5, 1),
  ('aecdfb57-09be-5669-8a00-314f38b9514f'::uuid, '13733197-908a-5418-a1ad-7f6e34a6175d'::uuid, 'Extras', false, 0, 5, 1),
  ('d8778334-0352-5efd-9b92-61803f38b59b'::uuid, '289ef847-abf8-53e0-b578-8dd3dbc6d91e'::uuid, 'Extras', false, 0, 5, 1),
  ('a4bf256a-64ae-5a8b-bd81-90dedc145b1e'::uuid, 'd0d66812-ed71-5a89-a375-a538c2308370'::uuid, 'Extras', false, 0, 5, 1),
  ('2bce1fe5-e57d-55c6-bd97-959b09d5cc16'::uuid, 'b1068183-2aa9-57a1-8362-c96c8305b830'::uuid, 'Extras', false, 0, 5, 1),
  ('2edfbcb2-4c13-5903-a5b2-825e65f9a69b'::uuid, '3fc42a22-4bf1-50cd-a870-1cf94f8c0369'::uuid, 'Extras', false, 0, 5, 1),
  ('58b6eba2-2a52-5ece-bf37-8c3dc5dd2386'::uuid, '3d57a4fb-f48a-521f-a59c-bb6d1b61231e'::uuid, 'Extras', false, 0, 5, 1),
  ('b24f0fea-3414-5f46-9f51-262fb4fc3a40'::uuid, '3af5e588-fd69-5b8a-b8ba-38790d43f951'::uuid, 'Extras', false, 0, 5, 1),
  ('b3f9ba86-391c-57b6-803f-0d04b86dca35'::uuid, '20000000-0000-4000-8000-000000000411'::uuid, 'Toppings', false, 0, 5, 1),
  ('99c69103-58af-536c-9c85-a06fedd9788f'::uuid, '20000000-0000-4000-8000-000000000412'::uuid, 'Toppings', false, 0, 5, 1),
  ('c6e0c1a8-6d74-5f43-826b-dc4c10d95a91'::uuid, '20000000-0000-4000-8000-000000000413'::uuid, 'Toppings', false, 0, 5, 1),
  ('e4828372-1aa7-55e9-9db0-fe76a98c96db'::uuid, '20000000-0000-4000-8000-000000000414'::uuid, 'Toppings', false, 0, 5, 1),
  ('01b46e27-2797-5302-874e-cbc59649476a'::uuid, '9052f0a8-7944-5c5c-ab12-567cc0dd8b9d'::uuid, 'Toppings', false, 0, 5, 1),
  ('e767548c-5aaa-50c6-8b46-dd02c38c78cd'::uuid, '8c43201d-c866-57d1-abf8-b492ff7e0691'::uuid, 'Toppings', false, 0, 5, 1),
  ('e7bd6f41-4bb0-5fe5-86a7-0880c0aab01f'::uuid, '20000000-0000-4000-8000-000000000415'::uuid, 'Toppings', false, 0, 5, 1),
  ('a3445e9e-4b0f-57c2-9498-412e85bc8063'::uuid, 'b80d0b59-ab65-5454-a6ed-9c4497340608'::uuid, 'Toppings', false, 0, 5, 1),
  ('9d2f8307-5d4f-5e58-8713-42b31ce6c87b'::uuid, '7ae4dbc3-3b34-52f2-87cd-a739b29b7b1e'::uuid, 'Toppings', false, 0, 5, 1),
  ('e9d7c9a7-96d4-5194-99db-29933b9ede99'::uuid, '5452f9ea-97aa-59ba-b87c-e423f14150aa'::uuid, 'Toppings', false, 0, 5, 1),
  ('bef480fe-9f29-595d-a86c-75a789e01fd4'::uuid, '0c15f50e-7dba-57d1-b4b0-657b2612e7df'::uuid, 'Toppings', false, 0, 5, 1),
  ('aa23c4b4-cd2c-5bb2-ad67-d15b2b4fb97f'::uuid, '20000000-0000-4000-8000-000000000416'::uuid, 'Toppings', false, 0, 5, 1),
  ('a8eda1a2-bddf-54e8-910f-e9decbffa572'::uuid, '86cf1b2a-0165-5482-826c-e5f2f69399c5'::uuid, 'Toppings', false, 0, 5, 1),
  ('b40869fa-83b4-5b26-8400-7aff609c5ed6'::uuid, '20000000-0000-4000-8000-000000000428'::uuid, 'Add-ons', false, 0, 5, 1),
  ('873df6bc-1f52-58ef-8912-e9f28ce2c32a'::uuid, '5f1e8d18-a256-5a86-8476-d4bc53cad737'::uuid, 'Extras', false, 0, 5, 1),
  ('92be0c3c-f946-50eb-81e0-12867c6e17df'::uuid, '5ae6db14-3ac3-50da-b3c2-5f46c4839a4a'::uuid, 'Extras', false, 0, 5, 1),
  ('01832094-d579-5e65-9ed6-33efe55ffebe'::uuid, '9fad3f63-4526-5c9a-a8e2-023e10d921dc'::uuid, 'Additions', false, 0, 1, 1),
  ('bcc012af-85a1-5c89-bc7b-29617288faff'::uuid, '31dc4c35-5e9e-55ab-b9c7-162d8adf424d'::uuid, 'Additions', false, 0, 1, 1),
  ('0fe83fec-41d4-5ba2-ab8e-2305bc8c0d0e'::uuid, 'eb635595-305b-537d-be43-00fef02ba0b4'::uuid, 'Additions', false, 0, 1, 1),
  ('843c4525-e1fb-524b-8098-ddf30f2086bc'::uuid, 'ace7ce69-e21c-59e9-aa99-06ae37aae02d'::uuid, 'Additions', false, 0, 1, 1),
  ('4f2804b9-714c-551d-9161-72a7798bbe48'::uuid, 'bbe24eb1-4e2e-5c04-85d7-04c67a9e51a7'::uuid, 'Additions', false, 0, 1, 1),
  ('75ee81f6-4cae-5d12-bd09-8ae2abaea0eb'::uuid, 'b5e6bfcb-0888-535d-a6ba-434878b1f6a2'::uuid, 'Additions', false, 0, 1, 1),
  ('700a9c36-d7bf-582e-acb9-f93f2415cfad'::uuid, '6f2b23ba-1db3-502e-bc77-2f618c9a5d6a'::uuid, 'Additions', false, 0, 1, 1),
  ('d3bacbbd-ee81-5395-a6eb-306dbd8065f5'::uuid, 'e9b41a01-d74a-5d08-b862-c7a0b0ca70e4'::uuid, 'Additions', false, 0, 1, 1),
  ('09e3cf5d-e288-5a64-a18c-2b606e0af84d'::uuid, 'e8e02f8c-82d4-5d40-bb05-8fcf651b3e8b'::uuid, 'Additions', false, 0, 1, 1),
  ('38f4c494-88e0-5dd4-b840-ac04e570b4e4'::uuid, '856390cb-0b99-5d73-9af2-09e370d84c02'::uuid, 'Additions', false, 0, 1, 1),
  ('a914a2b0-64b4-5484-adab-f62ccd04529c'::uuid, '6f91048c-9c38-574d-a3cf-58ada5b8b50d'::uuid, 'Additions', false, 0, 1, 1),
  ('34c9582f-9a9d-5e6f-8dbc-eeca441f1d1b'::uuid, '93f5b25e-df58-580e-ab6c-ae8c4312391d'::uuid, 'Additions', false, 0, 1, 1),
  ('ecded49f-c174-54b5-adf7-f9218dfd4980'::uuid, '314a6330-fda9-5b8d-baae-22e584dc1f60'::uuid, 'Additions', false, 0, 1, 1),
  ('b73ff37e-53c4-5640-9d66-35fd32a4e14b'::uuid, '8d848827-44e2-5414-807d-81a55ddb7bdf'::uuid, 'Additions', false, 0, 1, 1),
  ('bbeb70a1-e406-5f83-acd9-4c654cbe9016'::uuid, 'a7570ed1-6db6-56eb-a944-ab76c78a5b43'::uuid, 'Additions', false, 0, 1, 1),
  ('664f34d3-2117-5930-b896-bdcdce1a3001'::uuid, '4ec8bb83-8064-56df-8330-96f93c02a043'::uuid, 'Preparation', false, 0, 1, 1),
  ('ae75a78c-2a81-5110-a34b-cee17d903ef2'::uuid, 'db225c2a-67cf-512d-a5ea-4cda79fed360'::uuid, 'Preparation', false, 0, 1, 1),
  ('2c4d3fb9-803e-5e4f-b460-69caa6c3e855'::uuid, 'a5d92e9a-977d-5ba4-a845-dca2838959b4'::uuid, 'Preparation', false, 0, 1, 1),
  ('336a6b24-c665-5ed6-bbb8-ecd46f180018'::uuid, 'fe94f5fa-5762-5263-b379-d2e1d43633ef'::uuid, 'Preparation', false, 0, 1, 1),
  ('419cd3e6-061f-50f0-be13-3b17216cc25f'::uuid, '3b74e7b7-474f-5cc7-8386-5e24df7792a7'::uuid, 'Preparation', false, 0, 1, 1),
  ('4d523563-bae3-573c-a50d-dee0f6400d8f'::uuid, '0cc005fc-a963-5d83-b86d-3533981d4960'::uuid, 'Preparation', false, 0, 1, 1),
  ('071b1ea1-c7f3-56c3-9f3f-dd3c67e49772'::uuid, '80a77035-679d-5175-943c-ea5cf2d5b188'::uuid, 'Preparation', false, 0, 1, 1),
  ('996aad24-953f-5b27-95b8-37593a07266c'::uuid, '3602164e-36d0-56bd-8913-2b9efeb917fb'::uuid, 'Extras', false, 0, 5, 1),
  ('245c33b7-a914-5fb5-854b-12b1c5cea600'::uuid, 'd0e2defb-f543-54b5-971b-2117eecf3fe8'::uuid, 'Extras', false, 0, 5, 1),
  ('80a28073-601f-5637-a00a-56147f949d30'::uuid, '6abc8dc6-0e0f-5b61-9230-8ab587019761'::uuid, 'Extras', false, 0, 5, 1),
  ('3e32f07d-039a-5d62-8e84-c83943a1da3a'::uuid, 'ba3f1c9a-ab99-55fd-bea8-4b4025f465b0'::uuid, 'Extras', false, 0, 5, 1),
  ('91dc9c07-bd8b-587b-b4b7-918e59de63c1'::uuid, '892da8d5-0539-555b-86e5-e7d154f2e499'::uuid, 'Extras', false, 0, 5, 1),
  ('0d6c8e0b-a7a7-5035-b593-3ba9b9db61f2'::uuid, '20000000-0000-4000-8000-000000000421'::uuid, 'Extras', false, 0, 5, 1),
  ('36db6841-1f01-5a7d-9268-cad3ec1db21b'::uuid, '20000000-0000-4000-8000-000000000422'::uuid, 'Extras', false, 0, 5, 1),
  ('b292bed1-e13d-5ee8-b00d-bb7aa4a3eb80'::uuid, 'b58fa2ae-0b28-5a83-a75e-af161c4fefdf'::uuid, 'Add-ons', false, 0, 5, 1),
  ('4eae9d3d-428c-56a3-9a25-a48997cb0594'::uuid, '9b8e8139-5445-563e-b807-e141fac62e06'::uuid, 'Add-ons', false, 0, 5, 1),
  ('24dadbcd-e8f6-57af-9616-fdaeb7e808d9'::uuid, '20000000-0000-4000-8000-000000000423'::uuid, 'Add-ons', false, 0, 5, 1),
  ('75e960d7-d591-5171-b06c-afcaa72466f2'::uuid, 'ea896a7d-1e13-58b2-bb5e-bf1fed6363da'::uuid, 'Add-ons', false, 0, 5, 1),
  ('3c38367a-0a55-55e1-b9fc-bb247c150c1c'::uuid, 'd50f09b6-a5ff-5a57-998f-dcb048ad0a25'::uuid, 'Extras', false, 0, 5, 1),
  ('3d940d88-a4d9-5044-a673-48c599f5fa9a'::uuid, '3475782a-a5bc-5aa3-bf4b-c5294aee20a1'::uuid, 'Extras', false, 0, 5, 1),
  ('dd02024b-8389-5735-8061-bc64d62ff046'::uuid, '2fffebd2-145a-5ca5-b6e5-6d577eebcfa3'::uuid, 'Extras', false, 0, 5, 1),
  ('affa230d-568a-51b0-907d-f6d2edc7730c'::uuid, '6ad9a5ad-3224-5705-af98-4029e02b44b0'::uuid, 'Extras', false, 0, 5, 1),
  ('b826cf9a-c448-5ce3-b4b9-266a291b7f08'::uuid, '3403ecb7-1d99-58f9-899a-5d585acbe4ce'::uuid, 'Extras', false, 0, 5, 1),
  ('666a315a-d75a-5620-85d3-28949d502bf3'::uuid, '81e55f27-643a-562a-8af7-3605c7fcc450'::uuid, 'Extras', false, 0, 5, 1),
  ('7f5de724-4e29-5aee-b3f3-81737d793eb2'::uuid, 'c360cf92-910a-5c77-bf7a-73559d06fc2a'::uuid, 'Extras', false, 0, 5, 1),
  ('f0c830e6-85b1-53a0-a95b-af7696f8c3aa'::uuid, '93d442c1-2bff-54bc-8177-622db5dd6e34'::uuid, 'Extras', false, 0, 5, 1),
  ('1434d5b5-329a-5182-8621-68d4a7c7d525'::uuid, '20000000-0000-4000-8000-000000000424'::uuid, 'Add-ons', false, 0, 5, 1),
  ('adab2f0c-49cd-5c12-9b3c-6a19ac48da3e'::uuid, '9e2dc29a-b95d-5b73-b40a-b9ab4550c5f4'::uuid, 'Add-ons', false, 0, 5, 1),
  ('0a184adc-8c8d-5e9a-a47e-a48e1bc45df6'::uuid, '20000000-0000-4000-8000-000000000425'::uuid, 'Toppings', false, 0, 5, 1),
  ('9d859484-826a-5c93-89a1-f249c46f3e91'::uuid, '78951518-b2f3-51e3-9b86-2f1c3fa83422'::uuid, 'Toppings', false, 0, 5, 1),
  ('ee404437-a73a-5407-82b5-4c4876f4b5de'::uuid, '22cbac4c-6826-51b4-9658-0d5607b7a7db'::uuid, 'Toppings', false, 0, 5, 1),
  ('ef349dcf-8dbd-5d0d-829a-766d041acac1'::uuid, '115f010e-7ecb-5e57-9f99-310dac783e29'::uuid, 'Extras', false, 0, 5, 1),
  ('15ef7324-3846-55ac-ba53-226ffe5a30de'::uuid, '20000000-0000-4000-8000-000000000426'::uuid, 'Extras', false, 0, 5, 1),
  ('8083a5ed-fa10-52e6-a6d4-484d0ee0e9f7'::uuid, 'b77cb3d8-bd7a-5a1d-a474-543b337b1a4f'::uuid, 'Extras', false, 0, 5, 1),
  ('2d500570-86b8-5cc9-b92d-90806340c10c'::uuid, '6670c436-db30-5d83-ae97-3ea9d0a41869'::uuid, 'Extras', false, 0, 5, 1),
  ('01b8ce4c-fa1b-5e91-9564-a79c879e989a'::uuid, 'f6fc5c0a-8c65-57dc-8d59-9689ed7ad755'::uuid, 'Extras', false, 0, 5, 1),
  ('b84d5900-fecb-5506-a030-03b6ebbd87dc'::uuid, 'fb63986e-bdf2-5f1f-8aab-e7c37589152e'::uuid, 'Extras', false, 0, 5, 1),
  ('ebbe8910-9213-508a-97bb-a54ef000de58'::uuid, '26642e37-4235-500b-b942-4f1997498305'::uuid, 'Extras', false, 0, 5, 1),
  ('93471d6d-24ca-50af-a406-e11be8c99403'::uuid, '0baddba0-6e7e-542f-9e66-aa7a9803421f'::uuid, 'Extras', false, 0, 5, 1),
  ('94a10cf6-1f18-5b47-9eaf-c8675bfe6d04'::uuid, 'bb89239e-0f0e-58d3-aeba-37e012ae6982'::uuid, 'Preparation', false, 0, 1, 1),
  ('5af9f5ac-5faf-50cc-8c21-2756cc42515a'::uuid, '867e4034-7c76-55ed-b355-6af23ed1f9b9'::uuid, 'Preparation', false, 0, 1, 1),
  ('498fc952-b6ad-577f-ac05-28dd8deed8f4'::uuid, 'b010e64b-ced7-5f7e-b7db-2268a2853416'::uuid, 'Preparation', false, 0, 1, 1),
  ('e8038e8f-5bcb-50b2-98c6-28d778e6336c'::uuid, '20000000-0000-4000-8000-000000000427'::uuid, 'Preparation', false, 0, 1, 1)
on conflict (id) do update set name=excluded.name, is_required=excluded.is_required, min_select=excluded.min_select, max_select=excluded.max_select, sort_order=excluded.sort_order;
insert into public.modifier_options (id, group_id, name, price_delta, is_available, sort_order) values
  ('586d374a-53b7-546c-9110-5be0e3c11d36'::uuid, '6700a406-440a-5e37-ae20-c6e24ac49854'::uuid, 'No lettuce', 0.00, true, 1),
  ('3a0ca1b9-443f-507f-944c-2ef4baf2c92c'::uuid, '6700a406-440a-5e37-ae20-c6e24ac49854'::uuid, 'No tomato', 0.00, true, 2),
  ('e365e60e-9af5-5d7c-8772-a6cad0770b89'::uuid, '6700a406-440a-5e37-ae20-c6e24ac49854'::uuid, 'No sauce', 0.00, true, 3),
  ('d5300e6d-da7a-5bff-b22c-d19be006d852'::uuid, '6700a406-440a-5e37-ae20-c6e24ac49854'::uuid, 'Extra sauce', 0.50, true, 4),
  ('0d9746c3-3e17-55a5-8fe8-027d2a2a493b'::uuid, '6700a406-440a-5e37-ae20-c6e24ac49854'::uuid, 'Add cheese', 0.75, true, 5),
  ('e8fd0b48-c1bd-5b06-939c-9ad6959f71ee'::uuid, 'ba261997-4fa3-5ceb-82ca-a9ab9c7ede0c'::uuid, 'No lettuce', 0.00, true, 1),
  ('cedac7de-dc3d-5d87-a6ce-eb0d974adaaf'::uuid, 'ba261997-4fa3-5ceb-82ca-a9ab9c7ede0c'::uuid, 'No tomato', 0.00, true, 2),
  ('e11f02e3-7bf0-5b95-9f39-649673fed423'::uuid, 'ba261997-4fa3-5ceb-82ca-a9ab9c7ede0c'::uuid, 'No sauce', 0.00, true, 3),
  ('5ac8a1b2-9164-5274-b211-4fa0e11b8532'::uuid, 'ba261997-4fa3-5ceb-82ca-a9ab9c7ede0c'::uuid, 'Extra sauce', 0.50, true, 4),
  ('ebe84ba4-31e9-50fa-b04f-b8e7f26655f9'::uuid, 'ba261997-4fa3-5ceb-82ca-a9ab9c7ede0c'::uuid, 'Add cheese', 0.75, true, 5),
  ('a3d9b21f-edd3-5e3e-9258-a9c89bfbdc56'::uuid, 'c9b9e975-c24c-50f3-948c-575cc2c9ab52'::uuid, 'No lettuce', 0.00, true, 1),
  ('63f620d5-264d-5818-ac19-bb663ff91c79'::uuid, 'c9b9e975-c24c-50f3-948c-575cc2c9ab52'::uuid, 'No tomato', 0.00, true, 2),
  ('51f33f91-bcec-5162-86cf-1b07986ca464'::uuid, 'c9b9e975-c24c-50f3-948c-575cc2c9ab52'::uuid, 'No sauce', 0.00, true, 3),
  ('168126b8-d5c7-53dc-a71f-7fc18bd6521c'::uuid, 'c9b9e975-c24c-50f3-948c-575cc2c9ab52'::uuid, 'Extra sauce', 0.50, true, 4),
  ('58bc0f8c-7ae6-5aa7-a0bb-88f916de1e7c'::uuid, 'c9b9e975-c24c-50f3-948c-575cc2c9ab52'::uuid, 'Add cheese', 0.75, true, 5),
  ('e18b4a7b-0239-5698-8140-97a6d5548df2'::uuid, 'f7503345-9c74-54ca-a095-5909a635696d'::uuid, 'No lettuce', 0.00, true, 1),
  ('8a4ae296-7115-57b7-8191-3dc8e4bb8914'::uuid, 'f7503345-9c74-54ca-a095-5909a635696d'::uuid, 'No tomato', 0.00, true, 2),
  ('edc1a112-9679-5149-a470-5ee24ae396e9'::uuid, 'f7503345-9c74-54ca-a095-5909a635696d'::uuid, 'No sauce', 0.00, true, 3),
  ('3132cc1c-d5bc-54b1-aff6-cb97c524353c'::uuid, 'f7503345-9c74-54ca-a095-5909a635696d'::uuid, 'Extra sauce', 0.50, true, 4),
  ('97febcc9-c044-517a-8510-7f967cda78ea'::uuid, 'f7503345-9c74-54ca-a095-5909a635696d'::uuid, 'Add cheese', 0.75, true, 5),
  ('f1a6bf5e-2e42-573d-87fa-372db1c1e36c'::uuid, 'a5427638-3d1d-57b9-a2d2-e9025bdb529b'::uuid, 'No lettuce', 0.00, true, 1),
  ('104c5927-47c8-53a5-9f64-5a936f5cfba8'::uuid, 'a5427638-3d1d-57b9-a2d2-e9025bdb529b'::uuid, 'No tomato', 0.00, true, 2),
  ('f2c22036-5d57-59f8-97bf-5b0d2fb69aac'::uuid, 'a5427638-3d1d-57b9-a2d2-e9025bdb529b'::uuid, 'No sauce', 0.00, true, 3),
  ('607e9f22-d915-5d04-a231-25890b81ea7e'::uuid, 'a5427638-3d1d-57b9-a2d2-e9025bdb529b'::uuid, 'Extra sauce', 0.50, true, 4),
  ('6fe03223-0a02-556b-973b-a777040693f1'::uuid, 'a5427638-3d1d-57b9-a2d2-e9025bdb529b'::uuid, 'Add cheese', 0.75, true, 5),
  ('326e2b95-9801-5577-a5dc-ea24b8a022f2'::uuid, 'aecdfb57-09be-5669-8a00-314f38b9514f'::uuid, 'No lettuce', 0.00, true, 1),
  ('8328d52c-f39c-5abc-b12b-2b6396256818'::uuid, 'aecdfb57-09be-5669-8a00-314f38b9514f'::uuid, 'No tomato', 0.00, true, 2),
  ('7635d5a3-4c5e-54cd-94d1-95c0379b18e6'::uuid, 'aecdfb57-09be-5669-8a00-314f38b9514f'::uuid, 'No sauce', 0.00, true, 3),
  ('2a9ea874-7837-5c45-b924-41522fcd36f4'::uuid, 'aecdfb57-09be-5669-8a00-314f38b9514f'::uuid, 'Extra sauce', 0.50, true, 4),
  ('8ac3d315-e02b-5ba4-8ef5-37b34083d0e5'::uuid, 'aecdfb57-09be-5669-8a00-314f38b9514f'::uuid, 'Add cheese', 0.75, true, 5),
  ('af0a8d16-4990-5041-bf51-ece523680b8b'::uuid, 'd8778334-0352-5efd-9b92-61803f38b59b'::uuid, 'No lettuce', 0.00, true, 1),
  ('38170ff5-0bc2-58f6-8fb6-4da06b512445'::uuid, 'd8778334-0352-5efd-9b92-61803f38b59b'::uuid, 'No tomato', 0.00, true, 2),
  ('92bc036c-b19e-5ce4-9f7a-92a90fa2582a'::uuid, 'd8778334-0352-5efd-9b92-61803f38b59b'::uuid, 'No sauce', 0.00, true, 3),
  ('c0212667-392b-5801-a7a8-ddbfcf7942dc'::uuid, 'd8778334-0352-5efd-9b92-61803f38b59b'::uuid, 'Extra sauce', 0.50, true, 4),
  ('1ed99a17-7035-53f3-8356-57f8c5690527'::uuid, 'd8778334-0352-5efd-9b92-61803f38b59b'::uuid, 'Add cheese', 0.75, true, 5),
  ('e03db010-4c9d-5cce-a9df-cff84b9146af'::uuid, 'a4bf256a-64ae-5a8b-bd81-90dedc145b1e'::uuid, 'No lettuce', 0.00, true, 1),
  ('0131cba3-e87e-5410-8df9-4d33a926ced9'::uuid, 'a4bf256a-64ae-5a8b-bd81-90dedc145b1e'::uuid, 'No tomato', 0.00, true, 2),
  ('780b1139-e293-5636-9008-7b4fa73a78a1'::uuid, 'a4bf256a-64ae-5a8b-bd81-90dedc145b1e'::uuid, 'No sauce', 0.00, true, 3),
  ('c39b400e-32e7-57f7-96e3-7a6de3604db2'::uuid, 'a4bf256a-64ae-5a8b-bd81-90dedc145b1e'::uuid, 'Extra sauce', 0.50, true, 4),
  ('83f265b1-1d03-5f13-adb4-be08678db4a4'::uuid, 'a4bf256a-64ae-5a8b-bd81-90dedc145b1e'::uuid, 'Add cheese', 0.75, true, 5),
  ('933297d4-45d8-57f1-8149-c57788ce6720'::uuid, '2bce1fe5-e57d-55c6-bd97-959b09d5cc16'::uuid, 'No lettuce', 0.00, true, 1),
  ('2584dd24-ca7a-514b-a186-18bc44f212d8'::uuid, '2bce1fe5-e57d-55c6-bd97-959b09d5cc16'::uuid, 'No tomato', 0.00, true, 2),
  ('aadca032-458b-58a3-819d-90cc2e6e7bc3'::uuid, '2bce1fe5-e57d-55c6-bd97-959b09d5cc16'::uuid, 'No sauce', 0.00, true, 3),
  ('3f416e87-3399-562d-9fd1-711170badbfb'::uuid, '2bce1fe5-e57d-55c6-bd97-959b09d5cc16'::uuid, 'Extra sauce', 0.50, true, 4),
  ('167846e8-7bbf-5e83-83dd-48b4e032e5e4'::uuid, '2bce1fe5-e57d-55c6-bd97-959b09d5cc16'::uuid, 'Add cheese', 0.75, true, 5),
  ('0661d90c-9d50-572f-8454-040ba35b65f2'::uuid, '2edfbcb2-4c13-5903-a5b2-825e65f9a69b'::uuid, 'No lettuce', 0.00, true, 1),
  ('743ee589-a010-5b0f-8ce9-1d7729c88612'::uuid, '2edfbcb2-4c13-5903-a5b2-825e65f9a69b'::uuid, 'No tomato', 0.00, true, 2),
  ('04ab0aca-569e-5b28-ac98-c41b0037d861'::uuid, '2edfbcb2-4c13-5903-a5b2-825e65f9a69b'::uuid, 'No sauce', 0.00, true, 3),
  ('ef49c152-1d47-54ec-8d53-2322f551d5c0'::uuid, '2edfbcb2-4c13-5903-a5b2-825e65f9a69b'::uuid, 'Extra sauce', 0.50, true, 4),
  ('85beed28-560f-57db-a91f-1e20fc058769'::uuid, '2edfbcb2-4c13-5903-a5b2-825e65f9a69b'::uuid, 'Add cheese', 0.75, true, 5),
  ('158332ce-53eb-5470-a675-7d0999447cd1'::uuid, '58b6eba2-2a52-5ece-bf37-8c3dc5dd2386'::uuid, 'No lettuce', 0.00, true, 1),
  ('12637b5b-d30d-5f05-8eeb-d442a503cf03'::uuid, '58b6eba2-2a52-5ece-bf37-8c3dc5dd2386'::uuid, 'No tomato', 0.00, true, 2),
  ('b2c6594b-d5da-512c-ae08-f9ee93e88ee9'::uuid, '58b6eba2-2a52-5ece-bf37-8c3dc5dd2386'::uuid, 'No sauce', 0.00, true, 3),
  ('9e054c34-c203-5992-b698-862392488330'::uuid, '58b6eba2-2a52-5ece-bf37-8c3dc5dd2386'::uuid, 'Extra sauce', 0.50, true, 4),
  ('22d2e0f5-367c-5cdb-b54f-254db722190f'::uuid, '58b6eba2-2a52-5ece-bf37-8c3dc5dd2386'::uuid, 'Add cheese', 0.75, true, 5),
  ('d9572246-be36-53fe-b608-7148365259a4'::uuid, 'b24f0fea-3414-5f46-9f51-262fb4fc3a40'::uuid, 'No lettuce', 0.00, true, 1),
  ('ec371992-4e70-546d-b72f-4d70f74e125b'::uuid, 'b24f0fea-3414-5f46-9f51-262fb4fc3a40'::uuid, 'No tomato', 0.00, true, 2),
  ('2e27c658-0fb5-5710-ac49-ae689b955ae6'::uuid, 'b24f0fea-3414-5f46-9f51-262fb4fc3a40'::uuid, 'No sauce', 0.00, true, 3),
  ('0d210447-9205-5bfc-832b-4809f460c669'::uuid, 'b24f0fea-3414-5f46-9f51-262fb4fc3a40'::uuid, 'Extra sauce', 0.50, true, 4),
  ('f164e817-400f-5563-822b-0510fcb4266c'::uuid, 'b24f0fea-3414-5f46-9f51-262fb4fc3a40'::uuid, 'Add cheese', 0.75, true, 5),
  ('400df64a-f221-5c7f-a8cc-90cff9167a73'::uuid, 'b3f9ba86-391c-57b6-803f-0d04b86dca35'::uuid, 'Banana', 0.00, true, 1),
  ('94af3e64-d0ba-52e0-9c3f-716fd265d9da'::uuid, 'b3f9ba86-391c-57b6-803f-0d04b86dca35'::uuid, 'Strawberries', 0.50, true, 2),
  ('8cab0a18-57e1-51cd-a419-50e8a2836da7'::uuid, 'b3f9ba86-391c-57b6-803f-0d04b86dca35'::uuid, 'Blueberries', 0.50, true, 3),
  ('83c062ad-ba64-51b2-ba46-9a909a6ff54d'::uuid, 'b3f9ba86-391c-57b6-803f-0d04b86dca35'::uuid, 'Granola', 0.00, true, 4),
  ('7d5da6a0-e740-5722-af62-a86ce630607f'::uuid, 'b3f9ba86-391c-57b6-803f-0d04b86dca35'::uuid, 'Coconut', 0.50, true, 5),
  ('118776b9-1ce0-570c-9f92-7b7f2500e6e0'::uuid, 'b3f9ba86-391c-57b6-803f-0d04b86dca35'::uuid, 'Honey', 0.50, true, 6),
  ('68628393-9bf6-5732-b884-60eb2bb24db9'::uuid, '99c69103-58af-536c-9c85-a06fedd9788f'::uuid, 'Banana', 0.00, true, 1),
  ('d0aa2667-fb68-5e1c-929f-2b0173929878'::uuid, '99c69103-58af-536c-9c85-a06fedd9788f'::uuid, 'Strawberries', 0.50, true, 2),
  ('21e4a725-e633-5a22-82d6-70e53537db7e'::uuid, '99c69103-58af-536c-9c85-a06fedd9788f'::uuid, 'Blueberries', 0.50, true, 3),
  ('0a0cea9e-bd89-544e-84cf-a74675377ced'::uuid, '99c69103-58af-536c-9c85-a06fedd9788f'::uuid, 'Granola', 0.00, true, 4),
  ('5d8ad55b-ae27-54e2-96e5-927f3803e2cb'::uuid, '99c69103-58af-536c-9c85-a06fedd9788f'::uuid, 'Coconut', 0.50, true, 5),
  ('659e22d4-6fe3-5757-bd02-c38c292d99b1'::uuid, '99c69103-58af-536c-9c85-a06fedd9788f'::uuid, 'Honey', 0.50, true, 6),
  ('9f579f10-241c-57cc-94be-27cb50d2e9ce'::uuid, 'c6e0c1a8-6d74-5f43-826b-dc4c10d95a91'::uuid, 'Banana', 0.00, true, 1),
  ('e7965924-b6f8-513f-a71e-61f1c3e16502'::uuid, 'c6e0c1a8-6d74-5f43-826b-dc4c10d95a91'::uuid, 'Strawberries', 0.50, true, 2),
  ('2ebba53a-5e0e-57cb-9532-b4a391163105'::uuid, 'c6e0c1a8-6d74-5f43-826b-dc4c10d95a91'::uuid, 'Blueberries', 0.50, true, 3),
  ('cb83ce2c-4d96-5e7d-b319-9f0e7f0dce0b'::uuid, 'c6e0c1a8-6d74-5f43-826b-dc4c10d95a91'::uuid, 'Granola', 0.00, true, 4),
  ('d3f31bda-f79d-5d24-aeb1-41a10430adfc'::uuid, 'c6e0c1a8-6d74-5f43-826b-dc4c10d95a91'::uuid, 'Coconut', 0.50, true, 5),
  ('fe9eb001-4981-53f6-a153-e8f940e9c320'::uuid, 'c6e0c1a8-6d74-5f43-826b-dc4c10d95a91'::uuid, 'Honey', 0.50, true, 6),
  ('f1939411-2b54-5bb7-80dd-eeafa9df8889'::uuid, 'e4828372-1aa7-55e9-9db0-fe76a98c96db'::uuid, 'Banana', 0.00, true, 1),
  ('7af46c71-3974-547b-a91f-835f0eedd95a'::uuid, 'e4828372-1aa7-55e9-9db0-fe76a98c96db'::uuid, 'Strawberries', 0.50, true, 2),
  ('c1a864d3-6eaa-5e0b-8dd5-2032ec6523ae'::uuid, 'e4828372-1aa7-55e9-9db0-fe76a98c96db'::uuid, 'Blueberries', 0.50, true, 3),
  ('973cae1d-3524-5c77-a38a-ed8d39e6821e'::uuid, 'e4828372-1aa7-55e9-9db0-fe76a98c96db'::uuid, 'Granola', 0.00, true, 4),
  ('79e07956-5126-5777-bd11-7c66778d7c5d'::uuid, 'e4828372-1aa7-55e9-9db0-fe76a98c96db'::uuid, 'Coconut', 0.50, true, 5),
  ('433f4cd5-91c5-5d7a-a692-618efa506c3f'::uuid, 'e4828372-1aa7-55e9-9db0-fe76a98c96db'::uuid, 'Honey', 0.50, true, 6),
  ('2edca9ba-6016-5371-b6d4-cb282d3a7475'::uuid, '01b46e27-2797-5302-874e-cbc59649476a'::uuid, 'Banana', 0.00, true, 1),
  ('f4aa1334-3540-59dd-a1d1-9f9a0228f63f'::uuid, '01b46e27-2797-5302-874e-cbc59649476a'::uuid, 'Strawberries', 0.50, true, 2),
  ('07a25378-e742-5ee4-812f-2571c5dcdb8c'::uuid, '01b46e27-2797-5302-874e-cbc59649476a'::uuid, 'Blueberries', 0.50, true, 3),
  ('1d3a5959-5b1b-5e57-bc72-675544813e91'::uuid, '01b46e27-2797-5302-874e-cbc59649476a'::uuid, 'Granola', 0.00, true, 4),
  ('0d078666-e303-5a9e-8f01-5bd7bbe16782'::uuid, '01b46e27-2797-5302-874e-cbc59649476a'::uuid, 'Coconut', 0.50, true, 5),
  ('9c1503c7-3911-50b1-8bdf-f28ddf04e43c'::uuid, '01b46e27-2797-5302-874e-cbc59649476a'::uuid, 'Honey', 0.50, true, 6),
  ('7ebcacdd-843d-5d6b-b384-d553ce25b5af'::uuid, 'e767548c-5aaa-50c6-8b46-dd02c38c78cd'::uuid, 'Banana', 0.00, true, 1),
  ('48d49efb-a5c2-57de-b91a-35c71c0591a7'::uuid, 'e767548c-5aaa-50c6-8b46-dd02c38c78cd'::uuid, 'Strawberries', 0.50, true, 2),
  ('431cbaaa-33ac-57b4-ac65-11294486da82'::uuid, 'e767548c-5aaa-50c6-8b46-dd02c38c78cd'::uuid, 'Blueberries', 0.50, true, 3),
  ('00e9527c-d59f-56aa-a954-543963576115'::uuid, 'e767548c-5aaa-50c6-8b46-dd02c38c78cd'::uuid, 'Granola', 0.00, true, 4),
  ('2406be8d-e680-5fc2-a6f9-5b27f6cfa08b'::uuid, 'e767548c-5aaa-50c6-8b46-dd02c38c78cd'::uuid, 'Coconut', 0.50, true, 5),
  ('b8e90f96-b8b8-5f44-9a31-00ee2e0007ce'::uuid, 'e767548c-5aaa-50c6-8b46-dd02c38c78cd'::uuid, 'Honey', 0.50, true, 6),
  ('c806b3ba-078c-5688-8b01-3922870b88fb'::uuid, 'e7bd6f41-4bb0-5fe5-86a7-0880c0aab01f'::uuid, 'Banana', 0.00, true, 1),
  ('704aafc2-7a3d-5963-9a15-4623e79ac87a'::uuid, 'e7bd6f41-4bb0-5fe5-86a7-0880c0aab01f'::uuid, 'Strawberries', 0.50, true, 2),
  ('00ce91e0-17e7-581f-87ff-e4b5f13611f0'::uuid, 'e7bd6f41-4bb0-5fe5-86a7-0880c0aab01f'::uuid, 'Blueberries', 0.50, true, 3),
  ('4b7c9b77-7cd4-5a0c-b89b-a10d5dce3fad'::uuid, 'e7bd6f41-4bb0-5fe5-86a7-0880c0aab01f'::uuid, 'Granola', 0.00, true, 4),
  ('2eb2a04e-1a96-5fe8-873a-bfab60ebfb70'::uuid, 'e7bd6f41-4bb0-5fe5-86a7-0880c0aab01f'::uuid, 'Coconut', 0.50, true, 5),
  ('bd201bf5-e030-5ffb-a96c-7c2dd7e8a430'::uuid, 'e7bd6f41-4bb0-5fe5-86a7-0880c0aab01f'::uuid, 'Honey', 0.50, true, 6),
  ('2f40c38d-774c-511e-a393-dd9252335f14'::uuid, 'a3445e9e-4b0f-57c2-9498-412e85bc8063'::uuid, 'Banana', 0.00, true, 1),
  ('acc9a3e9-f235-51d1-a27e-e30314903b85'::uuid, 'a3445e9e-4b0f-57c2-9498-412e85bc8063'::uuid, 'Strawberries', 0.50, true, 2),
  ('d4ee9963-ff8e-584b-a050-b0bf2c60a7d9'::uuid, 'a3445e9e-4b0f-57c2-9498-412e85bc8063'::uuid, 'Blueberries', 0.50, true, 3),
  ('eb85c677-54c2-5f63-90d0-d9b88612f5f2'::uuid, 'a3445e9e-4b0f-57c2-9498-412e85bc8063'::uuid, 'Granola', 0.00, true, 4),
  ('a6d92d9f-adab-507e-b97a-a5baadf3b819'::uuid, 'a3445e9e-4b0f-57c2-9498-412e85bc8063'::uuid, 'Coconut', 0.50, true, 5),
  ('b7eed25b-6609-573f-804a-6cee7d0ffc8d'::uuid, 'a3445e9e-4b0f-57c2-9498-412e85bc8063'::uuid, 'Honey', 0.50, true, 6),
  ('5538212f-bd0c-51b0-b26b-0556fd621128'::uuid, '9d2f8307-5d4f-5e58-8713-42b31ce6c87b'::uuid, 'Banana', 0.00, true, 1),
  ('2d80c41f-d77f-58d5-a772-c200762717a1'::uuid, '9d2f8307-5d4f-5e58-8713-42b31ce6c87b'::uuid, 'Strawberries', 0.50, true, 2),
  ('98355b6b-5661-53bc-98fb-62851b5a593d'::uuid, '9d2f8307-5d4f-5e58-8713-42b31ce6c87b'::uuid, 'Blueberries', 0.50, true, 3),
  ('2ae89d7b-d02b-5447-975c-17f4afdca1e9'::uuid, '9d2f8307-5d4f-5e58-8713-42b31ce6c87b'::uuid, 'Granola', 0.00, true, 4),
  ('c4f04f87-96d4-57c3-aa8c-9f0fb0cdb73f'::uuid, '9d2f8307-5d4f-5e58-8713-42b31ce6c87b'::uuid, 'Coconut', 0.50, true, 5),
  ('0e39d865-46cf-51d8-8f0b-910535253d49'::uuid, '9d2f8307-5d4f-5e58-8713-42b31ce6c87b'::uuid, 'Honey', 0.50, true, 6),
  ('dfdf5a86-22ca-5170-a6a0-d174f9870142'::uuid, 'e9d7c9a7-96d4-5194-99db-29933b9ede99'::uuid, 'Banana', 0.00, true, 1),
  ('5acaa5fd-d6e2-5de9-97a0-267c42f015e6'::uuid, 'e9d7c9a7-96d4-5194-99db-29933b9ede99'::uuid, 'Strawberries', 0.50, true, 2),
  ('6cf4651e-ee04-5864-90c5-038064c39f99'::uuid, 'e9d7c9a7-96d4-5194-99db-29933b9ede99'::uuid, 'Blueberries', 0.50, true, 3),
  ('aa8d20ad-d006-5e2e-99b8-29d00879ccb6'::uuid, 'e9d7c9a7-96d4-5194-99db-29933b9ede99'::uuid, 'Granola', 0.00, true, 4),
  ('7d11a0ac-c966-5bf4-a7d6-c0c8ec98d3b0'::uuid, 'e9d7c9a7-96d4-5194-99db-29933b9ede99'::uuid, 'Coconut', 0.50, true, 5),
  ('c27c8afe-fbd3-51d9-a04a-231216f134c5'::uuid, 'e9d7c9a7-96d4-5194-99db-29933b9ede99'::uuid, 'Honey', 0.50, true, 6),
  ('274f344e-4768-5e58-a619-c96bedcd3bdb'::uuid, 'bef480fe-9f29-595d-a86c-75a789e01fd4'::uuid, 'Banana', 0.00, true, 1),
  ('eb425246-aa45-5883-a310-04876f2b13a0'::uuid, 'bef480fe-9f29-595d-a86c-75a789e01fd4'::uuid, 'Strawberries', 0.50, true, 2),
  ('49b98b3d-7d6e-5a9d-ba6d-5c85bb9e6d9d'::uuid, 'bef480fe-9f29-595d-a86c-75a789e01fd4'::uuid, 'Blueberries', 0.50, true, 3),
  ('5b1286c7-9d34-5d40-8c35-f81bffa2d37b'::uuid, 'bef480fe-9f29-595d-a86c-75a789e01fd4'::uuid, 'Granola', 0.00, true, 4),
  ('c064bcfc-bb45-5976-9258-2c69d0b516ae'::uuid, 'bef480fe-9f29-595d-a86c-75a789e01fd4'::uuid, 'Coconut', 0.50, true, 5),
  ('7133494b-b03f-561f-98cb-b0de0210a4f7'::uuid, 'bef480fe-9f29-595d-a86c-75a789e01fd4'::uuid, 'Honey', 0.50, true, 6),
  ('32b7018a-519b-52ca-be39-40d6b7d6d1b3'::uuid, 'aa23c4b4-cd2c-5bb2-ad67-d15b2b4fb97f'::uuid, 'Banana', 0.00, true, 1),
  ('d181bacd-ed8e-5233-b2d4-64fdf7195b31'::uuid, 'aa23c4b4-cd2c-5bb2-ad67-d15b2b4fb97f'::uuid, 'Strawberries', 0.50, true, 2),
  ('c86af868-3321-5b33-bc87-bfcec163cc46'::uuid, 'aa23c4b4-cd2c-5bb2-ad67-d15b2b4fb97f'::uuid, 'Blueberries', 0.50, true, 3),
  ('b6683749-e900-5ab4-9b57-2ae1f8e99f03'::uuid, 'aa23c4b4-cd2c-5bb2-ad67-d15b2b4fb97f'::uuid, 'Granola', 0.00, true, 4),
  ('8315e197-f322-55b8-8788-ad17f0079a2a'::uuid, 'aa23c4b4-cd2c-5bb2-ad67-d15b2b4fb97f'::uuid, 'Coconut', 0.50, true, 5),
  ('2f1e84fe-7180-5a07-84f1-6c0362fd18ea'::uuid, 'aa23c4b4-cd2c-5bb2-ad67-d15b2b4fb97f'::uuid, 'Honey', 0.50, true, 6),
  ('b55a8ecc-5715-5779-92c2-19d0a836010e'::uuid, 'a8eda1a2-bddf-54e8-910f-e9decbffa572'::uuid, 'Banana', 0.00, true, 1),
  ('d99a8335-7ff6-5103-939b-de7dc41cabb5'::uuid, 'a8eda1a2-bddf-54e8-910f-e9decbffa572'::uuid, 'Strawberries', 0.50, true, 2),
  ('52efcff6-e8d8-5306-bffe-adbdd4cdf9d3'::uuid, 'a8eda1a2-bddf-54e8-910f-e9decbffa572'::uuid, 'Blueberries', 0.50, true, 3),
  ('df2da4da-d4ea-5a01-968e-8e2949a9b451'::uuid, 'a8eda1a2-bddf-54e8-910f-e9decbffa572'::uuid, 'Granola', 0.00, true, 4),
  ('38e360f9-a6f2-5a5e-b4f5-c4d611e654d2'::uuid, 'a8eda1a2-bddf-54e8-910f-e9decbffa572'::uuid, 'Coconut', 0.50, true, 5),
  ('f8c30a29-d77f-5f96-874f-021ada1352df'::uuid, 'a8eda1a2-bddf-54e8-910f-e9decbffa572'::uuid, 'Honey', 0.50, true, 6),
  ('67424504-8c67-5006-a2e7-e47b6f63c6ea'::uuid, 'b40869fa-83b4-5b26-8400-7aff609c5ed6'::uuid, 'No dressing', 0.00, true, 1),
  ('730a04bb-edf4-5e57-8cc3-fa3be9f82fd2'::uuid, 'b40869fa-83b4-5b26-8400-7aff609c5ed6'::uuid, 'Ranch dressing', 0.00, true, 2),
  ('fa5d1eef-7db0-5d61-aac5-58e6ce156fa2'::uuid, 'b40869fa-83b4-5b26-8400-7aff609c5ed6'::uuid, 'Balsamic dressing', 0.00, true, 3),
  ('3bb491c6-7e6e-5053-8370-4bd3ade039e6'::uuid, 'b40869fa-83b4-5b26-8400-7aff609c5ed6'::uuid, 'Add chicken', 2.00, true, 4),
  ('e5e2ba55-faf3-5dcf-9218-4d8812c8f163'::uuid, 'b40869fa-83b4-5b26-8400-7aff609c5ed6'::uuid, 'Add avocado', 1.50, true, 5),
  ('e8b78622-1c9e-5260-8286-29ff0faf9e99'::uuid, '873df6bc-1f52-58ef-8912-e9f28ce2c32a'::uuid, 'No cheese', 0.00, true, 1),
  ('94967f07-0d69-5edc-b55f-7e3351e0d1b0'::uuid, '873df6bc-1f52-58ef-8912-e9f28ce2c32a'::uuid, 'No sauce', 0.00, true, 2),
  ('72d21755-86e1-5f58-9cfa-52236107b113'::uuid, '873df6bc-1f52-58ef-8912-e9f28ce2c32a'::uuid, 'Extra cheese', 0.75, true, 3),
  ('732e0a6d-face-51cc-a41c-1a65edc17a41'::uuid, '873df6bc-1f52-58ef-8912-e9f28ce2c32a'::uuid, 'Add bacon', 1.25, true, 4),
  ('7d7bc6ee-217a-533d-b3b6-53ebdae6db70'::uuid, '873df6bc-1f52-58ef-8912-e9f28ce2c32a'::uuid, 'Add avocado', 1.00, true, 5),
  ('3e09d213-3f2e-56dd-8781-496f1d951788'::uuid, '92be0c3c-f946-50eb-81e0-12867c6e17df'::uuid, 'No cheese', 0.00, true, 1),
  ('0a6e7ed7-2ff5-50e4-9a4e-e1a60c2d8682'::uuid, '92be0c3c-f946-50eb-81e0-12867c6e17df'::uuid, 'No sauce', 0.00, true, 2),
  ('e1f8ff7f-2f89-551a-84ec-62782a8164e0'::uuid, '92be0c3c-f946-50eb-81e0-12867c6e17df'::uuid, 'Extra cheese', 0.75, true, 3),
  ('45e57219-4cae-5cc3-a65a-9884d3103d66'::uuid, '92be0c3c-f946-50eb-81e0-12867c6e17df'::uuid, 'Add bacon', 1.25, true, 4),
  ('9c60e3ad-5557-5d1b-a9f1-67709ccb999b'::uuid, '92be0c3c-f946-50eb-81e0-12867c6e17df'::uuid, 'Add avocado', 1.00, true, 5),
  ('6cda4aab-7af3-5483-94c7-dff35a9dd56a'::uuid, '01832094-d579-5e65-9ed6-33efe55ffebe'::uuid, 'Black', 0.00, true, 1),
  ('9666d929-4c9a-5d45-9d99-a2a8f91e9dc4'::uuid, '01832094-d579-5e65-9ed6-33efe55ffebe'::uuid, 'Cream', 0.00, true, 2),
  ('761c1735-1489-52f2-a9a3-880a66c7126d'::uuid, '01832094-d579-5e65-9ed6-33efe55ffebe'::uuid, 'Milk', 0.00, true, 3),
  ('0bec8aac-5feb-5392-acc9-81de686cdafa'::uuid, '01832094-d579-5e65-9ed6-33efe55ffebe'::uuid, 'Sugar', 0.00, true, 4),
  ('323bc346-9b1e-5787-bba2-cdaa4ac034a4'::uuid, '01832094-d579-5e65-9ed6-33efe55ffebe'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('6abd2691-7555-5954-bc75-263b634e2528'::uuid, 'bcc012af-85a1-5c89-bc7b-29617288faff'::uuid, 'Black', 0.00, true, 1),
  ('00ada091-1c1b-5ffe-a8c8-9eaea7cc051b'::uuid, 'bcc012af-85a1-5c89-bc7b-29617288faff'::uuid, 'Cream', 0.00, true, 2),
  ('9bf64f22-6726-5a73-99e4-4978f4e92665'::uuid, 'bcc012af-85a1-5c89-bc7b-29617288faff'::uuid, 'Milk', 0.00, true, 3),
  ('7f34b7f2-25a5-565e-aad7-5c3313864fc1'::uuid, 'bcc012af-85a1-5c89-bc7b-29617288faff'::uuid, 'Sugar', 0.00, true, 4),
  ('03e317fd-8c53-5480-bd5b-358739e1698d'::uuid, 'bcc012af-85a1-5c89-bc7b-29617288faff'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('825ae32e-776e-5c49-930e-c3b9a33ea12a'::uuid, '0fe83fec-41d4-5ba2-ab8e-2305bc8c0d0e'::uuid, 'Black', 0.00, true, 1),
  ('868ea95a-6ab8-5892-b359-1c678a458859'::uuid, '0fe83fec-41d4-5ba2-ab8e-2305bc8c0d0e'::uuid, 'Cream', 0.00, true, 2),
  ('952700dc-539a-5ccc-a5e0-e04953d2ca66'::uuid, '0fe83fec-41d4-5ba2-ab8e-2305bc8c0d0e'::uuid, 'Milk', 0.00, true, 3),
  ('d76f6457-707f-52f9-b700-94af6d7431ec'::uuid, '0fe83fec-41d4-5ba2-ab8e-2305bc8c0d0e'::uuid, 'Sugar', 0.00, true, 4),
  ('6969c93e-de2a-5f88-b960-e8aa86524102'::uuid, '0fe83fec-41d4-5ba2-ab8e-2305bc8c0d0e'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('2a097d73-2fd3-5a15-9597-4c92fe048f52'::uuid, '843c4525-e1fb-524b-8098-ddf30f2086bc'::uuid, 'Black', 0.00, true, 1),
  ('55118f51-60c1-5ea9-9ab1-4d942ed04a27'::uuid, '843c4525-e1fb-524b-8098-ddf30f2086bc'::uuid, 'Cream', 0.00, true, 2),
  ('b3bf856f-2e0a-5704-8cf9-9f5ca66e18ae'::uuid, '843c4525-e1fb-524b-8098-ddf30f2086bc'::uuid, 'Milk', 0.00, true, 3),
  ('0153a272-48e7-57c7-bcb5-5e6104eed207'::uuid, '843c4525-e1fb-524b-8098-ddf30f2086bc'::uuid, 'Sugar', 0.00, true, 4),
  ('c32dac60-0e27-5323-8e2b-86a3228c8c4e'::uuid, '843c4525-e1fb-524b-8098-ddf30f2086bc'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('76f0ecf6-cffb-5260-962f-ed5e829445b0'::uuid, '4f2804b9-714c-551d-9161-72a7798bbe48'::uuid, 'Black', 0.00, true, 1),
  ('f4f91333-216e-582c-b22a-d666b1e77e41'::uuid, '4f2804b9-714c-551d-9161-72a7798bbe48'::uuid, 'Cream', 0.00, true, 2),
  ('b830d093-b377-58d1-8ccd-0a4b244f7998'::uuid, '4f2804b9-714c-551d-9161-72a7798bbe48'::uuid, 'Milk', 0.00, true, 3),
  ('a1b6323e-df01-5402-ae2f-649ff5cae30a'::uuid, '4f2804b9-714c-551d-9161-72a7798bbe48'::uuid, 'Sugar', 0.00, true, 4),
  ('0de3dbe7-8250-5a40-bbcf-6558694d207c'::uuid, '4f2804b9-714c-551d-9161-72a7798bbe48'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('ba9195b0-9a49-59a6-aa54-1b6c52f27caf'::uuid, '75ee81f6-4cae-5d12-bd09-8ae2abaea0eb'::uuid, 'Black', 0.00, true, 1),
  ('e73ee845-f59e-5a8c-9f9a-fc578eae5250'::uuid, '75ee81f6-4cae-5d12-bd09-8ae2abaea0eb'::uuid, 'Cream', 0.00, true, 2),
  ('0c2003ee-09b3-5357-bf40-21c863ef4354'::uuid, '75ee81f6-4cae-5d12-bd09-8ae2abaea0eb'::uuid, 'Milk', 0.00, true, 3),
  ('7f1222a0-8c69-5187-b64e-dec3c8205d74'::uuid, '75ee81f6-4cae-5d12-bd09-8ae2abaea0eb'::uuid, 'Sugar', 0.00, true, 4),
  ('ae051408-c9c6-50b3-bb43-6ab62ccc1b8b'::uuid, '75ee81f6-4cae-5d12-bd09-8ae2abaea0eb'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('49bddf21-3fb9-5603-a864-c1f17a6fe929'::uuid, '700a9c36-d7bf-582e-acb9-f93f2415cfad'::uuid, 'Black', 0.00, true, 1),
  ('1c715a94-0cc9-5759-8d92-130e24f661a5'::uuid, '700a9c36-d7bf-582e-acb9-f93f2415cfad'::uuid, 'Cream', 0.00, true, 2),
  ('bbc11d78-db03-57ec-9e76-bd7b63ada28a'::uuid, '700a9c36-d7bf-582e-acb9-f93f2415cfad'::uuid, 'Milk', 0.00, true, 3),
  ('1f200147-7816-54f0-afc3-798bf43a1b08'::uuid, '700a9c36-d7bf-582e-acb9-f93f2415cfad'::uuid, 'Sugar', 0.00, true, 4),
  ('57757ea9-0b57-5c8e-95c2-748b5dc25aa5'::uuid, '700a9c36-d7bf-582e-acb9-f93f2415cfad'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('706abf2a-457d-55b0-858d-9296469a4a64'::uuid, 'd3bacbbd-ee81-5395-a6eb-306dbd8065f5'::uuid, 'Black', 0.00, true, 1),
  ('2aeb5694-a7c2-5954-8e89-4711f81b958e'::uuid, 'd3bacbbd-ee81-5395-a6eb-306dbd8065f5'::uuid, 'Cream', 0.00, true, 2),
  ('e3fc2ad2-9bbf-5737-8bd1-2a6f75487102'::uuid, 'd3bacbbd-ee81-5395-a6eb-306dbd8065f5'::uuid, 'Milk', 0.00, true, 3),
  ('4f6f0624-11ab-5c72-84c8-e6eb717cd8c7'::uuid, 'd3bacbbd-ee81-5395-a6eb-306dbd8065f5'::uuid, 'Sugar', 0.00, true, 4),
  ('c1aa957b-fab2-5c31-9c1e-77beb6076717'::uuid, 'd3bacbbd-ee81-5395-a6eb-306dbd8065f5'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('d74bf303-8f06-5833-bcc7-d72db16d9d9d'::uuid, '09e3cf5d-e288-5a64-a18c-2b606e0af84d'::uuid, 'Black', 0.00, true, 1),
  ('ced46197-746e-5894-83f3-2496d2015ff7'::uuid, '09e3cf5d-e288-5a64-a18c-2b606e0af84d'::uuid, 'Cream', 0.00, true, 2),
  ('06127e24-d61a-541d-bd20-fc6a26bba40b'::uuid, '09e3cf5d-e288-5a64-a18c-2b606e0af84d'::uuid, 'Milk', 0.00, true, 3),
  ('e2aa6cfe-e986-5bb0-a057-248fbef76901'::uuid, '09e3cf5d-e288-5a64-a18c-2b606e0af84d'::uuid, 'Sugar', 0.00, true, 4),
  ('4b8e6b19-d52c-5070-b6af-5497482ecbc7'::uuid, '09e3cf5d-e288-5a64-a18c-2b606e0af84d'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('fd95081e-6723-5040-8605-69ea2a57bb45'::uuid, '38f4c494-88e0-5dd4-b840-ac04e570b4e4'::uuid, 'Black', 0.00, true, 1),
  ('fdc29200-a663-58fa-a980-a2ce37883dcd'::uuid, '38f4c494-88e0-5dd4-b840-ac04e570b4e4'::uuid, 'Cream', 0.00, true, 2),
  ('e13e5f2f-afc8-51c4-9bb6-46c91378155b'::uuid, '38f4c494-88e0-5dd4-b840-ac04e570b4e4'::uuid, 'Milk', 0.00, true, 3),
  ('9daef153-e0ab-540a-9392-6ffba2cd190d'::uuid, '38f4c494-88e0-5dd4-b840-ac04e570b4e4'::uuid, 'Sugar', 0.00, true, 4),
  ('59cf210e-7d44-5ebd-8b85-7b793ea13c9a'::uuid, '38f4c494-88e0-5dd4-b840-ac04e570b4e4'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('67054ff2-0b12-5e22-a3af-e22061ec0539'::uuid, 'a914a2b0-64b4-5484-adab-f62ccd04529c'::uuid, 'Black', 0.00, true, 1),
  ('b60747b6-39e2-56cb-918d-3672783137ec'::uuid, 'a914a2b0-64b4-5484-adab-f62ccd04529c'::uuid, 'Cream', 0.00, true, 2),
  ('7725e0f0-5ab7-5289-97d1-e3617dd07bcb'::uuid, 'a914a2b0-64b4-5484-adab-f62ccd04529c'::uuid, 'Milk', 0.00, true, 3),
  ('9e67c03c-ce22-5df6-b470-593f52699afd'::uuid, 'a914a2b0-64b4-5484-adab-f62ccd04529c'::uuid, 'Sugar', 0.00, true, 4),
  ('21824d04-4253-50e1-b659-b460f9aca8ef'::uuid, 'a914a2b0-64b4-5484-adab-f62ccd04529c'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('361443e7-5e7a-5edf-88c4-756a98c48c97'::uuid, '34c9582f-9a9d-5e6f-8dbc-eeca441f1d1b'::uuid, 'Black', 0.00, true, 1),
  ('782f25a9-e047-5f3b-8b96-439d94093d5f'::uuid, '34c9582f-9a9d-5e6f-8dbc-eeca441f1d1b'::uuid, 'Cream', 0.00, true, 2),
  ('525bdfc3-cd14-5907-8af6-05f99ca5a3d4'::uuid, '34c9582f-9a9d-5e6f-8dbc-eeca441f1d1b'::uuid, 'Milk', 0.00, true, 3),
  ('d8c12e29-a38d-5cdd-8625-037428da09a3'::uuid, '34c9582f-9a9d-5e6f-8dbc-eeca441f1d1b'::uuid, 'Sugar', 0.00, true, 4),
  ('6c43716b-5b88-5f6e-a5dc-66a86a547ea6'::uuid, '34c9582f-9a9d-5e6f-8dbc-eeca441f1d1b'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('cb45d5ba-fd32-5eb7-9805-be3b11cb5d62'::uuid, 'ecded49f-c174-54b5-adf7-f9218dfd4980'::uuid, 'Black', 0.00, true, 1),
  ('270039dc-73aa-50a7-8a98-d64e4f6ca423'::uuid, 'ecded49f-c174-54b5-adf7-f9218dfd4980'::uuid, 'Cream', 0.00, true, 2),
  ('f368f64c-4c2e-5dc6-8f90-e8d15eddd554'::uuid, 'ecded49f-c174-54b5-adf7-f9218dfd4980'::uuid, 'Milk', 0.00, true, 3),
  ('4867d736-214c-5991-b139-5208c9498b08'::uuid, 'ecded49f-c174-54b5-adf7-f9218dfd4980'::uuid, 'Sugar', 0.00, true, 4),
  ('d652286e-d127-5c14-ac87-f30fc16152de'::uuid, 'ecded49f-c174-54b5-adf7-f9218dfd4980'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('43345489-6721-5860-99af-1c9275c0e87e'::uuid, 'b73ff37e-53c4-5640-9d66-35fd32a4e14b'::uuid, 'Black', 0.00, true, 1),
  ('c5888d45-3c8c-549e-af5b-a484571ad64d'::uuid, 'b73ff37e-53c4-5640-9d66-35fd32a4e14b'::uuid, 'Cream', 0.00, true, 2),
  ('151bcd3d-629b-5dfc-aef7-ce4bd5946374'::uuid, 'b73ff37e-53c4-5640-9d66-35fd32a4e14b'::uuid, 'Milk', 0.00, true, 3),
  ('72068c7d-beb0-5abe-9363-f937cca7f3ef'::uuid, 'b73ff37e-53c4-5640-9d66-35fd32a4e14b'::uuid, 'Sugar', 0.00, true, 4),
  ('5d22664e-78f0-59c3-9af2-45b287cfbf88'::uuid, 'b73ff37e-53c4-5640-9d66-35fd32a4e14b'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('7588cc91-fa2e-5e34-802f-bb466cd7ee3e'::uuid, 'bbeb70a1-e406-5f83-acd9-4c654cbe9016'::uuid, 'Black', 0.00, true, 1),
  ('73c601e5-963d-52e6-a6cf-f562dd5fcf66'::uuid, 'bbeb70a1-e406-5f83-acd9-4c654cbe9016'::uuid, 'Cream', 0.00, true, 2),
  ('51094272-9ca5-5e6f-a1e2-4614ff3abc3d'::uuid, 'bbeb70a1-e406-5f83-acd9-4c654cbe9016'::uuid, 'Milk', 0.00, true, 3),
  ('729c5335-bd96-51b6-8660-2b9dc787c0f6'::uuid, 'bbeb70a1-e406-5f83-acd9-4c654cbe9016'::uuid, 'Sugar', 0.00, true, 4),
  ('2d0265f1-36b3-56f3-9c89-eddd4f074b6b'::uuid, 'bbeb70a1-e406-5f83-acd9-4c654cbe9016'::uuid, 'Extra espresso shot', 1.00, true, 5),
  ('b8301a70-719c-52d5-be5f-6d6c3ceb0e7d'::uuid, '664f34d3-2117-5930-b896-bdcdce1a3001'::uuid, 'Warmed', 0.00, true, 1),
  ('790cebde-8135-54b6-8eee-6aa51a84d2f4'::uuid, '664f34d3-2117-5930-b896-bdcdce1a3001'::uuid, 'Not warmed', 0.00, true, 2),
  ('644cf0d2-0b7b-5bec-aa59-0f35e50f8759'::uuid, 'ae75a78c-2a81-5110-a34b-cee17d903ef2'::uuid, 'Warmed', 0.00, true, 1),
  ('1b2275cd-fb7c-5fe2-a04a-89543d5043e4'::uuid, 'ae75a78c-2a81-5110-a34b-cee17d903ef2'::uuid, 'Not warmed', 0.00, true, 2),
  ('4131032f-86f6-596b-b375-34de90b5fa4d'::uuid, '2c4d3fb9-803e-5e4f-b460-69caa6c3e855'::uuid, 'Warmed', 0.00, true, 1),
  ('46036384-121f-56df-a90e-6b5bd3a2fbd0'::uuid, '2c4d3fb9-803e-5e4f-b460-69caa6c3e855'::uuid, 'Not warmed', 0.00, true, 2),
  ('2c78594c-08cb-5699-9314-374b87f795e7'::uuid, '336a6b24-c665-5ed6-bbb8-ecd46f180018'::uuid, 'Warmed', 0.00, true, 1),
  ('44bf2d31-a047-58e6-9c70-47b21bca6f70'::uuid, '336a6b24-c665-5ed6-bbb8-ecd46f180018'::uuid, 'Not warmed', 0.00, true, 2),
  ('14cce4df-b621-5601-9009-5954a276efa5'::uuid, '419cd3e6-061f-50f0-be13-3b17216cc25f'::uuid, 'Warmed', 0.00, true, 1),
  ('2365daf2-810c-5da8-9589-7a2a378c4e74'::uuid, '419cd3e6-061f-50f0-be13-3b17216cc25f'::uuid, 'Not warmed', 0.00, true, 2),
  ('6c16a467-091e-5a4d-8418-c9e1a2be01ed'::uuid, '4d523563-bae3-573c-a50d-dee0f6400d8f'::uuid, 'Warmed', 0.00, true, 1),
  ('bb59a94f-e3ca-5b22-90ab-02ecf46798cf'::uuid, '4d523563-bae3-573c-a50d-dee0f6400d8f'::uuid, 'Not warmed', 0.00, true, 2),
  ('5c66341d-8c22-5d37-93a8-6d7f1e3c9426'::uuid, '071b1ea1-c7f3-56c3-9f3f-dd3c67e49772'::uuid, 'Warmed', 0.00, true, 1),
  ('f5cf8dd6-db6b-5218-bb7b-e2f10a7682c4'::uuid, '071b1ea1-c7f3-56c3-9f3f-dd3c67e49772'::uuid, 'Not warmed', 0.00, true, 2),
  ('b1203422-b9b4-5311-bf5b-4ad772db6bd0'::uuid, '996aad24-953f-5b27-95b8-37593a07266c'::uuid, 'No cheese', 0.00, true, 1),
  ('269fed46-03f4-58ef-aeee-771655cc36c3'::uuid, '996aad24-953f-5b27-95b8-37593a07266c'::uuid, 'No sauce', 0.00, true, 2),
  ('ae96f0a7-e9cf-512e-9939-ee581a46c1c0'::uuid, '996aad24-953f-5b27-95b8-37593a07266c'::uuid, 'Extra cheese', 0.75, true, 3),
  ('9c434e13-28df-51f8-866f-0af7f6aa2818'::uuid, '996aad24-953f-5b27-95b8-37593a07266c'::uuid, 'Add bacon', 1.25, true, 4),
  ('74eff24a-0036-579f-ba42-e970f93bbc0a'::uuid, '996aad24-953f-5b27-95b8-37593a07266c'::uuid, 'Add avocado', 1.00, true, 5),
  ('3ecc1ee5-7ff5-5e27-826b-238ff7fdde3c'::uuid, '245c33b7-a914-5fb5-854b-12b1c5cea600'::uuid, 'No cheese', 0.00, true, 1),
  ('f6da21f2-76f9-50d6-97b4-1eb9efa1c648'::uuid, '245c33b7-a914-5fb5-854b-12b1c5cea600'::uuid, 'No sauce', 0.00, true, 2),
  ('611d3bbf-7e64-57fd-bbd3-579a0d759275'::uuid, '245c33b7-a914-5fb5-854b-12b1c5cea600'::uuid, 'Extra cheese', 0.75, true, 3),
  ('957c145d-b1e1-5ec8-84c8-9ea6d70453b0'::uuid, '245c33b7-a914-5fb5-854b-12b1c5cea600'::uuid, 'Add bacon', 1.25, true, 4),
  ('e662d73b-8f9a-5819-9a26-d76b33ee79cb'::uuid, '245c33b7-a914-5fb5-854b-12b1c5cea600'::uuid, 'Add avocado', 1.00, true, 5),
  ('58fd0bae-2e1f-50de-ab23-b90c37a0f0ea'::uuid, '80a28073-601f-5637-a00a-56147f949d30'::uuid, 'No cheese', 0.00, true, 1),
  ('cd499754-71da-5c06-9bb4-ffce71b1e487'::uuid, '80a28073-601f-5637-a00a-56147f949d30'::uuid, 'No sauce', 0.00, true, 2),
  ('a2eefddf-2153-5b8b-b4d5-cdb3027491c7'::uuid, '80a28073-601f-5637-a00a-56147f949d30'::uuid, 'Extra cheese', 0.75, true, 3),
  ('9c753cbd-b25f-54fe-951d-eec8f7a65701'::uuid, '80a28073-601f-5637-a00a-56147f949d30'::uuid, 'Add bacon', 1.25, true, 4),
  ('81a093fe-f428-56e7-b329-db9630606211'::uuid, '80a28073-601f-5637-a00a-56147f949d30'::uuid, 'Add avocado', 1.00, true, 5),
  ('54d2a954-ae43-5521-b594-b789249f1b4f'::uuid, '3e32f07d-039a-5d62-8e84-c83943a1da3a'::uuid, 'No salsa', 0.00, true, 1),
  ('da6359e3-8662-5ba9-ba84-927797ace8f3'::uuid, '3e32f07d-039a-5d62-8e84-c83943a1da3a'::uuid, 'No cheese', 0.00, true, 2),
  ('b0db6d3e-6cb4-5cad-9eb9-bfb11d5ba6b2'::uuid, '3e32f07d-039a-5d62-8e84-c83943a1da3a'::uuid, 'Extra cheese', 0.75, true, 3),
  ('af2db08a-a522-5741-a968-fd41952e7511'::uuid, '3e32f07d-039a-5d62-8e84-c83943a1da3a'::uuid, 'Add sour cream', 0.50, true, 4),
  ('54a0695d-d9e1-541c-9276-f0365b3c7e60'::uuid, '3e32f07d-039a-5d62-8e84-c83943a1da3a'::uuid, 'Add guacamole', 1.00, true, 5),
  ('0dcd2fa6-a21e-5eb7-bd0e-9e298514fd4f'::uuid, '91dc9c07-bd8b-587b-b4b7-918e59de63c1'::uuid, 'No salsa', 0.00, true, 1),
  ('8388f932-6594-5233-aa43-adc98f0277c7'::uuid, '91dc9c07-bd8b-587b-b4b7-918e59de63c1'::uuid, 'No cheese', 0.00, true, 2),
  ('b59fa9a3-44b8-5eba-abf5-cdfdbc9df609'::uuid, '91dc9c07-bd8b-587b-b4b7-918e59de63c1'::uuid, 'Extra cheese', 0.75, true, 3),
  ('a43d2915-f1b7-519b-9420-a4dd325f4876'::uuid, '91dc9c07-bd8b-587b-b4b7-918e59de63c1'::uuid, 'Add sour cream', 0.50, true, 4),
  ('daf19394-f621-5fbc-9fc8-2a1f61ce5847'::uuid, '91dc9c07-bd8b-587b-b4b7-918e59de63c1'::uuid, 'Add guacamole', 1.00, true, 5),
  ('22b19a38-a317-5007-9bed-c349e80393bb'::uuid, '0d6c8e0b-a7a7-5035-b593-3ba9b9db61f2'::uuid, 'No salsa', 0.00, true, 1),
  ('aba0ec3a-0479-5113-a438-46ecd2860983'::uuid, '0d6c8e0b-a7a7-5035-b593-3ba9b9db61f2'::uuid, 'No cheese', 0.00, true, 2),
  ('f4452af3-a110-5bdd-b2e1-ec614f488d83'::uuid, '0d6c8e0b-a7a7-5035-b593-3ba9b9db61f2'::uuid, 'Extra cheese', 0.75, true, 3),
  ('3b058033-62f9-5a32-97e1-58f6cae55029'::uuid, '0d6c8e0b-a7a7-5035-b593-3ba9b9db61f2'::uuid, 'Add sour cream', 0.50, true, 4),
  ('c1746587-3cec-5805-89a1-5b237bdc9215'::uuid, '0d6c8e0b-a7a7-5035-b593-3ba9b9db61f2'::uuid, 'Add guacamole', 1.00, true, 5),
  ('72275fe6-98f6-5e0f-8755-cca9af989129'::uuid, '36db6841-1f01-5a7d-9268-cad3ec1db21b'::uuid, 'No salsa', 0.00, true, 1),
  ('bd9b4b5f-81f2-520d-b4f4-4ee78ccf5021'::uuid, '36db6841-1f01-5a7d-9268-cad3ec1db21b'::uuid, 'No cheese', 0.00, true, 2),
  ('956914c3-5274-56f6-beda-c62f890a38ff'::uuid, '36db6841-1f01-5a7d-9268-cad3ec1db21b'::uuid, 'Extra cheese', 0.75, true, 3),
  ('0cc51750-2042-59c3-b1bf-23d8a2089419'::uuid, '36db6841-1f01-5a7d-9268-cad3ec1db21b'::uuid, 'Add sour cream', 0.50, true, 4),
  ('2cccfa33-1522-530d-bbf2-af9da2c72b98'::uuid, '36db6841-1f01-5a7d-9268-cad3ec1db21b'::uuid, 'Add guacamole', 1.00, true, 5),
  ('21ac39f6-0e36-5960-89c7-1424083dc700'::uuid, 'b292bed1-e13d-5ee8-b00d-bb7aa4a3eb80'::uuid, 'No dressing', 0.00, true, 1),
  ('f0abe2c2-c9d3-59ca-9676-83c506e4eeee'::uuid, 'b292bed1-e13d-5ee8-b00d-bb7aa4a3eb80'::uuid, 'Ranch dressing', 0.00, true, 2),
  ('5593ecd0-622f-5bc2-aafc-f65288e6850b'::uuid, 'b292bed1-e13d-5ee8-b00d-bb7aa4a3eb80'::uuid, 'Balsamic dressing', 0.00, true, 3),
  ('5c3872f6-f3d3-5109-996e-77e4c8e59b8e'::uuid, 'b292bed1-e13d-5ee8-b00d-bb7aa4a3eb80'::uuid, 'Add chicken', 2.00, true, 4),
  ('1335be32-3437-55c9-a37b-f7bb3584b329'::uuid, 'b292bed1-e13d-5ee8-b00d-bb7aa4a3eb80'::uuid, 'Add avocado', 1.50, true, 5),
  ('f88ea52a-26e7-5848-b38e-544d4a3ec6a8'::uuid, '4eae9d3d-428c-56a3-9a25-a48997cb0594'::uuid, 'No dressing', 0.00, true, 1),
  ('4ef5b7ac-84d1-555b-9f50-639c990fdd6a'::uuid, '4eae9d3d-428c-56a3-9a25-a48997cb0594'::uuid, 'Ranch dressing', 0.00, true, 2),
  ('55605a1a-fc11-57dd-80d5-7229decd40ce'::uuid, '4eae9d3d-428c-56a3-9a25-a48997cb0594'::uuid, 'Balsamic dressing', 0.00, true, 3),
  ('ec07d788-af2f-5b0f-82df-42f1ea8aa37b'::uuid, '4eae9d3d-428c-56a3-9a25-a48997cb0594'::uuid, 'Add chicken', 2.00, true, 4),
  ('950a4d12-a97b-5625-ab12-a75e69ef6da7'::uuid, '4eae9d3d-428c-56a3-9a25-a48997cb0594'::uuid, 'Add avocado', 1.50, true, 5),
  ('154bbe5f-9260-5d43-9307-fc3d0deb694e'::uuid, '24dadbcd-e8f6-57af-9616-fdaeb7e808d9'::uuid, 'No dressing', 0.00, true, 1),
  ('1eceaa39-3040-50a7-b412-e917de38c684'::uuid, '24dadbcd-e8f6-57af-9616-fdaeb7e808d9'::uuid, 'Ranch dressing', 0.00, true, 2),
  ('e4720b76-a620-5105-91cf-4675334e677f'::uuid, '24dadbcd-e8f6-57af-9616-fdaeb7e808d9'::uuid, 'Balsamic dressing', 0.00, true, 3),
  ('63512cc5-7653-54d1-8898-5b720421272a'::uuid, '24dadbcd-e8f6-57af-9616-fdaeb7e808d9'::uuid, 'Add chicken', 2.00, true, 4),
  ('ff74a0e0-1700-5b8e-98f6-1320ffa30136'::uuid, '24dadbcd-e8f6-57af-9616-fdaeb7e808d9'::uuid, 'Add avocado', 1.50, true, 5),
  ('a19eb5ab-0015-510c-85dc-51791d71d7ed'::uuid, '75e960d7-d591-5171-b06c-afcaa72466f2'::uuid, 'No dressing', 0.00, true, 1),
  ('407d6d62-7979-5146-9077-b8b9a26685dd'::uuid, '75e960d7-d591-5171-b06c-afcaa72466f2'::uuid, 'Ranch dressing', 0.00, true, 2),
  ('6e5178f5-0ad6-5681-8ff6-6f6a63dc9290'::uuid, '75e960d7-d591-5171-b06c-afcaa72466f2'::uuid, 'Balsamic dressing', 0.00, true, 3),
  ('9ef41701-faf7-56bc-bf2a-9a003570ebcf'::uuid, '75e960d7-d591-5171-b06c-afcaa72466f2'::uuid, 'Add chicken', 2.00, true, 4),
  ('2c80d03b-1091-507f-b56b-061b12af42ca'::uuid, '75e960d7-d591-5171-b06c-afcaa72466f2'::uuid, 'Add avocado', 1.50, true, 5),
  ('5f278031-2840-58fb-b17d-cc30308a9f84'::uuid, '3c38367a-0a55-55e1-b9fc-bb247c150c1c'::uuid, 'No salsa', 0.00, true, 1),
  ('98c238bb-54cc-5950-912d-5ac8303771fe'::uuid, '3c38367a-0a55-55e1-b9fc-bb247c150c1c'::uuid, 'No cheese', 0.00, true, 2),
  ('5bb30eba-9ae6-599d-8f87-db7611077862'::uuid, '3c38367a-0a55-55e1-b9fc-bb247c150c1c'::uuid, 'Extra cheese', 0.75, true, 3),
  ('988ae49b-b730-5f8d-a1c6-529cde5d30de'::uuid, '3c38367a-0a55-55e1-b9fc-bb247c150c1c'::uuid, 'Add sour cream', 0.50, true, 4),
  ('d6df8b89-2416-58d2-8a80-1fc159bf62e8'::uuid, '3c38367a-0a55-55e1-b9fc-bb247c150c1c'::uuid, 'Add guacamole', 1.00, true, 5),
  ('a972f4ad-5dcd-596e-8695-90479be21265'::uuid, '3d940d88-a4d9-5044-a673-48c599f5fa9a'::uuid, 'No salsa', 0.00, true, 1),
  ('7a4bfe65-15e6-54fa-a203-b6cd34b40833'::uuid, '3d940d88-a4d9-5044-a673-48c599f5fa9a'::uuid, 'No cheese', 0.00, true, 2),
  ('718d3c87-5e25-517d-a7f6-54ea3c626627'::uuid, '3d940d88-a4d9-5044-a673-48c599f5fa9a'::uuid, 'Extra cheese', 0.75, true, 3),
  ('be5889e4-0f0a-5e2c-b27d-65a2a2afafbb'::uuid, '3d940d88-a4d9-5044-a673-48c599f5fa9a'::uuid, 'Add sour cream', 0.50, true, 4),
  ('41b274e9-38b8-50a3-9191-5532c14f189a'::uuid, '3d940d88-a4d9-5044-a673-48c599f5fa9a'::uuid, 'Add guacamole', 1.00, true, 5),
  ('c76f4a58-11dd-514d-a716-15ad136adc63'::uuid, 'dd02024b-8389-5735-8061-bc64d62ff046'::uuid, 'No salsa', 0.00, true, 1),
  ('60dfbeec-90d1-556d-bdcc-70fecfc8cce8'::uuid, 'dd02024b-8389-5735-8061-bc64d62ff046'::uuid, 'No cheese', 0.00, true, 2),
  ('86cd747a-209c-5b79-a914-aa4e5d5518ff'::uuid, 'dd02024b-8389-5735-8061-bc64d62ff046'::uuid, 'Extra cheese', 0.75, true, 3),
  ('660f13f4-4582-56f0-9d4d-51d99342f206'::uuid, 'dd02024b-8389-5735-8061-bc64d62ff046'::uuid, 'Add sour cream', 0.50, true, 4),
  ('86111b97-b663-555a-88ba-ee76fa7ec29f'::uuid, 'dd02024b-8389-5735-8061-bc64d62ff046'::uuid, 'Add guacamole', 1.00, true, 5),
  ('f9de8be5-30ac-5060-918b-75e5ba5bcf3d'::uuid, 'affa230d-568a-51b0-907d-f6d2edc7730c'::uuid, 'No salsa', 0.00, true, 1),
  ('d04d7ce4-4009-5021-bfb5-1b8e79545131'::uuid, 'affa230d-568a-51b0-907d-f6d2edc7730c'::uuid, 'No cheese', 0.00, true, 2),
  ('06a88ce7-aef1-592d-8574-ed57ce71860e'::uuid, 'affa230d-568a-51b0-907d-f6d2edc7730c'::uuid, 'Extra cheese', 0.75, true, 3),
  ('6105c762-253a-52cf-8f1f-c6ff1d506dd1'::uuid, 'affa230d-568a-51b0-907d-f6d2edc7730c'::uuid, 'Add sour cream', 0.50, true, 4),
  ('746ae2f0-c0f3-5f87-a203-083fd0988a94'::uuid, 'affa230d-568a-51b0-907d-f6d2edc7730c'::uuid, 'Add guacamole', 1.00, true, 5),
  ('a1e1e0d7-fa67-5cad-a253-88d8fe61d24d'::uuid, 'b826cf9a-c448-5ce3-b4b9-266a291b7f08'::uuid, 'No salsa', 0.00, true, 1),
  ('af4a0388-e4c9-522c-820d-c13fc9cbda34'::uuid, 'b826cf9a-c448-5ce3-b4b9-266a291b7f08'::uuid, 'No cheese', 0.00, true, 2),
  ('1b16679b-29f0-5865-9743-b4a0a037ea5a'::uuid, 'b826cf9a-c448-5ce3-b4b9-266a291b7f08'::uuid, 'Extra cheese', 0.75, true, 3),
  ('9d787015-e047-5abc-a298-206cf743077b'::uuid, 'b826cf9a-c448-5ce3-b4b9-266a291b7f08'::uuid, 'Add sour cream', 0.50, true, 4),
  ('b616fa0a-811f-5825-a098-5fa36560c508'::uuid, 'b826cf9a-c448-5ce3-b4b9-266a291b7f08'::uuid, 'Add guacamole', 1.00, true, 5),
  ('ef3ea75b-35b4-5d28-bb8e-da6adb9722f6'::uuid, '666a315a-d75a-5620-85d3-28949d502bf3'::uuid, 'No salsa', 0.00, true, 1),
  ('2655e41e-0dd8-5a1a-ada2-90670185c4a0'::uuid, '666a315a-d75a-5620-85d3-28949d502bf3'::uuid, 'No cheese', 0.00, true, 2),
  ('d79766d4-9f02-5a98-a41d-e12d0c675a6d'::uuid, '666a315a-d75a-5620-85d3-28949d502bf3'::uuid, 'Extra cheese', 0.75, true, 3),
  ('3d4bf14f-0569-5aba-af62-b374b327ae3b'::uuid, '666a315a-d75a-5620-85d3-28949d502bf3'::uuid, 'Add sour cream', 0.50, true, 4),
  ('dcfd3bd6-93d5-5d2c-b134-38c3c5459f30'::uuid, '666a315a-d75a-5620-85d3-28949d502bf3'::uuid, 'Add guacamole', 1.00, true, 5),
  ('cc37b46b-d8ed-5acd-9570-a81867385266'::uuid, '7f5de724-4e29-5aee-b3f3-81737d793eb2'::uuid, 'No salsa', 0.00, true, 1),
  ('c5384257-272e-5d72-ae47-952317ba022f'::uuid, '7f5de724-4e29-5aee-b3f3-81737d793eb2'::uuid, 'No cheese', 0.00, true, 2),
  ('e1344fe3-9f7a-5431-98a7-89efd1e6907a'::uuid, '7f5de724-4e29-5aee-b3f3-81737d793eb2'::uuid, 'Extra cheese', 0.75, true, 3),
  ('d974e000-f73b-5af8-b1c6-a2e9f4ac37a8'::uuid, '7f5de724-4e29-5aee-b3f3-81737d793eb2'::uuid, 'Add sour cream', 0.50, true, 4),
  ('a49fec46-b31c-5bc0-94bb-5eec4d54e534'::uuid, '7f5de724-4e29-5aee-b3f3-81737d793eb2'::uuid, 'Add guacamole', 1.00, true, 5),
  ('2741a793-6be8-5525-9c2a-aeac9f554b77'::uuid, 'f0c830e6-85b1-53a0-a95b-af7696f8c3aa'::uuid, 'No salsa', 0.00, true, 1),
  ('1f86301b-e50e-5307-915f-37f3e5007c05'::uuid, 'f0c830e6-85b1-53a0-a95b-af7696f8c3aa'::uuid, 'No cheese', 0.00, true, 2),
  ('b29177da-bd8e-5674-a21f-d84c127b0a79'::uuid, 'f0c830e6-85b1-53a0-a95b-af7696f8c3aa'::uuid, 'Extra cheese', 0.75, true, 3),
  ('2dba55db-eaa0-5566-8ee2-57d87396c9af'::uuid, 'f0c830e6-85b1-53a0-a95b-af7696f8c3aa'::uuid, 'Add sour cream', 0.50, true, 4),
  ('34d52034-347b-5fbb-ad80-8836a00ef8d0'::uuid, 'f0c830e6-85b1-53a0-a95b-af7696f8c3aa'::uuid, 'Add guacamole', 1.00, true, 5),
  ('dacec0ae-ab66-5eb5-8d0f-d9d6be98b40b'::uuid, '1434d5b5-329a-5182-8621-68d4a7c7d525'::uuid, 'No dressing', 0.00, true, 1),
  ('2282bbc9-94db-53eb-9ecb-37f4c34b1bff'::uuid, '1434d5b5-329a-5182-8621-68d4a7c7d525'::uuid, 'Ranch dressing', 0.00, true, 2),
  ('888b7cac-8dbd-5cda-b4e1-9541dbd997af'::uuid, '1434d5b5-329a-5182-8621-68d4a7c7d525'::uuid, 'Balsamic dressing', 0.00, true, 3),
  ('f2415896-3d90-5c47-ad7f-5ba7f371e319'::uuid, '1434d5b5-329a-5182-8621-68d4a7c7d525'::uuid, 'Add chicken', 2.00, true, 4),
  ('03468d22-46b7-5390-aecd-7ed9d744577c'::uuid, '1434d5b5-329a-5182-8621-68d4a7c7d525'::uuid, 'Add avocado', 1.50, true, 5),
  ('ab963324-75d1-52db-aeb8-6ea9ec094953'::uuid, 'adab2f0c-49cd-5c12-9b3c-6a19ac48da3e'::uuid, 'No dressing', 0.00, true, 1),
  ('8d318595-a2f2-56e1-a5c1-6635ebcfd68c'::uuid, 'adab2f0c-49cd-5c12-9b3c-6a19ac48da3e'::uuid, 'Ranch dressing', 0.00, true, 2),
  ('9d60df54-a5af-506d-9951-764cec486105'::uuid, 'adab2f0c-49cd-5c12-9b3c-6a19ac48da3e'::uuid, 'Balsamic dressing', 0.00, true, 3),
  ('ac2e4584-e70c-5793-91ec-f3ff59208248'::uuid, 'adab2f0c-49cd-5c12-9b3c-6a19ac48da3e'::uuid, 'Add chicken', 2.00, true, 4),
  ('4fd0e616-6588-5ec0-9c03-206853a1fbad'::uuid, 'adab2f0c-49cd-5c12-9b3c-6a19ac48da3e'::uuid, 'Add avocado', 1.50, true, 5),
  ('31058276-4143-537e-89ba-3d1caee1489e'::uuid, '0a184adc-8c8d-5e9a-a47e-a48e1bc45df6'::uuid, 'Extra cheese', 0.75, true, 1),
  ('4de7c73d-0aee-5041-8daa-e6fab6966eb8'::uuid, '0a184adc-8c8d-5e9a-a47e-a48e1bc45df6'::uuid, 'Mushrooms', 0.75, true, 2),
  ('565c7b9b-6741-54d1-9c50-4f9889f0bf9b'::uuid, '0a184adc-8c8d-5e9a-a47e-a48e1bc45df6'::uuid, 'Peppers', 0.75, true, 3),
  ('1473dabf-628b-58ea-90b9-88aa66db063d'::uuid, '0a184adc-8c8d-5e9a-a47e-a48e1bc45df6'::uuid, 'Onions', 0.75, true, 4),
  ('64030f87-80fe-5f16-bae1-71e9ce32e25b'::uuid, '0a184adc-8c8d-5e9a-a47e-a48e1bc45df6'::uuid, 'Pepperoni', 1.00, true, 5),
  ('9654ab3b-74e8-568e-b3cc-3bff98a96dfe'::uuid, '9d859484-826a-5c93-89a1-f249c46f3e91'::uuid, 'Extra cheese', 0.75, true, 1),
  ('6a6cecc4-52c6-596d-8e7c-2925c01be1cd'::uuid, '9d859484-826a-5c93-89a1-f249c46f3e91'::uuid, 'Mushrooms', 0.75, true, 2),
  ('db7713e7-22cf-58d8-ad04-eb78504263f9'::uuid, '9d859484-826a-5c93-89a1-f249c46f3e91'::uuid, 'Peppers', 0.75, true, 3),
  ('25f1505a-6afb-557d-8fb5-045f90b59ffe'::uuid, '9d859484-826a-5c93-89a1-f249c46f3e91'::uuid, 'Onions', 0.75, true, 4),
  ('d2af3cb3-3147-5eca-b566-3ac998c2f18e'::uuid, '9d859484-826a-5c93-89a1-f249c46f3e91'::uuid, 'Pepperoni', 1.00, true, 5),
  ('fc082ef8-0de0-558d-9771-eddb2a0bde36'::uuid, 'ee404437-a73a-5407-82b5-4c4876f4b5de'::uuid, 'Extra cheese', 0.75, true, 1),
  ('71ce4c24-08d1-5dec-bddc-175607c0de29'::uuid, 'ee404437-a73a-5407-82b5-4c4876f4b5de'::uuid, 'Mushrooms', 0.75, true, 2),
  ('de4e4ad1-b507-5567-a962-8e717a65be08'::uuid, 'ee404437-a73a-5407-82b5-4c4876f4b5de'::uuid, 'Peppers', 0.75, true, 3),
  ('8eac640b-9803-5aa6-9457-665d8e9db1b4'::uuid, 'ee404437-a73a-5407-82b5-4c4876f4b5de'::uuid, 'Onions', 0.75, true, 4),
  ('09796e21-6072-55b8-b568-5c65910907c5'::uuid, 'ee404437-a73a-5407-82b5-4c4876f4b5de'::uuid, 'Pepperoni', 1.00, true, 5),
  ('02baff6a-4790-534d-8bbf-c4da7c037f35'::uuid, 'ef349dcf-8dbd-5d0d-829a-766d041acac1'::uuid, 'No cheese', 0.00, true, 1),
  ('b21c1d26-5bbf-5101-9ff6-f738bdb77ede'::uuid, 'ef349dcf-8dbd-5d0d-829a-766d041acac1'::uuid, 'No sauce', 0.00, true, 2),
  ('f8d9d9ea-ec31-54d3-9e05-867fe8faff53'::uuid, 'ef349dcf-8dbd-5d0d-829a-766d041acac1'::uuid, 'Extra cheese', 0.75, true, 3),
  ('dac7c585-9555-582a-8301-5dae262accbc'::uuid, 'ef349dcf-8dbd-5d0d-829a-766d041acac1'::uuid, 'Add bacon', 1.25, true, 4),
  ('c4bf9a14-8214-5393-b54a-40aab386b17a'::uuid, 'ef349dcf-8dbd-5d0d-829a-766d041acac1'::uuid, 'Add avocado', 1.00, true, 5),
  ('a01d8d1a-7795-5501-9733-2a6bd627a30c'::uuid, '15ef7324-3846-55ac-ba53-226ffe5a30de'::uuid, 'No cheese', 0.00, true, 1),
  ('83bb61bc-bf56-560d-8dd9-852d41058422'::uuid, '15ef7324-3846-55ac-ba53-226ffe5a30de'::uuid, 'No sauce', 0.00, true, 2),
  ('4760b3fb-df86-59ee-a2be-b03339021473'::uuid, '15ef7324-3846-55ac-ba53-226ffe5a30de'::uuid, 'Extra cheese', 0.75, true, 3),
  ('40c18646-c6c6-53e2-af19-54081e0f47bd'::uuid, '15ef7324-3846-55ac-ba53-226ffe5a30de'::uuid, 'Add bacon', 1.25, true, 4),
  ('ecc7e00d-39f9-5bb7-a0c2-6f08d6350972'::uuid, '15ef7324-3846-55ac-ba53-226ffe5a30de'::uuid, 'Add avocado', 1.00, true, 5),
  ('d8315099-bb6b-5e71-8d18-31dbcf7b8a7b'::uuid, '8083a5ed-fa10-52e6-a6d4-484d0ee0e9f7'::uuid, 'No cheese', 0.00, true, 1),
  ('d468ccfb-a352-50cc-a7c2-f0f3157e89ed'::uuid, '8083a5ed-fa10-52e6-a6d4-484d0ee0e9f7'::uuid, 'No sauce', 0.00, true, 2),
  ('404cedd6-93da-5eb9-841a-823f433a5b29'::uuid, '8083a5ed-fa10-52e6-a6d4-484d0ee0e9f7'::uuid, 'Extra cheese', 0.75, true, 3),
  ('27bc8e21-d300-5247-aa2c-675cc5bd22a3'::uuid, '8083a5ed-fa10-52e6-a6d4-484d0ee0e9f7'::uuid, 'Add bacon', 1.25, true, 4),
  ('74939b40-c5f3-5cbf-bca2-3e5796d66b7d'::uuid, '8083a5ed-fa10-52e6-a6d4-484d0ee0e9f7'::uuid, 'Add avocado', 1.00, true, 5),
  ('731bc3cc-d4f7-50f2-8836-27e3afb54350'::uuid, '2d500570-86b8-5cc9-b92d-90806340c10c'::uuid, 'No cheese', 0.00, true, 1),
  ('bf797ccd-2aa1-5d65-9a5b-a5e2f709431e'::uuid, '2d500570-86b8-5cc9-b92d-90806340c10c'::uuid, 'No sauce', 0.00, true, 2),
  ('cf953840-40a1-5a14-a0fd-624a946d55a6'::uuid, '2d500570-86b8-5cc9-b92d-90806340c10c'::uuid, 'Extra cheese', 0.75, true, 3),
  ('57e68f76-7a4b-55b0-b64e-956711c0b218'::uuid, '2d500570-86b8-5cc9-b92d-90806340c10c'::uuid, 'Add bacon', 1.25, true, 4),
  ('1133da54-1974-5b0d-89f7-26ff00bfa088'::uuid, '2d500570-86b8-5cc9-b92d-90806340c10c'::uuid, 'Add avocado', 1.00, true, 5),
  ('ca7d21de-6391-5c14-a820-312f758b24c4'::uuid, '01b8ce4c-fa1b-5e91-9564-a79c879e989a'::uuid, 'No cheese', 0.00, true, 1),
  ('755b6fe4-a8a8-523a-b730-c638b2ea90d7'::uuid, '01b8ce4c-fa1b-5e91-9564-a79c879e989a'::uuid, 'No sauce', 0.00, true, 2),
  ('c846045a-20d4-58f1-ad35-356103529e9c'::uuid, '01b8ce4c-fa1b-5e91-9564-a79c879e989a'::uuid, 'Extra cheese', 0.75, true, 3),
  ('b1e90700-0072-547c-a211-9d6cfbe88044'::uuid, '01b8ce4c-fa1b-5e91-9564-a79c879e989a'::uuid, 'Add bacon', 1.25, true, 4),
  ('94e07f13-88b3-549a-b3bf-7aca72bbf2d1'::uuid, '01b8ce4c-fa1b-5e91-9564-a79c879e989a'::uuid, 'Add avocado', 1.00, true, 5),
  ('fc7a56af-8902-52b0-962d-d2fb7ee5873d'::uuid, 'b84d5900-fecb-5506-a030-03b6ebbd87dc'::uuid, 'No cheese', 0.00, true, 1),
  ('467e2a3d-95b6-55ab-9f4d-fbe73580d9d5'::uuid, 'b84d5900-fecb-5506-a030-03b6ebbd87dc'::uuid, 'No sauce', 0.00, true, 2),
  ('856afd39-4776-5dcd-9643-23493ac2df01'::uuid, 'b84d5900-fecb-5506-a030-03b6ebbd87dc'::uuid, 'Extra cheese', 0.75, true, 3),
  ('e1c77ea6-42e5-5d3b-9b11-c7c81c50e9d3'::uuid, 'b84d5900-fecb-5506-a030-03b6ebbd87dc'::uuid, 'Add bacon', 1.25, true, 4),
  ('6f9df92b-ad6c-500f-af31-7f58b07b7ee3'::uuid, 'b84d5900-fecb-5506-a030-03b6ebbd87dc'::uuid, 'Add avocado', 1.00, true, 5),
  ('f84ff867-e96d-5ad8-9df1-5bc913a3863d'::uuid, 'ebbe8910-9213-508a-97bb-a54ef000de58'::uuid, 'No cheese', 0.00, true, 1),
  ('62f71997-c297-57b8-8fd8-7d553927aafc'::uuid, 'ebbe8910-9213-508a-97bb-a54ef000de58'::uuid, 'No sauce', 0.00, true, 2),
  ('344f064f-a3d1-509f-8343-a8010e12bb00'::uuid, 'ebbe8910-9213-508a-97bb-a54ef000de58'::uuid, 'Extra cheese', 0.75, true, 3),
  ('24239072-4136-57cc-b5c2-59d956f9a8a9'::uuid, 'ebbe8910-9213-508a-97bb-a54ef000de58'::uuid, 'Add bacon', 1.25, true, 4),
  ('425f00e2-8800-591d-b2dd-3f4bbd855476'::uuid, 'ebbe8910-9213-508a-97bb-a54ef000de58'::uuid, 'Add avocado', 1.00, true, 5),
  ('4dc68294-3346-5051-b0f5-d736f55b16e2'::uuid, '93471d6d-24ca-50af-a406-e11be8c99403'::uuid, 'No cheese', 0.00, true, 1),
  ('0bbbe9ff-5589-509c-8416-76be69a05f2a'::uuid, '93471d6d-24ca-50af-a406-e11be8c99403'::uuid, 'No sauce', 0.00, true, 2),
  ('0ea962b9-bfca-545a-9c22-3a306088558c'::uuid, '93471d6d-24ca-50af-a406-e11be8c99403'::uuid, 'Extra cheese', 0.75, true, 3),
  ('e5596441-99b4-5f99-a75d-c9c47382eb84'::uuid, '93471d6d-24ca-50af-a406-e11be8c99403'::uuid, 'Add bacon', 1.25, true, 4),
  ('e0f55d40-6eea-55c6-9aa2-bb240d7ab9c3'::uuid, '93471d6d-24ca-50af-a406-e11be8c99403'::uuid, 'Add avocado', 1.00, true, 5),
  ('ea74863b-2685-5baf-b5b3-0adaf856d909'::uuid, '94a10cf6-1f18-5b47-9eaf-c8675bfe6d04'::uuid, 'Regular', 0.00, true, 1),
  ('a5df4d52-9f71-5f7a-94cd-e3d3b94791c0'::uuid, '94a10cf6-1f18-5b47-9eaf-c8675bfe6d04'::uuid, 'Extra crackers', 0.25, true, 2),
  ('dbc17387-993b-5757-8337-1fb7ce6e1e2a'::uuid, '5af9f5ac-5faf-50cc-8c21-2756cc42515a'::uuid, 'Regular', 0.00, true, 1),
  ('aa1ef695-475a-5372-b88b-82dab0ad2c9f'::uuid, '5af9f5ac-5faf-50cc-8c21-2756cc42515a'::uuid, 'Extra crackers', 0.25, true, 2),
  ('90babefe-8a08-59cf-8b54-df68c0781a45'::uuid, '498fc952-b6ad-577f-ac05-28dd8deed8f4'::uuid, 'Regular', 0.00, true, 1),
  ('2151becb-5362-5328-9d72-c8f9edbf20af'::uuid, '498fc952-b6ad-577f-ac05-28dd8deed8f4'::uuid, 'Extra crackers', 0.25, true, 2),
  ('5c1d0618-7f47-532d-8793-f995296af903'::uuid, 'e8038e8f-5bcb-50b2-98c6-28d778e6336c'::uuid, 'Regular', 0.00, true, 1),
  ('ea57ad39-c8a9-5bca-975e-5b4e73be13ac'::uuid, 'e8038e8f-5bcb-50b2-98c6-28d778e6336c'::uuid, 'Extra crackers', 0.25, true, 2)
on conflict (id) do update set name=excluded.name, price_delta=excluded.price_delta, is_available=excluded.is_available, sort_order=excluded.sort_order;

commit;
