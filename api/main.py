from routes import base, books, loans
from fastapi import FastAPI

# Initialize FastAPI app
app = FastAPI(
    title="API Biblioteca",
    description="API REST para la gestión de préstamos de una biblioteca con FastAPI y MySQL",
    version="1.0.0"
)

app.include_router(base.router)

# Rutas de libros
app.include_router(books.router, prefix="/books", tags=["Books"])

# Rutas de préstamos y devoluciones
app.include_router(loans.router, prefix="/loans", tags=["Loans"])
