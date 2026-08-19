from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select
from schema import Worker, Attendance, Payment
from connect import get_session

router = APIRouter()

@router.put("/worker/{wid}/rate")
def update_wage_rate(wid: int, wage: int, session: Session = Depends(get_session)):
    worker = session.get(Worker, wid)
    if not worker:
        raise HTTPException(404, "Worker not found")
    worker.wage = wage
    session.commit()
    return {"message": "Wage rate updated"}

@router.get("/worker/{wid}/calculate")
def calculate_wages(wid: int, session: Session = Depends(get_session)):
    worker = session.get(Worker, wid)
    if not worker:
        raise HTTPException(404, "Worker not found")

    records = session.exec(select(Attendance).where(Attendance.wid == wid)).all()
    days_present = len(records)
    total = days_present * worker.wage

    return {
        "worker": worker.name,
        "days_present": days_present,
        "daily_wage": worker.wage,
        "total_earned": total
    }

@router.post("/worker/{wid}/pay")
def make_payment(wid: int, amount: int, method: str = "cash", session: Session = Depends(get_session)):
    payment = Payment(wid=wid, amount=amount, paid_on="2026-02-07", method=method)
    session.add(payment)
    session.commit()
    return {"message": "Payment recorded"}

@router.get("/worker/{wid}/payments")
def payment_history(wid: int, session: Session = Depends(get_session)):
    payments = session.exec(select(Payment).where(Payment.wid == wid)).all()
    return payments
