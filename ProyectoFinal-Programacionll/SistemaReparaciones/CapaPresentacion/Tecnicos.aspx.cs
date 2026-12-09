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
    public partial class Tecnicos : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack == false) // Comprueba que sea la primera vez que se carga la pagina
            {
                CargarTecnicos();
            }
        }

        private void CargarTecnicos()
        {
            Tecnicos_Logica logica = new Tecnicos_Logica();

            gvTecnicos.DataSource = logica.Consultar();
            gvTecnicos.DataBind(); // Conecta el gridview con los datos de los tecnicos
        }


        protected void gvTecnicos_SelectedIndexChanged(object sender, EventArgs e)
        {
            int id = int.Parse(gvTecnicos.SelectedDataKey.Value.ToString()); // Obtiene el ID de la casilla seleccionada

            Tecnicos_Logica logica = new Tecnicos_Logica();

            System.Data.DataTable datos = logica.Consultar(id); // Usa el metodo de consultar para obtener los datos del tecnico

            // Muestra los datos del tecnico consultado, por medio de la informacion de las columnas que corresponden a su fila
            txtNombre.Text = datos.Rows[0]["Nombre"].ToString();
            txtEspecialidad.Text = datos.Rows[0]["Especialidad"].ToString();

            hfTecnicoID.Value = id.ToString(); // Guarda el ID en un Hidden Field para que se pueda identificar el tecnico a modificar

            lblMensaje.Text = "Técnico seleccionado.";
        }

        protected void btnAgregar_Click(object sender, EventArgs e)
        {
            // Registrar un nuevo tecnico
            try // Intenta guardar el tecnico
            {
                CLSTecnicos tecnico = new CLSTecnicos();

                tecnico.Nombre = txtNombre.Text;
                tecnico.Especialidad = txtEspecialidad.Text;

                Tecnicos_Logica logica = new Tecnicos_Logica();

                logica.Agregar(tecnico);

                lblMensaje.Text = "Técnico registrado correctamente.";

                LimpiarCampos();
                CargarTecnicos(); // Refresca el GridView para mostrar la informacion nueva
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnModificar_Click(object sender, EventArgs e)
        {
            try // Intenta modificar el tecnico
            {
                if (hfTecnicoID.Value == "0") // Comprueba que se haya seleccionado un tecnico
                {
                    lblMensaje.Text = "Primero debe seleccionar un técnico.";
                }
                else
                {

                    CLSTecnicos tecnico = new CLSTecnicos();

                    tecnico.TecnicoID = int.Parse(hfTecnicoID.Value);
                    tecnico.Nombre = txtNombre.Text;
                    tecnico.Especialidad = txtEspecialidad.Text;

                    Tecnicos_Logica logica = new Tecnicos_Logica();

                    logica.Modificar(tecnico);

                    lblMensaje.Text = "Técnico modificado correctamente.";

                    LimpiarCampos();
                    CargarTecnicos(); // Refresca el GridView para mostrar la informacion nueva
                }
            }
            catch (Exception ex) // Captura errores de entrada y muestra el mensaje indicado (contemplados en Validaciones.cs)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            try // Intenta eliminar tecnico
            {
                if (hfTecnicoID.Value == "0")
                {
                    lblMensaje.Text = "Primero debe seleccionar un técnico."; // Comprueba que se haya seleccionado un tecnico
                }
                else
                {

                    Tecnicos_Logica logica = new Tecnicos_Logica();

                    logica.Eliminar(int.Parse(hfTecnicoID.Value));

                    lblMensaje.Text = "Técnico eliminado correctamente.";

                    LimpiarCampos(); 
                    CargarTecnicos(); // Refresca el GridView para mostrar la informacion nueva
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
            txtEspecialidad.Text = "";

            // Reestablece el ID y el indicador de seleccion en el Grid View
            hfTecnicoID.Value = "0";
            gvTecnicos.SelectedIndex = -1;
        }
    }
}
