using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data;
using ProyectoFinal.CapaDatos;
using ProyectoFinal.CapaLogica;

namespace CapaPresentacion
{
    public partial class Reparaciones : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack == false) // Comprueba que sea la primera vez que se carga la pagina
            {
                CargarEquipos();
                CargarEstados();
                CargarReparaciones();
            }
        }

        private void CargarReparaciones()
        {
            Reparaciones_Logica logica = new Reparaciones_Logica();

            gvReparaciones.DataSource = logica.Consultar();
            gvReparaciones.DataBind(); // Conecta el gridview con los datos de las reparaciones
        }

        private void CargarEquipos()
        {
            Reparaciones_Logica logica = new Reparaciones_Logica();

            ddlEquipo.DataSource = logica.ListarEquipos(); // Consulta los datos de los equipos

            ddlEquipo.DataTextField = "Texto"; // El texto mostrado en el DropDown List (incluye el ID, tipo y nombre de equipo y usuario asociados)
            ddlEquipo.DataValueField = "EquipoID"; // Valores de ID de cada opcion

            ddlEquipo.DataBind(); // Conecta el DropDown List con los datos de los equipos

            // Agrega una opcion default en el DropDown List con el texto mostrado y el ID de 0
            ddlEquipo.Items.Insert(0, new ListItem("Seleccione un equipo...", "0"));
        }

        private void CargarEstados()
        {
            ddlEstado.DataSource = Reparaciones_Logica.Estados; // Consulta la cadena de texto que incluye los estados posibles
            ddlEstado.DataBind();// Conecta el DropDown List con los estados

            // Agrega una opcion default en el DropDown List con el texto mostrado y el valor vacio
            ddlEstado.Items.Insert(0, new ListItem("Seleccione un estado...", ""));
        }

        protected void gvReparaciones_SelectedIndexChanged(object sender, EventArgs e)
        {
            int id = int.Parse(gvReparaciones.SelectedDataKey.Value.ToString()); // Obtiene el ID de la casilla seleccionada

            Reparaciones_Logica logica = new Reparaciones_Logica();

            DataTable datos = logica.Consultar(id); // Usa el metodo de consultar para obtener los datos de la reparacion

            // Muestra los datos de la reparacion consultada, por medio de la informacion de las columnas que corresponden a su fila
            ddlEquipo.SelectedValue = datos.Rows[0]["EquipoID"].ToString();
            txtFechaSolicitud.Text = Convert.ToDateTime(datos.Rows[0]["FechaSolicitud"]).ToString("yyyy-MM-dd");
            ddlEstado.SelectedValue = datos.Rows[0]["Estado"].ToString();

            hfReparacionID.Value = id.ToString(); // Guarda el ID en un Hidden Field para que se pueda identificar el equipo a modificar

            lblMensaje.Text = "Reparación seleccionada.";
        }

        protected void btnAgregar_Click(object sender, EventArgs e)
        {
            // Registrar una nueva reparacion
            try // Intenta guardar la reparacion
            {
                CLSReparaciones reparacion = new CLSReparaciones();

                reparacion.EquipoID = int.Parse(ddlEquipo.SelectedValue);
                reparacion.FechaSolicitud = DateTime.Parse(txtFechaSolicitud.Text);
                reparacion.Estado = ddlEstado.SelectedValue;

                Reparaciones_Logica logica = new Reparaciones_Logica();

                logica.Agregar(reparacion);

                lblMensaje.Text = "Reparación registrada correctamente.";

                LimpiarCampos();
                CargarReparaciones(); // Refresca el GridView para mostrar la informacion nueva
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnModificar_Click(object sender, EventArgs e)
        {
            try // Intenta modificar la reparacion
            {
                if (hfReparacionID.Value == "0") // Comprueba que se haya seleccionado una reparacion
                {
                    lblMensaje.Text = "Seleccione una reparación para modificar.";
                }
                else
                {
                    CLSReparaciones reparacion = new CLSReparaciones();

                    reparacion.ReparacionID = int.Parse(hfReparacionID.Value);
                    reparacion.EquipoID = int.Parse(ddlEquipo.SelectedValue);
                    reparacion.FechaSolicitud = DateTime.Parse(txtFechaSolicitud.Text);
                    reparacion.Estado = ddlEstado.SelectedValue;

                    Reparaciones_Logica logica = new Reparaciones_Logica();

                    logica.Modificar(reparacion);

                    lblMensaje.Text = "Reparación modificada correctamente.";

                    LimpiarCampos();
                    CargarReparaciones(); // Refresca el GridView para mostrar la informacion nueva
                }
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            try // Intenta eliminar reparacion
            {
                if (hfReparacionID.Value == "0") // Comprueba que se haya seleccionado una reparacion
                {
                    lblMensaje.Text = "Seleccione una reparación para eliminar.";
                }
                else
                {

                    Reparaciones_Logica logica = new Reparaciones_Logica();

                    logica.Eliminar(int.Parse(hfReparacionID.Value));

                    lblMensaje.Text = "Reparación eliminada correctamente.";

                    LimpiarCampos();
                    CargarReparaciones(); // Refresca el GridView para mostrar la informacion nueva
                }
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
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
            // Reinicia los DropDown List
            ddlEquipo.SelectedIndex = 0;
            ddlEstado.SelectedIndex = 0;

            // Vacia los textboxes
            txtFechaSolicitud.Text = "";

            // Reestablece el ID y el indicador de seleccion en el Grid View
            hfReparacionID.Value = "0";
            gvReparaciones.SelectedIndex = -1;
        }
    }
}
