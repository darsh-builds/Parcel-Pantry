"""Check the bundled files against expected_counts.json without a Databricks workspace."""

import csv
import json
import sys
from collections import Counter
from datetime import datetime
from decimal import Decimal
from pathlib import Path

DATA = Path(__file__).resolve().parents[1] / "dataset"
KEYS = {
    "customers": "customer_id",
    "delivery_agents": "agent_id",
    "locations": "location_id",
    "menu_items": "item_id",
    "restaurants": "restaurant_id",
}


def check(label, actual, expected):
    if actual != expected:
        raise ValueError(f"{label} expected {expected}, found {actual}")


def read_dimensions(counts):
    dimensions = {}
    for name, key in KEYS.items():
        path = DATA / "dimensions" / f"dim_{name}.csv"
        rows = {}
        with path.open(encoding="utf-8", newline="") as source:
            for row in csv.DictReader(source):
                row_id = row[key].strip()
                if not row_id or row_id in rows:
                    raise ValueError(f"{path.name} has a blank or duplicate {key} {row_id!r}")
                rows[row_id] = row
        dimensions[name] = rows
    check("Dimension counts", {k: len(v) for k, v in dimensions.items()}, counts)
    return dimensions


def validate_order(order, path, dimensions, seen):
    order_id = order["order_id"].strip()
    if not order_id or order_id in seen:
        raise ValueError(f"blank or duplicate order_id {order_id!r}")
    seen.add(order_id)
    timestamp = datetime.strptime(order["timestamp"], "%Y-%m-%dT%H:%M:%SZ")
    check("Monthly file", path.name, timestamp.strftime("orders_%Y_%m.json"))

    for table, field in (
        ("customers", "customer_id"),
        ("delivery_agents", "agent_id"),
        ("locations", "delivery_location_id"),
        ("restaurants", "restaurant_id"),
    ):
        if order[field] not in dimensions[table]:
            raise ValueError(f"unknown {field} {order[field]!r}")
    if not order["items_ordered"]:
        raise ValueError("empty items_ordered")
    for item in order["items_ordered"]:
        menu = dimensions["menu_items"].get(item["item_id"])
        if menu is None:
            raise ValueError(f"unknown item_id {item['item_id']!r}")
        check(item["item_id"], menu["restaurant_id"], order["restaurant_id"])
        if item["quantity"] <= 0:
            raise ValueError("nonpositive quantity")


def read_orders(folder, dimensions, seen):
    for path in sorted((DATA / folder).glob("*.json")):
        with path.open(encoding="utf-8") as source:
            for number, line in enumerate(source, 1):
                try:
                    order = json.loads(line, parse_float=Decimal)
                    validate_order(order, path, dimensions, seen)
                except (KeyError, ValueError, TypeError, AttributeError) as exc:
                    raise ValueError(f"{path.name} line {number} - {exc}") from exc
                yield order


def summarize(orders):
    totals = Counter(pending_placed_value=0)
    statuses = Counter()
    payments = Counter()
    for order in orders:
        amount = order["total_amount"]
        status = order["order_status"]
        statuses[status] += 1
        payments[order["payment_method"]] += 1
        totals["order_count"] += 1
        totals["line_item_count"] += len(order["items_ordered"])
        totals["sum_total_amount"] += amount
        totals["sum_tip"] += order["tip"]
        if status == "delivered":
            totals["delivered_order_value"] += amount
        elif status == "cancelled":
            totals["cancelled_placed_value"] += amount
        elif status in ("preparing", "en route"):
            totals["pending_placed_value"] += amount
        else:
            raise ValueError(f"Unexpected status {status!r} for {order['order_id']}")
    return {**totals, "status_counts": dict(statuses), "payment_counts": dict(payments)}


def main():
    with (DATA / "expected_counts.json").open(encoding="utf-8") as source:
        expected = json.load(source, parse_float=Decimal)
    dimensions = read_dimensions(expected["dimension_counts"])
    seen = set()
    baseline = list(read_orders("orders", dimensions, seen))
    january = list(read_orders("refresh_only", dimensions, seen))
    combined = baseline + january
    months = Counter(o["timestamp"][:7] for o in combined)
    check("Monthly counts", dict(months), expected["orders_by_month"])

    print("Sample check       Orders    Lines    Placed (INR)    Delivered (INR)")
    for name, orders in (
        ("initial", baseline),
        ("refresh_only", january),
        ("after_refresh", combined),
    ):
        metrics = summarize(orders)
        check(f"{name} metrics", metrics.keys(), expected[name].keys())
        for key, value in metrics.items():
            check(f"{name}.{key}", value, expected[name][key])
        print(
            f"{name:16} {metrics['order_count']:8,} {metrics['line_item_count']:8,}"
            f" {metrics['sum_total_amount']:15,.2f} {metrics['delivered_order_value']:18,.2f}"
        )

    # A raw order-to-item join repeats the full bill once for every line.
    per_line = sum(o["total_amount"] * len(o["items_ordered"]) for o in combined)
    per_order = sum(o["total_amount"] for o in combined)
    print(
        f"\nSumming each bill per line would give INR {per_line:,.2f}"
        f" ({(per_line - per_order) / per_order:.2%} too high)."
    )
    print("PASS - sample counts, keys and amounts agree with the reference data.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, csv.Error, KeyError, TypeError, ValueError) as error:
        sys.exit(f"FAIL - {error}")
