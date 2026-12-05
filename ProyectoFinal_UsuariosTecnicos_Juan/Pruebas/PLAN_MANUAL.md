# Comprobación manual de la versión simplificada

Usar únicamente la base independiente autorizada y datos ficticios. Las pruebas de la versión anterior no sustituyen esta matriz. La compilación y los 31 casos automatizados ya pasaron.

1. Abrir la solución, establecer CapaPresentacion como inicio y usar IIS Express. Si Visual Studio pide recargar el proyecto modificado, recargarlo antes de iniciar.
2. Abrir Usuarios.aspx. Si aparece el usuario 1003 con nombre `PRUEBA Simplificada Editada` y correo `simplificada@example.invalid`, seleccionarlo. Pulsar Eliminar y Cancelar: debe permanecer. Volver a Eliminar y confirmar: debe desaparecer. No borrar otros datos.
3. Crear un usuario ficticio con nombre, correo `prueba@example.invalid` y teléfono `0000-0000`. Confirmar que aparece un ID. Actualizar lista y seleccionar: deben conservarse los datos. Modificar nombre y teléfono, guardar y consultar de nuevo. Eliminar únicamente ese registro. Agregar/consultar/modificar ya fueron observados por Codex; repetirlos permite validar el recorrido completo localmente.
4. Abrir Tecnicos.aspx. Agregar `PRUEBA Tecnico Simple` con especialidad `Redes`. Actualizar lista y seleccionar. Cambiar especialidad a `Hardware`, guardar y comprobar que conserva el ID. Eliminar, primero cancelar y comprobar que sigue; después confirmar y comprobar que desaparece. Este recorrido sigue pendiente tras la simplificación.
5. En ambas páginas, pulsar Agregar con campos vacíos: debe indicar campos obligatorios sin crear registros. En Usuarios probar un correo inválido con el resto completo: debe rechazarlo sin escribir.
6. Tras un alta correcta, recargar el navegador: debe quedar una sola fila. Probar doble envío y dos pestañas independientes; los códigos de formulario no deben mezclar registros. Son casos pendientes de verificación manual.
7. En SSMS, seleccionando exclusivamente la base final, ejecutar `EXEC dbo.SP_ConsultarUsuarios;` y `EXEC dbo.SP_ConsultarTecnicos;` para contrastar los datos con la web.
8. Después de integrar: comprobar que Login protege ambas URLs directas; que usuarios con equipos y técnicos con asignaciones no se eliminan; y que los módulos de los compañeros siguen funcionando.

Registrar por caso fecha, resultado y cualquier mensaje real. No marcar las pruebas avanzadas de concurrencia, límites, sesión, múltiples pestañas o FK reales como aprobadas por ejecutar solo el recorrido básico.
