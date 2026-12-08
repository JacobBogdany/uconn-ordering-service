"""Order detail, operator queue, and lifecycle endpoints."""

from datetime import date, datetime, time, timedelta, timezone
from typing import Any
from zoneinfo import ZoneInfo

from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel, ConfigDict

from app.database import get_supabase_client
from app.security.authorization import require_demo_identity, require_operator, require_student

router = APIRouter(tags=["orders"])
ACTIVE = ("RECEIVED", "PREPPING", "READY")
NEXT = {"RECEIVED": "PREPPING", "PREPPING": "READY", "READY": "COMPLETED"}
TIME_COLUMN = {"PREPPING": "prepping_at", "READY": "ready_at", "COMPLETED": "completed_at"}
UCONN_TIMEZONE = ZoneInfo("America/New_York")


class OrderStatusUpdate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    status: str


def _client():
    client = get_supabase_client()
    if client is None:
        raise HTTPException(503, "Supabase is not configured.")
    return client


def _format_order_detail(
    row: dict[str, Any],
    location_name: str,
    raw_items: list[dict[str, Any]],
) -> dict[str, Any]:
    items = []
    for item in raw_items:
        unit = float(item["unit_price"])
        items.append({
            "id": str(item["id"]), "menu_item_id": str(item["menu_item_id"]) if item.get("menu_item_id") else None,
            "item_name": item["item_name"], "quantity": int(item["quantity"]), "unit_price": unit,
            "line_total": round(unit * int(item["quantity"]), 2), "selected_options": item.get("selected_options") or [],
            "notes": item.get("notes"),
        })
    return {
        "order_id": str(row["id"]), "pickup_code": row["pickup_code"], "status": row["status"],
        "location_id": str(row["location_id"]), "location_name": location_name,
        "total_amount": float(row["total_amount"]), "payment_method": row["payment_method"],
        "estimated_prep_minutes": int(row.get("estimated_prep_minutes", 10)),
        "created_at": row["created_at"], "items": items,
    }


def _order_detail(client, row: dict[str, Any]) -> dict[str, Any]:
    location_result = client.table("locations").select("id,name").eq("id", row["location_id"]).limit(1).execute()
    locations = location_result.data or []
    if not locations:
        raise HTTPException(404, "Order location not found.")
    items_result = client.table("order_items").select("*").eq("order_id", row["id"]).order("line_no").execute()
    return _format_order_detail(row, locations[0]["name"], items_result.data or [])


