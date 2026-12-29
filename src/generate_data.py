import csv
import random
from datetime import date, timedelta
from pathlib import Path

rng = random.Random(42)
output = Path(__file__).resolve().parents[1] / "data" / "generated"
output.mkdir(parents=True, exist_ok=True)

production = []
deliveries = []
start = date(2026, 9, 1)

for day_number in range(90):
    day = start + timedelta(days=day_number)

    for facility in ("F01", "F02", "F03"):
        for line in ("L01", "L02"):
            for shift in ("DAY", "EVENING", "NIGHT"):
                volume = round(rng.uniform(60, 180), 2)

                production.append({
                    "event_id": f"P-{day}-{facility}-{line}-{shift}",
                    "production_date": str(day),
                    "facility_code": facility,
                    "line_code": line,
                    "shift_code": shift,
                    "product_code": rng.choice(
                        ["PULP", "TIMBER", "WOODCHIPS"]
                    ),
                    "production_m3": volume,
                    "energy_kwh": round(volume * rng.uniform(60, 100), 2),
                    "downtime_minutes": rng.randint(0, 60),
                    "planned_minutes": 480,
                })

        for number in range(4):
            volume = round(rng.uniform(20, 45), 2)

            deliveries.append({
                "delivery_id": f"D-{day}-{facility}-{number}",
                "facility_code": facility,
                "supplier_code": f"S{rng.randint(1, 15):02d}",
                "planned_date": str(day),
                "actual_date": str(
                    day + timedelta(days=rng.choice([0, 0, 0, 1, 2]))
                ),
                "timber_type": rng.choice(["PINE", "SPRUCE", "BIRCH"]),
                "volume_m3": volume,
                "cost_sek": round(volume * rng.uniform(450, 750), 2),
            })

# Intentional production data quality failures.
production.append(production[0].copy())
production.append({
    **production[1], "event_id": "INVALID-P01", "production_m3": -50
})
production.append({
    **production[2], "event_id": "INVALID-P02", "production_date": "INVALID"
})
production.append({
    **production[3], "event_id": "INVALID-P03", "facility_code": ""
})

# Intentional delivery data quality failures.
deliveries.append(deliveries[0].copy())
deliveries.append({
    **deliveries[1], "delivery_id": "INVALID-D01", "volume_m3": -20
})
deliveries.append({
    **deliveries[2], "delivery_id": "INVALID-D02", "actual_date": "INVALID"
})
deliveries.append({
    **deliveries[3], "delivery_id": "INVALID-D03", "supplier_code": ""
})


def write_csv(filename, rows):
    with (output / filename).open("w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(file, fieldnames=rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)

    print(f"{filename}: {len(rows)} rows")


write_csv("production.csv", production)
write_csv("deliveries.csv", deliveries)

print("SYNTHETIC DATA GENERATION COMPLETED")
