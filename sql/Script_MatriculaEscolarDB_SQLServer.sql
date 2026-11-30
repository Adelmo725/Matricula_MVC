IF DB_ID(N'MatriculaEscolarDB') IS NULL
BEGIN
    CREATE DATABASE MatriculaEscolarDB;
END;
GO

USE MatriculaEscolarDB;
GO

SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

-- 1. Periodos escolares (estructura original)
IF OBJECT_ID(N'dbo.PeriodoEscolar', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PeriodoEscolar (
        id_periodo INT IDENTITY(1,1) PRIMARY KEY,
        anio INT NOT NULL UNIQUE,
        descripcion VARCHAR(100) NOT NULL,
        fecha_inicio DATE NOT NULL,
        fecha_fin DATE NOT NULL,
        estado VARCHAR(15) NOT NULL CHECK (estado IN ('ABIERTO', 'CERRADO')),
        CONSTRAINT CHK_FechasPeriodo CHECK (fecha_fin > fecha_inicio)
    );
END;
GO

-- Tabla Periodo esperada por Matricula_MVC
IF OBJECT_ID(N'dbo.Periodo', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Periodo (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Periodo PRIMARY KEY,
        nombre nvarchar(40) NOT NULL CONSTRAINT UQ_Periodo_nombre UNIQUE,
        abierto bit NOT NULL CONSTRAINT DF_Periodo_abierto DEFAULT (0),
        CONSTRAINT CK_Periodo_nombre CHECK (LEN(LTRIM(RTRIM(nombre))) > 0)
    );
END;
GO

-- 2. Jornadas
IF OBJECT_ID(N'dbo.Jornada', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Jornada (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Jornada PRIMARY KEY,
        nombre nvarchar(40) NOT NULL CONSTRAINT UQ_Jornada_nombre UNIQUE,
        CONSTRAINT CK_Jornada_nombre CHECK (LEN(LTRIM(RTRIM(nombre))) > 0)
    );
END;
GO

-- 3. Grados
IF OBJECT_ID(N'dbo.Grado', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Grado (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Grado PRIMARY KEY,
        numero_grado int NULL UNIQUE CHECK (numero_grado IS NULL OR numero_grado BETWEEN 1 AND 6),
        nombre nvarchar(40) NOT NULL CONSTRAINT UQ_Grado_nombre UNIQUE,
        CONSTRAINT CK_Grado_nombre CHECK (LEN(LTRIM(RTRIM(nombre))) > 0)
    );
END;
GO

-- 4. Especialidades docentes
IF OBJECT_ID(N'dbo.Especialidad', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Especialidad (
        id_especialidad INT IDENTITY(1,1) PRIMARY KEY,
        nombre VARCHAR(80) NOT NULL UNIQUE
    );
END;
GO

-- 5. Maestros
IF OBJECT_ID(N'dbo.Maestro', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Maestro (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Maestro PRIMARY KEY,
        identidad nvarchar(25) NULL,
        nombre nvarchar(100) NOT NULL,
        telefono nvarchar(25) NULL,
        correo nvarchar(100) NULL,
        especialidad nvarchar(80) NOT NULL,
        activo bit NOT NULL DEFAULT (1),
        CONSTRAINT CK_Maestro_nombre CHECK (LEN(LTRIM(RTRIM(nombre))) > 0),
        CONSTRAINT CK_Maestro_especialidad CHECK (LEN(LTRIM(RTRIM(especialidad))) > 0)
    );
END;
GO

-- 6. Asignaturas
IF OBJECT_ID(N'dbo.Asignatura', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Asignatura (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Asignatura PRIMARY KEY,
        codigo nvarchar(20) NULL,
        nombre nvarchar(80) NOT NULL CONSTRAINT UQ_Asignatura_nombre UNIQUE,
        grado_id int NULL REFERENCES dbo.Grado(id),
        CONSTRAINT CK_Asignatura_nombre CHECK (LEN(LTRIM(RTRIM(nombre))) > 0)
    );
END;
GO

-- 7. Secciones
IF OBJECT_ID(N'dbo.Seccion', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Seccion (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Seccion PRIMARY KEY,
        grado_id int NOT NULL,
        jornada_id int NOT NULL,
        periodo_id int NOT NULL,
        maestro_id int NOT NULL,
        nombre nvarchar(30) NOT NULL,
        cupo int NOT NULL,
        CONSTRAINT UQ_Seccion_grado_jornada_periodo_nombre
            UNIQUE (grado_id, jornada_id, periodo_id, nombre),
        CONSTRAINT UQ_Seccion_periodo_id UNIQUE (periodo_id, id),
        CONSTRAINT FK_Seccion_Grado FOREIGN KEY (grado_id) REFERENCES dbo.Grado (id),
        CONSTRAINT FK_Seccion_Jornada FOREIGN KEY (jornada_id) REFERENCES dbo.Jornada (id),
        CONSTRAINT FK_Seccion_Periodo FOREIGN KEY (periodo_id) REFERENCES dbo.Periodo (id),
        CONSTRAINT FK_Seccion_Maestro FOREIGN KEY (maestro_id) REFERENCES dbo.Maestro (id),
        CONSTRAINT CK_Seccion_nombre CHECK (LEN(LTRIM(RTRIM(nombre))) > 0),
        CONSTRAINT CK_Seccion_cupo CHECK (cupo > 0)
    );
END;
GO

-- 8. Asignacion de docentes
IF OBJECT_ID(N'dbo.Asignacion', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Asignacion (
        seccion_id int NOT NULL,
        asignatura_id int NOT NULL,
        maestro_id int NOT NULL,
        CONSTRAINT PK_Asignacion PRIMARY KEY (seccion_id, asignatura_id),
        CONSTRAINT FK_Asignacion_Seccion FOREIGN KEY (seccion_id) REFERENCES dbo.Seccion (id),
        CONSTRAINT FK_Asignacion_Asignatura FOREIGN KEY (asignatura_id) REFERENCES dbo.Asignatura (id),
        CONSTRAINT FK_Asignacion_Maestro FOREIGN KEY (maestro_id) REFERENCES dbo.Maestro (id)
    );
END;
GO

-- 9. Alumnos
IF OBJECT_ID(N'dbo.Alumno', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Alumno (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Alumno PRIMARY KEY,
        codigo nvarchar(25) NOT NULL CONSTRAINT UQ_Alumno_codigo UNIQUE,
        nombre nvarchar(100) NOT NULL,
        fecha_nacimiento date NULL,
        genero char(1) NULL CHECK (genero IS NULL OR genero IN ('M', 'F')),
        direccion nvarchar(200) NULL,
        tipo_ingreso nvarchar(15) NULL CHECK (tipo_ingreso IS NULL OR tipo_ingreso IN ('NUEVO', 'REINGRESO')),
        activo bit NOT NULL DEFAULT (1),
        CONSTRAINT CK_Alumno_codigo CHECK (LEN(LTRIM(RTRIM(codigo))) > 0),
        CONSTRAINT CK_Alumno_nombre CHECK (LEN(LTRIM(RTRIM(nombre))) > 0)
    );
END;
GO

-- 10. Responsables
IF OBJECT_ID(N'dbo.Responsable', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Responsable (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Responsable PRIMARY KEY,
        identidad nvarchar(25) NOT NULL CONSTRAINT UQ_Responsable_identidad UNIQUE,
        nombre nvarchar(100) NOT NULL,
        telefono nvarchar(35) NOT NULL,
        telefono_emergencia nvarchar(35) NULL,
        ocupacion nvarchar(80) NULL,
        direccion nvarchar(200) NULL,
        CONSTRAINT CK_Responsable_identidad CHECK (LEN(LTRIM(RTRIM(identidad))) > 0),
        CONSTRAINT CK_Responsable_nombre CHECK (LEN(LTRIM(RTRIM(nombre))) > 0),
        CONSTRAINT CK_Responsable_telefono CHECK (LEN(LTRIM(RTRIM(telefono))) > 0)
    );
END;
GO

-- 11. Relacion AlumnoResponsable
IF OBJECT_ID(N'dbo.AlumnoResponsable', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AlumnoResponsable (
        alumno_id int NOT NULL,
        responsable_id int NOT NULL,
        parentesco nvarchar(40) NOT NULL,
        principal bit NOT NULL CONSTRAINT DF_AlumnoResponsable_principal DEFAULT (0),
        emergencia bit NOT NULL CONSTRAINT DF_AlumnoResponsable_emergencia DEFAULT (0),
        CONSTRAINT PK_AlumnoResponsable PRIMARY KEY (alumno_id, responsable_id),
        CONSTRAINT FK_AlumnoResponsable_Alumno FOREIGN KEY (alumno_id) REFERENCES dbo.Alumno (id),
        CONSTRAINT FK_AlumnoResponsable_Responsable FOREIGN KEY (responsable_id) REFERENCES dbo.Responsable (id),
        CONSTRAINT CK_AlumnoResponsable_parentesco CHECK (LEN(LTRIM(RTRIM(parentesco))) > 0)
    );
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'dbo.AlumnoResponsable') AND name = N'UX_AlumnoResponsable_principal'
)
    CREATE UNIQUE INDEX UX_AlumnoResponsable_principal
        ON dbo.AlumnoResponsable (alumno_id) WHERE principal = 1;
GO

-- 12. Matriculas
IF OBJECT_ID(N'dbo.Matricula', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Matricula (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Matricula PRIMARY KEY,
        alumno_id int NOT NULL,
        seccion_id int NOT NULL,
        activa bit NOT NULL CONSTRAINT DF_Matricula_activa DEFAULT (1),
        fecha datetime2 NOT NULL CONSTRAINT DF_Matricula_fecha DEFAULT (SYSDATETIME()),
        cancelada_en datetime2 NULL,
        observaciones nvarchar(250) NULL,
        CONSTRAINT FK_Matricula_Alumno FOREIGN KEY (alumno_id) REFERENCES dbo.Alumno (id),
        CONSTRAINT FK_Matricula_Seccion FOREIGN KEY (seccion_id) REFERENCES dbo.Seccion (id),
        CONSTRAINT CK_Matricula_cancelacion CHECK (
            (activa = 1 AND cancelada_en IS NULL) OR (activa = 0 AND cancelada_en IS NOT NULL)
        )
    );
END;
GO

-- 13. HistorialMatricula
IF OBJECT_ID(N'dbo.HistorialMatricula', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.HistorialMatricula (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_HistorialMatricula PRIMARY KEY,
        matricula_id int NOT NULL,
        seccion_id int NOT NULL,
        evento nvarchar(20) NOT NULL,
        fecha datetime2 NOT NULL CONSTRAINT DF_HistorialMatricula_fecha DEFAULT (SYSDATETIME()),
        motivo nvarchar(200) NULL,
        CONSTRAINT FK_HistorialMatricula_Matricula FOREIGN KEY (matricula_id) REFERENCES dbo.Matricula (id),
        CONSTRAINT FK_HistorialMatricula_Seccion FOREIGN KEY (seccion_id) REFERENCES dbo.Seccion (id),
        CONSTRAINT CK_HistorialMatricula_evento CHECK (evento IN (N'ALTA', N'CORRECCION', N'CANCELACION'))
    );
END;
GO

IF OBJECT_ID(N'dbo.MatriculaActivaPorPeriodo', N'V') IS NULL
    EXEC(N'CREATE VIEW dbo.MatriculaActivaPorPeriodo WITH SCHEMABINDING AS
        SELECT m.alumno_id, s.periodo_id
        FROM dbo.Matricula AS m
        JOIN dbo.Seccion AS s ON s.id = m.seccion_id
        WHERE m.activa = 1;');
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'dbo.MatriculaActivaPorPeriodo')
        AND name = N'UX_MatriculaActivaPorPeriodo'
)
    CREATE UNIQUE CLUSTERED INDEX UX_MatriculaActivaPorPeriodo
        ON dbo.MatriculaActivaPorPeriodo (alumno_id, periodo_id);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'dbo.Matricula') AND name = N'IX_Matricula_seccion_activa'
)
    CREATE INDEX IX_Matricula_seccion_activa ON dbo.Matricula (seccion_id, activa);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'dbo.HistorialMatricula') AND name = N'IX_HistorialMatricula_matricula'
)
    CREATE INDEX IX_HistorialMatricula_matricula ON dbo.HistorialMatricula (matricula_id, fecha, id);
GO

IF DATABASE_PRINCIPAL_ID(N'MatriculaOperador') IS NULL
    CREATE ROLE MatriculaOperador AUTHORIZATION dbo;
GO

GRANT SELECT, INSERT ON OBJECT::dbo.Grado TO MatriculaOperador;
GRANT SELECT, INSERT ON OBJECT::dbo.Jornada TO MatriculaOperador;
GRANT SELECT, INSERT ON OBJECT::dbo.Periodo TO MatriculaOperador;
GRANT UPDATE (abierto) ON OBJECT::dbo.Periodo TO MatriculaOperador;
GRANT SELECT, INSERT ON OBJECT::dbo.Maestro TO MatriculaOperador;
GRANT SELECT, INSERT ON OBJECT::dbo.Asignatura TO MatriculaOperador;
GRANT SELECT, INSERT ON OBJECT::dbo.Alumno TO MatriculaOperador;
GRANT SELECT, INSERT ON OBJECT::dbo.Responsable TO MatriculaOperador;
GRANT SELECT, INSERT ON OBJECT::dbo.AlumnoResponsable TO MatriculaOperador;
GRANT UPDATE (parentesco, principal, emergencia) ON OBJECT::dbo.AlumnoResponsable TO MatriculaOperador;
GRANT SELECT, INSERT ON OBJECT::dbo.Seccion TO MatriculaOperador;
GRANT UPDATE (cupo) ON OBJECT::dbo.Seccion TO MatriculaOperador;
GRANT SELECT, INSERT ON OBJECT::dbo.Asignacion TO MatriculaOperador;
GRANT UPDATE (maestro_id) ON OBJECT::dbo.Asignacion TO MatriculaOperador;
GRANT SELECT, INSERT ON OBJECT::dbo.Matricula TO MatriculaOperador;
GRANT UPDATE (seccion_id, activa, cancelada_en) ON OBJECT::dbo.Matricula TO MatriculaOperador;
GRANT SELECT, INSERT ON OBJECT::dbo.HistorialMatricula TO MatriculaOperador;
GO

-- Datos iniciales y de prueba
IF NOT EXISTS (SELECT 1 FROM dbo.PeriodoEscolar WHERE anio = 2025)
    INSERT INTO dbo.PeriodoEscolar (anio, descripcion, fecha_inicio, fecha_fin, estado)
    VALUES (2025, 'Año Lectivo 2025', '2025-02-01', '2025-11-30', 'CERRADO'),
           (2026, 'Año Lectivo 2026', '2026-02-01', '2026-11-30', 'ABIERTO');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Periodo WHERE nombre = N'2026')
    INSERT INTO dbo.Periodo (nombre, abierto) VALUES (N'2026', 1), (N'2025', 0);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Jornada WHERE nombre = N'Matutina')
    INSERT INTO dbo.Jornada (nombre) VALUES (N'Matutina'), (N'Vespertina');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Grado WHERE nombre = N'Primer Grado')
    INSERT INTO dbo.Grado (numero_grado, nombre) VALUES
        (1, N'Primer Grado'), (2, N'Segundo Grado'), (3, N'Tercer Grado'),
        (4, N'Cuarto Grado'), (5, N'Quinto Grado'), (6, N'Sexto Grado');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Especialidad WHERE nombre = 'Educación Primaria General')
    INSERT INTO dbo.Especialidad (nombre) VALUES
        ('Educación Primaria General'),
        ('Matemáticas y Ciencias Naturales'),
        ('Español y Estudios Sociales'),
        ('Inglés e Informática');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Maestro WHERE identidad = N'0801-1985-00112')
    INSERT INTO dbo.Maestro (identidad, nombre, telefono, correo, especialidad, activo)
    VALUES
        (N'0801-1985-00112', N'Elena Sofía Martínez Pineda', N'9911-2233', N'emartinez@escuela.edu.hn', N'Educación Primaria General', 1),
        (N'0501-1988-04521', N'Carlos Alberto Reyes Gómez', N'9844-5566', N'creyes@escuela.edu.hn', N'Matemáticas y Ciencias Naturales', 1),
        (N'1804-1990-01234', N'Ana Gabriela Mejía Castro', N'9777-8899', N'amejia@escuela.edu.hn', N'Español y Estudios Sociales', 1);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Asignatura WHERE nombre = N'Matemáticas I')
    INSERT INTO dbo.Asignatura (codigo, nombre, grado_id)
    SELECT v.codigo, v.nombre, g.id
    FROM (VALUES
        (N'MAT-101', N'Matemáticas I', N'Primer Grado'),
        (N'ESP-101', N'Español I', N'Primer Grado'),
        (N'CCN-101', N'Ciencias Naturales I', N'Primer Grado'),
        (N'MAT-201', N'Matemáticas II', N'Segundo Grado'),
        (N'ESP-201', N'Español II', N'Segundo Grado')
    ) v(codigo, nombre, grado_nombre)
    JOIN dbo.Grado g ON g.nombre = v.grado_nombre;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Alumno WHERE codigo = N'0801-2019-00101')
    INSERT INTO dbo.Alumno (codigo, nombre, fecha_nacimiento, genero, direccion, tipo_ingreso, activo)
    VALUES
        (N'0801-2019-00101', N'Mateo Alejandro López Rivera', '2019-05-14', 'M', N'Barrio El Centro, Calle 3', N'NUEVO', 1),
        (N'0801-2019-00202', N'Valeria Nicolle Hernández Cruz', '2019-08-22', 'F', N'Colonia Las Palmas, Bloque B', N'NUEVO', 1),
        (N'0801-2018-00303', N'Santiago Daniel Pérez Zelaya', '2018-03-10', 'M', N'Residencial Los Pinos', N'REINGRESO', 1);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Responsable WHERE identidad = N'0801-1990-05432')
    INSERT INTO dbo.Responsable (identidad, nombre, telefono, telefono_emergencia, ocupacion, direccion)
    VALUES
        (N'0801-1990-05432', N'María Fernanda Rivera Solís', N'9900-1122', N'9800-1122', N'Contadora', N'Barrio El Centro, Calle 3'),
        (N'0801-1988-09876', N'Jorge Luis López Méndez', N'9933-4455', N'9833-4455', N'Comerciante', N'Barrio El Centro, Calle 3'),
        (N'0801-1992-07654', N'Claudia Patricia Cruz Alvarado', N'9966-7788', N'9866-7788', N'Enfermera', N'Colonia Las Palmas, Bloque B');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.AlumnoResponsable WHERE alumno_id = 1 AND responsable_id = 1)
    INSERT INTO dbo.AlumnoResponsable (alumno_id, responsable_id, parentesco, principal, emergencia)
    VALUES
        (1, 1, N'Madre', 1, 1),
        (1, 2, N'Padre', 0, 1),
        (2, 3, N'Madre', 1, 1),
        (3, 1, N'Tía', 1, 1);
