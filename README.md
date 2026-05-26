# Práctica UT4 — API REST Biblioteca

## Estructura del proyecto

```
proyecto_final/
├── api/                          ← FastAPI (Python)
│   ├── .env                      ← credenciales BD
│   ├── database.py               ← pool de conexiones MySQL
│   ├── main.py                   ← app FastAPI
│   ├── models.py                 ← modelos Pydantic
│   └── routes/
│       ├── base.py               ← / y /health con HATEOAS
│       ├── books.py              ← CRUD /books
│       └── loans.py              ← POST /loans y /loans/return
├── web/                          ← Web PHP (consume la API)
│   ├── api_client.php            ← helper cURL
│   ├── libros_mostrar.php        ← listado de libros
│   ├── libros_anadir.php         ← añadir libro
│   ├── libros_editar.php         ← editar libro
│   ├── libros_eliminar.php       ← eliminar libro
│   └── prestamos.php             ← préstamos y devoluciones
├── setup-environment/
│   ├── docker-compose.yml        ← mysql + api + web
│   ├── Dockerfile                ← imagen Python/FastAPI
│   └── requirements.txt
└── init.sql                      ← esquema + procedimientos + datos + usuario BD
```

## Arrancar con Docker

```bash
cd setup-environment
docker compose up --build -d
```

## URLs

| Servicio            | URL                          |
|---------------------|------------------------------|
| API FastAPI (Swagger)| http://localhost:8000/docs   |
| Web PHP              | http://localhost:8080        |
| Préstamos            | http://localhost:8080/prestamos.php |
| MySQL Workbench      | localhost:3306  user: root  pass: rootpassword |

## Endpoints de la API

### Books  (campos en inglés: title, author, publisher, year, category)
| Método | Ruta          | Descripción              | Código OK |
|--------|---------------|--------------------------|-----------|
| GET    | /books/       | Listar libros            | 200       |
| GET    | /books/{id}   | Obtener libro por ID     | 200       |
| POST   | /books/       | Crear libro              | 201       |
| PUT    | /books/{id}   | Actualizar libro         | 200       |
| DELETE | /books/{id}   | Eliminar libro           | 204       |

### Loans  (campos: userId, inventoryNumber)
| Método | Ruta           | Descripción              | Código OK |
|--------|----------------|--------------------------|-----------|
| POST   | /loans/        | Crear préstamo           | 201       |
| POST   | /loans/return  | Registrar devolución     | 200       |

## Procedimientos almacenados usados
- `RealizarPrestamo(idUsuario, numInventario)` — valida sanciones y disponibilidad
- `DevolverLibro(idUsuario, numInventario)` — registra devolución y sanciones si procede

## Reiniciar solo la API (tras cambios en el código)
```bash
docker compose restart python
```

## Ver logs
```bash
docker compose logs -f python
```
