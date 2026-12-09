using System;
using System.Data;
using System.Data.SqlClient;
using ProyectoFinal.CapaDatos;

namespace ProyectoFinal.CapaLogica
{
    public class Usuarios_Logica
    {
        public void Validar(CLSUsuarios dato)
        {
            if (dato == null) throw new ArgumentException("Debe proporcionar los datos del registro.");
            dato.Nombre = Validaciones.Texto(dato.Nombre, "Nombre", 100);
            dato.CorreoElectronico = Validaciones.Correo(dato.CorreoElectronico);
            dato.Telefono = Validaciones.Texto(dato.Telefono, "Telefono", 25);
        }

        public int Agregar(CLSUsuarios dato)
        {
            Validar(dato);
            return DBconn.Cambiar("dbo.SP_AgregarUsuario",
                DBconn.Texto("@Nombre", 100, dato.Nombre),
                DBconn.Texto("@CorreoElectronico", 254, dato.CorreoElectronico),
                DBconn.Texto("@Telefono", 25, dato.Telefono),
                new SqlParameter("@NuevoID", SqlDbType.Int) { Direction = ParameterDirection.Output });
        }

        public DataTable Consultar(int? id = null)
        {
            if (id.HasValue) Validaciones.Id(id.Value);
            return DBconn.Consultar("dbo.SP_ConsultarUsuarios", DBconn.Id("@UsuarioID", id));
        }

        public int Modificar(CLSUsuarios dato)
        {
            Validar(dato);
            Validaciones.Id(dato.UsuarioID);
            
            return DBconn.Cambiar("dbo.SP_ModificarUsuario", DBconn.Id("@UsuarioID", dato.UsuarioID),
                DBconn.Texto("@Nombre", 100, dato.Nombre),
                DBconn.Texto("@CorreoElectronico", 254, dato.CorreoElectronico),
                DBconn.Texto("@Telefono", 25, dato.Telefono));
        }

        public int Eliminar(int id)
        {
            Validaciones.Id(id);
            return DBconn.Cambiar("dbo.SP_EliminarUsuario", DBconn.Id("@UsuarioID", id));
        }
    }
}