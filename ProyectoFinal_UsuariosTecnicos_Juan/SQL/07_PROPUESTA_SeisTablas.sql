-- PROPUESTA DE INTEGRACION. NO EJECUTADA. No es el esquema confirmado de Michelle.
-- Crea SOLO una base nueva de demostracion; no utiliza ni cambia bases existentes.
-- Revisar con el grupo longitudes, tipos y nulabilidad de sus cuatro tablas.
-- Usuarios/Tecnicos mantienen los tipos del modulo de Juan.
-- Ejecutar el archivo COMPLETO desde master, despues de autorizar su creacion.
-- Para habilitarlo, cambiar @Autorizado a 1 SOLO despues de revisar y autorizar.
SET NOCOUNT ON;
DECLARE @Autorizado BIT = 0;
IF @Autorizado <> 1
    THROW 51040, 'Propuesta sin ejecutar. Requiere autorizacion para crear ProyectoFinal_Diagrama_Prueba_Juan.', 1;
IF CONVERT(NVARCHAR(128), SERVERPROPERTY('ServerName')) <> N'JUAN1\SQLEXPRESS'
    THROW 51040, 'Servidor distinto al previsto.', 1;
IF DB_NAME() <> N'master'
    THROW 51040, 'Ejecutar desde master; no desde una base del examen o del grupo.', 1;
IF DB_ID(N'ProyectoFinal_Diagrama_Prueba_Juan') IS NOT NULL
    THROW 51040, 'El destino ya existe. No se modifica, borra ni reemplaza.', 1;

EXEC(N'CREATE DATABASE [ProyectoFinal_Diagrama_Prueba_Juan]');
-- Un solo lote evita continuar en otra base si falla un USE separado por GO.
-- Si falla la instalacion, se revierten las tablas; la base nueva queda vacia.
EXEC(N'USE [ProyectoFinal_Diagrama_Prueba_Juan];
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 CREATE TABLE dbo.Usuarios (
  UsuarioID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Usuarios PRIMARY KEY,
  Nombre NVARCHAR(100) NOT NULL,
  CorreoElectronico NVARCHAR(254) NOT NULL,
  Telefono NVARCHAR(25) NOT NULL,
  CONSTRAINT CK_Usuarios_Nombre CHECK(LEN(LTRIM(RTRIM(Nombre)))>0),
  CONSTRAINT CK_Usuarios_Correo CHECK(LEN(LTRIM(RTRIM(CorreoElectronico)))>0),
  CONSTRAINT CK_Usuarios_Telefono CHECK(LEN(LTRIM(RTRIM(Telefono)))>0)
 );
 CREATE TABLE dbo.Tecnicos (
  TecnicoID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Tecnicos PRIMARY KEY,
  Nombre NVARCHAR(100) NOT NULL,
  Especialidad NVARCHAR(100) NOT NULL,
  CONSTRAINT CK_Tecnicos_Nombre CHECK(LEN(LTRIM(RTRIM(Nombre)))>0),
  CONSTRAINT CK_Tecnicos_Especialidad CHECK(LEN(LTRIM(RTRIM(Especialidad)))>0)
 );
 CREATE TABLE dbo.Equipos (
  EquipoID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipos PRIMARY KEY,
  TipoEquipo NVARCHAR(100) NOT NULL,
  Modelo NVARCHAR(100) NOT NULL,
  UsuarioID INT NOT NULL,
  CONSTRAINT FK_Equipos_Usuarios FOREIGN KEY(UsuarioID)
   REFERENCES dbo.Usuarios(UsuarioID) ON DELETE NO ACTION ON UPDATE NO ACTION
 );
 CREATE TABLE dbo.Reparaciones (
  ReparacionID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reparaciones PRIMARY KEY,
  EquipoID INT NOT NULL,
  FechaSolicitud DATETIME2(0) NOT NULL,
  Estado NVARCHAR(50) NOT NULL,
  CONSTRAINT FK_Reparaciones_Equipos FOREIGN KEY(EquipoID)
   REFERENCES dbo.Equipos(EquipoID) ON DELETE NO ACTION ON UPDATE NO ACTION
 );
 CREATE TABLE dbo.Asignaciones (
  AsignacionID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Asignaciones PRIMARY KEY,
  ReparacionID INT NOT NULL,
  TecnicoID INT NOT NULL,
  FechaAsignacion DATETIME2(0) NOT NULL,
  CONSTRAINT FK_Asignaciones_Reparaciones FOREIGN KEY(ReparacionID)
   REFERENCES dbo.Reparaciones(ReparacionID) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT FK_Asignaciones_Tecnicos FOREIGN KEY(TecnicoID)
   REFERENCES dbo.Tecnicos(TecnicoID) ON DELETE NO ACTION ON UPDATE NO ACTION
 );
 CREATE TABLE dbo.DetallesReparacion (
  DetalleID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DetallesReparacion PRIMARY KEY,
  ReparacionID INT NOT NULL,
  Descripcion NVARCHAR(1000) NOT NULL,
  FechaInicio DATETIME2(0) NOT NULL,
  FechaFin DATETIME2(0) NULL,
  CONSTRAINT FK_DetallesReparacion_Reparaciones FOREIGN KEY(ReparacionID)
   REFERENCES dbo.Reparaciones(ReparacionID) ON DELETE NO ACTION ON UPDATE NO ACTION
 );
 IF (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0)<>6
    THROW 51041, ''No se obtuvieron seis tablas.'', 1;
 IF (SELECT COUNT(*) FROM sys.foreign_keys WHERE is_disabled=0 AND is_not_trusted=0)<>5
    THROW 51041, ''No se obtuvieron cinco relaciones activas y confiables.'', 1;
 COMMIT;
 SELECT DB_NAME() AS BaseNueva, name AS Tabla FROM sys.tables WHERE is_ms_shipped=0;
 SELECT name AS Relacion, delete_referential_action_desc AS AlEliminar FROM sys.foreign_keys;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;');
-- Esta propuesta no instala los CRUD de los cuatro modulos de los companeros.
-- No cambiar Web.config a esta base: es solamente para revisar el diagrama.
