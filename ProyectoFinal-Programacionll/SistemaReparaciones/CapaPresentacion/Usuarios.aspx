<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Usuarios.aspx.cs" Inherits="CapaPresentacion.Usuarios" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Usuarios</title>
    <link href="Estilos/Usuarios.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">

        <asp:HiddenField ID="hfUsuarioID" runat="server" Value="0" />

        <div class="usuarios-container">

            <div class="usuarios-header">
                <h1>Gestión de Usuarios</h1>
                <p>Administración de clientes del sistema</p>
            </div>

            <div class="formulario">
                <h2>Datos del usuario</h2>

                <div class="form-group">
                    <asp:Label ID="lblNombre" runat="server" Text="Nombre completo"></asp:Label>
                    <asp:TextBox ID="txtNombre" runat="server" CssClass="form-control" MaxLength="100"></asp:TextBox>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblCorreo" runat="server" Text="Correo electrónico"></asp:Label>
                    <asp:TextBox ID="txtCorreo" runat="server" CssClass="form-control" TextMode="Email" MaxLength="254"></asp:TextBox>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblTelefono" runat="server" Text="Teléfono"></asp:Label>
                    <asp:TextBox ID="txtTelefono" runat="server" CssClass="form-control" MaxLength="25"></asp:TextBox>
                </div>

                <div class="botones">
                    <asp:Button ID="btnAgregar" runat="server" Text="Agregar usuario" CssClass="btn-guardar" OnClick="btnAgregar_Click" />
                    <asp:Button ID="btnModificar" runat="server" Text="Modificar usuario" CssClass="btn-guardar" OnClick="btnModificar_Click" />
                    <asp:Button ID="btnEliminar" runat="server" Text="Eliminar usuario" CssClass="btn-eliminar" OnClick="btnEliminar_Click" />
                    <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" CssClass="btn-limpiar" CausesValidation="false" OnClick="btnLimpiar_Click" formnovalidate="formnovalidate" />
                </div>

                <asp:Label ID="lblMensaje" runat="server" CssClass="mensaje"></asp:Label>
            </div>

            <div class="tabla">
                <h2>Usuarios registrados</h2>

                <asp:GridView ID="gvUsuarios" runat="server" AutoGenerateColumns="False" CssClass="tabla-usuarios" EmptyDataText="No hay usuarios registrados." DataKeyNames="UsuarioID" OnSelectedIndexChanged="gvUsuarios_SelectedIndexChanged">
                    <Columns>
                        <asp:BoundField DataField="UsuarioID" HeaderText="ID" />
                        <asp:BoundField DataField="Nombre" HeaderText="Nombre" />
                        <asp:BoundField DataField="CorreoElectronico" HeaderText="Correo electrónico" />
                        <asp:BoundField DataField="Telefono" HeaderText="Teléfono" />
                        <asp:CommandField ShowSelectButton="True" SelectText="Seleccionar" ButtonType="Button" ControlStyle-CssClass="btn-seleccionar" />
                    </Columns>
                </asp:GridView>
            </div>

            <a href="Inicio.aspx" class="btn-volver">Volver al menú principal</a>

        </div>
    </form>
</body>
</html>