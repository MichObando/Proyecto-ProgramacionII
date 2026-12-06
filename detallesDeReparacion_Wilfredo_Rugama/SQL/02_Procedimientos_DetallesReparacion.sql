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
