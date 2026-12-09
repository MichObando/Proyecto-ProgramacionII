<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Tecnicos.aspx.cs" Inherits="CapaPresentacion.Tecnicos" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Tecnicos</title>
    <link href="Estilos/Tecnicos.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">

        <asp:HiddenField ID="hfTecnicoID" runat="server" Value="0" />

        <div class="tecnicos-container">

            <div class="tecnicos-header">
                <h1>Gestión de Técnicos</h1>
                <p>Administración de técnicos del sistema</p>
            </div>

            <div class="formulario">
                <h2>Información del técnico</h2>

                <div class="form-group">
                    <asp:Label ID="lblNombre" runat="server" Text="Nombre"></asp:Label>
                    <asp:TextBox ID="txtNombre" runat="server" CssClass="form-control" MaxLength="100"></asp:TextBox>
                </div>

                <div class="form-group">
                    <asp:Label ID="lblEspecialidad" runat="server" Text="Especialidad"></asp:Label>
                    <asp:TextBox ID="txtEspecialidad" runat="server" CssClass="form-control" MaxLength="100"></asp:TextBox>
                </div>

                <div class="botones">
                    <asp:Button ID="btnAgregar" runat="server" Text="Agregar técnico" CssClass="btn-guardar" OnClick="btnAgregar_Click" />
                    <asp:Button ID="btnModificar" runat="server" Text="Modificar técnico" CssClass="btn-guardar" OnClick="btnModificar_Click" />
                    <asp:Button ID="btnEliminar" runat="server" Text="Eliminar técnico" CssClass="btn-eliminar" OnClick="btnEliminar_Click" />
                    <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" CssClass="btn-limpiar" CausesValidation="false" OnClick="btnLimpiar_Click" />
                </div>

                <asp:Label ID="lblMensaje" runat="server" CssClass="mensaje"></asp:Label>

            </div>

            <div class="tabla">
                <h2>Listado de técnicos</h2>

                <asp:GridView ID="gvTecnicos" runat="server" AutoGenerateColumns="False" CssClass="tabla-tecnicos" EmptyDataText="No hay técnicos registrados." DataKeyNames="TecnicoID" OnSelectedIndexChanged="gvTecnicos_SelectedIndexChanged">
                    <Columns>
                        <asp:BoundField DataField="TecnicoID" HeaderText="ID" />
                        <asp:BoundField DataField="Nombre" HeaderText="Nombre" />
                        <asp:BoundField DataField="Especialidad" HeaderText="Especialidad" />
                        <asp:CommandField ShowSelectButton="True" SelectText="Seleccionar" ButtonType="Button" ControlStyle-CssClass="btn-seleccionar" />
                    </Columns>
                </asp:GridView>
            </div>

            <a href="Inicio.aspx" class="btn-volver">Volver al menú principal</a>

        </div>

    </form>
</body>
</html>
