// COPIA SIN CAMBIOS del archivo de Juan (ProyectoFinal_UsuariosTecnicos_Juan/CapaLogica/Validaciones.cs).
// Se incluye solo para que este modulo compile por separado.
// Al unir los modulos NO se copia: se usa el de Juan.
using System;
using System.Net.Mail;

namespace ProyectoFinal.CapaLogica
{
    public static class Validaciones
    {
        public static string Texto(string valor, string campo, int longitud)
        {
            valor = (valor ?? "").Trim();
            if (valor.Length == 0) throw new ArgumentException("Debe completar: " + campo + ".");
            if (valor.Length > longitud) throw new ArgumentException(campo + " admite hasta " + longitud + " caracteres.");
            return valor;
        }
        public static string Correo(string valor)
        {
            valor = Texto(valor, "Correo electrónico", 254);
            try
            {
                var correo = new MailAddress(valor);
                if (correo.Address != valor || !correo.Host.Contains(".")) throw new FormatException();
            }
            catch (FormatException) { throw new ArgumentException("Ingrese un correo electrónico válido, por ejemplo nombre@ejemplo.com."); }
            return valor;
        }
        public static void Id(int id)
        {
            if (id <= 0) throw new ArgumentException("Seleccione un registro con un ID válido.");
        }
    }
}
