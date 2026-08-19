from fastapi import APIRouter, Depends
from sqlmodel import Session, select
from schema import Coordinator, CoordinatorCreate, CoordinatorPublic
from connect import get_session

router = APIRouter()

@router.post("/", response_model=CoordinatorPublic)
def create_coordinator(coord: CoordinatorCreate, session: Session = Depends(get_session)):
    db_coord = Coordinator.from_orm(coord)
    session.add(db_coord)
    session.commit()
    session.refresh(db_coord)
    return db_coord

@router.get("/", response_model=list[CoordinatorPublic])
def get_all_coordinators(session: Session = Depends(get_session)):
    statement = select(Coordinator)
    return session.exec(statement).all()

@router.get("/site/{sid}", response_model=list[CoordinatorPublic])
def coordinators_by_site(sid: int, session: Session = Depends(get_session)):
    statement = select(Coordinator).where(Coordinator.sid == sid)
    return session.exec(statement).all()
