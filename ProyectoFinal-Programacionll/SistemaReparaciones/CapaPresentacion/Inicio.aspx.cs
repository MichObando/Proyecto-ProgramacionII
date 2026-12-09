using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using ProyectoFinal.CapaDatos;

namespace CapaPresentacion
{
    public partial class Inicio : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Para evitar que el usuario pueda acceder a inicio sin pasar por el login
            if (Session["UsuarioSistema"] == null)
            {
                Response.Redirect("Login.aspx"); // Se redirige al login si el usuario no tiene los credenciales
            }
            else
            {
                CLSUsuariosSistema usuario;
                usuario = (CLSUsuariosSistema)Session["UsuarioSistema"]; // Recupera el objeto usuario (de la clase CLSUsuariosSistem) del login
                lblBienvenida.Text = usuario.NombreCompleto; // Muestra la propiedad de nombre completo del usuario
            }
        }

        protected void btnCerrarSesion_Click(object sender, EventArgs e)
        {
            // Se limpian los datos guardados de la sesion y se redirige al login
            Session.Clear();
            Response.Redirect("Login.aspx");
        }
    }
}
