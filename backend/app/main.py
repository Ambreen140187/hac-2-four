from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
import traceback
from fastapi.middleware.cors import CORSMiddleware
from .core.config import settings
from .api import tasks, auth
from .api.routes import chat

from contextlib import asynccontextmanager
from .db import create_db_and_tables, get_async_session
from fastapi import Depends
from sqlmodel.ext.asyncio.session import AsyncSession
from .models import user, task # Import models to register them with SQLModel

@asynccontextmanager
async def lifespan(app: FastAPI):
    await create_db_and_tables()
    yield

app = FastAPI(title=settings.PROJECT_NAME, lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"http?://(localhost|127\.0\.0\.1|0\.0\.0\.0)(:\d+)?",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.middleware("http")
async def log_requests(request: Request, call_next):
    origin = request.headers.get("origin")
    method = request.method
    path = request.url.path
    print(f"Incoming Request: {method} {path} | Origin: {origin}")
    response = await call_next(request)
    return response

@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    # Log full traceback to server stdout for debugging
    traceback.print_exception(type(exc), exc, exc.__traceback__)
    return JSONResponse(
        status_code=500,
        content={"detail": f"Internal error: {str(exc)}"},
    )

app.include_router(auth.router, prefix="/api")
app.include_router(tasks.router, prefix="/api/tasks")
app.include_router(chat.router, prefix="/api")  # Chat router now includes /api prefix

@app.get("/api/ping")
async def ping():
    return {"message": "pong"}

@app.get("/health")
async def health_check():
    return {"status": "ok", "project": settings.PROJECT_NAME}

@app.get("/test-db")
async def test_db():
    try:
        from sqlalchemy import create_engine, text
        from .core.config import settings
        
        # Use sync engine for testing to avoid greenlet issues
        database_url = settings.DATABASE_URL
        if database_url.startswith("sqlite://"):
            sync_database_url = database_url.replace("sqlite://", "sqlite+pysqlite://", 1)
        else:
            sync_database_url = database_url
        
        sync_engine = create_engine(sync_database_url, connect_args={"check_same_thread": False})
        
        with sync_engine.connect() as conn:
            result = conn.execute(text("SELECT 1"))
            row = result.fetchone()
            if row:
                return {"status": "ok", "db": "connected"}
            else:
                return {"status": "error", "db": "could not execute query"}
    except Exception as e:
        return {"status": "error", "db": str(e)}
