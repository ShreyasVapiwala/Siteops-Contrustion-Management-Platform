from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select
from schema import Worker, WorkerCreate, WorkerPublic
from connect import get_session

router = APIRouter()

@router.post("/", response_model=WorkerPublic)
def create_worker(worker: WorkerCreate, session: Session = Depends(get_session)):
    db_worker = Worker.model_validate(worker)
    session.add(db_worker)
    session.commit()
    session.refresh(db_worker)
    return db_worker

@router.get("/", response_model=list[WorkerPublic])
def get_all_workers(session: Session = Depends(get_session)):
    statement = select(Worker)
    return session.exec(statement).all()

@router.get("/{wid}", response_model=WorkerPublic)
def get_worker(wid: int, session: Session = Depends(get_session)):
    worker = session.get(Worker, wid)
    if not worker:
        raise HTTPException(404, "Worker not found")
    return worker

@router.get("/site/{sid}", response_model=list[WorkerPublic])
def workers_by_site(sid: int, session: Session = Depends(get_session)):
    statement = select(Worker).where(Worker.sid == sid)
    return session.exec(statement).all()

@router.put("/{wid}/imei")
def update_imei(wid: int, imei: str, session: Session = Depends(get_session)):
    worker = session.get(Worker, wid)
    if not worker:
        raise HTTPException(404, "Worker not found")
    worker.imei = imei
    session.add(worker)
    session.commit()
    return {"message": "IMEI updated"}
