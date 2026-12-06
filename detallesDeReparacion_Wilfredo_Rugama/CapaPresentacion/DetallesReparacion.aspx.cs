using System;
using System.Data;
using System.Globalization;
using System.Web;
using System.Web.UI.WebControls;
using ProyectoFinal.CapaDatos;
using ProyectoFinal.CapaLogica;

namespace ProyectoFinal.CapaPresentacion
{
    // Sigue el mismo patron que Tecnicos.aspx / Usuarios.aspx (Juan):
    // seleccion por ViewState, token contra doble envio y redireccion tras guardar.
    public partial class DetallesReparacion : System.Web.UI.Page
    {
        private const string FormatoFecha = "yyyy-MM-dd";   // formato de <input type="date">
        private readonly DetallesReparacion_Logica logica = new DetallesReparacion_Logica();

        private int IdSeleccionado
        {
            get
            {
                if (ViewState["IdSeleccionado"] == null) return 0;
                return (int)ViewState["IdSeleccionado"];
            }
            set { ViewState["IdSeleccionado"] = value; }
        }

        // Filtro elegido; se guarda en sesion para conservarlo despues de guardar.
        private int FiltroReparacion
        {
            get
            {
                object valor = Session["Detalles.Filtro"];
                if (valor == null) return 0;
                return (int)valor;
            }
            set { Session["Detalles.Filtro"] = value; }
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
                string aviso = Session["Detalles.Aviso"] as string;
                Session.Remove("Detalles.Aviso");
                if (aviso != null) Mostrar(aviso, false);
                try
                {
                    CargarReparaciones();
                    Cargar();
                }
                catch (Exception ex) { MostrarError(ex); }
            }
        }

        // ---------- Carga de datos ----------

        private void CargarReparaciones()
        {
            DataTable reparaciones = logica.ListarReparaciones();

            ddlReparacion.Items.Clear();
            ddlReparacion.Items.Add(new ListItem("-- Seleccione --", "0"));
            ddlFiltro.Items.Clear();
            ddlFiltro.Items.Add(new ListItem("Todas", "0"));
            foreach (DataRow fila in reparaciones.Rows)
            {
                string id = Convert.ToString(fila["ReparacionID"]);
                string texto = Convert.ToString(fila["Texto"]);
                ddlReparacion.Items.Add(new ListItem(texto, id));
                ddlFiltro.Items.Add(new ListItem(texto, id));
            }

            // Si la reparacion filtrada ya no existe, se vuelve a "Todas".
            ListItem elegido = ddlFiltro.Items.FindByValue(FiltroReparacion.ToString());
            if (elegido == null) FiltroReparacion = 0;
            ddlFiltro.SelectedValue = FiltroReparacion.ToString();
        }

        private void Cargar()
        {
            int? filtro = null;
            if (FiltroReparacion > 0) filtro = FiltroReparacion;
            DataTable tabla = logica.Consultar(null, filtro);
            grid.DataSource = tabla;
            grid.DataBind();

            int enProceso = 0;
            foreach (DataRow fila in tabla.Rows)
            {
                if (fila["FechaFin"] == DBNull.Value) enProceso++;
            }
            lblTotal.Text = tabla.Rows.Count.ToString();
            lblEnProceso.Text = enProceso.ToString();
            lblTerminados.Text = (tabla.Rows.Count - enProceso).ToString();
        }

        // ---------- Lectura del formulario ----------

        private static DateTime? LeerFecha(string texto, string campo, bool obligatoria)
        {
            texto = (texto ?? "").Trim();
            if (texto.Length == 0)
            {
                if (obligatoria) throw new ArgumentException("Debe completar: " + campo + ".");
                return null;
            }
            DateTime fecha;
            if (!DateTime.TryParseExact(texto, FormatoFecha, CultureInfo.InvariantCulture, DateTimeStyles.None, out fecha))
                throw new ArgumentException("Ingrese una fecha válida en " + campo + ".");
            return fecha;
        }

        private CLSDetallesReparacion Leer()
        {
            CLSDetallesReparacion dato = new CLSDetallesReparacion();
            dato.DetalleID = IdSeleccionado;
            int reparacion;
            int.TryParse(ddlReparacion.SelectedValue, out reparacion);
            dato.ReparacionID = reparacion;
            dato.Descripcion = txtDescripcion.Text;
            dato.FechaInicio = LeerFecha(txtFechaInicio.Text, "Fecha de inicio", true).Value;
            dato.FechaFin = LeerFecha(txtFechaFin.Text, "Fecha de fin", false);
            return dato;
        }

        // ---------- Eventos ----------

