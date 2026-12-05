-- SOLO LECTURA. Ejecutar en la base independiente de Juan.
-- No crea tablas, relaciones ni objetos de soporte de diagramas.
SET NOCOUNT ON;
IF CONVERT(NVARCHAR(128), SERVERPROPERTY('ServerName')) <> N'JUAN1\SQLEXPRESS'
    THROW 51030, 'Servidor distinto al del proyecto final.', 1;
IF DB_NAME() <> N'ProyectoFinal_UsuariosTecnicos_Juan'
    THROW 51030, 'Seleccione exclusivamente la base del proyecto final.', 1;

SELECT DB_NAME() AS BaseConsultada;
SELECT e.Tabla,
       CASE WHEN t.object_id IS NULL THEN N'FALTA' ELSE N'EXISTE' END AS Estado
FROM (VALUES (N'Usuarios'),(N'Equipos'),(N'Tecnicos'),(N'Reparaciones'),
             (N'Asignaciones'),(N'DetallesReparacion')) e(Tabla)
LEFT JOIN sys.tables t ON t.name=e.Tabla AND t.schema_id=SCHEMA_ID(N'dbo')
ORDER BY e.Tabla;

SELECT t.name AS Tabla, c.name AS Columna, ty.name AS Tipo,
       c.max_length AS LongitudBytes, c.is_nullable AS PermiteNull,
       CASE WHEN pk.column_id IS NULL THEN 0 ELSE 1 END AS EsPK
FROM sys.tables t
JOIN sys.columns c ON c.object_id=t.object_id
JOIN sys.types ty ON ty.user_type_id=c.user_type_id
LEFT JOIN (
    SELECT i.object_id, ic.column_id FROM sys.indexes i
    JOIN sys.index_columns ic ON ic.object_id=i.object_id AND ic.index_id=i.index_id
    WHERE i.is_primary_key=1
) pk ON pk.object_id=c.object_id AND pk.column_id=c.column_id
WHERE t.schema_id=SCHEMA_ID(N'dbo')
  AND t.name IN (N'Usuarios',N'Equipos',N'Tecnicos',N'Reparaciones',N'Asignaciones',N'DetallesReparacion')
ORDER BY t.name,c.column_id;

SELECT fk.name AS LlaveForanea, OBJECT_NAME(fkc.parent_object_id) AS TablaHija,
       ch.name AS ColumnaFK, OBJECT_NAME(fkc.referenced_object_id) AS TablaPadre,
       cp.name AS ColumnaReferenciada, fk.is_disabled, fk.is_not_trusted,
       fk.delete_referential_action_desc AS AlEliminar
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
JOIN sys.columns ch ON ch.object_id=fkc.parent_object_id AND ch.column_id=fkc.parent_column_id
JOIN sys.columns cp ON cp.object_id=fkc.referenced_object_id AND cp.column_id=fkc.referenced_column_id
WHERE OBJECT_SCHEMA_NAME(fkc.parent_object_id)=N'dbo'
ORDER BY TablaHija,LlaveForanea;
