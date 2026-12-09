-- Base de datos ProyectoFinal_Reparaciones

IF DB_ID(N'ProyectoFinal_Reparaciones') IS NULL
    CREATE DATABASE ProyectoFinal_Reparaciones;
GO
USE ProyectoFinal_Reparaciones;
GO

-- Usuarios y Tecnicos
IF OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL
    CREATE TABLE dbo.Usuarios (
        UsuarioID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Usuarios PRIMARY KEY,
        Nombre NVARCHAR(100) NOT NULL,
        CorreoElectronico NVARCHAR(254) NOT NULL,
        Telefono NVARCHAR(25) NOT NULL,
        CONSTRAINT CK_Usuarios_Nombre_Juan CHECK (LEN(LTRIM(RTRIM(Nombre))) > 0),
        CONSTRAINT CK_Usuarios_CorreoElectronico_Juan CHECK (LEN(LTRIM(RTRIM(CorreoElectronico))) > 0),
        CONSTRAINT CK_Usuarios_Telefono_Juan CHECK (LEN(LTRIM(RTRIM(Telefono))) > 0)
    );
GO
IF OBJECT_ID(N'dbo.Tecnicos', N'U') IS NULL
    CREATE TABLE dbo.Tecnicos (
        TecnicoID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Tecnicos PRIMARY KEY,
        Nombre NVARCHAR(100) NOT NULL,
        Especialidad NVARCHAR(100) NOT NULL,
        CONSTRAINT CK_Tecnicos_Nombre_Juan CHECK (LEN(LTRIM(RTRIM(Nombre))) > 0),
        CONSTRAINT CK_Tecnicos_Especialidad_Juan CHECK (LEN(LTRIM(RTRIM(Especialidad))) > 0)
    );
GO

