<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Asignaciones.aspx.cs" Inherits="CapaPresentacion.Asignaciones" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Asignaciones</title>
    <link href="Estilos/Asignaciones.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">

        <asp:HiddenField ID="hfAsignacionID" runat="server" Value="0" />

        <div class="asignaciones-container">

            <div class="asignaciones-header">
                <h1>Gestión de Asignaciones</h1>
                <p>Administración de técnicos asignados a reparaciones</p>
            </div>

            <div class="formulario">
                <h2>Datos de la asignación</h2>

                <div class="form-group">
                    <asp:Label ID="lblReparacion" runat="server" Text="Reparación"></asp:Label>
                    <asp:DropDownList ID="ddlReparacion" runat="server" CssClass="form-control"></asp:DropDownList>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblTecnico" runat="server" Text="Técnico"></asp:Label>
                    <asp:DropDownList ID="ddlTecnico" runat="server" CssClass="form-control"></asp:DropDownList>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblFechaAsignacion" runat="server" Text="Fecha de asignación"></asp:Label>
                    <asp:TextBox ID="txtFechaAsignacion" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                </div>

                <div class="botones">
                    <asp:Button ID="btnAgregar" runat="server" Text="Agregar asignación" CssClass="btn-guardar" OnClick="btnAgregar_Click" />
                    <asp:Button ID="btnModificar" runat="server" Text="Modificar asignación" CssClass="btn-guardar" OnClick="btnModificar_Click" />
                    <asp:Button ID="btnEliminar" runat="server" Text="Eliminar asignación" CssClass="btn-eliminar" OnClick="btnEliminar_Click" />
                    <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" CssClass="btn-limpiar" CausesValidation="false" OnClick="btnLimpiar_Click" />
                </div>

                <asp:Label ID="lblMensaje" runat="server" CssClass="mensaje"></asp:Label>

            </div>

            <div class="tabla">
                <h2>Asignaciones registradas</h2>

                <asp:GridView ID="gvAsignaciones" runat="server" AutoGenerateColumns="False" CssClass="tabla-asignaciones" EmptyDataText="No hay asignaciones registradas." DataKeyNames="AsignacionID" OnSelectedIndexChanged="gvAsignaciones_SelectedIndexChanged">
                    <Columns>
                        <asp:BoundField DataField="AsignacionID" HeaderText="ID" />
                        <asp:BoundField DataField="ReparacionID" HeaderText="ID de reparación" />
                        <asp:BoundField DataField="TecnicoID" HeaderText="ID de técnico" />
                        <asp:BoundField DataField="FechaAsignacion" HeaderText="Fecha de asignación" DataFormatString="{0:dd/MM/yyyy}" />
                        <asp:CommandField ShowSelectButton="True" SelectText="Seleccionar" ButtonType="Button" ControlStyle-CssClass="btn-seleccionar" />
                    </Columns>
                </asp:GridView>
            </div>

            <a href="Reparaciones.aspx" class="btn-volver">Volver a reparaciones</a>

        </div>

    </form>
</body>
</html>
