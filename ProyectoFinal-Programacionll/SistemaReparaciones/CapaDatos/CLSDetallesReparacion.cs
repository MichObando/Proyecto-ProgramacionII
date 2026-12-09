using System;

namespace ProyectoFinal.CapaDatos
{
    public class CLSDetallesReparacion
    {
        public int DetalleID { get; set; }
        public int ReparacionID { get; set; }
        public string Descripcion { get; set; }
        public DateTime FechaInicio { get; set; }
        // Null mientras el trabajo sigue en proceso.
        public DateTime? FechaFin { get; set; }

        public bool Terminado
        {
            get { return FechaFin.HasValue; }
        }
    }
}