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
