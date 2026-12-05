-- Proteccion de destino: exclusivamente la base independiente de Juan.
IF CONVERT(NVARCHAR(128), SERVERPROPERTY('ServerName')) <> N'JUAN1\SQLEXPRESS'
    THROW 51030, 'Servidor distinto al autorizado; operacion cancelada.', 1;
IF DB_NAME() <> N'ProyectoFinal_UsuariosTecnicos_Juan'
    THROW 51030, 'Base distinta a ProyectoFinal_UsuariosTecnicos_Juan; operacion cancelada.', 1;

-- Ejecutar sobre una base NUEVA de pruebas elegida en SSMS. No crea ni selecciona una base.
-- Propuesta independiente: INT IDENTITY(1,1), NVARCHAR, campos obligatorios.
-- Si ya hay tablas, valida el contrato sin alterarlas ni borrar datos.
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Usuarios (
        UsuarioID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Usuarios PRIMARY KEY,
        Nombre NVARCHAR(100) NOT NULL,
        CorreoElectronico NVARCHAR(254) NOT NULL,
        Telefono NVARCHAR(25) NOT NULL,
        CONSTRAINT CK_Usuarios_Nombre_Juan CHECK (LEN(LTRIM(RTRIM(Nombre))) > 0),
        CONSTRAINT CK_Usuarios_CorreoElectronico_Juan CHECK (LEN(LTRIM(RTRIM(CorreoElectronico))) > 0),
        CONSTRAINT CK_Usuarios_Telefono_Juan CHECK (LEN(LTRIM(RTRIM(Telefono))) > 0)
        );
    END;
    IF NOT EXISTS (SELECT 1 FROM sys.columns c JOIN sys.types t ON c.user_type_id=t.user_type_id
        WHERE c.object_id=OBJECT_ID(N'dbo.Usuarios') AND c.name=N'UsuarioID' AND t.name=N'int'
        AND c.max_length=4 AND c.is_nullable=0 AND c.is_identity=1)
        THROW 51000, 'Esquema incompatible: Usuarios.UsuarioID. Coordinar con el grupo; no se altero la tabla.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns c JOIN sys.types t ON c.user_type_id=t.user_type_id
        WHERE c.object_id=OBJECT_ID(N'dbo.Usuarios') AND c.name=N'Nombre' AND t.name=N'nvarchar'
        AND c.max_length=200 AND c.is_nullable=0 AND c.is_identity=0)
        THROW 51000, 'Esquema incompatible: Usuarios.Nombre. Coordinar con el grupo; no se altero la tabla.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns c JOIN sys.types t ON c.user_type_id=t.user_type_id
        WHERE c.object_id=OBJECT_ID(N'dbo.Usuarios') AND c.name=N'CorreoElectronico' AND t.name=N'nvarchar'
        AND c.max_length=508 AND c.is_nullable=0 AND c.is_identity=0)
        THROW 51000, 'Esquema incompatible: Usuarios.CorreoElectronico. Coordinar con el grupo; no se altero la tabla.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns c JOIN sys.types t ON c.user_type_id=t.user_type_id
        WHERE c.object_id=OBJECT_ID(N'dbo.Usuarios') AND c.name=N'Telefono' AND t.name=N'nvarchar'
        AND c.max_length=50 AND c.is_nullable=0 AND c.is_identity=0)
        THROW 51000, 'Esquema incompatible: Usuarios.Telefono. Coordinar con el grupo; no se altero la tabla.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.indexes i JOIN sys.index_columns ic ON i.object_id=ic.object_id AND i.index_id=ic.index_id
        JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id
        WHERE i.object_id=OBJECT_ID(N'dbo.Usuarios') AND i.is_primary_key=1 AND c.name=N'UsuarioID' AND ic.key_ordinal=1
        AND (SELECT COUNT(*) FROM sys.index_columns k WHERE k.object_id=i.object_id AND k.index_id=i.index_id AND k.key_ordinal>0)=1)
        THROW 51000, 'Llave primaria incompatible en Usuarios.', 1;
    IF OBJECT_ID(N'dbo.Tecnicos', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Tecnicos (
        TecnicoID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Tecnicos PRIMARY KEY,
        Nombre NVARCHAR(100) NOT NULL,
        Especialidad NVARCHAR(100) NOT NULL,
        CONSTRAINT CK_Tecnicos_Nombre_Juan CHECK (LEN(LTRIM(RTRIM(Nombre))) > 0),
        CONSTRAINT CK_Tecnicos_Especialidad_Juan CHECK (LEN(LTRIM(RTRIM(Especialidad))) > 0)
        );
    END;
    IF NOT EXISTS (SELECT 1 FROM sys.columns c JOIN sys.types t ON c.user_type_id=t.user_type_id
        WHERE c.object_id=OBJECT_ID(N'dbo.Tecnicos') AND c.name=N'TecnicoID' AND t.name=N'int'
        AND c.max_length=4 AND c.is_nullable=0 AND c.is_identity=1)
        THROW 51000, 'Esquema incompatible: Tecnicos.TecnicoID. Coordinar con el grupo; no se altero la tabla.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns c JOIN sys.types t ON c.user_type_id=t.user_type_id
        WHERE c.object_id=OBJECT_ID(N'dbo.Tecnicos') AND c.name=N'Nombre' AND t.name=N'nvarchar'
        AND c.max_length=200 AND c.is_nullable=0 AND c.is_identity=0)
        THROW 51000, 'Esquema incompatible: Tecnicos.Nombre. Coordinar con el grupo; no se altero la tabla.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns c JOIN sys.types t ON c.user_type_id=t.user_type_id
        WHERE c.object_id=OBJECT_ID(N'dbo.Tecnicos') AND c.name=N'Especialidad' AND t.name=N'nvarchar'
        AND c.max_length=200 AND c.is_nullable=0 AND c.is_identity=0)
        THROW 51000, 'Esquema incompatible: Tecnicos.Especialidad. Coordinar con el grupo; no se altero la tabla.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.indexes i JOIN sys.index_columns ic ON i.object_id=ic.object_id AND i.index_id=ic.index_id
        JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id
        WHERE i.object_id=OBJECT_ID(N'dbo.Tecnicos') AND i.is_primary_key=1 AND c.name=N'TecnicoID' AND ic.key_ordinal=1
        AND (SELECT COUNT(*) FROM sys.index_columns k WHERE k.object_id=i.object_id AND k.index_id=i.index_id AND k.key_ordinal>0)=1)
        THROW 51000, 'Llave primaria incompatible en Tecnicos.', 1;
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
-- Las FK Equipos.UsuarioID y Asignaciones.TecnicoID pertenecen al esquema grupal.
-- Deben apuntar a estas PK, sin ON DELETE CASCADE. No se crean los módulos ajenos.
