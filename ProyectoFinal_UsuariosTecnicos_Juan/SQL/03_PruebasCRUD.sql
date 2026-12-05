-- Proteccion de destino: exclusivamente la base independiente de Juan.
IF CONVERT(NVARCHAR(128), SERVERPROPERTY('ServerName')) <> N'JUAN1\SQLEXPRESS'
    THROW 51030, 'Servidor distinto al autorizado; operacion cancelada.', 1;
IF DB_NAME() <> N'ProyectoFinal_UsuariosTecnicos_Juan'
    THROW 51030, 'Base distinta a ProyectoFinal_UsuariosTecnicos_Juan; operacion cancelada.', 1;

-- SOLO en una base de pruebas aislada, después de 01 y 02.
-- Todos los registros ficticios se revierten. IDENTITY puede dejar huecos tras ROLLBACK.
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @Resultado INT, @Usuario INT, @Tecnico INT;
    EXEC @Resultado=dbo.SP_AgregarUsuario N'PRUEBA Juan', N'juan.prueba@example.invalid', N'0000-0000', @Usuario OUTPUT;
    IF @Resultado<>1 OR @Usuario IS NULL THROW 51010, 'Fallo al agregar usuario', 1;
    EXEC dbo.SP_ConsultarUsuarios @Usuario;
    IF NOT EXISTS(SELECT 1 FROM dbo.Usuarios WHERE UsuarioID=@Usuario AND Nombre=N'PRUEBA Juan') THROW 51010, 'Usuario no encontrado', 1;
    EXEC @Resultado=dbo.SP_ModificarUsuario @Usuario, N'PRUEBA Juan editado', N'editado@example.invalid', N'0000-0001';
    IF @Resultado<>1 OR NOT EXISTS(SELECT 1 FROM dbo.Usuarios WHERE UsuarioID=@Usuario AND Nombre=N'PRUEBA Juan editado') THROW 51010, 'Fallo al modificar usuario', 1;
    EXEC @Resultado=dbo.SP_AgregarTecnico N'PRUEBA Tecnico', N'Diagnostico', @Tecnico OUTPUT;
    IF @Resultado<>1 OR @Tecnico IS NULL THROW 51010, 'Fallo al agregar tecnico', 1;
    EXEC dbo.SP_ConsultarTecnicos @Tecnico;
    EXEC @Resultado=dbo.SP_ModificarTecnico @Tecnico, N'PRUEBA Tecnico editado', N'Redes';
    IF @Resultado<>1 OR NOT EXISTS(SELECT 1 FROM dbo.Tecnicos WHERE TecnicoID=@Tecnico AND Especialidad=N'Redes') THROW 51010, 'Fallo al modificar tecnico', 1;
    EXEC @Resultado=dbo.SP_EliminarUsuario @Usuario;
    IF @Resultado<>1 OR EXISTS(SELECT 1 FROM dbo.Usuarios WHERE UsuarioID=@Usuario) THROW 51010, 'Fallo al eliminar usuario', 1;
    EXEC @Resultado=dbo.SP_EliminarTecnico @Tecnico;
    IF @Resultado<>1 OR EXISTS(SELECT 1 FROM dbo.Tecnicos WHERE TecnicoID=@Tecnico) THROW 51010, 'Fallo al eliminar tecnico', 1;
    -- Los IDs recién eliminados son IDs inexistentes comprobados.
    EXEC @Resultado=dbo.SP_ModificarUsuario @Usuario, N'PRUEBA', N'prueba@example.invalid', N'0000';
    IF @Resultado<>0 THROW 51010, 'Debe devolver 0 para usuario inexistente', 1;
    EXEC @Resultado=dbo.SP_EliminarUsuario @Usuario;
    IF @Resultado<>0 THROW 51010, 'Debe devolver 0 al eliminar usuario inexistente', 1;
    EXEC @Resultado=dbo.SP_ModificarTecnico @Tecnico, N'PRUEBA', N'Redes';
    IF @Resultado<>0 THROW 51010, 'Debe devolver 0 para tecnico inexistente', 1;
    EXEC @Resultado=dbo.SP_EliminarTecnico @Tecnico;
    IF @Resultado<>0 THROW 51010, 'Debe devolver 0 al eliminar tecnico inexistente', 1;
    EXEC dbo.SP_ConsultarUsuarios @Usuario;
    EXEC dbo.SP_ConsultarTecnicos @Tecnico;
    ROLLBACK;
    PRINT 'CRUD e IDs inexistentes: pruebas correctas; datos revertidos.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK;
    THROW;
END CATCH;
