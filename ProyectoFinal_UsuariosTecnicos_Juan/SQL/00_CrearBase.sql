-- Creacion de base independiente; ejecucion autorizada por Juan el 03/12/2026.
-- Servidor confirmado por Juan: JUAN1\SQLEXPRESS, autenticacion de Windows.
-- Ejecutar este archivo solamente conectado a master, despues de autorizarlo.
-- No modifica ninguna base existente; se detiene si el nombre ya existe.
SET NOCOUNT ON;
IF CONVERT(NVARCHAR(128), SERVERPROPERTY('ServerName')) <> N'JUAN1\SQLEXPRESS'
    THROW 51030, 'Servidor distinto al autorizado. No se realizo ningun cambio.', 1;
IF DB_NAME() <> N'master'
    THROW 51030, 'Abra una consulta en master para crear la base independiente. No ejecute este archivo en otra base.', 1;
IF DB_ID(N'ProyectoFinal_UsuariosTecnicos_Juan') IS NOT NULL
    THROW 51030, 'El nombre de la base final ya existe. Revisar antes de continuar; no se modifica ni reemplaza.', 1;
EXEC(N'CREATE DATABASE [ProyectoFinal_UsuariosTecnicos_Juan]');
PRINT 'Base independiente creada: ProyectoFinal_UsuariosTecnicos_Juan. No se modificaron bases existentes.';
-- A continuacion, seleccionar EXCLUSIVAMENTE esta nueva base y ejecutar 01 y 02.
