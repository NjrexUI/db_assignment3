"""DB connection + repeatable create/populate. Usage: python db.py  (drops and recreates everything)."""
import os
from pathlib import Path
from sqlalchemy import create_engine

url = os.environ.get("DATABASE_URL", "postgresql+psycopg2://postgres:postgres@localhost:5432/confdb")
if url.startswith("postgres://"):
    url = url.replace("postgres://", "postgresql+psycopg2://", 1)
elif url.startswith("postgresql://"):
    url = url.replace("postgresql://", "postgresql+psycopg2://", 1)
engine = create_engine(url, pool_pre_ping=True)
BASE = Path(__file__).parent


def run_script(conn, name):
    conn.exec_driver_sql((BASE / name).read_text(encoding="utf-8"))


def reset():
    with engine.begin() as c:
        run_script(c, "schema.sql")
        run_script(c, "seed.sql")


if __name__ == "__main__":
    reset()
    print("Database recreated and seeded.")