        protected void Agregar_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                if (IdSeleccionado != 0)
                    throw new ArgumentException("Cancele la selección antes de agregar un nuevo registro.");
                CLSDetallesReparacion dato = Leer();
                logica.Validar(dato);
                if (!ConsumirToken()) return;
                int resultado = logica.Agregar(dato);
                Confirmar(resultado, "Detalle agregado correctamente.");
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
                CLSDetallesReparacion dato = Leer();
                logica.Validar(dato);
                if (!ConsumirToken()) return;
                int resultado = logica.Modificar(dato);
                Confirmar(resultado, "Los cambios fueron guardados.");
            }
            catch (Exception ex) { MostrarError(ex); }
            finally { NuevoToken(); }
        }

        // Atajo: pone la fecha de fin en hoy y guarda el detalle seleccionado.
        protected void Terminar_Click(object sender, EventArgs e)
        {
            try
            {
                Validaciones.Id(IdSeleccionado);
                DataTable tabla = logica.Consultar(IdSeleccionado, null);
                if (tabla.Rows.Count == 0) throw new ArgumentException("El registro ya no existe. Actualice la lista.");
                DataRow fila = tabla.Rows[0];
                if (fila["FechaFin"] != DBNull.Value) throw new ArgumentException("Este trabajo ya está marcado como terminado.");

                CLSDetallesReparacion dato = new CLSDetallesReparacion();
                dato.DetalleID = IdSeleccionado;
                dato.ReparacionID = Convert.ToInt32(fila["ReparacionID"]);
                dato.Descripcion = Convert.ToString(fila["Descripcion"]);
                dato.FechaInicio = Convert.ToDateTime(fila["FechaInicio"]);
                dato.FechaFin = DateTime.Today;
                logica.Validar(dato);
                if (!ConsumirToken()) return;
                int resultado = logica.Modificar(dato);
                Confirmar(resultado, "El trabajo se marcó como terminado.");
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
                Confirmar(resultado, "Detalle eliminado correctamente.");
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
                int indice = grid.SelectedIndex;
                Limpiar();
                DataTable tabla = logica.Consultar(id, null);
                if (tabla.Rows.Count == 0) throw new ArgumentException("El registro ya no existe. Actualice la lista.");
                DataRow fila = tabla.Rows[0];

                string reparacion = Convert.ToString(fila["ReparacionID"]);
                if (ddlReparacion.Items.FindByValue(reparacion) == null)
                    throw new ArgumentException("La reparación de este detalle ya no está disponible. Actualice la lista.");
                ddlReparacion.SelectedValue = reparacion;
                txtDescripcion.Text = Convert.ToString(fila["Descripcion"]);
                txtFechaInicio.Text = Convert.ToDateTime(fila["FechaInicio"]).ToString(FormatoFecha);
                txtFechaFin.Text = fila["FechaFin"] == DBNull.Value ? "" : Convert.ToDateTime(fila["FechaFin"]).ToString(FormatoFecha);

                IdSeleccionado = id;
                grid.SelectedIndex = indice;
                lblModo.Text = "Editando detalle #" + id;
                btnAgregar.Enabled = false;
                btnGuardar.Enabled = btnEliminar.Enabled = true;
                btnTerminar.Enabled = fila["FechaFin"] == DBNull.Value;
                lblMensaje.Visible = false;
            }
            catch (Exception ex) { MostrarError(ex); }
        }

        protected void Filtro_Changed(object sender, EventArgs e)
        {
            try
            {
                int filtro;
                int.TryParse(ddlFiltro.SelectedValue, out filtro);
                FiltroReparacion = filtro;
                Limpiar();
                Cargar();
                lblMensaje.Visible = false;
            }
            catch (Exception ex) { MostrarError(ex); }
        }

        private void Limpiar()
        {
            IdSeleccionado = 0;
            grid.SelectedIndex = -1;
            ddlReparacion.SelectedValue = "0";
            txtDescripcion.Text = "";
            txtFechaInicio.Text = "";
            txtFechaFin.Text = "";
            lblModo.Text = "Nuevo registro";
            btnAgregar.Enabled = true;
            btnGuardar.Enabled = btnEliminar.Enabled = btnTerminar.Enabled = false;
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
                CargarReparaciones();
                Cargar();
                Limpiar();
                NuevoToken();
                lblMensaje.Visible = false;
            }
            catch (Exception ex) { MostrarError(ex); }
        }

        // ---------- Mensajes ----------

        private void Mostrar(string mensaje, bool error)
        {
            lblMensaje.Text = HttpUtility.HtmlEncode(mensaje);
            if (error) lblMensaje.CssClass = "mensaje error";
            else lblMensaje.CssClass = "mensaje exito";
            lblMensaje.Visible = true;
        }

        private void MostrarError(Exception ex)
        {
            System.Diagnostics.Trace.TraceError("Módulo Detalles: {0}", ex);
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
            Session["Detalles.Aviso"] = mensaje;
            // Volver mediante GET evita repetir la escritura al recargar.
            Response.Redirect(Request.Path, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        // ---------- Token contra doble envio (mismo mecanismo que Juan) ----------

        private string[] ObtenerTokens()
        {
            string[] tokens = Session["Detalles.Tokens"] as string[];
            if (tokens == null)
            {
                tokens = new string[64];
                Session["Detalles.Tokens"] = tokens;
            }
            return tokens;
        }

        private void NuevoToken()
        {
            string[] tokens = ObtenerTokens();
            string anterior = ViewState["OperacionToken"] as string;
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
