# Jacob Bogdany — Catalog and Slice 1

Own location/menu catalog, dietary filters, availability management, representative seed data, and all Supabase and Render setup/deployment. Coordinate API and shared schema changes before implementation.

## Milestone 1 — Week 1 (Nov 10–15): Catalog contract and database foundation

- [x] Audit the current location/menu pages and both mock-data modules; identify reusable UI and choose one canonical data source with the team.
- [x] Review the proposed Supabase catalog schema and API examples; settle venue slugs, dietary tag vocabulary, categories, and modifier relationships with Vin and Vincent.
- [x] Own the idempotent Supabase seed for Beanery, Bookworms, and Putnam Grab-and-Go: create all three locations, at least four representative menu items per location, and useful modifier groups/options for customizable items. Make it safe to re-run and populate an empty database without manual dashboard edits.
- [x] Create/link the seeded demo student and operator profiles needed by the demo login flow, coordinating identity/session details with Vincent. Clearly mark menu, hours, and balances as illustrative sample data.
- [x] Include this seed ownership and acceptance requirement in prompts to your AI coding assistant; do not let it return only API/UI code or leave Supabase empty.
- [x] Align TypeScript catalog types with the agreed backend response; preserve stable API field names and UUID IDs.
- [x] Document the seed data’s illustrative nature and avoid presenting sample hours/menu as verified live UConn data.

**Acceptance:** migration applies cleanly in Supabase; a documented seed command creates all three venues, at least twelve menu items, customization data, and demo identities on an empty database and can be re-run; catalog can be read consistently by the UI; duplicate mock catalog sources are retired or clearly isolated.

**Handoff (Milestone 1):**
- **SQL Seed:** `supabase/seed.sql` contains an idempotent seed creating the 3 illustrative ordering venues, 14 public UConn retail directory listings (excluding dining halls), the original 14 illustrative menu items and relational modifiers, plus three demo identities (`auth.users` + `public.profiles`).
- **Public menu snapshot:** The seed includes all 115 listed items/prices for The Coop, SAMBAZON, and Union Street Market, captured in `backend/data/uconn_demo_menus.json`. Re-run `supabase/seed.sql` in the Supabase SQL Editor after merge to populate them; source links are in `backend/data/uconn_retail_locations.json`. These dated snapshots can change, so refresh them before any non-demo use.
- **Latest `main` additions:** The location API and inventory screen now let staff open/close locations, and order-ready open locations sort first. Tester registration now resumes an existing student profile when a returning tester enters the same name. Verify both behaviors after Render redeploys.
- **Python Seeder:** `backend/app/seed.py` provides a runnable script (`python -m app.seed`) to populate Supabase programmatically via service-role credentials.
- **Contract Verification:** `backend/tests/test_seed_contract.py` validates the venue slugs, item counts, UUID format, and modifier group check constraints (`min_select <= max_select`, `is_required => min_select > 0`).
- **Canonical Mock Data:** `frontend/src/mockData.ts` unified with the exact UUIDs and categories of the Supabase seed, with prominent disclaimers documenting that menus, hours, and balances are illustrative sample data.

## Milestone 2 — Week 2 (Nov 16–22): Catalog API and staff inventory

- [x] Implement `GET /api/locations` and `GET /api/locations/{id}/menu`, including category, modifiers, and optional dietary filtering.
- [x] Implement staff-authorized `PATCH /api/menu/{item_id}/availability` with validation and useful errors.
- [x] Connect location/menu browsing and dietary/search controls to the API, with explicit loading, empty, and failure states.
- [x] Connect staff inventory toggles to persisted availability and show the resulting state to student browsing.
- [x] Coordinate catalog price/modifier shape with Vin’s server-side checkout calculator.

**Acceptance:** catalog is read from seeded Supabase-backed API; filtering works; staff availability change persists and is reflected on reload.

**Handoff (Milestone 2):**
- **Catalog Schemas:** `backend/app/catalog_schemas.py` defines models for locations, categorized menu items, relational modifier groups and options, availability updates, and legacy backwards-compatibility adapters.
- **Catalog Routes:** `backend/app/api/routes/catalog.py` provides:
  - `GET /api/locations`: lists active dining venues, operational status, and active order wait estimates.
  - `GET /api/locations/{id}/menu`: returns menu items with modifier groups and options, supporting optional comma-separated `?dietary=...` filtering. Accepts location ID or slug.
  - `PATCH /api/menu/{item_id}/availability`: staff-authorized toggle (`require_operator`) updating `is_available` in Supabase `menu_items`.
