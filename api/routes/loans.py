import logging
from fastapi import APIRouter, Depends, HTTPException, status
from mysql.connector.abstracts import MySQLConnectionAbstract
from database import get_db
from models import LoanCreate, LoanResponse, ReturnBook

router = APIRouter()
logger = logging.getLogger("uvicorn")


# =============================================================================
# POST /loans  — Crea un préstamo usando el procedimiento RealizarPrestamo
# =============================================================================
@router.post("/", status_code=status.HTTP_201_CREATED)
async def create_loan(loan: LoanCreate, conn: MySQLConnectionAbstract = Depends(get_db)):
    logger.info("POST /loans - user %d, copy '%s'", loan.userId, loan.inventoryNumber)
    cursor = conn.cursor()
    try:
        cursor.callproc("RealizarPrestamo", [loan.userId, loan.inventoryNumber])
        conn.commit()
    except Exception as e:
        conn.rollback()
        logger.exception("POST /loans - error")
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

    return {"message": "Loan created successfully"}


# =============================================================================
# POST /loans/return  — Devuelve un ejemplar usando DevolverLibro
# =============================================================================
@router.post("/return", status_code=status.HTTP_200_OK)
async def return_loan(data: ReturnBook, conn: MySQLConnectionAbstract = Depends(get_db)):
    logger.info("POST /loans/return - user %d, copy '%s'", data.userId, data.inventoryNumber)
    cursor = conn.cursor()
    try:
        cursor.callproc("DevolverLibro", [data.userId, data.inventoryNumber])
        conn.commit()
    except Exception as e:
        conn.rollback()
        logger.exception("POST /loans/return - error")
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))

    return {"message": "Book returned successfully"}
