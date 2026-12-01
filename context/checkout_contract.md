# Checkout Contract — Slice 2 (Vin Gluck)

Milestone 1 output: audit of the existing checkout UI, the selection/pricing rules, the balance and order request/response types, and the demo identity strategy. Read it with [master.md](master.md). The server rules are authoritative; the frontend copy is for UI feedback and the mock adapter only.

| Concern | Backend (authoritative) | Frontend mirror |
|---|---|---|
| Rules + pricing | `backend/app/services/checkout_rules.py` | `frontend/src/features/checkout/rules.ts` |
| Request/response models | `backend/app/checkout_schemas.py` | `frontend/src/types/index.ts` (checkout section) |
| Tests | `backend/tests/test_checkout_rules.py`, `test_balance_route.py` | — |

## 1. Audit of the existing UI

| Piece | Verdict | What changed |
|---|---|---|
| `CustomizationModal` | **Reused** layout and controls | It now selects by option id and uses the shared validator, so min/max and required rules match the server. Unavailable options are disabled, an optional single-choice group can be cleared, notes are limited to 200 characters, quantity is capped at 20, and a rejected add-to-cart shows an error. |
| `CartDrawer` | **Reused** item list and quantity controls | Removed the Flex Pass and Points tabs, which converted money to points. Removed the 6.35% tax, which the master contract doesn't include. Removed the pickup-location dropdown, which let Beanery items be picked up at Bookworms; the pickup location is now the cart's location. It shows server-shaped errors and blocks a second submit while one is in progress. |
| `DemoContext.placeOrder` | **Rewritten** to follow the contract | It builds a `CreateOrderRequest` (ids only, no prices), re-prices from the current catalog with the shared rules, accepts HuskyBucks only, checks funds, then debits. Fixed a StrictMode bug that could refund a cancelled order twice. |
| `MOCK_USER` (`user-uconn-01`) | **Removed** | The user id and display name now come from the signed demo session. Mock balances are keyed by the session's `user_id`. |
| Cart line merge | **Kept, made stable** | `line_id` = item + sorted option ids + normalized notes. |
| UI types | **Reconciled** | `OrderItem` now matches `order_items`: `item_name`, `line_total`, and `selected_options` as snapshot objects instead of strings. `CartItem` carries `location_id` and snapshots. `UserSession` is replaced by `BalanceResponse`. The KDS and tracking pages only needed small display changes. local order history is stored under a per-student `_v3` key; the former global key is ignored so stale orders cannot appear for another demo identity. |
| Legacy `customization_groups` | **Isolated** behind `modifierGroupsForItem()` | This adapter turns the mock's name-based groups into schema-shaped `ModifierGroup`s with deterministic ids. Delete it when Jacob's menu API returns `modifier_groups` with UUIDs. |

## 2. Selection and pricing rules

Both sides check in this order and stop at the first error.

1. **Payment:** `payment_method` must be `HUSKYBUCKS`. `FLEX_PASS` and `POINTS` return `PAYMENT_METHOD_UNAVAILABLE`. Passes and points are never converted to or from money.
2. **Location:** it must exist (`NOT_FOUND`) and have `is_open = true` (`ITEM_UNAVAILABLE`). One order has exactly one location, and every line must belong to it (`VALIDATION_ERROR`). The cart enforces the same rule.
3. **Item:** it must exist (`NOT_FOUND`) and have `is_available = true` (`ITEM_UNAVAILABLE`).
4. **Quantity:** an integer from 1 to 20 per line, with 1 to 20 lines per order (request validation).
5. **Modifiers**, for each line:
   - The same option id can't appear twice (`VALIDATION_ERROR`).
   - Every option id must belong to one of that item's groups (`VALIDATION_ERROR`).
   - Every chosen option must have `is_available = true` (`ITEM_UNAVAILABLE`).
   - For each group, the number chosen must be between **effective min** and `max_select` (`VALIDATION_ERROR`). Effective min = `max(min_select, is_required ? 1 : 0)`.
6. **Notes:** whitespace is trimmed and collapsed, a blank note becomes `null`, and the limit is **200 characters** (`VALIDATION_ERROR`).
7. **Price:**
   - `unit_price = base_price + Σ selected price_delta`, rounded to cents (half-up). It must be ≥ 0.
   - `line_total = unit_price × quantity`.
   - `total_amount = Σ line_total`.
   - **No tax, fees, or tips.** The backend uses `Decimal` and the frontend uses integer cents.
