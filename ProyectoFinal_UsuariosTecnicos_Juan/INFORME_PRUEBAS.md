# Informe de la versión simplificada — 4 de diciembre de 2026

## Cambios ya realizados

Se sustituyeron Func, Action, lambdas y el método genérico de DBconn por métodos normales. Se retiró la dependencia de PaginaBase: ambos code-behind usan directamente System.Web.UI.Page y eventos con try/catch. El control de envíos ahora usa un arreglo de códigos en Session; se mantienen la protección de ViewState, parámetros SQL, validaciones, mensajes y redirección después de escrituras. Las pruebas C# también utilizan condiciones y try/catch normales.

Los ocho procedimientos, scripts SQL, columnas, modelos, lógica CRUD específica, ASPX/designer, CSS y Web.config se conservaron. Durante el cierre de esta revisión no se volvió a modificar código: solo documentación y empaquetado.

Se verificó por SHA256 que el ZIP anterior Entrega_UsuariosTecnicos_Juan.zip sigue intacto y que SQL, ASPX/designer, CSS y Web.config coinciden con el respaldo previo. Respaldo adicional: Respaldo_Antes_Simplificacion_Juan.zip. PaginaBase.cs antiguo quedó fuera de compilación y del paquete nuevo.

## Verificaciones de esta versión

| Verificación | Resultado real |
|---|---|
| Compilación Release mediante Ejecutar-Pruebas.ps1 | Correcta, tres capas, salida 0 |
| ValidacionesTests.exe | 31 pruebas ejecutadas y correctas, sin conexión SQL |
| Auditoría Verificar-Estructura.py | Correcta: referencias, XML, eventos, controles, DataKeys, longitudes y ocho SP coincidentes |
| Iniciar desde Visual Studio después de recargar el proyecto | Correcto: Usuarios.aspx abrió sin error de carga |
| Usuarios: agregar | Correcto; se creó el registro ficticio 1003, PRUEBA Simplificada Juan |
| Usuarios: consultar y seleccionar | Correcto; mostró ID, nombre, correo y teléfono, y cargó el formulario |
| Usuarios: modificar | Correcto; el ID 1003 pasó a PRUEBA Simplificada Editada y apareció confirmación |
| Usuarios: eliminar | No confirmado: control de navegador detenido al intentar pulsar Eliminar |
| Técnicos: cuatro CRUD en versión simplificada | Pendientes de repetición manual; no se completaron en esta revisión |
| Diagrama: seis tablas y cinco FK de la propuesta | Archivos conservados; instalación no ejecutada ni captura definitiva generada |

El navegador estaba en localhost:57676 y la conexión configurada apuntaba a la base independiente. No se consultó ni modificó EvaluacionProgramacion2. La herramienta terminó el control de navegador por no poder verificar la URL con suficiente confianza. No fue un error observado del CRUD; tampoco demuestra que la eliminación funcionó. El registro ficticio UsuarioID 1003 puede seguir presente: comprobar sus datos y eliminar solo ese registro de prueba.

Las pruebas manuales exitosas de los ocho CRUD confirmadas por Juan el 04/12/2026 corresponden a la versión anterior. Se mantienen como antecedente, no como validación de los cambios. Las pruebas SQL transaccionales 03/04 pasaron antes de la simplificación y los SP no fueron modificados; no se repitieron aquí.

## Pendientes acotados

1. Repetir la matriz breve de Pruebas/PLAN_MANUAL.md: eliminación de usuario, CRUD de Técnicos y control de envíos/validaciones en navegador. No se afirma que todos estos casos pasaron.
2. Integrar Login, navegación, modelos/conexión y namespaces con Michelle; verificar las FK reales y regresión de Equipos/Asignaciones.
3. Obtener la captura definitiva del diagrama una vez integrado el esquema. La propuesta no instala módulos de compañeros.

El paquete está preparado para compartir y revisar; la comprobación completa en navegador de la versión simplificada sigue pendiente. No hay errores de compilación o de los 31 casos automatizados registrados. No se alteró seguridad de Windows ni se publicó nada.
