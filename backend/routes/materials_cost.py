from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select
from schema import Material
from connect import get_session

router = APIRouter()

@router.put("/{mid}/price")
def update_material_price(mid: int, price: int, session: Session = Depends(get_session)):
    material = session.get(Material, mid)
    if not material:
        raise HTTPException(404, "Material not found")
    material.price_per_unit = price
    session.commit()
    return {"message": "Price updated"}

@router.get("/site/{sid}/total-cost")
def total_material_cost(sid: int, session: Session = Depends(get_session)):
    materials = session.exec(select(Material).where(Material.sid == sid)).all()
    total = sum(m.quantity * m.price_per_unit for m in materials)
    return {"site_id": sid, "total_material_cost": total}

@router.get("/{mid}/cost")
def material_cost(mid: int, session: Session = Depends(get_session)):
    material = session.get(Material, mid)
    if not material:
        raise HTTPException(404, "Material not found")
    return {"material": material.mname, "total_cost": material.quantity * material.price_per_unit}