8. **Funds:** `huskybucks_balance ≥ total_amount`, otherwise `INSUFFICIENT_BALANCE`. In Milestone 2 this check must run inside the transaction, using a row lock or a conditional `update ... where huskybucks_balance >= total`.

The snapshot stored in `order_items.selected_options` is ordered by group `sort_order`, then option `sort_order`:
`[{"option_id": "...", "group_name": "Size", "name": "Large (20oz)", "price_delta": "0.75"}]`

## 3. Request and response shapes

All routes are under `/api` and use snake_case. Money is a JSON number in dollars (e.g. `17.35`).

### `GET /api/users/me/balance` (implemented; needs Supabase + seeded profile)

```json
{ "user_id": "uuid", "display_name": "Demo Student", "huskybucks_balance": 50.0, "flex_passes": 10, "dining_points": 120 }
```

The route reads only the profile matching the session's `sub` and ignores any `?user_id=`. Flex passes and points are informational only.

| Status | When |
|---|---|
| 401 | No session or an invalid session |
| 403 | Operator session |
| 404 | No profile for the identity (run the seed) |
| 503 | Supabase isn't configured (the frontend then uses mock balances) |

### `POST /api/users/me/demo-deposit` (demo-only HuskyBucks top-up)

Requires a student session. The request accepts only a fixed preset amount (`10`, `25`, or `50` dollars); identity comes from the signed session. It returns the updated `BalanceResponse`. This represents simulated demo funds, not a payment. With Supabase configured, the API calls the service-role-only `deposit_demo_huskybucks` function from `supabase/migrations/20261201140000_demo_deposits.sql`, which increments the balance atomically. Jacob must apply this migration before deployed top-ups can persist. An unconfigured backend may use the frontend's per-student mock balance; a missing migration returns an error instead of silently pretending a persistent top-up succeeded.

### `POST /api/orders` (implemented in Milestone 2; needs Supabase, the checkout migration, and the seed)

Headers: `Authorization: Bearer <demo session>` and **`Idempotency-Key: <8–100 chars of A–Z a–z 0–9 - _>`** (required; the frontend sends a new UUID per checkout attempt and reuses it when the same cart is retried).

Request (`extra` fields are forbidden, so a body containing `user_id`, `unit_price`, or `total_amount` gets a 422):

```json
{
  "location_id": "uuid",
  "payment_method": "HUSKYBUCKS",
  "items": [
    { "menu_item_id": "uuid", "quantity": 2, "selected_option_ids": ["uuid", "uuid"], "notes": "extra ice" }
  ]
}
```

### `GET /api/orders/mine` (order history)

Requires a student session. Returns that session's persisted orders newest first, including completed orders, with the same receipt fields as order detail. The server derives `user_id` from the signed bearer token; operators and other students cannot use this route to read the account's history. No new database migration is needed: it queries `orders.user_id` and the existing `orders_user_created_idx` index, then joins locations and receipt snapshots from `order_items`.

When Supabase is unconfigured (503), the UI uses local demo history partitioned by the signed-in student's id. Local mock history is not shared between demo accounts.

### `GET /api/orders/history` (operator history)

Requires an operator session. Returns all order statuses, newest first, with customer display names and receipt snapshots. Optional `date_from` and `date_to` filters are inclusive UConn local calendar dates (`America/New_York`); optional `location_id` narrows the result to one venue. `date_from` after `date_to` returns 422. Uses existing order/profile/location/item tables and requires no schema change.

Response `201` (or `200` when the idempotency key already produced an order: the original receipt is returned and nothing is charged again):

```json
{
  "order_id": "uuid", "pickup_code": "B-104", "status": "RECEIVED",
  "location_id": "uuid", "location_name": "The Beanery",
  "payment_method": "HUSKYBUCKS", "total_amount": 17.35, "estimated_prep_minutes": 10,
  "created_at": "2026-11-17T15:04:05Z",
  "items": [
    { "id": "uuid", "menu_item_id": "uuid", "item_name": "Iced Vanilla Latte", "quantity": 2,
      "unit_price": 7.30, "line_total": 14.60,
      "selected_options": [{ "option_id": "uuid", "group_name": "Size", "name": "Large (20oz)", "price_delta": 0.75 }],
      "notes": "extra ice" }
  ],
  "balance": { "payment_method": "HUSKYBUCKS", "amount_charged": 17.35, "huskybucks_balance": 32.65 }
}
```

### Errors

The body is `{"detail": {"code": "...", "message": "...", "field": "items[0].selected_option_ids"}}`. `field` is optional.

