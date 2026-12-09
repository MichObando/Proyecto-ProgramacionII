using System;
using System.Data;
using System.Data.SqlClient;
using ProyectoFinal.CapaDatos;

namespace ProyectoFinal.CapaLogica
{
    public class Equipos_Logica
    {
        public void Validar(CLSEquipos dato)
        {
            if (dato == null) throw new ArgumentException("Debe proporcionar los datos del registro.");
            dato.TipoEquipo = Validaciones.Texto(dato.TipoEquipo, "Tipo de equipo", 50);

            dato.Modelo = Validaciones.Texto(dato.Modelo, "Modelo", 50);
            if (dato.UsuarioID <= 0) throw new ArgumentException("Seleccione el usuario dueño del equipo.");
        }

        public int Agregar(CLSEquipos dato)
        {
            Validar(dato);
            return DBconn.Cambiar("dbo.SP_AgregarEquipo",
                DBconn.Texto("@TipoEquipo", 50, dato.TipoEquipo),
                DBconn.Texto("@Modelo", 50, dato.Modelo),
                DBconn.Id("@UsuarioID", dato.UsuarioID),
                new SqlParameter("@NuevoID", SqlDbType.Int) { Direction = ParameterDirection.Output });
        }

        public DataTable Consultar(int? id = null, int? usuarioID = null)
        {
            if (id.HasValue) Validaciones.Id(id.Value);
            if (usuarioID.HasValue) Validaciones.Id(usuarioID.Value);
            return DBconn.Consultar("dbo.SP_ConsultarEquipos",
                DBconn.Id("@EquipoID", id),
                DBconn.Id("@UsuarioID", usuarioID));
        }

        public int Modificar(CLSEquipos dato)
        {
            Validar(dato);
            Validaciones.Id(dato.EquipoID);
            return DBconn.Cambiar("dbo.SP_ModificarEquipo",
                DBconn.Id("@EquipoID", dato.EquipoID),
                DBconn.Texto("@TipoEquipo", 50, dato.TipoEquipo),
                DBconn.Texto("@Modelo", 50, dato.Modelo),
                DBconn.Id("@UsuarioID", dato.UsuarioID));
        }

        public int Eliminar(int id)
        {
            Validaciones.Id(id);
            return DBconn.Cambiar("dbo.SP_EliminarEquipo", DBconn.Id("@EquipoID", id));
        }

        public DataTable ListarUsuarios()
        {
            return DBconn.Consultar("dbo.SP_ListarUsuariosParaEquipo");
        }
    }
}