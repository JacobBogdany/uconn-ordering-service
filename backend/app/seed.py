"""Idempotent database seeder for HuskyBite catalog and demo identities.

Owner: Jacob Bogdany (Catalog and Slice 1).

Populates:
  - Demo public profiles (two Students & one Operator; auth.users are created by the SQL seed).
  - 3 illustrative ordering locations and public retail directory listings.
  - Representative demo menus and a dated snapshot of verified public items
    for The Coop, SAMBAZON, and Union Street Market.
  - Relational modifier groups and modifier options adhering to check constraints.

Safe to re-run multiple times on empty or populated databases.
"""

from __future__ import annotations

import json
import logging
from pathlib import Path
from typing import Any
import uuid

from app.config import get_settings
from app.database import get_supabase_client

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger("huskybite.seed")

# Deterministic UUID constants
DEMO_STUDENT_ID = "00000000-0000-4000-8000-000000000001"
DEMO_SECOND_STUDENT_ID = "00000000-0000-4000-8000-000000000003"
DEMO_OPERATOR_ID = "00000000-0000-4000-8000-000000000002"

LOC_BEANERY_ID = "10000000-0000-4000-8000-000000000001"
LOC_BOOKWORMS_ID = "10000000-0000-4000-8000-000000000002"
LOC_PUTNAM_ID = "10000000-0000-4000-8000-000000000003"
LOC_SAMBAZON_ID = "eec62073-f311-5828-b712-469a59089c53"
LOC_COOP_ID = "c9b44fb2-0bf3-508c-ad82-ba47124e8d30"
LOC_UNION_STREET_MARKET_ID = "73755edf-f89b-5673-9941-b3e777ebe497"

LOCATIONS_DATA = [
    {
        "id": LOC_BEANERY_ID,
        "slug": "beanery",
        "name": "The Beanery",
        "building": "Benton Center",
        "hours_text": "7:30 AM – 4:00 PM",
        "is_open": True,
    },
    {
        "id": LOC_BOOKWORMS_ID,
        "slug": "bookworms",
        "name": "Bookworms Cafe",
        "building": "Homer Babbidge Library",
        "hours_text": "8:00 AM – 8:00 PM",
        "is_open": True,
    },
    {
        "id": LOC_PUTNAM_ID,
        "slug": "putnam",
        "name": "Putnam Grab-and-Go",
        "building": "Putnam Dining Hall",
        "hours_text": "7:00 AM – 2:00 PM",
        "is_open": False,
    },
]


def load_retail_locations() -> list[dict[str, Any]]:
    """Load the public UConn retail snapshot as non-orderable directory entries."""
    snapshot_path = Path(__file__).resolve().parents[1] / "data" / "uconn_retail_locations.json"
    snapshot = json.loads(snapshot_path.read_text(encoding="utf-8"))
    existing_slugs = {row["slug"] for row in LOCATIONS_DATA}
    result = []
    for source in snapshot["locations"]:
        slug = source["slug"]
        # Keep the existing demo identities, names, menus, and stable IDs.
        if slug in existing_slugs:
            continue
        result.append(
            {
                "id": str(uuid.uuid5(uuid.NAMESPACE_URL, f"huskybite-uconn-retail:{slug}")),
                "slug": slug,
                "name": source["name"],
                "building": source["building"],
                "hours_text": source["hours_text"],
                # Public hours are term-dependent and not real-time status.
                "is_open": False,
            }
        )
    return result


RETAIL_LOCATIONS_DATA = load_retail_locations()

