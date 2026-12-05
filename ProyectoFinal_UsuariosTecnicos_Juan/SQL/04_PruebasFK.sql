-- Proteccion de destino: exclusivamente la base independiente de Juan.
IF CONVERT(NVARCHAR(128), SERVERPROPERTY('ServerName')) <> N'JUAN1\SQLEXPRESS'
    THROW 51030, 'Servidor distinto al autorizado; operacion cancelada.', 1;
IF DB_NAME() <> N'ProyectoFinal_UsuariosTecnicos_Juan'
    THROW 51030, 'Base distinta a ProyectoFinal_UsuariosTecnicos_Juan; operacion cancelada.', 1;

-- SOLO en una base de pruebas aislada. No crea Equipos ni Asignaciones.
-- Crea hijos ficticios transaccionales para comprobar el bloqueo FK de ambos DELETE.
-- XACT_ABORT OFF permite capturar el error 547 esperado y continuar comprobando.
SET XACT_ABORT OFF;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.PruebaRelacionUsuario_Juan') IS NOT NULL OR OBJECT_ID(N'dbo.PruebaRelacionTecnico_Juan') IS NOT NULL
        THROW 51010, 'Ya existen objetos con los nombres de prueba; no se sobrescriben.', 1;
    CREATE TABLE dbo.PruebaRelacionUsuario_Juan (UsuarioID INT NOT NULL REFERENCES dbo.Usuarios(UsuarioID));
    CREATE TABLE dbo.PruebaRelacionTecnico_Juan (TecnicoID INT NOT NULL REFERENCES dbo.Tecnicos(TecnicoID));
    DECLARE @Usuario INT, @Tecnico INT, @Resultado INT, @Bloqueado BIT=0;
    EXEC @Resultado=dbo.SP_AgregarUsuario N'PRUEBA FK', N'fk@example.invalid', N'0000', @Usuario OUTPUT;
    EXEC @Resultado=dbo.SP_AgregarTecnico N'PRUEBA FK', N'Redes', @Tecnico OUTPUT;
    INSERT dbo.PruebaRelacionUsuario_Juan VALUES(@Usuario);
    INSERT dbo.PruebaRelacionTecnico_Juan VALUES(@Tecnico);
    BEGIN TRY
        EXEC dbo.SP_EliminarUsuario @Usuario;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>547 THROW;
        SET @Bloqueado=1;
    END CATCH;
    IF @Bloqueado=0 OR NOT EXISTS(SELECT 1 FROM dbo.Usuarios WHERE UsuarioID=@Usuario)
        THROW 51010, 'Fallo en proteccion FK de usuario', 1;
    SET @Bloqueado=0;
    BEGIN TRY
        EXEC dbo.SP_EliminarTecnico @Tecnico;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>547 THROW;
        SET @Bloqueado=1;
    END CATCH;
    IF @Bloqueado=0 OR NOT EXISTS(SELECT 1 FROM dbo.Tecnicos WHERE TecnicoID=@Tecnico)
        THROW 51010, 'Fallo en proteccion FK de tecnico', 1;
    IF NOT EXISTS(SELECT 1 FROM dbo.PruebaRelacionUsuario_Juan WHERE UsuarioID=@Usuario)
        OR NOT EXISTS(SELECT 1 FROM dbo.PruebaRelacionTecnico_Juan WHERE TecnicoID=@Tecnico)
        THROW 51010, 'Los hijos deben conservarse', 1;
    ROLLBACK;
    PRINT 'Ambas FK bloquearon la eliminacion y conservaron los hijos. Objetos y datos revertidos.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK;
    THROW;
END CATCH;
SET XACT_ABORT ON;