| Code | HTTP status |
|---|---|
| `VALIDATION_ERROR` | 422 |
| `PAYMENT_METHOD_UNAVAILABLE` | 422 |
| `NOT_FOUND` | 404 |
| `ITEM_UNAVAILABLE` | 409 |
| `INSUFFICIENT_BALANCE` | 409 |

Other statuses: `401` no/invalid session, `403` operator session, `503` Supabase not configured (the frontend then uses its mock checkout) or an unexpected database failure (details are logged, never returned). A missing or malformed `Idempotency-Key` is `VALIDATION_ERROR` with `field: "Idempotency-Key"`.

Pydantic shape errors keep FastAPI's default 422 list format.

## 4. Demo identity strategy

- **Who is checking out** is decided only by a server-signed, short-lived bearer token from `POST /api/demo/login` or `POST /api/demo/register`. `require_student` (in `security/authorization.py`) verifies the token, requires `role == "student"`, and returns the signed `sub` (a seeded demo student UUID or a server-created tester UUID).
- **Nothing the browser sends is trusted as identity or money.** Requests have no user-id field, and unknown fields are rejected. Query strings like `?user_id=` are ignored. Prices, totals, and balances are always recomputed or read on the server.
- **Operators can't check out or read balances** (403). Staff routes use `require_operator`.
- **Demo mode off** means every checkout route returns 401, because `require_demo_identity` rejects all sessions.
- **Frontend:** `demoAuth.user_id` and `display_name` come from the login response and are used only for display and for keying mock balances. They are never sent as authorization. The token is sent as `Authorization: Bearer` once the API calls are wired up in Milestone 2.

## 5. Coordination and open items

- **Jacob:**
  - The menu response should include `modifier_groups: ModifierGroup[]` (`id`, `name`, `is_required`, `min_select`, `max_select`, `sort_order`, `options[]` with `id`, `name`, `price_delta`, `is_available`, `sort_order`). The seed should satisfy the migration's checks: `is_required` implies `min_select ≥ 1`, and `min_select ≤ max_select`.
  - Once that ships, delete `modifierGroupsForItem()`.
- **Vincent:**
  - `GET /api/orders/{id}` should return the same order shape as the `POST /api/orders` response, minus `balance`.
  - Please confirm the `{"detail": {code, message, field}}` error body.
  - The tracking and KDS pages now read `item.item_name`, `item.line_total`, and `selected_options[].name`.
  - I added `require_student` next to `require_operator`.
- **Milestone 2 (done):** see section 6.

## 6. Persisted checkout (Milestone 2)

Flow for `POST /api/orders` (`routes/checkout.py` → `services/checkout_service.py` → `public.place_order` in `supabase/migrations/20261117120000_checkout.sql`):

