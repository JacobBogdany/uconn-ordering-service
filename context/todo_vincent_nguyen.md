# Vincent Nguyen — Architecture and Slice 3

Own the runtime foundation, order status/tracking, KDS, and API integration. Jacob owns Supabase and Render deployment; coordinate release requirements and handoff with him and Vin.

## Milestone 1 — Week 1 (Nov 10–15): Foundation and contract

- [x] Audit existing React mock flow and identify which pages/components are reusable; report gaps and duplicate mock-data sources.
- [x] Create the FastAPI backend skeleton, health route, local run instructions, CORS for local Vite, and Render-ready start command.
- [x] Establish shared backend settings and a lazy Supabase client through environment variables; never expose the service key in frontend code.
- [x] Lock the shared order/status/payment contract, UUID conventions, API errors, and initial migration ownership in the master plan and Supabase migration. Initial checkout accepts HuskyBucks only; Vincent owns the core migration and Jacob owns catalog seed data.
- [x] Set up backend folder boundaries for catalog, checkout, and queue routes plus shared models/services.
- [x] Add a clear demo entry screen with **Log in as Student** and **Log in as Operator** buttons; connect each choice to a distinct signed session/view (operator maps to backend `staff`). Keep the demo token short-lived and server-signed, and include this acceptance criterion in AI implementation prompts.
- [x] Document a runnable frontend + backend baseline and handoff instructions.

**Acceptance:** implementation and contract are documented. Fresh-clone runtime needs installed dependencies and a generated demo secret; live Supabase connectivity needs the project credentials and seeded auth-user IDs. No credentials are committed.

## Milestone 2 — Week 2 (Nov 16–22): Order lifecycle and student tracking

- [x] Implement `GET /api/orders/{order_id}` with student-owner/operator authorization and line-item snapshot response.
- [x] Implement validated status transitions and `PATCH /api/orders/{order_id}/status`; set lifecycle timestamps server-side and use a status compare-and-update to catch concurrent actions.
- [x] Implement operator active queue query by location with item details and elapsed time.
- [x] Connect the existing student tracking page to the API and poll every five seconds with loading/error states.
- [x] Connect KDS columns/actions for received, prepping, and ready orders; completed orders leave the active queue.
- [x] Bind the existing demo role choice to the backend-recognized signed student/operator session. Order routes require that bearer token; operator maps to `staff` and request bodies cannot choose a user ID or role.
- [x] Integrate the routes with Vin’s persisted checkout and Jacob’s catalog IDs. Checkout submits the catalog UUIDs and modifier-option UUIDs returned by Jacob’s menu API; Vin’s checkout service prices against the catalog tables and persists the order/item snapshots; Vincent’s detail and queue routes return those snapshots in the frontend `Order` shape.

**Acceptance:** cross-slice API and UI implementation is in place. Live persisted end-to-end acceptance still requires Jacob’s migrations/seed to be applied to Supabase and the deployed API/frontend to use that project; record that external verification under Milestone 3.

## Milestone 3 — Week 3 (Nov 23–29): Integration and Render release

- [x] Integrate the student and staff API/UI flow with Vin’s checkout and Jacob’s catalog; resolve the shared order snapshot and demo-session contracts in the repository.
- [x] Align persisted `GET /api/orders/{id}` with the checkout response contract (order snapshot without balance); derive the displayed ready estimate from `created_at` plus `estimated_prep_minutes`, and keep mock-only cancellation from appearing on persisted orders.
- [x] Provide Jacob the API build/start command, required environment-variable names, CORS requirements, and health-check path in the README; help resolve API-side deployment issues if they arise.
- [x] Add the second preset student identity, tester registration, location-scoped operator queue, per-student order history, and operator order history with date/location filters.
- [x] Add fixed demo balance top-ups through the trusted API and migration; keep top-ups simulated and in the student Settings panel.
- [ ] On the final workday, validate order tracking, queue polling, and status transitions against Jacob’s deployed API/Supabase environment; record any defects with reproduction steps.
- [ ] Complete the deployed student/operator walkthrough with Vin and Jacob and hand off API limitations/run instructions; do not take ownership of Render or Supabase configuration.

**Acceptance:** Vincent’s API build/start and configuration handoff are documented, and the cross-slice implementation is in `main`. Live persisted verification remains open until the latest Supabase seed/migrations and Render app pass the final walkthrough.

**Final-day status (Dec 8, 2026; latest fetched main: `b2b66b6`):** Code contributions are merged. Jacob also added tester-account resume behavior on Dec 1. Keep the two deployed verification items above open until someone completes them against the live app.
