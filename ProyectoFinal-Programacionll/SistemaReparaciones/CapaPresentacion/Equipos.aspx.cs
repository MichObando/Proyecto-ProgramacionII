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
    public partial class Equipos : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack == false) // Comprueba que sea la primera vez que se carga la pagina
            {
                CargarUsuarios();
                CargarEquipos();
            }
        }

        private void CargarEquipos()
        {
            Equipos_Logica logica = new Equipos_Logica();

            gvEquipos.DataSource = logica.Consultar();
            gvEquipos.DataBind(); // Conecta el gridview con los datos de los equipos
        }

        private void CargarUsuarios()
        {
            Equipos_Logica logica = new Equipos_Logica();

            ddlUsuario.DataSource = logica.ListarUsuarios(); // Consulta los datos de los usuarios

            ddlUsuario.DataTextField = "Texto"; // El texto mostrado en el DropDown List (incluye el ID y Nombre de usuario)
            ddlUsuario.DataValueField = "UsuarioID"; // Valores de ID de cada opcion

            ddlUsuario.DataBind(); // Conecta el DropDown List con los datos de los usuarios

            // Agrega una opcion default en el DropDown List con el texto mostrado y el ID de 0
            ddlUsuario.Items.Insert(0, new System.Web.UI.WebControls.ListItem("Seleccione un usuario...", "0"));
        }

        protected void gvEquipos_SelectedIndexChanged(object sender, EventArgs e)
        {
            int id = int.Parse(gvEquipos.SelectedDataKey.Value.ToString()); // Obtiene el ID de la casilla seleccionada

            Equipos_Logica logica = new Equipos_Logica();

            System.Data.DataTable datos = logica.Consultar(id); // Usa el metodo de consultar para obtener los datos del equipo

            // Muestra los datos del equipo consultado, por medio de la informacion de las columnas que corresponden a su fila
            txtTipoEquipo.Text = datos.Rows[0]["TipoEquipo"].ToString();
            txtModelo.Text = datos.Rows[0]["Modelo"].ToString();
            ddlUsuario.SelectedValue = datos.Rows[0]["UsuarioID"].ToString();

            hfEquipoID.Value = id.ToString(); // Guarda el ID en un Hidden Field para que se pueda identificar el equipo a modificar

            lblMensaje.Text = "Equipo seleccionado.";
        }

        protected void btnAgregar_Click(object sender, EventArgs e)
        {
            // Registrar un nuevo equipo
            try // Intenta guardar el equipo
            {
                CLSEquipos equipo = new CLSEquipos();

                equipo.TipoEquipo = txtTipoEquipo.Text;
                equipo.Modelo = txtModelo.Text;
                equipo.UsuarioID = int.Parse(ddlUsuario.SelectedValue);

                Equipos_Logica logica = new Equipos_Logica();

                logica.Agregar(equipo);

                lblMensaje.Text = "Equipo registrado correctamente.";

                LimpiarCampos();
                CargarEquipos(); // Refresca el GridView para mostrar la informacion nueva
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnModificar_Click(object sender, EventArgs e)
        {
            try // Intenta modificar el equipo
            {
                if (hfEquipoID.Value == "0") // Comprueba que se haya seleccionado un equipo
                {
                    lblMensaje.Text = "Primero debe seleccionar un equipo.";
                }
                else
                {
                    CLSEquipos equipo = new CLSEquipos();

                    equipo.EquipoID = int.Parse(hfEquipoID.Value);
                    equipo.TipoEquipo = txtTipoEquipo.Text;
                    equipo.Modelo = txtModelo.Text;
                    equipo.UsuarioID = int.Parse(ddlUsuario.SelectedValue);

                    Equipos_Logica logica = new Equipos_Logica();

                    logica.Modificar(equipo);

                    lblMensaje.Text = "Equipo modificado correctamente.";

                    LimpiarCampos();
                    CargarEquipos(); // Refresca el GridView para mostrar la informacion nueva
                }
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            try // Intenta eliminar equipo
            {
                if (hfEquipoID.Value == "0") // Comprueba que se haya seleccionado un equipo
                {
                    lblMensaje.Text = "Primero debe seleccionar un equipo.";
                }
                else
                {
                    Equipos_Logica logica = new Equipos_Logica();

                    logica.Eliminar(int.Parse(hfEquipoID.Value));

                    lblMensaje.Text = "Equipo eliminado correctamente.";

                    LimpiarCampos();
                    CargarEquipos(); // Refresca el GridView para mostrar la informacion nueva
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
            txtTipoEquipo.Text = "";
            txtModelo.Text = "";

            // Reinicia el DropDown List
            ddlUsuario.SelectedIndex = 0;

            // Reestablece el ID y el indicador de seleccion en el Grid View
            hfEquipoID.Value = "0";
            gvEquipos.SelectedIndex = -1;
        }
    }
}