@router.get("/orders/queue")
def get_queue(
    location_id: str | None = Query(default=None, min_length=1),
    identity: dict[str, Any] = Depends(require_operator),
):
    client = _client()
    query = client.table("orders").select("*").in_("status", list(ACTIVE))
    if location_id:
        query = query.eq("location_id", location_id)
    result = query.order("created_at").execute()
    rows = result.data or []
    if not rows:
        return {"location_id": location_id, "received": [], "prepping": [], "ready": []}

    order_ids = [str(row["id"]) for row in rows]
    location_ids = list({str(row["location_id"]) for row in rows})
    profile_ids = list({str(row["user_id"]) for row in rows})

    locations_data = client.table("locations").select("id,name").in_("id", location_ids).execute().data or []
    location_names = {str(loc["id"]): loc["name"] for loc in locations_data}

    items_data = (
        client.table("order_items")
        .select("*")
        .in_("order_id", order_ids)
        .order("line_no")
        .execute()
        .data
        or []
    )
    items_by_order: dict[str, list[dict[str, Any]]] = {}
    for item in items_data:
        items_by_order.setdefault(str(item["order_id"]), []).append(item)

    profiles = client.table("profiles").select("id,display_name").in_("id", profile_ids).execute().data or []
    names = {str(p["id"]): p["display_name"] for p in profiles}

    groups = {"RECEIVED": [], "PREPPING": [], "READY": []}
    now = datetime.now(timezone.utc)
    for row in rows:
        oid = str(row["id"])
        loc_name = location_names.get(str(row["location_id"]))
        if not loc_name:
            raise HTTPException(404, "Order location not found.")
        detail = _format_order_detail(row, loc_name, items_by_order.get(oid, []))
        created = datetime.fromisoformat(row["created_at"].replace("Z", "+00:00"))
        groups[row["status"]].append({
            **detail, "customer_name": names.get(str(row["user_id"]), "Student"),
            "time_elapsed_minutes": max(0, int((now - created).total_seconds() // 60)),
        })
    return {"location_id": location_id, "received": groups["RECEIVED"],
            "prepping": groups["PREPPING"], "ready": groups["READY"]}


@router.get("/orders/mine")
def get_my_orders(identity: dict[str, Any] = Depends(require_student)):
    """Return the signed-in student's own order history, newest first."""
    client = _client()
    rows = (client.table("orders").select("*")
            .eq("user_id", identity["sub"])
            .order("created_at", desc=True).execute().data or [])
    if not rows:
        return []

    order_ids = [row["id"] for row in rows]
    location_ids = list({row["location_id"] for row in rows})
    locations = client.table("locations").select("id,name").in_("id", location_ids).execute().data or []
    location_names = {str(row["id"]): row["name"] for row in locations}
    items = (client.table("order_items").select("*")
             .in_("order_id", order_ids).order("line_no").execute().data or [])
    items_by_order: dict[str, list[dict[str, Any]]] = {}
    for item in items:
        items_by_order.setdefault(str(item["order_id"]), []).append(item)

    result = []
    for row in rows:
        location_name = location_names.get(str(row["location_id"]))
        if not location_name:
            raise HTTPException(404, "Order location not found.")
        result.append({
            **_format_order_detail(row, location_name, items_by_order.get(str(row["id"]), [])),
            "customer_name": identity.get("display_name"),
        })
    return result


@router.get("/orders/history")
def get_operator_order_history(
    date_from: date | None = Query(default=None),
    date_to: date | None = Query(default=None),
    location_id: str | None = Query(default=None, min_length=1),
    identity: dict[str, Any] = Depends(require_operator),
):
    """Return completed and active order records for operator reporting."""
    if date_from and date_to and date_from > date_to:
        raise HTTPException(422, "date_from must be on or before date_to.")
    client = _client()
    query = client.table("orders").select("*")
    if location_id:
        query = query.eq("location_id", location_id)
    if date_from:
        start = datetime.combine(date_from, time.min, UCONN_TIMEZONE).astimezone(timezone.utc)
        query = query.gte("created_at", start.isoformat())
    if date_to:
        end = datetime.combine(date_to + timedelta(days=1), time.min, UCONN_TIMEZONE).astimezone(timezone.utc)
        query = query.lt("created_at", end.isoformat())
    rows = query.order("created_at", desc=True).execute().data or []
    if not rows:
        return []

    order_ids = [row["id"] for row in rows]
    location_ids = list({row["location_id"] for row in rows})
    profile_ids = list({row["user_id"] for row in rows})
    locations = client.table("locations").select("id,name").in_("id", location_ids).execute().data or []
    location_names = {str(row["id"]): row["name"] for row in locations}
    profiles = client.table("profiles").select("id,display_name").in_("id", profile_ids).execute().data or []
    customer_names = {str(row["id"]): row["display_name"] for row in profiles}
    items = (client.table("order_items").select("*")
             .in_("order_id", order_ids).order("line_no").execute().data or [])
    items_by_order: dict[str, list[dict[str, Any]]] = {}
    for item in items:
        items_by_order.setdefault(str(item["order_id"]), []).append(item)

    result = []
    for row in rows:
        location_name = location_names.get(str(row["location_id"]))
        if not location_name:
            raise HTTPException(404, "Order location not found.")
        result.append({
            **_format_order_detail(row, location_name, items_by_order.get(str(row["id"]), [])),
            "customer_name": customer_names.get(str(row["user_id"]), "Student"),
        })
    return result


@router.get("/orders/{order_id}")
def get_order(order_id: str, identity: dict[str, Any] = Depends(require_demo_identity)):
    client = _client()
    result = client.table("orders").select("*").eq("id", order_id).limit(1).execute()
    rows = result.data or []
    if not rows:
        raise HTTPException(404, "Order not found.")
    row = rows[0]
    if identity["role"] != "staff" and row["user_id"] != identity["sub"]:
        raise HTTPException(404, "Order not found.")
    detail = _order_detail(client, row)
    profile = client.table("profiles").select("display_name").eq("id", row["user_id"]).limit(1).execute().data or []
    detail["customer_name"] = profile[0]["display_name"] if profile else "Student"
    return detail


@router.patch("/orders/{order_id}/status")
def update_order_status(order_id: str, payload: OrderStatusUpdate, identity: dict[str, Any] = Depends(require_operator)):
    next_status = payload.status
    if next_status == "CANCELLED":
        client = _client()
        result = client.rpc("cancel_received_order", {"p_order_id": order_id}).execute()
        data = result.data or {}
        if not data.get("ok"):
            if data.get("reason") == "NOT_FOUND":
                raise HTTPException(404, "Order not found.")
            raise HTTPException(409, "Only pending orders can be cancelled. Refresh the queue.")
        return {"order_id": order_id, "status": "CANCELLED", "refunded_amount": data.get("refunded_amount", 0)}
    if next_status not in TIME_COLUMN:
        raise HTTPException(422, "Status must be PREPPING, READY, COMPLETED, or CANCELLED.")
    client = _client()
    result = client.table("orders").select("id,location_id,status").eq("id", order_id).limit(1).execute()
    rows = result.data or []
    if not rows:
        raise HTTPException(404, "Order not found.")
    row = rows[0]
    if NEXT.get(row["status"]) != next_status:
        raise HTTPException(409, f"Invalid transition from {row['status']} to {next_status}.")
    updates = {"status": next_status, TIME_COLUMN[next_status]: datetime.now(timezone.utc).isoformat()}
    updated = (client.table("orders").update(updates).eq("id", order_id)
               .eq("status", row["status"]).select("id").execute().data or [])
    if not updated:
        raise HTTPException(409, "Order changed while processing; refresh the queue.")
    return {"order_id": order_id, "status": next_status, TIME_COLUMN[next_status]: updates[TIME_COLUMN[next_status]]}
