# Diagrama e integración del proyecto final

Revisión: 4 de diciembre de 2026.

## Estado comprobado en SQL Server

Se actualizó el explorador de SSMS y se ejecutó una consulta de solo lectura en `JUAN1\SQLEXPRESS`, base `ProyectoFinal_UsuariosTecnicos_Juan`:

- Existen Usuarios y Tecnicos, con sus PK y los siete campos esperados en conjunto.
- Existen los ocho procedimientos de Juan.
- No existen Equipos, Reparaciones, Asignaciones ni DetallesReparacion en esta base.
- La consulta de FK devolvió cero filas. Las FK ficticias de las pruebas anteriores fueron revertidas.

Por tanto, **no se puede obtener de esta base una captura real de seis tablas**. No se ha inspeccionado ni modificado una base grupal de Michelle.

## Archivos preparados

- `DIAGRAMA_SEIS_TABLAS_PROVISIONAL.png`: referencia legible de las seis tablas y cinco relaciones, basada en los campos del prompt. No es una captura de SSMS ni prueba de integración.
- `SQL/06_InspeccionarDiagrama.sql`: inspección de solo lectura, restringida a la base independiente actual.
- `SQL/07_PROPUESTA_SeisTablas.sql`: propuesta **no ejecutada** para crear exclusivamente una base nueva llamada `ProyectoFinal_Diagrama_Prueba_Juan`. Se detiene si ya existe, si se seleccionó otro servidor/contexto o si no se habilitó explícitamente su autorización. No contiene DROP, ALTER de objetos existentes ni CRUD de los compañeros.

En la propuesta se eligieron NVARCHAR(100) para TipoEquipo/Modelo, NVARCHAR(50) para Estado, NVARCHAR(1000) para Descripcion y DATETIME2(0) para fechas. FechaFin permite NULL; los demás campos son obligatorios. Estas decisiones no estaban detalladas en el prompt y **deben acordarse con los responsables antes de integrar**. No se define unicidad en Asignaciones porque no se ha confirmado esa regla de negocio.

## Relaciones que debe mostrar la captura definitiva

| Tabla hija y FK | Tabla padre y PK |
|---|---|
| Equipos.UsuarioID | Usuarios.UsuarioID |
| Reparaciones.EquipoID | Equipos.EquipoID |
| Asignaciones.ReparacionID | Reparaciones.ReparacionID |
| Asignaciones.TecnicoID | Tecnicos.TecnicoID |
| DetallesReparacion.ReparacionID | Reparaciones.ReparacionID |

La propuesta representa un padre con cero o muchos hijos, y cada hijo con un padre obligatorio. Todas las FK usan NO ACTION; no se borran hijos en cascada.

## Obtener el diagrama de SSMS, paso a paso

1. Conectarse a `JUAN1\SQLEXPRESS` con autenticación de Windows. Para la propuesta, revisar y autorizar primero la base nueva; abrir `07_PROPUESTA_SeisTablas.sql`, seleccionar **master**, cambiar únicamente `@Autorizado` de 0 a 1 y ejecutar **el archivo completo**. No ejecutarlo parcialmente. Si el nombre existe, detenerse: el script no debe adaptarse para sobrescribirlo. No cambiar la conexión de la aplicación a esta base de diagramación.
2. En Explorador de objetos, clic derecho en **Bases de datos → Actualizar**. Expandir **ProyectoFinal_Diagrama_Prueba_Juan**. Si se usa la base grupal integrada, su responsable debe confirmar antes las seis tablas y las cinco relaciones.
3. Clic derecho en **Diagramas de base de datos → Nuevo diagrama de base de datos**. Si SSMS pide instalar objetos de soporte, esto escribe objetos de diagramación: hacerlo solamente en la nueva base autorizada o con permiso del responsable del grupo. La configuración inicial requiere pertenecer a db_owner. No modificar propietarios ni permisos para saltar el requisito.
4. Seleccionar **Usuarios, Equipos, Tecnicos, Reparaciones, Asignaciones y DetallesReparacion**; pulsar **Agregar** y luego **Cerrar**.
5. Distribuir las tablas como la imagen provisional. En cada tabla, usar **Vista de tabla → Estándar**, de modo que se vean las columnas y las llaves. Verificar las cinco líneas de relación. Si falta alguna, no dibujar una relación nueva sobre las tablas del grupo sin coordinarla: arrastrar columnas puede modificar el esquema.
6. Guardar el diagrama como `Diagrama_Equipos_Reparaciones`. No aceptar cambios estructurales inesperados a tablas.
7. Maximizar SSMS y ajustar la vista para que las seis tablas y sus campos sean legibles. Abrir **Herramienta Recortes** desde Inicio → **Nuevo** → recortar únicamente el diagrama → **Guardar como** PNG en la carpeta de esta entrega. Nombre sugerido: `DIAGRAMA_SSMS_DEFINITIVO.png`.
8. Si la captura procede de la base de propuesta, rotularla **Propuesta de integración**. Solo la captura de la base grupal efectivamente integrada debe presentarse como definitiva del grupo.

Referencia: [crear un diagrama en SSMS](https://learn.microsoft.com/en-us/ssms/visual-db-tools/create-a-new-database-diagram-visual-database-tools), [objetos y permisos de soporte](https://learn.microsoft.com/en-us/ssms/visual-db-tools/set-up-database-diagram-designer-visual-database-tools).

## Pendientes del grupo, según la aclaración del 2 de diciembre

Los módulos de Juan aportan dos mantenimientos y ocho procedimientos. Se debe comprobar con Michelle la solución real, framework .NET Framework 4.8, namespaces, DBconn, MasterPage, conexión y autenticación. No se ha recibido la ruta del repositorio grupal y no se ha publicado nada.

El grupo debe integrar seis mantenimientos, Login, las seis tablas, las cinco FK y los CRUD por SP: 24 procedimientos al incluir las cuatro operaciones de cada tabla; mínimo de 18 para agregar/modificar/eliminar según la aclaración facilitada. La propuesta de esquema **no sustituye los cuatro módulos de los compañeros**. También faltan prueba conjunta, captura definitiva y entrega coordinada en GitHub/Moodle.

Copiar/adaptar solo las clases y páginas de Juan en una rama autorizada, reutilizando modelos/conexión ya existentes; no reemplazar la solución de Michelle. Proteger ambas URLs con el Login grupal y comprobar eliminaciones de usuarios con equipos y técnicos con asignaciones reales.
