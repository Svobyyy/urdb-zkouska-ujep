from sqlalchemy import create_engine, select, func # type: ignore
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, Session # type: ignore
from sqlalchemy.types import Integer, Numeric, Text, DateTime # type: ignore
from datetime import datetime

DB_URL = "postgresql+psycopg://u_manazer:Manazer123!@localhost:5432/postgres"

engine = create_engine(DB_URL, echo=False)

class Base(DeclarativeBase):
    pass

class Jidlo(Base):
    __tablename__ = "jidlo"

    id_jidlo: Mapped[int] = mapped_column(Integer, primary_key=True)
    nazev: Mapped[str] = mapped_column(Text)
    popis: Mapped[str | None] = mapped_column(Text, nullable=True)
    cena: Mapped[float] = mapped_column(Numeric)
    id_kategorie: Mapped[int | None] = mapped_column(Integer, nullable=True)

class SlevaJidlo(Base):
    __tablename__ = "sleva_jidlo"

    id_sleva: Mapped[int] = mapped_column(Integer, primary_key=True)
    id_jidlo: Mapped[int] = mapped_column(Integer)
    sleva_pct: Mapped[int] = mapped_column(Integer)
    platnost_od: Mapped[datetime] = mapped_column(DateTime, nullable=False)
    platnost_do: Mapped[datetime | None] = mapped_column(DateTime, nullable=True)
    vytvoreno: Mapped[datetime] = mapped_column(DateTime, nullable=False)

def main():
    with Session(engine) as session:
        # A) SELECT 5 jídel
        print("\n--- 5 jídel (ORM SELECT) ---")
        rows = session.execute(
            select(Jidlo.id_jidlo, Jidlo.nazev, Jidlo.cena).order_by(Jidlo.id_jidlo).limit(5)
        ).all()
        for r in rows:
            print(r)

        # B) Jídla dražší než průměr
        print("\n--- Jídla dražší než průměr (ORM + AVG) ---")
        avg_price = session.execute(select(func.avg(Jidlo.cena))).scalar()
        print("Průměr:", avg_price)

        expensive = session.execute(
            select(Jidlo.id_jidlo, Jidlo.nazev, Jidlo.cena)
            .where(Jidlo.cena > avg_price)
            .order_by(Jidlo.cena.desc())
            .limit(5)
        ).all()
        for r in expensive:
            print(r)

        # C) INSERT sleva (ORM INSERT + COMMIT)
        print("\n--- Vložení slevy (ORM INSERT + COMMIT) ---")
        new_discount = SlevaJidlo(
            id_jidlo=1,
            sleva_pct=15,
            platnost_od=datetime.now(),
            platnost_do=None,
            vytvoreno=datetime.now()
        )
        session.add(new_discount)
        session.commit()
        print("Sleva vložena.")

if __name__ == "__main__":
    main()