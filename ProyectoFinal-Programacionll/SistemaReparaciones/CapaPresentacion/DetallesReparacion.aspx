<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="DetallesReparacion.aspx.cs" Inherits="CapaPresentacion.DetallesReparacion" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Detalles de reparacion</title>
    <link href="Estilos/DetallesReparacion.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">

        <asp:HiddenField ID="hfDetalleID" runat="server" Value="0" />

        <div class="detalles-container">

            <div class="detalles-header">
                <h1>Gestión de Detalles de Reparación</h1>
                <p>Administración de trabajos realizados en las reparaciones</p>
            </div>

            <div class="formulario">
                <h2>Datos del detalle</h2>

                <div class="form-group">
                    <asp:Label ID="lblReparacion" runat="server" Text="Reparación"></asp:Label>
                    <asp:DropDownList ID="ddlReparacion" runat="server" CssClass="form-control"></asp:DropDownList>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblDescripcion" runat="server" Text="Descripción del trabajo"></asp:Label>
                    <asp:TextBox ID="txtDescripcion" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="4"></asp:TextBox>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblFechaInicio" runat="server" Text="Fecha de inicio"></asp:Label>
                    <asp:TextBox ID="txtFechaInicio" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblFechaFin" runat="server" Text="Fecha de finalización (opcional)"></asp:Label>
                    <asp:TextBox ID="txtFechaFin" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                </div>

                <div class="botones">
                    <asp:Button ID="btnAgregar" runat="server" Text="Agregar detalle" CssClass="btn-guardar" OnClick="btnAgregar_Click" />
                    <asp:Button ID="btnModificar" runat="server" Text="Modificar detalle" CssClass="btn-guardar" OnClick="btnModificar_Click" />
                    <asp:Button ID="btnEliminar" runat="server" Text="Eliminar detalle" CssClass="btn-eliminar" OnClick="btnEliminar_Click" />
                    <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" CssClass="btn-limpiar" CausesValidation="false" OnClick="btnLimpiar_Click" />
                </div>

                <asp:Label ID="lblMensaje" runat="server" CssClass="mensaje"></asp:Label>
            </div>

            <div class="tabla">
                <h2>Detalles registrados</h2>

                <asp:GridView ID="gvDetalles" runat="server" AutoGenerateColumns="False" CssClass="tabla-detalles" EmptyDataText="No hay detalles registrados." DataKeyNames="DetalleID" OnSelectedIndexChanged="gvDetalles_SelectedIndexChanged">
                    <Columns>
                        <asp:BoundField DataField="DetalleID" HeaderText="ID" />
                        <asp:BoundField DataField="ReparacionID" HeaderText="ID de reparación" />
                        <asp:BoundField DataField="Descripcion" HeaderText="Descripción" />
                        <asp:BoundField DataField="FechaInicio" HeaderText="Fecha de inicio" DataFormatString="{0:dd/MM/yyyy}" />
                        <asp:BoundField DataField="FechaFin" HeaderText="Fecha de finalización" DataFormatString="{0:dd/MM/yyyy}" />
                        <asp:CommandField ShowSelectButton="True" SelectText="Seleccionar" ButtonType="Button" ControlStyle-CssClass="btn-seleccionar" />
                    </Columns>
                </asp:GridView>
            </div>

            <a href="Reparaciones.aspx" class="btn-volver">Volver a reparaciones</a>

        </div>
    </form>
</body>
</html>
