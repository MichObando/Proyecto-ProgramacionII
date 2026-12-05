# Usuarios y Técnicos — versión simplificada

Proyecto independiente de Juan para Programación II. C# 5, ASP.NET Web Forms, .NET Framework 4.8, SQL Server, ADO.NET, HTML y CSS. No requiere paquetes externos.

## Estado y archivos

Se conservan tres capas, dos mantenimientos y ocho procedimientos almacenados. La versión simplificada compiló y pasó 31 pruebas automatizadas sin base de datos, además de la auditoría estática. En navegador se comprobó Usuarios: apertura, agregar, consultar/seleccionar y modificar. La herramienta de control se detuvo por no poder verificar la URL al intentar Eliminar; esa operación y los cuatro CRUD de Técnicos deben repetirse manualmente en esta versión. Ver INFORME_PRUEBAS.md y Pruebas/PLAN_MANUAL.md.

Las ocho operaciones manuales satisfactorias del 04/12/2026 confirmadas por Juan corresponden a la versión anterior. No se consideran evidencia automática de la versión modificada.

- CapaDatos: CLSUsuarios.cs y CLSTecnicos.cs, con propiedades.
- CapaLogica: Usuarios_Logica.cs, Tecnicos_Logica.cs, Validaciones.cs y DBconn.cs.
- CapaPresentacion: Usuarios.aspx y Tecnicos.aspx, sus .aspx.cs/.designer.cs, Content/modulos-juan.css y Web.config.
- SQL/00–04: instalación local y pruebas. SQL/05–06: verificación de integración y diagrama. SQL/07: propuesta protegida de seis tablas, sin instalar.
- DIAGRAMA_SEIS_TABLAS_PROVISIONAL.png y DIAGRAMA_E_INTEGRACION.md: referencia provisional y pasos para obtener el definitivo en SSMS.

## Abrir y ejecutar

1. Extraer el ZIP completo. Abrir ProyectoFinal_UsuariosTecnicos_Juan.sln en Visual Studio con Desarrollo de ASP.NET y web y .NET Framework 4.8.
2. Establecer CapaPresentacion como proyecto de inicio. Compilar e iniciar con IIS Express.
3. La conexión Reparaciones se lee únicamente de CapaPresentacion/Web.config. La configuración local conserva JUAN1\SQLEXPRESS, ProyectoFinal_UsuariosTecnicos_Juan e Integrated Security=True. No contiene contraseña. La identidad de Windows que ejecuta la aplicación debe tener acceso a esa base.
4. En el equipo de Juan ya están instaladas las dos tablas y ocho SP. No repetir 00/02 sobre esa instalación. Nunca usar EvaluacionProgramacion2.
5. En otro equipo, acordar servidor/base y cambiar los valores Data Source/Initial Catalog de esa conexión. No hay servidor fijo en las clases C#. Revisar también los guardas explícitos de los scripts SQL antes de instalarlos en una base nueva autorizada: actualmente protegen el destino de Juan.
6. Abrir Usuarios.aspx y Tecnicos.aspx. Completar la matriz manual de la versión simplificada antes de presentarla como totalmente validada.

## Simplificación conservadora

DBconn tiene métodos normales Consultar y Cambiar, con SqlConnection, SqlCommand, parámetros, using y try/catch. Se eliminó Ejecutar<T> con Func y lambdas. El valor de escritura sigue leyéndose de RETURN porque los SP usan NOCOUNT.

Cada página hereda solo de System.Web.UI.Page, como requiere Web Forms. Sus eventos contienen las llamadas directas a la lógica y try/catch; ya no utilizan PaginaBase, Action ni callbacks. El antiguo PaginaBase.cs permanece en la carpeta local como antecedente, fuera de compilación; no se incluye ni debe copiarse al grupo. Está conservado también en el respaldo.

Se mantienen ViewState, Session, validación de eventos/MAC, HtmlEncode y un código de un solo uso por formulario. El control usa un arreglo string[64], condiciones y ciclos, sin HashSet ni métodos genéricos. Se conserva porque evita repetir escrituras y permite varias pestañas. Después de guardar se redirige a GET. No se agregó Login: debe aplicarse el Login del grupo; el token no lo sustituye.

No se cambiaron tablas, procedimientos, columnas, controles ASPX, CSS ni conexión durante la simplificación. Python y PowerShell son herramientas opcionales de prueba, no dependencias de la aplicación. La configuración debug=true se mantiene para desarrollo; revisar antes de publicar.

## Integrar con Michelle

Copiar/adaptar los archivos indicados en PASOS_PARA_TERMINAR.txt, respetando sus namespaces y clases existentes. No reemplazar la solución, Web.config, DBconn ni modelos compartidos sin comparar primero. Referencias: Lógica → Datos; Presentación → Lógica y Datos. El CSS está limitado a .juan-modulos.

Confirmar framework, contratos SQL, Login, navegación/MasterPage, Equipos.UsuarioID → Usuarios.UsuarioID y Asignaciones.TecnicoID → Tecnicos.TecnicoID. Probar eliminaciones con hijos y regresión conjunta. El repositorio grupal no fue inspeccionado: no se afirma compatibilidad ya comprobada. No se publicó nada en GitHub.