MENU_ITEMS_DATA = [
    # --- The Beanery (5 items) ---
    {
        "id": "20000000-0000-4000-8000-000000000101",
        "location_id": LOC_BEANERY_ID,
        "name": "Iced Vanilla Latte",
        "description": "Espresso with cold milk and sweet Madagascar vanilla syrup.",
        "category": "Beverages",
        "base_price": 4.75,
        "dietary_tags": ["vegetarian", "gluten-free"],
        "is_available": True,
    },
    {
        "id": "20000000-0000-4000-8000-000000000102",
        "location_id": LOC_BEANERY_ID,
        "name": "Cold Brew Coffee",
        "description": "Smooth, slow-steeped cold brew served over ice.",
        "category": "Beverages",
        "base_price": 3.75,
        "dietary_tags": ["vegan", "gluten-free", "dairy-free"],
        "is_available": True,
    },
    {
        "id": "20000000-0000-4000-8000-000000000103",
        "location_id": LOC_BEANERY_ID,
        "name": "Drip Coffee",
        "description": "Fresh-brewed house blend, served hot.",
        "category": "Beverages",
        "base_price": 2.50,
        "dietary_tags": ["vegan", "gluten-free", "dairy-free"],
        "is_available": True,
    },
    {
        "id": "20000000-0000-4000-8000-000000000104",
        "location_id": LOC_BEANERY_ID,
        "name": "Asiago Bagel Sandwich",
        "description": "Toasted asiago bagel with egg, cheddar, and your choice of protein.",
        "category": "Sandwiches",
        "base_price": 5.50,
        "dietary_tags": ["vegetarian"],
        "is_available": True,
    },
    {
        "id": "20000000-0000-4000-8000-000000000105",
        "location_id": LOC_BEANERY_ID,
        "name": "Blueberry Muffin",
        "description": "Freshly baked, bursting with wild blueberries.",
        "category": "Bakery",
        "base_price": 2.75,
        "dietary_tags": ["vegetarian"],
        "is_available": True,
    },
    # --- Bookworms Cafe (5 items) ---
    {
        "id": "20000000-0000-4000-8000-000000000201",
        "location_id": LOC_BOOKWORMS_ID,
        "name": "Turkey Avocado Wrap",
        "description": "Sliced turkey, creamy avocado, romaine lettuce and tomato in a whole-wheat wrap.",
        "category": "Sandwiches",
        "base_price": 7.25,
        "dietary_tags": ["dairy-free"],
        "is_available": True,
    },
    {
        "id": "20000000-0000-4000-8000-000000000202",
        "location_id": LOC_BOOKWORMS_ID,
        "name": "Hummus & Veggie Plate",
        "description": "House-made hummus with sliced cucumber, carrots, and pita chips.",
        "category": "Snacks",
        "base_price": 4.50,
        "dietary_tags": ["vegan", "dairy-free", "halal"],
        "is_available": True,
    },
    {
        "id": "20000000-0000-4000-8000-000000000203",
        "location_id": LOC_BOOKWORMS_ID,
        "name": "Matcha Latte",
        "description": "Ceremonial grade matcha whisked with steamed milk.",
        "category": "Beverages",
        "base_price": 5.00,
        "dietary_tags": ["vegetarian", "gluten-free"],
        "is_available": True,
    },
    {
        "id": "20000000-0000-4000-8000-000000000204",
        "location_id": LOC_BOOKWORMS_ID,
        "name": "Dark Chocolate Almond Kind Bar",
        "description": "Almond & dark chocolate flavored snack bar.",
        "category": "Snacks",
        "base_price": 2.25,
        "dietary_tags": ["vegan", "gluten-free"],
        "is_available": True,
    },
    {
        "id": "20000000-0000-4000-8000-000000000205",
        "location_id": LOC_BOOKWORMS_ID,
        "name": "Iced Spiced Chai Latte",
        "description": "Black tea infused with cardamom, cinnamon, clove, ginger, and honey.",
        "category": "Beverages",
        "base_price": 4.95,
        "dietary_tags": ["vegetarian", "gluten-free"],
        "is_available": True,
    },
    # --- Putnam Grab-and-Go (4 items) ---
    {
        "id": "20000000-0000-4000-8000-000000000301",
        "location_id": LOC_PUTNAM_ID,
        "name": "Overnight Oats with Chia",
        "description": "Creamy oats with chia seeds, banana, and honey.",
        "category": "Grab-and-Go",
        "base_price": 3.50,
        "dietary_tags": ["vegetarian", "gluten-free"],
        "is_available": True,
    },
    {
        "id": "20000000-0000-4000-8000-000000000302",
        "location_id": LOC_PUTNAM_ID,
        "name": "Greek Yogurt Berry Parfait",
        "description": "Layered greek yogurt with house granola and mixed berry compote.",
        "category": "Grab-and-Go",
        "base_price": 4.00,
        "dietary_tags": ["vegetarian", "gluten-free"],
        "is_available": True,
    },
    {
        "id": "20000000-0000-4000-8000-000000000303",
        "location_id": LOC_PUTNAM_ID,
        "name": "Fresh Seasonal Fruit Cup",
        "description": "Seasonal mixed fruit, freshly cut daily.",
        "category": "Grab-and-Go",
        "base_price": 2.75,
        "dietary_tags": ["vegan", "gluten-free", "dairy-free", "halal"],
        "is_available": True,
    },
    {
        "id": "20000000-0000-4000-8000-000000000304",
        "location_id": LOC_PUTNAM_ID,
        "name": "Protein Bistro Box",
        "description": "Hard-boiled egg, sharp cheddar cheese slices, apple slices, and peanut butter.",
        "category": "Grab-and-Go",
        "base_price": 5.25,
        "dietary_tags": ["vegetarian", "gluten-free"],
        "is_available": True,
    },
    # Public UConn menu snapshot (prices/items are subject to change; source
    # pages are linked in backend/data/uconn_retail_locations.json).
    # --- The Coop ---
    {"id": "20000000-0000-4000-8000-000000000401", "location_id": LOC_COOP_ID, "name": "Flex Meal Chicken Tenders & Fries", "description": "Chicken tenders with fries; listed as a Flex Meal on UConn's menu.", "category": "Combos", "base_price": 7.00, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000402", "location_id": LOC_COOP_ID, "name": "BBQ Chicken Wrap & Fries", "description": "BBQ crispy chicken wrap served with fries.", "category": "Combos", "base_price": 10.50, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000403", "location_id": LOC_COOP_ID, "name": "Small Chicken Tenders & Fries", "description": "Small chicken tender portion with fries.", "category": "Combos", "base_price": 8.50, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000404", "location_id": LOC_COOP_ID, "name": "Buffalo Crispy Chicken Wrap", "description": "Crispy chicken wrap with buffalo sauce.", "category": "Wraps", "base_price": 9.50, "dietary_tags": [], "is_available": True},
    # --- SAMBAZON (regular bowl prices; sizes represented as distinct SKUs) ---
    {"id": "20000000-0000-4000-8000-000000000411", "location_id": LOC_SAMBAZON_ID, "name": "Huskies Açaí Bowl (Regular)", "description": "SAMBAZON açaí topped with granola, banana, blueberries, and coconut.", "category": "Açaí Bowls", "base_price": 13.50, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000412", "location_id": LOC_SAMBAZON_ID, "name": "Berry Açaí Bowl (Small)", "description": "SAMBAZON açaí topped with granola, banana, strawberries, and blueberries.", "category": "Açaí Bowls", "base_price": 10.00, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000413", "location_id": LOC_SAMBAZON_ID, "name": "Berry Açaí Bowl (Regular)", "description": "SAMBAZON açaí topped with granola, banana, strawberries, and blueberries.", "category": "Açaí Bowls", "base_price": 13.00, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000414", "location_id": LOC_SAMBAZON_ID, "name": "Protein Açaí Bowl (Small)", "description": "Açaí and peanut butter topped with granola, banana, almonds, cashews, cacao nibs, and coconut.", "category": "Açaí Bowls", "base_price": 11.50, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000415", "location_id": LOC_SAMBAZON_ID, "name": "Coconut Mango Açaí Bowl (Regular)", "description": "SAMBAZON açaí topped with granola, banana, mango, and coconut.", "category": "Açaí Bowls", "base_price": 11.00, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000416", "location_id": LOC_SAMBAZON_ID, "name": "Create Your Own Açaí Bowl (Small)", "description": "Açaí with granola and banana; additional toppings cost extra in person.", "category": "Açaí Bowls", "base_price": 7.00, "dietary_tags": [], "is_available": True},
    # --- Union Street Market (representative items from published menu) ---
    {"id": "20000000-0000-4000-8000-000000000421", "location_id": LOC_UNION_STREET_MARKET_ID, "name": "Chicken Burrito", "description": "Tostada Grill chicken burrito.", "category": "Tostada Grill", "base_price": 8.55, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000422", "location_id": LOC_UNION_STREET_MARKET_ID, "name": "Veggie Bean Burrito", "description": "Tostada Grill veggie bean burrito.", "category": "Tostada Grill", "base_price": 8.75, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000423", "location_id": LOC_UNION_STREET_MARKET_ID, "name": "Chicken Taco Salad", "description": "Tostada Grill chicken taco salad.", "category": "Tostada Grill", "base_price": 9.75, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000424", "location_id": LOC_UNION_STREET_MARKET_ID, "name": "Build Your Own Salad", "description": "Good Earth salad; custom toppings change the final ingredients and price in person.", "category": "Good Earth", "base_price": 6.75, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000425", "location_id": LOC_UNION_STREET_MARKET_ID, "name": "Cheese Pizza", "description": "Pompeii Oven cheese pizza.", "category": "Pompeii Oven", "base_price": 3.75, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000426", "location_id": LOC_UNION_STREET_MARKET_ID, "name": "Chicken Parm Sub", "description": "Pompeii Oven chicken parmesan sub.", "category": "Pompeii Oven", "base_price": 7.75, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000427", "location_id": LOC_UNION_STREET_MARKET_ID, "name": "Small White Mac & Cheese", "description": "Small serving of white mac and cheese.", "category": "Soups & Sides", "base_price": 6.25, "dietary_tags": [], "is_available": True},
    {"id": "20000000-0000-4000-8000-000000000428", "location_id": LOC_UNION_STREET_MARKET_ID, "name": "Garden Side Salad", "description": "Market Express garden side salad.", "category": "Market Express", "base_price": 4.00, "dietary_tags": [], "is_available": True},
]

# Complete item/price snapshot from the public UConn menus referenced in the
# retail catalog JSON. IDs are deterministic so rerunning the seed is safe.
PUBLIC_MENU_LOCATION_IDS = {
    "the-coop": LOC_COOP_ID,
    "sambazon-acai": LOC_SAMBAZON_ID,
    "union-street-market": LOC_UNION_STREET_MARKET_ID,
}
LEGACY_PUBLIC_MENU_IDS = {
    (LOC_COOP_ID, "Flex Meal Chicken Tenders & Fries"): "20000000-0000-4000-8000-000000000401",
    (LOC_COOP_ID, "BBQ Chicken Wrap & Fries"): "20000000-0000-4000-8000-000000000402",
    (LOC_COOP_ID, "Small Chicken Tenders & Fries"): "20000000-0000-4000-8000-000000000403",
    (LOC_COOP_ID, "Buffalo Crispy Chicken Wrap"): "20000000-0000-4000-8000-000000000404",
    (LOC_SAMBAZON_ID, "Huskies Açaí Bowl (Regular)"): "20000000-0000-4000-8000-000000000411",
    (LOC_SAMBAZON_ID, "Berry Açaí Bowl (Small)"): "20000000-0000-4000-8000-000000000412",
    (LOC_SAMBAZON_ID, "Berry Açaí Bowl (Regular)"): "20000000-0000-4000-8000-000000000413",
    (LOC_SAMBAZON_ID, "Protein Açaí Bowl (Small)"): "20000000-0000-4000-8000-000000000414",
    (LOC_SAMBAZON_ID, "Coconut Mango Açaí Bowl (Regular)"): "20000000-0000-4000-8000-000000000415",
    (LOC_SAMBAZON_ID, "Create Your Own Açaí Bowl (Small)"): "20000000-0000-4000-8000-000000000416",
    (LOC_UNION_STREET_MARKET_ID, "Chicken Burrito"): "20000000-0000-4000-8000-000000000421",
    (LOC_UNION_STREET_MARKET_ID, "Veggie Bean Burrito"): "20000000-0000-4000-8000-000000000422",
    (LOC_UNION_STREET_MARKET_ID, "Chicken Taco Salad"): "20000000-0000-4000-8000-000000000423",
    (LOC_UNION_STREET_MARKET_ID, "Build Your Own Salad"): "20000000-0000-4000-8000-000000000424",
    (LOC_UNION_STREET_MARKET_ID, "Cheese Pizza"): "20000000-0000-4000-8000-000000000425",
    (LOC_UNION_STREET_MARKET_ID, "Chicken Parm Sub"): "20000000-0000-4000-8000-000000000426",
    (LOC_UNION_STREET_MARKET_ID, "Small White Mac & Cheese"): "20000000-0000-4000-8000-000000000427",
    (LOC_UNION_STREET_MARKET_ID, "Garden Side Salad"): "20000000-0000-4000-8000-000000000428",
}

public_menu_path = Path(__file__).resolve().parents[1] / "data" / "uconn_demo_menus.json"
public_menu_snapshot = json.loads(public_menu_path.read_text(encoding="utf-8"))
existing_menu_keys = {(item["location_id"], item["name"]) for item in MENU_ITEMS_DATA}
for slug, menu_rows in public_menu_snapshot["menus"].items():
    location_id = PUBLIC_MENU_LOCATION_IDS[slug]
    for index, row in enumerate(menu_rows, start=1):
        if isinstance(row, dict):
            name = row["name"]
            category = row["category"]
            price = row["price"]
            description = row.get("description", "")
            dietary_tags = row.get("dietary_tags", [])
        else:  # Backward compatibility with the original tuple snapshot.
            name, category, price = row[:3]
            description = row[3] if len(row) > 3 else ""
            dietary_tags = row[4] if len(row) > 4 else []
        key = (location_id, name)
        if key in existing_menu_keys:
            for existing in MENU_ITEMS_DATA:
                if (existing["location_id"], existing["name"]) == key:
                    existing["description"] = description
                    existing["dietary_tags"] = dietary_tags
                    break
            continue
        MENU_ITEMS_DATA.append({
            "id": LEGACY_PUBLIC_MENU_IDS.get(
                key,
                str(uuid.uuid5(uuid.NAMESPACE_URL, f"huskybite-public-menu:{slug}:{name}")),
            ),
            "location_id": location_id,
            "name": name,
            "description": description,
            "category": category,
            "base_price": price,
            "dietary_tags": dietary_tags,
            "is_available": True,
        })
        existing_menu_keys.add(key)

MODIFIER_GROUPS_DATA = [
    # Item: Iced Vanilla Latte (item-101)
    {
        "id": "30000000-0000-4000-8000-000000000101",
        "menu_item_id": "20000000-0000-4000-8000-000000000101",
        "name": "Size",
        "is_required": True,
        "min_select": 1,
        "max_select": 1,
        "sort_order": 1,
    },
    {
        "id": "30000000-0000-4000-8000-000000000102",
        "menu_item_id": "20000000-0000-4000-8000-000000000101",
        "name": "Milk Alternative",
        "is_required": False,
        "min_select": 0,
        "max_select": 1,
        "sort_order": 2,
    },
    {
        "id": "30000000-0000-4000-8000-000000000103",
        "menu_item_id": "20000000-0000-4000-8000-000000000101",
        "name": "Add-ons",
        "is_required": False,
        "min_select": 0,
        "max_select": 3,
        "sort_order": 3,
    },
    # Item: Cold Brew (item-102)
    {
        "id": "30000000-0000-4000-8000-000000000104",
        "menu_item_id": "20000000-0000-4000-8000-000000000102",
        "name": "Size",
        "is_required": True,
        "min_select": 1,
        "max_select": 1,
        "sort_order": 1,
    },
    # Item: Drip Coffee (item-103)
    {
        "id": "30000000-0000-4000-8000-000000000105",
        "menu_item_id": "20000000-0000-4000-8000-000000000103",
        "name": "Size",
        "is_required": True,
        "min_select": 1,
        "max_select": 1,
        "sort_order": 1,
    },
    # Item: Asiago Bagel Sandwich (item-104)
    {
        "id": "30000000-0000-4000-8000-000000000106",
        "menu_item_id": "20000000-0000-4000-8000-000000000104",
        "name": "Bagel",
        "is_required": True,
        "min_select": 1,
        "max_select": 1,
        "sort_order": 1,
    },
    {
        "id": "30000000-0000-4000-8000-000000000107",
        "menu_item_id": "20000000-0000-4000-8000-000000000104",
        "name": "Protein",
        "is_required": False,
        "min_select": 0,
        "max_select": 1,
        "sort_order": 2,
    },
    {
        "id": "30000000-0000-4000-8000-000000000108",
        "menu_item_id": "20000000-0000-4000-8000-000000000104",
        "name": "Toast",
        "is_required": False,
        "min_select": 0,
        "max_select": 1,
        "sort_order": 3,
    },
    # Item: Turkey Avocado Wrap (item-201)
    {
        "id": "30000000-0000-4000-8000-000000000201",
        "menu_item_id": "20000000-0000-4000-8000-000000000201",
        "name": "Wrap",
        "is_required": True,
        "min_select": 1,
        "max_select": 1,
        "sort_order": 1,
    },
    # Item: Matcha Latte (item-203)
    {
        "id": "30000000-0000-4000-8000-000000000202",
        "menu_item_id": "20000000-0000-4000-8000-000000000203",
        "name": "Milk",
        "is_required": True,
        "min_select": 1,
        "max_select": 1,
        "sort_order": 1,
    },
    {
        "id": "30000000-0000-4000-8000-000000000203",
        "menu_item_id": "20000000-0000-4000-8000-000000000203",
        "name": "Sweetness",
        "is_required": False,
        "min_select": 0,
        "max_select": 1,
        "sort_order": 2,
    },
    # Item: Iced Chai Latte (item-205)
    {
        "id": "30000000-0000-4000-8000-000000000204",
        "menu_item_id": "20000000-0000-4000-8000-000000000205",
        "name": "Milk Choice",
        "is_required": True,
        "min_select": 1,
        "max_select": 1,
        "sort_order": 1,
    },
]

MODIFIER_OPTIONS_DATA = [
    # Item-101 Size
    {"id": "40000000-0000-4000-8000-000000000101", "group_id": "30000000-0000-4000-8000-000000000101", "name": "Medium (16oz)", "price_delta": 0.00, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000102", "group_id": "30000000-0000-4000-8000-000000000101", "name": "Large (20oz)", "price_delta": 0.75, "is_available": True, "sort_order": 2},
    # Item-101 Milk
    {"id": "40000000-0000-4000-8000-000000000103", "group_id": "30000000-0000-4000-8000-000000000102", "name": "Whole Milk", "price_delta": 0.00, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000104", "group_id": "30000000-0000-4000-8000-000000000102", "name": "Oat Milk", "price_delta": 0.80, "is_available": True, "sort_order": 2},
    {"id": "40000000-0000-4000-8000-000000000105", "group_id": "30000000-0000-4000-8000-000000000102", "name": "Almond Milk", "price_delta": 0.80, "is_available": True, "sort_order": 3},
    # Item-101 Add-ons
    {"id": "40000000-0000-4000-8000-000000000106", "group_id": "30000000-0000-4000-8000-000000000103", "name": "Extra Espresso Shot", "price_delta": 1.00, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000107", "group_id": "30000000-0000-4000-8000-000000000103", "name": "Vanilla Syrup", "price_delta": 0.50, "is_available": True, "sort_order": 2},
    {"id": "40000000-0000-4000-8000-000000000108", "group_id": "30000000-0000-4000-8000-000000000103", "name": "Caramel Drizzle", "price_delta": 0.50, "is_available": True, "sort_order": 3},
    # Item-102 Size
    {"id": "40000000-0000-4000-8000-000000000109", "group_id": "30000000-0000-4000-8000-000000000104", "name": "Medium (16oz)", "price_delta": 0.00, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000110", "group_id": "30000000-0000-4000-8000-000000000104", "name": "Large (20oz)", "price_delta": 0.60, "is_available": True, "sort_order": 2},
    # Item-103 Size
    {"id": "40000000-0000-4000-8000-000000000111", "group_id": "30000000-0000-4000-8000-000000000105", "name": "Small (12oz)", "price_delta": 0.00, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000112", "group_id": "30000000-0000-4000-8000-000000000105", "name": "Medium (16oz)", "price_delta": 0.60, "is_available": True, "sort_order": 2},
    {"id": "40000000-0000-4000-8000-000000000113", "group_id": "30000000-0000-4000-8000-000000000105", "name": "Large (20oz)", "price_delta": 1.10, "is_available": True, "sort_order": 3},
    # Item-104 Bagel
    {"id": "40000000-0000-4000-8000-000000000114", "group_id": "30000000-0000-4000-8000-000000000106", "name": "Asiago", "price_delta": 0.00, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000115", "group_id": "30000000-0000-4000-8000-000000000106", "name": "Everything", "price_delta": 0.00, "is_available": True, "sort_order": 2},
    {"id": "40000000-0000-4000-8000-000000000116", "group_id": "30000000-0000-4000-8000-000000000106", "name": "Plain", "price_delta": 0.00, "is_available": True, "sort_order": 3},
    # Item-104 Protein
    {"id": "40000000-0000-4000-8000-000000000117", "group_id": "30000000-0000-4000-8000-000000000107", "name": "Bacon", "price_delta": 1.25, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000118", "group_id": "30000000-0000-4000-8000-000000000107", "name": "Sausage", "price_delta": 1.25, "is_available": True, "sort_order": 2},
    {"id": "40000000-0000-4000-8000-000000000119", "group_id": "30000000-0000-4000-8000-000000000107", "name": "No Protein", "price_delta": 0.00, "is_available": True, "sort_order": 3},
    # Item-104 Toast
    {"id": "40000000-0000-4000-8000-000000000120", "group_id": "30000000-0000-4000-8000-000000000108", "name": "Toasted", "price_delta": 0.00, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000121", "group_id": "30000000-0000-4000-8000-000000000108", "name": "Not Toasted", "price_delta": 0.00, "is_available": True, "sort_order": 2},
    # Item-201 Wrap
    {"id": "40000000-0000-4000-8000-000000000201", "group_id": "30000000-0000-4000-8000-000000000201", "name": "Whole Wheat", "price_delta": 0.00, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000202", "group_id": "30000000-0000-4000-8000-000000000201", "name": "Spinach", "price_delta": 0.00, "is_available": True, "sort_order": 2},
    {"id": "40000000-0000-4000-8000-000000000203", "group_id": "30000000-0000-4000-8000-000000000201", "name": "Plain Flour", "price_delta": 0.00, "is_available": True, "sort_order": 3},
    # Item-203 Milk
    {"id": "40000000-0000-4000-8000-000000000204", "group_id": "30000000-0000-4000-8000-000000000202", "name": "Whole Milk", "price_delta": 0.00, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000205", "group_id": "30000000-0000-4000-8000-000000000202", "name": "Oat Milk", "price_delta": 0.75, "is_available": True, "sort_order": 2},
    {"id": "40000000-0000-4000-8000-000000000206", "group_id": "30000000-0000-4000-8000-000000000202", "name": "Almond Milk", "price_delta": 0.75, "is_available": True, "sort_order": 3},
    # Item-203 Sweetness
    {"id": "40000000-0000-4000-8000-000000000207", "group_id": "30000000-0000-4000-8000-000000000203", "name": "Unsweetened", "price_delta": 0.00, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000208", "group_id": "30000000-0000-4000-8000-000000000203", "name": "Lightly Sweet", "price_delta": 0.00, "is_available": True, "sort_order": 2},
    {"id": "40000000-0000-4000-8000-000000000209", "group_id": "30000000-0000-4000-8000-000000000203", "name": "Sweet", "price_delta": 0.00, "is_available": True, "sort_order": 3},
    # Item-205 Milk Choice
    {"id": "40000000-0000-4000-8000-000000000210", "group_id": "30000000-0000-4000-8000-000000000204", "name": "Whole Milk", "price_delta": 0.00, "is_available": True, "sort_order": 1},
    {"id": "40000000-0000-4000-8000-000000000211", "group_id": "30000000-0000-4000-8000-000000000204", "name": "Oat Milk", "price_delta": 0.80, "is_available": True, "sort_order": 2},
    {"id": "40000000-0000-4000-8000-000000000212", "group_id": "30000000-0000-4000-8000-000000000204", "name": "Almond Milk", "price_delta": 0.80, "is_available": True, "sort_order": 3},
]


def _add_public_menu_customizations() -> None:
    """Attach sensible demo modifier choices to the curated public menus."""
    templates = {
        "drink": ("Milk", [("Whole milk", 0), ("Oat milk", .75), ("Almond milk", .75)]),
        "coffee": ("Additions", [("Black", 0), ("Cream", 0), ("Milk", 0), ("Sugar", 0), ("Extra espresso shot", 1)]),
        "bowl": ("Toppings", [("Banana", 0), ("Strawberries", .5), ("Blueberries", .5), ("Granola", 0), ("Coconut", .5), ("Honey", .5)]),
        "salad": ("Add-ons", [("No dressing", 0), ("Ranch dressing", 0), ("Balsamic dressing", 0), ("Add chicken", 2), ("Add avocado", 1.5)]),
        "burrito": ("Extras", [("No salsa", 0), ("No cheese", 0), ("Extra cheese", .75), ("Add sour cream", .5), ("Add guacamole", 1)]),
        "pizza": ("Toppings", [("Extra cheese", .75), ("Mushrooms", .75), ("Peppers", .75), ("Onions", .75), ("Pepperoni", 1)]),
        "sandwich": ("Extras", [("No cheese", 0), ("No sauce", 0), ("Extra cheese", .75), ("Add bacon", 1.25), ("Add avocado", 1)]),
        "wrap": ("Extras", [("No lettuce", 0), ("No tomato", 0), ("No sauce", 0), ("Extra sauce", .5), ("Add cheese", .75)]),
        "soup": ("Preparation", [("Regular", 0), ("Extra crackers", .25)]),
        "bakery": ("Preparation", [("Warmed", 0), ("Not warmed", 0)]),
    }
    for item in MENU_ITEMS_DATA:
        slug = next((key for key, loc_id in PUBLIC_MENU_LOCATION_IDS.items() if loc_id == item["location_id"]), None)
        if not slug:
            continue
        text = f"{item['category']} {item['name']}".lower()
        if slug == "sambazon-acai": kind = "bowl"
        elif slug == "the-coop": kind = "wrap" if "wrap" in text else None
        elif "market cafe" in item["category"].lower():
            kind = "coffee" if any(w in text for w in ("coffee", "tea", "chai", "matcha", "espresso")) else "sandwich" if "sandwich" in text else "bakery" if "bakery" in item["category"].lower() else None
        elif "salad" in text: kind = "salad"
        elif any(w in text for w in ("burrito", "taco", "tostada")): kind = "burrito"
        elif "pizza" in text: kind = "pizza"
        elif any(w in text for w in ("wrap", "sub", "sandwich", "grinder")): kind = "wrap" if "wrap" in text else "sandwich"
        elif any(w in text for w in ("soup", "mac & cheese")): kind = "soup"
        elif "bakery" in item["category"].lower(): kind = "bakery"
        else: kind = None
        if not kind:
            continue
        group_name, choices = templates[kind]
        item_id = item["id"]
        group_id = str(uuid.uuid5(uuid.NAMESPACE_URL, f"huskybite-menu-customization:{item_id}:{group_name}"))
        MODIFIER_GROUPS_DATA.append({"id": group_id, "menu_item_id": item_id, "name": group_name, "is_required": False, "min_select": 0, "max_select": 5 if kind in {"bowl", "salad", "burrito", "pizza", "sandwich", "wrap"} else 1, "sort_order": 1})
        for index, (name, price) in enumerate(choices, 1):
            MODIFIER_OPTIONS_DATA.append({"id": str(uuid.uuid5(uuid.NAMESPACE_URL, f"huskybite-menu-customization:{item_id}:{group_name}:{name}")), "group_id": group_id, "name": name, "price_delta": price, "is_available": True, "sort_order": index})


_add_public_menu_customizations()


def seed_database() -> dict[str, int]:
    """Execute the idempotent seed against Supabase."""
    client = get_supabase_client()
    if not client:
        raise RuntimeError(
            "Supabase client is not configured. Set SUPABASE_URL and "
            "SUPABASE_SERVICE_ROLE_KEY to seed the database."
        )

    logger.info("Seeding profiles...")
    profiles = [
        {
            "id": DEMO_STUDENT_ID,
            "display_name": "Demo Student",
            "email": "demo.student@uconn.edu",
            "role": "student",
            "huskybucks_balance": 50.00,
            "flex_passes": 10,
            "dining_points": 120,
        },
        {
            "id": DEMO_SECOND_STUDENT_ID,
            "display_name": "Demo Student 2",
            "email": "demo.student2@uconn.edu",
            "role": "student",
            "huskybucks_balance": 30.00,
            "flex_passes": 5,
            "dining_points": 80,
        },
        {
            "id": DEMO_OPERATOR_ID,
            "display_name": "Demo Operator",
            "email": "demo.operator@uconn.edu",
            "role": "staff",
            "huskybucks_balance": 50.00,
            "flex_passes": 10,
            "dining_points": 120,
        },
    ]
    client.table("profiles").upsert(profiles, on_conflict="id").execute()

    logger.info("Seeding %d locations...", len(LOCATIONS_DATA))
    client.table("locations").upsert(LOCATIONS_DATA, on_conflict="slug").execute()

    # Import public listings without changing the demo venues or overwriting
    # manually curated open status on locations already in the database.
    retail_slugs = [row["slug"] for row in RETAIL_LOCATIONS_DATA]
    existing_retail = client.table("locations").select("slug").in_("slug", retail_slugs).execute().data or []
    existing_retail_slugs = {row["slug"] for row in existing_retail}
    new_retail = [row for row in RETAIL_LOCATIONS_DATA if row["slug"] not in existing_retail_slugs]
    if new_retail:
        client.table("locations").insert(new_retail).execute()
    logger.info("Added %d public retail directory listings", len(new_retail))

    logger.info("Seeding %d menu items...", len(MENU_ITEMS_DATA))
    client.table("menu_items").upsert(MENU_ITEMS_DATA, on_conflict="id").execute()

    logger.info("Seeding %d modifier groups...", len(MODIFIER_GROUPS_DATA))
    client.table("modifier_groups").upsert(MODIFIER_GROUPS_DATA, on_conflict="id").execute()

    logger.info("Seeding %d modifier options...", len(MODIFIER_OPTIONS_DATA))
    client.table("modifier_options").upsert(MODIFIER_OPTIONS_DATA, on_conflict="id").execute()

    counts = {
        "profiles": len(profiles),
        "locations": len(LOCATIONS_DATA) + len(RETAIL_LOCATIONS_DATA),
        "menu_items": len(MENU_ITEMS_DATA),
        "modifier_groups": len(MODIFIER_GROUPS_DATA),
        "modifier_options": len(MODIFIER_OPTIONS_DATA),
    }
    logger.info("Seeding complete: %s", counts)
    return counts


if __name__ == "__main__":
    settings = get_settings()
    logger.info("Running HuskyBite seed script against: %s", settings.supabase_url or "unconfigured")
    try:
        seed_database()
    except Exception as exc:
        logger.error("Seeding failed: %s", exc)
        raise
