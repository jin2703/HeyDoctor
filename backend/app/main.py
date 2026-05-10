from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.auth import router as auth_router
from app.api.hospitals import router as hospitals_router
from app.core.config import settings


app = FastAPI(
    title="Hey Doctor API",
    version="0.1.0",
    description="Hospital discovery and price guide API for short-term visitors in Korea.",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.allowed_origins_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth_router, prefix="/auth", tags=["auth"])
app.include_router(hospitals_router, tags=["hospitals"])


@app.get("/health")
def health_check() -> dict[str, str]:
    return {"status": "ok"}
