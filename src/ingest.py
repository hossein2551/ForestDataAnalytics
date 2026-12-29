import csv
import uuid
from pathlib import Path

import pyodbc

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data" / "generated"

CONNECTION_STRING = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=ForestAnalyticsDW;"
    "Trusted_Connection=yes;"
    "Encrypt=yes;"
    "TrustServerCertificate=yes;"
)

SOURCES = [
    (
        "production.csv",
        "bronze.production_raw",
        [
            "event_id", "production_date", "facility_code",
            "line_code", "shift_code", "product_code",
            "production_m3", "energy_kwh",
            "downtime_minutes", "planned_minutes",
        ],
    ),
    (
        "deliveries.csv",
        "bronze.delivery_raw",
        [
            "delivery_id", "facility_code", "supplier_code",
            "planned_date", "actual_date", "timber_type",
            "volume_m3", "cost_sek",
        ],
    ),
]


def ingest():
    run_id = str(uuid.uuid4())
    connection = pyodbc.connect(CONNECTION_STRING)

    try:
        cursor = connection.cursor()

        cursor.execute(
            """
            INSERT INTO audit.pipeline_run
            (run_id, pipeline_name, status)
            VALUES (?, 'BRONZE_INGESTION', 'RUNNING')
            """,
            run_id,
        )
        connection.commit()

        total = 0

        for filename, table, columns in SOURCES:
            with (DATA / filename).open(
                encoding="utf-8", newline=""
            ) as file:
                reader = csv.DictReader(file)

                if reader.fieldnames != columns:
                    raise ValueError(f"Invalid CSV header: {filename}")

                rows = [
                    [run_id] + [row[column] for column in columns]
                    for row in reader
                ]

            names = ", ".join(["run_id"] + columns)
            placeholders = ", ".join(["?"] * (len(columns) + 1))

            cursor.executemany(
                f"INSERT INTO {table} ({names}) VALUES ({placeholders})",
                rows,
            )

            total += len(rows)
            print(f"{table}: {len(rows)} rows")

        cursor.execute(
            """
            UPDATE audit.pipeline_run
            SET status = 'SUCCESS',
                finished_at = SYSUTCDATETIME(),
                rows_processed = ?
            WHERE run_id = ?
            """,
            total,
            run_id,
        )
        connection.commit()

        print(f"Total rows: {total}")
        print(f"Run ID: {run_id}")
        print("BRONZE INGESTION PASSED")

    except Exception as error:
        connection.rollback()

        cursor.execute(
            """
            UPDATE audit.pipeline_run
            SET status = 'FAILED',
                finished_at = SYSUTCDATETIME(),
                error_message = ?
            WHERE run_id = ?
            """,
            str(error)[:2000],
            run_id,
        )
        connection.commit()
        raise

    finally:
        connection.close()


if __name__ == "__main__":
    ingest()
