from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session
from schema import Site
from connect import get_session
import math


router = APIRouter()

@router.post("/site/{sid}/geofence")
def set_geofence(sid: int, latitude: float, longitude: float, radius: float, session: Session = Depends(get_session)):
    site = session.get(Site, sid)
    if not site:
        raise HTTPException(404, "Site not found")

    site.latitude = latitude
    site.longitude = longitude
    site.radius = radius
    session.commit()
    return {"message": "Geofence set"}

@router.put("/site/{sid}/radius")
def update_radius(sid: int, radius: float, session: Session = Depends(get_session)):
    site = session.get(Site, sid)
    if not site:
        raise HTTPException(404, "Site not found")

    site.radius = radius
    session.commit()
    return {"message": "Radius updated"}

def haversine_distance(lat1, lon1, lat2, lon2):
    R = 6371000  # Earth radius in meters

    phi1 = math.radians(lat1)
    phi2 = math.radians(lat2)
    dphi = math.radians(lat2 - lat1)
    dlambda = math.radians(lon2 - lon1)

    a = math.sin(dphi/2)**2 + math.cos(phi1) * math.cos(phi2) * math.sin(dlambda/2)**2
    c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))

    return R * c  # distance in meters

@router.post("/validate")
def validate_location(sid: int, lat: float, lon: float, session: Session = Depends(get_session)):
    site = session.get(Site, sid)
    if not site:
        raise HTTPException(404, "Site not found")

    distance = haversine_distance(lat, lon, site.latitude, site.longitude)

    return {
        "site_id": sid,
        "distance_from_site_meters": round(distance, 2),
        "allowed_radius_meters": site.radius,
        "inside_geofence": distance <= site.radius
    }
