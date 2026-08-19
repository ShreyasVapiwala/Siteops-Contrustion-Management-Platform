from routes import workers, sites, attendance, materials, coordinators, devices, wages, materials_cost, geolocation, vision
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from sqlmodel import Session
from connect import create_db_and_tables
from schema import *
import os
from dotenv import load_dotenv

app = FastAPI(title="Attendance Monitor")

@app.on_event("startup")
def on_startup():
    create_db_and_tables()

@app.get("/ping")
def ping():
    return {"message": "pong"}

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allow all origins
    allow_credentials=False,
    allow_methods=["*"],  # Allow all methods
    allow_headers=["*"],  # Allow all headers
)

@app.post("/upload")
async def upload_file(file: bytes = None):
    # Dummy upload logic - in real apps, save to S3/Cloudinary/Local
    return {"url": "https://example.com/mock-selfie.jpg"}

app.include_router(wages.router, prefix="/wages", tags=["Wages"])
app.include_router(materials_cost.router, prefix="/material-cost", tags=["Material Cost"])
app.include_router(geolocation.router, prefix="/geo", tags=["Geolocation"])
app.include_router(workers.router, prefix="/workers", tags=["Workers"])
app.include_router(sites.router, prefix="/sites", tags=["Sites"])
app.include_router(attendance.router, prefix="/attendance", tags=["Attendance"])
app.include_router(materials.router, prefix="/materials", tags=["Materials"])
app.include_router(coordinators.router, prefix="/coordinators", tags=["Coordinators"])
app.include_router(devices.router, prefix="/devices", tags=["Devices"])
app.include_router(vision.router, prefix="/vision", tags=["Vision"])
