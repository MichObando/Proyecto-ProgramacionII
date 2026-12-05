using System;
using ProyectoFinal.CapaDatos;
using ProyectoFinal.CapaLogica;

// Sin paquetes externos. Pruebas ejecutables sin una base de datos.
public static class ValidacionesTests
{
    private static int cantidad;
    private static void Bien(bool condicion, string caso)
    {
        if (!condicion) throw new Exception("FALLO: " + caso);
        cantidad++;
        Console.WriteLine("OK: " + caso);
    }
    public static int Main()
    {
        try
        {
            var usuarios = new Usuarios_Logica();
            var tecnicos = new Tecnicos_Logica();
            var usuario = new CLSUsuarios { Nombre = "  Juan  ", CorreoElectronico = "  juan@example.invalid  ", Telefono = "  0000-0000  " };
            usuarios.Validar(usuario);
            Bien(usuario.Nombre == "Juan" && usuario.CorreoElectronico == "juan@example.invalid" && usuario.Telefono == "0000-0000", "normalizacion y ceros iniciales");

            {
                bool rechazo = false;
                try { usuarios.Validar(null); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "usuario nulo");
            }

            {
                bool rechazo = false;
                try { tecnicos.Validar(null); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "tecnico nulo");
            }

            {
                bool rechazo = false;
                try { Validaciones.Texto(null, "Nombre", 100); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "texto nulo");
            }

            {
                bool rechazo = false;
                try { Validaciones.Texto("   ", "Nombre", 100); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "solo espacios");
            }

            {
                bool rechazo = false;
                try { Validaciones.Texto("\t\r\n", "Nombre", 100); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "solo caracteres blancos");
            }
            foreach (int limite in new int[] { 25, 100, 254 })
            {
                Bien(Validaciones.Texto(new string('a', limite), "Campo", limite).Length == limite, "limite " + limite);

                {
                    bool rechazo = false;
                    try { Validaciones.Texto(new string('a', limite + 1), "Campo", limite); }
                    catch (ArgumentException) { rechazo = true; }
                    Bien(rechazo, "exceso " + limite);
                }
            }
            foreach (string correo in new string[] { "", "a", "a@", "@ejemplo.com", "a@localhost", "Nombre <a@ejemplo.com>", "a@ejemplo.com,b@ejemplo.com", "a b@ejemplo.com" })

                {
                    bool rechazo = false;
                    try { Validaciones.Correo(correo); }
                    catch (ArgumentException) { rechazo = true; }
                    Bien(rechazo, "correo invalido " + correo);
                }
            Bien(Validaciones.Correo("juan+prueba@example.invalid") == "juan+prueba@example.invalid", "correo valido");

            {
                bool rechazo = false;
                try { usuarios.Consultar(0); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "consulta ID cero");
            }

            {
                bool rechazo = false;
                try { tecnicos.Consultar(-1); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "consulta ID negativo");
            }

            {
                bool rechazo = false;
                try { usuarios.Eliminar(0); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "eliminar usuario sin seleccion");
            }

            {
                bool rechazo = false;
                try { tecnicos.Eliminar(-1); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "eliminar tecnico ID negativo");
            }

            {
                bool rechazo = false;
                try { usuarios.Modificar(usuario); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "modificar usuario ID cero");
            }
            var tecnico = new CLSTecnicos { Nombre = " Ejemplo ", Especialidad = " Redes " };
            tecnicos.Validar(tecnico);
            Bien(tecnico.Nombre == "Ejemplo" && tecnico.Especialidad == "Redes", "normalizacion tecnico");

            {
                bool rechazo = false;
                try { tecnicos.Modificar(tecnico); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "modificar tecnico sin ID");
            }
            tecnico.Especialidad = " ";

            {
                bool rechazo = false;
                try { tecnicos.Agregar(tecnico); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "especialidad obligatoria antes de SQL");
            }
            usuario.CorreoElectronico = "invalido";

            {
                bool rechazo = false;
                try { usuarios.Agregar(usuario); }
                catch (ArgumentException) { rechazo = true; }
                Bien(rechazo, "validacion antes de abrir conexion");
            }
            try { usuarios.Consultar(); throw new Exception("Se esperaba configuracion pendiente"); }
            catch (OperacionException ex) { Bien(ex.Message.Contains("Configure la conexión"), "conexion ausente produce error comprensible"); }
            Console.WriteLine("TOTAL: " + cantidad + " pruebas correctas.");
            return 0;
        }
        catch (Exception ex) { Console.Error.WriteLine(ex); return 1; }
    }
}
