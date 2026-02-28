from sqlalchemy.ext.asyncio import create_async_engine, AsyncEngine
from sqlalchemy.orm import sessionmaker
from sqlmodel.ext.asyncio.session import AsyncSession
from .core.config import settings

from urllib.parse import urlparse, parse_qs, urlencode, urlunparse

# Database URL conversion for async drivers
database_url = settings.DATABASE_URL
if database_url.startswith("postgresql://"):
    database_url = database_url.replace("postgresql://", "postgresql+asyncpg://", 1)
elif database_url.startswith("sqlite://"):
    database_url = database_url.replace("sqlite://", "sqlite+aiosqlite://", 1)

# Clean up query params for asyncpg (only for PostgreSQL)
if database_url.startswith("postgresql+asyncpg://"):
    parsed = urlparse(database_url)
    qs = parse_qs(parsed.query)

    # Remove unsupported keys
    for key in ["sslmode", "channel_binding", "options"]:
        qs.pop(key, None)

    # Rebuild URL without forcing ssl query params; we'll pass SSL via connect_args
    new_query = urlencode(qs, doseq=True)
    database_url = urlunparse(parsed._replace(query=new_query))
    parsed = urlparse(database_url)  # Update parsed
else:
    parsed = urlparse(database_url)

# Determine connect args: enable SSL for non-local PostgreSQL hosts (e.g., Neon)
connect_args = {}
if database_url.startswith("postgresql+asyncpg://"):
    hostname = parsed.hostname or ""
    if hostname not in ("localhost", "127.0.0.1", ""):
        # asyncpg expects `ssl` argument (True or SSLContext) instead of sslmode
        connect_args = {"ssl": True}

# Additional connect args for SQLite to avoid greenlet issues
if database_url.startswith("sqlite+aiosqlite://"):
    connect_args["check_same_thread"] = False

engine: AsyncEngine = create_async_engine(
    database_url,
    echo=True,
    future=True,
    connect_args=connect_args,
    pool_pre_ping=True,  # Check connection liveness before using
    pool_recycle=300,    # Recycle connections every 5 minutes
    pool_size=10,        # Set pool size
    max_overflow=20      # Allow overflow
)

from sqlmodel import SQLModel

async def get_async_session() -> AsyncSession:
    async_session = sessionmaker(
        engine, class_=AsyncSession, expire_on_commit=False
    )
    async with async_session() as session:
        yield session

async def create_db_and_tables():
    try:
        async with engine.begin() as conn:
            await conn.run_sync(SQLModel.metadata.create_all)
    except ValueError as e:
        if "greenlet" in str(e).lower():
            print("Greenlet error detected. Creating tables synchronously...")
            # Fallback to sync engine for table creation
            from sqlalchemy import create_engine
            from sqlalchemy.pool import StaticPool
            
            # Create sync engine with the same database URL
            sync_database_url = database_url.replace("+aiosqlite", "")
            sync_engine = create_engine(sync_database_url, 
                                      connect_args={"check_same_thread": False},
                                      poolclass=StaticPool)
            
            # Create tables synchronously
            SQLModel.metadata.create_all(sync_engine)
            print("Tables created successfully with sync engine.")
        else:
            raise e