-- Tablas Equipos y Reparaciones
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL
        THROW 51200, 'No existe la tabla Usuarios.', 1;

    IF OBJECT_ID(N'dbo.Equipos', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Equipos (
            EquipoID    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipos PRIMARY KEY,
            TipoEquipo  NVARCHAR(50) NOT NULL,
            Modelo      NVARCHAR(50) NOT NULL,
            UsuarioID   INT NOT NULL,
            CONSTRAINT FK_Equipos_Usuarios
                FOREIGN KEY (UsuarioID) REFERENCES dbo.Usuarios(UsuarioID),
            CONSTRAINT CK_Equipos_TipoEquipo CHECK (LEN(LTRIM(RTRIM(TipoEquipo))) > 0),
            CONSTRAINT CK_Equipos_Modelo CHECK (LEN(LTRIM(RTRIM(Modelo))) > 0)
        );
        CREATE INDEX IX_Equipos_UsuarioID ON dbo.Equipos(UsuarioID);
    END;

    IF OBJECT_ID(N'dbo.Reparaciones', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Reparaciones (
            ReparacionID    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reparaciones PRIMARY KEY,
            EquipoID        INT NOT NULL,
            FechaSolicitud  DATE NOT NULL,
            Estado          NVARCHAR(30) NOT NULL,
            CONSTRAINT FK_Reparaciones_Equipos
                FOREIGN KEY (EquipoID) REFERENCES dbo.Equipos(EquipoID),
            CONSTRAINT CK_Reparaciones_Estado CHECK (Estado IN (N'Pendiente', N'En revisión', N'En reparación', N'Terminada', N'Entregada'))
        );
        CREATE INDEX IX_Reparaciones_EquipoID ON dbo.Reparaciones(EquipoID);
    END;

    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- Tabla Asignaciones
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.Reparaciones', N'U') IS NULL OR OBJECT_ID(N'dbo.Tecnicos', N'U') IS NULL
        THROW 51300, 'Faltan las tablas Reparaciones o Tecnicos.', 1;

    IF OBJECT_ID(N'dbo.Asignaciones', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Asignaciones (
            AsignacionID    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Asignaciones PRIMARY KEY,
            ReparacionID    INT NOT NULL,
            TecnicoID       INT NOT NULL,
            FechaAsignacion DATE NOT NULL,
            CONSTRAINT FK_Asignaciones_Reparaciones
                FOREIGN KEY (ReparacionID) REFERENCES dbo.Reparaciones(ReparacionID),
            CONSTRAINT FK_Asignaciones_Tecnicos
                FOREIGN KEY (TecnicoID) REFERENCES dbo.Tecnicos(TecnicoID)
        );
        CREATE INDEX IX_Asignaciones_ReparacionID ON dbo.Asignaciones(ReparacionID);
        CREATE INDEX IX_Asignaciones_TecnicoID ON dbo.Asignaciones(TecnicoID);
    END;

    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- =====================================================================
-- Modulo: DetallesReparacion
-- Ejecutar en la base del grupo DESPUES de que existan Reparaciones
-- (y Equipos). Si solo quiere probar este modulo, ejecute antes
-- 00_Provisional_ParaPruebas.sql.
-- Si la tabla ya existe, no se altera ni se borran datos.
-- =====================================================================
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.Reparaciones', N'U') IS NULL
        THROW 51100, 'No existe la tabla Reparaciones. Ejecute primero el script del grupo (o 00_Provisional_ParaPruebas.sql).', 1;

    IF OBJECT_ID(N'dbo.DetallesReparacion', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.DetallesReparacion (
            DetalleID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DetallesReparacion PRIMARY KEY,
            ReparacionID  INT NOT NULL,
            Descripcion   NVARCHAR(200) NOT NULL,
            FechaInicio   DATE NOT NULL,
            FechaFin      DATE NULL,   -- NULL = el trabajo sigue en proceso
            -- Llave foranea sin ON DELETE CASCADE: no se borra una reparacion con detalles.
            CONSTRAINT FK_DetallesReparacion_Reparaciones
                FOREIGN KEY (ReparacionID) REFERENCES dbo.Reparaciones(ReparacionID),
            CONSTRAINT CK_DetallesReparacion_Descripcion CHECK (LEN(LTRIM(RTRIM(Descripcion))) > 0),
            CONSTRAINT CK_DetallesReparacion_Fechas CHECK (FechaFin IS NULL OR FechaFin >= FechaInicio)
        );
        -- Indice para acelerar el filtro por reparacion.
        CREATE INDEX IX_DetallesReparacion_ReparacionID ON dbo.DetallesReparacion(ReparacionID);
    END;

    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- Tabla UsuariosSistema
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.UsuariosSistema', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.UsuariosSistema (
            UsuarioSistemaID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_UsuariosSistema PRIMARY KEY,
            NombreUsuario    NVARCHAR(50) NOT NULL,
            NombreCompleto   NVARCHAR(100) NOT NULL,
            ClaveHash        VARBINARY(32) NOT NULL,
            Sal              VARBINARY(16) NOT NULL,
            Activo           BIT NOT NULL CONSTRAINT DF_UsuariosSistema_Activo DEFAULT 1,
            CONSTRAINT UQ_UsuariosSistema_NombreUsuario UNIQUE (NombreUsuario),
            CONSTRAINT CK_UsuariosSistema_NombreUsuario CHECK (LEN(LTRIM(RTRIM(NombreUsuario))) > 0),
            CONSTRAINT CK_UsuariosSistema_NombreCompleto CHECK (LEN(LTRIM(RTRIM(NombreCompleto))) > 0)
        );
    END;

    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO


-- Procedimientos de Usuarios y Tecnicos

CREATE OR ALTER PROCEDURE dbo.SP_AgregarUsuario
    @Nombre NVARCHAR(100),
    @CorreoElectronico NVARCHAR(254),
    @Telefono NVARCHAR(25),
    @NuevoID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Nombre IS NULL OR LEN(LTRIM(RTRIM(@Nombre))) = 0 THROW 51001, 'Debe completar Nombre.', 1;
    IF @CorreoElectronico IS NULL OR LEN(LTRIM(RTRIM(@CorreoElectronico))) = 0 THROW 51001, 'Debe completar CorreoElectronico.', 1;
    IF @Telefono IS NULL OR LEN(LTRIM(RTRIM(@Telefono))) = 0 THROW 51001, 'Debe completar Telefono.', 1;
    INSERT INTO dbo.Usuarios (Nombre, CorreoElectronico, Telefono) VALUES (LTRIM(RTRIM(@Nombre)), LTRIM(RTRIM(@CorreoElectronico)), LTRIM(RTRIM(@Telefono)));
    SET @NuevoID = CONVERT(INT, SCOPE_IDENTITY());
    RETURN 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ConsultarUsuarios
    @UsuarioID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @UsuarioID IS NOT NULL AND @UsuarioID <= 0 THROW 51002, 'ID invalido.', 1;
    SELECT UsuarioID, Nombre, CorreoElectronico, Telefono FROM dbo.Usuarios
    WHERE @UsuarioID IS NULL OR UsuarioID=@UsuarioID
    ORDER BY UsuarioID DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ModificarUsuario
    @UsuarioID INT,
    @Nombre NVARCHAR(100),
    @CorreoElectronico NVARCHAR(254),
    @Telefono NVARCHAR(25)
AS
BEGIN
    SET NOCOUNT ON;
    IF @UsuarioID IS NULL OR @UsuarioID <= 0 THROW 51002, 'ID invalido.', 1;
    IF @Nombre IS NULL OR LEN(LTRIM(RTRIM(@Nombre))) = 0 THROW 51001, 'Debe completar Nombre.', 1;
    IF @CorreoElectronico IS NULL OR LEN(LTRIM(RTRIM(@CorreoElectronico))) = 0 THROW 51001, 'Debe completar CorreoElectronico.', 1;
    IF @Telefono IS NULL OR LEN(LTRIM(RTRIM(@Telefono))) = 0 THROW 51001, 'Debe completar Telefono.', 1;
    UPDATE dbo.Usuarios SET Nombre=LTRIM(RTRIM(@Nombre)), CorreoElectronico=LTRIM(RTRIM(@CorreoElectronico)), Telefono=LTRIM(RTRIM(@Telefono)) WHERE UsuarioID=@UsuarioID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_EliminarUsuario
    @UsuarioID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @UsuarioID IS NULL OR @UsuarioID <= 0 THROW 51002, 'ID invalido.', 1;
    -- Las FK de SQL Server bloquean eliminaciones relacionadas; no se eliminan hijos.
    DELETE FROM dbo.Usuarios WHERE UsuarioID=@UsuarioID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_AgregarTecnico
    @Nombre NVARCHAR(100),
    @Especialidad NVARCHAR(100),
    @NuevoID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Nombre IS NULL OR LEN(LTRIM(RTRIM(@Nombre))) = 0 THROW 51001, 'Debe completar Nombre.', 1;
    IF @Especialidad IS NULL OR LEN(LTRIM(RTRIM(@Especialidad))) = 0 THROW 51001, 'Debe completar Especialidad.', 1;
    INSERT INTO dbo.Tecnicos (Nombre, Especialidad) VALUES (LTRIM(RTRIM(@Nombre)), LTRIM(RTRIM(@Especialidad)));
    SET @NuevoID = CONVERT(INT, SCOPE_IDENTITY());
    RETURN 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ConsultarTecnicos
    @TecnicoID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @TecnicoID IS NOT NULL AND @TecnicoID <= 0 THROW 51002, 'ID invalido.', 1;
    SELECT TecnicoID, Nombre, Especialidad FROM dbo.Tecnicos
    WHERE @TecnicoID IS NULL OR TecnicoID=@TecnicoID
    ORDER BY TecnicoID DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ModificarTecnico
    @TecnicoID INT,
    @Nombre NVARCHAR(100),
    @Especialidad NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    IF @TecnicoID IS NULL OR @TecnicoID <= 0 THROW 51002, 'ID invalido.', 1;
    IF @Nombre IS NULL OR LEN(LTRIM(RTRIM(@Nombre))) = 0 THROW 51001, 'Debe completar Nombre.', 1;
    IF @Especialidad IS NULL OR LEN(LTRIM(RTRIM(@Especialidad))) = 0 THROW 51001, 'Debe completar Especialidad.', 1;
    UPDATE dbo.Tecnicos SET Nombre=LTRIM(RTRIM(@Nombre)), Especialidad=LTRIM(RTRIM(@Especialidad)) WHERE TecnicoID=@TecnicoID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_EliminarTecnico
    @TecnicoID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @TecnicoID IS NULL OR @TecnicoID <= 0 THROW 51002, 'ID invalido.', 1;
    -- Las FK de SQL Server bloquean eliminaciones relacionadas; no se eliminan hijos.
    DELETE FROM dbo.Tecnicos WHERE TecnicoID=@TecnicoID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO


-- =====================================================================
-- Procedimientos almacenados del CRUD de DetallesReparacion.
-- Ejecutar DESPUES de 01_Tabla_DetallesReparacion.sql.
-- Igual que los de Usuarios/Tecnicos: SET NOCOUNT ON y RETURN 1 (exito)
-- o RETURN 0 (registro no encontrado); los errores se lanzan con THROW.
-- CREATE OR ALTER permite volver a ejecutar el script sin errores.
-- =====================================================================

CREATE OR ALTER PROCEDURE dbo.SP_AgregarDetalle
    @ReparacionID INT,
    @Descripcion  NVARCHAR(200),
    @FechaInicio  DATE,
    @FechaFin     DATE = NULL,
    @NuevoID      INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @ReparacionID IS NULL OR @ReparacionID <= 0 THROW 51002, 'Seleccione una reparación válida.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Reparaciones WHERE ReparacionID = @ReparacionID)
        THROW 51003, 'La reparación seleccionada no existe.', 1;
    IF @Descripcion IS NULL OR LEN(LTRIM(RTRIM(@Descripcion))) = 0 THROW 51001, 'Debe completar Descripción.', 1;
    IF @FechaInicio IS NULL THROW 51001, 'Debe completar Fecha de inicio.', 1;
    IF @FechaFin IS NOT NULL AND @FechaFin < @FechaInicio
        THROW 51004, 'La fecha de fin no puede ser anterior a la fecha de inicio.', 1;

    INSERT INTO dbo.DetallesReparacion (ReparacionID, Descripcion, FechaInicio, FechaFin)
    VALUES (@ReparacionID, LTRIM(RTRIM(@Descripcion)), @FechaInicio, @FechaFin);
    SET @NuevoID = CONVERT(INT, SCOPE_IDENTITY());
    RETURN 1;
END;
GO

-- Consulta todos, uno (@DetalleID) o los de una reparacion (@ReparacionID).
-- Trae datos del equipo, el estado del trabajo y los dias que lleva/duro.
CREATE OR ALTER PROCEDURE dbo.SP_ConsultarDetalles
    @DetalleID    INT = NULL,
    @ReparacionID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @DetalleID IS NOT NULL AND @DetalleID <= 0 THROW 51002, 'ID inválido.', 1;
    IF @ReparacionID IS NOT NULL AND @ReparacionID <= 0 THROW 51002, 'ID de reparación inválido.', 1;

    SELECT d.DetalleID,
           d.ReparacionID,
           e.TipoEquipo + N' ' + e.Modelo AS Equipo,
           d.Descripcion,
           d.FechaInicio,
           d.FechaFin,
           CASE WHEN d.FechaFin IS NULL THEN N'En proceso' ELSE N'Terminado' END AS Estado,
           DATEDIFF(DAY, d.FechaInicio, ISNULL(d.FechaFin, CAST(GETDATE() AS DATE))) AS Dias
    FROM dbo.DetallesReparacion d
    INNER JOIN dbo.Reparaciones r ON r.ReparacionID = d.ReparacionID
    LEFT  JOIN dbo.Equipos e      ON e.EquipoID = r.EquipoID
    WHERE (@DetalleID IS NULL OR d.DetalleID = @DetalleID)
      AND (@ReparacionID IS NULL OR d.ReparacionID = @ReparacionID)
    ORDER BY d.FechaInicio DESC, d.DetalleID DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ModificarDetalle
    @DetalleID    INT,
    @ReparacionID INT,
    @Descripcion  NVARCHAR(200),
    @FechaInicio  DATE,
    @FechaFin     DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @DetalleID IS NULL OR @DetalleID <= 0 THROW 51002, 'ID inválido.', 1;
    IF @ReparacionID IS NULL OR @ReparacionID <= 0 THROW 51002, 'Seleccione una reparación válida.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Reparaciones WHERE ReparacionID = @ReparacionID)
        THROW 51003, 'La reparación seleccionada no existe.', 1;
    IF @Descripcion IS NULL OR LEN(LTRIM(RTRIM(@Descripcion))) = 0 THROW 51001, 'Debe completar Descripción.', 1;
    IF @FechaInicio IS NULL THROW 51001, 'Debe completar Fecha de inicio.', 1;
    IF @FechaFin IS NOT NULL AND @FechaFin < @FechaInicio
        THROW 51004, 'La fecha de fin no puede ser anterior a la fecha de inicio.', 1;

    UPDATE dbo.DetallesReparacion
    SET ReparacionID = @ReparacionID,
        Descripcion  = LTRIM(RTRIM(@Descripcion)),
        FechaInicio  = @FechaInicio,
        FechaFin     = @FechaFin
    WHERE DetalleID = @DetalleID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_EliminarDetalle
    @DetalleID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @DetalleID IS NULL OR @DetalleID <= 0 THROW 51002, 'ID inválido.', 1;
    DELETE FROM dbo.DetallesReparacion WHERE DetalleID = @DetalleID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO

-- Lista de reparaciones para llenar las listas desplegables de la pagina.
CREATE OR ALTER PROCEDURE dbo.SP_ListarReparacionesParaDetalle
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.ReparacionID,
           N'#' + CAST(r.ReparacionID AS NVARCHAR(10)) + N' · '
             + ISNULL(e.TipoEquipo + N' ' + e.Modelo, N'Equipo ' + CAST(r.EquipoID AS NVARCHAR(10)))
             + N' (' + r.Estado + N')' AS Texto
    FROM dbo.Reparaciones r
    LEFT JOIN dbo.Equipos e ON e.EquipoID = r.EquipoID
    ORDER BY r.ReparacionID DESC;
END;
GO

-- Procedimientos de Equipos y Reparaciones

-- Equipos

CREATE OR ALTER PROCEDURE dbo.SP_AgregarEquipo
    @TipoEquipo NVARCHAR(50),
    @Modelo     NVARCHAR(50),
    @UsuarioID  INT,
    @NuevoID    INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @TipoEquipo IS NULL OR LEN(LTRIM(RTRIM(@TipoEquipo))) = 0 THROW 51001, 'Debe completar Tipo de equipo.', 1;
    IF @Modelo IS NULL OR LEN(LTRIM(RTRIM(@Modelo))) = 0 THROW 51001, 'Debe completar Modelo.', 1;
    IF @UsuarioID IS NULL OR @UsuarioID <= 0 THROW 51002, 'Seleccione un usuario válido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE UsuarioID = @UsuarioID)
        THROW 51003, 'El usuario seleccionado no existe.', 1;

    INSERT INTO dbo.Equipos (TipoEquipo, Modelo, UsuarioID)
    VALUES (LTRIM(RTRIM(@TipoEquipo)), LTRIM(RTRIM(@Modelo)), @UsuarioID);
    SET @NuevoID = CONVERT(INT, SCOPE_IDENTITY());
    RETURN 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ConsultarEquipos
    @EquipoID  INT = NULL,
    @UsuarioID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @EquipoID IS NOT NULL AND @EquipoID <= 0 THROW 51002, 'ID inválido.', 1;
    IF @UsuarioID IS NOT NULL AND @UsuarioID <= 0 THROW 51002, 'ID de usuario inválido.', 1;

    SELECT e.EquipoID,
           e.TipoEquipo,
           e.Modelo,
           e.UsuarioID,
           u.Nombre AS Usuario
    FROM dbo.Equipos e
    INNER JOIN dbo.Usuarios u ON u.UsuarioID = e.UsuarioID
    WHERE (@EquipoID IS NULL OR e.EquipoID = @EquipoID)
      AND (@UsuarioID IS NULL OR e.UsuarioID = @UsuarioID)
    ORDER BY e.EquipoID DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ModificarEquipo
    @EquipoID   INT,
    @TipoEquipo NVARCHAR(50),
    @Modelo     NVARCHAR(50),
    @UsuarioID  INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @EquipoID IS NULL OR @EquipoID <= 0 THROW 51002, 'ID inválido.', 1;
    IF @TipoEquipo IS NULL OR LEN(LTRIM(RTRIM(@TipoEquipo))) = 0 THROW 51001, 'Debe completar Tipo de equipo.', 1;
    IF @Modelo IS NULL OR LEN(LTRIM(RTRIM(@Modelo))) = 0 THROW 51001, 'Debe completar Modelo.', 1;
    IF @UsuarioID IS NULL OR @UsuarioID <= 0 THROW 51002, 'Seleccione un usuario válido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE UsuarioID = @UsuarioID)
        THROW 51003, 'El usuario seleccionado no existe.', 1;

    UPDATE dbo.Equipos
    SET TipoEquipo = LTRIM(RTRIM(@TipoEquipo)),
        Modelo     = LTRIM(RTRIM(@Modelo)),
        UsuarioID  = @UsuarioID
    WHERE EquipoID = @EquipoID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_EliminarEquipo
    @EquipoID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @EquipoID IS NULL OR @EquipoID <= 0 THROW 51002, 'ID inválido.', 1;
    DELETE FROM dbo.Equipos WHERE EquipoID = @EquipoID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ListarUsuariosParaEquipo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UsuarioID,
           N'#' + CAST(UsuarioID AS NVARCHAR(10)) + N' · ' + Nombre AS Texto
    FROM dbo.Usuarios
    ORDER BY Nombre;
END;
GO

-- Reparaciones

CREATE OR ALTER PROCEDURE dbo.SP_AgregarReparacion
    @EquipoID       INT,
    @FechaSolicitud DATE,
    @Estado         NVARCHAR(30),
    @NuevoID        INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @EquipoID IS NULL OR @EquipoID <= 0 THROW 51002, 'Seleccione un equipo válido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Equipos WHERE EquipoID = @EquipoID)
        THROW 51003, 'El equipo seleccionado no existe.', 1;
    IF @FechaSolicitud IS NULL THROW 51001, 'Debe completar Fecha de solicitud.', 1;
    IF @Estado IS NULL OR LEN(LTRIM(RTRIM(@Estado))) = 0 THROW 51001, 'Debe completar Estado.', 1;
    IF LTRIM(RTRIM(@Estado)) NOT IN (N'Pendiente', N'En revisión', N'En reparación', N'Terminada', N'Entregada')
        THROW 51006, 'Estado no válido.', 1;

    INSERT INTO dbo.Reparaciones (EquipoID, FechaSolicitud, Estado)
    VALUES (@EquipoID, @FechaSolicitud, LTRIM(RTRIM(@Estado)));
    SET @NuevoID = CONVERT(INT, SCOPE_IDENTITY());
    RETURN 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ConsultarReparaciones
    @ReparacionID INT = NULL,
    @EquipoID     INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @ReparacionID IS NOT NULL AND @ReparacionID <= 0 THROW 51002, 'ID inválido.', 1;
    IF @EquipoID IS NOT NULL AND @EquipoID <= 0 THROW 51002, 'ID de equipo inválido.', 1;

    SELECT r.ReparacionID,
           r.EquipoID,
           e.TipoEquipo + N' ' + e.Modelo AS Equipo,
           u.Nombre AS Usuario,
           r.FechaSolicitud,
           r.Estado
    FROM dbo.Reparaciones r
    INNER JOIN dbo.Equipos e  ON e.EquipoID = r.EquipoID
    INNER JOIN dbo.Usuarios u ON u.UsuarioID = e.UsuarioID
    WHERE (@ReparacionID IS NULL OR r.ReparacionID = @ReparacionID)
      AND (@EquipoID IS NULL OR r.EquipoID = @EquipoID)
    ORDER BY r.FechaSolicitud DESC, r.ReparacionID DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ModificarReparacion
    @ReparacionID   INT,
    @EquipoID       INT,
    @FechaSolicitud DATE,
    @Estado         NVARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    IF @ReparacionID IS NULL OR @ReparacionID <= 0 THROW 51002, 'ID inválido.', 1;
    IF @EquipoID IS NULL OR @EquipoID <= 0 THROW 51002, 'Seleccione un equipo válido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Equipos WHERE EquipoID = @EquipoID)
        THROW 51003, 'El equipo seleccionado no existe.', 1;
    IF @FechaSolicitud IS NULL THROW 51001, 'Debe completar Fecha de solicitud.', 1;
    IF @Estado IS NULL OR LEN(LTRIM(RTRIM(@Estado))) = 0 THROW 51001, 'Debe completar Estado.', 1;
    IF LTRIM(RTRIM(@Estado)) NOT IN (N'Pendiente', N'En revisión', N'En reparación', N'Terminada', N'Entregada')
        THROW 51006, 'Estado no válido.', 1;

    UPDATE dbo.Reparaciones
    SET EquipoID       = @EquipoID,
        FechaSolicitud = @FechaSolicitud,
        Estado         = LTRIM(RTRIM(@Estado))
    WHERE ReparacionID = @ReparacionID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_EliminarReparacion
    @ReparacionID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @ReparacionID IS NULL OR @ReparacionID <= 0 THROW 51002, 'ID inválido.', 1;
    DELETE FROM dbo.Reparaciones WHERE ReparacionID = @ReparacionID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ListarEquiposParaReparacion
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.EquipoID,
           N'#' + CAST(e.EquipoID AS NVARCHAR(10)) + N' · ' + e.TipoEquipo + N' ' + e.Modelo
             + N' (' + u.Nombre + N')' AS Texto
    FROM dbo.Equipos e
    INNER JOIN dbo.Usuarios u ON u.UsuarioID = e.UsuarioID
    ORDER BY e.EquipoID DESC;
END;
GO

-- Procedimientos de Asignaciones

CREATE OR ALTER PROCEDURE dbo.SP_AgregarAsignacion
    @ReparacionID    INT,
    @TecnicoID       INT,
    @FechaAsignacion DATE,
    @NuevoID         INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @ReparacionID IS NULL OR @ReparacionID <= 0 THROW 51002, 'Seleccione una reparación válida.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Reparaciones WHERE ReparacionID = @ReparacionID)
        THROW 51003, 'La reparación seleccionada no existe.', 1;
    IF @TecnicoID IS NULL OR @TecnicoID <= 0 THROW 51002, 'Seleccione un técnico válido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Tecnicos WHERE TecnicoID = @TecnicoID)
        THROW 51003, 'El técnico seleccionado no existe.', 1;
    IF @FechaAsignacion IS NULL THROW 51001, 'Debe completar Fecha de asignación.', 1;
    IF @FechaAsignacion < (SELECT FechaSolicitud FROM dbo.Reparaciones WHERE ReparacionID = @ReparacionID)
        THROW 51004, 'La fecha de asignación no puede ser anterior a la fecha de solicitud de la reparación.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Asignaciones WHERE ReparacionID = @ReparacionID AND TecnicoID = @TecnicoID)
        THROW 51005, 'Ese técnico ya está asignado a esa reparación.', 1;

    INSERT INTO dbo.Asignaciones (ReparacionID, TecnicoID, FechaAsignacion)
    VALUES (@ReparacionID, @TecnicoID, @FechaAsignacion);
    SET @NuevoID = CONVERT(INT, SCOPE_IDENTITY());
    RETURN 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ConsultarAsignaciones
    @AsignacionID INT = NULL,
    @ReparacionID INT = NULL,
    @TecnicoID    INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @AsignacionID IS NOT NULL AND @AsignacionID <= 0 THROW 51002, 'ID inválido.', 1;
    IF @ReparacionID IS NOT NULL AND @ReparacionID <= 0 THROW 51002, 'ID de reparación inválido.', 1;
    IF @TecnicoID IS NOT NULL AND @TecnicoID <= 0 THROW 51002, 'ID de técnico inválido.', 1;

    SELECT a.AsignacionID,
           a.ReparacionID,
           e.TipoEquipo + N' ' + e.Modelo AS Equipo,
           r.Estado AS EstadoReparacion,
           a.TecnicoID,
           t.Nombre AS Tecnico,
           t.Especialidad,
           a.FechaAsignacion
    FROM dbo.Asignaciones a
    INNER JOIN dbo.Reparaciones r ON r.ReparacionID = a.ReparacionID
    INNER JOIN dbo.Equipos e      ON e.EquipoID = r.EquipoID
    INNER JOIN dbo.Tecnicos t     ON t.TecnicoID = a.TecnicoID
    WHERE (@AsignacionID IS NULL OR a.AsignacionID = @AsignacionID)
      AND (@ReparacionID IS NULL OR a.ReparacionID = @ReparacionID)
      AND (@TecnicoID IS NULL OR a.TecnicoID = @TecnicoID)
    ORDER BY a.FechaAsignacion DESC, a.AsignacionID DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ModificarAsignacion
    @AsignacionID    INT,
    @ReparacionID    INT,
    @TecnicoID       INT,
    @FechaAsignacion DATE
AS
BEGIN
    SET NOCOUNT ON;
    IF @AsignacionID IS NULL OR @AsignacionID <= 0 THROW 51002, 'ID inválido.', 1;
    IF @ReparacionID IS NULL OR @ReparacionID <= 0 THROW 51002, 'Seleccione una reparación válida.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Reparaciones WHERE ReparacionID = @ReparacionID)
        THROW 51003, 'La reparación seleccionada no existe.', 1;
    IF @TecnicoID IS NULL OR @TecnicoID <= 0 THROW 51002, 'Seleccione un técnico válido.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Tecnicos WHERE TecnicoID = @TecnicoID)
        THROW 51003, 'El técnico seleccionado no existe.', 1;
    IF @FechaAsignacion IS NULL THROW 51001, 'Debe completar Fecha de asignación.', 1;
    IF @FechaAsignacion < (SELECT FechaSolicitud FROM dbo.Reparaciones WHERE ReparacionID = @ReparacionID)
        THROW 51004, 'La fecha de asignación no puede ser anterior a la fecha de solicitud de la reparación.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Asignaciones
               WHERE ReparacionID = @ReparacionID AND TecnicoID = @TecnicoID AND AsignacionID <> @AsignacionID)
        THROW 51005, 'Ese técnico ya está asignado a esa reparación.', 1;

    UPDATE dbo.Asignaciones
    SET ReparacionID    = @ReparacionID,
        TecnicoID       = @TecnicoID,
        FechaAsignacion = @FechaAsignacion
    WHERE AsignacionID = @AsignacionID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_EliminarAsignacion
    @AsignacionID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @AsignacionID IS NULL OR @AsignacionID <= 0 THROW 51002, 'ID inválido.', 1;
    DELETE FROM dbo.Asignaciones WHERE AsignacionID = @AsignacionID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ListarReparacionesParaAsignacion
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.ReparacionID,
           N'#' + CAST(r.ReparacionID AS NVARCHAR(10)) + N' · '
             + e.TipoEquipo + N' ' + e.Modelo + N' (' + r.Estado + N')' AS Texto
    FROM dbo.Reparaciones r
    INNER JOIN dbo.Equipos e ON e.EquipoID = r.EquipoID
    ORDER BY r.ReparacionID DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ListarTecnicosParaAsignacion
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TecnicoID,
           N'#' + CAST(TecnicoID AS NVARCHAR(10)) + N' · ' + Nombre + N' (' + Especialidad + N')' AS Texto
    FROM dbo.Tecnicos
    ORDER BY Nombre;
END;
GO

-- Procedimientos del Login

CREATE OR ALTER PROCEDURE dbo.SP_AgregarUsuarioSistema
    @NombreUsuario  NVARCHAR(50),
    @NombreCompleto NVARCHAR(100),
    @Clave          NVARCHAR(100),
    @NuevoID        INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @NombreUsuario IS NULL OR LEN(LTRIM(RTRIM(@NombreUsuario))) = 0 THROW 51001, 'Debe completar Usuario.', 1;
    IF @NombreCompleto IS NULL OR LEN(LTRIM(RTRIM(@NombreCompleto))) = 0 THROW 51001, 'Debe completar Nombre completo.', 1;
    IF @Clave IS NULL OR LEN(@Clave) < 6 THROW 51001, 'La contraseña debe tener al menos 6 caracteres.', 1;
    IF EXISTS (SELECT 1 FROM dbo.UsuariosSistema WHERE NombreUsuario = LTRIM(RTRIM(@NombreUsuario)))
        THROW 51005, 'Ese nombre de usuario ya existe.', 1;

    DECLARE @Sal VARBINARY(16) = CAST(NEWID() AS VARBINARY(16));
    INSERT INTO dbo.UsuariosSistema (NombreUsuario, NombreCompleto, ClaveHash, Sal)
    VALUES (LTRIM(RTRIM(@NombreUsuario)), LTRIM(RTRIM(@NombreCompleto)),
            HASHBYTES('SHA2_256', @Sal + CAST(@Clave AS VARBINARY(200))), @Sal);
    SET @NuevoID = CONVERT(INT, SCOPE_IDENTITY());
    RETURN 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_ValidarLogin
    @NombreUsuario NVARCHAR(50),
    @Clave         NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UsuarioSistemaID, NombreUsuario, NombreCompleto
    FROM dbo.UsuariosSistema
    WHERE NombreUsuario = LTRIM(RTRIM(@NombreUsuario))
      AND Activo = 1
      AND ClaveHash = HASHBYTES('SHA2_256', Sal + CAST(@Clave AS VARBINARY(200)));
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_CambiarClave
    @UsuarioSistemaID INT,
    @ClaveActual      NVARCHAR(100),
    @ClaveNueva       NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    IF @UsuarioSistemaID IS NULL OR @UsuarioSistemaID <= 0 THROW 51002, 'ID inválido.', 1;
    IF @ClaveNueva IS NULL OR LEN(@ClaveNueva) < 6 THROW 51001, 'La contraseña debe tener al menos 6 caracteres.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.UsuariosSistema
                   WHERE UsuarioSistemaID = @UsuarioSistemaID
                     AND ClaveHash = HASHBYTES('SHA2_256', Sal + CAST(@ClaveActual AS VARBINARY(200))))
        THROW 51007, 'La contraseña actual no es correcta.', 1;

    DECLARE @Sal VARBINARY(16) = CAST(NEWID() AS VARBINARY(16));
    UPDATE dbo.UsuariosSistema
    SET Sal = @Sal,
        ClaveHash = HASHBYTES('SHA2_256', @Sal + CAST(@ClaveNueva AS VARBINARY(200)))
    WHERE UsuarioSistemaID = @UsuarioSistemaID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;
GO


-- Datos de ejemplo
IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios)
    INSERT INTO dbo.Usuarios (Nombre, CorreoElectronico, Telefono)
    VALUES (N'Ana Mora', N'ana@ejemplo.com', N'8888-1111'),
           (N'Carlos Rojas', N'carlos@ejemplo.com', N'8888-2222');
