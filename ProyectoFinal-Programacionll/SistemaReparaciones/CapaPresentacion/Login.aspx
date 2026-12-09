<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="CapaPresentacion.Login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Login</title>
    <link href="Estilos/Login.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">

        <div class="login-container">

            <div class="login-header">
                <div class="login-icon">⚙️</div>
                <h1>Gestión de Reparaciones</h1>
                <p>Inicia sesión para acceder al sistema</p>
            </div>

            <div class="form-group">
                <asp:Label ID="lblUsuario" runat="server" AssociatedControlID="txtUsuario" Text="Nombre de usuario"></asp:Label>
                <asp:TextBox ID="txtUsuario" runat="server" CssClass="form-control" MaxLength="50" placeholder="Ingresa tu usuario"></asp:TextBox>
                <asp:RequiredFieldValidator ID="valUsuario" runat="server" ControlToValidate="txtUsuario" ErrorMessage="Ingresa tu nombre de usuario." CssClass="validation" Display="Dynamic" ValidationGroup="Login"></asp:RequiredFieldValidator>
            </div>

            <div class="form-group">
                <asp:Label ID="lblClave" runat="server" AssociatedControlID="txtClave" Text="Contraseña"></asp:Label>
                <asp:TextBox ID="txtClave" runat="server" CssClass="form-control" TextMode="Password" MaxLength="100" placeholder="Ingresa tu contraseña"></asp:TextBox>
                <asp:RequiredFieldValidator ID="valClave" runat="server" ControlToValidate="txtClave" ErrorMessage="Ingresa tu contraseña." CssClass="validation" Display="Dynamic" ValidationGroup="Login"></asp:RequiredFieldValidator>
            </div>

            <asp:Button ID="btnIngresar" runat="server" Text="Iniciar sesión" CssClass="login-button" OnClick="btnIngresar_Click" ValidationGroup="Login" />

            <asp:Label ID="lblMensaje" runat="server" CssClass="message" EnableViewState="false"></asp:Label>

            <div class="footer">
                Sistema de Gestión de Reparaciones
            </div>

        </div>

    </form>
</body>
</html>