GO

IF NOT EXISTS (
    SELECT 1 FROM dbo.Seccion s
    JOIN dbo.Periodo p ON p.id = s.periodo_id
    JOIN dbo.Grado g ON g.id = s.grado_id
    JOIN dbo.Jornada j ON j.id = s.jornada_id
    WHERE p.nombre = N'2026' AND g.nombre = N'Primer Grado' AND j.nombre = N'Matutina' AND s.nombre = N'A'
)
BEGIN
    INSERT INTO dbo.Seccion (grado_id, jornada_id, periodo_id, maestro_id, nombre, cupo)
    SELECT g.id, j.id, p.id, m.id, N'A', 2
    FROM dbo.Grado g
    CROSS JOIN dbo.Jornada j
    CROSS JOIN dbo.Periodo p
    CROSS JOIN dbo.Maestro m
    WHERE g.nombre = N'Primer Grado' AND j.nombre = N'Matutina' AND p.nombre = N'2026'
      AND m.identidad = N'0801-1985-00112';

    INSERT INTO dbo.Seccion (grado_id, jornada_id, periodo_id, maestro_id, nombre, cupo)
    SELECT g.id, j.id, p.id, m.id, N'A', 25
    FROM dbo.Grado g
    CROSS JOIN dbo.Jornada j
    CROSS JOIN dbo.Periodo p
    CROSS JOIN dbo.Maestro m
    WHERE g.nombre = N'Segundo Grado' AND j.nombre = N'Matutina' AND p.nombre = N'2026'
      AND m.identidad = N'0501-1988-04521';
END;
GO
