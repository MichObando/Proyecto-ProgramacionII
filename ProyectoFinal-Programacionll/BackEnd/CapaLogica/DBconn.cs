using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace ProyectoFinal.CapaLogica
{
    public sealed class OperacionException : Exception
    {
        public OperacionException(string mensaje, Exception causa) : base(mensaje, causa) { }
    }

    // Único punto de conexión, todas las llamadas se limitan a procedimientos almacenados.
    internal static class DBconn
    {
        internal static SqlParameter Texto(string nombre, int longitud, string valor)
        {
            return new SqlParameter(nombre, SqlDbType.NVarChar, longitud) { Value = valor };
        }

        internal static SqlParameter Id(string nombre, int? valor)
        {
            return new SqlParameter(nombre, SqlDbType.Int) { Value = (object)valor ?? DBNull.Value };
        }

        private static string LeerConexion()
        {
            var config = ConfigurationManager.ConnectionStrings["Reparaciones"];
            if (config == null || string.IsNullOrWhiteSpace(config.ConnectionString) || config.ConnectionString.Contains("CONFIGURAR_"))
                
                throw new OperacionException("Configure la conexión Reparaciones en Web.config antes de utilizar los módulos.", null);
            return config.ConnectionString;
        }

        private static OperacionException TraducirError(SqlException ex)
        {
            if (ex.Number >= 50000) return new OperacionException(ex.Message, ex);
            string mensaje;
            switch (ex.Number)
            {
                case 547: mensaje = "No se puede completar la operación porque existen registros relacionados o una restricción de datos."; break;
                case 2601: case 2627: mensaje = "Ya existe un registro con esos datos únicos."; break;
                case 2812: case 201: case 8144: mensaje = "La configuración de procedimientos almacenados no coincide. Revise los scripts con el responsable de la base de datos."; break;
                case -2: case -1: case 2: case 53: case 4060: case 18456: mensaje = "No fue posible conectar o completar la consulta con la base de datos. Revise el servidor y los permisos."; break;
                default: mensaje = "SQL Server no pudo completar la operación. Consulte al responsable del sistema."; break;
            }
            return new OperacionException(mensaje, ex);
        }

        internal static DataTable Consultar(string procedimiento, params SqlParameter[] parametros)
        {
            try
            {
                using (var conexion = new SqlConnection(LeerConexion()))
                using (var comando = new SqlCommand(procedimiento, conexion))
                {
                    comando.CommandType = CommandType.StoredProcedure;
                    comando.Parameters.AddRange(parametros);
                    conexion.Open();

                    DataTable tabla = new DataTable();
                    using (var lector = comando.ExecuteReader())
                    {
                        tabla.Load(lector);
                    }
                    return tabla;
                }
            }
            catch (SqlException ex) { throw TraducirError(ex); }
        }

        internal static int Cambiar(string procedimiento, params SqlParameter[] parametros)
        {
            try
            {
                using (var conexion = new SqlConnection(LeerConexion()))
                using (var comando = new SqlCommand(procedimiento, conexion))
                {
                    comando.CommandType = CommandType.StoredProcedure;
                    comando.Parameters.AddRange(parametros);

                    SqlParameter retorno = comando.Parameters.Add("@Resultado", SqlDbType.Int);
                    retorno.Direction = ParameterDirection.ReturnValue;
                    conexion.Open();

                    // Con NOCOUNT se lee RETURN, no el resultado de ExecuteNonQuery.
                    comando.ExecuteNonQuery();
                    int resultado = Convert.ToInt32(retorno.Value);
                    if (resultado != 0 && resultado != 1)
                        
                        throw new OperacionException("El procedimiento devolvió un resultado inesperado.", null);
                    return resultado;
                }
            }
            catch (SqlException ex) { throw TraducirError(ex); }
        }
    }
}