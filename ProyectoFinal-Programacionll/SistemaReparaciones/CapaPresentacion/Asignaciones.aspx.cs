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
    public partial class Asignaciones : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack == false) // Comprueba que sea la primera vez que se carga la pagina
            {
                CargarReparaciones();
                CargarTecnicos();
                CargarAsignaciones();
            }
        }

        private void CargarAsignaciones()
        {
            Asignaciones_Logica logica = new Asignaciones_Logica();

            gvAsignaciones.DataSource = logica.Consultar();
            gvAsignaciones.DataBind(); // Conecta el GridView con los datos de las asignaciones
        }

        private void CargarReparaciones()
        {
            Asignaciones_Logica logica = new Asignaciones_Logica();

            ddlReparacion.DataSource = logica.ListarReparaciones(); // Consulta los datos de las reparaciones

            ddlReparacion.DataTextField = "Texto"; // El texto mostrado en el DropDown List (incluye el ID, tipo y nombre de equipo y el estado)
            ddlReparacion.DataValueField = "ReparacionID"; // Valores de ID de cada opcion

            ddlReparacion.DataBind(); // Conecta el DropDown List con los datos de las reparaciones

            // Agrega una opcion default en el DropDown List con el texto mostrado y el ID de 0
            ddlReparacion.Items.Insert(0, new ListItem("Seleccione una reparación...", "0"));
        }

        private void CargarTecnicos()
        {
            Asignaciones_Logica logica = new Asignaciones_Logica();

            ddlTecnico.DataSource = logica.ListarTecnicos(); // Consulta los datos de los tecnicos

            ddlTecnico.DataTextField = "Texto"; // El texto mostrado en el DropDown List (incluye el ID, nombre del tecnico y especialidad)
            ddlTecnico.DataValueField = "TecnicoID"; // Valores de ID de cada opcion

            ddlTecnico.DataBind(); // Conecta el DropDown List con los datos de las reparaciones

            // Agrega una opcion default en el DropDown List con el texto mostrado y el ID de 0
            ddlTecnico.Items.Insert(0, new ListItem("Seleccione un técnico...", "0"));
        }

        protected void gvAsignaciones_SelectedIndexChanged(object sender, EventArgs e)
        {
            int id = int.Parse(gvAsignaciones.SelectedDataKey.Value.ToString()); // Obtiene el ID de la casilla seleccionada

            Asignaciones_Logica logica = new Asignaciones_Logica();

            DataTable datos = logica.Consultar(id); // Usa el metodo de consultar para obtener los datos de las asignaciones

            // Muestra los datos de la reparacion consultada, por medio de la informacion de las columnas que corresponden a su fila
            ddlReparacion.SelectedValue = datos.Rows[0]["ReparacionID"].ToString();
            ddlTecnico.SelectedValue = datos.Rows[0]["TecnicoID"].ToString();
            txtFechaAsignacion.Text = Convert.ToDateTime(datos.Rows[0]["FechaAsignacion"]).ToString("yyyy-MM-dd");

            hfAsignacionID.Value = id.ToString(); // Guarda el ID en un Hidden Field para que se pueda identificar la asignacion a modificar

            lblMensaje.Text = "Asignación seleccionada.";
        }

        protected void btnAgregar_Click(object sender, EventArgs e)
        {
            // Registrar una nueva asignacion
            try // Intenta guardar la asignacion
            {
                CLSAsignaciones asignacion = new CLSAsignaciones();

                asignacion.ReparacionID = int.Parse(ddlReparacion.SelectedValue);
                asignacion.TecnicoID = int.Parse(ddlTecnico.SelectedValue);
                asignacion.FechaAsignacion = DateTime.Parse(txtFechaAsignacion.Text);

                Asignaciones_Logica logica = new Asignaciones_Logica();

                logica.Agregar(asignacion);

                lblMensaje.Text = "Asignación registrada correctamente.";

                LimpiarCampos();
                CargarAsignaciones(); // Refresca el GridView para mostrar la informacion nueva
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnModificar_Click(object sender, EventArgs e)
        {
            try // Intenta modificar la asignacion
            {
                if (hfAsignacionID.Value == "0") // Comprueba que se haya seleccionado una asignacion
                {
                    lblMensaje.Text = "Primero debe seleccionar una asignación.";
                }
                else
                {
                    CLSAsignaciones asignacion = new CLSAsignaciones();

                    asignacion.AsignacionID = int.Parse(hfAsignacionID.Value);
                    asignacion.ReparacionID = int.Parse(ddlReparacion.SelectedValue);
                    asignacion.TecnicoID = int.Parse(ddlTecnico.SelectedValue);
                    asignacion.FechaAsignacion = DateTime.Parse(txtFechaAsignacion.Text);

                    Asignaciones_Logica logica = new Asignaciones_Logica();

                    logica.Modificar(asignacion);

                    lblMensaje.Text = "Asignación modificada correctamente.";

                    LimpiarCampos();
                    CargarAsignaciones(); // Refresca el GridView para mostrar la informacion nueva
                }
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            try // Intenta eliminar asignacion
            {
                if (hfAsignacionID.Value == "0") // Comprueba que se haya seleccionado una asignacion
                {
                    lblMensaje.Text = "Primero debe seleccionar una asignación.";
                }
                else
                {
                    Asignaciones_Logica logica = new Asignaciones_Logica();

                    logica.Eliminar(int.Parse(hfAsignacionID.Value));

                    lblMensaje.Text = "Asignación eliminada correctamente.";

                    LimpiarCampos();
                    CargarAsignaciones(); // Refresca el GridView para mostrar la informacion nueva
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
            ddlReparacion.SelectedIndex = 0;
            ddlTecnico.SelectedIndex = 0;

            // Vacia los textboxes
            txtFechaAsignacion.Text = "";

            // Reestablece el ID y el indicador de seleccion en el Grid View
            hfAsignacionID.Value = "0";
            gvAsignaciones.SelectedIndex = -1;
        }
    }
}
