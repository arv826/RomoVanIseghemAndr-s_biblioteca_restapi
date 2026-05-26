-- ============================================================
-- Base de datos: PrestamosBiblioteca
-- ============================================================
CREATE DATABASE IF NOT EXISTS PrestamosBiblioteca;
USE PrestamosBiblioteca;

SET FOREIGN_KEY_CHECKS = 0;

-- ------------------------------------------------------------
-- Tablas de catálogo
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Categoria (
    categoria VARCHAR(100) PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS Estado (
    estado VARCHAR(50) PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS TipoUsuario (
    tipo VARCHAR(50) PRIMARY KEY
);

-- ------------------------------------------------------------
-- Tabla: Usuario
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Usuario (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(100) NOT NULL,
    apellidos       VARCHAR(150) NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    telefono        VARCHAR(20),
    tipoUsuario     VARCHAR(50),
    sancionadoHasta DATETIME DEFAULT NULL,
    FOREIGN KEY (tipoUsuario) REFERENCES TipoUsuario(tipo)
);

-- ------------------------------------------------------------
-- Tabla: Libro
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Libro (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    titulo      VARCHAR(200) NOT NULL,
    autor       VARCHAR(150) NOT NULL,
    editorial   VARCHAR(150),
    publicadoEn INT,
    categoria   VARCHAR(100),
    FOREIGN KEY (categoria) REFERENCES Categoria(categoria)
);

-- ------------------------------------------------------------
-- Tabla: Ejemplar
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Ejemplar (
    numeroInventario VARCHAR(50) PRIMARY KEY,
    estado           VARCHAR(50) DEFAULT 'Disponible',
    idLibro          INT NOT NULL,
    FOREIGN KEY (idLibro) REFERENCES Libro(id),
    FOREIGN KEY (estado)  REFERENCES Estado(estado)
);

-- ------------------------------------------------------------
-- Tabla: Prestamo
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Prestamo (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    numeroInventario VARCHAR(50) NOT NULL,
    idUsuario        INT NOT NULL,
    fechaPrestamo    DATETIME NOT NULL,
    fechaLimite      DATETIME NOT NULL,
    fechaDevolucion  DATETIME DEFAULT NULL,
    CONSTRAINT chk_fechas_prestamo
        CHECK (fechaDevolucion IS NULL OR fechaDevolucion >= fechaPrestamo),
    FOREIGN KEY (numeroInventario) REFERENCES Ejemplar(numeroInventario),
    FOREIGN KEY (idUsuario)        REFERENCES Usuario(id)
);

-- ------------------------------------------------------------
-- Tabla: HistorialPrestamos
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS HistorialPrestamos (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    numeroInventario VARCHAR(50) NOT NULL,
    idUsuario        INT NOT NULL,
    fechaPrestamo    DATETIME NOT NULL,
    fechaDevolucion  DATETIME,
    FOREIGN KEY (numeroInventario) REFERENCES Ejemplar(numeroInventario),
    FOREIGN KEY (idUsuario)        REFERENCES Usuario(id)
);

-- ------------------------------------------------------------
-- Tabla: Sancion
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Sancion (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    idUsuario        INT NOT NULL,
    numeroInventario VARCHAR(50) NOT NULL,
    fechaInicio      DATETIME NOT NULL,
    fechaFin         DATETIME NOT NULL,
    FOREIGN KEY (idUsuario)        REFERENCES Usuario(id),
    FOREIGN KEY (numeroInventario) REFERENCES Ejemplar(numeroInventario)
);

-- ------------------------------------------------------------
-- Tabla: Reserva
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Reserva (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    idLibro      INT NOT NULL,
    idUsuario    INT NOT NULL,
    fechaReserva DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (idLibro)   REFERENCES Libro(id),
    FOREIGN KEY (idUsuario) REFERENCES Usuario(id)
);

-- ------------------------------------------------------------
-- Tabla: Reseña
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Reseña (
    idUsuario  INT NOT NULL,
    idLibro    INT NOT NULL,
    valoracion TINYINT,
    opinion    TEXT,
    PRIMARY KEY (idUsuario, idLibro),
    CONSTRAINT chk_valoracion CHECK (valoracion BETWEEN 1 AND 5),
    FOREIGN KEY (idLibro)   REFERENCES Libro(id),
    FOREIGN KEY (idUsuario) REFERENCES Usuario(id)
);

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- Datos de catálogo
-- ============================================================
INSERT IGNORE INTO TipoUsuario (tipo) VALUES
    ('alumno'), ('profesor'), ('personal');

INSERT IGNORE INTO Estado (estado) VALUES
    ('Disponible'), ('Prestado'), ('Reservado'), ('Dañado'),
    ('Extraviado'), ('En reparación'), ('Nuevo'), ('Usado'),
    ('En espera'), ('Retirado'), ('En tránsito'), ('En revisión'),
    ('En inventario'), ('En cuarentena'), ('En restauración'),
    ('En proceso'), ('En evaluación'), ('En archivo');

INSERT IGNORE INTO Categoria (categoria) VALUES
    ('Ficción'), ('No Ficción'), ('Historia'), ('Biografía'),
    ('Fantasía'), ('Misterio'), ('Romance'), ('Terror'), ('Aventura'),
    ('Infantil'), ('Juvenil'), ('Educación'), ('Arte'), ('Cómics'),
    ('Cocina'), ('Deportes'), ('Tecnología'), ('Salud'), ('Viajes'),
    ('Psicología'), ('Negocios'), ('Autoayuda'), ('Religión'),
    ('Filosofía'), ('Ciencia'), ('Clásico'), ('Novela'), ('Distopía');

-- ============================================================
-- Datos de ejemplo
-- ============================================================
INSERT IGNORE INTO Usuario (nombre, apellidos, email, telefono, tipoUsuario) VALUES
    ('Ana',    'García López',    'ana@ual.es',    '600111222', 'alumno'),
    ('Luis',   'Martínez Ruiz',   'luis@ual.es',   '600333444', 'profesor'),
    ('María',  'López Fernández', 'maria@ual.es',  '600555666', 'alumno'),
    ('Carlos', 'Pérez Gómez',     'carlos@ual.es', '600777888', 'alumno');

INSERT IGNORE INTO Libro (titulo, autor, editorial, publicadoEn, categoria) VALUES
    ('Don Quijote de la Mancha',     'Miguel de Cervantes',      'Alfaguara',    1605, 'Clásico'),
    ('Cien años de soledad',         'Gabriel García Márquez',   'Sudamericana', 1967, 'Ficción'),
    ('El principito',                'Antoine de Saint-Exupéry', 'Salamandra',   1943, 'Infantil'),
    ('1984',                         'George Orwell',            'Destino',      1949, 'Ciencia'),
    ('El amor en los tiempos del cólera', 'Gabriel García Márquez', 'Oveja Negra', 1985, 'Ficción');

INSERT IGNORE INTO Ejemplar (numeroInventario, estado, idLibro) VALUES
    ('INV001', 'Disponible', 1),
    ('INV002', 'Disponible', 1),
    ('INV003', 'Disponible', 2),
    ('INV004', 'Disponible', 3),
    ('INV005', 'Disponible', 4),
    ('INV006', 'Disponible', 5);

-- ============================================================
-- Procedimientos almacenados
-- ============================================================
DROP PROCEDURE IF EXISTS RealizarPrestamo;
DROP PROCEDURE IF EXISTS DevolverLibro;
DROP PROCEDURE IF EXISTS VerificarSanciones;

DELIMITER //

CREATE PROCEDURE RealizarPrestamo(
    IN idUsuario_p INT,
    IN numInventario_p VARCHAR(255)
)
BEGIN
    DECLARE fechaSancion DATETIME;
    DECLARE n_ejemplares_disponibles INT;
    DECLARE fechaInicio_p DATETIME;
    DECLARE fechaLimite_p DATETIME;

    SET fechaInicio_p = NOW();
    SET fechaLimite_p = DATE_ADD(fechaInicio_p, INTERVAL 7 DAY);

    -- Comprobar si está sancionado
    SELECT u.sancionadoHasta INTO fechaSancion
    FROM usuario u
    WHERE u.id = idUsuario_p AND CURDATE() <= u.sancionadoHasta
    LIMIT 1;

    IF fechaSancion IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El usuario está sancionado';
    END IF;

    -- Comprobar si el ejemplar está disponible
    SELECT COUNT(*) INTO n_ejemplares_disponibles
    FROM ejemplar e
    WHERE e.numeroInventario = numInventario_p
      AND e.estado = 'Disponible';

    IF n_ejemplares_disponibles = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No hay ejemplares disponibles.';
    END IF;

    -- Insertar préstamo
    INSERT INTO prestamo(numeroInventario, idUsuario, fechaPrestamo, fechaLimite)
    VALUES(numInventario_p, idUsuario_p, fechaInicio_p, fechaLimite_p);

    -- Actualizar estado del ejemplar
    UPDATE ejemplar e
    SET estado = 'Prestado'
    WHERE e.numeroInventario = numInventario_p;

    -- Eliminar reserva si existe
    DELETE FROM reserva
    WHERE reserva.idUsuario = idUsuario_p
      AND reserva.idLibro = (
          SELECT idLibro FROM ejemplar
          WHERE ejemplar.numeroInventario = numInventario_p
      );
END//

CREATE PROCEDURE DevolverLibro(
    IN idUsuario_p INT,
    IN numInventario_p VARCHAR(255)
)
BEGIN
    DECLARE idUsuario_temp INT;
    DECLARE fechaPrestamo_temp DATETIME;
    DECLARE fechaLimite_temp DATETIME;
    DECLARE fechaDevolucion_temp DATETIME;
    DECLARE sancionadoHastaFecha DATETIME;

    SET fechaDevolucion_temp = NOW();

    -- Comprobar si existe préstamo activo
    SELECT p.idUsuario, p.fechaPrestamo, p.fechaLimite
    INTO idUsuario_temp, fechaPrestamo_temp, fechaLimite_temp
    FROM prestamo p
    WHERE p.numeroInventario = numInventario_p
      AND p.idUsuario = idUsuario_p
    LIMIT 1;

    IF idUsuario_temp IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El ejemplar no está prestado';
    END IF;

    -- Eliminar préstamo activo
    DELETE FROM prestamo
    WHERE prestamo.numeroInventario = numInventario_p
      AND prestamo.idUsuario = idUsuario_p;

    -- Actualizar estado del ejemplar
    UPDATE ejemplar e
    SET e.estado = 'Disponible'
    WHERE e.numeroInventario = numInventario_p;

    -- Insertar en historial
    INSERT INTO historialprestamos(numeroInventario, idUsuario, fechaPrestamo, fechaDevolucion)
    VALUES (numInventario_p, idUsuario_temp, fechaPrestamo_temp, fechaDevolucion_temp);

    -- Sancionar si devuelve tarde
    IF fechaLimite_temp < fechaDevolucion_temp THEN
        SET sancionadoHastaFecha = DATE_ADD(fechaDevolucion_temp, INTERVAL 7 DAY);

        INSERT INTO Sancion (idUsuario, numeroInventario, fechaInicio, fechaFin)
        VALUES (idUsuario_temp, numInventario_p, fechaDevolucion_temp, sancionadoHastaFecha);

        UPDATE usuario u
        SET u.sancionadoHasta = sancionadoHastaFecha
        WHERE u.id = idUsuario_temp;
    END IF;
END//

CREATE PROCEDURE VerificarSanciones()
BEGIN
    UPDATE usuario
    SET sancionadoHasta = NULL
    WHERE sancionadoHasta < NOW();
END//

DELIMITER ;

-- ============================================================
-- Evento: VerificarSancionesDiarias
-- ============================================================
DROP EVENT IF EXISTS VerificarSancionesDiarias;

CREATE EVENT VerificarSancionesDiarias
ON SCHEDULE EVERY 1 DAY
STARTS TIMESTAMP(CURRENT_DATE, '00:01:00')
DO
    CALL VerificarSanciones();

-- ============================================================
-- Usuario de acceso para la API
-- ============================================================
-- CREATE USER IF NOT EXISTS 'biblioteca'@'%' IDENTIFIED BY 'biblioteca123';
-- GRANT ALL PRIVILEGES ON PrestamosBiblioteca.* TO 'biblioteca'@'%';
-- FLUSH PRIVILEGES;
