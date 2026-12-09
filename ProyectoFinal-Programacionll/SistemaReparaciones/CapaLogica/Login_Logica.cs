using System;
using System.Data;
using System.Data.SqlClient;
using ProyectoFinal.CapaDatos;

namespace ProyectoFinal.CapaLogica
{
    public class Login_Logica
    {
        private static SqlParameter Clave(string nombre, string valor)
        {
            return DBconn.Texto(nombre, 100, valor ?? "");
        }

        private static void ValidarClaveNueva(string clave)
        {
            if (string.IsNullOrEmpty(clave) || clave.Length < 6)
                throw new ArgumentException("La contraseña debe tener al menos 6 caracteres.");

            if (clave.Length > 100)
                throw new ArgumentException("La contraseña admite hasta 100 caracteres.");
        }

        public CLSUsuariosSistema IniciarSesion(string nombreUsuario, string clave)
        {
            nombreUsuario = Validaciones.Texto(nombreUsuario, "Usuario", 50);
            if (string.IsNullOrEmpty(clave)) throw new ArgumentException("Debe completar: Contraseña.");

            DataTable tabla = DBconn.Consultar("dbo.SP_ValidarLogin",
                DBconn.Texto("@NombreUsuario", 50, nombreUsuario),
                Clave("@Clave", clave));
            if (tabla.Rows.Count == 0) return null;

            DataRow fila = tabla.Rows[0];
            return new CLSUsuariosSistema
            {
                UsuarioSistemaID = Convert.ToInt32(fila["UsuarioSistemaID"]),
                NombreUsuario = Convert.ToString(fila["NombreUsuario"]),
                NombreCompleto = Convert.ToString(fila["NombreCompleto"])
            };
        }

        public int Agregar(CLSUsuariosSistema dato, string clave)
        {
            if (dato == null) throw new ArgumentException("Debe proporcionar los datos del registro.");

            dato.NombreUsuario = Validaciones.Texto(dato.NombreUsuario, "Usuario", 50);
            dato.NombreCompleto = Validaciones.Texto(dato.NombreCompleto, "Nombre completo", 100);

            ValidarClaveNueva(clave);
            return DBconn.Cambiar("dbo.SP_AgregarUsuarioSistema",
                DBconn.Texto("@NombreUsuario", 50, dato.NombreUsuario),
                DBconn.Texto("@NombreCompleto", 100, dato.NombreCompleto),
                Clave("@Clave", clave),
                new SqlParameter("@NuevoID", SqlDbType.Int) { Direction = ParameterDirection.Output });
        }

        public int CambiarClave(int id, string claveActual, string claveNueva)
        {
            Validaciones.Id(id);
            if (string.IsNullOrEmpty(claveActual)) throw new ArgumentException("Debe completar: Contraseña actual.");
            
            ValidarClaveNueva(claveNueva);
            return DBconn.Cambiar("dbo.SP_CambiarClave",
                DBconn.Id("@UsuarioSistemaID", id),
                Clave("@ClaveActual", claveActual),
                Clave("@ClaveNueva", claveNueva));
        }
    }
}