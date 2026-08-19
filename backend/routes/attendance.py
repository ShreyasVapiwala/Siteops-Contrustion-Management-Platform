from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select
from schema import Attendance, AttendanceCreate, AttendancePublic, Worker, Site
from connect import get_session
from .geolocation import haversine_distance

router = APIRouter()

@router.post("/", response_model=AttendancePublic)
def create_attendance(record: AttendanceCreate, session: Session = Depends(get_session)):
    db_record = Attendance.model_validate(record)
    session.add(db_record)
    session.commit()
    session.refresh(db_record)
    return db_record

@router.post("/sync")
def sync_attendance(records: list[AttendanceCreate], session: Session = Depends(get_session)):
    results = []
    for record in records:
        worker = session.get(Worker, record.wid)
        if not worker:
            continue

        flag = False
        if worker.imei != record.imei:
            flag = True

        db_record = Attendance.from_orm(record)
        db_record.flag = flag

        session.add(db_record)
        results.append({"wid": record.wid, "flag": flag})

    session.commit()
    return {"synced": results}

@router.get("/worker/{wid}", response_model=list[AttendancePublic])
def attendance_by_worker(wid: int, session: Session = Depends(get_session)):
    statement = select(Attendance).where(Attendance.wid == wid)
    return session.exec(statement).all()

@router.put("/{aid}/flag")
def flag_attendance(aid: int, flag: bool, session: Session = Depends(get_session)):
    attendance = session.get(Attendance, aid)
    if not attendance:
        raise HTTPException(404, "Attendance not found")
    attendance.flag = flag
    session.commit()
    return {"message": "Flag updated"}

def calculate_fraud_score(imei_match: bool, inside_geofence: bool, duplicate_today: bool):
    score = 0

    if not imei_match:
        score += 40

    if not inside_geofence:
        score += 40

    if duplicate_today:
        score += 20

    return min(score, 100)

@router.post("/evaluate/{aid}")
def evaluate_attendance(aid: int, session: Session = Depends(get_session)):
    attendance = session.get(Attendance, aid)
    if not attendance:
        return {"error": "Attendance not found"}

    worker = session.get(Worker, attendance.wid)
    site = session.get(Site, worker.sid)

    # Check IMEI
    imei_match = worker.imei == attendance.imei

    # Check Geofence
    lat, lon = map(float, attendance.location.split(","))
    distance = haversine_distance(lat, lon, site.latitude, site.longitude)
    inside_geofence = distance <= site.radius

    # Check duplicate attendance same day
    statement = select(Attendance).where(
        Attendance.wid == attendance.wid,
        Attendance.date == attendance.date,
        Attendance.aid != attendance.aid
    )
    duplicate_today = session.exec(statement).first() is not None

    score = calculate_fraud_score(imei_match, inside_geofence, duplicate_today)

    attendance.fraud_score = score
    attendance.flag = score >= 50

    session.commit()

    return {
        "attendance_id": aid,
        "fraud_score": score,
        "flagged": attendance.flag,
        "details": {
            "imei_match": imei_match,
            "inside_geofence": inside_geofence,
            "duplicate_same_day": duplicate_today
        }
    }
