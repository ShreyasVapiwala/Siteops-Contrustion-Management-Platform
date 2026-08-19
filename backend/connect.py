import os
from sqlmodel import SQLModel, create_engine, Session
from dotenv import load_dotenv

load_dotenv()

# Provide a fallback to avoid crashing on import if env is missing
DATABASE_URL = os.getenv("DATABASE_URL") or os.getenv("POSTGRES_DATABASE_URL")

print(f"DEBUG: DATABASE_URL exists: {DATABASE_URL is not None}")

try:
    if DATABASE_URL and DATABASE_URL.startswith("postgresql"):
        print(f"DEBUG: Attempting connection to PostgreSQL...")
        engine = create_engine(
            DATABASE_URL,
            pool_pre_ping=True,
            connect_args={"sslmode": "require"}
        )
        # Test the connection
        with engine.connect() as conn:
            pass
        print("INFO: Successfully connected to PostgreSQL")
    else:
        raise ValueError("No valid PostgreSQL URL found")
except Exception as e:
    print(f"WARNING: PostgreSQL connection failed: {e}")
    print("INFO: Falling back to local SQLite database (database.db)")
    sqlite_url = "sqlite:///./database.db"
    engine = create_engine(
        sqlite_url, 
        connect_args={"check_same_thread": False}
    )

from schema import Site, Worker, Attendance, Material, Coordinator, Payment

def create_db_and_tables():
    if engine:
        SQLModel.metadata.create_all(engine)
    else:
        print("Skipping table creation: No database engine")

def get_session():
    if not engine:
        raise RuntimeError("Database engine not initialized. Check environment variables.")
    with Session(engine) as session:
        yield session
