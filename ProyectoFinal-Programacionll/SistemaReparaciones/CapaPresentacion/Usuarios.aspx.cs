using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;


using System;
using ProyectoFinal.CapaDatos;
using ProyectoFinal.CapaLogica;

namespace CapaPresentacion
{
    public partial class Usuarios : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack == false) // Comprueba que sea la primera vez que se carga la pagina
            {
                CargarUsuarios();
            }
        }

        private void CargarUsuarios()
        {
            Usuarios_Logica logica = new Usuarios_Logica();

            gvUsuarios.DataSource = logica.Consultar();
            gvUsuarios.DataBind(); // Conecta el gridview con los datos de los usuarios
        }

        protected void gvUsuarios_SelectedIndexChanged(object sender, EventArgs e)
        {
            int id = int.Parse(gvUsuarios.SelectedDataKey.Value.ToString()); // Obtiene el ID de la casilla seleccionada

            Usuarios_Logica logica = new Usuarios_Logica();

            System.Data.DataTable datos = logica.Consultar(id); // Usa el metodo de consultar para obtener los datos del usuario

            // Muestra los datos del usuario consultado, por medio de la informacion de las columnas que corresponden a su fila
            txtNombre.Text = datos.Rows[0]["Nombre"].ToString();
            txtCorreo.Text = datos.Rows[0]["CorreoElectronico"].ToString();
            txtTelefono.Text = datos.Rows[0]["Telefono"].ToString();

            hfUsuarioID.Value = id.ToString(); // Guarda el ID en un Hidden Field para que se pueda identificar el usuario a modificar

            lblMensaje.Text = "Usuario seleccionado.";
        }

        protected void btnAgregar_Click(object sender, EventArgs e)
        {
            // Registrar un nuevo usuario
            try // Intenta guardar el usuario
            {
                CLSUsuarios usuario = new CLSUsuarios();

                usuario.Nombre = txtNombre.Text;
                usuario.CorreoElectronico = txtCorreo.Text;
                usuario.Telefono = txtTelefono.Text;

                Usuarios_Logica logica = new Usuarios_Logica();

                logica.Agregar(usuario);

                lblMensaje.Text = "Usuario registrado correctamente.";

                LimpiarCampos();
                CargarUsuarios(); // Refresca el GridView para mostrar la informacion nueva
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnModificar_Click(object sender, EventArgs e)
        {
            try // Intenta modificar el usuario
            {
                if (hfUsuarioID.Value == "0") // Comprueba que se haya seleccionado un usuario
                {
                    lblMensaje.Text = "Primero debe seleccionar un usuario.";
                }
                else
                {

                    CLSUsuarios usuario = new CLSUsuarios();

                    usuario.UsuarioID = int.Parse(hfUsuarioID.Value);
                    usuario.Nombre = txtNombre.Text;
                    usuario.CorreoElectronico = txtCorreo.Text;
                    usuario.Telefono = txtTelefono.Text;

                    Usuarios_Logica logica = new Usuarios_Logica();

                    logica.Modificar(usuario);

                    lblMensaje.Text = "Usuario modificado correctamente.";

                    LimpiarCampos();
                    CargarUsuarios(); // Refresca el GridView para mostrar la informacion nueva
                }
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            try // Intenta eliminar usuario
            {
                if (hfUsuarioID.Value == "0") // Comprueba que se haya seleccionado un usuario
                {
                    lblMensaje.Text = "Primero debe seleccionar un usuario.";
                }
                else
                {
                    Usuarios_Logica logica = new Usuarios_Logica();

                    logica.Eliminar(int.Parse(hfUsuarioID.Value));

                    lblMensaje.Text = "Usuario eliminado correctamente.";

                    LimpiarCampos();
                    CargarUsuarios(); // Refresca el GridView para mostrar la informacion nueva
                }
            }
            catch (Exception ex) // Captura errores y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnLimpiar_Click(object sender, EventArgs e)
        {
            LimpiarCampos();
            lblMensaje.Text = "";
        }

        private void LimpiarCampos()
        {
            // Vacia los textboxes
            txtNombre.Text = "";
            txtCorreo.Text = "";
            txtTelefono.Text = "";

            // Reestablece el ID y el indicador de seleccion en el Grid View
            hfUsuarioID.Value = "0";
            gvUsuarios.SelectedIndex = -1;
        }

    }
}
