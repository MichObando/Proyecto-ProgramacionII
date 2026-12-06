# Módulo: Detalles de reparación

CRUD de la tabla `DetallesReparacion`. Usa la misma estructura y el mismo estilo que el módulo de Usuarios y Técnicos (Juan):
3 capas (`CapaDatos`, `CapaLogica`, `CapaPresentacion`), namespace `ProyectoFinal`, conexión `Reparaciones` y solo procedimientos almacenados.

## Qué incluye

| Capa | Archivo | Contenido |
|---|---|---|
| SQL | `SQL/01_Tabla_DetallesReparacion.sql` | Tabla con PK, FK a `Reparaciones` y validaciones `CHECK` (descripción y fechas) |
| SQL | `SQL/02_Procedimientos_DetallesReparacion.sql` | `SP_AgregarDetalle`, `SP_ConsultarDetalles`, `SP_ModificarDetalle`, `SP_EliminarDetalle`, `SP_ListarReparacionesParaDetalle` |
| SQL | `SQL/03_PruebasCRUD_DetallesReparacion.sql` | Pruebas del CRUD y de las validaciones |
| SQL | `SQL/00_Provisional_ParaPruebas.sql` | Solo para probar solo: crea Usuarios/Equipos/Reparaciones mínimas si no existen |
| Modelo | `CapaDatos/CLSDetallesReparacion.cs` | Clase con las propiedades de la tabla |
| Lógica | `CapaLogica/DetallesReparacion_Logica.cs` | Validaciones y llamadas a los procedimientos |
| Vista | `CapaPresentacion/DetallesReparacion.aspx` (+ `.cs`, `.designer.cs`) | Pantalla del CRUD |
| Vista | `CapaPresentacion/Content/modulo-detalles.css` | Estilos extra del módulo |

## Extras de la pantalla
- Resumen con total de trabajos, en proceso y terminados.
- Filtro de la lista por reparación.
- La reparación se elige de una lista y las fechas con calendario.
- Estado calculado ("En proceso" / "Terminado") con color, y días que lleva o duró el trabajo.
- Botón **Marcar terminado hoy**.
- Validación de fechas en 3 niveles: pantalla, lógica y SQL (la fecha de fin no puede ser antes que la de inicio).

## Cómo probarlo solo
1. En SQL Server, sobre una base de pruebas, ejecutar en orden: `00`, `01`, `02` y (opcional) `03`.
2. En `CapaPresentacion/Web.config`, ajustar `Data Source` e `Initial Catalog`.
3. Abrir `ProyectoFinal_DetallesReparacion.sln` y ejecutar.

## Cómo unirlo al proyecto del grupo
- Copiar `CLSDetallesReparacion.cs`, `DetallesReparacion_Logica.cs`, `DetallesReparacion.aspx` (+ `.cs`, `.designer.cs`) y `modulo-detalles.css` a las mismas carpetas del proyecto principal y agregarlos a su `.csproj`.
- **No** copiar `CapaLogica/DBconn.cs`, `CapaLogica/Validaciones.cs` ni `Content/modulos-juan.css`: son copias de los de Juan, incluidas solo para que este módulo compile por separado.
- Ejecutar `01` y `02` en la base del grupo (no ejecutar `00` si las tablas ya existen).
- Agregar en el menú de las demás páginas: `<a href="DetallesReparacion.aspx">Detalles</a>`.
