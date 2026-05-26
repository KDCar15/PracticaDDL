/* ================================================
   SCRIPT: bd_universidad
   Motor:  Microsoft SQL Server 2019/2022
   Autor:  [tu nombre]
   Fecha:  [fecha]
   ================================================ */

-- ============ SECCIÓN DOWN (limpiar primero) ============
USE master 
GO

DROP DATABASE IF EXISTS bd_universidad
GO

------------------------
-- Ejercicio 1
------------------------

-- ============ SECCIÓN UP (construir) ============
CREATE DATABASE bd_universidad
GO
USE bd_universidad
GO

SELECT name FROM sys.databases;
SELECT SERVERPROPERTY('Collation'); 

------------------------
-- Ejercicio 2
------------------------
CREATE TABLE CARRERA (
	id_carrera INT PRIMARY KEY IDENTITY(1,1), -- Primary Key definida en línea
	nombre NVARCHAR(100),
	duracion_anios TINYINT,
	modalidad NVARCHAR(20),
	CONSTRAINT ck_modalidad CHECK(modalidad IN (N'Presencial', N'Virtual', N'Semipresencial')),
)
GO

CREATE TABLE MATERIA (
	id_materia INT IDENTITY(1,1),
	codigo NVARCHAR(15),
	nombre NVARCHAR(100),
	creditos TINYINT,
	semestre TINYINT,
	CONSTRAINT pk_materia PRIMARY KEY(id_materia), -- Primary Key definida en constraint
	CONSTRAINT ck_creditos_materia CHECK (creditos > 0),
	CONSTRAINT ck_semestre CHECK (semestre BETWEEN 1 AND 10)
)
GO

------------------------
-- Ejercicio 3
------------------------

CREATE TABLE ESTUDIANTE (
    id_estudiante   INT IDENTITY(1,1) PRIMARY KEY,
    carnet          NVARCHAR(10)  NOT NULL UNIQUE,
    nombre_completo NVARCHAR(150) NOT NULL,
    fecha_nacimiento DATE          NULL,
    email           NVARCHAR(100) NOT NULL UNIQUE,
    id_carrera      INT           NOT NULL,
    CONSTRAINT fk_estudiante_carrera FOREIGN KEY (id_carrera)
        REFERENCES CARRERA (id_carrera)
        ON DELETE NO ACTION
        ON UPDATE CASCADE
)
GO

------------------------
-- Ejercicio 4
------------------------

CREATE TABLE Inscripcion(
	id_inscripcion INT PRIMARY KEY IDENTITY(1,1),
	id_estudiante INT,
	id_materia INT,
	anio SMALLINT NOT NULL,
	periodo NVARCHAR(3) NOT NULL,
	nota_final DECIMAL(4,2) NULL,
	CONSTRAINT fk_estudiante FOREIGN KEY(id_estudiante) REFERENCES ESTUDIANTE(id_estudiante),
	CONSTRAINT fK_materia FOREIGN KEY(id_materia) REFERENCES MATERIA(id_materia),
	CONSTRAINT uq_inscripcion UNIQUE (id_estudiante, id_materia, anio, periodo)
)
GO

------------------------
-- Ejercicio 5
------------------------

-- SQL Server: ADD sin la palabra COLUMN
ALTER TABLE ESTUDIANTE
    ADD telefono NVARCHAR(20) NULL;
GO

-- Agregar múltiples columnas en un solo ALTER
ALTER TABLE ESTUDIANTE
    ADD
        estado   NVARCHAR(10) NOT NULL DEFAULT N'Activo',
        CONSTRAINT ck_estado_valido CHECK (estado IN (N'Activo', N'Inactivo'));
GO

-- Agrega la columna descripción a la tabla materia
ALTER TABLE MATERIA
    ADD
        descripcion NVARCHAR(MAX) NULL
GO

------------------------
-- Ejercicio 6
------------------------

-- Modificar tipo de dato de una columna
ALTER TABLE ESTUDIANTE
    ALTER COLUMN telefono NVARCHAR(25) NULL;
GO 

-- Renombrar columna: NO existe RENAME COLUMN en T-SQL
-- Se usa el procedimiento del sistema sp_rename
EXEC sp_rename
    N'CARRERA.duracion_anios',  -- nombre actual: tabla.columna
    N'duracion',                  -- nuevo nombre
    N'COLUMN';                    -- tipo: COLUMN, OBJECT, INDEX
GO

-- Modificar nota_final en inscripcion de Decimal(4,2) a Decimal(5,2)
ALTER TABLE INSCRIPCION
    ALTER COLUMN nota_final Decimal(5,2) NULL;
GO
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'INSCRIPCION' 
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'CARRERA' 
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'ESTUDIANTE' 
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'MATERIA' 
------------------------
-- Ejercicio 7
------------------------

-- Gestionar restricciones
-- Ver todos los constraints de la BD
SELECT TABLE_NAME, CONSTRAINT_NAME, CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
ORDER BY TABLE_NAME;
-- Ver todos los CHECK constraints de una tabla
SELECT name, definition
FROM sys.check_constraints
WHERE parent_object_id = OBJECT_ID(N'MATERIA');

ALTER TABLE CARRERA
    ADD CONSTRAINT ck_duracion_carrera CHECK (duracion BETWEEN 3 AND 6)
GO
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'CARRERA' 

CREATE NONCLUSTERED INDEX IX_estudiante_email ON ESTUDIANTE (email)
GO

ALTER TABLE MATERIA 
	DROP CONSTRAINT ck_semestre
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'MATERIA' 
GO

ALTER TABLE MATERIA
    ADD CONSTRAINT ck_semestre_valido CHECK (semestre BETWEEN 1 AND 10)
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'MATERIA' 
GO

