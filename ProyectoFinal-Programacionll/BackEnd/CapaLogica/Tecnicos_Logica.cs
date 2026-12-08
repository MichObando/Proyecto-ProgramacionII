using System;
using System.Data;
using System.Data.SqlClient;
using ProyectoFinal.CapaDatos;

namespace ProyectoFinal.CapaLogica
{
    public class Tecnicos_Logica
    {
        public void Validar(CLSTecnicos dato)
        {
            if (dato == null) throw new ArgumentException("Debe proporcionar los datos del registro.");
            dato.Nombre = Validaciones.Texto(dato.Nombre, "Nombre", 100);
            dato.Especialidad = Validaciones.Texto(dato.Especialidad, "Especialidad", 100);
        }

        public int Agregar(CLSTecnicos dato)
        {
            Validar(dato);
            return DBconn.Cambiar("dbo.SP_AgregarTecnico",
                DBconn.Texto("@Nombre", 100, dato.Nombre),
                DBconn.Texto("@Especialidad", 100, dato.Especialidad),
                new SqlParameter("@NuevoID", SqlDbType.Int) { Direction = ParameterDirection.Output });
        }

        public DataTable Consultar(int? id = null)
        {
            if (id.HasValue) Validaciones.Id(id.Value);
            return DBconn.Consultar("dbo.SP_ConsultarTecnicos", DBconn.Id("@TecnicoID", id));
        }

        public int Modificar(CLSTecnicos dato)
        {
            Validar(dato);
            Validaciones.Id(dato.TecnicoID);

            return DBconn.Cambiar("dbo.SP_ModificarTecnico", DBconn.Id("@TecnicoID", dato.TecnicoID),
                DBconn.Texto("@Nombre", 100, dato.Nombre),
                DBconn.Texto("@Especialidad", 100, dato.Especialidad));
        }

        public int Eliminar(int id)
        {
            Validaciones.Id(id);
            return DBconn.Cambiar("dbo.SP_EliminarTecnico", DBconn.Id("@TecnicoID", id));
        }
    }
}