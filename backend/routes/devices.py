from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session
from schema import Worker
from connect import get_session

router = APIRouter()

@router.post("/verify")
def verify_device(wid: int, imei: int, session: Session = Depends(get_session)):
    worker = session.get(Worker, wid)
    if not worker:
        raise HTTPException(404, "Worker not found")

    if worker.imei != imei:
        raise HTTPException(403, "Device mismatch")

    return {"status": "verified"}
