<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Tecnicos.aspx.cs" Inherits="ProyectoFinal.CapaPresentacion.Tecnicos" %>
<!DOCTYPE html>
<html lang="es"><head runat="server"><meta charset="utf-8" /><meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Técnicos | Gestión de reparaciones</title><link href="Content/modulos-juan.css" rel="stylesheet" /></head>
<body class="juan-modulos"><form id="form1" runat="server">
<header class="cabecera"><div class="marca">Gestión de equipos y reparaciones</div><nav aria-label="Módulos"><a href="Usuarios.aspx" >Usuarios</a><a href="Tecnicos.aspx" aria-current="page">Técnicos</a></nav></header>
<main><div class="titulo"><span class="eyebrow">PROYECTO FINAL · PROGRAMACIÓN II</span><h1>Técnicos</h1><p>Consulte los registros o seleccione uno para editar sus datos.</p></div>
<asp:Label ID="lblMensaje" runat="server" Visible="false" role="status" aria-live="polite" />
<div class="paneles"><section class="tarjeta"><h2><asp:Label ID="lblModo" runat="server" Text="Nuevo registro" /></h2>
<asp:ValidationSummary runat="server" ValidationGroup="Datos" CssClass="validacion" HeaderText="Revise los campos:" />
            <div class="campo"><asp:Label runat="server" AssociatedControlID="txtNombre" Text="Nombre" />
            <asp:TextBox ID="txtNombre" runat="server" MaxLength="100" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtNombre" ErrorMessage="Complete nombre." Display="Dynamic" CssClass="validacion" ValidationGroup="Datos" /></div>
            <div class="campo"><asp:Label runat="server" AssociatedControlID="txtEspecialidad" Text="Especialidad" />
            <asp:TextBox ID="txtEspecialidad" runat="server" MaxLength="100" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEspecialidad" ErrorMessage="Complete especialidad." Display="Dynamic" CssClass="validacion" ValidationGroup="Datos" /></div>
<div class="acciones">
<asp:Button ID="btnAgregar" runat="server" Text="Agregar" OnClick="Agregar_Click" ValidationGroup="Datos" CssClass="primario" />
<asp:Button ID="btnGuardar" runat="server" Text="Guardar cambios" OnClick="Guardar_Click" ValidationGroup="Datos" CssClass="primario" Enabled="false" />
<asp:Button ID="btnEliminar" runat="server" Text="Eliminar" OnClick="Eliminar_Click" CausesValidation="false" CssClass="peligro" Enabled="false" OnClientClick="return confirm('¿Desea eliminar el registro seleccionado? Esta acción no se puede deshacer.');" />
<asp:Button ID="btnLimpiar" runat="server" Text="Cancelar / Limpiar" OnClick="Limpiar_Click" CausesValidation="false" CssClass="secundario" />
</div><p class="ayuda">Todos los campos son obligatorios. El ID se genera automáticamente.</p></section>
<section class="tarjeta lista"><div class="lista-cabecera"><h2>Registros</h2><asp:Button ID="btnActualizar" runat="server" Text="Actualizar lista" OnClick="Actualizar_Click" CausesValidation="false" CssClass="secundario" /></div>
<div class="tabla-scroll"><asp:GridView ID="grid" runat="server" AutoGenerateColumns="false" DataKeyNames="TecnicoID" OnSelectedIndexChanged="Seleccionar_Click" GridLines="None" CssClass="tabla" EmptyDataText="No hay registros disponibles." UseAccessibleHeader="true">
<Columns><asp:BoundField DataField="TecnicoID" HeaderText="ID" />
                <asp:BoundField DataField="Nombre" HeaderText="Nombre" HtmlEncode="true" />
                <asp:BoundField DataField="Especialidad" HeaderText="Especialidad" HtmlEncode="true" />
<asp:CommandField ShowSelectButton="true" SelectText="Seleccionar" CausesValidation="false" /></Columns>
</asp:GridView></div></section></div>
<footer>Módulos de Juan · Usuarios y Técnicos</footer></main></form></body></html>
