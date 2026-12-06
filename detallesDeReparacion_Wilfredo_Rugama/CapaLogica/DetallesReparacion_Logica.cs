using System;
using System.Data;
using System.Data.SqlClient;
using ProyectoFinal.CapaDatos;

namespace ProyectoFinal.CapaLogica
{
    // Misma forma que Tecnicos_Logica / Usuarios_Logica: valida y llama solo procedimientos almacenados.
    public class DetallesReparacion_Logica
    {
        private static readonly DateTime FechaMinima = new DateTime(2000, 1, 1);

        private static SqlParameter Fecha(string nombre, DateTime? valor)
        {
            return new SqlParameter(nombre, SqlDbType.Date) { Value = valor.HasValue ? (object)valor.Value.Date : DBNull.Value };
        }

        public void Validar(CLSDetallesReparacion dato)
        {
            if (dato == null) throw new ArgumentException("Debe proporcionar los datos del registro.");
            if (dato.ReparacionID <= 0) throw new ArgumentException("Seleccione la reparación a la que pertenece el detalle.");
            dato.Descripcion = Validaciones.Texto(dato.Descripcion, "Descripción", 200);

            if (dato.FechaInicio < FechaMinima) throw new ArgumentException("Ingrese una fecha de inicio válida.");
            if (dato.FechaInicio.Date > DateTime.Today) throw new ArgumentException("La fecha de inicio no puede ser futura.");
            if (dato.FechaFin.HasValue)
            {
                if (dato.FechaFin.Value.Date < dato.FechaInicio.Date)
                    throw new ArgumentException("La fecha de fin no puede ser anterior a la fecha de inicio.");
                if (dato.FechaFin.Value.Date > DateTime.Today)
                    throw new ArgumentException("La fecha de fin no puede ser futura. Déjela vacía si el trabajo sigue en proceso.");
            }
        }

        public int Agregar(CLSDetallesReparacion dato)
        {
            Validar(dato);
            return DBconn.Cambiar("dbo.SP_AgregarDetalle",
                DBconn.Id("@ReparacionID", dato.ReparacionID),
                DBconn.Texto("@Descripcion", 200, dato.Descripcion),
                Fecha("@FechaInicio", dato.FechaInicio),
                Fecha("@FechaFin", dato.FechaFin),
                new SqlParameter("@NuevoID", SqlDbType.Int) { Direction = ParameterDirection.Output });
        }

        // Sin parametros: todos. Con id: uno. Con reparacionID: solo los de esa reparacion.
        public DataTable Consultar(int? id = null, int? reparacionID = null)
        {
            if (id.HasValue) Validaciones.Id(id.Value);
            if (reparacionID.HasValue) Validaciones.Id(reparacionID.Value);
            return DBconn.Consultar("dbo.SP_ConsultarDetalles",
                DBconn.Id("@DetalleID", id),
                DBconn.Id("@ReparacionID", reparacionID));
        }

        public int Modificar(CLSDetallesReparacion dato)
        {
            Validar(dato);
            Validaciones.Id(dato.DetalleID);
            return DBconn.Cambiar("dbo.SP_ModificarDetalle",
                DBconn.Id("@DetalleID", dato.DetalleID),
                DBconn.Id("@ReparacionID", dato.ReparacionID),
                DBconn.Texto("@Descripcion", 200, dato.Descripcion),
                Fecha("@FechaInicio", dato.FechaInicio),
                Fecha("@FechaFin", dato.FechaFin));
        }

        public int Eliminar(int id)
        {
            Validaciones.Id(id);
            return DBconn.Cambiar("dbo.SP_EliminarDetalle", DBconn.Id("@DetalleID", id));
        }

        public DataTable ListarReparaciones()
        {
            return DBconn.Consultar("dbo.SP_ListarReparacionesParaDetalle");
        }
    }
}
