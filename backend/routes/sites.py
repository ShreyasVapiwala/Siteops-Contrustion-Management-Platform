from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session
from schema import Site, SiteCreate, SitePublic
from connect import get_session

router = APIRouter()

@router.post("/", response_model=SitePublic)
def create_site(site: SiteCreate, session: Session = Depends(get_session)):
    db_site = Site.from_orm(site)
    session.add(db_site)
    session.commit()
    session.refresh(db_site)
    return db_site

@router.get("/", response_model=list[SitePublic])
def list_sites(session: Session = Depends(get_session)):
    return session.query(Site).all()

@router.get("/{sid}", response_model=SitePublic)
def get_site(sid: int, session: Session = Depends(get_session)):
    site = session.get(Site, sid)
    if not site:
        raise HTTPException(404, "Site not found")
    return site

@router.put("/{sid}/progress")
def update_progress(sid: int, progress: int, session: Session = Depends(get_session)):
    site = session.get(Site, sid)
    if not site:
        raise HTTPException(404, "Site not found")
    site.progress = progress
    session.commit()
    return {"message": "Progress updated"}