SELECT * FROM INSCRIPCION

SELECT * FROM INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS;

------------------------
-- Ejercicio 8
------------------------
-- 1. Verificar si hay DEFAULT constraint ligado a la columna
SELECT d.name AS default_name
FROM sys.default_constraints d
JOIN sys.columns c ON d.parent_column_id = c.column_id
    AND d.parent_object_id = c.object_id
WHERE c.object_id = OBJECT_ID(N'MATERIA')
    AND c.name = N'descripcion';

-- 2. Si existe, eliminarlo primero
-- ALTER TABLE MATERIA DROP CONSTRAINT nombre_del_default;

-- 3. Ahora sí eliminar la columna
ALTER TABLE MATERIA
    DROP COLUMN descripcion;
GO
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'MATERIA' 

SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'MATERIA';

------------------------
-- Ejercicio 09
------------------------
-- SQL Server 2016+: DROP TABLE IF EXISTS
DROP TABLE IF EXISTS INSCRIPCION;
DROP TABLE IF EXISTS ESTUDIANTE;
DROP TABLE IF EXISTS MATERIA;
DROP TABLE IF EXISTS CARRERA;
GO

-- Explica en comentarios por qué ese orden es obligatorio y qué lo impone a nivel de motor

-- Alternativa compatible con versiones anteriores:
IF OBJECT_ID(N'INSCRIPCION', N'U') IS NOT NULL
    DROP TABLE INSCRIPCION;

    CREATE TABLE CARRERA (
	id_carrera INT PRIMARY KEY IDENTITY(1,1), -- Primary Key definida en línea
	nombre NVARCHAR(100),
	duracion_anios TINYINT,
	modalidad NVARCHAR(20),
	CONSTRAINT ck_modalidad CHECK(modalidad IN (N'Presencial', N'Virtual', N'Semipresencial')),
)
GO

------------------------
-- Ejercicio 10
------------------------

-- Recrear las tablas
CREATE TABLE MATERIA (
	id_materia INT IDENTITY(1,1),
	codigo NVARCHAR(15),
	nombre NVARCHAR(100),
	creditos TINYINT,
	semestre TINYINT,
	CONSTRAINT pk_materia PRIMARY KEY(id_materia), -- Primary Key definida en constraint
	CONSTRAINT ck_creditos_materia CHECK (creditos > 0),
	CONSTRAINT ck_semestre CHECK (semestre BETWEEN 1 AND 10)
);
CREATE TABLE ESTUDIANTE (
    id_estudiante   INT IDENTITY(1,1) PRIMARY KEY,
    carnet          NVARCHAR(10)  NOT NULL UNIQUE,
    nombre_completo NVARCHAR(150) NOT NULL,
    fecha_nacimiento DATE          NULL,
    email           NVARCHAR(100) NOT NULL UNIQUE,
    id_carrera      INT           NOT NULL,
    CONSTRAINT fk_estudiante_carrera FOREIGN KEY (id_carrera)
        REFERENCES CARRERA (id_carrera)
        ON DELETE NO ACTION
        ON UPDATE CASCADE
);
CREATE TABLE Inscripcion(
	id_inscripcion INT PRIMARY KEY IDENTITY(1,1),
	id_estudiante INT,
	id_materia INT,
	anio SMALLINT NOT NULL,
	periodo NVARCHAR(3) NOT NULL,
	nota_final DECIMAL(4,2) NULL,
	CONSTRAINT fk_estudiante FOREIGN KEY(id_estudiante) REFERENCES ESTUDIANTE(id_estudiante),
	CONSTRAINT fK_materia FOREIGN KEY(id_materia) REFERENCES MATERIA(id_materia),
	CONSTRAINT uq_inscripcion UNIQUE (id_estudiante, id_materia, anio, periodo)
);



INSERT INTO CARRERA(nombre, duracion_anios, modalidad) VALUES
	(N'Ingeniería en sistemas', 3, N'Virtual')
GO
INSERT INTO MATERIA(codigo, nombre, creditos, semestre) VALUES
	(N'CYL-2502', N'Comunicación y lenguaje', 2, 2),
	(N'PST-2036', N'Programación estructurada', 2, 2),
	(N'BBD-6712', N'Base de datos', 2, 2)
GO
INSERT INTO ESTUDIANTE(carnet, nombre_completo, fecha_nacimiento, email, id_carrera) VALUES
	(N'25012736', N'Charlotte Daniela Aguirre Molina', N'2008-04-15', N'charlottea1548@gmail.com', 1)
GO

-- Experimento

INSERT INTO INSCRIPCION(id_estudiante, id_materia, anio, periodo) VALUES
	(1, 1, 2, 'APA'),
	(1, 2, 2, 'APA'),
	(1, 3, 2, 'APA')
SELECT * FROM INSCRIPCION
GO

DELETE FROM INSCRIPCION WHERE id_estudiante = 1
SELECT * FROM Inscripcion
GO

INSERT INTO INSCRIPCION(id_estudiante, id_materia, anio, periodo) VALUES
	(1, 1, 2, 'APA'),
	(1, 2, 2, 'APA'),
	(1, 3, 2, 'APA')
SELECT * FROM Inscripcion
GO

TRUNCATE TABLE INSCRIPCION
SELECT * FROM Inscripcion
GO

INSERT INTO INSCRIPCION(id_estudiante, id_materia, anio, periodo) VALUES
	(1, 1, 2, 'APA'),
	(1, 2, 2, 'APA'),
	(1, 3, 2, 'APA')
SELECT * FROM Inscripcion
GO

BEGIN TRANSACTION
	TRUNCATE TABLE INSCRIPCION
ROLLBACK
GO