1. `require_student` supplies the user id from the signed session. The body is validated (unknown fields → 422) and ids are canonicalised; a malformed location/item id is `NOT_FOUND`.
2. The API reads the **current** location, menu item, modifier group and option rows and runs `price_order`. Prices, availability, selection rules and payment method are all decided here; failures return before the database is touched.
3. `place_order(user, location, idempotency_key, lines)` runs as one transaction:
   - locks the student's profile row (`for update`), so one student's checkouts are serialised;
   - if `(user_id, idempotency_key)` already has an order, returns that receipt with `replayed: true` and charges nothing;
   - locks the location, items and chosen options (`for share`) and re-verifies open/available, option membership, per-group min/max and that `base_price + Σ price_delta` equals the API's price. A mismatch raises `STALE_CATALOG`; the API re-prices once and, if it still differs, returns `ITEM_UNAVAILABLE` ("menu changed, review your cart");
   - debits with `update … where huskybucks_balance >= total` (the table's `>= 0` check is the last backstop); not enough funds raises `INSUFFICIENT_BALANCE`;
   - takes the next pickup code from `pickup_counters` (per-location, never resets), formatted `#B-101` / `#BW-101` / `#P-101`, so the `(location_id, pickup_code)` constraint cannot collide;
   - inserts the order and `order_items`. `item_name` and `selected_options` are snapshotted **from the database rows**, not from the request, with option prices as JSON numbers.
   Any raise rolls back all of it: balance, counter, order and lines.
4. The function's receipt is the response, so `POST` and `GET /api/orders/{id}` share one shape (`GET` just omits `balance`; its lines are ordered by `line_no`).

Frontend: the cart sends only ids, quantities, option ids and notes. The key is reused while the cart is unchanged and replaced when it changes. After success the balance in the header comes from the response; a network failure keeps the cart and key so a retry is safe. A `503` (Supabase not configured) switches to the local mock checkout; any other error is shown in the cart drawer, and `ITEM_UNAVAILABLE`/`NOT_FOUND` also refreshes the menu.

Known limits: reusing a key with a different cart returns the original order (the UI never does this); the operator demo role has no per-location scope; cancellation/refund is still out of scope.

- **Out of scope:** Flex Pass and Points redemption, tax, and cancellation refunds through the API (the mock refunds HuskyBucks only).

## 7. Integration and edge cases (Milestone 3)

### `POST /api/orders/quote` (read-only price check)

Same body and `require_student` identity as `POST /api/orders`, but no `Idempotency-Key`. It uses the same catalog reads and the same per-line rules as checkout (`checkout_rules.quote_order` shares `resolve_selections`, `unit_price`, `normalize_notes` with `price_order`), so a quote and the charge cannot disagree. It charges, stores and locks nothing. Unlike checkout it does not stop at the first bad line.

```json
{
  "location_id": "10000000-0000-4000-8000-000000000001",
  "location_name": "The Beanery",
  "location_open": true,
  "lines": [
    { "index": 0, "menu_item_id": "...", "status": "OK", "message": null, "item_name": "Iced Vanilla Latte", "unit_price": 5.5, "line_total": 11.0 },
    { "index": 1, "menu_item_id": "...", "status": "UNAVAILABLE", "message": "Blueberry Muffin is currently unavailable.", "item_name": "Blueberry Muffin", "unit_price": null, "line_total": null }
  ],
  "total_amount": 11.0,
  "huskybucks_balance": 50.0,
  "sufficient_funds": true,
  "can_checkout": false
}
```

- `lines[i]` is cart line `i`. `status` is `OK`, `UNAVAILABLE` (item, option or closed-venue availability), `NOT_FOUND` (item removed, or a stale non-UUID mock id) or `INVALID` (selection rules or notes no longer satisfied, or item not sold at this location).
- `total_amount` sums the `OK` lines only. When every line is `OK`, it equals the `total_amount` checkout will charge.
- `can_checkout` is true only when every line is `OK`, the location is open and the balance covers the total (an exact balance is enough).
- Order-level errors keep the standard error body: `PAYMENT_METHOD_UNAVAILABLE` (422), unknown location or missing profile (`NOT_FOUND`, 404), `401`/`403` for session problems, `503` when Supabase is not configured (the frontend then keeps its local estimate and mock checkout).

### Cart behaviour

- The cart re-prices through the quote whenever its contents change (debounced, keyed by the request body so a price-only update never re-triggers it). The drawer total, the affordability check and the Place Order button come from the quote when it is available.
- A server price different from the cart's is adopted and shown on the line ("Price updated: now $X each (was $Y)").
- Lines that are no longer orderable are highlighted with the server's message, the order button is disabled, and "Remove unavailable items" clears them in one click.
- If checkout still returns `ITEM_UNAVAILABLE`, `NOT_FOUND` or `VALIDATION_ERROR` (the menu changed between quote and submit), the menu is refreshed and the cart is re-quoted, so the drawer shows which lines changed. `INSUFFICIENT_BALANCE` refreshes the balance.

### Receipts and balance guarantees

- `order_items.item_name`, `unit_price`, `quantity`, `notes` and `selected_options` are copied from database rows inside `place_order`; nothing references the live catalog afterwards. `menu_item_id` is `on delete set null`, so deleting a menu item keeps the receipt line. Verified on a real Postgres by `backend/tests/verify_checkout_sql.py`: after renaming and re-pricing an item and option, and then deleting the item, `order_snapshot()` returns the same lines and total.
- The balance cannot go negative: the debit is `update … where huskybucks_balance >= total`, the `>= 0` check is the backstop, and the verify script's overdraw race (four parallel orders on a one-order balance) ends with one success and a `0.00` balance.

### Cancellation and refunds

Out of scope for the persisted demo. The master plan allows omitting it, and there is no cancel endpoint, no `CANCELLED` transition in the staff status flow and no refund path in `place_order`. `CANCELLED` stays in the status enum for compatibility. The tracking page shows cancel only for mock-mode orders (those never touch the database).

### Not verified by me

The deployed Render/Supabase app (Jacob owns it) and the browser UI at mobile sizes were not exercised from my environment; see the Milestone 3 handoff in `todo_vin_gluck.md` for the walkthrough checklist.

