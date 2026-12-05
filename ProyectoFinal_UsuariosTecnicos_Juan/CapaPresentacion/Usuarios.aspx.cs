using System;
using System.Data;
using System.Web;
using ProyectoFinal.CapaDatos;
using ProyectoFinal.CapaLogica;

namespace ProyectoFinal.CapaPresentacion
{
    public partial class Usuarios : System.Web.UI.Page
    {
        private readonly Usuarios_Logica logica = new Usuarios_Logica();
        private int IdSeleccionado
        {
            get
            {
                if (ViewState["IdSeleccionado"] == null) return 0;
                return (int)ViewState["IdSeleccionado"];
            }
            set { ViewState["IdSeleccionado"] = value; }
        }

        protected void Page_Init(object sender, EventArgs e)
        {
            ViewStateUserKey = Session.SessionID;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            if (!IsPostBack)
            {
                NuevoToken();
                string aviso = Session["Juan.Usuarios.Aviso"] as string;
                Session.Remove("Juan.Usuarios.Aviso");
                if (aviso != null) Mostrar(aviso, false);
                try { Cargar(); }
                catch (Exception ex) { MostrarError(ex); }
            }
        }

        private void Cargar()
        {
            grid.DataSource = logica.Consultar();
            grid.DataBind();
        }

        private CLSUsuarios Leer()
        {
            CLSUsuarios dato = new CLSUsuarios();
            dato.UsuarioID = IdSeleccionado;
            dato.Nombre = txtNombre.Text;
            dato.CorreoElectronico = txtCorreoElectronico.Text;
            dato.Telefono = txtTelefono.Text;
            return dato;
        }

        protected void Agregar_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                if (IdSeleccionado != 0)
                    throw new ArgumentException("Cancele la selección antes de agregar un nuevo registro.");
                CLSUsuarios dato = Leer();
                logica.Validar(dato);
                if (!ConsumirToken()) return;
                int resultado = logica.Agregar(dato);
                Confirmar(resultado, "Registro agregado correctamente.");
            }
            catch (Exception ex) { MostrarError(ex); }
            finally { NuevoToken(); }
        }

        protected void Guardar_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                Validaciones.Id(IdSeleccionado);
                CLSUsuarios dato = Leer();
                logica.Validar(dato);
                if (!ConsumirToken()) return;
                int resultado = logica.Modificar(dato);
                Confirmar(resultado, "Los cambios fueron guardados.");
            }
            catch (Exception ex) { MostrarError(ex); }
            finally { NuevoToken(); }
        }

        protected void Eliminar_Click(object sender, EventArgs e)
        {
            try
            {
                Validaciones.Id(IdSeleccionado);
                if (!ConsumirToken()) return;
                int resultado = logica.Eliminar(IdSeleccionado);
                Confirmar(resultado, "Registro eliminado correctamente.");
            }
            catch (Exception ex) { MostrarError(ex); }
            finally { NuevoToken(); }
        }

        protected void Seleccionar_Click(object sender, EventArgs e)
        {
            try
            {
                if (grid.SelectedDataKey == null) throw new ArgumentException("Seleccione un registro.");
                int id = Convert.ToInt32(grid.SelectedDataKey.Value);
                Limpiar();
                DataTable tabla = logica.Consultar(id);
                if (tabla.Rows.Count == 0) throw new ArgumentException("El registro ya no existe. Actualice la lista.");
                DataRow fila = tabla.Rows[0];
                txtNombre.Text = Convert.ToString(fila["Nombre"]);
                txtCorreoElectronico.Text = Convert.ToString(fila["CorreoElectronico"]);
                txtTelefono.Text = Convert.ToString(fila["Telefono"]);
                IdSeleccionado = id;
                lblModo.Text = "Editando registro #" + id;
                btnAgregar.Enabled = false;
                btnGuardar.Enabled = btnEliminar.Enabled = true;
                lblMensaje.Visible = false;
            }
            catch (Exception ex) { MostrarError(ex); }
        }

        private void Limpiar()
        {
            IdSeleccionado = 0;
            grid.SelectedIndex = -1;
            txtNombre.Text = "";
            txtCorreoElectronico.Text = "";
            txtTelefono.Text = "";
            lblModo.Text = "Nuevo registro";
            btnAgregar.Enabled = true;
            btnGuardar.Enabled = btnEliminar.Enabled = false;
        }

        protected void Limpiar_Click(object sender, EventArgs e)
        {
            Limpiar();
            lblMensaje.Visible = false;
        }

        protected void Actualizar_Click(object sender, EventArgs e)
        {
            try
            {
                Cargar();
                Limpiar();
                NuevoToken();
                lblMensaje.Visible = false;
            }
            catch (Exception ex) { MostrarError(ex); }
        }

        private void Mostrar(string mensaje, bool error)
        {
            lblMensaje.Text = HttpUtility.HtmlEncode(mensaje);
            if (error) lblMensaje.CssClass = "mensaje error";
            else lblMensaje.CssClass = "mensaje exito";
            lblMensaje.Visible = true;
        }

        private void MostrarError(Exception ex)
        {
            System.Diagnostics.Trace.TraceError("Módulos Juan: {0}", ex);
            if (ex is ArgumentException || ex is OperacionException)
                Mostrar(ex.Message, true);
            else
                Mostrar("No fue posible completar la operación. Consulte al responsable del sistema.", true);
        }

        private void Confirmar(int resultado, string mensaje)
        {
            if (resultado == 0)
            {
                Mostrar("El registro ya no existe. Actualice la lista y seleccione otro registro.", true);
                return;
            }
            Session["Juan.Usuarios.Aviso"] = mensaje;
            // Volver mediante GET evita repetir la escritura al recargar.
            Response.Redirect(Request.Path, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        // Un arreglo de códigos permite varias pestañas sin delegados ni colecciones genéricas.
        // Cada envío consume su código antes de escribir en SQL Server.
        private string[] ObtenerTokens()
        {
            string[] tokens = Session["Juan.TokensSimples"] as string[];
            if (tokens == null)
            {
                tokens = new string[64];
                Session["Juan.TokensSimples"] = tokens;
            }
            return tokens;
        }

        private void NuevoToken()
        {
            string[] tokens = ObtenerTokens();
            string anterior = ViewState["OperacionToken"] as string;
            // Invalidar el código anterior de este formulario al renovarlo.
            for (int i = 0; i < tokens.Length; i++)
            {
                if (tokens[i] == anterior) tokens[i] = null;
            }
            int posicion = 0;
            for (int i = 0; i < tokens.Length; i++)
            {
                if (tokens[i] == null)
                {
                    posicion = i;
                    break;
                }
            }
            string nuevo = Guid.NewGuid().ToString("N");
            tokens[posicion] = nuevo;
            ViewState["OperacionToken"] = nuevo;
        }

        private bool ConsumirToken()
        {
            string token = ViewState["OperacionToken"] as string;
            string[] tokens = ObtenerTokens();
            if (token != null)
            {
                for (int i = 0; i < tokens.Length; i++)
                {
                    if (tokens[i] == token)
                    {
                        tokens[i] = null;
                        return true;
                    }
                }
            }
            Mostrar("La solicitud ya se procesó o venció. Actualice la página antes de intentarlo de nuevo.", true);
            return false;
        }
    }
}
