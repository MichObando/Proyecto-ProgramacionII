<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Reparaciones.aspx.cs" Inherits="CapaPresentacion.Reparaciones" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Reparaciones</title>
    <link href="Estilos/Reparaciones.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">

        <asp:HiddenField ID="hfReparacionID" runat="server" Value="0" />

        <div class="reparaciones-container">

            <div class="reparaciones-header">
                <h1>Gestión de Reparaciones</h1>
                <p>Administración de solicitudes de reparación de equipos</p>
            </div>

            <div class="formulario">
                <h2>Datos de la reparación</h2>

                <div class="form-group">
                    <asp:Label ID="lblEquipo" runat="server" Text="Equipo a reparar"></asp:Label>
                    <asp:DropDownList ID="ddlEquipo" runat="server" CssClass="form-control"></asp:DropDownList>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblFechaSolicitud" runat="server" Text="Fecha de solicitud"></asp:Label>
                    <asp:TextBox ID="txtFechaSolicitud" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblEstado" runat="server" Text="Estado de la reparación"></asp:Label>
                    <asp:DropDownList ID="ddlEstado" runat="server" CssClass="form-control"></asp:DropDownList>
                </div>

                <div class="botones">
                    <asp:Button ID="btnAgregar" runat="server" Text="Agregar reparación" CssClass="btn-guardar" OnClick="btnAgregar_Click" />
                    <asp:Button ID="btnModificar" runat="server" Text="Modificar reparación" CssClass="btn-guardar" OnClick="btnModificar_Click" />
                    <asp:Button ID="btnEliminar" runat="server" Text="Eliminar reparación" CssClass="btn-eliminar" OnClick="btnEliminar_Click" />
                    <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" CssClass="btn-limpiar" CausesValidation="false" OnClick="btnLimpiar_Click" />
                </div>

                <asp:Label ID="lblMensaje" runat="server" CssClass="mensaje"></asp:Label>
            </div>

            <div class="tabla">
                <h2>Reparaciones registradas</h2>

                <asp:GridView ID="gvReparaciones" runat="server" AutoGenerateColumns="False" CssClass="tabla-reparaciones" EmptyDataText="No hay reparaciones registradas." DataKeyNames="ReparacionID" OnSelectedIndexChanged="gvReparaciones_SelectedIndexChanged">
                    <Columns>
                        <asp:BoundField DataField="ReparacionID" HeaderText="ID" />
                        <asp:BoundField DataField="EquipoID" HeaderText="ID del equipo" />
                        <asp:BoundField DataField="FechaSolicitud" HeaderText="Fecha de solicitud" DataFormatString="{0:dd/MM/yyyy}" />
                        <asp:BoundField DataField="Estado" HeaderText="Estado" />
                        <asp:CommandField ShowSelectButton="True" SelectText="Seleccionar" ButtonType="Button" ControlStyle-CssClass="btn-seleccionar" />
                    </Columns>
                </asp:GridView>
            </div>

            <div class="botones">
                <a href="Asignaciones.aspx" class="btn-submodulo">Gestionar asignaciones</a>
                <a href="DetallesReparacion.aspx" class="btn-submodulo">Gestionar detalles de reparación</a>
            </div>

            <a href="Inicio.aspx" class="btn-volver">Volver al menú principal</a>

        </div>

    </form>
</body>
</html>