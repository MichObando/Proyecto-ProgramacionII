using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using ProyectoFinal.CapaDatos;
using ProyectoFinal.CapaLogica;

namespace CapaPresentacion
{
    public partial class Login : System.Web.UI.Page
    {
        protected void btnIngresar_Click(object sender, EventArgs e)
        {
            if (Page.IsValid == false) { // Valida que los espacios obligatorios esten llenos
                return;
            }

            Login_Logica logica = new Login_Logica(); // Instancia para acceder a las funciones de clase

            CLSUsuariosSistema usuario = logica.IniciarSesion(txtUsuario.Text, txtClave.Text); // IniciarSesion retorna una instancia de CLSUsuariosSistema

            if (usuario == null) // Si no se encuentra un usuario con esas credenciales
            {
                lblMensaje.Text = "Usuario o contraseña incorrectos.";
            }
            else
            {
                // Funcionalidades de ASP.NET
                Session["UsuarioSistema"] = usuario; // Guarda los datos del usuario temporalmente
                Response.Redirect("Inicio.aspx"); // Redirige a la siguiente pagina
            }
        }
    }
}
