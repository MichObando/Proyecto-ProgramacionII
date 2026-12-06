-- =====================================================================
-- SOLO PARA PROBAR ESTE MODULO POR SEPARADO.
-- Crea Usuarios / Equipos / Reparaciones minimas si NO existen,
-- con datos de prueba. En la base final del grupo estas tablas las
-- crean sus responsables: NO ejecutar alli si ya existen.
-- =====================================================================
IF OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL
    CREATE TABLE dbo.Usuarios (
        UsuarioID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Usuarios PRIMARY KEY,
        Nombre NVARCHAR(100) NOT NULL,
        CorreoElectronico NVARCHAR(254) NOT NULL,
        Telefono NVARCHAR(25) NOT NULL
    );
GO
IF OBJECT_ID(N'dbo.Equipos', N'U') IS NULL
    CREATE TABLE dbo.Equipos (
        EquipoID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipos PRIMARY KEY,
        TipoEquipo NVARCHAR(50) NOT NULL,
        Modelo NVARCHAR(50) NOT NULL,
        UsuarioID INT NOT NULL CONSTRAINT FK_Equipos_Usuarios REFERENCES dbo.Usuarios(UsuarioID)
    );
GO
IF OBJECT_ID(N'dbo.Reparaciones', N'U') IS NULL
    CREATE TABLE dbo.Reparaciones (
        ReparacionID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reparaciones PRIMARY KEY,
        EquipoID INT NOT NULL CONSTRAINT FK_Reparaciones_Equipos REFERENCES dbo.Equipos(EquipoID),
        FechaSolicitud DATE NOT NULL,
        Estado NVARCHAR(30) NOT NULL
    );
GO
IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios)
    INSERT INTO dbo.Usuarios (Nombre, CorreoElectronico, Telefono)
    VALUES (N'Ana Mora', N'ana@ejemplo.com', N'8888-1111'),
           (N'Carlos Rojas', N'carlos@ejemplo.com', N'8888-2222');
IF NOT EXISTS (SELECT 1 FROM dbo.Equipos)
    INSERT INTO dbo.Equipos (TipoEquipo, Modelo, UsuarioID)
    VALUES (N'Laptop', N'HP Pavilion', 1),
           (N'Impresora', N'Epson L3150', 2);
IF NOT EXISTS (SELECT 1 FROM dbo.Reparaciones)
    INSERT INTO dbo.Reparaciones (EquipoID, FechaSolicitud, Estado)
    VALUES (1, '2026-11-20', N'En revisión'),
           (2, '2026-11-25', N'Pendiente');
GO
