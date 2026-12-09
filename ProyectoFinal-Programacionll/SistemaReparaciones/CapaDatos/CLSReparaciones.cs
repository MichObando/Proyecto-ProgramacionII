using System;

namespace ProyectoFinal.CapaDatos
{
    public class CLSReparaciones
    {
        public int ReparacionID { get; set; }
        public int EquipoID { get; set; }
        public DateTime FechaSolicitud { get; set; }
        public string Estado { get; set; }
    }
}