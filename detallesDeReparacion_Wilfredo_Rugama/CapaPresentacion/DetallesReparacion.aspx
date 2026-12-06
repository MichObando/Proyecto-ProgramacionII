<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="DetallesReparacion.aspx.cs" Inherits="ProyectoFinal.CapaPresentacion.DetallesReparacion" %>
<!DOCTYPE html>
<html lang="es"><head runat="server"><meta charset="utf-8" /><meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Detalles de reparación | Gestión de reparaciones</title>
<link href="Content/modulos-juan.css" rel="stylesheet" />
<link href="Content/modulo-detalles.css" rel="stylesheet" /></head>
<body class="juan-modulos"><form id="form1" runat="server">
<header class="cabecera"><div class="marca">Gestión de equipos y reparaciones</div><nav aria-label="Módulos"><a href="Usuarios.aspx">Usuarios</a><a href="Tecnicos.aspx">Técnicos</a><a href="DetallesReparacion.aspx" aria-current="page">Detalles</a></nav></header>
<main><div class="titulo"><span class="eyebrow">PROYECTO FINAL · PROGRAMACIÓN II</span><h1>Detalles de reparación</h1><p>Registre los trabajos realizados en cada reparación, con sus fechas y su estado.</p></div>
<asp:Label ID="lblMensaje" runat="server" Visible="false" role="status" aria-live="polite" />

<!-- Resumen rapido del listado actual -->
<div class="resumen" aria-label="Resumen">
    <div class="resumen-item"><span class="resumen-numero"><asp:Label ID="lblTotal" runat="server" Text="0" /></span><span>Trabajos</span></div>
    <div class="resumen-item proceso"><span class="resumen-numero"><asp:Label ID="lblEnProceso" runat="server" Text="0" /></span><span>En proceso</span></div>
    <div class="resumen-item terminado"><span class="resumen-numero"><asp:Label ID="lblTerminados" runat="server" Text="0" /></span><span>Terminados</span></div>
</div>

<div class="paneles"><section class="tarjeta"><h2><asp:Label ID="lblModo" runat="server" Text="Nuevo registro" /></h2>
<asp:ValidationSummary runat="server" ValidationGroup="Datos" CssClass="validacion" HeaderText="Revise los campos:" />
            <div class="campo"><asp:Label runat="server" AssociatedControlID="ddlReparacion" Text="Reparación" />
            <asp:DropDownList ID="ddlReparacion" runat="server" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlReparacion" InitialValue="0" ErrorMessage="Seleccione la reparación." Display="Dynamic" CssClass="validacion" ValidationGroup="Datos" /></div>
            <div class="campo"><asp:Label runat="server" AssociatedControlID="txtDescripcion" Text="Descripción del trabajo" />
            <asp:TextBox ID="txtDescripcion" runat="server" TextMode="MultiLine" Rows="3" MaxLength="200" placeholder="Ej.: cambio de pantalla, limpieza interna..." />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDescripcion" ErrorMessage="Complete descripción." Display="Dynamic" CssClass="validacion" ValidationGroup="Datos" /></div>
            <div class="campo-doble">
                <div class="campo"><asp:Label runat="server" AssociatedControlID="txtFechaInicio" Text="Fecha de inicio" />
                <asp:TextBox ID="txtFechaInicio" runat="server" TextMode="Date" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFechaInicio" ErrorMessage="Complete fecha de inicio." Display="Dynamic" CssClass="validacion" ValidationGroup="Datos" /></div>
                <div class="campo"><asp:Label runat="server" AssociatedControlID="txtFechaFin" Text="Fecha de fin" />
                <asp:TextBox ID="txtFechaFin" runat="server" TextMode="Date" /></div>
            </div>
<div class="acciones">
<asp:Button ID="btnAgregar" runat="server" Text="Agregar" OnClick="Agregar_Click" ValidationGroup="Datos" CssClass="primario" />
<asp:Button ID="btnGuardar" runat="server" Text="Guardar cambios" OnClick="Guardar_Click" ValidationGroup="Datos" CssClass="primario" Enabled="false" />
<asp:Button ID="btnTerminar" runat="server" Text="Marcar terminado hoy" OnClick="Terminar_Click" CausesValidation="false" CssClass="exito-btn" Enabled="false" />
<asp:Button ID="btnEliminar" runat="server" Text="Eliminar" OnClick="Eliminar_Click" CausesValidation="false" CssClass="peligro" Enabled="false" OnClientClick="return confirm('¿Desea eliminar el detalle seleccionado? Esta acción no se puede deshacer.');" />
<asp:Button ID="btnLimpiar" runat="server" Text="Cancelar / Limpiar" OnClick="Limpiar_Click" CausesValidation="false" CssClass="secundario" />
</div><p class="ayuda">Deje la fecha de fin vacía si el trabajo sigue en proceso. El ID se genera automáticamente.</p></section>

<section class="tarjeta lista"><div class="lista-cabecera"><h2>Registros</h2>
<div class="filtro"><asp:Label runat="server" AssociatedControlID="ddlFiltro" Text="Reparación:" />
<asp:DropDownList ID="ddlFiltro" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Filtro_Changed" CausesValidation="false" />
<asp:Button ID="btnActualizar" runat="server" Text="Actualizar lista" OnClick="Actualizar_Click" CausesValidation="false" CssClass="secundario" /></div></div>
<div class="tabla-scroll"><asp:GridView ID="grid" runat="server" AutoGenerateColumns="false" DataKeyNames="DetalleID" OnSelectedIndexChanged="Seleccionar_Click" GridLines="None" CssClass="tabla" EmptyDataText="No hay detalles registrados." UseAccessibleHeader="true" SelectedRowStyle-CssClass="seleccionada">
<Columns><asp:BoundField DataField="DetalleID" HeaderText="ID" />
                <asp:BoundField DataField="ReparacionID" HeaderText="Rep." />
                <asp:BoundField DataField="Equipo" HeaderText="Equipo" HtmlEncode="true" NullDisplayText="—" />
                <asp:BoundField DataField="Descripcion" HeaderText="Descripción" HtmlEncode="true" />
                <asp:BoundField DataField="FechaInicio" HeaderText="Inicio" DataFormatString="{0:dd/MM/yyyy}" />
                <asp:BoundField DataField="FechaFin" HeaderText="Fin" DataFormatString="{0:dd/MM/yyyy}" NullDisplayText="—" />
                <asp:TemplateField HeaderText="Estado"><ItemTemplate><span class='<%# Convert.ToString(Eval("Estado")) == "Terminado" ? "estado terminado" : "estado proceso" %>'><%#: Eval("Estado") %></span></ItemTemplate></asp:TemplateField>
                <asp:BoundField DataField="Dias" HeaderText="Días" />
<asp:CommandField ShowSelectButton="true" SelectText="Seleccionar" CausesValidation="false" /></Columns>
</asp:GridView></div></section></div>
<footer>Módulo Detalles de reparación</footer></main></form></body></html>