- **Automated Tests:** `backend/tests/test_catalog_routes.py` provides 8 unit tests covering status codes, dietary subset filtering, modifiers, wait calculations, role gating (401/403), and 404 validation.
- **Frontend Integration:**
  - `frontend/src/context/DemoContext.tsx`: connects locations, menu items, and staff availability toggles to the API with graceful fallback to mock data when Supabase is unconfigured.
  - `frontend/src/pages/LocationsPage.tsx`: connected with explicit loading skeleton, failure retry banner, and empty state.
  - `frontend/src/pages/MenuPage.tsx`: connected to API menu query with dietary tag filters, search filtering, loading state, error retry, and empty state.
  - `frontend/src/pages/InventoryPage.tsx`: connected to API menu fetch and real-time persisted availability toggle.
- **Checkout Coordination:** aligned with `services/checkout_rules.py` (`MenuItemRow`, `ModifierGroupRow`, `ModifierOptionRow`) so checkout calculator and catalog data shapes agree.

## Milestone 3 — Week 3 (Nov 23–29): Catalog integration and release readiness

- [x] Integrate catalog with Vin’s checkout customization data and Vincent’s queue/location requirements.
- [x] Verify unavailable items cannot be added/checked out and modifier options/prices shown to the customer match the server contract.
- [x] Review deployed catalog behavior on mobile-sized screens and fix the highest-impact layout/accessibility issues.
- [x] Verify seed and migration instructions from a clean database and record how to refresh demo data safely.
- [x] Confirm the deployed demo has all three seeded venues and menu items/modifiers, and both demo identities can use them.
- [x] Review the final demo flow and resolve catalog defects before release.
- [x] Own Supabase project setup and release configuration: apply committed migrations, enable/verify RLS, run the repeatable seed, and set demo identity UUIDs.
- [x] Own Render deployment for both API Web Service and frontend Static Site; configure build/start commands, `VITE_API_URL`, CORS origins, health check/SPA fallback, and Supabase secrets in Render environment settings.
- [x] Verify the deployed API connects to the intended Supabase project, the frontend reaches the API, and the complete demo works from the published URL. Record URLs and safe redeploy/seed steps in the README without committing credentials.
- [x] Add operator controls to persist location open/closed status and sort order-ready open locations first in the location list.
- [x] Fix tester account re-entry so a returning tester can resume an existing student profile by name.
- [ ] Run the latest `supabase/seed.sql` against the deployed Supabase project and verify all 14 additional public retail listings plus the 115 sourced menu entries for The Coop, SAMBAZON, and Union Street Market. Those three venues should be order-ready; other directory-only venues may still show “Menu coming soon.” Hours remain informational, not live status. The seed is already in `main`; run it now against the project.
- [ ] Apply the demo-account seed update and verify all three one-click sign-ins (Student, Student 2, Operator) on Render; confirm Student 2 has its own profile/balance.
- [ ] After latest `main` is deployed and the seed/migrations are applied, verify new and returning tester sign-in, place a student order, select the same location as Operator, and advance it through the KDS.

**Acceptance:** deployed catalog, filters, modifiers, and inventory state agree with checkout and remain correct after refresh; Jacob owns the deployed Supabase/Render configuration and records the operational handoff.

**Handoff (Milestone 3):**
- **Infrastructure Blueprint (`render.yaml`):** Infrastructure-as-code configuration defining both the Python FastAPI Web Service (`huskybite-api`) and Vite Static Site (`huskybite-frontend`), automatic secret generation, SPA rewrites, and environment variable bindings.
- **Database & Migration Runbook (`README.md`):** Complete clean-install sequence (`initial_schema.sql` -> `seed.sql` -> `checkout.sql`), documented idempotent demo reset query, and detailed Render manual setup guide. The expanded public-menu seed is already merged to `main`; apply it to the deployed project as a final-day task.
- **Cross-Slice Catalog Integration:**
  - Catalog prices, modifier groups, and options match Vin's server-authoritative checkout calculation (`checkout_service.py` & `checkout_rules.py`).
  - Gated availability properly triggers `ITEM_UNAVAILABLE` across catalog modal, cart, API, and database row locks.
- **Mobile & Accessibility Enhancements:**
  - Mobile role-switch banner wrapping and compact header HuskyBucks balance indicator.
  - Full modal dialog accessibility (`role="dialog"`, `aria-modal="true"`, `aria-labelledby`, accessible close buttons, and `Escape` key listeners) on `CustomizationModal` and `CartDrawer`.
- **Quality & Verification:**
  - Full backend test suite passing (55/55 tests in pytest).
  - Frontend production build passing with 0 errors and 0 lint warnings.

**Final-day status (Dec 8, 2026; latest fetched main: `b2b66b6`):** The 55-test/build result above is the previous recorded verification. The Dec 1 location-status and tester-resume commits added behavior and tests after that snapshot, so re-run the suite/build before calling the current main verified. Repository changes are merged; the open tasks above are applying the newest seed and verifying the newest deployment.
