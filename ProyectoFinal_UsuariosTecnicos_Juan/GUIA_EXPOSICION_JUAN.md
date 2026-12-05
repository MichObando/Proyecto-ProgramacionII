# Guía de exposición — Juan

## Mi parte

«Desarrollé Usuarios y Técnicos. Usuarios guarda el nombre, correo y teléfono de la persona cuyos equipos se atienden. Técnicos guarda el nombre y la especialidad de quien repara. Ambos permiten agregar, consultar, modificar y eliminar mediante procedimientos almacenados».

## Tablas y relaciones

La llave primaria identifica de manera única un registro: UsuarioID o TecnicoID. IDENTITY asigna el siguiente número; los huecos son normales. La llave foránea vincula una tabla con otra: Equipos debe referenciar UsuarioID y Asignaciones debe referenciar TecnicoID. SQL Server debe impedir eliminar un padre con hijos. Mis scripts no borran equipos ni asignaciones, ni crean esos módulos.

## Las tres capas

- Datos: CLSUsuarios y CLSTecnicos representan los campos con propiedades get y set. No se conectan a SQL.
- Lógica: Usuarios_Logica y Tecnicos_Logica validan y llaman a DBconn. DBconn usa ADO.NET para ejecutar procedimientos y liberar conexiones.
- Presentación: páginas ASPX, controles, eventos y CSS. El GridView muestra filas; el código detrás llama a la lógica.

Un procedimiento almacenado es una operación SQL guardada en la base. El profesor lo pide para centralizar el CRUD, practicar parámetros y separar la aplicación de las sentencias SQL. `CommandType.StoredProcedure` indica que el nombre del comando representa un procedimiento, no una consulta SQL literal. SqlParameter envía cada valor con su tipo, sin concatenarlo en SQL.

## Qué sucede al presionar cada botón

1. Agregar: los validadores revisan los campos; la lógica vuelve a validar y recorta espacios. La página consume un token para impedir repetir el POST. DBconn abre la conexión configurada, ejecuta SP_Agregar..., lee RETURN y cierra recursos con using. Si devuelve 1, la página redirige y muestra la lista actualizada y un formulario vacío.
2. Consultar: al abrir la pantalla o actualizar la lista se llama a SP_Consultar... sin ID. El resultado DataTable se asigna al GridView. Al seleccionar se consulta de nuevo por el ID de DataKeys y se carga el formulario.
3. Guardar cambios: toma el ID del ViewState, valida y ejecuta SP_Modificar... con WHERE por ID. Solo modifica los demás campos. RETURN 0 informa que el registro desapareció, sin inventar éxito.
4. Eliminar: pide confirmación, valida ID y llama a SP_Eliminar.... Si SQL detecta una FK responde con error 547; la aplicación informa que existen relaciones. No elimina hijos para forzar el borrado.
5. Cancelar limpia la selección y el formulario. Actualizar vuelve a consultar SQL y limpia la selección.

`try/catch` permite traducir errores en mensajes entendibles y registrar detalles para diagnóstico. No equivale a ocultar un fallo ni convertirlo en éxito. El bloque using libera conexiones aunque falle la consulta.

## Demostración sugerida

Las ocho operaciones CRUD de la versión anterior fueron probadas manualmente el 04/12/2026, según Juan. La versión simplificada necesita completar los casos de INFORME_PRUEBAS.md. Antes de exponer: ensayar en la base de demostración autorizada y completar los casos de integración pendientes del informe.
Abra Usuarios, registre `Ejemplo de exposición`, correo `demo@example.invalid` y teléfono ficticio `0000-0000`. Muestre el ID generado. Seleccione, cambie el nombre y guarde. Actualice y compruebe que persiste. Elimine el registro sin hijos. Repita con un técnico y su especialidad.
Pruebe espacios en nombre, correo incorrecto y un campo requerido vacío. Demuestre que se rechazan sin escribir datos. Con el esquema grupal ya probado, intente borrar un usuario con un equipo y un técnico con una asignación. Compruebe que padres e hijos permanecen. No improvise estas pruebas sobre datos reales.
Muestre en SSMS los ocho procedimientos, y siga una llamada desde el botón hasta RETURN. Explique la diferencia entre funciones desarrolladas y pruebas realmente ejecutadas.

## Preguntas posibles de práctica

**¿Por qué teléfono no es entero?** Puede llevar ceros iniciales, prefijo y separadores; no se usa para operaciones aritméticas.

**¿Cómo sabes que se modificó?** El procedimiento captura @@ROWCOUNT inmediatamente después del UPDATE y devuelve 1 o 0. No uso el valor de ExecuteNonQuery porque NOCOUNT puede hacerlo -1.

**¿Por qué no verificas existencia con otro SELECT antes?** Otro usuario podría borrar el registro entre el SELECT y el UPDATE. El WHERE y el conteo de filas comprueban el resultado en la propia operación.

**¿Se puede cambiar la llave primaria?** No. El ID solo identifica la fila; no se incluye en SET.

**¿Dónde está la conexión?** En Web.config, con nombre Reparaciones. DBconn la lee; las páginas no tienen credenciales.

**¿Qué protege al formulario?** Validación del lado servidor, parámetros SQL, ViewState con MAC y vinculado a sesión, validación de eventos y un token por envío. La autenticación y autorización se integran con el Login del grupo.

**¿Qué ocurre si dos personas editan el mismo registro?** Se guarda la última modificación. No hay control de versiones porque el diagrama no incluye esa columna. Si el otro lo borró, se informa que no existe.

**¿Por qué no hiciste el Login?** Es una dependencia del sistema grupal. Este trabajo incluye solo Usuarios y Técnicos y no agrega contraseñas al diagrama.

**¿Ya está listo todo el proyecto del grupo?** No: mi paquete es independiente. Debemos confirmar el esquema, integrar el Login y ejecutar las pruebas de integración antes de declarar terminado el sistema.

## Explicar la simplificación

Cada botón ejecuta un método normal de la lógica dentro de try/catch. DBconn tiene Consultar para devolver DataTable y Cambiar para leer RETURN. No hay Func, Action, lambdas ni Ejecutar<T> en los archivos compilados. Las páginas solo heredan de Page, requerido por ASP.NET Web Forms; no hay PaginaBase compartida.

Session guarda un arreglo de hasta 64 códigos de formulario. ViewState conserva el código de la página actual. Antes de escribir, se busca y consume ese código con un ciclo for; si ya no existe, se rechaza el envío. Se mantiene para evitar duplicados sin agregar tecnologías. El Login es responsabilidad de la integración grupal y no es reemplazado por ese código.
