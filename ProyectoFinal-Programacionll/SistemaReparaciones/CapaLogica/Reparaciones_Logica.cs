using System;
using System.Data;
using System.Data.SqlClient;
using ProyectoFinal.CapaDatos;

namespace ProyectoFinal.CapaLogica
{
    public class Reparaciones_Logica
    {
        private static readonly DateTime FechaMinima = new DateTime(2000, 1, 1);
        public static readonly string[] Estados = { "Pendiente", "En revisión", "En reparación", "Terminada", "Entregada" };

        private static SqlParameter Fecha(string nombre, DateTime valor)
        {
            return new SqlParameter(nombre, SqlDbType.Date) { Value = valor.Date };
        }

        public void Validar(CLSReparaciones dato)
        {
            if (dato == null) throw new ArgumentException("Debe proporcionar los datos del registro.");
            if (dato.EquipoID <= 0) throw new ArgumentException("Seleccione el equipo a reparar.");
            if (dato.FechaSolicitud < FechaMinima) throw new ArgumentException("Ingrese una fecha de solicitud válida.");
            if (dato.FechaSolicitud.Date > DateTime.Today) throw new ArgumentException("La fecha de solicitud no puede ser futura.");
            
            dato.Estado = Validaciones.Texto(dato.Estado, "Estado", 30);
            if (Array.IndexOf(Estados, dato.Estado) < 0) throw new ArgumentException("Seleccione un estado válido.");
        }

        public int Agregar(CLSReparaciones dato)
        {
            Validar(dato);
            return DBconn.Cambiar("dbo.SP_AgregarReparacion",
                DBconn.Id("@EquipoID", dato.EquipoID),
                Fecha("@FechaSolicitud", dato.FechaSolicitud),
                DBconn.Texto("@Estado", 30, dato.Estado),
                new SqlParameter("@NuevoID", SqlDbType.Int) { Direction = ParameterDirection.Output });
        }

        public DataTable Consultar(int? id = null, int? equipoID = null)
        {
            if (id.HasValue) Validaciones.Id(id.Value);
            if (equipoID.HasValue) Validaciones.Id(equipoID.Value);

            return DBconn.Consultar("dbo.SP_ConsultarReparaciones",
                DBconn.Id("@ReparacionID", id),
                DBconn.Id("@EquipoID", equipoID));
        }

        public int Modificar(CLSReparaciones dato)
        {
            Validar(dato);
            Validaciones.Id(dato.ReparacionID);
            return DBconn.Cambiar("dbo.SP_ModificarReparacion",
                DBconn.Id("@ReparacionID", dato.ReparacionID),
                DBconn.Id("@EquipoID", dato.EquipoID),
                Fecha("@FechaSolicitud", dato.FechaSolicitud),
                DBconn.Texto("@Estado", 30, dato.Estado));
        }

        public int Eliminar(int id)
        {
            Validaciones.Id(id);
            return DBconn.Cambiar("dbo.SP_EliminarReparacion", DBconn.Id("@ReparacionID", id));
        }

        public DataTable ListarEquipos()
        {
            return DBconn.Consultar("dbo.SP_ListarEquiposParaReparacion");
        }
    }
}