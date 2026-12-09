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
    public partial class DetallesReparacion : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack == false) // Comprueba que sea la primera vez que se carga la pagina
            {
                CargarReparaciones();
                CargarDetalles();
            }
        }

        private void CargarDetalles()
        {
            DetallesReparacion_Logica logica = new DetallesReparacion_Logica();
            
            gvDetalles.DataSource = logica.Consultar();
            gvDetalles.DataBind(); // Conecta el gridview con los datos de las reparaciones
        }

        private void CargarReparaciones()
        {
            DetallesReparacion_Logica logica = new DetallesReparacion_Logica();

            ddlReparacion.DataSource = logica.ListarReparaciones(); // Consulta los datos de las reparaciones

            ddlReparacion.DataTextField = "Texto"; // El texto mostrado en el DropDown List (incluye el ID, tipo y nombre de equipo y el estado)
            ddlReparacion.DataValueField = "ReparacionID"; // Valores de ID de cada opcion

            ddlReparacion.DataBind(); // Conecta el DropDown List con los datos de las reparaciones

            // Agrega una opcion default en el DropDown List con el texto mostrado y el ID de 0
            ddlReparacion.Items.Insert(0, new ListItem("Seleccione una reparación...", "0"));
        }

        protected void gvDetalles_SelectedIndexChanged(object sender, EventArgs e)
        {
            int id = int.Parse(gvDetalles.SelectedDataKey.Value.ToString()); // Obtiene el ID de la casilla seleccionada

            DetallesReparacion_Logica logica = new DetallesReparacion_Logica();

            DataTable datos = logica.Consultar(id); // Usa el metodo de consultar para obtener los datos de los detalles de reparacion

            // Muestra los datos de la reparacion consultada, por medio de la informacion de las columnas que corresponden a su fila
            ddlReparacion.SelectedValue = datos.Rows[0]["ReparacionID"].ToString();
            txtDescripcion.Text = datos.Rows[0]["Descripcion"].ToString();
            txtFechaInicio.Text = Convert.ToDateTime(datos.Rows[0]["FechaInicio"]).ToString("yyyy-MM-dd");

            // La fecha final no es un campo obligatorio. Cuando hay reparaciones en proceso no se puede saber hasta terminar esa reparacion,
            // por lo que es permitido crear un detalle sin una fecha final definida.
            if (datos.Rows[0]["FechaFin"] == DBNull.Value)
            {
                txtFechaFin.Text = "";
            }
            else
            {
                txtFechaFin.Text = Convert.ToDateTime(datos.Rows[0]["FechaFin"]).ToString("yyyy-MM-dd");
            }

            hfDetalleID.Value = id.ToString(); // Guarda el ID en un Hidden Field para que se pueda identificar el equipo a modificar

            lblMensaje.Text = "Detalle seleccionado.";
        }

        protected void btnAgregar_Click(object sender, EventArgs e)
        {
            // Registrar un nuevo detalle de reparacion
            try // Intenta guardar el detalle
            {
                CLSDetallesReparacion detalle = new CLSDetallesReparacion();

                detalle.ReparacionID = int.Parse(ddlReparacion.SelectedValue);
                detalle.Descripcion = txtDescripcion.Text;
                detalle.FechaInicio = DateTime.Parse(txtFechaInicio.Text);

                if (string.IsNullOrWhiteSpace(txtFechaFin.Text)) // Si la fecha esta vacia, se guarda vacia
                {
                    detalle.FechaFin = null;
                }
                else // De lo contrario guarda en el formato indicado
                {
                    detalle.FechaFin = DateTime.Parse(txtFechaFin.Text);
                }

                DetallesReparacion_Logica logica = new DetallesReparacion_Logica();

                logica.Agregar(detalle);

                lblMensaje.Text = "Detalle registrado correctamente.";

                LimpiarCampos();
                CargarDetalles(); // Refresca el GridView para mostrar la informacion nueva
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnModificar_Click(object sender, EventArgs e)
        {
            try // Intenta modificar el detalle
            {
                if (hfDetalleID.Value == "0") // Comprueba que se haya seleccionado un detalle de reparacion
                {
                    lblMensaje.Text = "Primero debe seleccionar un detalle.";
                }
                else
                {
                    CLSDetallesReparacion detalle = new CLSDetallesReparacion();

                    detalle.DetalleID = int.Parse(hfDetalleID.Value);
                    detalle.ReparacionID = int.Parse(ddlReparacion.SelectedValue);
                    detalle.Descripcion = txtDescripcion.Text;
                    detalle.FechaInicio = DateTime.Parse(txtFechaInicio.Text);

                    if (string.IsNullOrWhiteSpace(txtFechaFin.Text)) // Si la fecha esta vacia, se guarda vacia
                    {
                        detalle.FechaFin = null;
                    }
                    else // De lo contrario guarda en el formato indicado
                    {
                        detalle.FechaFin = DateTime.Parse(txtFechaFin.Text);
                    }

                    DetallesReparacion_Logica logica = new DetallesReparacion_Logica();

                    logica.Modificar(detalle);

                    lblMensaje.Text = "Detalle modificado correctamente.";

                    LimpiarCampos();
                    CargarDetalles(); // Refresca el GridView para mostrar la informacion nueva
                }
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            try // Intenta eliminar el detalle
            {
                if (hfDetalleID.Value == "0") // Comprueba que se haya seleccionado un detalle de reparacion
                {
                    lblMensaje.Text = "Primero debe seleccionar un detalle.";
                }
                else
                {
                    DetallesReparacion_Logica logica = new DetallesReparacion_Logica();

                    logica.Eliminar(int.Parse(hfDetalleID.Value));

                    lblMensaje.Text = "Detalle eliminado correctamente.";

                    LimpiarCampos();
                    CargarDetalles(); // Refresca el GridView para mostrar la informacion nueva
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
            // Reinicia el DropDown List
            ddlReparacion.SelectedIndex = 0;

            // Vacia los textboxes
            txtDescripcion.Text = "";
            txtFechaInicio.Text = "";
            txtFechaFin.Text = "";

            // Reestablece el ID y el indicador de seleccion en el Grid View
            hfDetalleID.Value = "0";
            gvDetalles.SelectedIndex = -1;
        }
    }
}
