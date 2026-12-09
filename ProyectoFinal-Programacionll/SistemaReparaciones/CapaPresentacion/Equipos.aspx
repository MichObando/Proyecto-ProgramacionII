<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Equipos.aspx.cs" Inherits="CapaPresentacion.Equipos" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Equipos</title>
    <link href="Estilos/Equipos.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">

        <asp:HiddenField ID="hfEquipoID" runat="server" Value="0" />

        <div class="equipos-container">

            <div class="equipos-header">
                <h1>Gestión de Equipos</h1>
                <p>Administración de equipos registrados en el sistema</p>
            </div>

            <div class="formulario">
                <h2>Datos del equipo</h2>

                <div class="form-group">
                    <asp:Label ID="lblTipoEquipo" runat="server" Text="Tipo de equipo"></asp:Label>
                    <asp:TextBox ID="txtTipoEquipo" runat="server" CssClass="form-control" MaxLength="50"></asp:TextBox>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblModelo" runat="server" Text="Modelo"></asp:Label>
                    <asp:TextBox ID="txtModelo" runat="server" CssClass="form-control" MaxLength="50"></asp:TextBox>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblUsuario" runat="server" Text="Usuario propietario"></asp:Label>
                    <asp:DropDownList ID="ddlUsuario" runat="server" CssClass="form-control"></asp:DropDownList>
                </div>

                <div class="botones">
                    <asp:Button ID="btnAgregar" runat="server" Text="Agregar equipo" CssClass="btn-guardar" OnClick="btnAgregar_Click" />

                    <asp:Button ID="btnModificar" runat="server" Text="Modificar equipo" CssClass="btn-guardar" OnClick="btnModificar_Click" />

                    <asp:Button ID="btnEliminar" runat="server" Text="Eliminar equipo" CssClass="btn-eliminar" OnClick="btnEliminar_Click" />

                    <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" CssClass="btn-limpiar" CausesValidation="false" OnClick="btnLimpiar_Click" formnovalidate="formnovalidate" />
                </div>

                <asp:Label ID="lblMensaje" runat="server" CssClass="mensaje"></asp:Label>
            </div>

            <div class="tabla">
                <h2>Equipos registrados</h2>

                <asp:GridView ID="gvEquipos" runat="server" AutoGenerateColumns="False" CssClass="tabla-equipos" EmptyDataText="No hay equipos registrados." DataKeyNames="EquipoID" OnSelectedIndexChanged="gvEquipos_SelectedIndexChanged">
                    <Columns>
                        <asp:BoundField DataField="EquipoID" HeaderText="ID" />
                        <asp:BoundField DataField="TipoEquipo" HeaderText="Tipo de equipo" />
                        <asp:BoundField DataField="Modelo" HeaderText="Modelo" />
                        <asp:BoundField DataField="UsuarioID" HeaderText="ID del usuario" />

                        <asp:CommandField ShowSelectButton="True" SelectText="Seleccionar" ButtonType="Button" ControlStyle-CssClass="btn-seleccionar" />
                    </Columns>
                </asp:GridView>
            </div>

            <a href="Inicio.aspx" class="btn-volver">Volver al menú principal</a>

        </div>
    </form>
</body>
</html>