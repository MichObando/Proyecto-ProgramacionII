-- =====================================================================
-- Pruebas del CRUD de DetallesReparacion (ejecutar despues de 01 y 02).
-- =====================================================================
DECLARE @Id INT, @R INT;

-- Agregar
EXEC @R = dbo.SP_AgregarDetalle @ReparacionID = 1, @Descripcion = N'Cambio de pasta térmica y limpieza',
          @FechaInicio = '2026-11-21', @FechaFin = '2026-11-22', @NuevoID = @Id OUTPUT;
PRINT 'Agregar -> resultado ' + CAST(@R AS VARCHAR) + ', nuevo ID ' + CAST(@Id AS VARCHAR);

EXEC dbo.SP_AgregarDetalle 1, N'Reinstalación de Windows', '2026-11-23', NULL, @Id OUTPUT;
EXEC dbo.SP_AgregarDetalle 2, N'Limpieza de cabezales', '2026-11-26', NULL, @Id OUTPUT;

-- Consultar todos / por reparacion / uno
EXEC dbo.SP_ConsultarDetalles;
EXEC dbo.SP_ConsultarDetalles @ReparacionID = 1;
EXEC dbo.SP_ConsultarDetalles @DetalleID = @Id;

-- Modificar (marcar como terminado)
EXEC @R = dbo.SP_ModificarDetalle @Id, 2, N'Limpieza de cabezales y alineación', '2026-11-26', '2026-11-28';
PRINT 'Modificar -> ' + CAST(@R AS VARCHAR) + ' (1 = ok)';

-- Validacion: fecha fin antes que inicio (debe dar error 51004)
BEGIN TRY
    EXEC dbo.SP_AgregarDetalle 1, N'Prueba fechas', '2026-11-30', '2026-11-01', @Id OUTPUT;
END TRY
BEGIN CATCH
    PRINT 'Error esperado: ' + ERROR_MESSAGE();
END CATCH;

-- Validacion: reparacion inexistente (debe dar error 51003)
BEGIN TRY
    EXEC dbo.SP_AgregarDetalle 9999, N'Prueba FK', '2026-11-30', NULL, @Id OUTPUT;
END TRY
BEGIN CATCH
    PRINT 'Error esperado: ' + ERROR_MESSAGE();
END CATCH;

-- Eliminar un ID que no existe (debe devolver 0)
EXEC @R = dbo.SP_EliminarDetalle 9999;
PRINT 'Eliminar inexistente -> ' + CAST(@R AS VARCHAR) + ' (0 = no encontrado)';
