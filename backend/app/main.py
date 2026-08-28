# backend/app/main.py
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routers import auth, sources, layers, projects

app = FastAPI(
    title="National Geospatial Data Hub API",
    description="REST API for National Geospatial Data Hub — Yemen",
    version="0.1.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # ضبّط للأمان في الإنتاج
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router, prefix="/auth", tags=["auth"])
app.include_router(sources.router, prefix="/sources", tags=["sources"])
app.include_router(layers.router, prefix="/layers", tags=["layers"])
app.include_router(projects.router, prefix="/projects", tags=["projects"])
