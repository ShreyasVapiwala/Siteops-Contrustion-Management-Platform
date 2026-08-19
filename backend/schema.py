from sqlmodel import Field, Relationship, SQLModel
from typing import Optional, List

#Worker table
class WorkerBase(SQLModel):
    name: str
    role: str = Field(default="worker")
    pfp: str = Field(default="")
    phone: str
    location: str = Field(default="")
    imei: str
    sid: int = Field(default=None, foreign_key="site.sid")
    tot_hrs: float = Field(default=0.0)
    wage: float = Field(default=0.0)

class WorkerCreate(WorkerBase):
    pass

class Worker(WorkerBase, table=True):
    wid: int | None = Field(default=None, primary_key=True)

class WorkerPublic(WorkerBase):
    wid: int


#site table
class SiteBase(SQLModel):
    sname: str
    latitude: float
    longitude: float
    radius: float = Field(default=100.0)

class SiteCreate(SiteBase):
    pass

class Site(SiteBase, table=True):
    sid: int | None = Field(default=None, primary_key=True)
    progress: int = Field(default=0)

class SitePublic(SiteBase):
    sid: int
    progress: int


#attendance table
class AttendanceBase(SQLModel):
    check_in_time: str
    check_out_time: str = Field(default="")
    date: str
    location:str


class AttendanceCreate(AttendanceBase):
    url: str = Field(default="")
    fraud_score: int = Field(default=0)

class Attendance(AttendanceBase, table=True):
    aid: int | None = Field(default=None, primary_key=True)
    flag: bool = Field(default=False)
    url: str = Field(default="")
    fraud_score: int = Field(default=0)  # 0 = safe, 100 = highly suspicious

class AttendancePublic(AttendanceBase):
    aid: int
    flag: bool
    url: str
    fraud_score: int


#material table
class MaterialBase(SQLModel):
    mname: str
    use: str
    mprice: float
    sid: int = Field(foreign_key="site.sid")
    quantity: int = Field(default=0)

class MaterialCreate(MaterialBase):
    pass

class Material(MaterialBase, table=True):
    mid: int | None = Field(default=None, primary_key=True)
    price_per_unit: float = Field(default=0.0)


class MaterialPublic(MaterialBase):
    mid: int


#coordinator table
class CoordinatorBase(SQLModel):
    name: str
    phone: str
    pfp: str = Field(default="")
    location: str = Field(default="")
    sid: int = Field(default=None, foreign_key="site.sid")
    salary: float = Field(default=0.0)

class CoordinatorCreate(CoordinatorBase):
    pass

class Coordinator(CoordinatorBase, table=True):
    cid: int | None = Field(default=None, primary_key=True)
    wid: Optional[int] = Field(default=None, foreign_key="worker.wid")
    RFI: str = Field(default="")
    progress: int = Field(default=0)

class CoordinatorPublic(CoordinatorBase):
    cid: int
    wid: Optional[int]
    RFI: str
    progress: int

#Payments
class Payment(SQLModel, table=True):
    pid: int | None = Field(default=None, primary_key=True)
    wid: int = Field(foreign_key="worker.wid")
    amount: float
    paid_on: str
    method: str = Field(default="cash")  # cash / bank / upi
    notes: str = Field(default="")