IF NOT EXISTS (SELECT 1 FROM dbo.Tecnicos)
    INSERT INTO dbo.Tecnicos (Nombre, Especialidad)
    VALUES (N'Luis Solano', N'Laptops'),
           (N'María Vargas', N'Impresoras');
IF NOT EXISTS (SELECT 1 FROM dbo.Equipos)
    INSERT INTO dbo.Equipos (TipoEquipo, Modelo, UsuarioID)
    VALUES (N'Laptop', N'HP Pavilion', 1),
           (N'Impresora', N'Epson L3150', 2);
IF NOT EXISTS (SELECT 1 FROM dbo.Reparaciones)
    INSERT INTO dbo.Reparaciones (EquipoID, FechaSolicitud, Estado)
    VALUES (1, '2026-11-20', N'En revisión'),
           (2, '2026-11-25', N'Pendiente');
IF NOT EXISTS (SELECT 1 FROM dbo.Asignaciones)
    INSERT INTO dbo.Asignaciones (ReparacionID, TecnicoID, FechaAsignacion)
    VALUES (1, 1, '2026-11-21'),
           (2, 2, '2026-11-26');
IF NOT EXISTS (SELECT 1 FROM dbo.DetallesReparacion)
    INSERT INTO dbo.DetallesReparacion (ReparacionID, Descripcion, FechaInicio, FechaFin)
    VALUES (1, N'Cambio de pantalla', '2026-11-21', '2026-11-23'),
           (2, N'Limpieza de cabezales', '2026-11-26', NULL);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.UsuariosSistema)
BEGIN
    DECLARE @AdminID INT;
    EXEC dbo.SP_AgregarUsuarioSistema N'admin', N'Administrador', N'Admin123*', @AdminID OUTPUT;
END;
GO

