-- SOLO lectura. Ejecutar cuando el responsable haya instalado el esquema grupal.
-- No se espera que pase en la base independiente que solo tiene dos tablas.
DECLARE @Esperadas TABLE (Hija SYSNAME, Columna SYSNAME, Padre SYSNAME);
INSERT @Esperadas VALUES (N'Equipos', N'UsuarioID', N'Usuarios'), (N'Asignaciones', N'TecnicoID', N'Tecnicos');
IF EXISTS (
    SELECT 1 FROM @Esperadas e WHERE NOT EXISTS (
        SELECT 1 FROM sys.foreign_keys fk
        JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
        JOIN sys.columns ch ON ch.object_id=fc.parent_object_id AND ch.column_id=fc.parent_column_id
        JOIN sys.columns cp ON cp.object_id=fc.referenced_object_id AND cp.column_id=fc.referenced_column_id
        WHERE fk.parent_object_id=OBJECT_ID(N'dbo.'+e.Hija)
        AND fk.referenced_object_id=OBJECT_ID(N'dbo.'+e.Padre)
        AND ch.name=e.Columna AND cp.name=e.Columna
        AND fk.delete_referential_action=0 AND fk.is_disabled=0 AND fk.is_not_trusted=0
    )
)
    THROW 51020, 'Falta una FK confiable con NO ACTION para Equipos o Asignaciones. Coordine el esquema; este script no modifica objetos.', 1;
PRINT 'Las relaciones requeridas existen, estan activas y no borran hijos en cascada.';
