-- Proteccion de destino: exclusivamente la base independiente de Juan.
IF CONVERT(NVARCHAR(128), SERVERPROPERTY('ServerName')) <> N'JUAN1\SQLEXPRESS'
    THROW 51030, 'Servidor distinto al autorizado; operacion cancelada.', 1;
IF DB_NAME() <> N'ProyectoFinal_UsuariosTecnicos_Juan'
    THROW 51030, 'Base distinta a ProyectoFinal_UsuariosTecnicos_Juan; operacion cancelada.', 1;

-- Ejecutar DESPUÉS de 01_Tablas.sql en la misma base de pruebas.
-- Instalación atómica: si algún nombre existe, no se cambia ningún procedimiento.
-- CREATE se ejecuta en su propio lote dinámico por una restricción de SQL Server.
-- Los valores de la aplicación SIEMPRE viajan por parámetros ADO.NET.
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL OR OBJECT_ID(N'dbo.Tecnicos', N'U') IS NULL
        THROW 51000, 'Ejecute primero 01_Tablas.sql.', 1;
    IF OBJECT_ID(N'dbo.SP_AgregarUsuario') IS NOT NULL THROW 51000, 'Ya existe SP_AgregarUsuario. Revise con el grupo; no se sobrescribe.', 1;
    IF OBJECT_ID(N'dbo.SP_ConsultarUsuarios') IS NOT NULL THROW 51000, 'Ya existe SP_ConsultarUsuarios. Revise con el grupo; no se sobrescribe.', 1;
    IF OBJECT_ID(N'dbo.SP_ModificarUsuario') IS NOT NULL THROW 51000, 'Ya existe SP_ModificarUsuario. Revise con el grupo; no se sobrescribe.', 1;
    IF OBJECT_ID(N'dbo.SP_EliminarUsuario') IS NOT NULL THROW 51000, 'Ya existe SP_EliminarUsuario. Revise con el grupo; no se sobrescribe.', 1;
    IF OBJECT_ID(N'dbo.SP_AgregarTecnico') IS NOT NULL THROW 51000, 'Ya existe SP_AgregarTecnico. Revise con el grupo; no se sobrescribe.', 1;
    IF OBJECT_ID(N'dbo.SP_ConsultarTecnicos') IS NOT NULL THROW 51000, 'Ya existe SP_ConsultarTecnicos. Revise con el grupo; no se sobrescribe.', 1;
    IF OBJECT_ID(N'dbo.SP_ModificarTecnico') IS NOT NULL THROW 51000, 'Ya existe SP_ModificarTecnico. Revise con el grupo; no se sobrescribe.', 1;
    IF OBJECT_ID(N'dbo.SP_EliminarTecnico') IS NOT NULL THROW 51000, 'Ya existe SP_EliminarTecnico. Revise con el grupo; no se sobrescribe.', 1;

    EXEC(N'CREATE PROCEDURE dbo.SP_AgregarUsuario
    @Nombre NVARCHAR(100),
    @CorreoElectronico NVARCHAR(254),
    @Telefono NVARCHAR(25),
    @NuevoID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Nombre IS NULL OR LEN(LTRIM(RTRIM(@Nombre))) = 0 THROW 51001, ''Debe completar Nombre.'', 1;
    IF @CorreoElectronico IS NULL OR LEN(LTRIM(RTRIM(@CorreoElectronico))) = 0 THROW 51001, ''Debe completar CorreoElectronico.'', 1;
    IF @Telefono IS NULL OR LEN(LTRIM(RTRIM(@Telefono))) = 0 THROW 51001, ''Debe completar Telefono.'', 1;
    INSERT INTO dbo.Usuarios (Nombre, CorreoElectronico, Telefono) VALUES (LTRIM(RTRIM(@Nombre)), LTRIM(RTRIM(@CorreoElectronico)), LTRIM(RTRIM(@Telefono)));
    SET @NuevoID = CONVERT(INT, SCOPE_IDENTITY());
    RETURN 1;
END;');

    EXEC(N'CREATE PROCEDURE dbo.SP_ConsultarUsuarios
    @UsuarioID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @UsuarioID IS NOT NULL AND @UsuarioID <= 0 THROW 51002, ''ID invalido.'', 1;
    SELECT UsuarioID, Nombre, CorreoElectronico, Telefono FROM dbo.Usuarios
    WHERE @UsuarioID IS NULL OR UsuarioID=@UsuarioID
    ORDER BY UsuarioID DESC;
END;');

    EXEC(N'CREATE PROCEDURE dbo.SP_ModificarUsuario
    @UsuarioID INT,
    @Nombre NVARCHAR(100),
    @CorreoElectronico NVARCHAR(254),
    @Telefono NVARCHAR(25)
AS
BEGIN
    SET NOCOUNT ON;
    IF @UsuarioID IS NULL OR @UsuarioID <= 0 THROW 51002, ''ID invalido.'', 1;
    IF @Nombre IS NULL OR LEN(LTRIM(RTRIM(@Nombre))) = 0 THROW 51001, ''Debe completar Nombre.'', 1;
    IF @CorreoElectronico IS NULL OR LEN(LTRIM(RTRIM(@CorreoElectronico))) = 0 THROW 51001, ''Debe completar CorreoElectronico.'', 1;
    IF @Telefono IS NULL OR LEN(LTRIM(RTRIM(@Telefono))) = 0 THROW 51001, ''Debe completar Telefono.'', 1;
    UPDATE dbo.Usuarios SET Nombre=LTRIM(RTRIM(@Nombre)), CorreoElectronico=LTRIM(RTRIM(@CorreoElectronico)), Telefono=LTRIM(RTRIM(@Telefono)) WHERE UsuarioID=@UsuarioID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;');

    EXEC(N'CREATE PROCEDURE dbo.SP_EliminarUsuario
    @UsuarioID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @UsuarioID IS NULL OR @UsuarioID <= 0 THROW 51002, ''ID invalido.'', 1;
    -- Las FK de SQL Server bloquean eliminaciones relacionadas; no se eliminan hijos.
    DELETE FROM dbo.Usuarios WHERE UsuarioID=@UsuarioID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;');

    EXEC(N'CREATE PROCEDURE dbo.SP_AgregarTecnico
    @Nombre NVARCHAR(100),
    @Especialidad NVARCHAR(100),
    @NuevoID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Nombre IS NULL OR LEN(LTRIM(RTRIM(@Nombre))) = 0 THROW 51001, ''Debe completar Nombre.'', 1;
    IF @Especialidad IS NULL OR LEN(LTRIM(RTRIM(@Especialidad))) = 0 THROW 51001, ''Debe completar Especialidad.'', 1;
    INSERT INTO dbo.Tecnicos (Nombre, Especialidad) VALUES (LTRIM(RTRIM(@Nombre)), LTRIM(RTRIM(@Especialidad)));
    SET @NuevoID = CONVERT(INT, SCOPE_IDENTITY());
    RETURN 1;
END;');

    EXEC(N'CREATE PROCEDURE dbo.SP_ConsultarTecnicos
    @TecnicoID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @TecnicoID IS NOT NULL AND @TecnicoID <= 0 THROW 51002, ''ID invalido.'', 1;
    SELECT TecnicoID, Nombre, Especialidad FROM dbo.Tecnicos
    WHERE @TecnicoID IS NULL OR TecnicoID=@TecnicoID
    ORDER BY TecnicoID DESC;
END;');

    EXEC(N'CREATE PROCEDURE dbo.SP_ModificarTecnico
    @TecnicoID INT,
    @Nombre NVARCHAR(100),
    @Especialidad NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    IF @TecnicoID IS NULL OR @TecnicoID <= 0 THROW 51002, ''ID invalido.'', 1;
    IF @Nombre IS NULL OR LEN(LTRIM(RTRIM(@Nombre))) = 0 THROW 51001, ''Debe completar Nombre.'', 1;
    IF @Especialidad IS NULL OR LEN(LTRIM(RTRIM(@Especialidad))) = 0 THROW 51001, ''Debe completar Especialidad.'', 1;
    UPDATE dbo.Tecnicos SET Nombre=LTRIM(RTRIM(@Nombre)), Especialidad=LTRIM(RTRIM(@Especialidad)) WHERE TecnicoID=@TecnicoID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;');

    EXEC(N'CREATE PROCEDURE dbo.SP_EliminarTecnico
    @TecnicoID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @TecnicoID IS NULL OR @TecnicoID <= 0 THROW 51002, ''ID invalido.'', 1;
    -- Las FK de SQL Server bloquean eliminaciones relacionadas; no se eliminan hijos.
    DELETE FROM dbo.Tecnicos WHERE TecnicoID=@TecnicoID;
    DECLARE @Filas INT = @@ROWCOUNT;
    RETURN @Filas;
END;');
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
