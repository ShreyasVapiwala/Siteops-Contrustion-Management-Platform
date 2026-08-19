from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select
from schema import Material, MaterialCreate, MaterialPublic
from connect import get_session

router = APIRouter()

@router.post("/", response_model=MaterialPublic)
def add_material(material: MaterialCreate, session: Session = Depends(get_session)):
    db_material = Material.model_validate(material)
    session.add(db_material)
    session.commit()
    session.refresh(db_material)
    return db_material

@router.get("/", response_model=list[MaterialPublic])
def get_all_materials(session: Session = Depends(get_session)):
    statement = select(Material)
    return session.exec(statement).all()

@router.get("/site/{sid}", response_model=list[MaterialPublic])
def materials_by_site(sid: int, session: Session = Depends(get_session)):
    statement = select(Material).where(Material.sid == sid)
    return session.exec(statement).all()

@router.put("/{mid}")
def update_quantity(mid: int, quantity: int, session: Session = Depends(get_session)):
    material = session.get(Material, mid)
    if not material:
        raise HTTPException(404, "Material not found")
    material.quantity = quantity
    session.commit()
    return {"message": "Quantity updated"}
