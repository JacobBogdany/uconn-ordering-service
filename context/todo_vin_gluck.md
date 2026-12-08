# Vin Gluck — Checkout and Slice 2

Own balance display, customization, cart, server-side pricing, and simulated checkout. Coordinate schema and response contracts with Jacob and Vincent.

## Milestone 1 — Week 1 (Nov 10–15): Checkout rules and shared types

- [x] Audit existing customization/cart/checkout UI and note which pieces can be reused; reconcile UI types with the proposed database/API model.
- [x] Use the locked first-demo payment rule: accept HuskyBucks only. Keep Flex Passes and Points out of checkout until redemption rules are explicitly approved; never infer a conversion.
- [x] Define selection validation rules for required groups, max selections, unavailable modifiers, notes, and price calculation.
- [x] Align profile/balance and order request/response types with the Supabase schema; use `/api/users/me/balance` rather than arbitrary user IDs once identity is available.
- [x] Use the logged-in demo student identity for balance and checkout; remove any hardcoded user IDs from requests and coordinate the session type with Vincent.
- [x] Specify a development demo identity strategy that does not treat a client-supplied ID as authorization.

**Acceptance:** checkout inputs, price rules, and response shape follow the master contract; first-demo payment behavior is HuskyBucks-only, with no pass/points conversion.

**Handoff (Milestone 1):** see [checkout_contract.md](checkout_contract.md) for the audit, rules, request/response shapes, error codes, and identity strategy. Rules live in `backend/app/services/checkout_rules.py` (authoritative, unit-tested) and `frontend/src/features/checkout/rules.ts` (UI mirror). `GET /api/users/me/balance` is implemented and session-scoped; it needs Supabase plus Jacob's seeded profile to return data. Known limitation: the frontend still runs checkout through the mock adapter until `POST /api/orders` lands in Milestone 2.

## Milestone 2 — Week 2 (Nov 16–22): Persisted checkout vertical slice

- [x] Implement balance lookup through the backend.
- [x] Implement server-authoritative price calculation from current menu and modifier rows; never accept client totals/prices.
- [x] Implement atomic checkout: verify item availability and selections, check funds, debit simulated balance, create order and item snapshots in one transaction.
- [x] Generate collision-safe pickup codes and return order confirmation, remaining simulated balance, and item snapshots.
- [x] Connect customization modal, cart quantity controls, payment choice (only agreed methods), loading/errors, and confirmation to the API.
- [x] Coordinate new order response and status read expectations with Vincent’s tracking/KDS work.

**Acceptance:** valid checkout persists a correctly priced order once; insufficient funds, invalid modifiers, or stale availability leave balance and orders unchanged; repeated submission does not double charge.

**Handoff (Milestone 2):**
- **Migration:** `supabase/migrations/20261117120000_checkout.sql` adds `orders.idempotency_key` (unique per user), `order_items.line_no`, `pickup_counters`, and the service-role-only function `place_order`. Jacob must apply it to the Supabase project after the initial migration and seed.
- **API:** `POST /api/orders` (`routes/checkout.py`, `services/checkout_service.py`) needs an `Idempotency-Key` header; CORS now allows it. `GET /api/users/me/balance` is unchanged.
- **Frontend:** cart/checkout calls the API (balance from `/users/me/balance`, receipt from the response); the mock checkout is used only on a `503`.
- **Tests:** `pytest backend/tests` (19 new route tests with a fake client). `backend/tests/verify_checkout_sql.py` runs the migration on a throwaway Postgres: atomic debit, replay, stale price/availability, insufficient funds, concurrent codes, overdraw race.
- **For Vincent:** `GET /api/orders/{id}` now returns lines in order and snapshots written by checkout (`price_delta` is a number). Persisted orders are fetched by the tracking page, not stored in local mock state.
- **Not yet verified:** against Jacob's live Supabase project (needs the migration applied and `DEMO_*` ids set), and in the browser end to end.

## Milestone 3 — Week 3 (Nov 23–29): Checkout integration and edge cases

- [x] Integrate checkout with Jacob’s live catalog/modifier response and Vincent’s order lifecycle endpoints. (Quote and checkout read the same catalog tables the catalog routes serve; the receipt shape is shared with `GET /api/orders/{id}`.)
- [x] Verify that cart display and server total agree for combinations, quantities, and notes; handle changed/unavailable menu items gracefully. (`POST /api/orders/quote`; the cart shows the server's total, flags bad lines and offers one-click removal.)
- [x] Confirm balance remains nonnegative and order snapshots preserve the purchased item/options if catalog data later changes. (Verified against a real Postgres in `verify_checkout_sql.py`.)
- [x] Support any agreed cancellation/refund behavior only if time permits and implement it transactionally; otherwise document it as out of scope. (Documented as out of scope; see checkout_contract.md section 7.)
- [ ] Final-day live checkout walkthrough on Jacob’s deployed app: quote a customized cart, compare quote with receipt, verify unavailable-item recovery, top up demo funds, and report mobile/error-state defects. Jacob owns any deployment/configuration changes.

**Acceptance:** deployed customer flow can browse, customize, pay with the agreed simulated method, receive one pickup code, and enter tracking with accurate receipt details.

**Handoff (Milestone 3):**
- **New endpoint:** `POST /api/orders/quote` (`routes/checkout.py`, `services/checkout_service.quote_order`, `checkout_rules.quote_order`). Read-only, student session, same body as `POST /api/orders` minus the idempotency header. No migration needed.
- **Frontend:** `DemoContext` quotes the cart on every change and exposes `cartQuote`, `cartQuoteLoading`, `cartPriceNotices` and `removeUnavailableLines`; `CartDrawer` shows per-line problems, price-change notices and a disabled Place Order until the cart is clean. Mock mode (API `503`) keeps the local estimate.
- **Tests:** `pytest backend/tests` now has 63 tests (8 new quote tests, including quote total == charged total for mixed lines/quantities/notes). `verify_checkout_sql.py` adds snapshot-immutability and nonnegative-balance checks.
- **Out of scope:** cancellation/refunds for persisted orders (documented in the contract).
- **For Jacob (deployment):** the quote endpoint adds no migration or environment variable. The later demo top-up feature does require `supabase/migrations/20261201140000_demo_deposits.sql`, which is listed in the README setup sequence.
- **Walkthrough still to do on the deployed app (mobile width):** (1) add a customized latte and muffin, then compare quote and receipt totals; (2) mark the muffin unavailable while it is in the cart and confirm checkout stays blocked until removal; (3) place one order and confirm one pickup code and matching tracking receipt; (4) verify the demo top-up and student/operator histories after their database changes are deployed.

**Final-day status (Dec 8, 2026; latest fetched main: `b2b66b6`):** Vin’s Milestone 3 quote, stale-cart handling, atomic checkout, and immutable receipt work is complete in the repository. The remaining owner task is the deployed walkthrough above. Do not mark it complete based only on local code or unit/SQL test documentation.

