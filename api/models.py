from pydantic import BaseModel, field_validator
from typing import Optional
from datetime import datetime


# ── Libro (Book) ─────────────────────────────────────────────────────────────
# Campos en inglés según especificación del PDF

class BookCreate(BaseModel):
    title: str
    author: str
    publisher: str
    year: Optional[int] = None
    category: Optional[str] = None


class BookResponse(BaseModel):
    id: int
    title: str
    author: str
    publisher: str
    year: Optional[int] = None
    category: Optional[str] = None


# ── Préstamo (Loan) ───────────────────────────────────────────────────────────

class LoanCreate(BaseModel):
    userId: int
    inventoryNumber: str


class ReturnBook(BaseModel):
    userId: int
    inventoryNumber: str


class LoanResponse(BaseModel):
    id: int
    inventoryNumber: str
    idUsuario: int
    fechaPrestamo: Optional[datetime] = None
    fechaLimite: Optional[datetime] = None
    fechaDevolucion: Optional[datetime] = None
