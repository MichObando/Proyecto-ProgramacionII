<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Inicio.aspx.cs" Inherits="CapaPresentacion.Inicio" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Inicio</title>
    <link href="Estilos/Inicio.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">

        <div class="inicio-container">

            <div class="inicio-header">
                <h1>Gestión de Reparaciones</h1>
                <p>Sistema de administración</p>
            </div>

            <div class="bienvenida">
                <h2>Bienvenido al sistema</h2>
                <asp:Label ID="lblBienvenida" runat="server" Text="Bienvenido"></asp:Label>
            </div>

            <div class="modulos">
                <h2>Menú principal</h2>

                <div class="modulos-grid">
                    <a href="Usuarios.aspx" class="modulo">Usuarios</a>
                    <a href="Tecnicos.aspx" class="modulo">Técnicos</a>
                    <a href="Equipos.aspx" class="modulo">Equipos</a>
                    <a href="Reparaciones.aspx" class="modulo">Reparaciones</a>
                </div>
            </div>

            <asp:Button ID="btnCerrarSesion" runat="server" Text="Cerrar sesión" CssClass="logout-button" OnClick="btnCerrarSesion_Click" />

        </div>
    </form>
</body>
</html>