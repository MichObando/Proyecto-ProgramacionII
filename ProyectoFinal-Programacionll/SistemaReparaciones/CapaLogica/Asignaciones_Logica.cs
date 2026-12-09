using System;
using System.Data;
using System.Data.SqlClient;
using ProyectoFinal.CapaDatos;

namespace ProyectoFinal.CapaLogica
{
    public class Asignaciones_Logica
    {
        private static readonly DateTime FechaMinima = new DateTime(2000, 1, 1);

        private static SqlParameter Fecha(string nombre, DateTime valor)
        {
            return new SqlParameter(nombre, SqlDbType.Date) { Value = valor.Date };
        }

        public void Validar(CLSAsignaciones dato)
        {
            if (dato == null) throw new ArgumentException("Debe proporcionar los datos del registro.");
            if (dato.ReparacionID <= 0) throw new ArgumentException("Seleccione la reparación.");
            if (dato.TecnicoID <= 0) throw new ArgumentException("Seleccione el técnico.");
            if (dato.FechaAsignacion < FechaMinima) throw new ArgumentException("Ingrese una fecha de asignación válida.");
            if (dato.FechaAsignacion.Date > DateTime.Today) throw new ArgumentException("La fecha de asignación no puede ser futura.");
        }

        public int Agregar(CLSAsignaciones dato)
        {
            Validar(dato);
            return DBconn.Cambiar("dbo.SP_AgregarAsignacion",
                DBconn.Id("@ReparacionID", dato.ReparacionID),
                DBconn.Id("@TecnicoID", dato.TecnicoID),
                Fecha("@FechaAsignacion", dato.FechaAsignacion),
                new SqlParameter("@NuevoID", SqlDbType.Int) { Direction = ParameterDirection.Output });
        }

        public DataTable Consultar(int? id = null, int? reparacionID = null, int? tecnicoID = null)
        {
            if (id.HasValue) Validaciones.Id(id.Value);
            if (reparacionID.HasValue) Validaciones.Id(reparacionID.Value);
            if (tecnicoID.HasValue) Validaciones.Id(tecnicoID.Value);

            return DBconn.Consultar("dbo.SP_ConsultarAsignaciones",
                DBconn.Id("@AsignacionID", id),
                DBconn.Id("@ReparacionID", reparacionID),
                DBconn.Id("@TecnicoID", tecnicoID));
        }

        public int Modificar(CLSAsignaciones dato)
        {
            Validar(dato);
            Validaciones.Id(dato.AsignacionID);

            return DBconn.Cambiar("dbo.SP_ModificarAsignacion",
                DBconn.Id("@AsignacionID", dato.AsignacionID),
                DBconn.Id("@ReparacionID", dato.ReparacionID),
                DBconn.Id("@TecnicoID", dato.TecnicoID),
                Fecha("@FechaAsignacion", dato.FechaAsignacion));
        }

        public int Eliminar(int id)
        {
            Validaciones.Id(id);
            return DBconn.Cambiar("dbo.SP_EliminarAsignacion", DBconn.Id("@AsignacionID", id));
        }

        public DataTable ListarReparaciones()
        {
            return DBconn.Consultar("dbo.SP_ListarReparacionesParaAsignacion");
        }

        public DataTable ListarTecnicos()
        {
            return DBconn.Consultar("dbo.SP_ListarTecnicosParaAsignacion");
        }
    }
}