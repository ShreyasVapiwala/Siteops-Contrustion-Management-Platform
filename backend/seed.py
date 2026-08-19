from sqlmodel import Session
from connect import engine
from schema import Site, Worker, Material, Coordinator
from datetime import date


def seed_data():
    with Session(engine) as session:

        # ------------------ SITES ------------------
        site1 = Site(sname="Metro Line Construction", latitude=19.0760, longitude=72.8777, progress=35, radius=150)
        site2 = Site(sname="Highway Bridge Project", latitude=18.5204, longitude=73.8567, progress=60, radius=200)
        site3 = Site(sname="IT Park Building Site", latitude=12.9716, longitude=77.5946, progress=20, radius=120)

        session.add_all([site1, site2, site3])
        session.commit()

        session.refresh(site1)
        session.refresh(site2)
        session.refresh(site3)

        # ------------------ WORKERS ------------------
        workers = [
            Worker(name="Ramesh Yadav", role="Mason", pfp="pfp1.jpg", phone="9876543210", location="Mumbai", imei="111111111111111", sid=site1.sid, wage=700),
            Worker(name="Suresh Patil", role="Welder", pfp="pfp2.jpg", phone="9123456780", location="Mumbai", imei="222222222222222", sid=site1.sid, wage=800),
            Worker(name="Mahesh Kumar", role="Helper", pfp="pfp3.jpg", phone="9988776655", location="Pune", imei="333333333333333", sid=site2.sid, wage=500),
            Worker(name="Arjun Singh", role="Electrician", pfp="pfp4.jpg", phone="9090909090", location="Bangalore", imei="444444444444444", sid=site3.sid, wage=900),
            Worker(name="Vikram Rao", role="Plumber", pfp="pfp5.jpg", phone="8888888888", location="Mumbai", imei="555555555555555", sid=site1.sid, wage=750),
        ]

        session.add_all(workers)
        session.commit()

        for w in workers:
            session.refresh(w)

        # ------------------ COORDINATORS ------------------
        coordinators = [
            Coordinator(name="Ajay Sharma", phone="9000000001", pfp="sup1.jpg", location="Mumbai", sid=site1.sid, wid=workers[0].wid, salary=25000, progress=40, RFI="Pending safety inspection"),
            Coordinator(name="Neha Kulkarni", phone="9000000002", pfp="sup2.jpg", location="Pune", sid=site2.sid, wid=workers[2].wid, salary=27000, progress=65, RFI="Material approval required"),
            Coordinator(name="Rahul Mehta", phone="9000000003", pfp="sup3.jpg", location="Bangalore", sid=site3.sid, wid=workers[3].wid, salary=30000, progress=25, RFI="Awaiting blueprint revision"),
        ]

        session.add_all(coordinators)
        session.commit()

        # ------------------ MATERIALS ------------------
        materials = [
            Material(mname="Cement Bags", use="Foundation", mprice=350, sid=site1.sid, quantity=200, price_per_unit=350),
            Material(mname="Steel Rods", use="Structural Framework", mprice=600, sid=site2.sid, quantity=120, price_per_unit=600),
            Material(mname="Bricks", use="Walls", mprice=8, sid=site1.sid, quantity=5000, price_per_unit=8),
            Material(mname="Electrical Wires", use="Electrical Fittings", mprice=1500, sid=site3.sid, quantity=300, price_per_unit=1500),
            Material(mname="PVC Pipes", use="Plumbing", mprice=200, sid=site1.sid, quantity=400, price_per_unit=200),
        ]

        session.add_all(materials)
        session.commit()

        print("Demo data inserted successfully!")


if __name__ == "__main__":
    seed_data()
